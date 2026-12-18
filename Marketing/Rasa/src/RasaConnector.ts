import { AsyncLocalStorage } from 'node:async_hooks';
import { RegisterClass } from '@memberjunction/global';
import { Metadata, RunView, type IMetadataProvider, type UserInfo } from '@memberjunction/core';
import type {
    MJCompanyIntegrationEntity,
    MJCredentialEntity,
    MJIntegrationObjectEntity,
} from '@memberjunction/core-entities';
import { mergeDeclaredWithSampledFields } from '@memberjunction/connector-schema-merge';
import { IntegrationEngineBase } from '@memberjunction/integration-engine-base';
import {
    BaseIntegrationConnector,
    BaseRESTIntegrationConnector,
    type ConnectionTestResult,
    type ExternalFieldSchema,
    type ExternalObjectSchema,
    type ExternalRecord,
    type FetchBatchResult,
    type FetchContext,
    type FetchWarning,
    type GetRecordContext,
    type PaginationState,
    type PaginationType,
    type RESTAuthContext,
    type RESTResponse,
    type SourceSchemaInfo,
} from '@memberjunction/integration-engine';
import { z } from 'zod';

// ─── Vendor constants (mechanism, NOT catalog) ───────────────────────
//
// These are transport facts about the rasa.io SERVICE, not a schema: the host root, the
// credential-free schema-of-record URLs, and timing. No object list, no field list, no
// constraint, and nothing tenant-specific lives in this file — the object/field universe is
// DISCOVERED at runtime (public OpenAPI walk + persisted Declared metadata + live sampling).

/**
 * Host ROOT (no version segment). Each IntegrationObject's `APIPath` carries its own `/v2` prefix, so a
 * version-scoped base would double-prefix (`…/v2` + `/v2/lists` → `/v2/v2/lists` → HTTP 404).
 * Overridable per connection via `BaseURL`.
 */
const RASA_API_HOST = 'https://api.rasa.io';

/** The credential form's optional host accepts `api-dev.rasa.io` as typed; a bare host gets `https://`. */
function WithScheme(host: string | undefined): string | undefined {
    const trimmed = host?.trim();
    if (!trimmed) return undefined;
    return /^[a-z][a-z0-9+.-]*:\/\//i.test(trimmed) ? trimmed : `https://${trimmed}`;
}

/**
 * Credential-free schema-of-record. rasa.io publishes the v2 API as a public Swagger 2.0 document
 * (HTTP 200 unauthenticated). Discovery reads it — a live credential is purely ADDITIVE (it only
 * contributes tenant-observed customs), so `DiscoverObjects`/`DiscoverFields` re-yield the full
 * standard universe with no token. v1 is not read: rasa.io directs integrations to v2 only.
 */
const RASA_PUBLIC_SPEC_URLS: readonly string[] = [
    'https://api-docs.rasa.io/swagger.json',
];

/** v2 token endpoint (OAuth2 client-credentials grant), relative to the host root. */
const RASA_TOKEN_PATH = '/v2/tokens';

/** Token lifetime used when the token response carries no `expires_in`. */
const DEFAULT_TOKEN_TTL_MS = 45 * 60 * 1000;

/** Re-mint this long before the vendor-declared expiry so an in-flight page never carries a dead token. */
const TOKEN_REFRESH_BUFFER_MS = 60 * 1000;

const DAY_MS = 86_400_000;
const HOUR_MS = 3_600_000;

/**
 * rasa.io's "never changed since the record was first received" marker on date fields
 * (`can_email_updated`). It is not a date, so it is stored as empty.
 */
const RASA_ZERO_DATE = /^0000-00-00(?:[ T]00:00:00)?$/;

/** Per-request timeout. */
const REQUEST_TIMEOUT_MS = 60_000;

/** Timeout for the credential-free public-spec fetch used by discovery. */
const SPEC_FETCH_TIMEOUT_MS = 20_000;

/** Transport retry budget (network blips, 401 token refresh, 429 back-off). */
const MAX_RETRIES = 3;

/**
 * Page-size fallback when an IntegrationObject declares no `DefaultPageSize` (v2 defaults `limit`
 * to 50). Never used to OVERRIDE a
 * metadata-declared page size — only as the floor when metadata is silent.
 */
const RASA_FALLBACK_PAGE_SIZE = 50;

/**
 * Records per call when the engine passes no `BatchSize`. Matches the engine's own default, so a
 * parent-scoped fetch stays bounded either way.
 */
const RASA_FALLBACK_BATCH_SIZE = 200;

/**
 * Most parents one parent-scoped call visits. Every parent costs at least one request, so a run of
 * empty parents (blasts with no events in a window) must still yield before the engine's per-call
 * fetch timeout.
 */
const RASA_PARENTS_PER_CALL = 10;

/** Default width, in days, of one window on a windowed event feed (see {@link WATERMARK_UPPER_BOUND_PARAM}). */
const RASA_HISTORY_WINDOW_DAYS = 90;
/**
 * Names rasa.io has used before for a parent key, by current name. A topic cloud's contact key was
 * `person_id` until December 2026 and is `contact_id` now; a parent carrying either is keyed.
 */
const RASA_FORMER_KEY_NAMES: Record<string, string[]> = { contact_id: ['person_id'] };

/**
 * The upper-bound partner of a lower-bound watermark param, where rasa.io's v2 spec declares one. Only
 * the insights action feeds (`/v2/insights/{newsletter|blast|sequence}/{id}/actions`) take
 * `created_before`; `archived_since` has none, so the deleted-contact feeds are not windowed.
 */
const WATERMARK_UPPER_BOUND_PARAM: Readonly<Record<string, string>> = { created_since: 'created_before' };

/** Prefix on a parent-scoped resume cursor, so a cursor from another format is never misread. */
const PARENT_CURSOR_PREFIX = 'rasa-parent:';

// ─── Config / envelope typing (Zod — no `any`) ───────────────────────

const RasaConnectionConfigSchema = z.object({
    /** v2 OAuth2 client ID, generated by the customer in the rasa.io dashboard. */
    ClientId: z.string().min(1),
    /** v2 OAuth2 client secret, generated alongside the client ID. */
    ClientSecret: z.string().min(1),
    /** Optional host override (self-hosted / proxy / test double). Defaults to the vendor host root. */
    BaseURL: z.string().url().optional(),
    /**
     * The rasa.io account to read, sent as `account_guid` when minting the token
     * (`definitions.TokenCreateBody`). Needed when one client ID covers several accounts; a client ID
     * that belongs to a single account leaves it unset.
     */
    AccountGuid: z.string().min(1).optional(),
});

/** Connection configuration parsed from the MJ Credential (or CompanyIntegration.Configuration). */
export type RasaConnectionConfig = z.infer<typeof RasaConnectionConfigSchema>;

/**
 * Per-connection settings read from `CompanyIntegration.Configuration`, next to the engine's own keys
 * (`syncConcurrency`, `fetchTimeoutMs`, …). Each rasa.io account has its own history limit, so the
 * object-level `maxLookbackDays` is only the default. The connection's `accountGuid` belongs to the
 * credential instead and is read with it ({@link RasaConnector.ConnectionAccountGuid}).
 */
const RasaConnectionSettingsSchema = z.object({
    /** Overrides every object's declared `maxLookbackDays` for this connection. */
    maxLookbackDays: z.number().int().positive().optional(),
    /** Width, in days, of one window on a windowed event feed. */
    historyWindowDays: z.number().int().positive().optional(),
}).passthrough();

type RasaConnectionSettings = z.infer<typeof RasaConnectionSettingsSchema>;

/** Auth context carried through the REST pipeline. */
interface RasaAuthContext extends RESTAuthContext {
    Config: RasaConnectionConfig;
}

/**
 * Per-object vendor specifics the canonical IntegrationObject columns have no home for. Emitted by
 * the extractor into `IntegrationObject.Configuration`; read here, never invented.
 */
const RasaObjectConfigSchema = z.object({
    apiVersion: z.string().optional(),
    /** Swagger definition name(s) backing this object — the bridge into the public spec. */
    recordSchemas: z.array(z.string()).optional(),
    /**
     * Query-param name carrying the incremental watermark (`updated_since` / `created_since` / …). The
     * extractor writes `null` for an object with no such param.
     */
    watermarkParam: z.string().nullable().optional(),
    /**
     * How far back, in days, the vendor accepts `watermarkParam`. rasa.io's v2 insights feeds reject a
     * `created_since` more than 24 months ago (HTTP 400 "created_since must not be more than 24 months
     * ago") and default it to seven days ago when omitted, so a first sync with no param would silently
     * keep only the last week. With this set, the connector sends `now − maxLookbackDays` on a first
     * sync, and clamps a stored watermark older than that up to it.
     */
    maxLookbackDays: z.number().int().positive().optional(),
    /**
     * How many hours before the stored watermark each incremental read starts. rasa.io scores a click as
     * it arrives, then again in an overnight pass about 24 hours later that can mark more clicks suspect
     * (`confidence` 0). Without this an action feed reads each event once, a few hours after it happens,
     * and never sees the overnight flag. Re-read events update their rows in place (they are keyed on
     * the event id).
     */
    rereadHours: z.number().int().positive().optional(),
    /**
     * RealityProbe `recordEnvelopeShape` verdict, materialized by the extractor: the per-record path to
     * unwrap BEFORE field mapping (e.g. `data` → `results[].data`). ABSENT means the verdict is
     * `flat`-or-unverified for this object and the connector MUST NOT unwrap (see NormalizeResponse).
     */
    recordUnwrapPath: z.string().optional(),
    /** Nested-graph access path: the door, the descent, and the owning parent object. */
    accessPath: z
        .object({
            door: z.string().optional(),
            nesting: z.array(z.string()).optional(),
            parentObject: z.string().nullable().optional(),
            parentKeyField: z.string().nullable().optional(),
        })
        .optional(),
    /**
     * A collection nested inside its parent's records (`results[].identifiers`): the child rows carry no
     * key of their parent, so each is stamped with the parent's `parentKeyField` value under
     * `childKeyField` while the response is flattened (see {@link RasaConnector.NormalizeResponse}).
     */
    parentKeyInjectionRequired: z
        .object({
            parentObject: z.string().optional(),
            parentKeyField: z.string(),
            nesting: z.array(z.string()).min(1),
            childKeyField: z.string().optional(),
            /** Other parent fields copied onto each child (a topic cloud's `effective_date`). */
            carryFields: z.array(z.string()).optional(),
        })
        .optional(),
}).passthrough();

type RasaObjectConfig = z.infer<typeof RasaObjectConfigSchema>;

/** Minimal Swagger 2.0 shape this connector reads. Opaque elsewhere. */
interface SwaggerSchema {
    $ref?: string;
    type?: string;
    format?: string;
    description?: string;
    items?: SwaggerSchema;
    properties?: Record<string, SwaggerSchema>;
    required?: string[];
    maxLength?: number;
}
interface SwaggerOperation {
    summary?: string;
    description?: string;
    responses?: Record<string, { schema?: SwaggerSchema }>;
}
interface SwaggerDoc {
    definitions?: Record<string, SwaggerSchema>;
    paths?: Record<string, Record<string, SwaggerOperation>>;
}

/** A record type discovered from the public spec. */
interface SpecRecordType {
    /** Swagger definition name, e.g. `PersonsApiGetResponseItem`. */
    DefinitionName: string;
    /** The readable path it was reached through, for the description. */
    Door: string;
    /** Operation summary from the spec, when present. */
    Summary?: string;
}

