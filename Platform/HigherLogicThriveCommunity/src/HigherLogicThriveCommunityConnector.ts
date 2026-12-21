import { AsyncLocalStorage } from 'node:async_hooks';
import { RegisterClass } from '@memberjunction/global';
import { Metadata, type IMetadataProvider, type UserInfo } from '@memberjunction/core';
import type {
    MJCompanyIntegrationEntity,
    MJCredentialEntity,
    MJIntegrationObjectEntity,
    MJIntegrationObjectFieldEntity,
} from '@memberjunction/core-entities';
import { IntegrationEngineBase } from '@memberjunction/integration-engine-base';
import {
    BaseIntegrationConnector,
    BaseRESTIntegrationConnector,
    type RESTAuthContext,
    type RESTResponse,
    type PaginationState,
    type PaginationType,
    type ConnectionTestResult,
    type FetchContext,
    type FetchBatchResult,
    type FetchWarning,
    type ExternalRecord,
    type ExternalFieldSchema,
    type RateLimitPolicy,
    type CreateRecordContext,
    type DeleteRecordContext,
    type CRUDResult,
    type SourceSchemaInfo,
} from '@memberjunction/integration-engine';
import { mergeDeclaredWithSampledFields } from '@memberjunction/connector-schema-merge';

// ─── Design note ────────────────────────────────────────────────────────
//
// Higher Logic Thrive Community — RPC-style JSON-over-HTTP API (ASP.NET Web API 2). The connector is PURE
// MECHANISM: the 35-object / 700+-field catalog is NOT baked here — it lives in the Declared metadata
// (metadata/integrations/higherlogic-thrive/.higherlogic-thrive.integration.json), seeded from the
// credential-free HelpPage catalog (236 operations / 25 controllers). Discovery is INHERITED from
// BaseRESTIntegrationConnector (cache-driven DiscoverObjects / DiscoverFields / IntrospectSchema over the
// persisted Declared rows). No hardcoded object list, no field catalog, no baked PK/FK/required constants.
//
// What this class supplies (the Higher Logic protocol shape over REST):
//  - Auth: two-step login-for-token. POST api/v2.0/Authentication/Login {Username=IAM Key, Password=IAM
//    Password} → an AuthToken {Token}; that token is presented on every subsequent call. Built via the
//    auth flow below — NO inline crypto. A pre-issued token (or the OIDC-API-auth token variant) can be
//    supplied directly on the credential to skip the Login round-trip. SSO (SAML/OIDC/OAuth2-code) is
//    END-USER login, NOT the connector's auth path — never implemented here.
//  - Region: GetBaseURL selects the vendor's fixed regional host from Configuration/credential.region
//    (US → api.connectedcommunity.org / api.higherlogic.com; Canada → api.onlinecommunity.ca). ZERO
//    tenant-specific host baked in — the tenant is identified by the token, not the host.
//  - Routing: RPC verb-in-path. Each IO's APIPath is its specific list operation (no generic collection
//    root). The `api/v2.0/...` prefix = base host `/api` + the metadata APIPath `/v2.0/...`.
//  - Pagination: four real schemes, driven per-IO by Configuration.paginationDetail — (a) seek-key
//    (after<X>Key/before<X>Key + limit), (b) continuation-token (continuationToken + maxRecords; the next
//    token is CLIENT-DERIVED from the last row's key field — the envelope echoes none), (c) marker-direction
//    (Marker + Direction + NumberToReturn, over a POST body), (d) offset (StartRecord/EndRecord, over a POST
//    body); plus the capped/full-set None case. Never a bare one-page fetch.
//  - Incremental: EventRegistrants documents a real server-side `modifiedDateTime` watermark param; where
//    present it is passed and the max-seen watermark is tracked + persisted on full drain. Other objects
//    with a watermark field but no server param re-fetch and rely on content-hash idempotency.
//  - Write: generic per-operation CRUD (metadata-driven) for the write-capable RECORD IOs. CreateRecord is
//    overridden ONLY to substitute parent template vars (`{parent}`, `{blogKey}`, …) into the create path
//    from the record's own attributes — still routed through BuildCreatedResult. RPC ACTION ops
//    (Follow/Recommend/RSVP/Approve) are NOT modeled as generic CRUD.

// ─── Types ────────────────────────────────────────────────────────────

type HLTRegion = 'US' | 'Canada';

/** The five real vendor pagination schemes, derived from the per-IO Configuration.paginationDetail. */
export type PageScheme = 'none' | 'seek-key' | 'continuation-token' | 'marker-direction' | 'offset' | 'query-offset';

/** Metered migration pacing & run-budget controls configured via CompanyIntegration.Configuration.migrationPacing. */
export interface HLTMigrationPacing {
    /** Override token-bucket fill rate (default: 3 req/s). */
    tokensPerSec?: number;
    /** Override token-bucket burst capacity (default: 6). */
    burst?: number;
    /** Override MaxConcurrencyHint (default: 2). */
    maxConcurrency?: number;
    /** Extra deterministic inter-request delay floor in milliseconds (default: 0). */
    minDelayBetweenRequestsMs?: number;
    /** Hard cap on total HTTP requests in a single FetchChanges invocation; pauses with HasMore: true when reached. */
    maxRequestsPerRun?: number;
    /** Hard cap on date windows processed in a single FetchChanges invocation; pauses with HasMore: true when reached. */
    maxWindowsPerRun?: number;
    /** When true, stops after each completed date window to persist NewWatermarkValue + NextCursor immediately. */
    checkpointPerWindow?: boolean;
}

/** Inclusive date window `[From, To]` (`YYYY-MM-DD`). */
export interface HLTDateWindow {
    From: string;
    To: string;
}

/** Configuration for sliding date-window / lookback slicing on legacy capped endpoints. */
export interface HLTDateWindowConfig {
    /** Earliest historical date to backfill from when no watermark exists (default: `'2010-01-01'`). */
    startDate?: string;
    /** Width of each date slice in days (default: `30`). */
    windowDays?: number;
    /** Days to step back from an existing watermark to catch late-arriving revisions (default: `0`). */
    lookbackDays?: number;
    /** Alternate API path to use when date-windowing is active (e.g. `/v2.0/Events/SearchEvents`). */
    windowAPIPath?: string;
    /** HTTP method for the windowed endpoint (default: `'POST'`). */
    windowMethod?: 'GET' | 'POST';
    /** Parameter name for the window start date (default: `'StartDate'`). */
    fromParam?: string;
    /** Parameter name for the window end date (default: `'EndDate'`). */
    toParam?: string;
    /** Maximum records cap parameter name (default: `'MaxRecords'`). */
    capParam?: string;
    /** Maximum records cap value per window request (default: `500`). */
    capLimit?: number;
    /** Adaptive bisection threshold — if a multi-day window returns `>= capThreshold` rows, bisect the window in half. */
    capThreshold?: number;
    /** Optional list of parent scope keys (e.g. `libraryKey` values) to walk sequentially. */
    scopeKeys?: string[];
    /** Parameter name for the parent scope key (e.g. `'libraryKey'`). */
    scopeParamName?: string;
}

/**
 * Composite cursor encoding both outer date-window / parent-scope state and inner pagination position.
 * Wire format: `v1|<Today>|<From>|<To>|<InnerPos>|<ScopeKey>`
 */
export interface HLTWindowCursor extends HLTDateWindow {
    /** Pinned UTC date (`YYYY-MM-DD`) for the entire multi-page run so crossing midnight never shifts windows. */
    Today: string;
    /** Inner page/offset/continuation position within `[From, To]` (`'0'` at window start). */
    InnerPos: string;
    /** Optional parent scope key currently being walked (`''` when unscoped). */
    ScopeKey: string;
}

/** Authentication mode for Higher Logic Thrive Community API v2.0. */
export type HLTAuthMode = 'IAMHeaders' | 'BearerToken' | 'Login';

/** Parsed Higher Logic credential + connection facts. */
interface HLTCredentials {
    /** Explicit auth mode override (`IAMHeaders` default for IAM key/password, `BearerToken` for OIDC token, `Login` for user login). */
    AuthMode?: HLTAuthMode;
    /** IAM Key (sent in `HLIAMKey` header). */
    IAMKey?: string;
    /** IAM Password (sent in `HLPassword` header). */
    IAMPassword?: string;
    /** End-user Login username (used only when `AuthMode: 'Login'`). */
    LoginUsername?: string;
    /** End-user Login password (used only when `AuthMode: 'Login'`). */
    LoginPassword?: string;
    /** Pre-issued OIDC/API bearer token (skips Login and IAM headers). */
    Token?: string;
    /** Tenant region selecting the fixed regional host. */
    Region?: HLTRegion;
    /** Optional explicit base URL (custom domain like `https://communities.example.org` or full `/api` URL). */
    BaseURL?: string;
    /** Override the auth header name (default `Authorization` for BearerToken, `HLAuthToken` for Login). */
    AuthHeaderName?: string;
    /** Override the auth header scheme prefix (default `Bearer` for BearerToken, empty for `HLAuthToken`). */
    AuthHeaderScheme?: string;
}

/** Extended auth context carrying the resolved auth mode + headers + region. */
interface HLTAuthContext extends RESTAuthContext {
    AuthMode: HLTAuthMode;
    Token: string;
    IAMKey?: string;
    IAMPassword?: string;
    Region: HLTRegion;
    BaseURLOverride?: string;
    AuthHeaderName: string;
    AuthHeaderScheme: string;
}

/** Per-IO pagination descriptor derived from Configuration.paginationDetail. */
interface PaginationDescriptor {
    Scheme: PageScheme;
    /** Query/body param names the operation accepts for paging. */
    Params: string[];
    /** POST when the read operation uses a JSON request body (offset / marker-direction / declared POST). */
    ReadMethod: 'GET' | 'POST';
}

// ─── Constants & Window Arithmetic ────────────────────────────────────

/** Fixed regional hosts (vendor-documented, tenant-AGNOSTIC — the tenant is identified by the token). */
const REGIONAL_HOSTS: Record<HLTRegion, string> = {
    US: 'https://api.connectedcommunity.org',
    Canada: 'https://api.onlinecommunity.ca',
};
/** US mirror host (selected when Configuration.useMirrorHost is true). */
const US_MIRROR_HOST = 'https://api.higherlogic.com';
/** Login operation (relative to base host + `/api`). */
const LOGIN_PATH = '/v2.0/Authentication/Login';
/** Conservative page sizes per scheme (the vendor documents no hard limits; these are safe defaults). */
const DEFAULT_SEEK_LIMIT = 100;
const DEFAULT_CONTINUATION_MAX = 100;
const DEFAULT_MARKER_COUNT = 25; // DataFeed NumberToReturn caps at 25
const DEFAULT_OFFSET_WINDOW = 50; // CommunityMembers StartRecord/EndRecord & Messaging firstRecord/maxRecords default window
const DEFAULT_COLD_START_DATE = '2010-01-01';
const DEFAULT_WINDOW_DAYS = 30;
const DEFAULT_HTTP_TIMEOUT_MS = 120_000;
const DEFAULT_HTTP_MAX_RETRIES = 4;
const DEFAULT_HTTP_RETRY_BASE_MS = 1_000;
const DEFAULT_HTTP_RETRY_MAX_MS = 30_000;
const FAN_DEFAULT_REQUEST_BUDGET = 10;
const FAN_BATCH_TIME_BUDGET_MS = 12_000;
const INTROSPECT_CONCURRENCY = 4;
const INTROSPECT_SAMPLE_LIMIT = 50;
const INTROSPECT_MAX_PARENTS = 3;
const INTROSPECT_OBJECT_DEADLINE_MS = 15_000;
const MS_PER_DAY = 86_400_000;
const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

/** Opt-in private/social objects gated by `CompanyIntegration.Configuration.includePrivateSocialObjects`. */
export const PRIVATE_SOCIAL_OBJECTS: ReadonlySet<string> = new Set([
    'InboxMessages',
    'SentMessages',
    'Friends',
    'FriendRequests',
]);

/** Fixed regional API hostnames whose API path is `/api` (custom community domains use `/higherlogic/external/api`). */
const FIXED_API_HOSTS: ReadonlySet<string> = new Set([
    'api.connectedcommunity.org',
    'api.higherlogic.com',
    'api.onlinecommunity.ca',
]);

/** Known Higher Logic response envelope keys whose null value indicates an empty collection (never a 1-row record). */
const ENVELOPE_COLLECTION_KEYS: ReadonlySet<string> = new Set([
    'Contacts',
    'DiscussionPostData',
    'DiscussionPostsData',
    'ContactData',
    'Comments',
    'Ideas',
    'Answers',
    'Events',
    'Documents',
    'Members',
    'Items',
]);

/** Normalizes a BaseURL override: custom domains without a path resolve to `/higherlogic/external/api`. */
export function normalizeHigherLogicBaseURL(raw: string): string {
    const trimmed = raw.trim().replace(/\/+$/, '');
    try {
        const parsed = new URL(trimmed);
        const path = parsed.pathname.replace(/\/+$/, '');
        if (path.length === 0) {
            if (FIXED_API_HOSTS.has(parsed.hostname.toLowerCase())) {
                return `${trimmed}/api`;
            }
            return `${trimmed}/higherlogic/external/api`;
        }
        return trimmed;
    } catch {
        return trimmed;
    }
}

/** Returns the UTC date string (`YYYY-MM-DD`) for a Date instance. */
export function toISODate(d: Date): string {
    return d.toISOString().slice(0, 10);
}

/** Shifts an ISO `YYYY-MM-DD` date by whole days. */
export function addDays(iso: string, days: number): string {
    const base = Date.parse(`${iso.slice(0, 10)}T00:00:00Z`);
    if (Number.isNaN(base)) return iso;
    return new Date(base + days * MS_PER_DAY).toISOString().slice(0, 10);
}

/** Whole-day difference between two ISO dates (`to - from`), minimum 1. */
export function daysBetween(fromIso: string, toIso: string): number {
    const a = Date.parse(`${fromIso.slice(0, 10)}T00:00:00Z`);
    const b = Date.parse(`${toIso.slice(0, 10)}T00:00:00Z`);
    if (Number.isNaN(a) || Number.isNaN(b)) return DEFAULT_WINDOW_DAYS;
    return Math.max(1, Math.ceil((b - a) / MS_PER_DAY));
}

const minDate = (a: string, b: string): string => (a < b ? a : b);
const maxDate = (a: string, b: string): string => (a > b ? a : b);

/** Computes the first date window `[From, To]` of a run from the watermark or configured `startDate`. */
export function initialDateWindow(cfg: HLTDateWindowConfig, watermark: string | null | undefined, today: string): HLTDateWindow {
    const startFloor = cfg.startDate && ISO_DATE_RE.test(cfg.startDate.slice(0, 10))
        ? cfg.startDate.slice(0, 10)
        : DEFAULT_COLD_START_DATE;
    const lookback = Math.max(0, cfg.lookbackDays ?? 0);
    const windowDays = Math.max(1, cfg.windowDays ?? DEFAULT_WINDOW_DAYS);

    let from = watermark && ISO_DATE_RE.test(watermark.slice(0, 10))
        ? addDays(watermark.slice(0, 10), -lookback)
        : startFloor;
    if (cfg.startDate && ISO_DATE_RE.test(cfg.startDate.slice(0, 10))) {
        from = maxDate(from, cfg.startDate.slice(0, 10));
    }
    from = minDate(from, today);
    const to = minDate(addDays(from, windowDays - 1), today);
    return { From: from, To: to };
}

/** Computes the next date window after `current`, or `null` once `current.To >= today`. */
export function nextDateWindow(current: HLTDateWindow, cfg: HLTDateWindowConfig, today: string): HLTDateWindow | null {
    if (current.To >= today) return null;
    const windowDays = Math.max(1, cfg.windowDays ?? DEFAULT_WINDOW_DAYS);
    const from = addDays(current.To, 1);
    const to = minDate(addDays(from, windowDays - 1), today);
    return { From: from, To: to };
}

/**
 * Adaptive window bisection: when a multi-day window `[From, To]` hits a server cap, splits it in half
 * `[From, Mid]` so the caller can re-query a narrower slice (down to 1-day granularity) without silent truncation.
 * Returns `null` when `From === To` (already a single day).
 */
export function bisectDateWindow(current: HLTDateWindow): HLTDateWindow | null {
    if (current.From >= current.To) return null;
    const span = daysBetween(current.From, current.To);
    const half = Math.max(0, Math.floor(span / 2) - 1);
    const mid = addDays(current.From, half);
    if (mid >= current.To) return { From: current.From, To: current.From };
    return { From: current.From, To: mid };
}

/** Formats a composite `HLTWindowCursor` into its wire representation `v1|<Today>|<From>|<To>|<InnerPos>|<ScopeKey>`. */
export function formatWindowCursor(c: HLTWindowCursor): string {
    return ['v1', c.Today, c.From, c.To, c.InnerPos || '0', c.ScopeKey || ''].join('|');
}