/** Response context for the current fetch — the base's NormalizeResponse signature carries no object. */
interface RasaResponseContext {
    ObjectName: string;
    /** Fully-resolved extraction path (ResponseDataKey composed with the verdicted unwrap path). */
    DataPath: string | null;
    /** Whether an envelope-unwrap verdict was DECLARED for this object. */
    UnwrapDeclared: boolean;
    /** Whether the object is fetched once per parent (`{var}` in its APIPath). */
    ParentScoped: boolean;
    /** For a collection nested in its parent's records: where the parents are, and the key to copy down. */
    NestedChild: RasaNestedChild | null;
}

/** How a nested collection's rows are lifted out of their parent records. */
interface RasaNestedChild {
    /** Path to the PARENT records (`results`); paging counts these, not the children. */
    ParentPath: string;
    /** Path from a parent record to its children (`identifiers`). */
    ChildPath: string;
    /** The parent's key field (`id`) and the child field that receives it (`contact_id`). */
    ParentKeyField: string;
    ChildKeyField: string;
    /** Parent fields copied onto each child under the same name. */
    CarryFields: string[];
}

/** Everything one fetch call publishes for the base's object-less hooks to read back. */
interface RasaFetchState {
    Response: RasaResponseContext | null;
    Watermark: string | null;
    Warnings: FetchWarning[];
    /** The connection's settings (see {@link RasaConnectionSettingsSchema}). */
    Settings: RasaConnectionSettings;
    /** While one parent is read: the object as the base must see it, with that parent's id in its path. */
    ObjectView: { Name: string; Obj: MJIntegrationObjectEntity } | null;
    /** While one parent is read: the field each record gets the parent's id under. */
    ParentKey: { Field: string; Value: string } | null;
    /** While one window of a windowed feed is read: its bounds. `Before` is null on the open last window. */
    Window: { Since: string; Before: string | null } | null;
    /** The `limit` the last page request asked for (see {@link RasaConnector.ExtractPaginationInfo}). */
    RequestedLimit: number | null;
    /** The numeric `skip` the last page request sent (0 on the first page, null when it sent a cursor). */
    RequestedOffset: number | null;
    /** A nested collection's last page, paged by its parents (see {@link RasaConnector.FetchNestedPage}). */
    NestedPage: PaginationState | null;
}

/** How a parent-scoped object reaches its parents (`/v2/insights/newsletter/{id}/actions` → Newsletter). */
interface RasaParentRoute {
    /** The `{var}` in the object's APIPath. */
    TemplateVar: string;
    /** The parent IntegrationObject's name. */
    ParentObject: string;
    /** The child field that holds the parent's id (`newsletter_id`). */
    KeyField: string;
}

/**
 * Where a parent-scoped fetch resumes, round-tripped through the engine as `NextCursor`. Carries the
 * parent being read and that parent's next page, so each call returns at most one batch whatever the
 * parent holds. Windowed feeds also carry the window being read.
 */
interface RasaParentCursor {
    /** Parent id being read. */
    p: string;
    /** That parent's next page: a numeric skip, or the vendor's opaque skip token. */
    o?: number;
    c?: string;
    /** Start of the window being read (windowed feeds only), ISO-8601. */
    w?: string;
}

/** A windowed feed's plan: the upper-bound param, the window width, and the first window's start. */
interface RasaWindowPlan {
    UpperParam: string;
    Days: number;
    Start: string;
}

// ─── Connector ───────────────────────────────────────────────────────

/**
 * rasa.io connector (v2 REST).
 *
 * Everything routine rides `BaseRESTIntegrationConnector`'s metadata-driven machinery — generic
 * per-operation CRUD, pagination loop, template-var/parent iteration, record→ExternalRecord
 * conversion. Four things are genuinely idiosyncratic and are the ONLY behavioural overrides:
 *
 *  1. **Client-credentials auth** — `POST /v2/tokens` (`grant_type=client_credentials`, JSON body)
 *     mints a JWT that every subsequent request presents (see {@link BuildHeaders} for the header).
 *  2. **`skip`/`limit` + response-metadata paging** — the base emits `offset`/`limit`; rasa.io uses
 *     `skip`/`limit` (RealityProbe: "'skip' advanced past page 1 via offset") and drives the loop from
 *     `metadata.next_link`, whose own `skip` value is numeric for offset endpoints and an opaque token
 *     for others.
 *  3. **`*_since` watermarks** — the incremental filter is a per-object query param
 *     (`updated_since` / `created_since` / `archived_since`) read from the frozen contract.
 *  4. **Conditional per-record envelope unwrapping** — rasa.io wraps each record JSON:API-style as
 *     `{data, links}` on SOME objects. Driven strictly by the per-object `recordUnwrapPath` verdict;
 *     never guessed (see {@link NormalizeResponse}).
 */
/** CANONICAL registration key — the repo's catalog convention is `ClassName` == the npm package name, so
 *  instance discovery matches. `Integration.ClassName` is seeded to this value.
 *  The short `RasaConnector` key below stays registered for continuity: `ConnectorFactory.Resolve` looks the
 *  Integration row's ClassName up verbatim in the ClassFactory, so any tenant row still carrying the legacy
 *  short name resolves rather than failing with "No connector registered". Zero cost to keep; removing it
 *  would be a breaking change independent of this release's rename. */
@RegisterClass(BaseIntegrationConnector, '@memberjunction/connector-rasa-io')
@RegisterClass(BaseIntegrationConnector, 'RasaConnector')
export class RasaConnector extends BaseRESTIntegrationConnector {
    // ── Instance state ───────────────────────────────────────────────

    /** Cached JWT + the epoch-ms at which it should be re-minted (idiosyncrasy #1). */
    private cachedToken: string | null = null;
    private tokenRefreshAt = 0;
    /** Host, client ID and account the cached JWT was minted for; another combination mints its own. */
    private cachedTokenKey: string | null = null;

    /**
     * Per-call fetch state. The base's hooks (`NormalizeResponse`, `ExtractPaginationInfo`,
     * `AppendDefaultQueryParams`, `MakeHTTPRequest`) carry no object, so {@link FetchChanges} and
     * {@link GetRecord} open a scope here and the hooks read it back. An `AsyncLocalStorage` scope follows
     * each call through its awaits, so concurrent fetches on one instance (the engine's
     * `syncConcurrency > 1`) each see their own object's context. Instance fields raced: the last call
     * to start overwrote the others' `DataPath`, and their pages were read with the wrong settings.
     */
    private readonly fetchScope = new AsyncLocalStorage<RasaFetchState>();

    /** State used outside any fetch scope (direct hook calls, e.g. from tests). */
    private readonly unscopedState: RasaFetchState = RasaConnector.NewFetchState({});

    private static NewFetchState(settings: RasaConnectionSettings): RasaFetchState {
        return {
            Response: null, Watermark: null, Warnings: [], Settings: settings,
            ObjectView: null, ParentKey: null, Window: null, RequestedLimit: null, RequestedOffset: null, NestedPage: null,
        };
    }

    private get fetchState(): RasaFetchState {
        return this.fetchScope.getStore() ?? this.unscopedState;
    }

    /** Response context for the in-flight fetch (see {@link RasaResponseContext}). */
    private get responseCtx(): RasaResponseContext | null {
        return this.fetchState.Response;
    }
    private set responseCtx(value: RasaResponseContext | null) {
        this.fetchState.Response = value;
    }

    /** Watermark value for the in-flight fetch — consumed by {@link AppendDefaultQueryParams}. */
    private get currentWatermark(): string | null {
        return this.fetchState.Watermark;
    }
    private set currentWatermark(value: string | null) {
        this.fetchState.Watermark = value;
    }

    /** Non-fatal diagnostics raised during the in-flight fetch, drained into the FetchBatchResult. */
    private get pendingWarnings(): FetchWarning[] {
        return this.fetchState.Warnings;
    }
    private set pendingWarnings(value: FetchWarning[]) {
        this.fetchState.Warnings = value;
    }

    /** Running max of the watermark FIELD across the batches of one object's sync pass. */
    private readonly watermarkHighWater = new Map<string, string>();

    /** Objects that raised NESTED_PARENT_KEY_MISSING in this sync pass, so it is raised once per pass. */
    private readonly nestedKeyWarned = new Set<string>();

    /** Integration ID observed on the last operation — lets `StableOrderingKey(name)` reach the cache. */
    private lastIntegrationID: string | null = null;

    /** Merged public-spec cache (credential-free); populated lazily by discovery. */
    private specCache: { Definitions: Record<string, SwaggerSchema>; RecordTypes: SpecRecordType[] } | null = null;

    // ── Identity + capability ────────────────────────────────────────

    /** Verbatim from the identity handoff / `MJ: Integrations.Name`. */
    public override get IntegrationName(): string {
        return 'rasa';
    }

    /** v2 `POST /lists|/contacts|/subscriptions` — all metadata-driven. */
    public override get SupportsCreate(): boolean {
        return true;
    }

    /** v2 `PUT /contacts/{id}|/subscriptions/{id}`. */
    public override get SupportsUpdate(): boolean {
        return true;
    }

    /** v2 `DELETE /contacts/{id}` (archive). */
    public override get SupportsDelete(): boolean {
        return true;
    }

    /**
     * `updated_since` / `created_since` are inclusive server-side filters over a monotonically
     * advancing timestamp column, so the highest value seen is a safe resume point.
     */
    public override get MonotonicWatermark(): boolean {
        return true;
    }

    /**
     * Keyset hint the extractor emitted per object (`IntegrationObject.StableOrderingKey`). Returns the
     * declared key, or null when the object has none — never a guess.
     */
    public override StableOrderingKey(objectName: string): string | null {
        if (!this.lastIntegrationID) return null;
        try {
            const obj = this.GetCachedObject(this.lastIntegrationID, objectName);
            const key = obj.StableOrderingKey;
            return key && key.trim().length > 0 ? key.trim() : null;
        } catch {
            return null;
        }
    }

    // ── Idiosyncrasy #1 — client-credentials token exchange ──────────

    /**
     * `POST {host}/v2/tokens` with `{ grant_type: 'client_credentials', client_id, client_secret }`, plus
     * `account_guid` when the connection names its account (`definitions.TokenCreateBody`); the JWT comes
     * back as `access_token` with `expires_in` seconds (`definitions.ApiResponseTokenCreated`). Presenting it on each request is {@link BuildHeaders}.
     */
    protected async Authenticate(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<RESTAuthContext> {
        this.lastIntegrationID = companyIntegration.IntegrationID;
        const config = await this.ParseConfig(companyIntegration, contextUser);
        const token = await this.MintToken(config);
        const auth: RasaAuthContext = { Token: token, Config: config };
        return auth;
    }

    /**
     * Mints (or reuses) the session JWT. Never logs any credential-derived value.
     *
     * The body is JSON: the spec declares it as an `in: body` schema (Swagger 2.0 for a JSON payload)
     * and lists no form `consumes`, so the shared form-encoded `OAuth2TokenManager` is not used here.
     */
    private async MintToken(config: RasaConnectionConfig): Promise<string> {
        const key = [this.HostOf(config), config.ClientId, config.AccountGuid ?? ''].join('\n');
        if (this.cachedToken && this.cachedTokenKey === key && Date.now() < this.tokenRefreshAt) {
            return this.cachedToken;
        }
        const response = await fetch(`${this.HostOf(config)}${RASA_TOKEN_PATH}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
            body: JSON.stringify({
                grant_type: 'client_credentials',
                client_id: config.ClientId,
                client_secret: config.ClientSecret,
                ...(config.AccountGuid ? { account_guid: config.AccountGuid } : {}),
            }),
            signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
        });
        if (!response.ok) {
            throw new Error(`[rasa] token exchange failed: HTTP ${response.status} from POST ${RASA_TOKEN_PATH}`);
        }
        const body: unknown = await response.json();
        const token = this.ReadTokenFromBody(body);
        if (!token) throw new Error('[rasa] token exchange succeeded but no access_token was present in the response');
        this.cachedToken = token;
        this.cachedTokenKey = key;
        this.tokenRefreshAt = Date.now() + this.TokenLifetimeMs(body) - TOKEN_REFRESH_BUFFER_MS;
        return token;
    }

    /** Lifetime from the response's `expires_in` (seconds), else {@link DEFAULT_TOKEN_TTL_MS}. */
    private TokenLifetimeMs(body: unknown): number {
        for (const candidate of this.TokenCandidates(body)) {
            const value = candidate.expires_in;
            const seconds = typeof value === 'number' ? value : typeof value === 'string' ? Number(value) : NaN;
            if (Number.isFinite(seconds) && seconds * 1000 > TOKEN_REFRESH_BUFFER_MS) return seconds * 1000;
        }
        return DEFAULT_TOKEN_TTL_MS;
    }

    /**
     * Reads the JWT out of the token response. The documented shape is a top-level `access_token`
     * (`definitions.ApiResponseTokenCreated`); a `results[0]` or `data` wrapper — rasa.io's usual
     * response envelope — is accepted as transport tolerance, not as a schema claim.
     */
    private ReadTokenFromBody(body: unknown): string | null {
        for (const candidate of this.TokenCandidates(body)) {
            for (const key of ['access_token', 'rasa-token', 'token']) {
                const value = candidate[key];
                if (typeof value === 'string' && value.length > 0) return value;
            }
        }
        return null;
    }

    /** The objects a token response may carry its fields on: `results[0]`, its `data`, `data`, the root. */
    private TokenCandidates(body: unknown): Record<string, unknown>[] {
        const root = this.AsRecord(body);
        if (!root) return [];
        const candidates: Array<Record<string, unknown> | null> = [];
        const results = root.results;
        if (Array.isArray(results) && results.length > 0) {
            const first = this.AsRecord(results[0]);
            candidates.push(first, this.AsRecord(first?.data));
        }
        candidates.push(this.AsRecord(root.data), root);
        return candidates.filter((c): c is Record<string, unknown> => c !== null);
    }

    /**
     * Presents the JWT on every request as `Authorization: Bearer`. The v2 spec's
     * `securityDefinitions.RasaToken` names a custom `rasa-token` header, but the live v2 API rejects it
     * (HTTP 401 on `GET /v2/lists` with `rasa-token` alone, 200 with Bearer; verified 2026-10-20).
     */
    protected BuildHeaders(auth: RESTAuthContext): Record<string, string> {
        return {
            ...this.TokenHeaders(auth.Token ?? ''),
            Accept: 'application/json',
            'Content-Type': 'application/json',
        };
    }

    /** The token-bearing headers (see {@link BuildHeaders}). */
    private TokenHeaders(token: string): Record<string, string> {
        return { Authorization: `Bearer ${token}` };
    }

    /** Host root for every request; APIPath supplies its own `/v2` segment. */
    protected GetBaseURL(_companyIntegration: MJCompanyIntegrationEntity, auth: RESTAuthContext): string {
        return this.HostOf((auth as RasaAuthContext).Config);
    }

    private HostOf(config: RasaConnectionConfig | undefined): string {
        return (config?.BaseURL ?? RASA_API_HOST).replace(/\/+$/, '');
    }

    // ── Transport ────────────────────────────────────────────────────

    /**
     * HTTP transport with bounded retry: network blips, a 401 (mint a fresh JWT and replay once the
     * cached one has aged out), and 429 honouring `Retry-After` when the vendor sends one. A 404 on a
     * per-parent read, or a 400 on one parent's contacts, is answered as an empty page
     * (see {@link EmptyPageForParent}).
     */
    protected async MakeHTTPRequest(
        auth: RESTAuthContext,
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown,
    ): Promise<RESTResponse> {
        for (let attempt = 0; attempt <= MAX_RETRIES; attempt++) {
            let response: Response;
            try {
                response = await fetch(url, this.BuildRequestInit(method, headers, body));
            } catch (err) {
                if (attempt < MAX_RETRIES && this.IsRetriableNetworkError(err)) {
                    await this.Sleep(500 * (attempt + 1));
                    continue;
                }
                throw err;
            }

            if (response.status === 401 && attempt < MAX_RETRIES) {
                this.cachedToken = null;
                const fresh = await this.MintToken((auth as RasaAuthContext).Config);
                auth.Token = fresh;
                Object.assign(headers, this.TokenHeaders(fresh));
                continue;
            }
            if (response.status === 429 && attempt < MAX_RETRIES) {
                await this.Sleep(this.RetryAfterMs(response.headers) ?? 2000 * 2 ** attempt);
                continue;
            }
            const result = await this.ToRESTResponse(response);
            if (method.toUpperCase() === 'GET' && this.responseCtx?.ParentScoped) {
                if (result.Status === 404) return this.EmptyPageForParent(result, url, 'PARENT_NOT_FOUND');
                if (result.Status === 400 && this.IsContactsRead(url)) {
                    return this.EmptyPageForParent(result, url, 'PARENT_NOT_CONFIGURED');
                }
            }
            return result;
        }
        throw new Error(`[rasa] request failed after ${MAX_RETRIES} retries: ${method} ${url}`);
    }

    /**
     * A per-parent read (`/v2/insights/blast/{id}/actions`) answering 404 means that one parent has no
     * such resource, not that the object is broken. Without this the base throws and the whole object's
     * sync stops at the first such parent. Seen live (2026-10-20): `/v2/messaging/blast` and
     * `/v2/messaging/sequence` each list some of the other's ids, and the insights feed answers
     * "'144' is a sequence, not a blast" (HTTP 404). The parent is skipped with a warning carrying the
     * vendor's message, and the sync moves on to the next parent.
     *
     * A 400 on one parent's contacts is skipped the same way ({@link IsContactsRead}). rasa.io answers
     * 400 when that newsletter, blast or sequence isn't configured to answer the question, e.g. a blast
     * with no target lists (seen live 2026-11-11: "No target lists configured"). rasa.io says the
     * message can vary and isn't meant to be matched, so any 400 there counts.
     */
    private EmptyPageForParent(result: RESTResponse, url: string, code: 'PARENT_NOT_FOUND' | 'PARENT_NOT_CONFIGURED'): RESTResponse {
        const vendorMessage = this.VendorErrorMessage(result);
        let path = url;
        try {
            path = new URL(url).pathname;
        } catch {
            /* keep the raw url */
        }
        this.pendingWarnings.push({
            Code: code,
            Message:
                `"${this.responseCtx?.ObjectName}": HTTP ${result.Status} on GET ${path}; skipped this parent` +
                (vendorMessage ? ` (rasa.io: ${vendorMessage})` : '') + '.',
            Data: { object: this.responseCtx?.ObjectName, path, vendorMessage },
        });
        return { Status: 200, Body: { results: [], metadata: { next_link: '', record_count: 0 } }, Headers: result.Headers };
    }

    /**
     * A per-parent contacts read (`/v2/messaging/{newsletter|blast|sequence}/{id}/contacts`). Every parent
     * gets the same request (paging only, no dates or filters), so a 400 there is about that parent, not
     * the request. The action feeds are not covered: they send a date window, and a 400 there can mean
     * the window was rejected, which must still fail the read.
     */
    private IsContactsRead(url: string): boolean {
        let path = url;
        try {
            path = new URL(url).pathname;
        } catch {
            /* match the raw url */
        }
        return /\/messaging\/(newsletter|blast|sequence)\/[^/?]+\/contacts\/?(\?|$)/.test(path);
    }

    /** rasa.io puts its error text in `metadata.errors`. */
    private VendorErrorMessage(result: RESTResponse): string | null {
        const metadata = this.AsRecord(this.AsRecord(result.Body)?.metadata);
        return typeof metadata?.errors === 'string' && metadata.errors.length > 0 ? metadata.errors : null;
    }

    private BuildRequestInit(method: string, headers: Record<string, string>, body?: unknown): RequestInit {
        const init: RequestInit = { method, headers, signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS) };
        if (body !== undefined && method.toUpperCase() !== 'GET') init.body = JSON.stringify(body);
        return init;
    }

    /** Normalizes a fetch Response, tolerating empty/non-JSON bodies (e.g. a 204 from DELETE). */
    private async ToRESTResponse(response: Response): Promise<RESTResponse> {
        const outHeaders: Record<string, string> = {};
        response.headers.forEach((value, key) => {
            outHeaders[key.toLowerCase()] = value;
        });
        const text = await response.text();
        let parsed: unknown = text;
        if (text.length === 0) parsed = null;
        else {
            try {
                parsed = JSON.parse(text) as unknown;
            } catch {
                /* leave as text — ExtractErrorMessage/NormalizeResponse both tolerate it */
            }
        }
        return { Status: response.status, Body: parsed, Headers: outHeaders };
    }

    /** `Retry-After` in seconds or as an HTTP-date; null when the vendor sent neither. */
    private RetryAfterMs(headers: Headers): number | null {
        const raw = headers.get('retry-after');
        if (!raw) return null;
        const seconds = Number(raw);
        if (Number.isFinite(seconds)) return Math.max(0, seconds * 1000);
        const when = Date.parse(raw);
        return Number.isFinite(when) ? Math.max(0, when - Date.now()) : null;
    }

    private IsRetriableNetworkError(err: unknown): boolean {
        if (!(err instanceof Error)) return false;
        const msg = err.message.toLowerCase();
        return ['timeout', 'abort', 'econnreset', 'econnrefused', 'enotfound', 'fetch failed'].some(t =>
            msg.includes(t),
        );
    }

    private Sleep(ms: number): Promise<void> {
        return new Promise(resolve => setTimeout(resolve, ms));
    }

    // ── Idiosyncrasy #4 — conditional per-record envelope unwrapping ──

    /**
     * Strips the rasa.io response envelope. TWO layers, both metadata-driven:
     *
     *  1. the LIST envelope — `{ code, event, metadata, results, status_code }` — via the object's
     *     `ResponseDataKey` (`results`, `results[].data`, `results[].lists`, …);
     *  2. the PER-RECORD envelope — rasa.io wraps some records JSON:API-style as `{ data, links }` —
     *     via the object's `Configuration.recordUnwrapPath`, which materializes the RealityProbe's
     *     `recordEnvelopeShape` verdict. Present ⇒ verdict was `nested` ⇒ unwrap. **Absent ⇒ we do NOT
     *     unwrap** — a missing verdict is DEFERRED, never resolved as "flat" by assumption. When an
     *     un-verdicted object nonetheless arrives looking exactly like the vendor's envelope
     *     (`{data, links}` and nothing else), we emit a `RECORD_ENVELOPE_UNVERIFIED` warning naming the
     *     object so the gap is loud in the run artifact rather than silently mis-mapped.
     */
    protected NormalizeResponse(rawBody: unknown, responseDataKey: string | null): Record<string, unknown>[] {
        const ctx = this.responseCtx;
        let records: Record<string, unknown>[];
        if (ctx?.NestedChild) {
            records = this.ExtractNestedChildren(rawBody, ctx.NestedChild, ctx.ObjectName);
            const state = this.fetchState;
            // Only a page that was asked for has paging. An object without pagination is read once
            // (the base's single-page read never builds a paged URL), so its next_link means nothing.
            if (state.RequestedLimit !== null) {
                state.NestedPage = this.ExtractPaginationInfo(rawBody, 'Offset', 1, state.RequestedOffset ?? 0, state.RequestedLimit);
            }
        } else {
            records = this.ExtractByPath(rawBody, ctx ? ctx.DataPath : responseDataKey);
            if (ctx && !ctx.UnwrapDeclared) this.FlagUndeclaredEnvelope(ctx.ObjectName, records);
        }
        // A parent-scoped read stamps the parent's id (`newsletter_id`), nested children included.
        const parentKey = this.fetchState.ParentKey;
        if (parentKey) for (const record of records) record[parentKey.Field] = parentKey.Value;
        for (const record of records) this.ClearZeroDates(record);
        return records;
    }

    /** Replaces rasa.io's zero-date marker ({@link RASA_ZERO_DATE}) with null on a record's own fields. */
    private ClearZeroDates(record: Record<string, unknown>): void {
        for (const [field, value] of Object.entries(record)) {
            if (typeof value === 'string' && RASA_ZERO_DATE.test(value)) record[field] = null;
        }
    }

    /**
     * Flattens a collection nested in its parent's records, stamping each child with its parent's key
     * (`results[].identifiers` → each identifier gets the contact's `id` as `contact_id`). A plain
     * `ExtractByPath` over the composed path drops the parent, leaving rows that can't be joined back. A
     * parent without a key contributes no rows: a child keyed to nothing is the defect this avoids. When
     * every parent on a page lacks the key, the page would silently yield nothing, so that is raised as
     * NESTED_PARENT_KEY_MISSING.
     */
    private ExtractNestedChildren(rawBody: unknown, nested: RasaNestedChild, objectName: string): Record<string, unknown>[] {
        const children: Record<string, unknown>[] = [];
        let parents = 0;
        let keyless = 0;
        for (const parent of this.ExtractByPath(rawBody, nested.ParentPath)) {
            parents++;
            const key = this.NestedParentKey(parent, nested);
            if (key == null) {
                keyless++;
                continue;
            }
            const carried: Record<string, unknown> = {};
            for (const field of nested.CarryFields) carried[field] = parent[field];
            for (const child of this.ExtractByPath(parent, nested.ChildPath)) {
                children.push({ ...child, ...carried, [nested.ChildKeyField]: key });
            }
        }
        if (parents > 0 && keyless === parents) this.WarnNestedKeyMissing(objectName, nested, parents);
        return children;
    }

    /**
     * A parent's key for its nested children: the declared `ParentKeyField`, else a field named like the
     * child's key column, else a name rasa.io used before ({@link RASA_FORMER_KEY_NAMES}). rasa.io renamed
     * the topic clouds' `person_id` to `contact_id` (seen 2026-12-16), and an install keeps the catalog it
     * was set up with, so the declared name alone would leave such an install with no rows.
     */
    private NestedParentKey(parent: Record<string, unknown>, nested: RasaNestedChild): unknown {
        for (const field of this.NestedKeyCandidates(nested)) {
            const value = parent[field];
            if (value != null && value !== '') return value;
        }
        return null;
    }

    /** The field names {@link NestedParentKey} tries, in order, without repeats. */
    private NestedKeyCandidates(nested: RasaNestedChild): string[] {
        const current = [nested.ParentKeyField, nested.ChildKeyField];
        const former = current.flatMap(name => RASA_FORMER_KEY_NAMES[name] ?? []);
        return [...new Set([...current, ...former])];
    }

    /** Raises NESTED_PARENT_KEY_MISSING once per object and sync pass (reset on the pass's first batch). */
    private WarnNestedKeyMissing(objectName: string, nested: RasaNestedChild, parents: number): void {
        if (this.nestedKeyWarned.has(objectName)) return;
        this.nestedKeyWarned.add(objectName);
        const tried = this.NestedKeyCandidates(nested);
        this.pendingWarnings.push({
            Code: 'NESTED_PARENT_KEY_MISSING',
            Message:
                `"${objectName}": none of the ${parents} parent records on a page has any of ${tried.map(f => `"${f}"`).join(', ')}, ` +
                `so none of their nested rows could be keyed and none were kept. Raised once per sync. ` +
                `The vendor may have renamed the field; check a raw response and amend parentKeyInjectionRequired.parentKeyField.`,
            Data: { object: objectName, parentKeyField: nested.ParentKeyField, childKeyField: nested.ChildKeyField, tried, parents },
        });
    }

    /**
     * Evaluates a dotted extraction path against a response body. A segment may be a plain key or a
     * `key[]` list segment; arrays are flattened either way, so `results`, `results[].data` and
     * `results[].data.topics` all resolve uniformly. A null path returns the body itself (array or object).
     */
    private ExtractByPath(body: unknown, path: string | null): Record<string, unknown>[] {
        if (body == null) return [];
        let current: unknown[] = Array.isArray(body) ? [...body] : [body];
        if (path) {
            for (const segment of path.split('.')) {
                const key = segment.endsWith('[]') ? segment.slice(0, -2) : segment;
                const next: unknown[] = [];
                for (const node of current) {
                    const record = this.AsRecord(node);
                    const value = record ? record[key] : undefined;
                    if (value == null) continue;
                    if (Array.isArray(value)) next.push(...value);
                    else next.push(value);
                }
                current = next;
            }
        }
        return current.filter((n): n is Record<string, unknown> => this.AsRecord(n) !== null);
    }

    /** Raises a one-per-fetch diagnostic when an un-verdicted object arrives inside the vendor envelope. */
    private FlagUndeclaredEnvelope(objectName: string, records: Record<string, unknown>[]): void {
        if (records.length === 0) return;
        const looksWrapped = records.every(r => {
            const keys = Object.keys(r);
            return keys.includes('data') && keys.every(k => k === 'data' || k === 'links');
        });
        if (!looksWrapped) return;
        if (this.pendingWarnings.some(w => w.Code === 'RECORD_ENVELOPE_UNVERIFIED' && w.Data?.object === objectName)) {
            return;
        }
        this.pendingWarnings.push({
            Code: 'RECORD_ENVELOPE_UNVERIFIED',
            Message:
                `"${objectName}": records arrived in the vendor's per-record envelope ({data,links}) but no ` +
                `recordEnvelopeShape verdict is declared for this object (Configuration.recordUnwrapPath is ` +
                `absent). The connector DEFERS rather than assuming a shape — re-run the reality probe for ` +
                `this object and amend the contract; field mapping is unreliable until then.`,
            Data: { object: objectName, observedTopLevelKeys: Object.keys(records[0]) },
        });
    }