/** Parses a composite `v1|...` window cursor, returning `null` if absent or not a v1 window cursor. */
export function parseWindowCursor(raw: string | null | undefined): HLTWindowCursor | null {
    if (!raw || !raw.startsWith('v1|')) return null;
    const parts = raw.split('|');
    if (parts.length < 6) return null;
    const [, today, from, to, innerPos, ...scopeRest] = parts;
    if (!ISO_DATE_RE.test(today) || !ISO_DATE_RE.test(from) || !ISO_DATE_RE.test(to)) return null;
    if (from > to) return null;
    return {
        Today: today,
        From: from,
        To: to,
        InnerPos: innerPos || '0',
        ScopeKey: scopeRest.join('|'),
    };
}

// ─── HigherLogicThriveCommunityConnector ─────────────────────────────────

/**
 * Higher Logic Thrive Community connector — extends BaseRESTIntegrationConnector (REST/JSON RPC over HTTP).
 *
 * Discovery + generic per-operation CRUD are inherited; this class supplies the Higher Logic protocol
 * surface: two-step token auth, region-selected base URL, the five real pagination schemes (over GET and
 * POST, including GET query-offset `firstRecord`/`maxRecords` for Messaging), opt-in private/social object
 * gating (`InboxMessages`, `SentMessages`, `Friends`, `FriendRequests`), metered migration pacing, sliding
 * date-window / lookback slicing for legacy capped endpoints, connection testing, and the §7/§10
 * sync-efficiency hooks the frozen contract evidences.
 */
// Catalog convention: registration key == npm package name (what instance
// discovery reports and the catalog resolves installed state by).
@RegisterClass(BaseIntegrationConnector, '@memberjunction/connector-higher-logic-thrive-community')
export class HigherLogicThriveCommunityConnector extends BaseRESTIntegrationConnector {

    /** Cached auth for the lifetime of a single sync run (the token is presented on every call). */
    private cachedAuth: HLTAuthContext | null = null;
    /** Active migration pacing overrides parsed from the most recent CompanyIntegration configuration. */
    private activePacing: HLTMigrationPacing | null = null;
    /** In-memory slice cache for `none`-paged and derived multi-call objects so `BatchSize` is honored across batches. */
    private sliceCache = new Map<string, ExternalRecord[]>();
    /** Per-run parent record cache so child fan-out objects do not re-fetch parent catalogs repeatedly. */
    private parentCache = new Map<string, Record<string, unknown>[]>();
    /** Per-run deduplication sets for resumable `fan|` cursors, keyed by `${integrationID}:${objectName}`. */
    private fanSeenKeys = new Map<string, Set<string>>();
    /** Per-run overflow record buffers when a single parent response exceeds `BatchSize`, keyed by `${integrationID}:${objectName}`. */
    private fanPendingRecords = new Map<string, ExternalRecord[]>();
    /** Per-run max watermark tracker across resumable `fan|` batches, keyed by `${integrationID}:${objectName}`. */
    private fanMaxWatermark = new Map<string, string>();

    // ── Identity (T1 three-way invariant) ────────────────────────────

    /** Verbatim `MJ: Integrations.Name`. Load-bearing: the T1 three-way name check compares this === metadata Name. */
    public override get IntegrationName(): string {
        return 'higherlogic-thrive';
    }

    // ── Capability getters (kept in lockstep with the per-op metadata columns) ──

    public override get SupportsCreate(): boolean { return true; }
    public override get SupportsUpdate(): boolean { return true; }
    public override get SupportsDelete(): boolean { return true; }

    /**
     * Discovery is NON-authoritative. There is NO complete-gamut describe endpoint in the 236-operation
     * catalog; per-tenant custom Demographics + AutomationRules fieldLists flow through runtime discovery +
     * the framework's custom-column capture. Absence in a refresh proves nothing → never deactivate. Matches
     * Configuration.DiscoveryIsAuthoritative=false in the frozen contract.
     */
    public override get DiscoveryIsAuthoritative(): boolean {
        return false;
    }

    // ── Sync-efficiency hooks (§7/§10 — from frozen-contract Configuration facts) ──

    /**
     * From Configuration.RateLimitGuidance: ~180–240 calls/minute (~3–4 req/s) acceptable-use guidance;
     * NO hard server-enforced numeric limit is documented (excessive usage risks IP blocking, not a
     * deterministic 429). Honors `CompanyIntegration.Configuration.migrationPacing` when configured so
     * multi-day historical migrations can dial the token bucket down (e.g., 1 req/s, burst 2).
     */
    public override get RateLimitPolicy(): RateLimitPolicy | null {
        const tokensPerSec = this.activePacing?.tokensPerSec;
        const burst = this.activePacing?.burst;
        return {
            TokensPerSec: typeof tokensPerSec === 'number' && tokensPerSec > 0 ? tokensPerSec : 3,
            Burst: typeof burst === 'number' && burst > 0 ? burst : 6,
        };
    }

    /** Conservative in-flight cap — honors `migrationPacing.maxConcurrency` when set (default: 2). */
    public override get MaxConcurrencyHint(): number | null {
        const mc = this.activePacing?.maxConcurrency;
        return typeof mc === 'number' && mc > 0 ? mc : 2;
    }

    /**
     * No-watermark objects resume by their StableOrderingKey — read from the IO metadata (the extractor
     * emits it, typically the `<Object>Key` PK). Returns null when the object declares no stable key or the
     * cache is unavailable (unit-test context).
     */
    public override StableOrderingKey(objectName: string): string | null {
        const obj = this.tryGetCachedObject(objectName);
        if (!obj) return null;
        const declared = (obj as unknown as { StableOrderingKey?: string | null }).StableOrderingKey;
        if (declared && declared.trim().length > 0) return declared.trim();
        const pk = this.GetCachedFields(obj.ID).find(f => f.IsPrimaryKey);
        return pk?.Name ?? null;
    }

    protected RequestTimeoutMs = DEFAULT_HTTP_TIMEOUT_MS;
    private readonly introspectScope = new AsyncLocalStorage<{
        maxRecords: number;
        maxParents: number;
        deadlineMs: number;
    } | undefined>();