    // ── Idiosyncrasy #2 — skip/limit + next_link paging ──────────────

    /**
     * rasa.io pages with `skip` + `limit` (NOT the base's `offset`/`limit`). The `skip` value is a
     * numeric offset on offset endpoints and an opaque token on the endpoints whose `next_link` carries
     * a non-numeric `skip` — {@link ExtractPaginationInfo} classifies it, we replay whichever it gave us.
     * `limit` is the object's declared `DefaultPageSize`.
     */
    protected override BuildPaginatedURL(
        basePath: string,
        obj: MJIntegrationObjectEntity,
        _page: number,
        offset: number,
        cursor?: string,
        effectivePageSize?: number,
    ): string {
        const cap = obj.DefaultPageSize ?? RASA_FALLBACK_PAGE_SIZE;
        // The base caps the page at the records still missing from its batch. A nested collection's page
        // is counted in parents, which say nothing about how many children they hold, so it asks for a full page.
        const wanted = this.responseCtx?.NestedChild ? cap : (effectivePageSize ?? cap);
        const limit = Math.max(1, Math.min(wanted, cap));
        this.fetchState.RequestedLimit = limit;
        this.fetchState.RequestedOffset = cursor ? null : offset;
        const params = new URLSearchParams();
        if (cursor) params.set('skip', cursor);
        else if (offset > 0) params.set('skip', String(offset));
        params.set('limit', String(limit));
        return `${basePath}${basePath.includes('?') ? '&' : '?'}${params.toString()}`;
    }

    /**
     * Drives the loop from the response-metadata envelope
     * (`PersonsApiResponseMetadata` / `InsightApiResponseMetadata` / v2 `ResponseMetadata`):
     * `next_link` is the vendor's own next-page URL. A short page (fewer records than requested) always
     * terminates — the vendor emits `next_link` past the end of the dataset, so it is not a sufficient
     * stop signal on its own.
     *
     * "Short" is measured against the `limit` actually requested, not the object's page size. The base
     * asks for less than a full page when only part of one fits the batch, and that page coming back
     * full is not the end of the data. Measured against the page size, a 200-record batch over a
     * 500-record page size read one page and stopped.
     */
    protected ExtractPaginationInfo(
        rawBody: unknown,
        _paginationType: PaginationType,
        _currentPage: number,
        currentOffset: number,
        pageSize: number,
    ): PaginationState {
        const root = this.AsRecord(rawBody);
        const metadata = this.AsRecord(root?.metadata);
        const totalRecords = typeof metadata?.record_count === 'number' ? metadata.record_count : undefined;
        // A nested collection pages by its PARENTS: 50 contacts can carry any number of identifiers.
        const ctx = this.responseCtx;
        const pagePath = ctx?.NestedChild ? ctx.NestedChild.ParentPath : (ctx?.DataPath ?? 'results');
        const returned = this.ExtractByPath(rawBody, pagePath).length;
        const requested = this.fetchState.RequestedLimit ?? pageSize;

        if (returned === 0 || (requested > 0 && returned < requested)) {
            return { HasMore: false, TotalRecords: totalRecords };
        }
        const nextLink = typeof metadata?.next_link === 'string' ? metadata.next_link : '';
        if (nextLink.length === 0) return { HasMore: false, TotalRecords: totalRecords };

        const skip = this.ReadSkipParam(nextLink);
        if (skip !== null && !/^\d+$/.test(skip)) {
            return { HasMore: true, NextCursor: skip, TotalRecords: totalRecords };
        }
        const nextOffset = skip !== null ? Number(skip) : currentOffset + returned;
        return { HasMore: true, NextOffset: nextOffset, TotalRecords: totalRecords };
    }

    /** Reads the `skip` query param out of a vendor `next_link`, tolerating a relative URL. */
    private ReadSkipParam(nextLink: string): string | null {
        try {
            return new URL(nextLink, RASA_API_HOST).searchParams.get('skip');
        } catch {
            return null;
        }
    }

    // ── Idiosyncrasy #3 — *_since watermarks ─────────────────────────

    /**
     * Appends the object's declared incremental filter — `Configuration.watermarkParam`
     * (`updated_since` / `created_since` / `archived_since`) — to every request of a watermarked
     * object. Applied HERE rather than in {@link BuildPaginatedURL} so it also reaches non-paginated
     * single-page fetches. Never invents a param name: silent metadata ⇒ full pull. When the object
     * declares `maxLookbackDays`, the value is bounded by the vendor's lookback window (see
     * {@link EffectiveWatermark}).
     */
    protected override AppendDefaultQueryParams(url: string, obj: MJIntegrationObjectEntity): string {
        const withDefaults = super.AppendDefaultQueryParams(url, obj);
        if (!obj.SupportsIncrementalSync) return withDefaults;
        const config = this.ObjectConfig(obj);
        const param = config.watermarkParam;
        if (!param) return withDefaults;
        // A windowed read sends its window's bounds in place of the watermark (see FetchParentScoped).
        const window = this.fetchState.Window;
        const watermark = window ? window.Since : this.EffectiveWatermark(config);
        if (!watermark) return withDefaults;
        let out = this.WithQueryParam(withDefaults, param, watermark);
        const upper = WATERMARK_UPPER_BOUND_PARAM[param];
        if (window?.Before && upper) out = this.WithQueryParam(out, upper, window.Before);
        return out;
    }

    /** Appends `name=value` unless the URL already carries `name`. */
    private WithQueryParam(url: string, name: string, value: string): string {
        if (new RegExp(`[?&]${name}=`, 'i').test(url)) return url;
        const separator = url.includes('?') ? '&' : '?';
        return `${url}${separator}${encodeURIComponent(name)}=${encodeURIComponent(value)}`;
    }