    /**
     * Sample-union enrichment: samples each declared object under bounded concurrency,
     * row cap, parent cap, and per-object deadline, then unions discovered fields into
     * the declared field set.
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<SourceSchemaInfo> {
        const info = await super.IntrospectSchema(companyIntegration, contextUser);
        let nextIdx = 0;
        const workerCount = Math.min(INTROSPECT_CONCURRENCY, info.Objects.length);
        const workers = Array.from({ length: workerCount }, async () => {
            while (nextIdx < info.Objects.length) {
                const obj = info.Objects[nextIdx++];
                try {
                    const sampled = await this.DiscoverFieldsViaFetch(companyIntegration, obj.ExternalName, contextUser);
                    obj.Fields = mergeDeclaredWithSampledFields(obj.Fields, sampled);
                } catch {
                    /* best-effort — a sample failure leaves the declared fields as-is */
                }
            }
        });
        await Promise.all(workers);
        return info;
    }

    /**
     * Bounds read-path schema sampling so neither IntrospectSchema nor the
     * connector-creation pipeline's per-object sampling pass walks every parent
     * community/thread/event or downloads unbounded pages.
     */
    public override async DiscoverFieldsViaFetch(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo,
        opts?: {
            TimeBudgetMs?: number;
            BatchSize?: number;
            MaxRecords?: number;
            OnFallback?: (err: unknown) => void;
        },
    ): Promise<ExternalFieldSchema[]> {
        const existing = this.introspectScope.getStore();
        if (existing) {
            return super.DiscoverFieldsViaFetch(companyIntegration, objectName, contextUser, opts);
        }
        const maxRecords = opts?.MaxRecords != null
            ? Math.min(opts.MaxRecords, INTROSPECT_SAMPLE_LIMIT)
            : INTROSPECT_SAMPLE_LIMIT;
        const timeBudgetMs = opts?.TimeBudgetMs != null
            ? Math.min(opts.TimeBudgetMs, INTROSPECT_OBJECT_DEADLINE_MS)
            : INTROSPECT_OBJECT_DEADLINE_MS;
        return this.introspectScope.run(
            {
                maxRecords,
                maxParents: INTROSPECT_MAX_PARENTS,
                deadlineMs: Date.now() + timeBudgetMs,
            },
            () => super.DiscoverFieldsViaFetch(companyIntegration, objectName, contextUser, {
                ...opts,
                MaxRecords: maxRecords,
                TimeBudgetMs: timeBudgetMs,
            })
        );
    }

    // ── Abstract REST hooks ──────────────────────────────────────────

    /**
     * Two-step login-for-token. When the credential carries a pre-issued Token (or the OIDC-API-auth token
     * slot) it is used directly; otherwise POST the Login operation with the IAM Key + IAM Password and read
     * the returned AuthToken.Token. Cached for the run. No inline crypto — the "signing" is the vendor's
     * own token exchange over the transport hook.
     */
    protected override async Authenticate(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<RESTAuthContext> {
        this.activePacing = this.readMigrationPacing(companyIntegration);
        if (this.cachedAuth) return this.cachedAuth;
        const creds = await this.loadCredentials(companyIntegration, contextUser);
        const region = this.resolveRegion(companyIntegration, creds);
        const baseURLOverride = this.resolveBaseURLOverride(companyIntegration, creds);
        const explicitHeaderName = creds.AuthHeaderName?.trim();
        const authHeaderName = explicitHeaderName || 'Authorization';
        const authHeaderScheme = creds.AuthHeaderScheme != null ? creds.AuthHeaderScheme.trim() : 'Bearer';

        const token = creds.Token?.trim();
        const wantsLogin = creds.AuthMode === 'Login' || (Boolean(creds.LoginUsername) && Boolean(creds.LoginPassword));

        if (token && !wantsLogin) {
            this.cachedAuth = {
                AuthMode: 'BearerToken',
                Token: token,
                Region: region,
                BaseURLOverride: baseURLOverride ?? undefined,
                AuthHeaderName: authHeaderName,
                AuthHeaderScheme: authHeaderScheme,
            };
            return this.cachedAuth;
        }

        if (wantsLogin) {
            const loginToken = await this.loginForToken(creds, region, baseURLOverride);
            this.cachedAuth = {
                AuthMode: 'Login',
                Token: loginToken,
                IAMKey: creds.IAMKey,
                Region: region,
                BaseURLOverride: baseURLOverride ?? undefined,
                AuthHeaderName: explicitHeaderName || (creds.IAMKey ? 'HLAuthToken' : 'Authorization'),
                AuthHeaderScheme: creds.AuthHeaderScheme != null
                    ? creds.AuthHeaderScheme.trim()
                    : (creds.IAMKey ? '' : 'Bearer'),
            };
            return this.cachedAuth;
        }

        if (creds.IAMKey && creds.IAMPassword) {
            this.cachedAuth = {
                AuthMode: 'IAMHeaders',
                Token: '',
                IAMKey: creds.IAMKey,
                IAMPassword: creds.IAMPassword,
                Region: region,
                BaseURLOverride: baseURLOverride ?? undefined,
                AuthHeaderName: authHeaderName,
                AuthHeaderScheme: authHeaderScheme,
            };
            return this.cachedAuth;
        }

        throw new Error(
            'Higher Logic credential incomplete: provide an IAM Key + IAM Password (direct HLIAMKey/HLPassword headers), ' +
            'a pre-issued Bearer Token, or LoginUsername + LoginPassword with AuthMode="Login".'
        );
    }

    /**
     * Builds authentication headers for the active mode:
     * - `IAMHeaders`: `HLIAMKey` + `HLPassword`
     * - `Login`: `HLAuthToken` (+ `HLIAMKey` when present) or custom configured header
     * - `BearerToken`: `Authorization: Bearer <token>` (or custom `AuthHeaderName`/`AuthHeaderScheme`)
     */
    protected override BuildHeaders(auth: RESTAuthContext): Record<string, string> {
        const ctx = auth as HLTAuthContext;
        if (ctx.AuthMode === 'IAMHeaders' && ctx.IAMKey && ctx.IAMPassword) {
            return {
                HLIAMKey: ctx.IAMKey,
                HLPassword: ctx.IAMPassword,
                'Content-Type': 'application/json',
                'Accept': 'application/json',
            };
        }
        const value = ctx.AuthHeaderScheme.length > 0 ? `${ctx.AuthHeaderScheme} ${ctx.Token}` : ctx.Token;
        const headers: Record<string, string> = {
            [ctx.AuthHeaderName]: value,
            'Content-Type': 'application/json',
            'Accept': 'application/json',
        };
        if (ctx.AuthMode === 'Login' && ctx.IAMKey) {
            headers['HLIAMKey'] = ctx.IAMKey;
        }
        return headers;
    }

    /** HTTP transport (fetch) with AbortController timeout and 429/503 retry backoff. Test subclasses override this to capture requests. */
    protected override async MakeHTTPRequest(
        _auth: RESTAuthContext,
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown
    ): Promise<RESTResponse> {
        const scope = this.introspectScope.getStore();
        for (let attempt = 0; attempt <= DEFAULT_HTTP_MAX_RETRIES; attempt++) {
            let timeoutMs = this.RequestTimeoutMs;
            if (scope) {
                const remaining = scope.deadlineMs - Date.now();
                if (remaining <= 0) {
                    throw new Error(`Higher Logic discovery sample deadline exceeded for ${url}`);
                }
                timeoutMs = Math.min(timeoutMs, remaining);
            }
            const controller = new AbortController();
            const timer = setTimeout(() => controller.abort(), timeoutMs);
            let status: number;
            let respHeaders: Record<string, string>;
            let parsed: unknown = null;
            try {
                const response = await fetch(url, {
                    method,
                    headers,
                    body: body !== undefined ? JSON.stringify(body) : undefined,
                    signal: controller.signal,
                });
                status = response.status;
                respHeaders = {};
                response.headers.forEach((v, k) => { respHeaders[k.toLowerCase()] = v; });
                const text = await response.text();
                if (text.length > 0) {
                    try { parsed = JSON.parse(text); } catch { parsed = text; }
                }
            } finally {
                clearTimeout(timer);
            }

            if ((status === 429 || status === 503) && attempt < DEFAULT_HTTP_MAX_RETRIES) {
                const delayMs = this.computeRetryDelayMs(respHeaders['retry-after'], attempt);
                if (scope && scope.deadlineMs - Date.now() <= delayMs) {
                    return { Status: status, Body: parsed, Headers: respHeaders };
                }
                await this.Sleep(delayMs);
                continue;
            }
            return { Status: status, Body: parsed, Headers: respHeaders };
        }
        throw new Error(`Higher Logic HTTP request exhausted retries for ${url}`);
    }

    /** Parses Retry-After header (seconds or HTTP-date) or falls back to capped exponential backoff. */
    private computeRetryDelayMs(retryAfterHeader: string | undefined, attempt: number): number {
        if (retryAfterHeader) {
            const seconds = Number(retryAfterHeader.trim());
            if (Number.isFinite(seconds) && seconds > 0) {
                return Math.min(Math.round(seconds * 1000), DEFAULT_HTTP_RETRY_MAX_MS);
            }
            const dateMs = Date.parse(retryAfterHeader);
            if (Number.isFinite(dateMs)) {
                const delta = dateMs - Date.now();
                if (delta > 0) return Math.min(delta, DEFAULT_HTTP_RETRY_MAX_MS);
            }
        }
        return Math.min(DEFAULT_HTTP_RETRY_BASE_MS * Math.pow(2, attempt), DEFAULT_HTTP_RETRY_MAX_MS);
    }

    /** Injectable delay seam for metered migration pacing (`minDelayBetweenRequestsMs`). Overridden in unit tests. */
    protected async Sleep(ms: number): Promise<void> {
        if (ms <= 0) return;
        await new Promise<void>(resolve => setTimeout(resolve, ms));
    }

    /**
     * Strips the HelpPage response envelope to the per-object record array. The Community API returns three
     * shapes: a BARE array (e.g. EventRegistrantConcise[]), a `{ RecordCount, <Plural>Data: [...] }` page
     * wrapper (e.g. DiscussionPostPage), or a `{ <Plural>: [...], HasMore…, Next, Previous }` seek envelope.
     * When ResponseDataKey is set it wins; otherwise the array property is auto-detected (the sole/first
     * array-valued property), falling back to a single record wrapped as `[record]`.
     */
    protected override NormalizeResponse(rawBody: unknown, responseDataKey: string | null): Record<string, unknown>[] {
        if (rawBody == null) return [];
        if (Array.isArray(rawBody)) return rawBody as Record<string, unknown>[];
        if (typeof rawBody !== 'object') return [];
        const body = rawBody as Record<string, unknown>;
        if (responseDataKey) {
            const arr = body[responseDataKey];
            if (arr === null) return [];
            if (Array.isArray(arr)) return arr as Record<string, unknown>[];
            const one = body[responseDataKey];
            if (one && typeof one === 'object' && !Array.isArray(one)) return [one as Record<string, unknown>];
        }
        // Auto-detect: the first array-valued property is the record collection (…Data / <Plural>).
        for (const v of Object.values(body)) {
            if (Array.isArray(v)) return v as Record<string, unknown>[];
        }
        // Detect empty/null paginated envelopes (e.g. { Contacts: null, HasMore: false } or { DiscussionPostData: null, RecordCount: 0 }).
        const keys = Object.keys(body);
        const hasEnvelopeSignal =
            keys.some(k => ENVELOPE_COLLECTION_KEYS.has(k) && body[k] === null) ||
            keys.some(k => k.startsWith('HasMore') && typeof body[k] === 'boolean') ||
            (typeof body['RecordCount'] === 'number' && keys.some(k => /Data$/i.test(k) && body[k] === null));
        if (hasEnvelopeSignal) return [];
        // No array property → treat the object itself as a single record (get-one shape).
        return [body];
    }

    /**
     * Envelope-based pagination signal. Higher Logic seek-key responses MAY carry a `HasMore…` boolean and
     * a `Next` cursor; page wrappers carry `RecordCount`. This reads those when present. The primary
     * next-cursor for continuation-token / seek-key / marker schemes is CLIENT-DERIVED from the last record
     * (the envelope echoes no token) — computed in the FetchChanges loop, which OR-combines this envelope
     * signal with a record-count heuristic. currentPage/offset are used for the Offset window.
     */
    protected override ExtractPaginationInfo(
        rawBody: unknown,
        paginationType: PaginationType,
        _currentPage: number,
        currentOffset: number,
        pageSize: number
    ): PaginationState {
        if (!rawBody || typeof rawBody !== 'object') return { HasMore: false };
        const body = rawBody as Record<string, unknown>;
        const total = this.readNumber(body, ['RecordCount', 'TotalRecords', 'TotalCount', 'Count']);

        if (paginationType === 'Offset') {
            const seen = currentOffset + pageSize;
            const hasMore = total != null ? seen < total : false;
            return { HasMore: hasMore, NextOffset: seen, TotalRecords: total ?? undefined };
        }
        if (paginationType === 'Cursor') {
            const nextCursor = this.readString(body, ['Next', 'NextContinuationToken', 'continuationToken', 'ContinuationToken']);
            const hasMoreFlag = this.readBooleanStartsWith(body, 'HasMore');
            if (nextCursor) return { HasMore: true, NextCursor: nextCursor, TotalRecords: total ?? undefined };
            if (hasMoreFlag === true) return { HasMore: true, TotalRecords: total ?? undefined };
            if (hasMoreFlag === false) return { HasMore: false, TotalRecords: total ?? undefined };
            return { HasMore: false, TotalRecords: total ?? undefined };
        }
        return { HasMore: false, TotalRecords: total ?? undefined };
    }

    /**
     * Region-selected base host + `/api` (the `api/v2.0/...` operation prefix = this base + the metadata
     * APIPath `/v2.0/...`). An explicit Configuration/credential BaseURL override (sandbox / mock) wins so
     * the connector can be redirected by data alone. NO tenant-specific host is ever baked in.
     */
    protected override GetBaseURL(companyIntegration: MJCompanyIntegrationEntity, auth: RESTAuthContext): string {
        const ctx = auth as HLTAuthContext;
        if (ctx.BaseURLOverride) return normalizeHigherLogicBaseURL(ctx.BaseURLOverride);
        const host = ctx.Region === 'US' && this.readConfigFlag(companyIntegration, 'useMirrorHost')
            ? US_MIRROR_HOST
            : REGIONAL_HOSTS[ctx.Region];
        return `${host}/api`;
    }

    // ── FetchChanges override — five pagination schemes + opt-in gating + metered pacing + sliding date windows ──

    /**
     * OVERRIDDEN: the Community API is genuinely idiosyncratic for reads — five distinct pagination schemes
     * (`seek-key`, `continuation-token`, `marker-direction`, `offset` over POST `StartRecord`/`EndRecord`, and
     * `query-offset` over GET `firstRecord`/`maxRecords`), opt-in private/social object gating (`InboxMessages`,
     * `SentMessages`, `Friends`, `FriendRequests`), metered migration pacing (`minDelayBetweenRequestsMs`,
     * `maxRequestsPerRun`, `maxWindowsPerRun`), and sliding date-window / lookback slicing (`v1|...` cursor)
     * for legacy capped endpoints (`Events/SearchEvents`, `CommunityMembers` delta updates, and
     * `ResourceLibraryDocuments` lookback + library walk).
     */
    public override async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        const obj = this.GetCachedObject(ctx.CompanyIntegration.IntegrationID, ctx.ObjectName);

        // 1. Opt-in private/social object gate (InboxMessages, SentMessages, Friends, FriendRequests).
        if (this.isPrivateSocialOptInObject(obj) && !this.isPrivateSocialEnabled(ctx.CompanyIntegration, obj.Name)) {
            return {
                Records: [],
                HasMore: false,
                Warnings: [{
                    Code: 'OPT_IN_DISABLED',
                    Message: `"${obj.Name}" is an opt-in private/social object. Set "includePrivateSocialObjects": true in CompanyIntegration.Configuration to include it in sync/migration.`,
                    Data: { object: obj.Name, optInKey: 'includePrivateSocialObjects' },
                }],
            };
        }

        const fields = this.GetCachedFields(obj.ID);
        const pacing = this.readMigrationPacing(ctx.CompanyIntegration);
        this.activePacing = pacing;
        const auth = await this.Authenticate(ctx.CompanyIntegration, ctx.ContextUser) as HLTAuthContext;
        const baseURL = this.GetBaseURL(ctx.CompanyIntegration, auth);
        const headers = this.BuildHeaders(auth);
        const desc = this.describePagination(obj);
        const pkFieldNames = this.pkFieldNames(fields);
        const scopeParams = this.readObjectScopeParams(ctx.CompanyIntegration, obj.Name);
        const wmField = obj.SupportsIncrementalSync ? (obj.IncrementalWatermarkField ?? null) : null;
        const batchLimit = ctx.BatchSize && ctx.BatchSize > 0 ? ctx.BatchSize : Number.MAX_SAFE_INTEGER;
        const maxRecords = this.readMaxRecordsPerObject(ctx.CompanyIntegration);

        // 1b. Write-only and required-param objects that cannot be pulled without explicit scope parameters.
        if (obj.Name === 'ExternalActivity') {
            return {
                Records: [],
                HasMore: false,
                Warnings: [{
                    Code: 'WRITE_ONLY_OBJECT',
                    Message: '"ExternalActivity" is write-only in Higher Logic Community API v2.0 (no list/read endpoint exists); skipping Pull.',
                    Data: { object: obj.Name },
                }],
            };
        }
        if (obj.Name === 'Tags' && (!scopeParams.searchText || scopeParams.searchText.trim().length < 2)) {
            return {
                Records: [],
                HasMore: false,
                Warnings: [{
                    Code: 'REQUIRED_PARAM_MISSING',
                    Message: '"Tags" requires objectParams.Tags.searchText (minimum 2 characters) in CompanyIntegration.Configuration; skipping.',
                    Data: { object: obj.Name, requiredParam: 'searchText' },
                }],
            };
        }
        if ((obj.Name === 'Questions' || obj.Name === 'Answers') && !scopeParams.questionKey && !scopeParams.questionKeys && !scopeParams.afterAnswerKey && !scopeParams.beforeAnswerKey && !ctx.CurrentCursor) {
            return {
                Records: [],
                HasMore: false,
                Warnings: [{
                    Code: 'REQUIRED_PARAM_MISSING',
                    Message: `"${obj.Name}" requires objectParams.${obj.Name}.questionKey (or questionKeys) in CompanyIntegration.Configuration because Higher Logic API v2.0 has no list-all Q&A endpoint; skipping.`,
                    Data: { object: obj.Name, requiredParam: 'questionKey' },
                }],
            };
        }

        // 1c. Resume in-memory sliced `none`-paged or fan-out batches without re-fetching.
        const sliceCacheKey = `${ctx.CompanyIntegration.IntegrationID}:${obj.Name}`;
        if (ctx.CurrentCursor && ctx.CurrentCursor.startsWith('slice|')) {
            const cached = this.sliceCache.get(sliceCacheKey);
            if (cached) {
                const startOffset = Number(ctx.CurrentCursor.slice('slice|'.length)) || 0;
                return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, cached, startOffset, batchLimit, maxRecords, wmField, ctx.WatermarkValue, []);
            }
        } else if (!ctx.CurrentCursor) {
            this.sliceCache.delete(sliceCacheKey);
            this.clearFanOutState(sliceCacheKey);
        }

        // 2. Sliding date-window / parent-scope state machine when configured or resuming a `v1|...` cursor.
        const windowCfg = this.resolveDateWindowConfig(ctx.CompanyIntegration, obj, scopeParams);
        if (windowCfg || (ctx.CurrentCursor && ctx.CurrentCursor.startsWith('v1|'))) {
            return this.fetchDateWindowedChanges(
                ctx, obj, fields, auth, baseURL, headers, desc, pkFieldNames, scopeParams, wmField, pacing,
                windowCfg ?? {}
            );
        }

        // 2a. Resume Contacts IAM community-member fan-out directly without re-calling GetMyContactsPage.
        if (obj.Name === 'Contacts' && ctx.CurrentCursor?.startsWith('fan|')) {
            const fallback = await this.fetchContactsFromCommunities(
                ctx, obj, fields, auth, baseURL, headers, pkFieldNames, pacing, batchLimit, maxRecords, sliceCacheKey
            );
            return fallback ?? { Records: [], HasMore: false };
        }

        // 2b. Multi-call / automatic parent fan-out objects when no explicit single-parent scopeParam is provided.
        const special = await this.tryFetchSpecialOrFanOut(
            ctx, obj, fields, auth, baseURL, headers, pkFieldNames, scopeParams, wmField, pacing, batchLimit, maxRecords, sliceCacheKey
        );
        if (special) return special;

        const pageSize = this.pageSizeForObject(obj, desc.Scheme);
        const minDelayMs = pacing?.minDelayBetweenRequestsMs ?? 0;
        const maxRequests = pacing?.maxRequestsPerRun && pacing.maxRequestsPerRun > 0
            ? pacing.maxRequestsPerRun
            : Number.MAX_SAFE_INTEGER;

        // Decode optional cumulative count suffix (`...|t=<n>`) for MaxRecordsPerObject enforcement across batches.
        let priorEmitted = 0;
        let cursor = ctx.CurrentCursor;
        if (cursor && /\|t=\d+$/.test(cursor)) {
            const idx = cursor.lastIndexOf('|t=');
            priorEmitted = Number(cursor.slice(idx + 3)) || 0;
            cursor = cursor.slice(0, idx) || undefined;
        }
        const effectiveBatchLimit = maxRecords != null
            ? Math.max(0, Math.min(batchLimit, maxRecords - priorEmitted))
            : batchLimit;

        const out: ExternalRecord[] = [];
        const warnings: FetchWarning[] = [];
        let offset = ctx.CurrentOffset ?? 0;
        let hasMore = true;
        let maxWatermark: string | null = null;
        let fullyDrained = true;
        let requestsMade = 0;
        let cappedByMaxRecords = false;

        while (hasMore && out.length < effectiveBatchLimit) {
            if (requestsMade >= maxRequests) {
                fullyDrained = false;
                break;
            }
            if (requestsMade > 0 && minDelayMs > 0) {
                await this.Sleep(minDelayMs);
            }
            const remaining = Math.max(1, effectiveBatchLimit - out.length);
            const reqPageSize = desc.Scheme === 'none' ? pageSize : Math.min(pageSize, remaining);
            const req = this.buildReadRequest(obj, baseURL, desc, cursor, offset, reqPageSize, scopeParams, ctx, wmField);
            const response = await this.MakeHTTPRequest(auth, req.URL, req.Method, headers, req.Body);
            requestsMade++;
            if (response.Status === 403) {
                warnings.push({ Code: 'FORBIDDEN', Message: `"${obj.Name}": HTTP 403 — insufficient API entitlement; skipping.`, Data: { object: obj.Name } });
                hasMore = false;
                break;
            }
            if (response.Status === 404) {
                warnings.push({ Code: 'ENDPOINT_NOT_AVAILABLE', Message: `"${obj.Name}": HTTP 404 — endpoint or module is not enabled on this tenant; skipping.`, Data: { object: obj.Name } });
                hasMore = false;
                break;
            }
            this.assert2xx(response, req.URL, obj.Name);
            const raw = this.NormalizeResponse(response.Body, obj.ResponseDataKey);

            // Optional dual-door merge for FriendRequests (GetFriendRequestsReceived + GetFriendRequestsSent).
            const objCfg = this.parseObjectConfig(obj);
            const secondaryPath = typeof objCfg?.secondaryAPIPath === 'string' ? objCfg.secondaryAPIPath : null;
            if (secondaryPath && scopeParams.includeSent !== 'false' && requestsMade < maxRequests) {
                for (const r of raw) {
                    if (r.Direction == null) r.Direction = 'Received';
                }
                if (minDelayMs > 0) await this.Sleep(minDelayMs);
                const secUrl = this.appendQuery(this.joinURL(baseURL, secondaryPath), scopeParams);
                const secResp = await this.MakeHTTPRequest(auth, secUrl, 'GET', headers);
                requestsMade++;
                if (secResp.Status >= 200 && secResp.Status < 300) {
                    const secRaw = this.NormalizeResponse(secResp.Body, obj.ResponseDataKey);
                    for (const sr of secRaw) {
                        if (sr.Direction == null) sr.Direction = 'Sent';
                        raw.push(sr);
                    }
                }
            }

            // Contacts IAM fallback: GetMyContactsPage returns empty/null for an IAM key (no personal friends);
            // fall back to deduplicated CommunityMembers so Contacts populates with tenant members.
            if (obj.Name === 'Contacts' && raw.length === 0 && requestsMade === 1 && !ctx.CurrentCursor && auth.AuthMode === 'IAMHeaders' && !scopeParams.disableCommunityMemberFallback) {
                const fallback = await this.fetchContactsFromCommunities(
                    ctx, obj, fields, auth, baseURL, headers, pkFieldNames, pacing, batchLimit, maxRecords, sliceCacheKey
                );
                if (fallback) return fallback;
            }

            // Discussions fallback: when GetEligibleDiscussions / GetSubscribedDiscussions return empty,
            // discover distinct DiscussionKeys from recent threads and fetch GetDiscussion per key.
            if (obj.Name === 'Discussions' && raw.length === 0 && requestsMade === 1 && !ctx.CurrentCursor) {
                const fallback = await this.fetchDiscussionsFromThreads(
                    ctx, obj, fields, auth, baseURL, headers, pkFieldNames, pacing, batchLimit, maxRecords, sliceCacheKey
                );
                if (fallback) return fallback;
            }

            if (raw.length === 0) { hasMore = false; break; }

            // For `none`-paged endpoints whose single response exceeds BatchSize or MaxRecordsPerObject,
            // cache all transformed records and slice cleanly so CONNECTOR_UNBOUNDED_BATCH never fires.
            if (desc.Scheme === 'none' && (raw.length > batchLimit || (maxRecords != null && raw.length > maxRecords))) {
                const allRecords = raw.map(r => this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
                this.sliceCache.set(sliceCacheKey, allRecords);
                return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, allRecords, 0, batchLimit, maxRecords, wmField, ctx.WatermarkValue, warnings);
            }

            for (const r of raw) {
                out.push(this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
                maxWatermark = this.trackWatermark(maxWatermark, r, wmField);
            }

            const next = this.computeNextPage(desc, response.Body, raw, obj, pkFieldNames, offset, pageSize);
            // Break on a non-advancing cursor (broken/exhausted paging) to avoid an infinite loop.
            const isOffsetScheme = desc.Scheme === 'offset' || desc.Scheme === 'query-offset';
            if (next.HasMore && !isOffsetScheme && next.NextCursor != null && next.NextCursor === cursor) {
                hasMore = false;
                break;
            }
            hasMore = next.HasMore;
            cursor = next.NextCursor ?? cursor;
            offset = next.NextOffset ?? offset;
            if (hasMore && out.length >= effectiveBatchLimit) { fullyDrained = false; }
        }

        const totalEmitted = priorEmitted + out.length;
        if (maxRecords != null && totalEmitted >= maxRecords && (hasMore || out.length > maxRecords - priorEmitted)) {
            if (out.length > maxRecords - priorEmitted) {
                out.length = Math.max(0, maxRecords - priorEmitted);
            }
            cappedByMaxRecords = true;
            hasMore = false;
            fullyDrained = false;
            warnings.push({
                Code: 'HLT_RECORD_LIMIT_REACHED',
                Message: `${obj.Name} capped at MaxRecordsPerObject=${maxRecords}; marking scan incomplete to prevent orphan deletion.`,
                Data: { object: obj.Name, maxRecords },
            });
        }

        const isOffsetScheme = desc.Scheme === 'offset' || desc.Scheme === 'query-offset';
        const nextCursorOut = hasMore && maxRecords != null && cursor != null
            ? `${cursor}|t=${priorEmitted + out.length}`
            : cursor;
        const result: FetchBatchResult & { SourceTotalRecords?: number } = {
            Records: out,
            HasMore: hasMore,
            NextCursor: nextCursorOut,
            NextOffset: isOffsetScheme ? offset : undefined,
            Warnings: warnings.length > 0 ? warnings : undefined,
        };
        if (cappedByMaxRecords) {
            result.SourceTotalRecords = priorEmitted + out.length + 1;
        }
        // Advance the watermark ONLY on full drain (partial batch resumes from the same point next call).
        if (!hasMore && fullyDrained && wmField && maxWatermark) {
            result.NewWatermarkValue = this.laterWatermark(ctx.WatermarkValue, maxWatermark);
        }
        return result;
    }

    // ── Multi-call & Automatic Parent Fan-Out Helpers ────────────────

    /** Handles objects that require multi-call merging or automatic parent-key fan-out when scopeParams omit a parent key. */
    private async tryFetchSpecialOrFanOut(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        auth: HLTAuthContext,
        baseURL: string,
        headers: Record<string, string>,
        pkFieldNames: string[],
        scopeParams: Record<string, string>,
        wmField: string | null,
        pacing: HLTMigrationPacing | null,
        batchLimit: number,
        maxRecords: number | null,
        sliceCacheKey: string
    ): Promise<FetchBatchResult | null> {
        const minDelayMs = pacing?.minDelayBetweenRequestsMs ?? 0;
        const limitGoal = maxRecords ?? Number.MAX_SAFE_INTEGER;
        const warnings: FetchWarning[] = [];

        // AutomationRuleSchedules: iterate rule schedule types 0..5 when `type` is not pinned.
        if (obj.Name === 'AutomationRuleSchedules' && scopeParams.type == null) {
            const rows = await this.fetchAutomationRuleSchedules(auth, baseURL, headers, minDelayMs, warnings);
            const recs = rows.map(r => this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
            this.sliceCache.set(sliceCacheKey, recs);
            return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, recs, 0, batchLimit, maxRecords, wmField, ctx.WatermarkValue, warnings);
        }

        // RegistrantClasses: fetch Active=true and Active=false when `Active` is not pinned.
        if (obj.Name === 'RegistrantClasses' && scopeParams.Active == null && scopeParams.active == null) {
            const byKey = new Map<string, Record<string, unknown>>();
            for (const activeFlag of ['true', 'false']) {
                if (byKey.size > 0 && minDelayMs > 0) await this.Sleep(minDelayMs);
                const url = this.appendQuery(this.joinURL(baseURL, obj.APIPath), { ...scopeParams, Active: activeFlag });
                const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
                if (resp.Status === 403 || resp.Status === 404) {
                    warnings.push({ Code: resp.Status === 403 ? 'FORBIDDEN' : 'ENDPOINT_NOT_AVAILABLE', Message: `"${obj.Name}": HTTP ${resp.Status}; skipping.` });
                    break;
                }
                this.assert2xx(resp, url, obj.Name);
                for (const r of this.NormalizeResponse(resp.Body, obj.ResponseDataKey)) {
                    const k = this.readRecordString(r, ['RegistrantClassKey', 'Key', 'ID']) ?? JSON.stringify(r);
                    if (!byKey.has(k)) byKey.set(k, r);
                }
            }
            const recs = [...byKey.values()].map(r => this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
            this.sliceCache.set(sliceCacheKey, recs);
            return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, recs, 0, batchLimit, maxRecords, wmField, ctx.WatermarkValue, warnings);
        }

        // EventSessions: extract embedded Sessions from Events when `sessionKey` is not pinned.
        if (obj.Name === 'EventSessions' && !scopeParams.sessionKey) {
            const events = await this.fetchParentEvents(auth, baseURL, headers, minDelayMs);
            const byKey = new Map<string, Record<string, unknown>>();
            for (const ev of events) {
                const sessions = ev.Sessions;
                if (!Array.isArray(sessions)) continue;
                for (const s of sessions) {
                    if (!s || typeof s !== 'object') continue;
                    const rec = s as Record<string, unknown>;
                    const k = this.readRecordString(rec, ['EventSessionKey', 'SessionKey', 'ID']);
                    if (k && !byKey.has(k)) byKey.set(k, { ...rec, EventKey: rec.EventKey ?? ev.EventKey });
                }
            }
            const recs = [...byKey.values()].map(r => this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
            this.sliceCache.set(sliceCacheKey, recs);
            return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, recs, 0, batchLimit, maxRecords, wmField, ctx.WatermarkValue, warnings);
        }

        // CommunityMembers: fan out across Communities with resumable `fan|` cursor & offset pagination.
        if (obj.Name === 'CommunityMembers' && !scopeParams.CommunityKey && !scopeParams.LegacyGroupKey) {
            const communities = await this.fetchParentCommunities(auth, baseURL, headers, minDelayMs);
            const pageSize = this.pageSizeForObject(obj, 'offset');
            const url = this.joinURL(baseURL, obj.APIPath);
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents: communities,
                parentKeyFields: ['CommunityKey'],
                deduplicate: false,
                stampRecord: (r, commKey) => ({ ...r, CommunityKey: r.CommunityKey ?? commKey }),
                fetchPage: (commKey, innerPos) => this.fetchOffsetFanOutPage(
                    auth, headers, obj.Name, url, obj.ResponseDataKey,
                    { ...scopeParams, CommunityKey: commKey }, innerPos, pageSize, false
                ),
            });
        }

        // DiscussionPosts: fan out across DiscussionThreads with resumable `fan|` cursor.
        if (obj.Name === 'DiscussionPosts' && !scopeParams.communityKey && !scopeParams.discussionThreadKey) {
            const threads = await this.fetchParentThreads(auth, baseURL, headers, minDelayMs);
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents: threads,
                parentKeyFields: ['DiscussionThreadKey'],
                fetchPage: (threadKey) => this.fetchSingleGetFanOutPage(
                    auth, headers, obj.Name,
                    this.appendQuery(this.joinURL(baseURL, '/v2.0/Discussions/GetDiscussionPosts'), { discussionThreadKey: threadKey }),
                    null
                ),
            });
        }

        // EventRegistrants: fan out across Events with resumable `fan|` cursor & continuationToken pagination.
        if (obj.Name === 'EventRegistrants' && !scopeParams.calendarEventKey) {
            const events = await this.fetchParentEvents(auth, baseURL, headers, minDelayMs);
            const pageSize = this.pageSizeForObject(obj, 'continuation-token');
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents: events,
                parentKeyFields: ['EventKey'],
                stampRecord: (r, evKey) => ({ ...r, EventKey: r.EventKey ?? evKey }),
                fetchPage: (evKey, innerPos) => {
                    const q: Record<string, string> = { ...scopeParams, calendarEventKey: evKey, maxRecords: String(pageSize) };
                    if (ctx.WatermarkValue && wmField) q.modifiedDateTime = ctx.WatermarkValue;
                    return this.fetchContinuationFanOutPage(
                        auth, headers, obj.Name, this.joinURL(baseURL, obj.APIPath), obj.ResponseDataKey,
                        q, innerPos, pageSize, ['RegistrantKey', ...pkFieldNames]
                    );
                },
            });
        }

        // DocumentAttachments: fan out across ResourceLibraryDocuments with resumable `fan|` cursor.
        if (obj.Name === 'DocumentAttachments' && !scopeParams.documentKey) {
            const docs = await this.fetchParentDocuments(auth, baseURL, headers, minDelayMs);
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents: docs,
                parentKeyFields: ['DocumentKey'],
                fetchPage: (docKey) => this.fetchSingleGetFanOutPage(
                    auth, headers, obj.Name,
                    this.appendQuery(this.joinURL(baseURL, obj.APIPath), { ...scopeParams, documentKey: docKey }),
                    obj.ResponseDataKey
                ),
            });
        }

        // Volunteers: fan out across VolunteerOpportunities with resumable `fan|` cursor.
        if (obj.Name === 'Volunteers' && !scopeParams.volunteerOpportunityKey) {
            const opps = await this.fetchParentVolunteerOpportunities(auth, baseURL, headers, minDelayMs);
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents: opps,
                parentKeyFields: ['VolunteerOpportunityKey'],
                stampRecord: (r, oppKey) => ({ ...r, VolunteerOpportunityKey: r.VolunteerOpportunityKey ?? oppKey }),
                fetchPage: (oppKey) => this.fetchSingleGetFanOutPage(
                    auth, headers, obj.Name,
                    this.appendQuery(this.joinURL(baseURL, obj.APIPath), { ...scopeParams, volunteerOpportunityKey: oppKey }),
                    obj.ResponseDataKey
                ),
            });
        }

        // AutomationRuleContactData: fan out across AutomationRuleSchedules with resumable `fan|` cursor & <=99 page size.
        if (obj.Name === 'AutomationRuleContactData' && !scopeParams.ruleScheduleKey) {
            const rules = await this.fetchAutomationRuleSchedules(auth, baseURL, headers, minDelayMs, warnings);
            const pageSize = Math.min(this.pageSizeForObject(obj, 'continuation-token'), 99);
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents: rules,
                parentKeyFields: ['RuleScheduleKey'],
                fetchPage: (ruleKey, innerPos) => this.fetchContinuationFanOutPage(
                    auth, headers, obj.Name, this.joinURL(baseURL, obj.APIPath), obj.ResponseDataKey,
                    { ...scopeParams, ruleScheduleKey: ruleKey, maxRecords: String(pageSize) },
                    innerPos, pageSize, ['ContactKey', ...pkFieldNames]
                ),
            });
        }

        // Comments & BlogComments: fan out via GET /v2.0/Comments/Get?itemKey=...&limit=50 with resumable `fan|` cursor.
        if ((obj.Name === 'Comments' || obj.Name === 'BlogComments') && !scopeParams.itemKey && !scopeParams.afterCommentKey && !scopeParams.beforeCommentKey) {
            const isBlog = obj.Name === 'BlogComments';
            const parents = isBlog
                ? await this.fetchParentBlogs(auth, baseURL, headers, minDelayMs)
                : await this.fetchParentDocuments(auth, baseURL, headers, minDelayMs);
            const limit = Math.min(batchLimit, 50);
            return this.runResumableFanOut({
                ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey, warnings,
                parents,
                parentKeyFields: isBlog ? ['BlogKey'] : ['DocumentKey'],
                fetchPage: (itemKey) => this.fetchSingleGetFanOutPage(
                    auth, headers, obj.Name,
                    this.appendQuery(this.joinURL(baseURL, '/v2.0/Comments/Get'), { itemKey, limit: String(limit) }),
                    null
                ),
            });
        }

        // Ideas: fan out across IdeaStatuses when ideationStatusKey is not pinned.
        if (obj.Name === 'Ideas' && !scopeParams.ideationStatusKey) {
            const statusesUrl = this.joinURL(baseURL, '/v2.0/Ideation/GetIdeaStatuses');
            const stResp = await this.MakeHTTPRequest(auth, statusesUrl, 'GET', headers);
            if (stResp.Status === 404 || stResp.Status === 403) {
                return {
                    Records: [],
                    HasMore: false,
                    Warnings: [{ Code: stResp.Status === 404 ? 'ENDPOINT_NOT_AVAILABLE' : 'FORBIDDEN', Message: `"${obj.Name}": HTTP ${stResp.Status} from Ideation module; skipping.` }],
                };
            }
            this.assert2xx(stResp, statusesUrl, obj.Name);
            const statuses = this.boundParentsForIntrospect(this.NormalizeResponse(stResp.Body, null));
            const byKey = new Map<string, ExternalRecord>();
            for (const st of statuses) {
                if (byKey.size >= limitGoal) break;
                const stKey = this.readRecordString(st, ['StatusKey']);
                if (!stKey) continue;
                if (minDelayMs > 0) await this.Sleep(minDelayMs);
                const url = this.appendQuery(this.joinURL(baseURL, obj.APIPath), { ideationStatusKey: stKey, numberToReturn: '50' });
                const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
                if (resp.Status === 403 || resp.Status === 404 || resp.Status === 400) continue;
                this.assert2xx(resp, url, obj.Name);
                for (const r of this.NormalizeResponse(resp.Body, obj.ResponseDataKey)) {
                    const rec = this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames);
                    if (rec.ExternalID && !byKey.has(rec.ExternalID)) byKey.set(rec.ExternalID, rec);
                }
            }
            const out = [...byKey.values()];
            this.sliceCache.set(sliceCacheKey, out);
            return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, out, 0, batchLimit, maxRecords, wmField, ctx.WatermarkValue, warnings);
        }

        // IdeaVoters: fan out across Ideas when ideationKey is not pinned.
        if (obj.Name === 'IdeaVoters' && !scopeParams.ideationKey) {
            const statusesUrl = this.joinURL(baseURL, '/v2.0/Ideation/GetIdeaStatuses');
            const stResp = await this.MakeHTTPRequest(auth, statusesUrl, 'GET', headers);
            if (stResp.Status === 404 || stResp.Status === 403) {
                return {
                    Records: [],
                    HasMore: false,
                    Warnings: [{ Code: stResp.Status === 404 ? 'ENDPOINT_NOT_AVAILABLE' : 'FORBIDDEN', Message: `"${obj.Name}": HTTP ${stResp.Status} from Ideation module; skipping.` }],
                };
            }
            this.assert2xx(stResp, statusesUrl, obj.Name);
            const statuses = this.boundParentsForIntrospect(this.NormalizeResponse(stResp.Body, null));
            const ideaKeys = new Set<string>();
            const maxIdeas = this.introspectScope.getStore()?.maxParents;
            for (const st of statuses) {
                if (maxIdeas != null && ideaKeys.size >= maxIdeas) break;
                const stKey = this.readRecordString(st, ['StatusKey']);
                if (!stKey) continue;
                const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/Ideation/GetIdeasByStatus'), { ideationStatusKey: stKey, numberToReturn: '50' });
                const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
                if (resp.Status >= 200 && resp.Status < 300) {
                    for (const idea of this.NormalizeResponse(resp.Body, null)) {
                        const k = this.readRecordString(idea, ['IdeationKey']);
                        if (k) ideaKeys.add(k);
                        if (maxIdeas != null && ideaKeys.size >= maxIdeas) break;
                    }
                }
            }
            const out: ExternalRecord[] = [];
            for (const ideaKey of ideaKeys) {
                if (out.length >= limitGoal) break;
                const url = this.appendQuery(this.joinURL(baseURL, obj.APIPath), { ideationKey: ideaKey });
                const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
                if (resp.Status === 403 || resp.Status === 404 || resp.Status === 400) continue;
                this.assert2xx(resp, url, obj.Name);
                for (const r of this.NormalizeResponse(resp.Body, obj.ResponseDataKey)) {
                    const stamped = { ...r, IdeationKey: r.IdeationKey ?? ideaKey };
                    out.push(this.buildExternalRecord(this.applyTransformPreservingKeys(stamped, obj, fields), obj.Name, pkFieldNames));
                }
            }
            this.sliceCache.set(sliceCacheKey, out);
            return this.buildSlicedBatchResult(sliceCacheKey, obj.Name, out, 0, batchLimit, maxRecords, wmField, ctx.WatermarkValue, warnings);
        }

        return null;
    }

    /** Contacts IAM fallback: pulls deduplicated tenant contacts via Communities -> GetCommunityMembers with resumable `fan|` cursors. */
    private async fetchContactsFromCommunities(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        auth: HLTAuthContext,
        baseURL: string,
        headers: Record<string, string>,
        pkFieldNames: string[],
        pacing: HLTMigrationPacing | null,
        batchLimit: number,
        maxRecords: number | null,
        sliceCacheKey: string
    ): Promise<FetchBatchResult | null> {
        const minDelayMs = pacing?.minDelayBetweenRequestsMs ?? 0;
        const communities = await this.fetchParentCommunities(auth, baseURL, headers, minDelayMs);
        if (communities.length === 0) return null;
        const pageSize = this.pageSizeForObject(obj, 'offset');
        const url = this.joinURL(baseURL, '/v2.0/Communities/GetCommunityMembers');
        const wmField = obj.SupportsIncrementalSync ? (obj.IncrementalWatermarkField ?? null) : null;
        return this.runResumableFanOut({
            ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords, sliceCacheKey,
            warnings: [],
            parents: communities,
            parentKeyFields: ['CommunityKey'],
            deduplicate: true,
            fetchPage: (commKey, innerPos) => this.fetchOffsetFanOutPage(
                auth, headers, obj.Name, url, null,
                { CommunityKey: commKey }, innerPos, pageSize, true
            ),
        });
    }

    /** Clears per-run fan-out caches for a given `${integrationID}:${objectName}` key. */
    private clearFanOutState(cacheKey: string): void {
        this.fanSeenKeys.delete(cacheKey);
        this.fanPendingRecords.delete(cacheKey);
        this.fanMaxWatermark.delete(cacheKey);
    }

    /** Fetches a single-GET fan-out page for one parent key. */
    private async fetchSingleGetFanOutPage(
        auth: HLTAuthContext,
        headers: Record<string, string>,
        objectName: string,
        url: string,
        responseDataKey: string | null
    ): Promise<{ rows: Record<string, unknown>[]; doneWithParent: boolean; nextInnerPos?: string }> {
        const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        if (resp.Status === 403 || resp.Status === 404 || resp.Status === 400) {
            return { rows: [], doneWithParent: true };
        }
        this.assert2xx(resp, url, objectName);
        return { rows: this.NormalizeResponse(resp.Body, responseDataKey), doneWithParent: true };
    }

    /** Fetches one POST offset-paged (`StartRecord`/`EndRecord`) page for a parent key. */
    private async fetchOffsetFanOutPage(
        auth: HLTAuthContext,
        headers: Record<string, string>,
        objectName: string,
        url: string,
        responseDataKey: string | null,
        baseBody: Record<string, unknown>,
        innerPos: string | undefined,
        pageSize: number,
        nonFatalNon2xx: boolean
    ): Promise<{ rows: Record<string, unknown>[]; doneWithParent: boolean; nextInnerPos?: string }> {
        const offset = Number(innerPos) || 0;
        const resp = await this.MakeHTTPRequest(auth, url, 'POST', headers, {
            ...baseBody,
            StartRecord: offset + 1,
            EndRecord: offset + pageSize,
        });
        if (nonFatalNon2xx) {
            if (resp.Status < 200 || resp.Status >= 300) return { rows: [], doneWithParent: true };
        } else {
            if (resp.Status === 403 || resp.Status === 404 || resp.Status === 400) {
                return { rows: [], doneWithParent: true };
            }
            this.assert2xx(resp, url, objectName);
        }
        const raw = this.NormalizeResponse(resp.Body, responseDataKey);
        if (raw.length === 0 || raw.length < pageSize) {
            return { rows: raw, doneWithParent: true };
        }
        return { rows: raw, doneWithParent: false, nextInnerPos: String(offset + raw.length) };
    }

    /** Fetches one GET continuation-token page (`continuationToken`/`maxRecords`) for a parent key. */
    private async fetchContinuationFanOutPage(
        auth: HLTAuthContext,
        headers: Record<string, string>,
        objectName: string,
        basePath: string,
        responseDataKey: string | null,
        baseQuery: Record<string, string>,
        innerPos: string | undefined,
        pageSize: number,
        continuationKeyCandidates: string[]
    ): Promise<{ rows: Record<string, unknown>[]; doneWithParent: boolean; nextInnerPos?: string }> {
        const q: Record<string, string> = { ...baseQuery };
        if (innerPos) q.continuationToken = innerPos;
        const url = this.appendQuery(basePath, q);
        const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        if (resp.Status === 403 || resp.Status === 404 || resp.Status === 400) {
            return { rows: [], doneWithParent: true };
        }
        this.assert2xx(resp, url, objectName);
        const raw = this.NormalizeResponse(resp.Body, responseDataKey);
        if (raw.length === 0 || raw.length < pageSize) {
            return { rows: raw, doneWithParent: true };
        }
        const lastKey = this.readRecordString(raw[raw.length - 1], continuationKeyCandidates);
        if (!lastKey || lastKey === innerPos) {
            return { rows: raw, doneWithParent: true };
        }
        return { rows: raw, doneWithParent: false, nextInnerPos: lastKey };
    }

    /**
     * Executes a parent-key fan-out bounded by request budget, elapsed wall time, `BatchSize`,
     * and `MaxRecordsPerObject`, yielding resumable `fan|<parentIdx>|<tokenOrOffset>|<priorEmitted>` cursors.
     */
    private async runResumableFanOut(opts: {
        ctx: FetchContext;
        obj: MJIntegrationObjectEntity;
        fields: MJIntegrationObjectFieldEntity[];
        pkFieldNames: string[];
        wmField: string | null;
        pacing: HLTMigrationPacing | null;
        batchLimit: number;
        maxRecords: number | null;
        sliceCacheKey: string;
        warnings: FetchWarning[];
        parents: Record<string, unknown>[];
        parentKeyFields: string[];
        deduplicate?: boolean;
        stampRecord?: (row: Record<string, unknown>, parentKey: string) => Record<string, unknown>;
        fetchPage: (parentKey: string, innerPos: string | undefined) => Promise<{
            rows: Record<string, unknown>[];
            doneWithParent: boolean;
            nextInnerPos?: string;
        }>;
    }): Promise<FetchBatchResult> {
        const {
            ctx, obj, fields, pkFieldNames, wmField, pacing, batchLimit, maxRecords,
            sliceCacheKey, warnings, parents, parentKeyFields, stampRecord, fetchPage,
        } = opts;
        const deduplicate = opts.deduplicate ?? true;
        const minDelayMs = pacing?.minDelayBetweenRequestsMs ?? 0;
        const fanBudget = pacing?.maxRequestsPerRun && pacing.maxRequestsPerRun > 0
            ? pacing.maxRequestsPerRun
            : FAN_DEFAULT_REQUEST_BUDGET;
        const startedAt = Date.now();

        let startIdx = 0;
        let resumeInner: string | undefined;
        let priorEmitted = 0;
        if (ctx.CurrentCursor && ctx.CurrentCursor.startsWith('fan|')) {
            const parts = ctx.CurrentCursor.split('|');
            startIdx = Number(parts[1]) || 0;
            priorEmitted = parts.length >= 4 ? (Number(parts[parts.length - 1]) || 0) : 0;
            resumeInner = parts.length >= 4 ? (parts.slice(2, -1).join('|') || undefined) : (parts[2] || undefined);
        } else {
            this.clearFanOutState(sliceCacheKey);
        }

        let seen: Set<string> | null = null;
        if (deduplicate) {
            seen = this.fanSeenKeys.get(sliceCacheKey) ?? new Set<string>();
            this.fanSeenKeys.set(sliceCacheKey, seen);
        }
        const pending = this.fanPendingRecords.get(sliceCacheKey) ?? [];
        let maxWatermark: string | null = this.fanMaxWatermark.get(sliceCacheKey) ?? null;

        const remainingCap = maxRecords != null ? Math.max(0, maxRecords - priorEmitted) : Number.MAX_SAFE_INTEGER;
        const targetLimit = Math.min(batchLimit, remainingCap);
        const out: ExternalRecord[] = [];

        while (pending.length > 0 && out.length < targetLimit) {
            const rec = pending.shift()!;
            out.push(rec);
            if (wmField) maxWatermark = this.trackWatermark(maxWatermark, rec.Fields, wmField);
        }
        if (pending.length === 0) {
            this.fanPendingRecords.delete(sliceCacheKey);
        } else {
            this.fanPendingRecords.set(sliceCacheKey, pending);
        }

        let reqs = 0;
        let nextIdx = startIdx;
        let nextInner: string | undefined = resumeInner;
        let yielded = false;
        let capped = false;

        if (out.length >= targetLimit) {
            const moreDataExists = pending.length > 0 || nextIdx < parents.length;
            if (maxRecords != null && priorEmitted + out.length >= maxRecords && moreDataExists) {
                capped = true;
            } else if (moreDataExists) {
                yielded = true;
            }
        }

        if (!yielded && !capped) {
            for (let i = startIdx; i < parents.length; i++) {
                const parentKey = this.readRecordString(parents[i], parentKeyFields);
                if (!parentKey) {
                    nextIdx = i + 1;
                    nextInner = undefined;
                    continue;
                }
                let innerPos: string | undefined = i === startIdx ? resumeInner : undefined;
                let doneWithParent = false;

                while (!doneWithParent) {
                    if (out.length >= targetLimit) {
                        const moreDataExists = pending.length > 0 || i < parents.length;
                        if (maxRecords != null && priorEmitted + out.length >= maxRecords && moreDataExists) {
                            capped = true;
                        } else if (moreDataExists) {
                            yielded = true;
                            nextIdx = i;
                            nextInner = innerPos;
                        }
                        break;
                    }
                    if (reqs >= fanBudget || (reqs > 0 && Date.now() - startedAt > FAN_BATCH_TIME_BUDGET_MS)) {
                        yielded = true;
                        nextIdx = i;
                        nextInner = innerPos;
                        break;
                    }
                    if (reqs > 0 && minDelayMs > 0) await this.Sleep(minDelayMs);

                    const page = await fetchPage(parentKey, innerPos);
                    reqs++;

                    doneWithParent = page.doneWithParent;
                    if (!doneWithParent) {
                        innerPos = page.nextInnerPos;
                    }

                    for (const r of page.rows) {
                        const stamped = stampRecord ? stampRecord(r, parentKey) : r;
                        const rec = this.buildExternalRecord(this.applyTransformPreservingKeys(stamped, obj, fields), obj.Name, pkFieldNames);
                        if (deduplicate) {
                            if (!rec.ExternalID || seen!.has(rec.ExternalID)) continue;
                            seen!.add(rec.ExternalID);
                        }
                        if (out.length < targetLimit) {
                            out.push(rec);
                            if (wmField) maxWatermark = this.trackWatermark(maxWatermark, rec.Fields, wmField);
                        } else {
                            pending.push(rec);
                        }
                    }

                    if (pending.length > 0) {
                        this.fanPendingRecords.set(sliceCacheKey, pending);
                    }

                    if (out.length >= targetLimit) {
                        const advanceIdx = doneWithParent ? i + 1 : i;
                        const advanceInner = doneWithParent ? undefined : innerPos;
                        const moreDataExists = pending.length > 0 || !doneWithParent || advanceIdx < parents.length;
                        nextIdx = advanceIdx;
                        nextInner = advanceInner;
                        if (maxRecords != null && priorEmitted + out.length >= maxRecords && moreDataExists) {
                            capped = true;
                        } else if (moreDataExists) {
                            yielded = true;
                        }
                        break;
                    }
                }

                if (doneWithParent && !yielded && !capped) {
                    nextIdx = i + 1;
                    nextInner = undefined;
                }
                if (yielded || capped) break;
            }
        }

        const totalEmitted = priorEmitted + out.length;
        const hasMore = !capped && (yielded || pending.length > 0 || nextIdx < parents.length);

        if (hasMore) {
            if (maxWatermark) this.fanMaxWatermark.set(sliceCacheKey, maxWatermark);
        } else {
            this.clearFanOutState(sliceCacheKey);
        }

        if (capped) {
            warnings.push({
                Code: 'HLT_RECORD_LIMIT_REACHED',
                Message: `${obj.Name} capped at MaxRecordsPerObject=${maxRecords}; marking scan incomplete to prevent orphan deletion.`,
                Data: { object: obj.Name, maxRecords },
            });
        }

        const res: FetchBatchResult & { SourceTotalRecords?: number } = {
            Records: out,
            HasMore: hasMore,
            NextCursor: hasMore ? `fan|${nextIdx}|${nextInner ?? ''}|${totalEmitted}` : undefined,
            NewWatermarkValue: !hasMore && !capped && wmField && maxWatermark
                ? this.laterWatermark(ctx.WatermarkValue ?? null, maxWatermark)
                : undefined,
            Warnings: warnings.length > 0 ? warnings : undefined,
        };
        if (capped) res.SourceTotalRecords = totalEmitted + 1;
        return res;
    }

    /** Discussions fallback: discovers unique DiscussionKeys from GetRecentThreads and fetches GetDiscussion per key. */
    private async fetchDiscussionsFromThreads(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        auth: HLTAuthContext,
        baseURL: string,
        headers: Record<string, string>,
        pkFieldNames: string[],
        pacing: HLTMigrationPacing | null,
        batchLimit: number,
        maxRecords: number | null,
        sliceCacheKey: string
    ): Promise<FetchBatchResult | null> {
        const minDelayMs = pacing?.minDelayBetweenRequestsMs ?? 0;
        const limitGoal = maxRecords ?? Number.MAX_SAFE_INTEGER;
        const threads = await this.fetchParentThreads(auth, baseURL, headers, minDelayMs);
        const discKeys = new Set<string>();
        for (const t of threads) {
            const k = this.readRecordString(t, ['DiscussionKey']);
            if (k) discKeys.add(k);
        }
        if (discKeys.size === 0) return null;
        const out: ExternalRecord[] = [];
        let moreAvailable = false;
        for (const dk of discKeys) {
            if (out.length >= limitGoal) { moreAvailable = true; break; }
            if (minDelayMs > 0) await this.Sleep(minDelayMs);
            const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/Discussions/GetDiscussion'), { discussionKey: dk });
            const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
            if (resp.Status < 200 || resp.Status >= 300) continue;
            for (const r of this.NormalizeResponse(resp.Body, null)) {
                out.push(this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
            }
        }
        this.sliceCache.set(sliceCacheKey, out);
        return this.buildSlicedBatchResult(
            sliceCacheKey, obj.Name, out, 0, batchLimit, maxRecords, null, ctx.WatermarkValue, [],
            moreAvailable ? out.length + 1 : undefined
        );
    }

    /** Slices a full cached record array into `BatchSize`-bounded pages and enforces `MaxRecordsPerObject` with orphan safety. */
    private buildSlicedBatchResult(
        cacheKey: string,
        objectName: string,
        allRecords: ExternalRecord[],
        startOffset: number,
        batchLimit: number,
        maxRecords: number | null,
        wmField: string | null,
        existingWatermark: string | null | undefined,
        warnings: FetchWarning[],
        knownSourceTotal?: number
    ): FetchBatchResult {
        const sourceTotal = knownSourceTotal ?? allRecords.length;
        const effectiveTotal = maxRecords != null ? Math.min(allRecords.length, maxRecords) : allRecords.length;
        const end = Math.min(startOffset + batchLimit, effectiveTotal);
        const slice = allRecords.slice(startOffset, end);
        const hasMore = end < effectiveTotal;
        const capped = maxRecords != null && (allRecords.length > maxRecords || (knownSourceTotal != null && knownSourceTotal > maxRecords));

        const outWarnings = [...warnings];
        if (!hasMore) {
            this.sliceCache.delete(cacheKey);
            if (capped) {
                outWarnings.push({
                    Code: 'HLT_RECORD_LIMIT_REACHED',
                    Message: `${objectName} capped at MaxRecordsPerObject=${maxRecords} (${sourceTotal} available); marking scan incomplete to prevent orphan deletion.`,
                    Data: { object: objectName, maxRecords, sourceTotal },
                });
            }
        }

        let maxWatermark: string | null = null;
        if (!hasMore && !capped && wmField) {
            for (const r of allRecords) {
                maxWatermark = this.trackWatermark(maxWatermark, r.Fields, wmField);
            }
        }

        const result: FetchBatchResult & { SourceTotalRecords?: number } = {
            Records: slice,
            HasMore: hasMore,
            NextCursor: hasMore ? `slice|${end}` : undefined,
            NewWatermarkValue: !hasMore && !capped && wmField && maxWatermark ? this.laterWatermark(existingWatermark ?? null, maxWatermark) : undefined,
            Warnings: outWarnings.length > 0 ? outWarnings : undefined,
        };
        if (!hasMore && capped) {
            result.SourceTotalRecords = Math.max(sourceTotal, effectiveTotal + 1);
        }
        return result;
    }

    private async fetchAutomationRuleSchedules(
        auth: HLTAuthContext,
        baseURL: string,
        headers: Record<string, string>,
        minDelayMs: number,
        warnings: FetchWarning[]
    ): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:AutomationRuleSchedules`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        const byKey = new Map<string, Record<string, unknown>>();
        for (const t of [0, 1, 2, 3, 4, 5]) {
            if (t > 0 && minDelayMs > 0) await this.Sleep(minDelayMs);
            const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/AutomationRules/GetActiveRulesByType'), { type: String(t) });
            const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
            if (resp.Status === 403 || resp.Status === 404) {
                if (t === 0) warnings.push({ Code: resp.Status === 403 ? 'FORBIDDEN' : 'ENDPOINT_NOT_AVAILABLE', Message: `"AutomationRuleSchedules": HTTP ${resp.Status}; skipping.` });
                continue;
            }
            if (resp.Status < 200 || resp.Status >= 300) continue;
            for (const r of this.NormalizeResponse(resp.Body, null)) {
                const k = this.readRecordString(r, ['RuleScheduleKey']) ?? JSON.stringify(r);
                if (!byKey.has(k)) byKey.set(k, r);
            }
        }
        const rows = [...byKey.values()];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    private boundParentsForIntrospect(rows: Record<string, unknown>[]): Record<string, unknown>[] {
        const scope = this.introspectScope.getStore();
        return scope ? rows.slice(0, scope.maxParents) : rows;
    }

    private async fetchParentCommunities(auth: HLTAuthContext, baseURL: string, headers: Record<string, string>, minDelayMs: number): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:Communities`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        if (minDelayMs > 0) await this.Sleep(minDelayMs);
        const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/Communities/GetViewableCommunities'), { includeStatistics: 'false' });
        const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        const rows = resp.Status >= 200 && resp.Status < 300 ? this.NormalizeResponse(resp.Body, null) : [];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    private async fetchParentThreads(auth: HLTAuthContext, baseURL: string, headers: Record<string, string>, minDelayMs: number): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:DiscussionThreads`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        if (minDelayMs > 0) await this.Sleep(minDelayMs);
        const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/Discussions/GetRecentThreads'), { maxToRetrieve: '100' });
        const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        const rows = resp.Status >= 200 && resp.Status < 300 ? this.NormalizeResponse(resp.Body, null) : [];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    private async fetchParentEvents(auth: HLTAuthContext, baseURL: string, headers: Record<string, string>, minDelayMs: number): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:Events`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        if (minDelayMs > 0) await this.Sleep(minDelayMs);
        const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/Events/SearchCurrentAndFutureEvents'), { includePastEvents: 'true', maxRecords: '200' });
        const resp = await this.MakeHTTPRequest(auth, url, 'POST', headers, {});
        const rows = resp.Status >= 200 && resp.Status < 300 ? this.NormalizeResponse(resp.Body, null) : [];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    private async fetchParentDocuments(auth: HLTAuthContext, baseURL: string, headers: Record<string, string>, minDelayMs: number): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:ResourceLibraryDocuments`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        if (minDelayMs > 0) await this.Sleep(minDelayMs);
        const url = this.joinURL(baseURL, '/v2.0/ResourceLibrary/GetLibraryDocuments');
        const resp = await this.MakeHTTPRequest(auth, url, 'POST', headers, { DaysBack: 3650, IncludeStaff: true, MaxRecords: 200 });
        const rows = resp.Status >= 200 && resp.Status < 300 ? this.NormalizeResponse(resp.Body, null) : [];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    private async fetchParentVolunteerOpportunities(auth: HLTAuthContext, baseURL: string, headers: Record<string, string>, minDelayMs: number): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:VolunteerOpportunities`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        if (minDelayMs > 0) await this.Sleep(minDelayMs);
        const url = this.joinURL(baseURL, '/v2.0/Volunteer/GetVolunteerOpportunityList');
        const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        const rows = resp.Status >= 200 && resp.Status < 300 ? this.NormalizeResponse(resp.Body, null) : [];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    private async fetchParentBlogs(auth: HLTAuthContext, baseURL: string, headers: Record<string, string>, minDelayMs: number): Promise<Record<string, unknown>[]> {
        const cacheKey = `${baseURL}:Blogs`;
        const cached = this.parentCache.get(cacheKey);
        if (cached) return this.boundParentsForIntrospect(cached);
        if (minDelayMs > 0) await this.Sleep(minDelayMs);
        const url = this.appendQuery(this.joinURL(baseURL, '/v2.0/Blogs/GetBlogEntriesByGrouping'), { groupingType: 'most_recent', maxRecords: '100' });
        const resp = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        const rows = resp.Status >= 200 && resp.Status < 300 ? this.NormalizeResponse(resp.Body, null) : [];
        this.parentCache.set(cacheKey, rows);
        return this.boundParentsForIntrospect(rows);
    }

    /** Reads optional positive integer `MaxRecordsPerObject` from `CompanyIntegration.Configuration` (capped during discovery sampling). */
    private readMaxRecordsPerObject(companyIntegration: MJCompanyIntegrationEntity): number | null {
        const scope = this.introspectScope.getStore();
        let configured: number | null = null;
        if (companyIntegration.Configuration) {
            try {
                const cfg = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
                const raw = cfg.MaxRecordsPerObject ?? cfg.maxRecordsPerObject;
                const num = typeof raw === 'number' ? raw : typeof raw === 'string' ? Number(raw) : NaN;
                configured = Number.isFinite(num) && num > 0 ? Math.floor(num) : null;
            } catch {
                configured = null;
            }
        }
        if (scope) {
            return configured != null ? Math.min(configured, scope.maxRecords) : scope.maxRecords;
        }
        return configured;
    }

    /** Object-aware page size respecting vendor per-endpoint limits (AutomationRuleContactData < 100, Comments/Answers <= 50). */
    private pageSizeForObject(obj: MJIntegrationObjectEntity, scheme: PageScheme): number {
        const base = this.pageSizeForScheme(scheme);
        if (obj.Name === 'AutomationRuleContactData') return Math.min(base, 99);
        if (obj.Name === 'Comments' || obj.Name === 'BlogComments' || obj.Name === 'Answers') return Math.min(base, 50);
        return base;
    }

    // ── Sliding Date-Window & Parent-Scope Execution ─────────────────

    /**
     * Executes a stateful sliding date-window / parent-scope harvest using the `v1|<Today>|<From>|<To>|<InnerPos>|<ScopeKey>`
     * cursor. Supports adaptive window bisection when a multi-day slice hits `capThreshold`, plus metered
     * `maxRequestsPerRun`, `maxWindowsPerRun`, and `checkpointPerWindow` controls.
     */
    private async fetchDateWindowedChanges(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        auth: HLTAuthContext,
        baseURL: string,
        headers: Record<string, string>,
        desc: PaginationDescriptor,
        pkFieldNames: string[],
        scopeParams: Record<string, string>,
        wmField: string | null,
        pacing: HLTMigrationPacing | null,
        windowCfg: HLTDateWindowConfig
    ): Promise<FetchBatchResult> {
        const batchLimit = ctx.BatchSize && ctx.BatchSize > 0 ? ctx.BatchSize : Number.MAX_SAFE_INTEGER;
        const minDelayMs = pacing?.minDelayBetweenRequestsMs ?? 0;
        const maxRequests = pacing?.maxRequestsPerRun && pacing.maxRequestsPerRun > 0
            ? pacing.maxRequestsPerRun
            : Number.MAX_SAFE_INTEGER;
        const maxWindows = pacing?.maxWindowsPerRun && pacing.maxWindowsPerRun > 0
            ? pacing.maxWindowsPerRun
            : Number.MAX_SAFE_INTEGER;
        const checkpointPerWindow = pacing?.checkpointPerWindow === true;

        const scopeKeys = windowCfg.scopeKeys && windowCfg.scopeKeys.length > 0 ? windowCfg.scopeKeys : [''];
        const scopeParamName = windowCfg.scopeParamName ?? 'libraryKey';
        const parsedCursor = parseWindowCursor(ctx.CurrentCursor);
        const today = parsedCursor?.Today ?? toISODate(new Date());
        let currentScopeIdx = parsedCursor?.ScopeKey ? Math.max(0, scopeKeys.indexOf(parsedCursor.ScopeKey)) : 0;
        let currentScopeKey = scopeKeys[currentScopeIdx] ?? '';
        let window: HLTDateWindow = parsedCursor
            ? { From: parsedCursor.From, To: parsedCursor.To }
            : initialDateWindow(windowCfg, ctx.WatermarkValue, today);
        let innerPos = parsedCursor?.InnerPos ?? '0';

        const out: ExternalRecord[] = [];
        const warnings: FetchWarning[] = [];
        let requestsMade = 0;
        let windowsCompleted = 0;
        let lastCompletedWindowTo: string | null = null;
        let maxWatermark: string | null = null;
        let hasMore = true;

        const capLimit = windowCfg.capLimit ?? 500;
        const capThreshold = windowCfg.capThreshold ?? capLimit;
        const fromParam = windowCfg.fromParam ?? 'StartDate';
        const toParam = windowCfg.toParam ?? 'EndDate';
        const capParam = windowCfg.capParam ?? 'MaxRecords';
        const targetPath = windowCfg.windowAPIPath ?? obj.APIPath;
        const method = windowCfg.windowMethod ?? desc.ReadMethod;

        while (hasMore && out.length < batchLimit) {
            if (requestsMade >= maxRequests || windowsCompleted >= maxWindows) {
                break;
            }
            if (requestsMade > 0 && minDelayMs > 0) {
                await this.Sleep(minDelayMs);
            }

            const effectiveScope: Record<string, string> = { ...scopeParams };
            if (currentScopeKey.length > 0) {
                effectiveScope[scopeParamName] = currentScopeKey;
            }

            const req = this.buildWindowedReadRequest(
                baseURL, targetPath, method, desc, window, innerPos, capLimit, fromParam, toParam, capParam, effectiveScope, obj
            );
            const response = await this.MakeHTTPRequest(auth, req.URL, req.Method, headers, req.Body);
            requestsMade++;

            if (response.Status === 403) {
                warnings.push({ Code: 'FORBIDDEN', Message: `"${obj.Name}": HTTP 403 — insufficient API entitlement; skipping.`, Data: { object: obj.Name } });
                hasMore = false;
                break;
            }
            this.assert2xx(response, req.URL, obj.Name);
            const raw = this.NormalizeResponse(response.Body, obj.ResponseDataKey);

            // Adaptive window bisection: if a single-page capped endpoint returns >= capThreshold rows across a
            // multi-day window, bisect the window into a narrower date range and re-query before emitting rows.
            if (desc.Scheme === 'none' && raw.length >= capThreshold) {
                const bisected = bisectDateWindow(window);
                if (bisected) {
                    warnings.push({
                        Code: 'WINDOW_BISECTED',
                        Message: `"${obj.Name}": window [${window.From}, ${window.To}] returned ${raw.length} rows (>= cap ${capThreshold}); bisecting to [${bisected.From}, ${bisected.To}].`,
                        Data: { object: obj.Name, originalFrom: window.From, originalTo: window.To, bisectedTo: bisected.To },
                    });
                    window = bisected;
                    innerPos = '0';
                    continue;
                } else {
                    warnings.push({
                        Code: 'WINDOW_CAP_REACHED',
                        Message: `"${obj.Name}": single-day window [${window.From}, ${window.To}] returned ${raw.length} rows (at cap ${capThreshold}).`,
                        Data: { object: obj.Name, date: window.From, count: raw.length },
                    });
                }
            }

            for (const r of raw) {
                out.push(this.buildExternalRecord(this.applyTransformPreservingKeys(r, obj, fields), obj.Name, pkFieldNames));
                maxWatermark = this.trackWatermark(maxWatermark, r, wmField);
            }

            // Check inner pagination within the current window (when the windowed endpoint also pages).
            const innerOffset = Number.isInteger(Number(innerPos)) ? Number(innerPos) : 0;
            const pageSize = this.pageSizeForScheme(desc.Scheme);
            const nextInner = desc.Scheme === 'none'
                ? { HasMore: false }
                : this.computeNextPage(desc, response.Body, raw, obj, pkFieldNames, innerOffset, pageSize);

            if (nextInner.HasMore) {
                const nextPos = (desc.Scheme === 'offset' || desc.Scheme === 'query-offset')
                    ? String(nextInner.NextOffset ?? (innerOffset + raw.length))
                    : String(nextInner.NextCursor ?? innerPos);
                if (nextPos !== innerPos) {
                    innerPos = nextPos;
                    continue;
                }
            }

            // Current window is fully drained! Advance to the next window (or next parent scope key).
            lastCompletedWindowTo = window.To;
            windowsCompleted++;
            innerPos = '0';

            const nextWin = nextDateWindow(window, windowCfg, today);
            if (nextWin) {
                window = nextWin;
                if (checkpointPerWindow) {
                    break;
                }
            } else if (currentScopeIdx + 1 < scopeKeys.length) {
                currentScopeIdx++;
                currentScopeKey = scopeKeys[currentScopeIdx];
                window = initialDateWindow(windowCfg, ctx.WatermarkValue, today);
                if (checkpointPerWindow) {
                    break;
                }
            } else {
                hasMore = false;
                break;
            }
        }

        const nextCursor = hasMore
            ? formatWindowCursor({ Today: today, From: window.From, To: window.To, InnerPos: innerPos, ScopeKey: currentScopeKey })
            : undefined;

        const result: FetchBatchResult = {
            Records: out,
            HasMore: hasMore,
            NextCursor: nextCursor,
            Warnings: warnings.length > 0 ? warnings : undefined,
        };

        // Advance watermark on full drain OR on a completed window boundary when checkpointing.
        const candidateWatermark = maxWatermark ?? lastCompletedWindowTo;
        if (candidateWatermark && (!hasMore || lastCompletedWindowTo != null)) {
            result.NewWatermarkValue = this.laterWatermark(ctx.WatermarkValue, candidateWatermark);
        }
        return result;
    }

    /** Builds the HTTP request for a single date-windowed slice. */
    private buildWindowedReadRequest(
        baseURL: string,
        apiPath: string,
        method: 'GET' | 'POST',
        desc: PaginationDescriptor,
        window: HLTDateWindow,
        innerPos: string,
        capLimit: number,
        fromParam: string,
        toParam: string,
        capParam: string,
        scopeParams: Record<string, string>,
        obj: MJIntegrationObjectEntity
    ): { URL: string; Method: 'GET' | 'POST'; Body?: unknown } {
        const path = this.joinURL(baseURL, apiPath);
        const offset = Number.isInteger(Number(innerPos)) ? Number(innerPos) : 0;
        const pageSize = this.pageSizeForScheme(desc.Scheme);

        // Special handling for ResourceLibraryDocuments (`DaysBack` integer lookback param).
        const usesDaysBack = /^DaysBack$/i.test(fromParam) || obj.Name === 'ResourceLibraryDocuments';

        if (method === 'POST') {
            const body: Record<string, unknown> = { ...scopeParams };
            if (usesDaysBack) {
                body.DaysBack = daysBetween(window.From, window.To);
                body[capParam] = capLimit;
            } else {
                body[fromParam] = window.From;
                body[toParam] = window.To;
                if (capParam) body[capParam] = capLimit;
            }
            if (desc.Scheme === 'offset') {
                body.StartRecord = offset + 1;
                body.EndRecord = offset + pageSize;
            } else if (desc.Scheme === 'marker-direction') {
                if (innerPos && innerPos !== '0') body.Marker = innerPos;
                body.Direction = 'down';
                body.NumberToReturn = pageSize;
            }
            return { URL: path, Method: 'POST', Body: body };
        }

        const query: Record<string, string> = {
            ...scopeParams,
            [fromParam]: window.From,
            [toParam]: window.To,
        };
        if (capParam) query[capParam] = String(capLimit);
        if (desc.Scheme === 'query-offset') {
            query.firstRecord = String(offset);
            query.maxRecords = String(pageSize);
        } else if (desc.Scheme === 'seek-key') {
            const afterParam = desc.Params.find(p => /^after.+Key$/i.test(p));
            if (afterParam && innerPos && innerPos !== '0') query[afterParam] = innerPos;
            query.limit = String(pageSize);
        } else if (desc.Scheme === 'continuation-token') {
            if (innerPos && innerPos !== '0') query.continuationToken = innerPos;
            query.maxRecords = String(pageSize);
        }
        return { URL: this.appendQuery(path, query), Method: 'GET' };
    }

    // ── Pagination internals ─────────────────────────────────────────

    /** Derives the per-IO pagination scheme + params + read verb from Configuration.paginationDetail/accessPath. */
    private describePagination(obj: MJIntegrationObjectEntity): PaginationDescriptor {
        const cfg = this.parseObjectConfig(obj);
        const detail = (cfg?.paginationDetail ?? null) as { params?: unknown } | null;
        const params = Array.isArray(detail?.params) ? (detail!.params as unknown[]).filter((p): p is string => typeof p === 'string') : [];
        const declaredReadMethod = this.readNestedString(cfg, ['accessPath', 'readMethod']);

        let scheme: PageScheme = 'none';
        if (obj.SupportsPagination && obj.PaginationType !== 'None') {
            if (params.some(p => /^StartRecord$/i.test(p)) && params.some(p => /^EndRecord$/i.test(p))) scheme = 'offset';
            else if (params.some(p => /^firstRecord$/i.test(p)) && params.some(p => /^maxRecords$/i.test(p))) scheme = 'query-offset';
            else if (params.some(p => /^Marker$/i.test(p)) && params.some(p => /^Direction$/i.test(p))) scheme = 'marker-direction';
            else if (params.some(p => /^continuationToken$/i.test(p))) scheme = 'continuation-token';
            else if (params.some(p => /^after.+Key$/i.test(p))) scheme = 'seek-key';
            else scheme = 'none';
        }
        const readMethod: 'GET' | 'POST' =
            declaredReadMethod?.toUpperCase() === 'POST'
            || scheme === 'offset'
            || scheme === 'marker-direction'
            || obj.Name === 'ResourceLibraryDocuments'
            || /\/Events\/Search(CurrentAndFuture)?Events$/i.test(obj.APIPath)
            || /\/Blogs\/GetLatestEntries$/i.test(obj.APIPath)
                ? 'POST'
                : 'GET';
        return { Scheme: scheme, Params: params, ReadMethod: readMethod };
    }

    /** Builds one paginated read request (URL + method + optional POST body) for the current page. */
    private buildReadRequest(
        obj: MJIntegrationObjectEntity,
        baseURL: string,
        desc: PaginationDescriptor,
        cursor: string | undefined,
        offset: number,
        pageSize: number,
        scopeParams: Record<string, string>,
        ctx: FetchContext,
        wmField: string | null
    ): { URL: string; Method: 'GET' | 'POST'; Body?: unknown } {
        const path = this.joinURL(baseURL, obj.APIPath);
        const watermark = wmField ? (ctx.WatermarkValue ?? undefined) : undefined;

        if (desc.ReadMethod === 'POST') {
            const body: Record<string, unknown> = { ...scopeParams };
            if (desc.Scheme === 'offset') {
                body.StartRecord = offset + 1;
                body.EndRecord = offset + pageSize;
            } else if (desc.Scheme === 'marker-direction') {
                if (cursor) body.Marker = cursor;
                body.Direction = 'down';
                body.NumberToReturn = pageSize;
            } else if (obj.Name === 'ResourceLibraryDocuments') {
                // ResourceLibrary/GetLibraryDocuments defaults to DaysBack=30, MaxRecords=10 unless overridden.
                if (body.DaysBack == null) {
                    const startDate = this.readConfigString(ctx.CompanyIntegration, 'startDate');
                    body.DaysBack = startDate ? daysBetween(startDate, toISODate(new Date())) : 3650;
                }
                if (body.IncludeStaff == null) {
                    body.IncludeStaff = true;
                }
                if (body.MaxRecords == null) {
                    body.MaxRecords = Math.max(pageSize, 500);
                }
            } else if (/\/Events\/SearchCurrentAndFutureEvents$/i.test(obj.APIPath)) {
                const url = this.appendQuery(path, {
                    includePastEvents: scopeParams.includePastEvents ?? 'true',
                    maxRecords: String(Math.max(pageSize, 200)),
                });
                return { URL: url, Method: 'POST', Body: body };
            }
            return { URL: path, Method: 'POST', Body: body };
        }

        // GET — query params.
        const query: Record<string, string> = { ...scopeParams };
        if (obj.Name === 'Blogs' && /\/GetBlogEntriesByGrouping$/i.test(obj.APIPath) && !query.groupingType) {
            query.groupingType = 'most_recent';
        }
        if (obj.Name === 'Communities' && /\/GetViewableCommunities$/i.test(obj.APIPath) && query.includeStatistics == null) {
            query.includeStatistics = 'true';
        }
        if (desc.Scheme === 'seek-key') {
            const afterParam = desc.Params.find(p => /^after.+Key$/i.test(p));
            if (afterParam && cursor) query[afterParam] = cursor;
            query.limit = String(pageSize);
        } else if (desc.Scheme === 'continuation-token') {
            if (cursor) query.continuationToken = cursor;
            query.maxRecords = String(pageSize);
        } else if (desc.Scheme === 'query-offset') {
            query.firstRecord = String(offset);
            query.maxRecords = String(pageSize);
        } else {
            // None: apply a cap param when the operation documents one (from the accepted door_args).
            const capParam = this.objectDoorArgs(obj).find(p => /^(maxRecords|maxResults|maxToRetrieve|numberToReturn)$/i.test(p));
            if (capParam && query[capParam] == null) query[capParam] = String(pageSize);
        }
        // Server-side incremental: EventRegistrants documents a real `modifiedDateTime` watermark param.
        if (watermark && wmField && this.objectDoorArgs(obj).some(a => /^modifiedDateTime$/i.test(a))) {
            query.modifiedDateTime = watermark;
        }
        return { URL: this.appendQuery(path, query), Method: 'GET' };
    }

    /** Computes the next page's cursor/offset + whether more remain, combining the envelope signal with the record-derived cursor. */
    private computeNextPage(
        desc: PaginationDescriptor,
        rawBody: unknown,
        records: Record<string, unknown>[],
        obj: MJIntegrationObjectEntity,
        pkFieldNames: string[],
        offset: number,
        pageSize: number
    ): PaginationState {
        if (desc.Scheme === 'none') return { HasMore: false };

        const envelope = this.ExtractPaginationInfo(rawBody, obj.PaginationType, 1, offset, pageSize);
        if (desc.Scheme === 'offset' || desc.Scheme === 'query-offset') {
            const full = records.length >= pageSize;
            return { HasMore: envelope.HasMore || full, NextOffset: offset + records.length };
        }

        // Cursor family — the next token is the last record's key field (envelope echoes none).
        const derived = this.lastRecordCursor(desc, records, pkFieldNames);
        const full = records.length >= pageSize;
        const nextCursor = envelope.NextCursor ?? derived;
        const hasMore = (envelope.HasMore || full) && nextCursor != null;
        return { HasMore: hasMore, NextCursor: nextCursor };
    }

    /** Derives the continuation cursor VALUE from the last record per scheme (seek-key / continuation / marker). */
    private lastRecordCursor(
        desc: PaginationDescriptor,
        records: Record<string, unknown>[],
        pkFieldNames: string[]
    ): string | undefined {
        if (records.length === 0) return undefined;
        const last = records[records.length - 1];
        if (desc.Scheme === 'marker-direction') return this.readRecordString(last, ['Marker']);
        if (desc.Scheme === 'seek-key') {
            const afterParam = desc.Params.find(p => /^after.+Key$/i.test(p));
            const keyName = afterParam ? afterParam.replace(/^after/i, '') : undefined; // afterContactKey → ContactKey
            const candidates = [keyName, ...pkFieldNames].filter((k): k is string => !!k);
            return this.readRecordString(last, candidates);
        }
        // continuation-token — the object's PK field is the documented first-field continuation key.
        return this.readRecordString(last, pkFieldNames);
    }

    /** Per-scheme default page size. */
    protected pageSizeForScheme(scheme: PageScheme): number {
        switch (scheme) {
            case 'seek-key': return DEFAULT_SEEK_LIMIT;
            case 'continuation-token': return DEFAULT_CONTINUATION_MAX;
            case 'marker-direction': return DEFAULT_MARKER_COUNT;
            case 'offset':
            case 'query-offset': return DEFAULT_OFFSET_WINDOW;
            default: return DEFAULT_SEEK_LIMIT;
        }
    }

    // ── Auth internals ───────────────────────────────────────────────

    /** POSTs the Login operation and reads the returned AuthToken.Token. */
    private async loginForToken(creds: HLTCredentials, region: HLTRegion, baseURLOverride: string | null): Promise<string> {
        const loginUser = creds.LoginUsername || creds.IAMKey;
        const loginPass = creds.LoginPassword || creds.IAMPassword;
        if (!loginUser || !loginPass) {
            throw new Error(
                'Higher Logic credential incomplete: provide LoginUsername + LoginPassword (or IAMKey + IAMPassword), ' +
                'or a pre-issued Token. SSO (SAML/OIDC/OAuth2-code) is end-user login and is NOT the connector auth path.'
            );
        }
        const host = baseURLOverride ? normalizeHigherLogicBaseURL(baseURLOverride) : `${REGIONAL_HOSTS[region]}/api`;
        const url = this.joinURL(host, LOGIN_PATH);
        const headers: Record<string, string> = { 'Content-Type': 'application/json', 'Accept': 'application/json' };
        if (creds.IAMKey) {
            headers['HLIAMKey'] = creds.IAMKey;
        }
        const preAuth: HLTAuthContext = {
            AuthMode: 'Login',
            Token: '',
            IAMKey: creds.IAMKey,
            Region: region,
            AuthHeaderName: 'Authorization',
            AuthHeaderScheme: 'Bearer',
        };
        const response = await this.MakeHTTPRequest(preAuth, url, 'POST', headers, {
            Username: loginUser,
            Password: loginPass,
        });
        if (response.Status < 200 || response.Status >= 300) {
            throw new Error(`Higher Logic Login failed: HTTP ${response.Status}. Check credentials, HLIAMKey, and region.`);
        }
        const token = this.readTokenFromLogin(response.Body);
        if (!token) {
            throw new Error('Higher Logic Login returned HTTP 2xx but no AuthToken.Token was present in the response body.');
        }
        return token;
    }

    /** Reads the AuthToken.Token (or a bare `Token`) from a Login response body. */
    private readTokenFromLogin(body: unknown): string | undefined {
        if (!body || typeof body !== 'object') return undefined;
        const b = body as Record<string, unknown>;
        const direct = this.readString(b, ['Token', 'token', 'AuthToken', 'authToken', 'AccessToken', 'accessToken']);
        if (direct) return direct;
        const nested = b.AuthToken ?? b.authToken;
        if (nested && typeof nested === 'object') {
            return this.readString(nested as Record<string, unknown>, ['Token', 'token']);
        }
        return undefined;
    }

    /** Resolves the tenant region from Configuration/credential; defaults to US. */
    private resolveRegion(companyIntegration: MJCompanyIntegrationEntity, creds: HLTCredentials): HLTRegion {
        const raw = (this.readConfigString(companyIntegration, 'region') ?? creds.Region ?? 'US').toString().trim().toLowerCase();
        return raw === 'canada' || raw === 'ca' ? 'Canada' : 'US';
    }

    /** Reads an explicit full base-URL override from Configuration/credential (sandbox / mock). */
    private resolveBaseURLOverride(companyIntegration: MJCompanyIntegrationEntity, creds: HLTCredentials): string | null {
        const raw = this.readConfigString(companyIntegration, 'BaseURL') ?? this.readConfigString(companyIntegration, 'baseURL') ?? creds.BaseURL;
        if (raw && /^https?:\/\//i.test(raw.trim())) return raw.trim();
        return null;
    }

    // ── CRUD ──────────────────────────────────────────────────────────
    //
    // Update / Delete / Get use the INHERITED generic per-operation path (the per-IO Update*/Delete* columns +
    // the base's {id} path substitution / body-ID handling). CreateRecord is overridden ONLY to substitute
    // PARENT template vars into the create path (the base doesn't fill `{parent}`/`{blogKey}`/…), preserving
    // the wrapped/flat body build and the loud-on-empty-id BuildCreatedResult contract.

    /**
     * OVERRIDDEN for one idiosyncrasy: nested create paths carry parent template vars filled from the
     * record's own attributes (e.g. `/v2.0/Blogs/AddComment?blogKey={parent}`,
     * `/v2.0/ResourceLibrary/PostDocument?libraryKey={parent}`, the join-key vars on
     * `/v2.0/Volunteer/VolunteerForOpportunity?volunteerOpportunityKey={volunteerOpportunityKey}`). Everything
     * else matches the generic path. Action-style creates whose IDLocation is `n/a` (a join with no returned
     * record id) derive their identity from the join-key attributes so BuildCreatedResult still succeeds
     * honestly rather than failing on an empty id. Multipart ResourceLibrary uploads are best-effort here
     * (RequiresLiveVerification).
     */
    public override async CreateRecord(ctx: CreateRecordContext): Promise<CRUDResult> {
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const obj = this.GetCachedObject(ci.IntegrationID, ctx.ObjectName);
        if (!obj.CreateAPIPath || !obj.CreateMethod) {
            return super.CreateRecord(ctx); // delegate the "not configured" error consistently
        }
        const auth = await this.Authenticate(ci, contextUser);
        const baseURL = this.GetBaseURL(ci, auth);
        const headers = this.BuildHeaders(auth);
        const path = this.substitutePathVarsFromAttributes(obj.CreateAPIPath, ctx.Attributes);
        const url = this.joinURL(baseURL, path);
        const body = this.BuildOperationBody(ctx.Attributes, obj.CreateBodyShape, obj.CreateBodyKey);
        const response = await this.MakeHTTPRequest(auth, url, obj.CreateMethod, headers, body);
        if (response.Status >= 200 && response.Status < 300) {
            let externalID = this.ExtractIDFromResponse(response, obj.CreateIDLocation);
            if (!externalID && obj.CreateIDLocation === 'n/a') {
                // Volunteers' withdraw-from-opportunity delete needs the opportunity key back (the vendor's
                // 204-No-Content create response carries none), so its identity is a composite
                // `<volunteerOpportunityKey>|<own key>` rather than the bare joinKeyIdentity() — DeleteRecord
                // below splits it back apart to rebuild the withdraw URL.
                externalID = ctx.ObjectName === 'Volunteers'
                    ? this.volunteerJoinIdentity(ctx.Attributes)
                    : this.joinKeyIdentity(obj, ctx.Attributes); // action/join create — identity = key pair
            }
            return this.BuildCreatedResult(externalID, response.Status, ctx.ObjectName);
        }
        return {
            Success: false,
            StatusCode: response.Status,
            ErrorMessage: this.ExtractErrorMessage(response) ?? `HTTP ${response.Status} on create`,
        };
    }

    /**
     * OVERRIDDEN for one idiosyncrasy: Volunteers.DeleteAPIPath templates named vars
     * (`{volunteerOpportunityKey}`, `{comments}`), not the base's `{id}`/`{ID}`/`{ExternalID}` sentinel —
     * DeleteRecordContext carries only a single ExternalID, so the generic SubstituteIDInPath can never fill
     * them. ExternalID for Volunteers is the composite `<volunteerOpportunityKey>|<own key>` synthesized in
     * CreateRecord above; split it back apart here. Everything else delegates to the generic path.
     */
    public override async DeleteRecord(ctx: DeleteRecordContext): Promise<CRUDResult> {
        if (ctx.ObjectName !== 'Volunteers') return super.DeleteRecord(ctx);
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const obj = this.GetCachedObject(ci.IntegrationID, ctx.ObjectName);
        if (!obj.DeleteAPIPath || !obj.DeleteMethod) return super.DeleteRecord(ctx);
        const [volunteerOpportunityKey] = String(ctx.ExternalID ?? '').split('|');
        const auth = await this.Authenticate(ci, contextUser);
        const baseURL = this.GetBaseURL(ci, auth);
        const headers = this.BuildHeaders(auth);
        const path = obj.DeleteAPIPath
            .replace(/\{volunteerOpportunityKey\}/g, encodeURIComponent(volunteerOpportunityKey ?? ''))
            .replace(/\{comments\}/g, '');
        const url = this.joinURL(baseURL, path);
        const response = await this.MakeHTTPRequest(auth, url, obj.DeleteMethod, headers);
        if (response.Status >= 200 && response.Status < 300) {
            return { Success: true, StatusCode: response.Status };
        }
        return {
            Success: false,
            StatusCode: response.Status,
            ErrorMessage: this.ExtractErrorMessage(response) ?? `HTTP ${response.Status} on delete`,
        };
    }

    // ── Connection test ──────────────────────────────────────────────

    /**
     * Tests the connection by exercising the auth flow (token exchange) + a lightweight read. A successful
     * Authenticate proves the credential + region resolve; a 2xx read proves the token is accepted. 401/403
     * → auth failure; other non-2xx → error.
     */
    public override async TestConnection(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<ConnectionTestResult> {
        try {
            const auth = await this.Authenticate(companyIntegration, contextUser);
            const baseURL = this.GetBaseURL(companyIntegration, auth);
            const headers = this.BuildHeaders(auth);
            const url = this.joinURL(baseURL, '/v2.0/Communities/GetMyCommunities');
            const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
            if (response.Status >= 200 && response.Status < 300) {
                return { Success: true, Message: 'Higher Logic Thrive Community connection successful.' };
            }
            if (response.Status === 401 || response.Status === 403) {
                return { Success: false, Message: `Higher Logic authentication failed (HTTP ${response.Status}). Check the IAM Key + IAM Password / token and region.` };
            }
            return { Success: false, Message: `Higher Logic connection test returned HTTP ${response.Status}.` };
        } catch (err) {
            const msg = err instanceof Error ? err.message : String(err);
            return { Success: false, Message: `Higher Logic connection test error: ${msg}` };
        }
    }

    // ── Credential loading ───────────────────────────────────────────

    /** Reads the Higher Logic credential from the linked Credential entity, or the Configuration JSON fallback. */
    private async loadCredentials(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<HLTCredentials> {
        let creds: HLTCredentials | null = null;
        if (companyIntegration.CredentialID) {
            creds = await this.loadFromCredentialEntity(companyIntegration.CredentialID, contextUser);
        }
        const configCreds = companyIntegration.Configuration ? this.parseCredentialJson(companyIntegration.Configuration) : null;
        if (!creds && !configCreds) {
            throw new Error(
                'No Higher Logic credential found. Attach a credential carrying the IAM Key + IAM Password ' +
                '(or a pre-issued Token), or set the connection Configuration JSON.'
            );
        }
        return { ...(configCreds ?? {}), ...(creds ?? {}) };
    }

    /** Loads a credential row and parses its Values JSON. */
    private async loadFromCredentialEntity(
        credentialID: string,
        contextUser: UserInfo,
        provider?: IMetadataProvider
    ): Promise<HLTCredentials | null> {
        const md = provider ?? new Metadata();
        const credential = await md.GetEntityObject<MJCredentialEntity>('MJ: Credentials', contextUser);
        const loaded = await credential.Load(credentialID);
        if (!loaded || !credential.Values) return null;
        return this.parseCredentialJson(credential.Values);
    }

    /** Extracts Higher Logic credential fields from a credential/config JSON string. */
    private parseCredentialJson(json: string): HLTCredentials | null {
        try {
            const parsed = JSON.parse(json) as Record<string, unknown>;
            const region = this.readString(parsed, ['region', 'Region']);
            const rawMode = this.readString(parsed, ['AuthMode', 'authMode']);
            const authMode: HLTAuthMode | undefined =
                rawMode === 'Login' || rawMode === 'UserLogin' ? 'Login'
                : rawMode === 'BearerToken' || rawMode === 'Bearer' ? 'BearerToken'
                : rawMode === 'IAMHeaders' || rawMode === 'IAM' ? 'IAMHeaders'
                : undefined;
            return {
                AuthMode: authMode,
                IAMKey: this.readString(parsed, ['IAMKey', 'iamKey', 'iam_key', 'HLIAMKey', 'Username', 'username', 'IAMKeyEnv']),
                IAMPassword: this.readString(parsed, ['IAMPassword', 'iamPassword', 'iam_password', 'HLPassword', 'Password', 'password']),
                LoginUsername: this.readString(parsed, ['LoginUsername', 'loginUsername']),
                LoginPassword: this.readString(parsed, ['LoginPassword', 'loginPassword']),
                Token: this.readString(parsed, ['Token', 'token', 'AuthToken', 'authToken']),
                Region: region === 'Canada' || region === 'canada' || region === 'ca' ? 'Canada' : region === 'US' || region === 'us' ? 'US' : undefined,
                BaseURL: this.readString(parsed, ['BaseURL', 'baseURL', 'BaseUrl', 'baseUrl']),
                AuthHeaderName: this.readString(parsed, ['AuthHeaderName', 'authHeaderName']),
                // Scheme may legitimately be an EMPTY string (raw token, no `Bearer ` prefix) — preserve it.
                AuthHeaderScheme: this.readStringAllowEmpty(parsed, ['AuthHeaderScheme', 'authHeaderScheme']),
            };
        } catch {
            return null;
        }
    }

    // ── Helpers ──────────────────────────────────────────────────────

    /** Substitutes `{var}` tokens in a create path from the record's own attributes (nested/parent-scoped creates). */
    private substitutePathVarsFromAttributes(path: string, attributes: Record<string, unknown>): string {
        return path.replace(/\{(\w+)\}/g, (match, name: string) => {
            // Support the generic `{parent}` sentinel by trying the object's obvious parent-key attributes.
            const direct = attributes[name];
            if (direct != null && String(direct).length > 0) return encodeURIComponent(String(direct));
            if (name === 'parent') {
                const parentVal = this.firstParentKeyValue(attributes);
                if (parentVal) return encodeURIComponent(parentVal);
            }
            return match;
        });
    }

    /** Finds the first `<X>Key`-shaped attribute value (a parent key) for a `{parent}` sentinel substitution. */
    private firstParentKeyValue(attributes: Record<string, unknown>): string | null {
        for (const [k, v] of Object.entries(attributes)) {
            if (/Key$/.test(k) && v != null && String(v).length > 0) return String(v);
        }
        return null;
    }

    /** Builds a composite identity from the object's PK attributes (for action/join creates with no returned id). */
    private joinKeyIdentity(obj: MJIntegrationObjectEntity, attributes: Record<string, unknown>): string | undefined {
        const pk = this.pkFieldNames(this.GetCachedFields(obj.ID));
        const parts = pk.map(n => attributes[n]).filter(v => v != null && String(v).length > 0).map(v => String(v));
        return parts.length > 0 ? parts.join('|') : undefined;
    }

    /**
     * Volunteers-specific identity: `<volunteerOpportunityKey>|<VolunteerOpportunityVolunteerKey>`. Unlike
     * joinKeyIdentity (PK fields only), this ALSO carries the opportunity key so DeleteRecord (withdraw) can
     * rebuild the vendor's `{volunteerOpportunityKey}` path var without a second read round-trip.
     */
    private volunteerJoinIdentity(attributes: Record<string, unknown>): string | undefined {
        const oppKey = attributes['volunteerOpportunityKey'] ?? attributes['VolunteerOpportunityKey'];
        const ownKey = attributes['VolunteerOpportunityVolunteerKey'];
        if (oppKey == null || String(oppKey).length === 0) return undefined;
        return `${String(oppKey)}|${ownKey != null ? String(ownKey) : ''}`;
    }

    /** Joins a base URL and a path (mirrors the base's private BuildFullURL). */
    private joinURL(baseURL: string, apiPath: string): string {
        const base = baseURL.endsWith('/') ? baseURL.slice(0, -1) : baseURL;
        const path = apiPath.startsWith('/') ? apiPath : `/${apiPath}`;
        return `${base}${path}`;
    }

    /** Appends a query-param map to a URL, encoding keys + values (skips empty values). */
    private appendQuery(url: string, params: Record<string, string>): string {
        const entries = Object.entries(params).filter(([, v]) => v != null && String(v).length > 0);
        if (entries.length === 0) return url;
        const sep = url.includes('?') ? '&' : '?';
        const qs = entries.map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(v)}`).join('&');
        return `${url}${sep}${qs}`;
    }

    /** Throws a descriptive error on a non-2xx (403 is handled by the caller as a skip). */
    private assert2xx(response: RESTResponse, url: string, objectName: string): void {
        if (response.Status < 200 || response.Status >= 300) {
            throw new Error(`[higherlogic-thrive] fetch of "${objectName}" failed: HTTP ${response.Status} from ${url}`);
        }
    }

    /** Tracks the maximum watermark value seen (string compare on ISO-datetime / key fields). */
    private trackWatermark(current: string | null, record: Record<string, unknown>, wmField: string | null): string | null {
        if (!wmField) return current;
        const v = record[wmField];
        if (v == null) return current;
        const s = String(v);
        if (s.length === 0) return current;
        if (current == null || s > current) return s;
        return current;
    }

    /** Returns the later of two watermark strings (null-safe). */
    private laterWatermark(existing: string | null, candidate: string): string {
        if (existing == null) return candidate;
        return candidate > existing ? candidate : existing;
    }

    /** PK field names in Sequence order (falls back to ['ID'] when unmarked). */
    private pkFieldNames(fields: MJIntegrationObjectFieldEntity[]): string[] {
        const pk = fields.filter(f => f.IsPrimaryKey).sort((a, b) => a.Sequence - b.Sequence).map(f => f.Name);
        return pk.length > 0 ? pk : ['ID'];
    }

    /**
     * Builds an ExternalRecord with the FULL source record in Fields (full-record pass-through — the
     * framework's custom-column capture diffs keys(Fields) against the field maps). ExternalID is the
     * composite PK when every component is present + non-empty, else empty (the base ToExternalRecord's
     * content-hash fallback is not reachable here, so a keyless row keeps its raw shape).
     */
    private buildExternalRecord(raw: Record<string, unknown>, objectType: string, pkFieldNames: string[]): ExternalRecord {
        const allPresent = pkFieldNames.length > 0 && pkFieldNames.every(n => raw[n] != null && String(raw[n]).length > 0);
        const externalID = allPresent ? pkFieldNames.map(n => String(raw[n])).join('|') : '';
        return { ExternalID: externalID, ObjectType: objectType, Fields: raw };
    }

    /** Reads CompanyIntegration.Configuration.objectParams[objectName] as a string→string scope-param map. */
    private readObjectScopeParams(companyIntegration: MJCompanyIntegrationEntity, objectName: string): Record<string, string> {
        if (!companyIntegration.Configuration) return {};
        try {
            const cfg = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
            const op = cfg.objectParams ?? cfg.scopeParams;
            if (!op || typeof op !== 'object') return {};
            const forObj = (op as Record<string, unknown>)[objectName];
            if (!forObj || typeof forObj !== 'object') return {};
            const out: Record<string, string> = {};
            for (const [k, v] of Object.entries(forObj as Record<string, unknown>)) {
                if (v != null && (typeof v === 'string' || typeof v === 'number' || typeof v === 'boolean')) out[k] = String(v);
            }
            return out;
        } catch {
            return {};
        }
    }

    /** Reads the accessPath.door_args array from an IO's Configuration (the operation's accepted params). */
    private objectDoorArgs(obj: MJIntegrationObjectEntity): string[] {
        const cfg = this.parseObjectConfig(obj);
        const ap = cfg?.accessPath as { door_args?: unknown } | undefined;
        return Array.isArray(ap?.door_args) ? (ap!.door_args as unknown[]).filter((a): a is string => typeof a === 'string') : [];
    }

    /** Parses an IntegrationObject's Configuration JSON (tolerant of absent/invalid). */
    private parseObjectConfig(obj: MJIntegrationObjectEntity): Record<string, unknown> | null {
        const raw = (obj as unknown as { Configuration?: string | null }).Configuration;
        if (!raw || typeof raw !== 'string') return null;
        try { return JSON.parse(raw) as Record<string, unknown>; } catch { return null; }
    }

    /** Gets an IO from the cache without throwing (used by StableOrderingKey, which may be called early). */
    private tryGetCachedObject(objectName: string): MJIntegrationObjectEntity | null {
        try {
            const integ = IntegrationEngineBase.Instance.GetIntegrationByName(this.IntegrationName);
            if (!integ) return null;
            return IntegrationEngineBase.Instance.GetIntegrationObject(integ.ID, objectName) ?? null;
        } catch {
            return null;
        }
    }

    /** Reads a trimmed string value from a CompanyIntegration's Configuration JSON. */
    private readConfigString(companyIntegration: MJCompanyIntegrationEntity, key: string): string | null {
        if (!companyIntegration.Configuration) return null;
        try {
            const cfg = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
            const v = cfg[key];
            return typeof v === 'string' && v.trim().length > 0 ? v.trim() : null;
        } catch {
            return null;
        }
    }

    /** Reads a boolean flag from a CompanyIntegration's Configuration JSON. */
    private readConfigFlag(companyIntegration: MJCompanyIntegrationEntity, key: string): boolean {
        if (!companyIntegration.Configuration) return false;
        try {
            const cfg = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
            return cfg[key] === true || cfg[key] === 'true';
        } catch {
            return false;
        }
    }

    /** Returns the first present, non-empty string among the given keys. */
    private readString(obj: Record<string, unknown>, keys: string[]): string | undefined {
        for (const k of keys) {
            const v = obj[k];
            if (typeof v === 'string' && v.length > 0) return v;
        }
        return undefined;
    }

    /** Reads a string value, PRESERVING an explicit empty string (key present) — undefined only when absent. */
    private readStringAllowEmpty(obj: Record<string, unknown>, keys: string[]): string | undefined {
        for (const k of keys) {
            const v = obj[k];
            if (typeof v === 'string') return v;
        }
        return undefined;
    }

    /** Reads a string from a record, coercing number keys to strings. */
    private readRecordString(record: Record<string, unknown>, keys: string[]): string | undefined {
        for (const k of keys) {
            const v = record[k];
            if (typeof v === 'string' && v.length > 0) return v;
            if (typeof v === 'number') return String(v);
        }
        return undefined;
    }

    /** Returns the first present numeric value among the given keys. */
    private readNumber(obj: Record<string, unknown>, keys: string[]): number | null {
        for (const k of keys) {
            const v = obj[k];
            if (typeof v === 'number' && Number.isFinite(v)) return v;
        }
        return null;
    }

    /** Returns the first present boolean value on a key whose name starts with `prefix`. */
    private readBooleanStartsWith(obj: Record<string, unknown>, prefix: string): boolean | undefined {
        for (const [k, v] of Object.entries(obj)) {
            if (k.startsWith(prefix) && typeof v === 'boolean') return v;
        }
        return undefined;
    }

    /** Reads a nested string value via a key path (tolerant of absent/invalid). */
    private readNestedString(obj: Record<string, unknown> | null, path: string[]): string | undefined {
        let cur: unknown = obj;
        for (const p of path) {
            if (!cur || typeof cur !== 'object') return undefined;
            cur = (cur as Record<string, unknown>)[p];
        }
        return typeof cur === 'string' && cur.length > 0 ? cur : undefined;
    }

    /** Returns true when the object is an opt-in private/social object (InboxMessages, SentMessages, Friends, FriendRequests). */
    private isPrivateSocialOptInObject(obj: MJIntegrationObjectEntity): boolean {
        if (PRIVATE_SOCIAL_OBJECTS.has(obj.Name)) return true;
        const cfg = this.parseObjectConfig(obj);
        return cfg?.optInGroup === 'PrivateSocialObjects' || cfg?.optInRequired === true;
    }

    /** Returns true when opt-in private/social objects are enabled on the CompanyIntegration configuration. */
    private isPrivateSocialEnabled(companyIntegration: MJCompanyIntegrationEntity, objectName: string): boolean {
        if (this.readConfigFlag(companyIntegration, 'includePrivateSocialObjects')) return true;
        const scope = this.readObjectScopeParams(companyIntegration, objectName);
        return scope.enabled === 'true' || scope.includePrivateSocialObjects === 'true';
    }

    /** Reads `migrationPacing` overrides from CompanyIntegration.Configuration. */
    private readMigrationPacing(companyIntegration: MJCompanyIntegrationEntity): HLTMigrationPacing | null {
        if (!companyIntegration.Configuration) return null;
        try {
            const cfg = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
            const raw = cfg.migrationPacing;
            if (!raw || typeof raw !== 'object') return null;
            const p = raw as Record<string, unknown>;
            return {
                tokensPerSec: typeof p.tokensPerSec === 'number' ? p.tokensPerSec : undefined,
                burst: typeof p.burst === 'number' ? p.burst : undefined,
                maxConcurrency: typeof p.maxConcurrency === 'number' ? p.maxConcurrency : undefined,
                minDelayBetweenRequestsMs: typeof p.minDelayBetweenRequestsMs === 'number' ? p.minDelayBetweenRequestsMs : undefined,
                maxRequestsPerRun: typeof p.maxRequestsPerRun === 'number' ? p.maxRequestsPerRun : undefined,
                maxWindowsPerRun: typeof p.maxWindowsPerRun === 'number' ? p.maxWindowsPerRun : undefined,
                checkpointPerWindow: p.checkpointPerWindow === true || p.checkpointPerWindow === 'true',
            };
        } catch {
            return null;
        }
    }

    /**
     * Resolves optional `HLTDateWindowConfig` for an object from:
     * 1. `CompanyIntegration.Configuration.dateWindowing[obj.Name]` (or boolean `true` with defaults)
     * 2. `IntegrationObject.Configuration.dateWindowing` (when enabled)
     * 3. `scopeParams.windowDays` / `scopeParams.startDate` / `scopeParams.libraryKeys`
     */
    private resolveDateWindowConfig(
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        scopeParams: Record<string, string>
    ): HLTDateWindowConfig | null {
        const objCfg = this.parseObjectConfig(obj);
        const objWin = (objCfg?.dateWindowing && typeof objCfg.dateWindowing === 'object')
            ? (objCfg.dateWindowing as Record<string, unknown>)
            : null;

        let ciWin: Record<string, unknown> | null = null;
        let globalStartDate: string | undefined;
        let globalWindowDays: number | undefined;
        let useDeltaMemberUpdates = false;

        if (companyIntegration.Configuration) {
            try {
                const parsed = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
                if (typeof parsed.startDate === 'string') globalStartDate = parsed.startDate;
                if (typeof parsed.windowDays === 'number') globalWindowDays = parsed.windowDays;
                useDeltaMemberUpdates = parsed.useDeltaMemberUpdates === true || parsed.useDeltaMemberUpdates === 'true';
                const dw = parsed.dateWindowing;
                if (dw && typeof dw === 'object') {
                    const perObj = (dw as Record<string, unknown>)[obj.Name];
                    if (perObj === true) ciWin = {};
                    else if (perObj && typeof perObj === 'object') ciWin = perObj as Record<string, unknown>;
                }
            } catch {
                /* ignore malformed JSON */
            }
        }

        const hasScopeWindow = scopeParams.windowDays != null || scopeParams.libraryKeys != null;
        const isDeltaMembers = obj.Name === 'CommunityMembers' && useDeltaMemberUpdates;
        const objWinEnabled = objWin != null && objWin.enabled === true;

        if (!ciWin && !objWinEnabled && !hasScopeWindow && !isDeltaMembers) {
            return null;
        }

        const merged: Record<string, unknown> = { ...(objWin ?? {}), ...(ciWin ?? {}) };
        const scopeKeysRaw = merged.scopeKeys ?? (scopeParams.libraryKeys ? scopeParams.libraryKeys.split(',').map(s => s.trim()).filter(Boolean) : undefined);
        const scopeKeys = Array.isArray(scopeKeysRaw)
            ? scopeKeysRaw.map(k => String(k).trim()).filter(Boolean)
            : undefined;

        // Default endpoints for known windowed objects when not explicitly overridden:
        const defaultWindowAPIPath =
            obj.Name === 'Events' ? '/v2.0/Events/SearchEvents'
            : isDeltaMembers ? '/v2.0/System/GetCommunityMemberUpdates'
            : undefined;
        const defaultWindowMethod: 'GET' | 'POST' | undefined =
            (obj.Name === 'Events' || isDeltaMembers || obj.Name === 'ResourceLibraryDocuments') ? 'POST' : undefined;

        return {
            startDate: typeof merged.startDate === 'string' ? merged.startDate : (scopeParams.startDate ?? globalStartDate),
            windowDays: typeof merged.windowDays === 'number'
                ? merged.windowDays
                : (scopeParams.windowDays ? Number(scopeParams.windowDays) : globalWindowDays),
            lookbackDays: typeof merged.lookbackDays === 'number' ? merged.lookbackDays : undefined,
            windowAPIPath: typeof merged.windowAPIPath === 'string' ? merged.windowAPIPath : defaultWindowAPIPath,
            windowMethod: (merged.windowMethod === 'GET' || merged.windowMethod === 'POST') ? merged.windowMethod : defaultWindowMethod,
            fromParam: typeof merged.fromParam === 'string' ? merged.fromParam : undefined,
            toParam: typeof merged.toParam === 'string' ? merged.toParam : undefined,
            capParam: typeof merged.capParam === 'string' ? merged.capParam : undefined,
            capLimit: typeof merged.capLimit === 'number' ? merged.capLimit : undefined,
            capThreshold: typeof merged.capThreshold === 'number' ? merged.capThreshold : undefined,
            scopeKeys,
            scopeParamName: typeof merged.scopeParamName === 'string' ? merged.scopeParamName : undefined,
        };
    }
}