    /**
     * The watermark to send. Without `maxLookbackDays` it is the stored watermark (or none), moved back by
     * the object's `rereadHours`. With it, the vendor's oldest accepted instant (`now − maxLookbackDays`)
     * is sent on a first sync, so the vendor's seven-day default cannot truncate history, and replaces a
     * watermark older than it, which the vendor would reject outright (HTTP 400) and stall the object. A
     * clamp drops events between the old watermark and the window; the vendor no longer serves them, so
     * the warning only records the gap.
     */
    private EffectiveWatermark(config: RasaObjectConfig): string | null {
        const watermark = this.RereadFrom(this.currentWatermark, config);
        // A connection's own limit replaces the object default: rasa.io sets the limit per account.
        const days = config.maxLookbackDays ? (this.fetchState.Settings.maxLookbackDays ?? config.maxLookbackDays) : undefined;
        if (!days) return watermark;
        // Rounded UP to the next UTC midnight: stays inside the window, and every page of a pass sends the same value.
        const floorMs = Math.ceil((Date.now() - days * DAY_MS) / DAY_MS) * DAY_MS;
        const floor = new Date(floorMs).toISOString().replace(/\.\d{3}Z$/, 'Z');
        if (!watermark) return floor;
        const stored = Date.parse(watermark);
        if (Number.isNaN(stored) || stored >= floorMs) return watermark;
        if (!this.pendingWarnings.some(w => w.Code === 'WATERMARK_CLAMPED')) {
            this.pendingWarnings.push({
                Code: 'WATERMARK_CLAMPED',
                Message:
                    `Stored watermark ${this.currentWatermark} is older than the vendor's ${days}-day lookback; ` +
                    `fetching from ${floor}. Events before that are no longer available from rasa.io.`,
                Data: { watermark: this.currentWatermark, floor, maxLookbackDays: days },
            });
        }
        return floor;
    }

    /**
     * The stored watermark moved back by the object's `rereadHours`, so events from those hours are read
     * again (see {@link RasaObjectConfigSchema}). rasa.io's timestamps carry no offset and are UTC, so one
     * without an offset is read as UTC. Unparseable or absent ⇒ returned unchanged.
     */
    private RereadFrom(watermark: string | null, config: RasaObjectConfig): string | null {
        if (!watermark || !config.rereadHours) return watermark;
        const hasOffset = /(?:Z|[+-]\d{2}:?\d{2})$/i.test(watermark);
        const ms = Date.parse(hasOffset ? watermark : `${watermark}Z`);
        if (Number.isNaN(ms)) return watermark;
        return this.IsoSeconds(ms - config.rereadHours * HOUR_MS);
    }

    // ── Fetch orchestration ──────────────────────────────────────────

    /**
     * Thin wrapper around the base's metadata-driven fetch. It (a) publishes the per-object response
     * context the base's object-less `NormalizeResponse` signature can't carry, (b) bridges the frozen
     * contract's `accessPath.parentObject` onto the key the base's parent resolver reads, (c) tracks the
     * watermark high-water mark across the object's batches and emits it on the terminal batch, so a
     * mid-pass failure (which throws before we return) leaves the stored watermark untouched. A
     * parent-scoped object goes through {@link FetchParentScoped} instead of the base's per-parent loop.
     */
    public override async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        return this.fetchScope.run(RasaConnector.NewFetchState(this.ConnectionSettings(ctx.CompanyIntegration)), async () => {
            this.lastIntegrationID = ctx.CompanyIntegration.IntegrationID;
            const obj = this.GetCachedObject(ctx.CompanyIntegration.IntegrationID, ctx.ObjectName);
            this.AssertReadable(obj, ctx.ObjectName);
            this.PublishResponseContext(obj, ctx.ObjectName);
            this.BridgeAccessPathToParentConfig(obj);
            this.currentWatermark = ctx.WatermarkValue;
            if (this.IsFirstBatch(ctx)) {
                this.watermarkHighWater.delete(ctx.ObjectName);
                this.nestedKeyWarned.delete(ctx.ObjectName);
                this.parentIDCache.delete(this.ParentCacheKey(ctx));
            }

            const scoped = this.responseCtx?.ParentScoped ? await this.FetchParentScoped(ctx, obj) : null;
            const result = scoped?.Result ?? await this.FetchNestedPage(ctx);
            this.AdvanceWatermarkHighWater(ctx.ObjectName, obj, result.Records);

            const warnings = [...(result.Warnings ?? []), ...this.pendingWarnings];
            return {
                ...result,
                Warnings: warnings.length > 0 ? warnings : undefined,
                NewWatermarkValue: result.HasMore ? scoped?.SafeWatermark : this.FinalWatermark(ctx),
            };
        });
    }

    // ── Parent-scoped fetch: one bounded, resumable batch per call ───

    /**
     * Reads a parent-scoped object (`/v2/insights/newsletter/{id}/actions`) one batch per call, and
     * returns where to resume as `NextCursor`.
     *
     * The base's per-parent loop reads EVERY page of up to 10 parents in one call, so one call returns
     * however many records those parents hold. On a production install (MJ 6.1.6, 2026-11-06) four newsletters' 162k
     * action events came back as a single batch and the sync failed with "Maximum call stack size
     * exceeded", saving no watermark. Here each call reads pages until it has the engine's `BatchSize`
     * (or has visited {@link RASA_PARENTS_PER_CALL} parents), then stops mid-parent if it must.
     *
     * A windowed feed (see {@link WindowPlan}) is read window by window across all parents, oldest
     * first. When a window is done for every parent, nothing before its end is still unread, so the
     * next window's start is returned as a safe watermark. The engine persists that position, so an
     * interrupted multi-year backfill resumes from its last finished window, not from the start.
     *
     * Parents come from this connection's own record maps (see {@link ParentIDs}).
     *
     * Returns null when the object's parent can't be resolved; the base then handles it as before.
     */
    private async FetchParentScoped(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
    ): Promise<{ Result: FetchBatchResult; SafeWatermark?: string } | null> {
        const route = this.ParentRouteOf(obj);
        if (!route) return null;
        const parentIDs = await this.ParentIDs(ctx, route.ParentObject);
        if (parentIDs.length === 0) {
            return { Result: { Records: [], HasMore: false, Warnings: [{
                Code: 'ZERO_PARENTS',
                Message: `"${ctx.ObjectName}": this connection has no synced "${route.ParentObject}" records to read it through — sync "${route.ParentObject}" first.`,
                Data: { object: ctx.ObjectName, parentObject: route.ParentObject },
            }] } };
        }

        const plan = this.WindowPlan(obj);
        const resumed = this.DecodeParentCursor(ctx.CurrentCursor);
        let position: RasaParentCursor | null = resumed ?? { p: parentIDs[0], w: plan?.Start };
        if (plan && !position.w) position = { ...position, w: plan.Start };

        const budget = Math.max(1, ctx.BatchSize ?? RASA_FALLBACK_BATCH_SIZE);
        // A nested collection reads one page of parents per call (see FetchNestedPage).
        const pagesPerCall = this.responseCtx?.NestedChild ? 1 : RASA_PARENTS_PER_CALL;
        const records: ExternalRecord[] = [];
        let parentsVisited = 0;
        while (position && records.length < budget && parentsVisited < pagesPerCall) {
            const index = this.ParentIndex(parentIDs, position.p);
            if (index < 0) {
                position = this.NextWindow(position, plan, parentIDs);
                continue;
            }
            const parentID = parentIDs[index];
            // The cursor's parent is gone and ParentIndex moved on: its offset belongs to that parent.
            if (parentID !== position.p) position = { p: parentID, w: position.w };
            parentsVisited++;
            const page = await this.FetchOneParent(ctx, obj, route, parentID, position, plan, budget - records.length);
            for (const record of page.Records) records.push(record);
            if (page.HasMore) {
                position = { p: parentID, o: page.NextCursor ? undefined : page.NextOffset, c: page.NextCursor, w: position.w };
            } else if (index + 1 < parentIDs.length) {
                position = { p: parentIDs[index + 1], w: position.w };
            } else {
                position = this.NextWindow(position, plan, parentIDs);
            }
        }

        const safeWatermark = plan && position?.w && Date.parse(position.w) > Date.parse(plan.Start) ? position.w : undefined;
        return {
            Result: { Records: records, HasMore: position !== null, NextCursor: position ? this.EncodeParentCursor(position) : undefined },
            SafeWatermark: safeWatermark,
        };
    }

    /**
     * The base's paged read, with a nested collection (`results[].categories`) paged by its parents.
     *
     * The base fills a call until it holds `BatchSize` records and ends the object at the first page
     * that yields none. For a nested collection both count children, which say nothing about where the
     * parents' pages end: on a live install, a page of subscribers with no categories ended the
     * categories feed, and gathering 200 sparse categories ran past the engine's fetch timeout. So a
     * nested collection is read one page of parents per call (`BatchSize` 1 stops the base after one
     * page; {@link BuildPaginatedURL} still asks for a full page), and where to go next comes from that
     * page's parent paging.
     */
    private async FetchNestedPage(ctx: FetchContext): Promise<FetchBatchResult> {
        if (!this.responseCtx?.NestedChild) return super.FetchChanges(ctx);
        const state = this.fetchState;
        state.NestedPage = null;
        state.RequestedLimit = null;
        state.RequestedOffset = null;
        const page = await super.FetchChanges({ ...ctx, BatchSize: 1 });
        const parents = state.NestedPage as PaginationState | null;
        if (!parents) return page;
        return parents.HasMore
            ? { ...page, HasMore: true, NextOffset: parents.NextOffset, NextCursor: parents.NextCursor }
            : { ...page, HasMore: false };
    }

    /**
     * Reads one parent's pages, up to `budget` records, through the base's flat fetch: the base sees the
     * object with this parent's id already in its path, so its own paging, transport and record
     * conversion apply unchanged. Records get the parent's id in {@link NormalizeResponse}, before their
     * keys are read, because the event keys include it (`newsletter_id` + `id`).
     */
    private async FetchOneParent(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
        route: RasaParentRoute,
        parentID: string,
        position: RasaParentCursor,
        plan: RasaWindowPlan | null,
        budget: number,
    ): Promise<FetchBatchResult> {
        const state = this.fetchState;
        const path = (obj.APIPath ?? '').split(`{${route.TemplateVar}}`).join(encodeURIComponent(parentID));
        state.ObjectView = { Name: ctx.ObjectName, Obj: this.WithAPIPath(obj, path) };
        state.ParentKey = { Field: route.KeyField, Value: parentID };
        state.Window = plan && position.w ? { Since: position.w, Before: this.WindowEnd(position.w, plan) } : null;
        try {
            const page = await this.FetchNestedPage({
                ...ctx,
                BatchSize: budget,
                CurrentPage: undefined,
                CurrentOffset: position.o,
                CurrentCursor: position.c,
                AfterKeyValue: null,
            });
            // One parent's total says nothing about the object's, so it must not reach the engine's check.
            return { ...page, SourceTotalRecords: undefined } as FetchBatchResult;
        } finally {
            state.ObjectView = null;
            state.ParentKey = null;
            state.Window = null;
        }
    }

    /**
     * While one parent is read, the base must see the object with that parent's id substituted into its
     * path, so it takes its flat path. Everything else reads through to the cached entity.
     */
    protected override GetCachedObject(integrationID: string, objectName: string): MJIntegrationObjectEntity {
        const view = this.fetchScope.getStore()?.ObjectView;
        if (view && view.Name === objectName) return view.Obj;
        return super.GetCachedObject(integrationID, objectName);
    }

    /** The entity with only its `APIPath` replaced. Getters run against the real entity. */
    private WithAPIPath(obj: MJIntegrationObjectEntity, path: string): MJIntegrationObjectEntity {
        return new Proxy(obj, {
            get(target, prop) {
                if (prop === 'APIPath') return path;
                const value: unknown = Reflect.get(target, prop, target);
                return typeof value === 'function' ? (value as (...args: unknown[]) => unknown).bind(target) : value;
            },
        });
    }

    /**
     * The object's parent and key field, from its declared `parentObjectName` / `parentObjectIDFieldName`
     * (bridged from `accessPath` when only that is declared). Single-`{var}` paths only: every rasa.io
     * parent-scoped object has exactly one.
     */
    private ParentRouteOf(obj: MJIntegrationObjectEntity): RasaParentRoute | null {
        const vars = [...(obj.APIPath ?? '').matchAll(/\{(\w+)\}/g)].map(m => m[1]);
        if (vars.length !== 1) return null;
        let declared: Record<string, unknown> = {};
        try {
            declared = obj.Configuration ? (JSON.parse(obj.Configuration) as Record<string, unknown>) : {};
        } catch {
            return null;
        }
        const parent = declared.parentObjectName;
        if (typeof parent !== 'string' || parent.length === 0) return null;
        const keyField = typeof declared.parentObjectIDFieldName === 'string' && declared.parentObjectIDFieldName.length > 0
            ? declared.parentObjectIDFieldName
            : vars[0];
        return { TemplateVar: vars[0], ParentObject: parent, KeyField: keyField };
    }

    /** Parent ids per connection + object, loaded on an object's first batch and reused for the rest of the pass. */
    private readonly parentIDCache = new Map<string, Promise<string[]>>();

    private ParentCacheKey(ctx: FetchContext): string {
        return `${ctx.CompanyIntegration.ID}|${ctx.ObjectName}`;
    }

    /**
     * This connection's parent ids, sorted, from its own record maps.
     *
     * The base reads parents from the first entity map in the database whose external object has that
     * name, with no connection filter. With one rasa.io connection per account on one database, that can
     * be another connection's map, and then every parent is another account's: each read answers 404 and
     * the object syncs nothing. Record maps carry the connection, so they give
     * exactly this account's parents.
     */
    private ParentIDs(ctx: FetchContext, parentObject: string): Promise<string[]> {
        const key = this.ParentCacheKey(ctx);
        let pending = this.parentIDCache.get(key);
        if (!pending) {
            pending = this.ReadConnectionParentIDs(ctx, parentObject);
            this.parentIDCache.set(key, pending);
            pending.catch(() => this.parentIDCache.delete(key));
        }
        return pending;
    }

    private async ReadConnectionParentIDs(ctx: FetchContext, parentObject: string): Promise<string[]> {
        const ciID = ctx.CompanyIntegration.ID;
        const quoted = (value: string) => `'${value.replace(/'/g, "''")}'`;
        const rv = new RunView();
        const maps = await rv.RunView<{ EntityID: string }>({
            EntityName: 'MJ: Company Integration Entity Maps',
            ExtraFilter: `CompanyIntegrationID=${quoted(ciID)} AND ExternalObjectName=${quoted(parentObject)}`,
            Fields: ['EntityID'],
            ResultType: 'simple',
            IgnoreMaxRows: true,
        }, ctx.ContextUser);
        if (!maps.Success || maps.Results.length === 0) return [];
        const ids = await rv.RunView<{ ExternalSystemRecordID: string }>({
            EntityName: 'MJ: Company Integration Record Maps',
            ExtraFilter: `CompanyIntegrationID=${quoted(ciID)} AND EntityID=${quoted(maps.Results[0].EntityID)}`,
            Fields: ['ExternalSystemRecordID'],
            ResultType: 'simple',
            // RunView otherwise stops at the entity's UserViewMaxRows (1,000 by default): a long-running
            // account has more blasts than that, and every parent past the cap would never be read.
            IgnoreMaxRows: true,
        }, ctx.ContextUser);
        if (!ids.Success) throw new Error(`[rasa] could not load "${parentObject}" record maps: ${ids.ErrorMessage ?? 'unknown error'}`);
        return [...new Set(ids.Results.map(r => String(r.ExternalSystemRecordID)))].sort();
    }

    /**
     * Where `parentID` sits in the sorted parent list. A parent no longer listed (removed since the cursor
     * was written) resumes at the next id after it; -1 when none is left.
     */
    private ParentIndex(parentIDs: string[], parentID: string): number {
        const exact = parentIDs.indexOf(parentID);
        if (exact >= 0) return exact;
        return parentIDs.findIndex(id => id > parentID);
    }

    /**
     * A windowed feed's plan, or null for an object that isn't windowed. Windowed means its watermark
     * param has an upper-bound partner in {@link WATERMARK_UPPER_BOUND_PARAM}. The first window starts
     * at the effective watermark (the stored one, or the start of the lookback window); with neither,
     * the feed is read unbounded.
     */
    private WindowPlan(obj: MJIntegrationObjectEntity): RasaWindowPlan | null {
        if (!obj.SupportsIncrementalSync) return null;
        const config = this.ObjectConfig(obj);
        const upper = config.watermarkParam ? WATERMARK_UPPER_BOUND_PARAM[config.watermarkParam] : undefined;
        if (!upper) return null;
        const start = this.EffectiveWatermark(config);
        if (!start || Number.isNaN(Date.parse(start))) return null;
        const days = this.fetchState.Settings.historyWindowDays ?? RASA_HISTORY_WINDOW_DAYS;
        return { UpperParam: upper, Days: days, Start: start };
    }

    /** A window's end, or null when it reaches the present (the last window is left open-ended). */
    private WindowEnd(since: string, plan: RasaWindowPlan): string | null {
        const end = Date.parse(since) + plan.Days * DAY_MS;
        return end >= Date.now() ? null : this.IsoSeconds(end);
    }

    /** After the last parent: the next window from the first parent, or null when the feed is done. */
    private NextWindow(position: RasaParentCursor, plan: RasaWindowPlan | null, parentIDs: string[]): RasaParentCursor | null {
        if (!plan || !position.w) return null;
        const end = this.WindowEnd(position.w, plan);
        return end ? { p: parentIDs[0], w: end } : null;
    }

    private EncodeParentCursor(position: RasaParentCursor): string {
        return PARENT_CURSOR_PREFIX + JSON.stringify(position);
    }

    /** Reads back a cursor from {@link EncodeParentCursor}; anything else means "start from the beginning". */
    private DecodeParentCursor(cursor: string | undefined): RasaParentCursor | null {
        if (!cursor || !cursor.startsWith(PARENT_CURSOR_PREFIX)) return null;
        try {
            const parsed = this.AsRecord(JSON.parse(cursor.slice(PARENT_CURSOR_PREFIX.length)));
            if (!parsed || typeof parsed.p !== 'string') return null;
            return {
                p: parsed.p,
                o: typeof parsed.o === 'number' ? parsed.o : undefined,
                c: typeof parsed.c === 'string' ? parsed.c : undefined,
                w: typeof parsed.w === 'string' ? parsed.w : undefined,
            };
        } catch {
            return null;
        }
    }

    /** The connection's own settings from `CompanyIntegration.Configuration`; invalid or absent ⇒ none. */
    private ConnectionSettings(ci: MJCompanyIntegrationEntity): RasaConnectionSettings {
        try {
            const raw = ci.Configuration;
            if (!raw) return {};
            const parsed = RasaConnectionSettingsSchema.safeParse(JSON.parse(raw));
            return parsed.success ? parsed.data : {};
        } catch {
            return {};
        }
    }

    /** ISO-8601 to the second, the form the vendor's `*_since` params are sent in. */
    private IsoSeconds(ms: number): string {
        return new Date(ms).toISOString().replace(/\.\d{3}Z$/, 'Z');
    }

    /**
     * Refuses a read against an object that declares NO read door, instead of letting the base compose a
     * request against the API ROOT. A write-only object (empty `APIPath`, e.g. v1's retired `Lead Post`)
     * would be asked to read by a caller that syncs "all objects". Without this guard the empty path resolves to `GET {baseURL}/`, whose failure
     * mode is worse than an error: if the vendor root ever answers 200 (a status/banner document), the
     * envelope reader would treat that payload as this object's record set. Fail precisely and name the
     * cause instead.
     */
    private AssertReadable(obj: MJIntegrationObjectEntity, objectName: string): void {
        if ((obj.APIPath ?? '').trim().length > 0) return;
        throw new Error(
            `Object "${objectName}" declares no read path (APIPath is empty) and cannot be read. ` +
                `It is write-only in this connector's contract; use its per-operation write path instead.`,
        );
    }

    /** GetRecord also runs NormalizeResponse — publish the same response context first. */
    public override async GetRecord(ctx: GetRecordContext): Promise<ExternalRecord | null> {
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        return this.fetchScope.run(RasaConnector.NewFetchState(this.ConnectionSettings(ci)), () => {
            this.lastIntegrationID = ci.IntegrationID;
            this.PublishResponseContext(this.GetCachedObject(ci.IntegrationID, ctx.ObjectName), ctx.ObjectName);
            return super.GetRecord(ctx);
        });
    }

    private IsFirstBatch(ctx: FetchContext): boolean {
        return !ctx.CurrentOffset && !ctx.CurrentPage && !ctx.CurrentCursor && !ctx.AfterKeyValue;
    }

    /** Resolves and stores the extraction path + unwrap-verdict state for the object being fetched. */
    private PublishResponseContext(obj: MJIntegrationObjectEntity, objectName: string): void {
        const config = this.ObjectConfig(obj);
        this.responseCtx = {
            ObjectName: objectName,
            DataPath: this.EffectiveDataPath(obj, config),
            UnwrapDeclared: !!config.recordUnwrapPath,
            ParentScoped: /\{\w+\}/.test(obj.APIPath ?? ''),
            NestedChild: this.NestedChildOf(obj, config),
        };
    }

    /**
     * Reads a nested collection's parent-key declaration. Only a declaration that names the child field
     * (`childKeyField`) is acted on, so an object that merely notes the need keeps its old behaviour.
     * The parent path is the `ResponseDataKey` before its nesting (`results[].identifiers` → `results`).
     */
    private NestedChildOf(obj: MJIntegrationObjectEntity, config: RasaObjectConfig): RasaNestedChild | null {
        const inject = config.parentKeyInjectionRequired;
        if (!inject?.childKeyField) return null;
        const childPath = inject.nesting.join('.');
        const declaredKey = obj.ResponseDataKey ?? '';
        const suffix = `[].${childPath}`;
        const parentPath = declaredKey.endsWith(suffix) ? declaredKey.slice(0, -suffix.length) : 'results';
        return {
            ParentPath: parentPath.length > 0 ? parentPath : 'results',
            ChildPath: childPath,
            ParentKeyField: inject.parentKeyField,
            ChildKeyField: inject.childKeyField,
            CarryFields: inject.carryFields ?? [],
        };
    }

    /**
     * Composes the LIST path (`ResponseDataKey`) with the verdicted PER-RECORD unwrap path. The unwrap
     * verdict is anchored at the list root, so `results` + `data` → `results[].data`, and
     * `results[].topics` + `data.topics` → `results[].data.topics` (the probe's re-point: the declared
     * fields live under `data`, not at the record root). No verdict ⇒ the declared key verbatim.
     */
    private EffectiveDataPath(obj: MJIntegrationObjectEntity, config: RasaObjectConfig): string | null {
        const declaredKey = obj.ResponseDataKey && obj.ResponseDataKey.length > 0 ? obj.ResponseDataKey : null;
        const unwrap = config.recordUnwrapPath;
        if (!unwrap) return declaredKey;
        const listRoot = (declaredKey ?? 'results').split('[]')[0].split('.')[0];
        return `${listRoot}[].${unwrap}`;
    }

    /**
     * The frozen contract expresses an object's owner as `Configuration.accessPath.parentObject`; the
     * base's template-var resolver reads `Configuration.parentObjectName`. Same declared fact, two
     * spellings — bridged here (in memory only, never persisted) so a `{var}` path resolves its parent
     * instead of returning PARENT_UNRESOLVED. Additive: an existing `parentObjectName` always wins.
     */
    private BridgeAccessPathToParentConfig(obj: MJIntegrationObjectEntity): void {
        if (!/\{\w+\}/.test(obj.APIPath ?? '')) return;
        const parent = this.ObjectConfig(obj).accessPath?.parentObject;
        if (!parent) return;
        try {
            const raw = obj.Configuration;
            const parsed = raw ? (JSON.parse(raw) as Record<string, unknown>) : {};
            if (typeof parsed.parentObjectName === 'string' && parsed.parentObjectName.length > 0) return;
            obj.Configuration = JSON.stringify({ ...parsed, parentObjectName: parent });
        } catch {
            /* unparseable configuration — the base already warns and skips rather than guessing */
        }
    }

    /** Folds this batch's watermark-field values into the object's running high-water mark. */
    private AdvanceWatermarkHighWater(
        objectName: string,
        obj: MJIntegrationObjectEntity,
        records: ExternalRecord[],
    ): void {
        const field = obj.IncrementalWatermarkField;
        if (!field || records.length === 0) return;
        let best = this.watermarkHighWater.get(objectName) ?? null;
        for (const record of records) {
            const raw = record.Fields[field];
            if (typeof raw !== 'string' && typeof raw !== 'number') continue;
            const candidate = String(raw);
            const parsed = Date.parse(candidate);
            if (!Number.isFinite(parsed)) continue;
            if (best === null || parsed > Date.parse(best)) best = candidate;
        }
        if (best !== null) this.watermarkHighWater.set(objectName, best);
    }

    /** Terminal-batch watermark: the run's high-water mark, else the caller's value unchanged. */
    private FinalWatermark(ctx: FetchContext): string | undefined {
        const best = this.watermarkHighWater.get(ctx.ObjectName);
        this.watermarkHighWater.delete(ctx.ObjectName);
        return best ?? ctx.WatermarkValue ?? undefined;
    }

    // ── Write-path envelope helpers (generic CRUD stays generic) ─────

    /**
     * The generic `CreateRecord` is used as-is; only ID extraction is vendor-shaped. rasa.io returns the
     * new record inside the standard envelope — `PersonApiPostResponse.example` is
     * `{ code, metadata, results: [ { id } ] }` — so the base's root-level `body.id` probe finds nothing.
     * We look at `results[0]` and, when the per-record envelope is in play, `results[0].data`.
     */
    protected override ExtractIDFromResponse(response: RESTResponse, idLocation: string | null): string | undefined {
        if (idLocation && idLocation !== 'body') return super.ExtractIDFromResponse(response, idLocation);
        const root = this.AsRecord(response.Body);
        const results = root?.results;
        const first = Array.isArray(results) && results.length > 0 ? this.AsRecord(results[0]) : null;
        for (const candidate of [first, this.AsRecord(first?.data), root]) {
            if (!candidate) continue;
            const value = candidate.id;
            if (typeof value === 'string' || typeof value === 'number') return String(value);
        }
        return super.ExtractIDFromResponse(response, idLocation);
    }

    /** Vendor error envelope: `metadata.errors` alongside the standard `code` / `status_code`. */
    protected override ExtractErrorMessage(response: RESTResponse): string | undefined {
        const root = this.AsRecord(response.Body);
        const errors = this.AsRecord(root?.metadata)?.errors;
        if (typeof errors === 'string' && errors.length > 0) return errors;
        if (Array.isArray(errors) && errors.length > 0) return JSON.stringify(errors);
        return super.ExtractErrorMessage(response);
    }

    // ── Discovery — credential-free public schema of record ──────────

    /**
     * Enumerates the object universe from rasa.io's PUBLICLY-PUBLISHED v2 OpenAPI document, unioned with the persisted Declared metadata. Deliberately credential-free: the
     * runtime structure self-check runs without a token, so standard objects MUST re-yield without one.
     * A live credential is additive only (see {@link IntrospectSchema}). If the specs are unreachable the
     * method degrades to the persisted set rather than failing the sync.
     */
    public override async DiscoverObjects(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ExternalObjectSchema[]> {
        this.lastIntegrationID = companyIntegration.IntegrationID;
        const persisted = await super.DiscoverObjects(companyIntegration, contextUser);
        const spec = await this.LoadPublicSpecs();
        if (!spec) return persisted;

        const byName = new Map<string, ExternalObjectSchema>();
        for (const obj of persisted) byName.set(obj.Name.toLowerCase(), obj);

        const declaredBySchema = this.IndexDeclaredObjectsByRecordSchema(companyIntegration.IntegrationID);
        const declaredDoors = this.IndexDeclaredDoors(companyIntegration.IntegrationID);
        for (const recordType of spec.RecordTypes) {
            const mapped = declaredBySchema.get(recordType.DefinitionName);
            const name = mapped ?? this.DeriveObjectName(recordType.DefinitionName);
            // A spec record type whose DOOR is already served by a Declared object is that same
            // resource under its schema-derived alias, NOT a second object. Name dedup alone cannot
            // catch this: `DeriveObjectName('CommunitiesApiGetResponseItem')` yields the PLURAL
            // `Communities`, which never collides with the Declared singular `Community` — so the
            // pre-fix code emitted BOTH, i.e. two objects (two target tables) for one endpoint.
            // The door is the structural identity of a resource; compare on that.
            if (!mapped && declaredDoors.has(this.NormalizeDoor(recordType.Door))) continue;
            // An undeclared door with a path parameter (`/analytics/newsletter/{id}/articles`) is only
            // fetchable through a declared parent binding, which a spec-only object does not have —
            // emitted, it is a selectable table whose every sync fails PARENT_UNRESOLVED. Parent-scoped
            // resources enter the catalog through Declared metadata (`accessPath.parentObject`) only.
            if (!mapped && /\{[^}]+\}/.test(recordType.Door)) continue;
            if (byName.has(name.toLowerCase())) continue;
            byName.set(name.toLowerCase(), {
                Name: name,
                Label: name,
                Description:
                    recordType.Summary ??
                    `Record type "${recordType.DefinitionName}" exposed at ${recordType.Door} (rasa.io public OpenAPI).`,
                SupportsIncrementalSync: false,
                SupportsWrite: false,
            });
        }
        return [...byName.values()];
    }

    /**
     * Fields for one object: the persisted Declared set, unioned with every property the PUBLIC spec
     * declares on the object's backing definitions (`Configuration.recordSchemas`). Credential-free —
     * a token contributes nothing here. Declared entries win on collision; spec-only properties are
     * appended so a vendor schema addition surfaces without a metadata re-extract.
     */
    public override async DiscoverFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo,
    ): Promise<ExternalFieldSchema[]> {
        this.lastIntegrationID = companyIntegration.IntegrationID;
        const declared = await this.SafeDeclaredFields(companyIntegration, objectName, contextUser);
        const schemaNames = this.RecordSchemaNamesFor(companyIntegration.IntegrationID, objectName);
        const spec = schemaNames.length > 0 ? await this.LoadPublicSpecs() : null;
        if (!spec) return declared;

        const byName = new Map<string, ExternalFieldSchema>();
        for (const field of declared) byName.set(field.Name.toLowerCase(), field);
        for (const schemaName of schemaNames) {
            for (const field of this.FieldsFromDefinition(spec.Definitions, schemaName)) {
                if (!byName.has(field.Name.toLowerCase())) byName.set(field.Name.toLowerCase(), field);
            }
        }
        return [...byName.values()];
    }

    /**
     * Sample-union enrichment (MJ connector standard): after the cache-driven introspection, sample each
     * object's LIVE read shape and union it into the declared field set — this is where a tenant's own
     * custom person attributes reach the schema. Best-effort; a sample failure leaves the declared set
     * untouched. Overrides `IntrospectSchema`, NOT `DiscoverFields` (which would recurse into
     * `DiscoverFieldsViaFetch`'s own fallback).
     *
     * SEQUENTIAL. When {@link FetchChanges} kept its per-object response context on INSTANCE state,
     * sampling with `Promise.all` raced: every concurrent call overwrote `responseCtx`, so a response
     * was normalized against some OTHER object's `DataPath`, matched nothing, and yielded ZERO records —
     * cleanly, with no throw and no warning. Observed live: 17 of 18 objects that reached the sampler
     * logged `rows=0 | cols: []`, and the resulting all-null field widths were what made the
     * framework's unknown-width defect drop 8,841 records. The context now lives in a per-call
     * {@link fetchScope}, so concurrent fetches are safe; sampling stays sequential to keep discovery's
     * load on the vendor to one request at a time.
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<SourceSchemaInfo> {
        const info = await super.IntrospectSchema(companyIntegration, contextUser);
        for (const obj of info.Objects) {
            try {
                const sampled = await this.DiscoverFieldsViaFetch(companyIntegration, obj.ExternalName, contextUser);
                obj.Fields = mergeDeclaredWithSampledFields(obj.Fields, sampled);
            } catch (err) {
                // Best-effort — the declared set stands. But NEVER swallow silently: a bare `catch {}`
                // here is what hid 16 objects failing before they ever reached the sampler.
                console.warn(
                    `[RasaConnector.IntrospectSchema] sample-union skipped for "${obj.ExternalName}": ` +
                        `${err instanceof Error ? err.message : String(err)}`,
                );
            }
        }
        return info;
    }

    /** Declared fields, tolerating an object the cache doesn't carry (a spec-only discovery). */
    private async SafeDeclaredFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo,
    ): Promise<ExternalFieldSchema[]> {
        try {
            return await super.DiscoverFields(companyIntegration, objectName, contextUser);
        } catch {
            return [];
        }
    }

    /** The Swagger definition name(s) backing an object, per its declared `Configuration.recordSchemas`. */
    private RecordSchemaNamesFor(integrationID: string, objectName: string): string[] {
        try {
            return this.ObjectConfig(this.GetCachedObject(integrationID, objectName)).recordSchemas ?? [];
        } catch {
            return [];
        }
    }

    /** Reverse index: Swagger definition name → the Declared object that claims it. */
    private IndexDeclaredObjectsByRecordSchema(integrationID: string): Map<string, string> {
        const index = new Map<string, string>();
        for (const obj of this.ActiveObjects(integrationID)) {
            for (const schemaName of this.ObjectConfig(obj).recordSchemas ?? []) {
                if (!index.has(schemaName)) index.set(schemaName, obj.Name);
            }
        }
        return index;
    }

    /**
     * The set of doors (normalized endpoint paths) already served by a Declared object. Used to suppress
     * spec-only "objects" that are really an alias of a Declared resource — see the door test in
     * {@link DiscoverObjects}. Both the frozen contract's `accessPath.door` and the row's own `APIPath`
     * are indexed, since either may carry the endpoint for a given object.
     */
    private IndexDeclaredDoors(integrationID: string): Set<string> {
        const doors = new Set<string>();
        for (const obj of this.ActiveObjects(integrationID)) {
            for (const raw of [this.ObjectConfig(obj).accessPath?.door, obj.APIPath]) {
                const normalized = this.NormalizeDoor(raw);
                if (normalized.length > 0) doors.add(normalized);
            }
        }
        return doors;
    }

    /**
     * Canonical form of an endpoint path for identity comparison: version segment dropped (a Declared
     * `APIPath` carries `/v1`|`/v2`; a Swagger 2.0 path key does not — the prefix lives in `basePath`),
     * path parameters collapsed to `{}` (`/persons/{id}/topics` ≡ `/persons/{person_id}/topics`), and
     * casing/trailing slashes normalized.
     */
    private NormalizeDoor(path: string | null | undefined): string {
        if (!path) return '';
        return path
            .replace(/^\/?(v\d+)\//i, '/')
            .replace(/\{[^}]*\}/g, '{}')
            .replace(/\/+$/, '')
            .toLowerCase();
    }

    /**
     * Every ACTIVE IntegrationObject for this integration, read from the same engine cache the base
     * class reads (`IntegrationEngineBase.GetActiveIntegrationObjects`). Empty when the engine has not
     * been configured yet — discovery then degrades to the spec-only naming, never throws.
     */
    private ActiveObjects(integrationID: string): MJIntegrationObjectEntity[] {
        try {
            return IntegrationEngineBase.Instance.GetActiveIntegrationObjects(integrationID);
        } catch {
            return [];
        }
    }

    // ── Public-spec reading ──────────────────────────────────────────

    /**
     * Fetches rasa.io's public v2 Swagger document with NO credential, and walks
     * every readable operation to enumerate RECORD TYPES (not entry points): each GET's success schema
     * is resolved through the `{code, metadata, results[]}` envelope down to the item definition. Only
     * the item type itself is yielded — nested `$ref`'d sub-objects are NOT promoted to record types
     * (see {@link EnumerateRecordTypes}). Cached for the process lifetime.
     */
    private async LoadPublicSpecs(): Promise<{ Definitions: Record<string, SwaggerSchema>; RecordTypes: SpecRecordType[] } | null> {
        if (this.specCache) return this.specCache;
        const docs: SwaggerDoc[] = [];
        for (const url of RASA_PUBLIC_SPEC_URLS) {
            const doc = await this.FetchSpec(url);
            if (doc) docs.push(doc);
        }
        if (docs.length === 0) return null;

        const definitions: Record<string, SwaggerSchema> = {};
        for (const doc of docs) Object.assign(definitions, doc.definitions ?? {});
        const recordTypes: SpecRecordType[] = [];
        const seen = new Set<string>();
        for (const doc of docs) {
            for (const found of this.EnumerateRecordTypes(doc, definitions)) {
                if (seen.has(found.DefinitionName)) continue;
                seen.add(found.DefinitionName);
                recordTypes.push(found);
            }
        }
        this.specCache = { Definitions: definitions, RecordTypes: recordTypes };
        return this.specCache;
    }

    private async FetchSpec(url: string): Promise<SwaggerDoc | null> {
        try {
            const response = await fetch(url, {
                method: 'GET',
                headers: { Accept: 'application/json' },
                signal: AbortSignal.timeout(SPEC_FETCH_TIMEOUT_MS),
            });
            if (!response.ok) return null;
            return (await response.json()) as SwaggerDoc;
        } catch {
            return null; // offline / blocked — discovery degrades to the persisted Declared set
        }
    }

    /** Walks every readable operation in one document, yielding the record types it exposes. */
    private EnumerateRecordTypes(doc: SwaggerDoc, definitions: Record<string, SwaggerSchema>): SpecRecordType[] {
        const out: SpecRecordType[] = [];
        for (const [path, operations] of Object.entries(doc.paths ?? {})) {
            for (const [method, operation] of Object.entries(operations)) {
                if (method.toLowerCase() !== 'get') continue;
                const schema = operation.responses?.['200']?.schema ?? operation.responses?.['201']?.schema;
                const itemName = this.ResolveRecordDefinitionName(schema, definitions);
                if (!itemName) continue;
                out.push({ DefinitionName: itemName, Door: path, Summary: operation.summary });
                // Deliberately NOT promoting `$ref`'d child properties to objects. A child definition
                // (`AttributesItem`, `UserAction`, `AnalyticsActivityData`, `ExternalIdentifier`, …) is a
                // nested structure of its parent record, reachable only THROUGH the parent's door. Emitted
                // as a top-level object it carries no door of its own, so it can never be fetched — a
                // permanently-empty target table. When a child collection IS independently syncable, the
                // Declared metadata says so with its own `accessPath` (door + nesting) and its
                // `recordSchemas` claims the definition, so `declaredBySchema` already maps it and it is
                // already present in `persisted`. Promoting the UNdeclared remainder can therefore only
                // ever manufacture junk. Measured on rasa.io: this loop plus plural-alias duplication
                // inflated discovery to 52 objects against 34 Declared.
            }
        }
        return out;
    }

    /** Descends the `{code, metadata, results[]}` envelope to the item definition name. */
    private ResolveRecordDefinitionName(
        schema: SwaggerSchema | undefined,
        definitions: Record<string, SwaggerSchema>,
    ): string | null {
        const rootName = this.RefName(schema);
        const root = rootName ? definitions[rootName] : schema;
        if (!root) return null;
        const results = root.properties?.results;
        const itemName = this.RefName(results?.items) ?? this.RefName(results);
        if (itemName) {
            const item = definitions[itemName];
            // One more hop when the item is itself the {data, links} per-record envelope.
            const inner = this.RefName(item?.properties?.data);
            return inner ?? itemName;
        }
        return rootName;
    }

    private RefName(schema: SwaggerSchema | undefined): string | null {
        const ref = schema?.$ref;
        if (typeof ref !== 'string') return null;
        const parts = ref.split('/');
        return parts.length > 0 ? parts[parts.length - 1] : null;
    }

    /** Maps a Swagger definition's properties onto ExternalFieldSchema. Constraints come from the spec only. */
    private FieldsFromDefinition(
        definitions: Record<string, SwaggerSchema>,
        definitionName: string,
    ): ExternalFieldSchema[] {
        const definition = definitions[definitionName];
        if (!definition?.properties) return [];
        const required = new Set(definition.required ?? []);
        return Object.entries(definition.properties).map(([name, property]) => ({
            Name: name,
            Label: name,
            Description: property.description,
            DataType: property.format ?? property.type ?? 'string',
            IsRequired: required.has(name),
            IsUniqueKey: false,
            IsReadOnly: false,
            MaxLength: typeof property.maxLength === 'number' ? property.maxLength : null,
        }));
    }

    /** Human-readable object name for a spec-only record type (`PersonsApiGetResponseItem` → `Persons`). */
    private DeriveObjectName(definitionName: string): string {
        const stripped = definitionName
            .replace(/(Api)?(Get|Post|Put|Patch|Delete)?(Response|Request|Body)?(Item)?$/i, '')
            .replace(/(Api)$/i, '');
        const base = stripped.length > 0 ? stripped : definitionName;
        return base.replace(/([a-z0-9])([A-Z])/g, '$1 $2').trim();
    }

    // ── Connection test ──────────────────────────────────────────────

    /**
     * Proves the whole auth chain end-to-end: mint the JWT and spend it on a read. Uses
     * `GET /v2/lists?limit=1` — the smallest documented readable surface every v2 client can reach.
     */
    public async TestConnection(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ConnectionTestResult> {
        try {
            const config = await this.ParseConfig(companyIntegration, contextUser);
            const token = await this.MintToken(config);
            const response = await fetch(`${this.HostOf(config)}/v2/lists?limit=1`, {
                method: 'GET',
                headers: { ...this.TokenHeaders(token), Accept: 'application/json' },
                signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
            });
            if (!response.ok) {
                return { Success: false, Message: `Connection failed: HTTP ${response.status} from GET /v2/lists` };
            }
            return {
                Success: true,
                Message: 'Connected to rasa.io: token minted and GET /v2/lists succeeded',
                ServerVersion: 'rasa.io API v2',
            };
        } catch (err) {
            return { Success: false, Message: `Connection failed: ${err instanceof Error ? err.message : String(err)}` };
        }
    }

    // ── Configuration parsing ────────────────────────────────────────

    /**
     * Credential record first (the supported path), CompanyIntegration.Configuration as the fallback. The
     * connection's `accountGuid` setting wins over one on the credential, so connections sharing one
     * credential can each read their own account.
     */
    private async ParseConfig(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser?: UserInfo,
        provider?: IMetadataProvider,
    ): Promise<RasaConnectionConfig> {
        let config: RasaConnectionConfig;
        if (companyIntegration.CredentialID) {
            config = await this.ParseConfigFromCredential(companyIntegration.CredentialID, contextUser, provider);
        } else if (companyIntegration.Configuration) {
            config = this.NormalizeConfigValues(JSON.parse(companyIntegration.Configuration) as Record<string, unknown>);
        } else {
            throw new Error('[rasa] connector requires either a CredentialID or a CompanyIntegration.Configuration JSON');
        }
        const account = this.ConnectionAccountGuid(companyIntegration);
        return account ? { ...config, AccountGuid: account } : config;
    }

    /**
     * The connection's `accountGuid` setting. A value that is set but unusable fails here rather than
     * being dropped: a token minted without its account reads nothing, and every sync would succeed empty.
     */
    private ConnectionAccountGuid(ci: MJCompanyIntegrationEntity): string | undefined {
        let raw: unknown;
        try {
            raw = ci.Configuration ? (JSON.parse(ci.Configuration) as Record<string, unknown>).accountGuid : undefined;
        } catch {
            return undefined;
        }
        if (raw === undefined || raw === null) return undefined;
        if (typeof raw !== 'string' || raw.trim().length === 0) {
            throw new Error('[rasa] the connection setting accountGuid must be the rasa.io account GUID as a non-empty string');
        }
        return raw.trim();
    }

    private async ParseConfigFromCredential(
        credentialID: string,
        contextUser?: UserInfo,
        provider?: IMetadataProvider,
    ): Promise<RasaConnectionConfig> {
        const md = provider ?? new Metadata();
        const credential = await md.GetEntityObject<MJCredentialEntity>('MJ: Credentials', contextUser);
        await credential.Load(credentialID);
        if (!credential.Values) throw new Error('[rasa] credential record has no Values JSON');
        return this.NormalizeConfigValues(JSON.parse(credential.Values) as Record<string, unknown>);
    }

    /** Case-insensitive key matching over the credential payload, then strict Zod validation. */
    private NormalizeConfigValues(values: Record<string, unknown>): RasaConnectionConfig {
        const read = (...aliases: string[]): string | undefined => {
            for (const [key, value] of Object.entries(values)) {
                if (typeof value !== 'string' || value.length === 0) continue;
                if (aliases.includes(key.toLowerCase())) return value;
            }
            return undefined;
        };
        const parsed = RasaConnectionConfigSchema.safeParse({
            ClientId: read('clientid', 'client_id'),
            ClientSecret: read('clientsecret', 'client_secret'),
            BaseURL: WithScheme(read('baseurl', 'base_url', 'host')),
            AccountGuid: read('accountguid', 'account_guid')?.trim() || undefined,
        });
        if (!parsed.success) {
            const missing = parsed.error.issues.map(i => i.path.join('.')).join(', ');
            const legacy = read('apikey', 'api_key', 'username', 'password') !== undefined
                ? ' This looks like a v1 credential (username/password/API key); rasa.io v2 needs a client ID and secret from the rasa.io dashboard.'
                : '';
            throw new Error(`[rasa] configuration is missing or invalid for: ${missing} (need ClientId, ClientSecret).${legacy}`);
        }
        return parsed.data;
    }

    // ── Small shared helpers ─────────────────────────────────────────

    /** Parses an IntegrationObject's Configuration JSON into the typed per-object shape. */
    private ObjectConfig(obj: MJIntegrationObjectEntity): RasaObjectConfig {
        try {
            const raw = obj.Configuration;
            if (!raw) return {};
            const parsed = RasaObjectConfigSchema.safeParse(JSON.parse(raw));
            return parsed.success ? parsed.data : {};
        } catch {
            return {};
        }
    }

    /** Narrows an unknown to a plain object record, or null. */
    private AsRecord(value: unknown): Record<string, unknown> | null {
        return value !== null && typeof value === 'object' && !Array.isArray(value)
            ? (value as Record<string, unknown>)
            : null;
    }
}
