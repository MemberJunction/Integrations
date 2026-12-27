/**
 * SFMCConnector — Salesforce Marketing Cloud **ENGAGEMENT** (formerly ExactTarget / Fuel).
 *
 * ONE VENDOR, TWO TRANSPORTS. Marketing Cloud Engagement is genuinely dual-protocol and the vendor says
 * so itself ("The APIs don't have full parity, and you may need to use both SOAP and REST"). Every
 * Integration Object row therefore carries a `Configuration.transport` marker of `rest` or `soap`, and
 * THAT marker — never a list in this file — decides how the object is read and written:
 *
 *   • `rest` → a JSON request against the tenant's REST instance URL using the IO's `APIPath` + method,
 *              paged with the vendor's `$`-prefixed params (`$page` / `$pageSize` / `$orderBy`).
 *   • `soap` → a POST of a partnerAPI envelope to the tenant's SOAP instance URL, where the OAuth token
 *              rides the `<fueloauth>` SOAP header and `RetrieveRequest.ObjectType` selects the record
 *              set, paged by `OverallStatus=MoreDataAvailable` → `ContinueRequest(RequestID)`.
 *
 * SOAP rides over HTTP here: this class extends `BaseRESTIntegrationConnector`. The engine exports only
 * `BaseIntegrationConnector` and `BaseRESTIntegrationConnector` — there is NO `BaseSOAPIntegrationConnector`
 * in this framework, and inventing one would be a fiction.
 *
 * ZERO TENANT HOST IS BAKED. The vendor's hosts are tenant-subdomained (`{subdomain}.rest.…` /
 * `{subdomain}.soap.…`), and the REST and SOAP base URIs are READ FROM THE TOKEN RESPONSE
 * (`rest_instance_url` / `soap_instance_url`). Only if the token response omits them does the connector
 * fall back to an operator override and then to substituting the connection's own subdomain into the
 * documented template. No host, subdomain, MID or account id appears anywhere in this file.
 *
 * WHY THE CRUD + FETCH METHODS ARE OVERRIDDEN (the "genuinely idiosyncratic" branch of the routing rule):
 *   1. The SOAP half has ONE URL for every object and selects the object INSIDE a posted XML envelope —
 *      the base's `baseURL + APIPath` GET cannot express that.
 *   2. The REST half addresses path parameters in Express style (`/hub/v1/campaigns/:id/assets`), which
 *      the base's `{ID}`-only `SubstituteIDInPath` leaves literal — a broken URL.
 *   3. REST pagination uses `$`-prefixed params with a PER-ENDPOINT page-size maximum, which the base's
 *      generic `page`/`pageSize` builder does not emit.
 * Everything those overrides need still comes from METADATA (the IO's `Configuration.transport`,
 * `soapObjectType`, `pagination`, `incrementalFilterFormat`, `IncrementalWatermarkField`,
 * `StableOrderingKey`, the per-operation `Create*`/`Update*`/`Delete*` columns and the declared IOF set).
 * There is NO object catalog, NO field catalog and NO constraint baked into this file.
 *
 * DATA EXTENSIONS ARE DISCOVERED, NEVER DECLARED. The MECHANISM (`DataExtension`, `DataExtensionField`,
 * `DataExtensionObject[key]`) is vendor-wide and lives in metadata; the individual Data Extensions of a
 * connection are enumerated AT RUNTIME by `DiscoverObjects` (SOAP Retrieve of `DataExtension`) and their
 * columns by `DiscoverFields` (SOAP Retrieve of `DataExtensionField`). Every SFMC Data Extension is
 * customer-defined, so a DE row's columns are tenant-specific by construction and reach
 * `ExternalRecord.Fields` verbatim (full-record pass-through) for the framework's custom-column capture.
 * `DiscoveryIsAuthoritative` stays FALSE — nothing may EVER be deactivated from a discovery result.
 *
 * THROTTLING IS TRANSPORT-SPECIFIC. The vendor documents SOAP throttling as **HTTP 500** carrying a SOAP
 * fault (`faultstring`=`Rate Limited`, `apifault/Code`=17) and REST throttling as **HTTP 429** with a JSON
 * body (`errorcode` 50100 with `Retry-After`, or 50200 with none). `ClassifyError` branches on transport
 * and treats throttle-shaped 500s as retryable-with-backoff rather than fatal — a SOAP service returns 500
 * for application faults, so HTTP status alone is never the signal.
 *
 * NOTHING FROM A NEIGHBOURING PRODUCT: no `api.salesforce.com` / Data Cloud (Marketing Cloud NEXT), no
 * `pi.pardot.com` (Account Engagement), no SOQL / `/services/data` / sObject describe (Salesforce CRM,
 * which ships its own connector).
 */
import { RegisterClass } from '@memberjunction/global';
import { Metadata, type UserInfo } from '@memberjunction/core';
import type {
    MJCompanyIntegrationEntity,
    MJCredentialEntity,
    MJIntegrationObjectEntity,
    MJIntegrationObjectFieldEntity,
} from '@memberjunction/core-entities';
import { IntegrationEngineBase } from '@memberjunction/integration-engine-base';
import { z } from 'zod';
import {
    BaseIntegrationConnector,
    BaseRESTIntegrationConnector,
    ClassifyError,
    computeContentHash,
    serializeKeyValue,
    type ConnectionTestResult,
    type CreateRecordContext,
    type CRUDResult,
    type DeleteRecordContext,
    type ExternalFieldSchema,
    type ExternalObjectSchema,
    type ExternalRecord,
    type FetchBatchResult,
    type FetchContext,
    type FetchWarning,
    type GetRecordContext,
    type OAuth2GrantType,
    type OAuth2Token,
    type OAuth2TokenRequest,
    type PaginationState,
    type PaginationType,
    type RESTAuthContext,
    type RESTResponse,
    type SourceFieldInfo,
    type SourceObjectInfo,
    type SourceSchemaInfo,
    type SyncErrorCode,
    type UpdateRecordContext,
} from '@memberjunction/integration-engine';
import { mergeDeclaredWithSampledFields } from '@memberjunction/connector-schema-merge';

// ─── Wire constants (PROTOCOL mechanics only — never an object/field catalog) ────────────────────
// Every value below is a transport constant proven by the pinned vendor corpus
// (packages/Integration/connectors-registry/sfmc/sources/). The vendor's object and field universe
// lives in metadata and in runtime discovery — never here.

/** Tenant-subdomained host templates. Used ONLY when the token response carries no instance URL. */
const AUTH_HOST_TEMPLATE = 'https://{subdomain}.auth.marketingcloudapis.com';
const REST_HOST_TEMPLATE = 'https://{subdomain}.rest.marketingcloudapis.com';
const SOAP_HOST_TEMPLATE = 'https://{subdomain}.soap.marketingcloudapis.com/Service.asmx';
/** The v2 token endpoint path (Configuration.BaseURIModel.template.tokenPath). */
const TOKEN_PATH = '/v2/token';
/** partnerAPI target namespace (etframework.partnerAPI.wsdl `targetNamespace`). */
const PARTNER_NS = 'http://exacttarget.com/wsdl/partnerAPI';
/** SOAP 1.1 envelope namespace. */
const SOAP_ENVELOPE_NS = 'http://schemas.xmlsoap.org/soap/envelope/';
/** XML Schema instance namespace — needed for `xsi:type` on Filter/Objects and `xsi:nil` on results. */
const XSI_NS = 'http://www.w3.org/2001/XMLSchema-instance';
/** Documented SOAP batch ceiling: "The SOAP API returns up to 2500 records at a time per retrieve call." */
const SOAP_BATCH_SIZE = 2500;
/** `RetrieveResponseMsg.OverallStatus` value that means "another batch is waiting". */
const MORE_DATA_AVAILABLE = 'MoreDataAvailable';
/** `apifault/Code` the vendor's own Rate Limiting page shows on a throttled SOAP call (HTTP 500). */
const SOAP_THROTTLE_FAULT_CODE = '17';
/** REST throttle custom error codes (error-handling.json: 50100 with Retry-After, 50200 without). */
const REST_THROTTLE_ERROR_CODES = new Set([50100, 50200]);
/** Refresh margin on the short (~20 min) SFMC token — re-mint well before a long sync crosses expiry. */
const TOKEN_REFRESH_MARGIN_MS = 180_000;
/** Fallback DE row-read ObjectType prefix when the Integration row declares no DynamicObjectModel. */
const DEFAULT_DE_ROW_OBJECT_TYPE = 'DataExtensionObject';
/** Fallback ObjectType for enumerating a business unit's Data Extensions. */
const DEFAULT_DE_OBJECT_TYPE = 'DataExtension';
/** Fallback ObjectType for enumerating a Data Extension's columns. */
const DEFAULT_DE_FIELD_OBJECT_TYPE = 'DataExtensionField';
/** Max pages a single REST fetch call will walk before yielding back to the engine (runaway guard). */
const MAX_REST_PAGES_PER_CALL = 500;
/** Max SOAP continuation batches a single fetch call will walk before yielding (runaway guard). */
const MAX_SOAP_BATCHES_PER_CALL = 200;
/** Parallelism cap for the best-effort sample-union sweep in IntrospectSchema. */
const INTROSPECT_CONCURRENCY = 8;

// ─── Types ───────────────────────────────────────────────────────────────────────────────────────

/** Which wire protocol an Integration Object rides. Read from `Configuration.transport`. */
export type SFMCTransport = 'rest' | 'soap';

/** The four partnerAPI operations this connector issues (WSDL `soapAction` values). */
export type SFMCSoapOperation = 'Retrieve' | 'Create' | 'Update' | 'Delete';

/** Resolved per-connection settings (credential store ∪ CompanyIntegration.Configuration). */
export interface SFMCConfig {
    ClientID: string;
    ClientSecret: string;
    /** Tenant subdomain — the ONLY tenant identifier the connector ever sees, and it comes from config. */
    Subdomain: string;
    /** Optional business-unit MID sent as `account_id` on the token request. */
    AccountID: string | null;
    /** Optional space-delimited scope list. */
    Scope: string | null;
    /** Operator override for the AUTH host (offline replay / private stack). Never a baked default. */
    AuthBaseURL: string | null;
    /** Operator override for the REST host — used ONLY when the token response omits `rest_instance_url`. */
    RestBaseURL: string | null;
    /** Operator override for the SOAP host — used ONLY when the token response omits `soap_instance_url`. */
    SoapBaseURL: string | null;
    /** Operator-supplied values for Express-style `:params` in an IO's APIPath, by object then by param. */
    PathParams: Record<string, Record<string, string>>;
}

/** Auth context threaded through every request: the bearer token plus the token-derived base URIs. */
export interface SFMCAuthContext extends RESTAuthContext {
    Token: string;
    ExpiresAt: Date;
    /** Tenant REST base URI — `rest_instance_url` when the token response carried it. */
    RestBaseURL: string;
    /** Tenant SOAP base URI (the `/Service.asmx` door) — `soap_instance_url` when present. */
    SoapBaseURL: string;
    /** True when the base URIs came from the token response rather than a fallback. */
    BaseURLsFromToken: boolean;
}

/** The structured body handed to {@link SFMCConnector.MakeHTTPRequest} for a SOAP call. */
export interface SFMCSoapRequest {
    Operation: SFMCSoapOperation;
    /** The fully-formed partnerAPI SOAP envelope (already token-bearing). */
    Envelope: string;
    /** The `ObjectType` / `xsi:type` the envelope addresses — diagnostics + mock routing. */
    ObjectType: string;
}

/** A parsed `<soap:Fault>` — `faultstring` plus the vendor's `<apifault>` `Code`/`Message` detail. */
export interface SFMCSoapFault {
    FaultString: string;
    Code: string;
    Message: string;
}

/** The normalized body of a partnerAPI reply, as carried on `RESTResponse.Body._soap`. */
export interface SFMCSoapBody {
    /** `OverallStatus` — `OK`, `MoreDataAvailable`, `Error`, … */
    OverallStatus: string;
    /** `RequestID` — the continuation token for the next `ContinueRequest`. */
    RequestID: string | null;
    /** `Results` elements parsed into plain records (full source shape preserved). */
    Records: Record<string, unknown>[];
    /** Per-`Results` `StatusCode`/`StatusMessage` on a Create/Update/Delete response. */
    ResultStatuses: Array<{ StatusCode: string; StatusMessage: string; NewID: string | null; NewObjectID: string | null }>;
    /** The parsed fault when the reply was a SOAP Fault. */
    Fault: SFMCSoapFault | null;
}

/** A REST error body (`{ message, errorcode, documentation, retryAfter }`) parsed from a non-2xx reply. */
export interface SFMCRestError {
    Message: string;
    ErrorCode: number | null;
    RetryAfterSeconds: number | null;
}

/** Error thrown for a faulted / non-2xx SFMC call. Carries the throttle hint for the adaptive limiter. */
export class SFMCRequestError extends Error {
    public readonly Status: number;
    public readonly Transport: SFMCTransport;
    public readonly VendorCode: string | null;
    public readonly RetryAfterMs: number | undefined;
    public readonly SyncCode: SyncErrorCode;
    constructor(
        message: string,
        status: number,
        transport: SFMCTransport,
        vendorCode: string | null,
        retryAfterMs: number | undefined,
        syncCode: SyncErrorCode,
    ) {
        super(message);
        this.name = 'SFMCRequestError';
        this.Status = status;
        this.Transport = transport;
        this.VendorCode = vendorCode;
        this.RetryAfterMs = retryAfterMs;
        this.SyncCode = syncCode;
    }
}

/** What one SOAP `Retrieve` read asks for. `Properties` shrinks as SFMC refuses optional names. */
interface SoapRetrievePlan {
    ObjectName: string;
    /** Connection and object, the key into the remembered refusals. */
    CacheKey: string;
    Properties: string[];
    /** Normalized names that must never be dropped. */
    Required: Set<string>;
    /** Normalized names requested only because a field is mapped. */
    MappedOnly: Set<string>;
    Warnings: FetchWarning[];
}

/** The `Name`/`Value` containers whose entries are lifted onto the record root, with their item element. */
const HOIST_CONTAINERS: ReadonlyArray<readonly [container: string, item: string]> = [
    ['Properties', 'Property'], ['Attributes', 'Attribute'], ['Keys', 'Key'],
];

/** A parsed XML element. Names are LOCAL (namespace prefix stripped) so parsing is prefix-agnostic. */
interface XmlNode {
    Name: string;
    Attributes: Record<string, string>;
    Children: XmlNode[];
    Text: string;
}

/** One resolved page-parameter set for a REST object, taken from its declared `Configuration.pagination`. */
interface RestPageParams {
    PageParam: string;
    SizeParam: string;
    OrderParam: string | null;
    MaxPageSize: number | null;
}

/** Zod shape for the resolved connection config (post key-normalization). */
const ConfigSchema = z.object({
    ClientID: z.string().min(1, 'SFMC ClientID is required (Installed Package API Integration client_id)'),
    ClientSecret: z.string().min(1, 'SFMC ClientSecret is required (Installed Package API Integration client_secret)'),
    // Subdomain is checked in ParseConfig, not here: it is required ONLY when no explicit AuthBaseURL
    // override is supplied (an operator/offline-replay stack addresses the auth host directly).
    Subdomain: z.string(),
    AccountID: z.string().nullable(),
    Scope: z.string().nullable(),
    AuthBaseURL: z.string().nullable(),
    RestBaseURL: z.string().nullable(),
    SoapBaseURL: z.string().nullable(),
    PathParams: z.record(z.string(), z.record(z.string(), z.string())),
});

// ─── Token path ──────────────────────────────────────────────────────────────────────────────────

/**
 * An {@link OAuth2Token} plus the NON-STANDARD top-level members of the token response. SFMC returns
 * the tenant's routing ON its `/v2/token` response — `rest_instance_url` / `soap_instance_url` —
 * alongside the access token. Standard RFC 6749 §5.1 members are NOT duplicated here.
 */
type SFMCToken = OAuth2Token & { Extra?: Record<string, unknown> };

/** The raw `/v2/token` response body: the RFC 6749 §5.1/§5.2 members plus the vendor's extras. */
interface SFMCTokenResponse {
    access_token?: string;
    refresh_token?: string;
    token_type?: string;
    expires_in?: number;
    scope?: string;
    error?: string;
    error_description?: string;
    [key: string]: unknown;
}

/** Token-response members that are typed on {@link OAuth2Token}; every other member lands on `Extra`. */
const STANDARD_TOKEN_MEMBERS = new Set(['access_token', 'refresh_token', 'token_type', 'expires_in', 'scope', 'error', 'error_description']);
/** Token request timeout — the same default the shared OAuth2 helper uses. */
const TOKEN_REQUEST_TIMEOUT_MS = 30_000;
/** Lifetime assumed when the token response carries no numeric `expires_in` (the shared helper's default). */
const DEFAULT_TOKEN_EXPIRES_IN_S = 3_600;

/**
 * Per-connection token cache for the SFMC `/v2/token` endpoint.
 *
 * WHY NOT the engine's `OAuth2TokenManager`: in every MJ release this package's peer range covers
 * (>=5.42 <7) it returns only the standard token members and DISCARDS the rest, so the
 * `rest_instance_url` / `soap_instance_url` this vendor puts on the token response never reach the
 * connector and every connection silently falls back to the subdomain template. This class performs the
 * SAME `client_credentials` round-trip that helper does — form body (vendor extras first, then
 * `grant_type`, `scope`, `client_id`, `client_secret`), headers, timeout, `expires_in` default, error
 * text and refresh-buffer caching — and differs only in keeping those non-standard members on `Extra`.
 */
class SFMCTokenManager {
    /** Skew window: re-mint when within this many ms of expiry. */
    public RefreshBufferMs = 60_000;

    private cached: SFMCToken | null = null;

    /** Returns a valid access token, minting only when the cache is empty or near expiry. */
    public async GetAccessToken(req: OAuth2TokenRequest, grant: Extract<OAuth2GrantType, 'client_credentials'>): Promise<SFMCToken> {
        if (this.cached && this.cached.ExpiresAt > Date.now() + this.RefreshBufferMs) {
            return this.cached;
        }
        this.cached = await this.RequestToken(req, grant);
        return this.cached;
    }

    /** Clears the cached token (e.g. when the bound config changes). */
    public Reset(): void {
        this.cached = null;
    }

    /** Executes the token-endpoint round-trip, keeping the response's non-standard members. */
    private async RequestToken(req: OAuth2TokenRequest, grant: Extract<OAuth2GrantType, 'client_credentials'>): Promise<SFMCToken> {
        const body = new URLSearchParams();
        // Vendor extras FIRST so the standard params set below always take precedence.
        for (const [k, v] of Object.entries(req.ExtraParams ?? {})) {
            if (typeof v === 'string' && v.length > 0) body.set(k, v);
        }
        body.set('grant_type', grant);
        if (req.Scopes) body.set(req.ScopeParam ?? 'scope', req.Scopes);
        body.set('client_id', req.ClientId);
        body.set('client_secret', req.ClientSecret);

        const response = await fetch(req.TokenURL, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
                'Accept': 'application/json',
            },
            body: body.toString(),
            signal: AbortSignal.timeout(req.TimeoutMs ?? TOKEN_REQUEST_TIMEOUT_MS),
        });

        const text = await response.text();
        let parsed: SFMCTokenResponse = {};
        if (text.length > 0) {
            try { parsed = JSON.parse(text) as SFMCTokenResponse; } catch { parsed = {}; }
        }

        if (!response.ok || !parsed.access_token) {
            const detail = parsed.error_description ?? parsed.error ?? text.slice(0, 300);
            throw new Error(
                `OAuth2 ${grant} token request to ${req.TokenURL} failed: HTTP ${response.status}${detail ? ` — ${detail}` : ''}`
            );
        }

        const expiresInS = typeof parsed.expires_in === 'number' ? parsed.expires_in : DEFAULT_TOKEN_EXPIRES_IN_S;
        const extra: Record<string, unknown> = {};
        for (const [k, v] of Object.entries(parsed)) {
            if (!STANDARD_TOKEN_MEMBERS.has(k)) extra[k] = v;
        }
        return {
            AccessToken: parsed.access_token,
            RefreshToken: parsed.refresh_token ?? req.RefreshToken,
            TokenType: parsed.token_type ?? 'Bearer',
            ExpiresAt: Date.now() + expiresInS * 1_000,
            Scope: parsed.scope,
            Extra: Object.keys(extra).length > 0 ? extra : undefined,
        };
    }
}

// ─── Connector ───────────────────────────────────────────────────────────────────────────────────

// Registered under BOTH keys on purpose. The published Open App sets Integration.ClassName to the
// PACKAGE name, which is what MJCentral resolves at runtime; 'SFMCConnector' is kept so the MJ
// monorepo build and the verification ladder, which reference the class name, keep resolving it.
@RegisterClass(BaseIntegrationConnector, '@memberjunction/connector-sfmc')
@RegisterClass(BaseIntegrationConnector, 'SFMCConnector')
export class SFMCConnector extends BaseRESTIntegrationConnector {

    /** One token manager per CompanyIntegration, so two connections never share a token. */
    private readonly tokenManagers = new Map<string, SFMCTokenManager>();
    /**
     * The Integration ID of the most recent call. `StableOrderingKey(objectName)` is handed no
     * connection, so the metadata lookup it needs is scoped by the last connection this connector
     * instance served — which is the same connection the engine is mid-sync on when it asks.
     */
    private lastIntegrationID: string | null = null;
    /**
     * Retrieve properties SFMC refused, lower-cased, per connection and object. A refusal fails the whole
     * request, and the engine resumes a long read through separate `FetchChanges` calls, so forgetting one
     * would repeat the failure on every page.
     */
    private readonly rejectedProperties = new Map<string, Set<string>>();
    /**
     * The mapped fields of the last read, per connection and object. The engine names them only when it calls
     * `FetchChanges`, but compares the same fields against `GetRecord` when it pushes.
     */
    private readonly mappedFields = new Map<string, string[]>();
    /**
     * The hash-identified rows of a Data Extension read in progress, per connection and object: ExternalID to a
     * digest of the full row. Kept across the pages of one read. See {@link AssertDistinctIdentities}.
     */
    private readonly keylessRows = new Map<string, Map<string, string>>();

    // ── Identity + capabilities ──────────────────────────────────────────────────────────────────

    /** Verbatim `MJ: Integrations.Name` — the checked three-way identity invariant. */
    public override get IntegrationName(): string { return 'sfmc'; }

    /** 45 SOAP + 22 REST Integration Objects carry a populated `CreateAPIPath`/`CreateMethod` pair. */
    public override get SupportsCreate(): boolean { return true; }
    /** Both transports publish per-object update verbs (SOAP `Update`; REST `PATCH`/`PUT`). */
    public override get SupportsUpdate(): boolean { return true; }
    /** Both transports publish per-object delete verbs (SOAP `Delete`; REST `DELETE`). */
    public override get SupportsDelete(): boolean { return true; }

    /**
     * FALSE, permanently. There is NO describe-ALL-objects endpoint on this vendor: SOAP `Describe`
     * answers per-object, `Retrieve DataExtension` enumerates only the DE tier, and
     * `/platform/v1/endpoints` covers only its own slice. Mixed coverage means an object's ABSENCE from
     * a discovery result proves nothing, so nothing may ever be deactivated from one.
     */
    public override get DiscoveryIsAuthoritative(): boolean { return false; }

    /**
     * FALSE. A SOAP `Retrieve` returns records in no documented order, so the last batch's
     * `ModifiedDate` is NOT a reliable global high-water mark; the engine must keep advancing to
     * wall-clock rather than trusting a possibly-stale max-seen.
     */
    public override get MonotonicWatermark(): boolean { return false; }

    /**
     * `null` — DELIBERATE. The vendor publishes NO numeric rate limit for either transport ("Marketing
     * Cloud reserves the right to throttle … The throttling rate depends on the rate necessary to
     * stabilize operations"), so declaring a tokens/sec figure here would be fabrication. Throttles are
     * handled REACTIVELY instead, via {@link ExtractRetryAfterMs} feeding the engine's adaptive limiter.
     */
    public override get RateLimitPolicy(): null { return null; }

    /** `null` — no documented concurrency ceiling exists for either transport; the engine's default applies. */
    public override get MaxConcurrencyHint(): null { return null; }

    /**
     * Keyset-resume hint for watermark-less objects: the IO's own declared `StableOrderingKey`.
     * Returns `null` when the object declares none (or the connection isn't known yet) — the engine
     * then simply forgoes keyset resume for that object.
     */
    public override StableOrderingKey(objectName: string): string | null {
        if (!this.lastIntegrationID) return null;
        const obj = IntegrationEngineBase.Instance.GetIntegrationObject(this.lastIntegrationID, objectName);
        const declared = (obj?.StableOrderingKey ?? '').trim();
        return declared.length > 0 ? declared : null;
    }

    /**
     * Throttle back-off hint. REST emits `Retry-After` (and a `retryAfter` body member) on 50100; SOAP
     * emits neither on its throttle-shaped 500, so that case returns `undefined` and the engine falls
     * back to exponential backoff — exactly what the vendor's own best-practices page prescribes.
     */
    public override ExtractRetryAfterMs(error: unknown): number | undefined {
        if (error instanceof SFMCRequestError) return error.RetryAfterMs;
        return undefined;
    }

    // ── TestConnection ───────────────────────────────────────────────────────────────────────────

    /**
     * Credential probe: mint an access token through the v2 endpoint. A successful client-credentials
     * grant proves the Installed Package, the client id/secret and (when supplied) the business-unit MID
     * all resolve — and it is the ONLY call that yields the tenant's REST/SOAP base URIs, so the result
     * reports which of them the token response supplied. Strictly non-mutating; the token is never echoed.
     */
    public async TestConnection(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ConnectionTestResult> {
        try {
            const auth = await this.Authenticate(companyIntegration, contextUser);
            const origin = auth.BaseURLsFromToken ? 'token response' : 'subdomain template / operator override';
            return {
                Success: true,
                Message:
                    `Marketing Cloud Engagement reachable. Access token minted; base URIs resolved from the ${origin} ` +
                    `(REST ${this.HostOf(auth.RestBaseURL)}, SOAP ${this.HostOf(auth.SoapBaseURL)}).`,
                ServerVersion: 'Marketing Cloud Engagement — REST v1/v2 + SOAP partnerAPI (Service.asmx)',
            };
        } catch (err: unknown) {
            return { Success: false, Message: `SFMC connection failed: ${this.SafeMessage(err)}` };
        }
    }

    // ── Auth / transport seams (abstract on BaseRESTIntegrationConnector) ────────────────────────

    /**
     * OAuth2 **client credentials** against `{auth host}/v2/token`, through {@link SFMCTokenManager}
     * (the shared helper's round-trip, keeping the vendor's extra response members). `account_id` is
     * appended only when the connection names a business unit, and `scope` only when configured.
     *
     * The token is SHORT-LIVED (vendor guidance ≈20 minutes, timed off `expires_in`) so the manager's
     * refresh margin is widened to {@link TOKEN_REFRESH_MARGIN_MS}: a long full sync re-mints PROACTIVELY
     * on the margin rather than waiting for a 401 to discover expiry mid-stream.
     *
     * The token response is ALSO where this vendor's tenant routing comes from — `rest_instance_url` and
     * `soap_instance_url` land on `SFMCToken.Extra` and become the connector's base URIs. Neither the
     * token nor the client secret is ever logged.
     */
    protected async Authenticate(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<SFMCAuthContext> {
        const config = await this.ParseConfig(companyIntegration, contextUser);
        const manager = this.TokenManagerFor(companyIntegration);
        const extraParams: Record<string, string> = {};
        if (config.AccountID) extraParams.account_id = config.AccountID;

        const token = await manager.GetAccessToken(
            {
                TokenURL: `${this.AuthBaseFor(config).replace(/\/+$/, '')}${TOKEN_PATH}`,
                ClientId: config.ClientID,
                ClientSecret: config.ClientSecret,
                Scopes: config.Scope ?? undefined,
                ScopeParam: 'scope',
                ExtraParams: Object.keys(extraParams).length > 0 ? extraParams : undefined,
            },
            'client_credentials',
        );
        return this.BuildAuthContext(token, config);
    }

    /**
     * Bearer auth for REST; SOAP content headers + `SOAPAction` when a SOAP operation is named. The
     * partnerAPI carries its token in the `<fueloauth>` SOAP HEADER, not in an Authorization header, so a
     * SOAP request deliberately does not receive one.
     */
    protected BuildHeaders(auth: RESTAuthContext, soapOperation?: SFMCSoapOperation): Record<string, string> {
        if (soapOperation) {
            return {
                'Content-Type': 'text/xml; charset=utf-8',
                'Accept': 'text/xml',
                'SOAPAction': soapOperation,
            };
        }
        const ctx = auth as SFMCAuthContext;
        return {
            'Authorization': `Bearer ${ctx.Token}`,
            'Content-Type': 'application/json',
            'Accept': 'application/json',
        };
    }

    /**
     * The REST base URI for this connection. Preference order is the whole point of this method:
     * the TOKEN RESPONSE's `rest_instance_url` first, then an explicit operator override, then the
     * documented `{subdomain}.rest.marketingcloudapis.com` template. No host is baked.
     */
    protected GetBaseURL(companyIntegration: MJCompanyIntegrationEntity, auth: RESTAuthContext): string {
        const ctx = auth as SFMCAuthContext;
        if (ctx?.RestBaseURL) return ctx.RestBaseURL;
        const settings = this.ReadConnectionSettings(companyIntegration);
        const override = this.PickSetting(settings, 'RestBaseURL', 'restInstanceUrl', 'rest_instance_url');
        if (override) return override;
        return this.SubstituteSubdomain(REST_HOST_TEMPLATE, this.PickSetting(settings, 'Subdomain') ?? '');
    }

    /** The SOAP door for this connection — same preference order as {@link GetBaseURL}. */
    protected GetSoapURL(companyIntegration: MJCompanyIntegrationEntity, auth: RESTAuthContext): string {
        const ctx = auth as SFMCAuthContext;
        if (ctx?.SoapBaseURL) return ctx.SoapBaseURL;
        const settings = this.ReadConnectionSettings(companyIntegration);
        const override = this.PickSetting(settings, 'SoapBaseURL', 'soapInstanceUrl', 'soap_instance_url');
        if (override) return this.NormalizeSoapURL(override);
        return this.SubstituteSubdomain(SOAP_HOST_TEMPLATE, this.PickSetting(settings, 'Subdomain') ?? '');
    }

    /**
     * The token response's `soap_instance_url` is the tenant's SOAP HOST (`https://…soap.marketing
     * cloudapis.com/`), while the partnerAPI DOOR is `Service.asmx` on it — the form the documented
     * template and every vendor SOAP sample use. Appending the door when the instance URL carries no
     * `.asmx` path is what makes the token-derived base URI actually callable; a URL that already names
     * the door is left alone.
     */
    private NormalizeSoapURL(instanceURL: string): string {
        return /\.asmx(\/|$|\?)/i.test(instanceURL) ? instanceURL : this.JoinURL(instanceURL, 'Service.asmx');
    }

    /**
     * The single HTTP boundary for BOTH transports. A {@link SFMCSoapRequest} body means "POST this
     * partnerAPI envelope and parse the reply as SOAP"; anything else is a JSON REST request. Mocked
     * test subclasses override THIS method, so they capture the exact outbound envelope/JSON either way.
     */
    protected async MakeHTTPRequest(
        auth: RESTAuthContext,
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown,
    ): Promise<RESTResponse> {
        const soap = this.AsSoapRequest(body);
        if (soap) {
            const httpResponse = await fetch(url, { method, headers, body: soap.Envelope });
            const text = await httpResponse.text();
            return this.ParseSoapResponse(text, httpResponse.status, this.HeadersToObject(httpResponse.headers));
        }
        const init: RequestInit = { method, headers };
        if (body !== undefined && method.toUpperCase() !== 'GET') init.body = JSON.stringify(body);
        const httpResponse = await fetch(url, init);
        const text = await httpResponse.text();
        return {
            Status: httpResponse.status,
            Body: this.ParseJsonBody(text),
            Headers: this.HeadersToObject(httpResponse.headers),
        };
    }

    /**
     * Strips the vendor envelope down to record maps, for BOTH transports.
     *
     * SOAP: the reply was already parsed into `{ _soap }` by {@link ParseSoapResponse}, so the records
     * are handed back directly. REST: the declared `ResponseDataKey` (`items` / `definitions` / `keys` /
     * `messages` / `operations` / `triggers` …) selects the collection; a bare array is returned as-is;
     * and a single-record endpoint (the 34 REST resources addressed by a path parameter) yields a
     * one-element array so the same pipeline handles it.
     */
    protected NormalizeResponse(rawBody: unknown, responseDataKey: string | null): Record<string, unknown>[] {
        const soapBody = this.AsSoapBody(rawBody);
        if (soapBody) return soapBody.Records;
        if (Array.isArray(rawBody)) return rawBody.filter(this.IsRecord).map(r => r);
        if (!this.IsRecord(rawBody)) return [];
        const body = rawBody;
        const declared = responseDataKey && Array.isArray(body[responseDataKey]) ? body[responseDataKey] : null;
        if (declared) return declared.filter(this.IsRecord);
        const generic = this.FirstArrayMember(body);
        if (generic) return generic.filter(this.IsRecord);
        // No collection member anywhere → this is a SINGLE record envelope (a `:param`-addressed resource).
        return Object.keys(body).length > 0 ? [body] : [];
    }

    /**
     * Pagination state, per transport.
     *
     * `Cursor` is the SOAP case: more data iff `OverallStatus === 'MoreDataAvailable'`, and the cursor is
     * the reply's `RequestID` — the exact value the next `ContinueRequest` must carry.
     *
     * `PageNumber` is the REST case and reads the vendor's OWN envelope: `links.next.href` is decisive
     * when present (the campaigns collection publishes it); otherwise a `count`/`page`/`pageSize` triple
     * decides. When the envelope declares NOTHING about paging, this returns `HasMore:false` and the
     * REST fetch loop falls back to the short-page rule — see {@link EnvelopeDeclaresPagination}.
     */
    protected ExtractPaginationInfo(
        rawBody: unknown,
        paginationType: PaginationType,
        currentPage: number,
        currentOffset: number,
        pageSize: number,
    ): PaginationState {
        void currentOffset;
        if (paginationType === 'None') return { HasMore: false };
        if (paginationType === 'Cursor') {
            const soapBody = this.AsSoapBody(rawBody);
            if (!soapBody) return { HasMore: false };
            const hasMore = soapBody.OverallStatus === MORE_DATA_AVAILABLE;
            const state: PaginationState = { HasMore: hasMore };
            if (hasMore && soapBody.RequestID) state.NextCursor = soapBody.RequestID;
            return state;
        }
        return this.ExtractRestPaginationInfo(rawBody, currentPage, pageSize);
    }

    // ── Discovery: declared catalog ∪ THIS connection's Data Extensions ──────────────────────────

    /**
     * Objects = the DECLARED catalog (credential-free, from the persisted metadata the base reads out of
     * the engine cache) UNION this connection's Data Extensions, ENUMERATED AT RUNTIME.
     *
     * The declared half is what makes discovery work with NO credential — the standard universe is always
     * returned, so a credential-free structure self-check re-yields it and never reads as drift. The live
     * credential is purely ADDITIVE: it contributes the tenant's own Data Extensions, which are
     * customer-defined and therefore cannot exist in declared metadata without baking tenant specifics.
     * Enumeration failure (no credential, network, permissions) degrades to the declared catalog —
     * `DiscoveryIsAuthoritative` is false, so an absent DE can never deactivate anything.
     */
    public override async DiscoverObjects(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ExternalObjectSchema[]> {
        this.lastIntegrationID = companyIntegration.IntegrationID;
        const declared = await super.DiscoverObjects(companyIntegration, contextUser);
        const byName = new Map(declared.map(o => [o.Name, o]));
        for (const de of await this.EnumerateDataExtensions(companyIntegration, contextUser)) {
            const name = this.DataExtensionObjectName(companyIntegration, de.Key);
            if (byName.has(name)) continue;
            byName.set(name, {
                Name: name,
                Label: de.Name || de.Key,
                Description: de.Description || `Marketing Cloud Data Extension "${de.Name || de.Key}" (rows read via SOAP Retrieve ${name}).`,
                SupportsIncrementalSync: false,
                SupportsWrite: true,
            });
        }
        return Array.from(byName.values());
    }

    /**
     * Fields for a DECLARED object come from the persisted metadata (the base's cache-driven path, which
     * needs no credential). Fields for a DISCOVERED Data Extension are enumerated at RUNTIME from
     * `DataExtensionField` — the only place a tenant's DE columns exist — including that DE's own
     * declared primary key, nullability, length and precision, which the vendor DOES report per column.
     */
    public override async DiscoverFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo,
    ): Promise<ExternalFieldSchema[]> {
        this.lastIntegrationID = companyIntegration.IntegrationID;
        const deKey = this.DataExtensionKeyFromObjectName(companyIntegration, objectName);
        if (deKey) return this.EnumerateDataExtensionColumns(companyIntegration, deKey, contextUser);
        return super.DiscoverFields(companyIntegration, objectName, contextUser);
    }

    /**
     * Declared schema WIDENED by a live sample, then EXTENDED with this connection's Data Extensions.
     *
     * The sample-union half is the connector standard: `super.IntrospectSchema` returns the declared
     * objects, and each is merged with whatever `DiscoverFieldsViaFetch` actually measured, so a tenant's
     * undeclared members — Subscriber profile attributes, DE-row columns, anything the vendor's own docs
     * could not know — reach the schema instead of vanishing. The merge NEVER shrinks the declared set,
     * and a per-object sampling failure leaves the declared fields standing.
     *
     * `IsAuthoritative` stays false throughout (see {@link DiscoveryIsAuthoritative}).
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<SourceSchemaInfo> {
        this.lastIntegrationID = companyIntegration.IntegrationID;
        const schema = await super.IntrospectSchema(companyIntegration, contextUser);
        await this.RunBoundedTasks(schema.Objects, INTROSPECT_CONCURRENCY, async (obj) => {
            try {
                const sampled = await this.DiscoverFieldsViaFetch(companyIntegration, obj.ExternalName, contextUser);
                obj.Fields = mergeDeclaredWithSampledFields(obj.Fields, sampled);
            } catch { /* best-effort — declared fields remain authoritative on a sampling failure */ }
        });
        for (const de of await this.EnumerateDataExtensions(companyIntegration, contextUser)) {
            const name = this.DataExtensionObjectName(companyIntegration, de.Key);
            if (schema.Objects.some(o => o.ExternalName === name)) continue;
            const columns = await this.EnumerateDataExtensionColumns(companyIntegration, de.Key, contextUser);
            schema.Objects.push(this.DataExtensionSourceObject(name, de, columns));
        }
        return schema;
    }

    /** Assembles a discovered Data Extension into the engine's `SourceObjectInfo` shape. */
    private DataExtensionSourceObject(
        name: string,
        de: { Key: string; Name: string; Description: string },
        columns: ExternalFieldSchema[],
    ): SourceObjectInfo {
        const fields: SourceFieldInfo[] = columns.map(c => ({
            Name: c.Name,
            Label: c.Label,
            Description: c.Description,
            SourceType: c.DataType,
            IsRequired: c.IsRequired,
            AllowsNull: c.AllowsNull,
            MaxLength: c.MaxLength ?? null,
            Precision: c.Precision ?? null,
            Scale: c.Scale ?? null,
            DefaultValue: c.DefaultValue ?? null,
            IsPrimaryKey: c.IsPrimaryKey === true,
            IsForeignKey: false,
            ForeignKeyTarget: null,
        }));
        return {
            ExternalName: name,
            ExternalLabel: de.Name || de.Key,
            Description: de.Description || `Marketing Cloud Data Extension "${de.Name || de.Key}".`,
            Fields: fields,
            PrimaryKeyFields: columns.filter(c => c.IsPrimaryKey).map(c => c.Name),
            Relationships: [],
        };
    }

    /**
     * Runtime enumeration of THIS business unit's Data Extensions via SOAP `Retrieve DataExtension`.
     * Best-effort by design: any failure (no credential, no permission, network) yields `[]` so the
     * declared catalog still stands. Walks continuations, so a tenant with >2500 DEs is fully enumerated.
     */
    private async EnumerateDataExtensions(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<Array<{ Key: string; Name: string; Description: string }>> {
        const objectType = this.DeclaredMechanismType(companyIntegration, 0, DEFAULT_DE_OBJECT_TYPE);
        const rows = await this.RetrieveAllSafely(
            companyIntegration, contextUser, objectType,
            ['ObjectID', 'CustomerKey', 'Name', 'Description', 'IsSendable', 'CategoryID', 'ModifiedDate'],
        );
        const out: Array<{ Key: string; Name: string; Description: string }> = [];
        for (const row of rows) {
            const key = this.ScalarString(row.CustomerKey) ?? this.ScalarString(row.Name);
            if (!key) continue;
            out.push({
                Key: key,
                Name: this.ScalarString(row.Name) ?? key,
                Description: this.ScalarString(row.Description) ?? '',
            });
        }
        return out;
    }

    /**
     * Runtime enumeration of one Data Extension's COLUMNS via SOAP `Retrieve DataExtensionField`,
     * filtered to that DE by its CustomerKey. The vendor reports per-column type, length, precision,
     * scale, default, required-ness, nullability and primary-key membership, so every one of those is
     * PROVEN rather than inferred — nothing is fabricated when the vendor stays silent.
     *
     * Best-effort for discovery: any failure yields `[]`. A read uses {@link ReadDataExtensionColumns}.
     */
    private async EnumerateDataExtensionColumns(
        companyIntegration: MJCompanyIntegrationEntity,
        dataExtensionKey: string,
        contextUser: UserInfo,
    ): Promise<ExternalFieldSchema[]> {
        return this.ReadDataExtensionColumns(companyIntegration, dataExtensionKey, contextUser).catch(() => []);
    }

    /** The columns of {@link EnumerateDataExtensionColumns}, throwing when SFMC cannot list them. */
    private async ReadDataExtensionColumns(
        companyIntegration: MJCompanyIntegrationEntity,
        dataExtensionKey: string,
        contextUser: UserInfo,
    ): Promise<ExternalFieldSchema[]> {
        const objectType = this.DeclaredMechanismType(companyIntegration, 1, DEFAULT_DE_FIELD_OBJECT_TYPE);
        const rows = await this.RetrieveAll(
            companyIntegration, contextUser, objectType,
            ['ObjectID', 'Name', 'FieldType', 'MaxLength', 'Precision', 'Scale', 'DefaultValue',
                'IsRequired', 'IsPrimaryKey', 'IsNillable', 'Ordinal'],
            { Property: 'DataExtension.CustomerKey', Operator: 'equals', Value: dataExtensionKey },
        );
        return rows
            .map(row => this.DataExtensionColumnToSchema(row))
            .filter((f): f is ExternalFieldSchema => f !== null);
    }

    /** Maps one `DataExtensionField` record onto the engine's field-schema shape (provable flags only). */
    private DataExtensionColumnToSchema(row: Record<string, unknown>): ExternalFieldSchema | null {
        const name = this.ScalarString(row.Name);
        if (!name) return null;
        const isPrimaryKey = this.ScalarBoolean(row.IsPrimaryKey) === true;
        const isNillable = this.ScalarBoolean(row.IsNillable);
        const field: ExternalFieldSchema = {
            Name: name,
            Label: name,
            Description: `Tenant-defined Data Extension column (SFMC ${this.ScalarString(row.FieldType) ?? 'Text'}).`,
            DataType: this.MapDataExtensionFieldType(this.ScalarString(row.FieldType)),
            IsRequired: this.ScalarBoolean(row.IsRequired) === true,
            IsUniqueKey: isPrimaryKey,
            IsReadOnly: false,
            IsPrimaryKey: isPrimaryKey,
            MaxLength: this.ScalarNumber(row.MaxLength),
            Precision: this.ScalarNumber(row.Precision),
            Scale: this.ScalarNumber(row.Scale),
            DefaultValue: this.ScalarString(row.DefaultValue) ?? null,
        };
        // Provable-only: assert nullability ONLY when the vendor said so; silence stays undefined.
        if (isNillable !== null) field.AllowsNull = isNillable;
        return field;
    }

    /**
     * Vendor DE column type → the engine's generic type vocabulary. The SFMC set is fixed by the WSDL
     * (`Text`, `Number`, `Date`, `Boolean`, `EmailAddress`, `Phone`, `Decimal`, `Locale`); anything
     * unrecognized degrades to `string`, which is the safe widening.
     */
    private MapDataExtensionFieldType(fieldType: string | null): string {
        switch ((fieldType ?? '').toLowerCase()) {
            case 'number': return 'integer';
            case 'decimal': return 'decimal';
            case 'date': return 'datetime';
            case 'boolean': return 'boolean';
            default: return 'string';
        }
    }

    // ── Read path ────────────────────────────────────────────────────────────────────────────────

    /**
     * Transport dispatch for reads. The `Configuration.transport` marker on the IO decides — never a
     * list in this file. A DISCOVERED Data Extension (persisted by schema-sync with no marker of its
     * own, or not yet persisted at all) is recognised by its ObjectType-shaped NAME and routed to SOAP.
     */
    public override async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        this.lastIntegrationID = ctx.CompanyIntegration.IntegrationID;
        const obj = this.TryGetCachedObject(ctx.CompanyIntegration.IntegrationID, ctx.ObjectName);
        // Decided by name BEFORE the cache check: a Data Extension reads the same way whether or not
        // schema sync has saved it yet.
        const deKey = this.DataExtensionKeyFromObjectName(ctx.CompanyIntegration, ctx.ObjectName);
        if (deKey) return this.FetchDataExtensionRows(ctx, deKey, obj);
        if (!obj) throw new Error(`IntegrationObject not found: "${ctx.ObjectName}" for integration ${ctx.CompanyIntegration.IntegrationID}`);
        return this.ResolveTransport(obj) === 'soap' ? this.FetchSoapChanges(ctx, obj) : this.FetchRestChanges(ctx, obj);
    }

    /**
     * SOAP read. Issues `Retrieve` for the IO's declared `ObjectType`, then — while `OverallStatus` is
     * `MoreDataAvailable` — re-issues `ContinueRequest` with the returned `RequestID` until it is not.
     *
     * THIS LOOP IS THE WHOLE POINT: a single `Retrieve` returns ONE ~2500-record batch, so stopping
     * after it would silently cap every SOAP object at 2500 rows. The loop yields back to the engine when
     * the caller's `BatchSize` is reached, handing the `RequestID` over as `NextCursor` so the engine
     * resumes exactly where this call stopped — continuation state is never lost between calls.
     *
     * Incremental filtering uses ONLY what the IO declares: a `SimpleFilterPart` `greaterThan` on the
     * declared `IncrementalWatermarkField`. An IO with no declared watermark does a FULL scan; the
     * connector never invents one.
     */
    private async FetchSoapChanges(ctx: FetchContext, obj: MJIntegrationObjectEntity): Promise<FetchBatchResult> {
        const fields = this.GetCachedFields(obj.ID);
        const objectType = this.SoapObjectTypeFor(obj);
        const mappedKey = this.ObjectCacheKey(ctx.CompanyIntegration, obj.Name);
        if (ctx.RequestedSourceFields) this.mappedFields.set(mappedKey, ctx.RequestedSourceFields);
        const plan = this.PlanSoapRetrieve(ctx.CompanyIntegration, obj, fields, ctx.RequestedSourceFields, !ctx.CurrentCursor);
        const filter = this.SoapWatermarkFilter(obj, ctx.WatermarkValue);
        const auth = await this.Authenticate(ctx.CompanyIntegration, ctx.ContextUser);
        const url = this.GetSoapURL(ctx.CompanyIntegration, auth);
        const batchLimit = ctx.BatchSize && ctx.BatchSize > 0 ? ctx.BatchSize : SOAP_BATCH_SIZE;

        const raws: Record<string, unknown>[] = [];
        let continueRequestID: string | null = ctx.CurrentCursor ?? null;
        let overallStatus = '';
        let batches = 0;
        do {
            const requestID: string | null = continueRequestID;
            const soapBody: SFMCSoapBody = await this.RetrieveDroppingRefused(plan, properties => this.SendSoap(
                ctx.CompanyIntegration, auth, url, 'Retrieve',
                this.BuildRetrieveEnvelope(auth, objectType, properties, requestID ? null : filter, requestID), objectType,
            ));
            for (const row of soapBody.Records) raws.push(row);
            overallStatus = soapBody.OverallStatus;
            continueRequestID = soapBody.RequestID;
            batches++;
        } while (overallStatus === MORE_DATA_AVAILABLE && raws.length < batchLimit && batches < MAX_SOAP_BATCHES_PER_CALL);

        const hasMore = overallStatus === MORE_DATA_AVAILABLE;
        const result = this.BuildFetchResult(obj, ctx.ObjectName, fields, raws, {
            HasMore: hasMore,
            NextCursor: hasMore && continueRequestID ? continueRequestID : undefined,
        }, raw => this.WithoutMappedOnly(raw, plan.MappedOnly));
        if (plan.Warnings.length > 0) result.Warnings = plan.Warnings;
        return result;
    }

    /** Identifies one object of one connection, for what this instance remembers between calls. */
    private ObjectCacheKey(ci: MJCompanyIntegrationEntity, objectName: string): string {
        return `${ci.ID}|${objectName.toLowerCase()}`;
    }

    /** Decides what one SOAP read asks for, which of it may be dropped, and leaves out what SFMC already refused. */
    private PlanSoapRetrieve(
        ci: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        requested: string[] | undefined,
        warnSkipped: boolean,
    ): SoapRetrievePlan {
        const lower = (names: string[]): Set<string> => new Set(names.map(n => this.PropertyKey(n)));
        const required = lower(this.ProtectedPropertiesFor(obj, fields));
        const defaults = lower(this.RetrievePropertiesFor(obj, fields));
        const wanted = this.RetrievePropertiesFor(obj, fields, requested);
        const cacheKey = this.ObjectCacheKey(ci, obj.Name);
        const rejected = this.rejectedProperties.get(cacheKey) ?? new Set<string>();
        const skipped = wanted.filter(p => !required.has(this.PropertyKey(p)) && rejected.has(this.PropertyKey(p)));
        const plan: SoapRetrievePlan = {
            ObjectName: obj.Name,
            CacheKey: cacheKey,
            Properties: wanted.filter(p => !skipped.includes(p)),
            Required: required,
            MappedOnly: lower(wanted.filter(p => !defaults.has(this.PropertyKey(p)))),
            Warnings: [],
        };
        // Once per read, on its first page, so a mapped field that stays empty is never silent.
        const mapped = lower(requested ?? []);
        const mappedSkipped = skipped.filter(p => mapped.has(this.PropertyKey(p)));
        if (mappedSkipped.length > 0 && warnSkipped) plan.Warnings.push(this.RejectedPropertyWarning(obj.Name, mappedSkipped));
        return plan;
    }

    /**
     * Sends a `Retrieve`, dropping the optional properties SFMC refuses. SFMC rejects the WHOLE Retrieve
     * for one property the object does not have, so a mapped or discovered name that is not retrievable
     * must not stop the object from syncing. Every retry sends at least one property fewer, so this ends.
     *
     * A refusal that names a required property (declared field, key or watermark) is never repaired here:
     * dropping it would change what the object syncs, or its record identity. When the reply blames the
     * property list but names nothing we sent, the optional ones are left out for this call only, because
     * nothing proves which one is at fault: first those that are merely mapped, then the rest. Every other
     * failure (timeout, authentication, permission, server error) is passed on untouched: reading without
     * the mapped fields would clear them and move the watermark past the records.
     */
    private async RetrieveDroppingRefused(
        plan: SoapRetrievePlan,
        send: (properties: string[]) => Promise<SFMCSoapBody>,
    ): Promise<SFMCSoapBody> {
        for (;;) {
            try {
                return await send(plan.Properties);
            } catch (err) {
                if (!(err instanceof SFMCRequestError)) throw err;
                const optional = plan.Properties.filter(p => !plan.Required.has(this.PropertyKey(p)));
                const refused = this.RefusedProperties(err.message, plan.Properties);
                if (optional.length === 0 || refused.some(p => !optional.includes(p))) throw err;
                let dropped = refused.length > 0 ? refused : optional;
                if (refused.length > 0) {
                    const rejected = this.rejectedProperties.get(plan.CacheKey) ?? new Set<string>();
                    for (const p of refused) rejected.add(this.PropertyKey(p));
                    this.rejectedProperties.set(plan.CacheKey, rejected);
                    plan.Warnings.push(this.RejectedPropertyWarning(plan.ObjectName, refused));
                } else {
                    if (!this.IsPropertyListFailure(err)) throw err;
                    const mapped = optional.filter(p => plan.MappedOnly.has(this.PropertyKey(p)));
                    if (mapped.length > 0) dropped = mapped;
                    plan.Warnings.push({
                        Code: 'REQUESTED_PROPERTY_REJECTED',
                        Message: `SFMC refused the Retrieve on "${plan.ObjectName}" without naming a property it was sent, so the read was retried without the optional field(s) ${dropped.join(', ')}. SFMC said: ${err.message}`,
                        Data: { object: plan.ObjectName, properties: dropped },
                    });
                }
                plan.Properties = plan.Properties.filter(p => !dropped.includes(p));
            }
        }
    }

    /**
     * Whether SFMC says the request's property list is at fault. The message has to say that a property, column
     * or field is invalid, unknown or not retrievable. A message that also speaks of a timeout, access or a
     * server problem does not count, because the same request may then succeed later.
     */
    private IsPropertyListFailure(err: SFMCRequestError): boolean {
        if (['RATE_LIMIT_EXCEEDED', 'NETWORK_TIMEOUT', 'CONFIGURATION_ERROR'].includes(err.SyncCode)) return false;
        // What SFMC said, without this connector's own prefix, which contains the object name.
        const reason = err.message.replace(/^SFMC (?:Retrieve .*? failed|SOAP Fault on .*? \[[^\]]*\]):/, '');
        const transient = /time[\s-]*d?[\s-]*out|unauthori|authenticat|authoriz|permission|privilege|forbidden|access|token|credential|log[\s-]?in|server|internal|process|unexpected|unavailable|try again|deadlock|throttl|rate limit|too many/i;
        if (transient.test(reason)) return false;
        const noun = '(?:propert(?:y|ies)|columns?|fields?)(?:\\(s\\))?';
        const bad = '(?:invalid|unknown|unrecogni[sz]ed|unsupported|non-?retrievable)';
        const badNoun = new RegExp(`\\b${bad}\\s+(?:(?:request(?:ed)?|retrieve)\\s+)?${noun}(?![\\w-])`, 'i');
        const nounIsBad = new RegExp(`\\b${noun}(?![\\w-])(?:[^.;]|\\.(?=\\S))*?\\b(?:(?:is|are)\\s+${bad}|(?:not|cannot|can't)\\s+(?:be\\s+)?(?:retriev|found|exist|match|valid|supported|recogni[sz]ed))`, 'i');
        return badNoun.test(reason) || nounIsBad.test(reason);
    }

    private RejectedPropertyWarning(objectName: string, properties: string[]): FetchWarning {
        return {
            Code: 'REQUESTED_PROPERTY_REJECTED',
            Message: `SFMC does not accept field(s) ${properties.join(', ')} as Retrieve properties on "${objectName}"; the read continued without requesting them.`,
            Data: { object: objectName, properties },
        };
    }

    /**
     * The sent properties a refusal names. SFMC answers with a comma-separated list, and a name may itself
     * contain spaces, so each entry must equal a sent name in full: `First Name` never matches `Name`.
     * Line breaks inside an entry count as spaces, or as separators when every line is a sent name.
     */
    private RefusedProperties(message: string, sent: string[]): string[] {
        const named = /Request\s+Property\(s\)\s+([\s\S]+?)\s+do\s+not\s+match/i.exec(message)?.[1];
        if (!named) return [];
        const byKey = new Map(sent.map(p => [this.PropertyKey(p), p]));
        const refused = new Set<string>();
        for (const entry of named.split(',')) {
            const whole = byKey.get(this.PropertyKey(entry));
            const lines = entry.split(/[\r\n]+/).map(l => this.PropertyKey(l)).filter(l => l.length > 0).map(l => byKey.get(l));
            for (const name of whole ? [whole] : lines.includes(undefined) ? [] : lines) if (name) refused.add(name);
        }
        return [...refused];
    }

    /** The case- and spacing-insensitive identity of a property name. */
    private PropertyKey(name: string): string {
        return name.trim().replace(/\s+/g, ' ').toLowerCase();
    }

    /**
     * The record as it would look with no field mapping, for the fallback identity hash. A property we
     * asked for only because it is mapped comes and goes with the mapping; hashing it would give the same
     * row a new ExternalID each time the mapping changes. A name the record also carries in its own
     * Name/Value container arrives either way, so it stays.
     */
    private WithoutMappedOnly(raw: Record<string, unknown>, mappedOnly: Set<string>): Record<string, unknown> {
        if (mappedOnly.size === 0) return raw;
        const own = new Set(HOIST_CONTAINERS.flatMap(([container, item]) =>
            this.NameValueItems(raw[container], item).map(pair => this.PropertyKey(pair.Name))));
        return Object.fromEntries(Object.entries(raw).filter(([name]) => {
            const key = this.PropertyKey(name);
            return !mappedOnly.has(key) || own.has(key);
        }));
    }

    /**
     * REST read. Walks `$page` from the declared start until the vendor's own envelope says to stop
     * (`links.next` absent, or the `count`/`page`/`pageSize` triple exhausted) or a SHORT page arrives —
     * never one un-paged fetch. Page size is the IO's `DefaultPageSize` capped by that endpoint's OWN
     * declared maximum (`Configuration.pagination.pageSizeMax`; the campaigns collection caps at 50) and
     * by the caller's remaining batch capacity.
     *
     * A non-paginating IO (`SupportsPagination=false` / `PaginationType='None'`) issues exactly one
     * request; the 34 single-record resources addressed by an Express-style `:param` are that case, and
     * they emit a `PATH_PARAMS_UNRESOLVED` warning + zero rows rather than firing a malformed URL when no
     * value for the parameter has been supplied.
     */
    private async FetchRestChanges(ctx: FetchContext, obj: MJIntegrationObjectEntity): Promise<FetchBatchResult> {
        const fields = this.GetCachedFields(obj.ID);
        const resolved = this.ResolveRestPath(ctx.CompanyIntegration, obj);
        if (resolved.Unresolved.length > 0) {
            return { Records: [], HasMore: false, Warnings: [this.UnresolvedPathWarning(obj, resolved.Unresolved)] };
        }
        const auth = await this.Authenticate(ctx.CompanyIntegration, ctx.ContextUser);
        const base = this.GetBaseURL(ctx.CompanyIntegration, auth);
        const pathWithFilter = this.AppendRestWatermarkFilter(resolved.Path, obj, ctx.WatermarkValue);
        const fullPath = this.JoinURL(base, pathWithFilter);
        const headers = this.BuildHeaders(auth);
        const paginates = obj.SupportsPagination && obj.PaginationType !== 'None';

        if (!paginates) {
            const response = await this.MakeHTTPRequest(auth, fullPath, 'GET', headers);
            this.ThrowOnRestError(response, `GET ${resolved.Path}`);
            const rows = this.NormalizeResponse(response.Body, obj.ResponseDataKey);
            return this.BuildFetchResult(obj, ctx.ObjectName, fields, rows, { HasMore: false });
        }
        return this.FetchRestPages(ctx, obj, fields, auth, fullPath, headers);
    }

    /** The REST page walk itself — split out so {@link FetchRestChanges} stays a dispatcher. */
    private async FetchRestPages(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        auth: SFMCAuthContext,
        fullPath: string,
        headers: Record<string, string>,
    ): Promise<FetchBatchResult> {
        const params = this.RestPageParamsFor(obj);
        const batchLimit = ctx.BatchSize && ctx.BatchSize > 0 ? ctx.BatchSize : Number.MAX_SAFE_INTEGER;
        const raws: Record<string, unknown>[] = [];
        let page = ctx.CurrentPage && ctx.CurrentPage > 0 ? ctx.CurrentPage : 1;
        let hasMore = true;
        let pages = 0;

        while (hasMore && raws.length < batchLimit && pages < MAX_REST_PAGES_PER_CALL) {
            const pageSize = this.EffectivePageSize(obj, params, batchLimit - raws.length);
            const url = this.BuildRestPaginatedURL(fullPath, params, page, pageSize, obj.StableOrderingKey);
            const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
            this.ThrowOnRestError(response, `GET ${url}`);
            const rows = this.NormalizeResponse(response.Body, obj.ResponseDataKey);
            for (const row of rows) raws.push(row);
            pages++;
            if (rows.length === 0) { hasMore = false; break; }
            const state = this.ExtractPaginationInfo(response.Body, 'PageNumber', page, 0, pageSize);
            hasMore = this.EnvelopeDeclaresPagination(response.Body) ? state.HasMore : rows.length >= pageSize;
            page = state.NextPage ?? page + 1;
        }
        return this.BuildFetchResult(obj, ctx.ObjectName, fields, raws, {
            HasMore: hasMore,
            NextPage: hasMore ? page : undefined,
        });
    }

    /**
     * Reads rows out of an arbitrary Data Extension through the DECLARED key-addressed row reader —
     * SOAP `Retrieve DataExtensionObject[<CustomerKey>]`, whose `Properties` request lists that DE's
     * OWN columns (discovered at runtime, because every SFMC Data Extension is customer-defined).
     * The resulting record carries those columns verbatim, so a tenant column that exists in NO declared
     * metadata still reaches `ExternalRecord.Fields` and the framework's custom-column capture.
     *
     * `ctx.RequestedSourceFields` never changes the request: every column the DE has is asked for already, and a
     * name it does not have would fail the whole Retrieve. The mapped names decide whether the read may go on
     * without the live column list, and each row also carries them ({@link WithColumnSpellings}). `obj` is the
     * saved object, or null before schema sync.
     */
    private async FetchDataExtensionRows(ctx: FetchContext, dataExtensionKey: string, obj: MJIntegrationObjectEntity | null): Promise<FetchBatchResult> {
        const requested = ctx.RequestedSourceFields ?? [];
        this.mappedFields.set(this.ObjectCacheKey(ctx.CompanyIntegration, ctx.ObjectName), requested);
        const de = await this.ResolveDataExtension(ctx.CompanyIntegration, ctx.ContextUser, ctx.ObjectName, dataExtensionKey, obj, requested);
        if (de.Properties.length === 0) return { Records: [], HasMore: false, Warnings: de.Warnings };
        const auth = await this.Authenticate(ctx.CompanyIntegration, ctx.ContextUser);
        const url = this.GetSoapURL(ctx.CompanyIntegration, auth);
        const objectType = ctx.ObjectName;
        const batchLimit = ctx.BatchSize && ctx.BatchSize > 0 ? ctx.BatchSize : SOAP_BATCH_SIZE;
        const filter = obj ? this.SoapWatermarkFilter(obj, ctx.WatermarkValue) : null;

        const raws: Record<string, unknown>[] = [];
        let continueRequestID: string | null = ctx.CurrentCursor ?? null;
        let overallStatus = '';
        let batches = 0;
        do {
            const envelope = this.BuildRetrieveEnvelope(auth, objectType, de.Properties, continueRequestID ? null : filter, continueRequestID);
            const soapBody = await this.SendSoap(ctx.CompanyIntegration, auth, url, 'Retrieve', envelope, objectType);
            for (const row of soapBody.Records) raws.push(this.DataExtensionRow(row, de.PrimaryKey));
            overallStatus = soapBody.OverallStatus;
            continueRequestID = soapBody.RequestID;
            batches++;
        } while (overallStatus === MORE_DATA_AVAILABLE && raws.length < batchLimit && batches < MAX_SOAP_BATCHES_PER_CALL);

        const hasMore = overallStatus === MORE_DATA_AVAILABLE;
        const watermark = obj ? this.ComputeWatermark(obj, raws) : undefined;
        const records = raws.map(r => this.BuildRecord(r, ctx.ObjectName, de.PrimaryKey, this.RowIdentityBasis(r, de.IdentityColumns)));
        this.AssertDistinctIdentities(ctx, raws, records, de.PrimaryKey, hasMore);
        return {
            Records: records.map(r => this.WithColumnSpellings(r, [...de.SavedNames, ...requested])),
            HasMore: hasMore,
            NextCursor: hasMore && continueRequestID ? continueRequestID : undefined,
            ...(watermark ? { NewWatermarkValue: watermark } : {}),
            ...(de.Warnings.length > 0 ? { Warnings: de.Warnings } : {}),
        };
    }

    /**
     * The columns and key a Data Extension read uses. The columns are always the live ones, so one added
     * since the last schema sync is read too; the saved fields stand in when the live list is unavailable.
     *
     * The key of a SAVED Data Extension stays the saved one, because existing records are matched on it.
     * If the live columns no longer include it the read is refused: quietly switching to another identity
     * would duplicate every row. It is returned in the live columns' spelling, which is the one the rows use.
     *
     * `IdentityColumns` (normalized names) are what identifies a row without a key: the columns that are both
     * saved and live, so a column added to the Data Extension does not give every existing row a new
     * ExternalID before schema sync has saved it.
     *
     * When SFMC fails to list the live columns, the saved ones only stand in if they include every mapped column.
     * Otherwise the failure is thrown: reading on would clear the mapped column in every record.
     */
    private async ResolveDataExtension(
        ci: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        objectName: string,
        dataExtensionKey: string,
        obj: MJIntegrationObjectEntity | null,
        requested: string[],
    ): Promise<{ Properties: string[]; PrimaryKey: string[]; IdentityColumns: Set<string>; SavedNames: string[]; Warnings: FetchWarning[] }> {
        const saved = obj ? this.GetCachedFields(obj.ID) : [];
        const SavedNames = saved.map(f => f.Name);
        const savedNames = new Set(SavedNames.map(name => this.PropertyKey(name)));
        const live = await this.ReadDataExtensionColumns(ci, dataExtensionKey, contextUser).catch((err: unknown) => {
            if (requested.some(name => name.trim() !== '' && !savedNames.has(this.PropertyKey(name)))) throw err;
            return [];
        });
        if (live.length === 0) {
            const outcome = saved.length > 0
                ? 'the read used the columns saved by the last schema sync, so newer columns are missing.'
                : 'the SOAP Retrieve of a Data Extension REQUIRES an explicit Properties list — skipping rather than issuing an invalid request.';
            return {
                Properties: SavedNames,
                PrimaryKey: this.PrimaryKeyFieldNames(saved),
                IdentityColumns: savedNames,
                SavedNames,
                Warnings: [{
                    Code: 'DE_COLUMNS_UNKNOWN',
                    Message: `"${objectName}": no DataExtensionField columns could be enumerated for Data Extension "${dataExtensionKey}"; ${outcome}`,
                    Data: { object: objectName, dataExtensionKey },
                }],
            };
        }
        const liveNames = new Map(live.map(c => [this.PropertyKey(c.Name), c.Name]));
        const livePK = live.filter(c => c.IsPrimaryKey).map(c => c.Name);
        if (saved.length === 0) return { Properties: [...liveNames.values()], PrimaryKey: livePK, IdentityColumns: new Set(liveNames.keys()), SavedNames, Warnings: [] };

        const savedPK = this.PrimaryKeyFieldNames(saved);
        const lost = savedPK.filter(name => !liveNames.has(this.PropertyKey(name)));
        if (lost.length > 0) {
            throw new Error(`"${objectName}": key column(s) ${lost.join(', ')} no longer exist in Data Extension "${dataExtensionKey}". Refresh the integration schema before syncing it again.`);
        }
        return {
            Properties: [...liveNames.values()],
            PrimaryKey: savedPK.map(name => liveNames.get(this.PropertyKey(name)) ?? name),
            IdentityColumns: new Set([...liveNames.keys()].filter(key => savedNames.has(key))),
            SavedNames,
            Warnings: [],
        };
    }

    /**
     * What identifies a Data Extension row that has no key: its identity columns as one flat object. The order
     * SFMC lists columns in, and the envelope around them, play no part.
     */
    private RowIdentityBasis(raw: Record<string, unknown>, columns: Set<string>): Record<string, unknown> {
        return Object.fromEntries([...this.RowValues(raw)].filter(([name]) => columns.has(name)));
    }

    /**
     * A Data Extension row with every column on its root. A column wins over a member of the SOAP envelope with
     * the same name: `CustomerKey` there is the key of the Data Extension, the same in every row, while a column
     * called `CustomerKey` is this row's own value. A key is only ever taken from the columns, so a row that comes
     * without its key column is never identified by the envelope. The `Properties` container itself is kept.
     */
    private DataExtensionRow(raw: Record<string, unknown>, primaryKey: string[]): Record<string, unknown> {
        const columns = this.RowColumns(raw);
        if (columns.length === 0) return raw;
        const values = this.RowValues(raw);
        const key = primaryKey.map((name): [string, unknown] => [name, values.get(this.PropertyKey(name)) ?? null]);
        return { ...raw, ...Object.fromEntries([...columns, ...key]), Properties: raw.Properties };
    }

    /** A Data Extension row's columns as SFMC spells them, from the `Properties` container they arrive in. */
    private RowColumns(raw: Record<string, unknown>): Array<[name: string, value: unknown]> {
        return this.NameValueCandidates(raw.Properties, 'Property').flatMap((item): Array<[string, unknown]> => {
            const name = this.IsRecord(item) ? this.ScalarString(item.Name) : null;
            return name && this.IsRecord(item) ? [[name, item.Value ?? null]] : [];
        });
    }

    /**
     * The record with each column also under the spelling of a saved field or mapping. The engine looks a mapping's
     * source field up exactly, so `iata-code` would miss the `IATA-Code` SFMC returns and clear the destination.
     * Columns that differ only in case or spacing and hold different values are left alone: picking one would be
     * a guess. Runs after the identity is computed, which therefore never depends on a mapping.
     */
    private WithColumnSpellings(record: ExternalRecord, names: string[]): ExternalRecord {
        const columns = this.RowColumns(record.Fields).map(([name]) => name);
        const named: Record<string, unknown> = {};
        for (const name of names.map(n => n.trim())) {
            if (columns.includes(name)) continue;
            const values = columns.filter(c => this.PropertyKey(c) === this.PropertyKey(name)).map(c => record.Fields[c]);
            if (values.length > 0 && values.every(v => Object.is(v, values[0]))) named[name] = values[0];
        }
        return Object.keys(named).length > 0 ? { ...record, Fields: { ...record.Fields, ...named } } : record;
    }

    /** A Data Extension row's column values by normalized name. */
    private RowValues(raw: Record<string, unknown>): Map<string, unknown> {
        const values = new Map(this.RowColumns(raw).map(([name, value]) => [this.PropertyKey(name), value]));
        if (values.size > 0) return values;
        return new Map(Object.entries(raw).map(([name, value]) => [this.PropertyKey(name), value ?? null]));
    }

    /**
     * Refuses a Data Extension read in which two different rows got the same hash identity, which happens when
     * they differ only in a column that is not part of it. The engine would write one over the other. Rows that
     * are equal in every column cannot be told apart and are let through. All pages of one read are compared.
     */
    private AssertDistinctIdentities(ctx: FetchContext, raws: Record<string, unknown>[], records: ExternalRecord[], primaryKey: string[], hasMore: boolean): void {
        const cacheKey = this.ObjectCacheKey(ctx.CompanyIntegration, ctx.ObjectName);
        const seen = (ctx.CurrentCursor ? this.keylessRows.get(cacheKey) : undefined) ?? new Map<string, string>();
        records.forEach((record, i) => {
            if (this.HasFullKey(raws[i], primaryKey)) return;
            const digest = computeContentHash({ ...raws[i], Properties: Object.fromEntries(this.RowValues(raws[i])) });
            if ((seen.get(record.ExternalID) ?? digest) !== digest) {
                this.keylessRows.delete(cacheKey);
                throw new Error(
                    `"${ctx.ObjectName}": two different rows have the same identity, because they have no primary key value and differ only in columns the last schema sync did not save. ` +
                    `Reading on would write one over the other. Declare a primary key on the Data Extension, or refresh the integration schema, before syncing it again.`,
                );
            }
            seen.set(record.ExternalID, digest);
        });
        if (hasMore && seen.size > 0) this.keylessRows.set(cacheKey, seen);
        else this.keylessRows.delete(cacheKey);
    }

    /**
     * Assembles a `FetchBatchResult`: FULL-RECORD pass-through into `ExternalRecord.Fields`, plus the
     * max-seen watermark. The watermark is computed from a FULLY-PARSED page only — any transport or
     * application fault throws upstream of here, so a partially-consumed batch never advances it.
     */
    private BuildFetchResult(
        obj: MJIntegrationObjectEntity,
        objectName: string,
        fields: MJIntegrationObjectFieldEntity[],
        raws: Record<string, unknown>[],
        pagination: { HasMore: boolean; NextPage?: number; NextCursor?: string },
        identityBasis: (raw: Record<string, unknown>) => Record<string, unknown> = raw => raw,
    ): FetchBatchResult {
        const pkNames = this.PrimaryKeyFieldNames(fields);
        const result: FetchBatchResult = {
            Records: raws.map(r => this.BuildRecord(r, objectName, pkNames, identityBasis(r))),
            HasMore: pagination.HasMore,
        };
        if (pagination.NextPage !== undefined) result.NextPage = pagination.NextPage;
        if (pagination.NextCursor !== undefined) result.NextCursor = pagination.NextCursor;
        const watermark = this.ComputeWatermark(obj, raws);
        if (watermark) result.NewWatermarkValue = watermark;
        return result;
    }

    /**
     * Get-one, per transport. SOAP issues a `Retrieve` with an `equals` `SimpleFilterPart` per declared
     * PK component (composite keys arrive `|`-joined, matching the engine's key serialization); REST
     * substitutes the id into the declared update/read path and GETs it.
     */
    public override async GetRecord(ctx: GetRecordContext): Promise<ExternalRecord | null> {
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        this.lastIntegrationID = ci.IntegrationID;
        const obj = this.GetCachedObject(ci.IntegrationID, ctx.ObjectName);
        const fields = this.GetCachedFields(obj.ID);
        return this.ResolveTransport(obj) === 'soap'
            ? this.GetSoapRecord(ci, contextUser, obj, fields, ctx.ExternalID)
            : this.GetRestRecord(ci, contextUser, obj, fields, ctx.ExternalID);
    }

    /**
     * SOAP get-one: a `Retrieve` filtered on the first primary-key component, then an exact match on all of them.
     * It asks for the same properties as a full read, because the engine compares the result field by field with
     * what that read returned. A push may run on an instance that has not read anything yet and so knows no mapping;
     * the saved Discovered and Custom fields are therefore always asked for. Returns null when no row matches
     * exactly: any other row is another record.
     */
    private async GetSoapRecord(
        ci: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        externalID: string,
    ): Promise<ExternalRecord | null> {
        const savedKey = this.PrimaryKeyFieldNames(fields);
        const parts = String(externalID).split('|');
        if (savedKey.length === 0 || parts.length !== savedKey.length) {
            throw new Error(
                `GetRecord for "${obj.Name}": external ID "${externalID}" does not match the declared primary key ` +
                `(${savedKey.join(', ') || 'none declared'}).`,
            );
        }
        const auth = await this.Authenticate(ci, contextUser);
        const url = this.GetSoapURL(ci, auth);
        const objectType = this.SoapObjectTypeFor(obj);
        const deKey = this.DataExtensionKeyFromObjectName(ci, obj.Name);
        const mapped = this.mappedFields.get(this.ObjectCacheKey(ci, obj.Name)) ?? [];
        const de = deKey ? await this.ResolveDataExtension(ci, contextUser, obj.Name, deKey, obj, mapped) : null;
        const pkNames = de?.PrimaryKey ?? savedKey;
        const added = fields.filter(f => f.MetadataSource === 'Discovered' || f.MetadataSource === 'Custom').map(f => f.Name);
        const plan = de ? null : this.PlanSoapRetrieve(ci, obj, fields, [...mapped, ...added], false);
        const filter = { Property: pkNames[0], Operator: 'equals', Value: parts[0] };

        let requestID: string | null = null;
        for (let batch = 0; batch < MAX_SOAP_BATCHES_PER_CALL; batch++) {
            const current: string | null = requestID;
            const send = (properties: string[]): Promise<SFMCSoapBody> => this.SendSoap(
                ci, auth, url, 'Retrieve',
                this.BuildRetrieveEnvelope(auth, objectType, properties, current ? null : filter, current), objectType,
            );
            const body: SFMCSoapBody = plan ? await this.RetrieveDroppingRefused(plan, send) : await send(de?.Properties ?? []);
            const rows = de ? body.Records.map(r => this.DataExtensionRow(r, pkNames)) : body.Records;
            const match = rows.find(r => this.HasFullKey(r, pkNames) && pkNames.every((n, i) => serializeKeyValue(r[n]) === parts[i]));
            if (match) {
                const record = this.BuildRecord(match, obj.Name, pkNames);
                return de ? this.WithColumnSpellings(record, [...de.SavedNames, ...mapped]) : record;
            }
            if (body.OverallStatus !== MORE_DATA_AVAILABLE || !body.RequestID) return null;
            requestID = body.RequestID;
        }
        throw new Error(`GetRecord for "${obj.Name}": "${externalID}" was not among the first ${MAX_SOAP_BATCHES_PER_CALL} batches of rows sharing its first key component.`);
    }

    /** REST get-one: the declared update path (or `APIPath/{id}`) with the id substituted, via GET. */
    private async GetRestRecord(
        ci: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        externalID: string,
    ): Promise<ExternalRecord | null> {
        const auth = await this.Authenticate(ci, contextUser);
        const template = obj.UpdateAPIPath ?? `${obj.APIPath.replace(/\/+$/, '')}/:id`;
        const path = this.SubstituteRestParams(template, externalID, this.PathParamValues(ci, obj));
        const url = this.JoinURL(this.GetBaseURL(ci, auth), path);
        const response = await this.MakeHTTPRequest(auth, url, 'GET', this.BuildHeaders(auth));
        if (response.Status === 404) return null;
        this.ThrowOnRestError(response, `GET ${path}`);
        const rows = this.NormalizeResponse(response.Body, obj.ResponseDataKey);
        return rows.length > 0 ? this.BuildRecord(rows[0], obj.Name, this.PrimaryKeyFieldNames(fields)) : null;
    }

    // ── Write path ───────────────────────────────────────────────────────────────────────────────
    //
    // Overridden (not inherited) for the reason stated in the class header: the SOAP half posts a
    // partnerAPI envelope to one URL and the REST half uses Express-style `:params` the base's
    // `{ID}`-only substitution leaves literal. Both branches still read their verb, path, body shape and
    // id location from the SAME per-operation metadata columns the base would have used, and CREATE
    // still routes through `BuildCreatedResult` so a 2xx with no record id fails LOUDLY.
    //
    // ACTION-shaped and bulk/async operations recorded as out-of-scope in the Integration's
    // `Configuration.OutOfScopeObjectFamilies` / `ActionCatalogSummary` are DELIBERATELY UNWIRED: a
    // message send, an import start or a contact-delete request is not per-record create semantics and is
    // never smuggled into CreateRecord.

    /** Create, dispatched by transport. Requires the IO's `CreateAPIPath` + `CreateMethod` to be populated. */
    public override async CreateRecord(ctx: CreateRecordContext): Promise<CRUDResult> {
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        this.lastIntegrationID = ci.IntegrationID;
        const obj = this.GetCachedObject(ci.IntegrationID, ctx.ObjectName);
        if (!obj.CreateAPIPath || !obj.CreateMethod) {
            throw new Error(
                `CreateRecord not supported for "${ctx.ObjectName}": CreateAPIPath / CreateMethod not configured on IntegrationObject.`,
            );
        }
        try {
            return this.ResolveTransport(obj) === 'soap'
                ? await this.SoapWrite(ci, contextUser, obj, 'Create', ctx.Attributes, null)
                : await this.RestWrite(ci, contextUser, obj, 'Create', ctx.Attributes, null);
        } catch (err: unknown) {
            return this.BuildCRUDError(err, 'CreateRecord', ctx.ObjectName);
        }
    }

    /** Update, dispatched by transport. Requires the IO's `UpdateAPIPath` + `UpdateMethod`. */
    public override async UpdateRecord(ctx: UpdateRecordContext): Promise<CRUDResult> {
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        this.lastIntegrationID = ci.IntegrationID;
        const obj = this.GetCachedObject(ci.IntegrationID, ctx.ObjectName);
        if (!obj.UpdateAPIPath || !obj.UpdateMethod) {
            throw new Error(
                `UpdateRecord not supported for "${ctx.ObjectName}": UpdateAPIPath / UpdateMethod not configured on IntegrationObject.`,
            );
        }
        try {
            return this.ResolveTransport(obj) === 'soap'
                ? await this.SoapWrite(ci, contextUser, obj, 'Update', ctx.Attributes, ctx.ExternalID)
                : await this.RestWrite(ci, contextUser, obj, 'Update', ctx.Attributes, ctx.ExternalID);
        } catch (err: unknown) {
            return this.BuildCRUDError(err, 'UpdateRecord', ctx.ObjectName);
        }
    }

    /** Delete, dispatched by transport. Requires the IO's `DeleteAPIPath` + `DeleteMethod`. */
    public override async DeleteRecord(ctx: DeleteRecordContext): Promise<CRUDResult> {
        const ci = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        this.lastIntegrationID = ci.IntegrationID;
        const obj = this.GetCachedObject(ci.IntegrationID, ctx.ObjectName);
        if (!obj.DeleteAPIPath || !obj.DeleteMethod) {
            throw new Error(
                `DeleteRecord not supported for "${ctx.ObjectName}": DeleteAPIPath / DeleteMethod not configured on IntegrationObject.`,
            );
        }
        try {
            return this.ResolveTransport(obj) === 'soap'
                ? await this.SoapWrite(ci, contextUser, obj, 'Delete', {}, ctx.ExternalID)
                : await this.RestWrite(ci, contextUser, obj, 'Delete', {}, ctx.ExternalID);
        } catch (err: unknown) {
            return this.BuildCRUDError(err, 'DeleteRecord', ctx.ObjectName);
        }
    }

    /**
     * The SOAP write: a `CreateRequest` / `UpdateRequest` / `DeleteRequest` envelope whose `<Objects>`
     * carries `xsi:type="par:<ObjectType>"` and the record's own elements. Update and Delete inject the
     * target's identity under the IO's declared PK column when the caller did not supply it. Success is
     * read from each `Results/StatusCode` — a partnerAPI application failure arrives with HTTP 200 and
     * `StatusCode=Error`, so HTTP status alone is never the verdict.
     */
    private async SoapWrite(
        ci: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        obj: MJIntegrationObjectEntity,
        operation: Exclude<SFMCSoapOperation, 'Retrieve'>,
        attributes: Record<string, unknown>,
        externalID: string | null,
    ): Promise<CRUDResult> {
        const fields = this.GetCachedFields(obj.ID);
        const objectType = this.SoapObjectTypeFor(obj);
        const payload = externalID === null
            ? attributes
            : this.WithInjectedKey(attributes, externalID, this.PrimaryKeyFieldNames(fields));
        const auth = await this.Authenticate(ci, contextUser);
        const envelope = this.BuildWriteEnvelope(auth, operation, objectType, payload);
        const body = await this.SendSoap(ci, auth, this.GetSoapURL(ci, auth), operation, envelope, objectType);

        const failure = body.ResultStatuses.find(r => r.StatusCode.toUpperCase() !== 'OK');
        if (failure) {
            return { Success: false, StatusCode: 200, ErrorMessage: `SFMC ${operation} ${objectType} failed: ${failure.StatusMessage || failure.StatusCode}` };
        }
        if (operation === 'Create') {
            const status = body.ResultStatuses[0];
            const created = status?.NewObjectID ?? status?.NewID ?? this.ScalarString(body.Records[0]?.ObjectID) ?? this.IdentityFromAttributes(attributes, this.PrimaryKeyFieldNames(fields));
            return this.BuildCreatedResult(created, 200, obj.Name);
        }
        return { Success: true, StatusCode: 200, ExternalID: externalID ?? '' };
    }

    /**
     * The REST write: the IO's declared method against its declared path, with Express-style `:params`
     * substituted from the external id (single-param paths) and from the operator's declared
     * `pathParams` map, and the body shaped per the declared `CreateBodyShape`/`CreateBodyKey`.
     */
    private async RestWrite(
        ci: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        obj: MJIntegrationObjectEntity,
        operation: Exclude<SFMCSoapOperation, 'Retrieve'>,
        attributes: Record<string, unknown>,
        externalID: string | null,
    ): Promise<CRUDResult> {
        const spec = this.RestOperationSpec(obj, operation);
        const params = { ...this.PathParamValues(ci, obj), ...this.StringValued(attributes) };
        const path = this.SubstituteRestParams(spec.Path, externalID, params);
        const remaining = this.UnresolvedParams(path);
        if (remaining.length > 0) {
            return { Success: false, StatusCode: 400, ErrorMessage: `SFMC ${operation} ${obj.Name}: unresolved path parameter(s) ${remaining.join(', ')} in "${spec.Path}".` };
        }
        const auth = await this.Authenticate(ci, contextUser);
        const url = this.JoinURL(this.GetBaseURL(ci, auth), path);
        const body = operation === 'Delete' ? undefined : this.BuildOperationBody(attributes, spec.BodyShape, spec.BodyKey);
        const response = await this.MakeHTTPRequest(auth, url, spec.Method, this.BuildHeaders(auth), body);
        if (response.Status < 200 || response.Status >= 300) {
            const parsed = this.ParseRestError(response);
            return { Success: false, StatusCode: response.Status, ErrorMessage: `SFMC ${operation} ${obj.Name} failed: HTTP ${response.Status} — ${parsed.Message}` };
        }
        if (operation === 'Create') {
            return this.BuildCreatedResult(this.ExtractIDFromResponse(response, spec.IDLocation), response.Status, obj.Name);
        }
        return { Success: true, StatusCode: response.Status, ExternalID: externalID ?? '' };
    }

    /** The declared per-operation columns for a REST verb, read straight off the IO row. */
    private RestOperationSpec(
        obj: MJIntegrationObjectEntity,
        operation: Exclude<SFMCSoapOperation, 'Retrieve'>,
    ): { Path: string; Method: string; BodyShape: string | null; BodyKey: string | null; IDLocation: string | null } {
        if (operation === 'Create') {
            return { Path: obj.CreateAPIPath ?? '', Method: obj.CreateMethod ?? 'POST', BodyShape: obj.CreateBodyShape, BodyKey: obj.CreateBodyKey, IDLocation: obj.CreateIDLocation };
        }
        if (operation === 'Update') {
            return { Path: obj.UpdateAPIPath ?? '', Method: obj.UpdateMethod ?? 'PATCH', BodyShape: obj.UpdateBodyShape, BodyKey: obj.UpdateBodyKey, IDLocation: obj.UpdateIDLocation };
        }
        return { Path: obj.DeleteAPIPath ?? '', Method: obj.DeleteMethod ?? 'DELETE', BodyShape: null, BodyKey: null, IDLocation: obj.DeleteIDLocation };
    }

    // ── SOAP envelope construction ───────────────────────────────────────────────────────────────

    /**
     * A partnerAPI `RetrieveRequestMsg`. Element order follows the WSDL's own `RetrieveRequest` sequence
     * (`ObjectType`, `Properties`, `Filter`, …, `ContinueRequest`), and the token rides the `<fueloauth>`
     * SOAP header exactly as the vendor's authentication page shows it.
     *
     * A continuation (`continueRequestID` non-null) still carries `ObjectType` and `Properties` — the
     * vendor's own .NET and Java samples rebuild both on every `ContinueRequest` — and drops the filter,
     * because the server already holds the original query behind the request id.
     */
    public BuildRetrieveEnvelope(
        auth: SFMCAuthContext,
        objectType: string,
        properties: string[],
        filter: { Property: string; Operator: string; Value: string; IsDate?: boolean } | null,
        continueRequestID: string | null,
    ): string {
        const lines: string[] = [];
        lines.push('    <par:RetrieveRequestMsg>');
        lines.push('      <par:RetrieveRequest>');
        lines.push(`        <par:ObjectType>${this.EscapeXml(objectType)}</par:ObjectType>`);
        for (const property of properties) lines.push(`        <par:Properties>${this.EscapeXml(property)}</par:Properties>`);
        if (filter) {
            const valueElement = filter.IsDate ? 'DateValue' : 'Value';
            lines.push('        <par:Filter xsi:type="par:SimpleFilterPart">');
            lines.push(`          <par:Property>${this.EscapeXml(filter.Property)}</par:Property>`);
            lines.push(`          <par:SimpleOperator>${this.EscapeXml(filter.Operator)}</par:SimpleOperator>`);
            lines.push(`          <par:${valueElement}>${this.EscapeXml(filter.Value)}</par:${valueElement}>`);
            lines.push('        </par:Filter>');
        }
        if (continueRequestID) lines.push(`        <par:ContinueRequest>${this.EscapeXml(continueRequestID)}</par:ContinueRequest>`);
        lines.push('      </par:RetrieveRequest>');
        lines.push('    </par:RetrieveRequestMsg>');
        return this.BuildSoapEnvelope(auth, lines.join('\n'));
    }

    /**
     * A partnerAPI `CreateRequest` / `UpdateRequest` / `DeleteRequest`. `<par:Options/>` is emitted
     * because the WSDL declares it `minOccurs="1"`, and `<par:Objects>` carries the `xsi:type` that
     * selects the object — the same ObjectType token the read path uses, taken from metadata.
     */
    public BuildWriteEnvelope(
        auth: SFMCAuthContext,
        operation: Exclude<SFMCSoapOperation, 'Retrieve'>,
        objectType: string,
        attributes: Record<string, unknown>,
    ): string {
        const lines: string[] = [];
        lines.push(`    <par:${operation}Request>`);
        lines.push('      <par:Options/>');
        lines.push(`      <par:Objects xsi:type="par:${this.EscapeXml(objectType)}">`);
        lines.push(this.RenderSoapNodes(attributes, '        '));
        lines.push('      </par:Objects>');
        lines.push(`    </par:${operation}Request>`);
        return this.BuildSoapEnvelope(auth, lines.filter(l => l.length > 0).join('\n'));
    }

    /** The SOAP 1.1 envelope shell: `<fueloauth>` header (literal vendor form) + the supplied body. */
    public BuildSoapEnvelope(auth: SFMCAuthContext, bodyXml: string): string {
        return '<?xml version="1.0" encoding="utf-8"?>\n' +
            `<soapenv:Envelope xmlns:soapenv="${SOAP_ENVELOPE_NS}" xmlns:par="${PARTNER_NS}" xmlns:xsi="${XSI_NS}">\n` +
            '  <soapenv:Header>\n' +
            `    <fueloauth>${this.EscapeXml(auth?.Token ?? '')}</fueloauth>\n` +
            '  </soapenv:Header>\n' +
            '  <soapenv:Body>\n' +
            `${bodyXml}\n` +
            '  </soapenv:Body>\n' +
            '</soapenv:Envelope>';
    }

    /** Renders write attributes as partnerAPI elements (nested objects → nested elements, arrays → repeats). */
    private RenderSoapNodes(attributes: Record<string, unknown>, indent: string): string {
        const parts: string[] = [];
        for (const [key, value] of Object.entries(attributes)) {
            const rendered = this.RenderSoapNode(key, value, indent);
            if (rendered.length > 0) parts.push(rendered);
        }
        return parts.join('\n');
    }

    private RenderSoapNode(key: string, value: unknown, indent: string): string {
        if (value == null) return '';
        const name = this.EscapeXml(key);
        if (Array.isArray(value)) {
            const children = value.map(item => this.RenderSoapNode(key, item, indent)).filter(s => s.length > 0);
            return children.join('\n');
        }
        if (typeof value === 'object' && !(value instanceof Date)) {
            const inner = this.RenderSoapNodes(value as Record<string, unknown>, `${indent}  `);
            return `${indent}<par:${name}>\n${inner}\n${indent}</par:${name}>`;
        }
        return `${indent}<par:${name}>${this.EscapeXml(this.ScalarText(value))}</par:${name}>`;
    }

    /**
     * Issues one SOAP call and returns its parsed body, raising a CLASSIFIED error first when the reply
     * is a fault or a non-2xx. Every partnerAPI reply goes through here precisely because a SOAP service
     * answers application faults — and throttles — with HTTP 500.
     */
    private async SendSoap(
        ci: MJCompanyIntegrationEntity,
        auth: SFMCAuthContext,
        url: string,
        operation: SFMCSoapOperation,
        envelope: string,
        objectType: string,
    ): Promise<SFMCSoapBody> {
        void ci;
        const request: SFMCSoapRequest = { Operation: operation, Envelope: envelope, ObjectType: objectType };
        const response = await this.MakeHTTPRequest(auth, url, 'POST', this.BuildHeaders(auth, operation), request);
        this.ThrowOnSoapError(response, `${operation} ${objectType}`);
        const body = this.AsSoapBody(response.Body);
        if (!body) {
            throw new SFMCRequestError(
                `SFMC ${operation} ${objectType} returned HTTP ${response.Status} with no partnerAPI body.`,
                response.Status, 'soap', null, undefined, 'CONNECTOR_ERROR',
            );
        }
        if (operation === 'Retrieve') this.ThrowOnRetrieveStatus(body, objectType, response.Status);
        return body;
    }

    /**
     * A failed `Retrieve` is NOT a Fault: SFMC answers HTTP 200 with a `RetrieveResponseMsg` whose
     * `OverallStatus` is `Error: <reason>` (e.g. a requested property the object will not return) and no
     * `Results`. Read as "no more data", that synced 0 rows forever — or, on a continuation, returned the
     * earlier batches as complete. The only non-failure values are `OK` and `MoreDataAvailable`; an absent
     * status is left to the callers as before.
     */
    protected ThrowOnRetrieveStatus(body: SFMCSoapBody, objectType: string, httpStatus: number): void {
        const status = body.OverallStatus;
        if (!status || status === 'OK' || status === MORE_DATA_AVAILABLE) return;
        throw new SFMCRequestError(
            `SFMC Retrieve ${objectType} failed: ${status}`,
            httpStatus, 'soap', null, undefined,
            this.ClassifySoapFault({ Code: '', FaultString: status, Message: status }),
        );
    }

    /**
     * {@link RetrieveAll} for the DISCOVERY paths: returns `[]` on ANY failure. Discovery must degrade,
     * never explode — a connection with no credential must still return its full DECLARED catalog.
     */
    private async RetrieveAllSafely(...args: Parameters<SFMCConnector['RetrieveAll']>): Promise<Record<string, unknown>[]> {
        return this.RetrieveAll(...args).catch(() => []);
    }

    /** SOAP `Retrieve` helper that walks continuations to exhaustion. Throws on any failure. */
    private async RetrieveAll(
        ci: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        objectType: string,
        properties: string[],
        filter: { Property: string; Operator: string; Value: string } | null = null,
    ): Promise<Record<string, unknown>[]> {
        const auth = await this.Authenticate(ci, contextUser);
        const url = this.GetSoapURL(ci, auth);
        const out: Record<string, unknown>[] = [];
        let continueRequestID: string | null = null;
        let overallStatus = '';
        let batches = 0;
        do {
            const envelope = this.BuildRetrieveEnvelope(auth, objectType, properties, continueRequestID ? null : filter, continueRequestID);
            const body = await this.SendSoap(ci, auth, url, 'Retrieve', envelope, objectType);
            for (const row of body.Records) out.push(row);
            overallStatus = body.OverallStatus;
            continueRequestID = body.RequestID;
            batches++;
        } while (overallStatus === MORE_DATA_AVAILABLE && batches < MAX_SOAP_BATCHES_PER_CALL);
        return out;
    }

    // ── SOAP response parsing ────────────────────────────────────────────────────────────────────

    /**
     * Normalizes a raw partnerAPI reply into `{ _soap }`. A `<soap:Fault>` is detected FIRST (it is the
     * shape both application errors and throttles take), then `OverallStatus` / `RequestID` / `Results`.
     * Namespace prefixes are irrelevant — the parser matches LOCAL names.
     */
    public ParseSoapResponse(xml: string, status: number, headers: Record<string, string>): RESTResponse {
        const root = this.ParseXml(xml);
        const body: SFMCSoapBody = { OverallStatus: '', RequestID: null, Records: [], ResultStatuses: [], Fault: null };
        if (!root) {
            return { Status: status, Body: { _soap: body }, Headers: headers };
        }
        const fault = this.FindFirst(root, 'Fault');
        if (fault) {
            const detail = this.FindFirst(fault, 'apifault') ?? fault;
            body.Fault = {
                FaultString: (this.TextOf(this.FindFirst(fault, 'faultstring')) ?? '').trim(),
                Code: (this.TextOf(this.FindFirst(detail, 'Code')) ?? '').trim(),
                Message: (this.TextOf(this.FindFirst(detail, 'Message')) ?? '').trim(),
            };
            return { Status: status >= 400 ? status : 500, Body: { _soap: body }, Headers: headers };
        }
        body.OverallStatus = (this.TextOf(this.FindFirst(root, 'OverallStatus')) ?? '').trim();
        body.RequestID = (this.TextOf(this.FindFirst(root, 'RequestID')) ?? '').trim() || null;
        this.CollectSoapResults(root, body, this.IsRetrieveResponse(root));
        return { Status: status, Body: { _soap: body }, Headers: headers };
    }

    /**
     * True when the envelope is a RETRIEVE reply (`<RetrieveResponseMsg>`), i.e. its `<Results>` are
     * RECORDS rather than per-operation write statuses.
     *
     * This has to be decided from the RESPONSE TYPE, never from the shape of an individual `<Results>`.
     * The obvious heuristic — "a Results carrying <StatusCode> is a write status" — is wrong on this
     * vendor, because `StatusCode`/`StatusMessage` are ORDINARY DATA FIELDS on retrievable objects
     * (`ResultItem` declares both). Under that heuristic every ResultItem row was filed as a write
     * status and the object silently synced ZERO rows — a real 0-row-forever defect that T5 and the
     * hybrid e2e both caught, and that would have hit any retrievable object owning a StatusCode field.
     */
    private IsRetrieveResponse(root: XmlNode): boolean {
        return this.FindFirst(root, 'RetrieveResponseMsg') !== null;
    }

    /** Pulls every `<Results>` element into records + per-result statuses. */
    private CollectSoapResults(root: XmlNode, body: SFMCSoapBody, isRetrieve: boolean): void {
        for (const result of this.FindAll(root, 'Results')) {
            const statusCode = isRetrieve ? null : this.TextOf(this.FindFirst(result, 'StatusCode'));
            if (statusCode !== null) {
                body.ResultStatuses.push({
                    StatusCode: statusCode.trim(),
                    StatusMessage: (this.TextOf(this.FindFirst(result, 'StatusMessage')) ?? '').trim(),
                    NewID: (this.TextOf(this.FindFirst(result, 'NewID')) ?? '').trim() || null,
                    NewObjectID: (this.TextOf(this.FindFirst(result, 'NewObjectID')) ?? '').trim() || null,
                });
                // A write response nests the affected record under <Object>; a read response IS the record.
                const nested = this.FindFirst(result, 'Object');
                if (nested) body.Records.push(this.NodeToRecord(nested));
                continue;
            }
            body.Records.push(this.NodeToRecord(result));
        }
    }

    /**
     * One `<Results>` element → a plain record carrying the COMPLETE source shape.
     *
     * Two vendor-specific hoists happen here, and only here: `Properties/Property{Name,Value}` (how a
     * `DataExtensionObject` row's columns arrive) and `Attributes/Attribute{Name,Value}` (how a
     * Subscriber's tenant-defined profile attributes arrive) are lifted onto the record root under their
     * own names. That is what puts an UNDECLARED tenant column into `ExternalRecord.Fields` where the
     * framework's custom-column capture can see it; the original nested containers are retained too, so
     * nothing from the source is lost. A hoist NEVER overwrites an envelope member of the same name —
     * the declared key (and therefore the record's identity) always wins.
     */
    private NodeToRecord(node: XmlNode): Record<string, unknown> {
        const record = this.NodeToObject(node);
        for (const [container, item] of HOIST_CONTAINERS) this.HoistNameValuePairs(record, container, item);
        return record;
    }

    /** Lifts a `{Name,Value}` collection onto the record root without clobbering existing members. */
    private HoistNameValuePairs(record: Record<string, unknown>, container: string, item: string): void {
        const holder = record[container];
        const items = this.NameValueItems(holder, item);
        for (const pair of items) {
            if (pair.Name.length === 0 || pair.Name in record) continue;
            record[pair.Name] = pair.Value;
        }
    }

    /**
     * Extracts `{Name,Value}` pairs from a hoist container, returning `[]` unless EVERY item matches.
     *
     * The partnerAPI uses BOTH shapes and the parser must accept both: a WRAPPER element whose children
     * are the pairs (`<Properties><Property><Name/><Value/></Property>…</Properties>` on
     * DataExtensionObject) and a REPEATED element that IS the pair
     * (`<Attributes><Name/><Value/></Attributes><Attributes>…` on Subscriber, whose WSDL member is
     * `maxOccurs="unbounded"`). A repeated element parses to an array, a single occurrence to one object.
     */
    private NameValueItems(holder: unknown, item: string): Array<{ Name: string; Value: unknown }> {
        const list = this.NameValueCandidates(holder, item);
        const out: Array<{ Name: string; Value: unknown }> = [];
        for (const entry of list) {
            if (!this.IsRecord(entry)) return [];
            const name = this.ScalarString(entry.Name);
            if (name === null || !('Value' in entry)) return [];
            out.push({ Name: name, Value: entry.Value });
        }
        return out;
    }

    /** The candidate pair nodes inside a hoist container, across the wrapper and repeated-element shapes. */
    private NameValueCandidates(holder: unknown, item: string): unknown[] {
        if (Array.isArray(holder)) return holder;
        if (!this.IsRecord(holder)) return [];
        const wrapped = holder[item];
        if (wrapped !== undefined) return Array.isArray(wrapped) ? wrapped : [wrapped];
        return 'Name' in holder ? [holder] : [];
    }

    /** An element → a plain object. Leaf → text (or null for `xsi:nil`/empty); repeats → arrays. */
    private NodeToObject(node: XmlNode): Record<string, unknown> {
        const out: Record<string, unknown> = {};
        for (const child of node.Children) {
            const value = this.NodeValue(child);
            if (child.Name in out) {
                const existing = out[child.Name];
                if (Array.isArray(existing)) existing.push(value);
                else out[child.Name] = [existing, value];
            } else {
                out[child.Name] = value;
            }
        }
        return out;
    }

    private NodeValue(node: XmlNode): unknown {
        if ((node.Attributes['xsi:nil'] ?? node.Attributes['nil']) === 'true') return null;
        if (node.Children.length === 0) {
            const text = node.Text.trim();
            return text.length === 0 ? null : text;
        }
        return this.NodeToObject(node);
    }

    // ── Error classification (transport-specific: SOAP throttles are 500, REST throttles are 429) ──

    /**
     * Raises a classified error for a faulted or non-2xx SOAP reply.
     *
     * THE THROTTLE-SHAPED 500 IS THE CASE THIS EXISTS FOR. The vendor's own Rate Limiting page documents
     * SOAP throttling as `HTTP 500` carrying `faultstring=Rate Limited` and `apifault/Code=17`. Treating
     * every 500 as fatal would abort a sync on a condition the vendor expects the caller to BACK OFF from,
     * so a throttle-shaped fault classifies as `RATE_LIMIT_EXCEEDED` (retryable) while every other fault
     * is classified on its own code/message. A 429 with `Retry-After`, if this transport ever emits one,
     * is still honoured.
     */
    protected ThrowOnSoapError(response: RESTResponse, operation: string): void {
        const body = this.AsSoapBody(response.Body);
        const fault = body?.Fault ?? null;
        const retryAfterMs = this.RetryAfterFromHeaders(response.Headers);
        if (fault) {
            const throttled = this.IsSoapThrottle(fault);
            throw new SFMCRequestError(
                `SFMC SOAP Fault on ${operation} [${fault.Code || 'n/a'}]: ${fault.Message || fault.FaultString || 'unknown fault'}`,
                response.Status, 'soap', fault.Code || null, retryAfterMs,
                throttled ? 'RATE_LIMIT_EXCEEDED' : this.ClassifySoapFault(fault),
            );
        }
        if (response.Status === 429 || response.Status === 503) {
            throw new SFMCRequestError(
                `SFMC ${operation} rate limited: HTTP ${response.Status}`,
                response.Status, 'soap', null, retryAfterMs, 'RATE_LIMIT_EXCEEDED',
            );
        }
        if (response.Status < 200 || response.Status >= 300) {
            throw new SFMCRequestError(
                `SFMC ${operation} failed: HTTP ${response.Status}`,
                response.Status, 'soap', null, retryAfterMs, ClassifyError(new Error(`HTTP ${response.Status}`)).Code,
            );
        }
    }

    /**
     * Is this SOAP fault the vendor's documented throttle? `apifault/Code=17` is the literal value on the
     * vendor's sample payload; the `faultstring`/`Message` text is matched too because the vendor's code
     * table is explicitly non-exhaustive and a rate-limit fault must never be mistaken for a hard error.
     */
    public IsSoapThrottle(fault: SFMCSoapFault): boolean {
        if (fault.Code.trim() === SOAP_THROTTLE_FAULT_CODE) return true;
        const text = `${fault.FaultString} ${fault.Message}`.toLowerCase();
        return /rate\s*limit|throttl|too many requests/.test(text);
    }

    /** Maps a non-throttle SOAP fault onto the engine's `SyncErrorCode` space by PATTERN, never a frozen list. */
    public ClassifySoapFault(fault: SFMCSoapFault): SyncErrorCode {
        const text = `${fault.Code} ${fault.FaultString} ${fault.Message}`.toLowerCase();
        if (/unauthor|not authenticated|invalid token|expired|forbidden|permission|privilege/.test(text)) return 'CONFIGURATION_ERROR';
        if (/not found|does not exist|unknown object|invalid objecttype/.test(text)) return 'MATCH_RESOLUTION_ERROR';
        if (/invalid|required|malformed|unable to parse|bad request|property .* not retriev/.test(text)) return 'VALIDATION_ERROR';
        if (/timeout|timed out/.test(text)) return 'NETWORK_TIMEOUT';
        return ClassifyError(new Error(`${fault.Code} ${fault.Message || fault.FaultString}`)).Code;
    }

    /**
     * Raises a classified error for a non-2xx REST reply. REST throttling is `HTTP 429` with a JSON body
     * (`errorcode` 50100 carrying `Retry-After`, or 50200 with none — then exponential backoff per the
     * vendor's own best-practices page). A generic REST 500 is NOT this vendor's REST throttle signal and
     * is deliberately NOT conflated with the SOAP 500 rule.
     */
    protected ThrowOnRestError(response: RESTResponse, operation: string): void {
        if (response.Status >= 200 && response.Status < 300) return;
        const parsed = this.ParseRestError(response);
        const headerRetry = this.RetryAfterFromHeaders(response.Headers);
        const retryAfterMs = headerRetry ?? (parsed.RetryAfterSeconds !== null ? parsed.RetryAfterSeconds * 1000 : undefined);
        const throttled = response.Status === 429 || (parsed.ErrorCode !== null && REST_THROTTLE_ERROR_CODES.has(parsed.ErrorCode));
        throw new SFMCRequestError(
            `SFMC ${operation} failed: HTTP ${response.Status}${parsed.ErrorCode !== null ? ` (errorcode ${parsed.ErrorCode})` : ''} — ${parsed.Message}`,
            response.Status, 'rest', parsed.ErrorCode !== null ? String(parsed.ErrorCode) : null, retryAfterMs,
            throttled ? 'RATE_LIMIT_EXCEEDED' : this.ClassifyRestStatus(response.Status),
        );
    }

    /** Maps a REST HTTP status onto the engine's `SyncErrorCode` space (the vendor's documented table). */
    public ClassifyRestStatus(status: number): SyncErrorCode {
        if (status === 401 || status === 403) return 'CONFIGURATION_ERROR';
        if (status === 404 || status === 596) return 'MATCH_RESOLUTION_ERROR';
        if (status === 409) return 'DUPLICATE_KEY';
        if (status === 408 || status === 504) return 'NETWORK_TIMEOUT';
        if (status >= 400 && status < 500) return 'VALIDATION_ERROR';
        return ClassifyError(new Error(`HTTP ${status}`)).Code;
    }

    /** Parses the vendor's REST error body `{ message, errorcode, documentation, retryAfter }`. */
    public ParseRestError(response: RESTResponse): SFMCRestError {
        const body = response.Body;
        if (!this.IsRecord(body)) {
            return { Message: typeof body === 'string' && body.length > 0 ? body.slice(0, 300) : `HTTP ${response.Status}`, ErrorCode: null, RetryAfterSeconds: null };
        }
        const message = this.ScalarString(body.message) ?? this.ScalarString(body.errorMessage) ?? this.ScalarString(body.error) ?? `HTTP ${response.Status}`;
        return {
            Message: message,
            ErrorCode: this.ScalarNumber(body.errorcode),
            RetryAfterSeconds: this.ScalarNumber(body.retryAfter),
        };
    }

    /** `Retry-After` (delta-seconds or HTTP-date) → milliseconds. */
    private RetryAfterFromHeaders(headers: Record<string, string> | undefined): number | undefined {
        const value = headers?.['retry-after'] ?? headers?.['Retry-After'];
        if (!value) return undefined;
        const seconds = Number(value);
        if (Number.isFinite(seconds) && seconds >= 0) return Math.round(seconds * 1000);
        const when = Date.parse(value);
        return Number.isNaN(when) ? undefined : Math.max(0, when - Date.now());
    }

    private BuildCRUDError(err: unknown, operation: string, objectName: string): CRUDResult {
        const status = err instanceof SFMCRequestError ? err.Status : 500;
        return { Success: false, StatusCode: status, ErrorMessage: `${operation} failed for ${objectName}: ${this.SafeMessage(err)}` };
    }

    // ── REST URL / pagination / filter helpers ───────────────────────────────────────────────────

    /**
     * The `$`-prefixed page parameters for one REST object, taken from ITS OWN declared
     * `Configuration.pagination.params`. This matters because the vendor's parameter TABLES document
     * unprefixed `page`/`pageSize`/`orderBy` while its own EXAMPLE REQUESTS send `$page`/`$pageSize`/
     * `$orderBy` — a confirmed table-vs-example disagreement resolved in favour of the examples. The
     * `$pageSize` / `$pagesize` casing likewise varies per endpoint and is read, not assumed.
     */
    public RestPageParamsFor(obj: MJIntegrationObjectEntity): RestPageParams {
        const pagination = this.ReadIOConfigRecord(obj, 'pagination');
        const declared = Array.isArray(pagination?.params)
            ? pagination.params.filter((p): p is string => typeof p === 'string')
            : [];
        const pick = (...candidates: string[]): string | null => {
            for (const candidate of candidates) {
                const hit = declared.find(p => p === candidate);
                if (hit) return hit;
            }
            for (const candidate of candidates) {
                const hit = declared.find(p => p.toLowerCase() === candidate.toLowerCase());
                if (hit) return hit;
            }
            return null;
        };
        return {
            PageParam: pick('$page') ?? '$page',
            SizeParam: pick('$pageSize', '$pagesize') ?? '$pageSize',
            OrderParam: pick('$orderBy', '$orderby'),
            MaxPageSize: this.ScalarNumber(pagination?.pageSizeMax),
        };
    }

    /** Page size = the IO's declared default, capped by the ENDPOINT's own maximum and the batch capacity. */
    public EffectivePageSize(obj: MJIntegrationObjectEntity, params: RestPageParams, remainingCapacity: number): number {
        const declared = obj.DefaultPageSize && obj.DefaultPageSize > 0 ? obj.DefaultPageSize : 50;
        const capped = params.MaxPageSize && params.MaxPageSize > 0 ? Math.min(declared, params.MaxPageSize) : declared;
        const bounded = Number.isFinite(remainingCapacity) && remainingCapacity > 0 ? Math.min(capped, remainingCapacity) : capped;
        return Math.max(1, bounded);
    }

    /** Appends the resolved `$`-prefixed page params (and `$orderBy` when the IO declares an ordering key). */
    public BuildRestPaginatedURL(basePath: string, params: RestPageParams, page: number, pageSize: number, orderBy?: string | null): string {
        const separator = basePath.includes('?') ? '&' : '?';
        let url = `${basePath}${separator}${params.PageParam}=${page}&${params.SizeParam}=${pageSize}`;
        if (params.OrderParam && orderBy) url += `&${params.OrderParam}=${encodeURIComponent(`${orderBy} ASC`)}`;
        return url;
    }

    /** Does the vendor's envelope itself declare paging state (`links.next`, or a count/page/pageSize triple)? */
    public EnvelopeDeclaresPagination(rawBody: unknown): boolean {
        if (!this.IsRecord(rawBody)) return false;
        if (this.NextLinkHref(rawBody) !== null) return true;
        return this.ScalarNumber(rawBody.count) !== null && this.ScalarNumber(rawBody.page) !== null && this.ScalarNumber(rawBody.pageSize) !== null;
    }

    /** The REST half of {@link ExtractPaginationInfo}. */
    private ExtractRestPaginationInfo(rawBody: unknown, currentPage: number, pageSize: number): PaginationState {
        if (!this.IsRecord(rawBody)) return { HasMore: false };
        const state: PaginationState = { HasMore: false, NextPage: currentPage + 1 };
        const total = this.ScalarNumber(rawBody.count);
        if (total !== null) state.TotalRecords = total;
        if (this.NextLinkHref(rawBody) !== null) { state.HasMore = true; return state; }
        const page = this.ScalarNumber(rawBody.page);
        const size = this.ScalarNumber(rawBody.pageSize) ?? pageSize;
        if (total !== null && page !== null && size > 0) { state.HasMore = page * size < total; return state; }
        return state;
    }

    /** `links.next.href` when the envelope publishes one (the campaigns collection does). */
    private NextLinkHref(body: Record<string, unknown>): string | null {
        const links = body.links;
        if (!this.IsRecord(links)) return null;
        const next = links.next;
        if (typeof next === 'string') return next.length > 0 ? next : null;
        if (this.IsRecord(next)) {
            const href = this.ScalarString(next.href);
            return href && href.length > 0 ? href : null;
        }
        return null;
    }

    /**
     * Resolves an IO's `APIPath` for a READ: substitutes every Express-style `:param` from the operator's
     * declared `pathParams` map, and reports any that remain. The connector NEVER fires a URL with an
     * unsubstituted parameter — that would be a guaranteed 404/400 dressed up as a sync attempt.
     */
    public ResolveRestPath(ci: MJCompanyIntegrationEntity, obj: MJIntegrationObjectEntity): { Path: string; Unresolved: string[] } {
        const path = this.SubstituteRestParams(obj.APIPath, null, this.PathParamValues(ci, obj));
        return { Path: path, Unresolved: this.UnresolvedParams(path) };
    }

    /** The non-fatal diagnostic the engine surfaces when a `:param` path could not be resolved. */
    private UnresolvedPathWarning(obj: MJIntegrationObjectEntity, unresolved: string[]): FetchWarning {
        return {
            Code: 'PATH_PARAMS_UNRESOLVED',
            Message:
                `"${obj.Name}": APIPath "${obj.APIPath}" needs value(s) for ${unresolved.join(', ')} that no parent record or ` +
                `connection configuration supplies — declare them under Configuration.pathParams to enable this object. ` +
                `Skipping rather than issuing an invalid request.`,
            Data: { object: obj.Name, apiPath: obj.APIPath, unresolved },
        };
    }

    /** Substitutes `:param` segments (and a bare `{id}`) from the external id and the supplied value map. */
    public SubstituteRestParams(path: string, externalID: string | null, values: Record<string, string>): string {
        const names = this.ParamNames(path);
        let out = path;
        for (const name of names) {
            const value = values[name] ?? values[name.toLowerCase()];
            if (value === undefined) continue;
            out = out.replace(new RegExp(`:${name}\\b`, 'g'), encodeURIComponent(value));
        }
        // An EMPTY-valued query parameter (`…/status?operationID=`) is a declared slot, not a literal —
        // fill it from the same value map before falling back to the external id.
        out = out.replace(/([?&])([A-Za-z0-9_]+)=(?=$|&)/g, (match, sep: string, name: string) => {
            const value = values[name] ?? values[name.toLowerCase()];
            return value === undefined ? match : `${sep}${name}=${encodeURIComponent(value)}`;
        });
        const remaining = this.ParamNames(out);
        if (externalID !== null && remaining.length === 1) {
            out = out.replace(new RegExp(`:${remaining[0]}\\b`, 'g'), encodeURIComponent(externalID));
        }
        if (externalID !== null) {
            out = out.replace(/\{ID\}|\{id\}|\{ExternalID\}/g, encodeURIComponent(externalID));
            out = out.replace(/([?&][A-Za-z0-9_]+=)(?=$|&)/g, (_m, prefix: string) => `${prefix}${encodeURIComponent(externalID)}`);
        }
        return out;
    }

    /** Parameter names still unresolved in a path: `:name` segments plus empty-valued query params. */
    public UnresolvedParams(path: string): string[] {
        const out = this.ParamNames(path);
        for (const match of path.matchAll(/[?&]([A-Za-z0-9_]+)=(?=$|&)/g)) out.push(match[1]);
        return out;
    }

    /** The `:name` parameter names in a path, in order, de-duplicated. */
    private ParamNames(path: string): string[] {
        const names: string[] = [];
        for (const match of path.matchAll(/:([A-Za-z_][A-Za-z0-9_]*)/g)) {
            if (!names.includes(match[1])) names.push(match[1]);
        }
        return names;
    }

    /**
     * Appends the IO's DECLARED REST incremental filter (`Configuration.incrementalFilterFormat`, e.g.
     * `$filter=<watermark> gt '<value>'`) once a watermark exists. An IO that declares a watermark FIELD
     * but no filter FORMAT does a full scan — the vendor publishes no `$filter` for those endpoints and
     * inventing one would silently drop rows.
     */
    public AppendRestWatermarkFilter(path: string, obj: MJIntegrationObjectEntity, watermarkValue: string | null): string {
        if (!obj.SupportsIncrementalSync || !watermarkValue) return path;
        const field = (obj.IncrementalWatermarkField ?? '').trim();
        const template = this.ReadIOConfigString(obj, 'incrementalFilterFormat');
        if (!field || !template) return path;
        const equals = template.indexOf('=');
        if (equals <= 0) return path;
        const paramName = template.slice(0, equals).trim();
        const expression = template.slice(equals + 1)
            .replace(/<watermark>/g, field)
            .replace(/<value>/g, this.FormatWatermark(watermarkValue));
        const separator = path.includes('?') ? '&' : '?';
        return `${path}${separator}${encodeURIComponent(paramName)}=${encodeURIComponent(expression)}`;
    }

    /**
     * The declared SOAP incremental filter: a `SimpleFilterPart` `greaterThan` on the IO's own
     * `IncrementalWatermarkField`, carried in `DateValue` (the WSDL's `xsd:dateTime` slot) because every
     * SOAP watermark this vendor exposes is a date. No declared watermark, or no watermark value yet ⇒
     * NO filter (a full scan); the connector never synthesizes one.
     */
    public SoapWatermarkFilter(
        obj: MJIntegrationObjectEntity,
        watermarkValue: string | null,
    ): { Property: string; Operator: string; Value: string; IsDate: boolean } | null {
        if (!obj.SupportsIncrementalSync || !watermarkValue) return null;
        const field = (obj.IncrementalWatermarkField ?? '').trim();
        if (!field) return null;
        return { Property: field, Operator: 'greaterThan', Value: this.FormatWatermark(watermarkValue), IsDate: true };
    }

    /**
     * Wire timestamp form. A value that already looks like an ISO 8601 timestamp is passed back VERBATIM —
     * it is the same representation the API itself returned, and re-applying an offset is precisely the
     * mis-implementation that silently skips or re-reads rows at a watermark boundary. The vendor
     * publishes no canonical account timezone credential-free (it lives on `v2/userinfo`'s `zoneinfo`),
     * so no offset is ever assumed here; only a non-ISO value (epoch millis) is normalized.
     */
    public FormatWatermark(watermark: string): string {
        const trimmed = watermark.trim();
        if (/^\d{4}-\d{2}-\d{2}([T ]|$)/.test(trimmed)) return trimmed;
        if (/^\d+$/.test(trimmed)) {
            const asNumber = Number(trimmed);
            if (Number.isFinite(asNumber) && asNumber > 100_000_000_000) return new Date(asNumber).toISOString();
        }
        const parsed = Date.parse(trimmed);
        return Number.isNaN(parsed) ? trimmed : new Date(parsed).toISOString();
    }

    /** Max watermark value seen in a fully-parsed batch, or undefined when the object is not incremental. */
    public ComputeWatermark(obj: MJIntegrationObjectEntity, records: Record<string, unknown>[]): string | undefined {
        if (!obj.SupportsIncrementalSync) return undefined;
        const field = (obj.IncrementalWatermarkField ?? '').trim();
        if (!field) return undefined;
        const lower = field.toLowerCase();
        let max: string | undefined;
        for (const record of records) {
            for (const [key, value] of Object.entries(record)) {
                if (key.toLowerCase() !== lower || value == null) continue;
                const text = this.ScalarText(value);
                if (!max || text > max) max = text;
            }
        }
        return max;
    }

    // ── Metadata readers (every vendor specific comes from metadata, never from code) ────────────

    /**
     * The transport for an object. `Configuration.transport` is authoritative; a DISCOVERED Data
     * Extension (persisted without a marker) is recognised by its `ObjectType[key]`-shaped name, and an
     * object whose APIPath is the SOAP door falls back to SOAP. REST is the residual default — which is
     * correct, because this base class's native protocol is REST.
     */
    public ResolveTransport(obj: MJIntegrationObjectEntity): SFMCTransport {
        const declared = this.ReadIOConfigString(obj, 'transport');
        if (declared === 'soap' || declared === 'rest') return declared;
        if (this.ReadIOConfigString(obj, 'soapObjectType')) return 'soap';
        if (/^[A-Za-z0-9_]+\[.+\]$/.test(obj.Name)) return 'soap';
        if (/\/Service\.asmx$/i.test(obj.APIPath ?? '')) return 'soap';
        return 'rest';
    }

    /** The `RetrieveRequest.ObjectType` token: declared `Configuration.soapObjectType`, else the IO name. */
    public SoapObjectTypeFor(obj: MJIntegrationObjectEntity): string {
        return this.ReadIOConfigString(obj, 'soapObjectType') ?? obj.Name;
    }

    /**
     * The `<Properties>` list a SOAP `Retrieve` must carry (the API rejects a Retrieve without one).
     *
     * It starts with {@link ProtectedPropertiesFor}. The rest is OPTIONAL: {@link RetrieveDroppingRefused} drops
     * what SFMC refuses. It is made of the fields added to the catalog since (`MetadataSource` Discovered or
     * Custom), then `requested`, the engine's mapped source fields. A discovered field was seen in a
     * RESPONSE, which does not make it a property the API accepts in a request: Subscriber's `First Name`
     * profile attribute arrives inside `Attributes` and fails the Retrieve when asked for by name.
     *
     * `requested` only ever ADDS. Narrowing to it would lose the key, the watermark and everything that
     * flows into CustomOverflow. A known field that is missing from the list was left out on purpose
     * (json-typed, omitted by an override, or marked `notRetrievable`), so mapping it does not add it.
     */
    public RetrievePropertiesFor(
        obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
        requested?: string[],
    ): string[] {
        const { Properties: override, NotRetrievable: excluded } = this.RetrieveOverrideFor(obj);
        const isAdded = (f: MJIntegrationObjectFieldEntity): boolean => f.MetadataSource === 'Discovered' || f.MetadataSource === 'Custom';
        const isJson = (f: MJIntegrationObjectFieldEntity): boolean => (f.Type ?? '').toLowerCase() === 'json';
        const added = override ? [] : fields.filter(isAdded).map(f => f.Name);
        const json = fields.filter(isJson).map(f => f.Name);
        const declared = fields.filter(f => !isAdded(f)).map(f => f.Name);
        const defaults = this.UniqueProperties(this.ProtectedPropertiesFor(obj, fields), added, [...excluded, ...json]);
        return this.UniqueProperties(defaults, requested ?? [], [...excluded, ...json, ...declared]);
    }

    /**
     * The properties every Retrieve of this object must send, whatever is mapped: its DECLARED fields minus
     * the complex (`json`-typed) members, which the partnerAPI refuses to return, plus the primary key and
     * the incremental watermark. A refusal of one of these fails the read.
     *
     * `Configuration.retrieveProperties` on the IO is the metadata escape hatch for an object whose
     * retrievable set diverges from its declared set:
     *  - `properties` replaces the declared fields. The key and the watermark are still added, because
     *    losing them would silently change record identity or stop incremental sync.
     *  - `notRetrievable` lists properties never to request, and is the only way to leave out the key or
     *    the watermark. Without its key an object uses the content-hash identity of {@link BuildRecord}.
     */
    public ProtectedPropertiesFor(obj: MJIntegrationObjectEntity, fields: MJIntegrationObjectFieldEntity[]): string[] {
        const { Properties: override, NotRetrievable: excluded } = this.RetrieveOverrideFor(obj);
        const declared = override ?? fields
            .filter(f => (f.Type ?? '').toLowerCase() !== 'json' && f.MetadataSource !== 'Discovered' && f.MetadataSource !== 'Custom')
            .map(f => f.Name);
        const watermark = obj.SupportsIncrementalSync ? obj.IncrementalWatermarkField ?? '' : '';
        const list = this.UniqueProperties([...declared, ...this.PrimaryKeyFieldNames(fields), watermark], [], []);
        const banned = new Set(excluded.map(n => this.PropertyKey(n)));
        return list.filter(name => !banned.has(this.PropertyKey(name)));
    }

    /** `Configuration.retrieveProperties`: the property list that replaces the declared one, and the names never to send. */
    private RetrieveOverrideFor(obj: MJIntegrationObjectEntity): { Properties: string[] | null; NotRetrievable: string[] } {
        const config = this.ReadIOConfigRecord(obj, 'retrieveProperties');
        const strings = (value: unknown): string[] | null =>
            Array.isArray(value) ? value.filter((p): p is string => typeof p === 'string') : null;
        return { Properties: strings(config?.properties), NotRetrievable: strings(config?.notRetrievable) ?? [] };
    }

    /** `base`, then each of `extra` not in `leftOut`: trimmed, without blanks, the first spelling of a name winning. */
    private UniqueProperties(base: string[], extra: string[], leftOut: string[]): string[] {
        const out = new Map<string, string>();
        const add = (name: string): void => {
            const key = this.PropertyKey(name);
            if (key.length > 0 && !out.has(key)) out.set(key, name.trim());
        };
        base.forEach(add);
        const banned = new Set(leftOut.map(n => this.PropertyKey(n)));
        extra.filter(name => !banned.has(this.PropertyKey(name))).forEach(add);
        return [...out.values()];
    }

    /** Declared PK components in Sequence order (empty when the object declares none). */
    public PrimaryKeyFieldNames(fields: MJIntegrationObjectFieldEntity[]): string[] {
        return fields.filter(f => f.IsPrimaryKey).sort((a, b) => a.Sequence - b.Sequence).map(f => f.Name);
    }

    /** An IO by name, or null — the non-throwing sibling of the base's `GetCachedObject`. */
    private TryGetCachedObject(integrationID: string, objectName: string): MJIntegrationObjectEntity | null {
        return IntegrationEngineBase.Instance.GetIntegrationObject(integrationID, objectName) ?? null;
    }

    /** The `Integration.Configuration.DynamicObjectModel.declaredMechanism[index]` ObjectType, or a fallback. */
    private DeclaredMechanismType(ci: MJCompanyIntegrationEntity, index: number, fallback: string): string {
        const model = this.ReadIntegrationConfigRecord(ci, 'DynamicObjectModel');
        const declared = Array.isArray(model?.declaredMechanism) ? model.declaredMechanism : [];
        const value = declared[index];
        return typeof value === 'string' && value.trim().length > 0 ? value.trim() : fallback;
    }

    /** The `ObjectType[key]` name this connector mints for a discovered Data Extension. */
    public DataExtensionObjectName(ci: MJCompanyIntegrationEntity, dataExtensionKey: string): string {
        const model = this.ReadIntegrationConfigRecord(ci, 'DynamicObjectModel');
        const declared = Array.isArray(model?.declaredMechanism) ? model.declaredMechanism : [];
        const template = declared.find((d): d is string => typeof d === 'string' && d.includes('['));
        const prefix = template ? template.slice(0, template.indexOf('[')) : DEFAULT_DE_ROW_OBJECT_TYPE;
        return `${prefix}[${dataExtensionKey}]`;
    }

    /** The Data Extension CustomerKey inside an `ObjectType[key]` object name, or null when it isn't one. */
    public DataExtensionKeyFromObjectName(ci: MJCompanyIntegrationEntity, objectName: string): string | null {
        const match = /^([A-Za-z0-9_]+)\[(.+)\]$/.exec(objectName.trim());
        if (!match) return null;
        const expected = this.DataExtensionObjectName(ci, 'x').replace(/\[x\]$/, '');
        return match[1] === expected ? match[2] : null;
    }

    /** Operator-declared values for an object's `:params` (per-object map wins over the flat map). */
    private PathParamValues(ci: MJCompanyIntegrationEntity, obj: MJIntegrationObjectEntity): Record<string, string> {
        const declared = this.ReadIOConfigRecord(obj, 'pathParams');
        const fromMetadata = declared ? this.StringValued(declared) : {};
        const settings = this.ReadConnectionSettings(ci);
        const raw = settings.pathParams ?? settings.PathParams;
        if (!this.IsRecord(raw)) return fromMetadata;
        const flat = this.StringValued(raw);
        const scoped = this.IsRecord(raw[obj.Name]) ? this.StringValued(raw[obj.Name] as Record<string, unknown>) : {};
        return { ...fromMetadata, ...flat, ...scoped };
    }

    // ── Record shaping ───────────────────────────────────────────────────────────────────────────

    /**
     * FULL-RECORD PASS-THROUGH plus STABLE identity.
     *
     * `Fields` carries the COMPLETE parsed source record — every partnerAPI element and every hoisted
     * Data-Extension / Subscriber-attribute column, declared or not — so the framework's custom-column
     * capture sees everything the source returned.
     *
     * Identity is the DECLARED primary key when every component is present (`ObjectID`, `CustomerKey`,
     * `SubscriberKey` or `id`, whichever the metadata names), joined with `|` for a composite. When the
     * source leaves a component empty — which is the documented state of the tracking-event objects,
     * whose rows are system-generated log records — identity falls back to a deterministic CONTENT HASH
     * of the record. That hash is stable across passes for unchanged content and is NEVER derived from a
     * volatile field, so a re-sync matches rather than duplicating. A single empty PK column is stamped
     * with the same value so the row remains storable.
     *
     * `identityBasis` is what the fallback hash covers: the whole record unless the caller leaves out
     * columns whose presence depends on the request (see {@link WithoutMappedOnly}).
     */
    public BuildRecord(
        raw: Record<string, unknown>,
        objectType: string,
        pkFieldNames: string[],
        identityBasis: Record<string, unknown> = raw,
    ): ExternalRecord {
        const allPkPresent = this.HasFullKey(raw, pkFieldNames);
        const resolvedID = allPkPresent
            ? pkFieldNames.map(name => serializeKeyValue(raw[name])).join('|')
            : computeContentHash(identityBasis);
        let fields = raw;
        if (!allPkPresent && pkFieldNames.length === 1
            && (raw[pkFieldNames[0]] == null || serializeKeyValue(raw[pkFieldNames[0]]).length === 0)) {
            fields = { ...raw, [pkFieldNames[0]]: resolvedID };
        }
        return { ExternalID: resolvedID, ObjectType: objectType, Fields: fields };
    }

    /** Whether a record has a value for every primary-key component. False when there is no key. */
    private HasFullKey(raw: Record<string, unknown>, pkFieldNames: string[]): boolean {
        return pkFieldNames.length > 0 && pkFieldNames.every(name => raw[name] != null && serializeKeyValue(raw[name]).length > 0);
    }

    /** Injects the write target's identity under the declared PK when the caller did not supply it. */
    private WithInjectedKey(attributes: Record<string, unknown>, externalID: string, pkNames: string[]): Record<string, unknown> {
        if (pkNames.length === 0) return { ...attributes };
        const parts = String(externalID).split('|');
        const out = { ...attributes };
        pkNames.forEach((name, index) => {
            if (out[name] === undefined && parts[index] !== undefined) out[name] = parts[index];
        });
        return out;
    }

    /** The identity a caller SUBMITTED, used when a create response carries no id of its own. */
    private IdentityFromAttributes(attributes: Record<string, unknown>, pkNames: string[]): string | undefined {
        for (const name of pkNames) {
            const value = attributes[name];
            if (value != null && String(value).trim().length > 0) return String(value).trim();
        }
        return undefined;
    }

    // ── Config resolution ────────────────────────────────────────────────────────────────────────

    /** Resolves the connection config from the credential store (secrets) ∪ Configuration JSON (overrides). */
    protected async ParseConfig(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<SFMCConfig> {
        const raw: Record<string, unknown> = {};
        if (companyIntegration.CredentialID) {
            Object.assign(raw, await this.LoadCredentialValues(companyIntegration.CredentialID, contextUser));
        }
        Object.assign(raw, this.ReadConnectionSettings(companyIntegration));

        const candidate: SFMCConfig = {
            ClientID: this.PickSetting(raw, 'ClientID', 'ClientId', 'client_id') ?? '',
            ClientSecret: this.PickSetting(raw, 'ClientSecret', 'client_secret') ?? '',
            Subdomain: this.PickSetting(raw, 'Subdomain', 'subdomain', 'tenantSubdomain') ?? '',
            AccountID: this.PickSetting(raw, 'AccountID', 'AccountId', 'account_id', 'MID') ?? null,
            Scope: this.PickSetting(raw, 'Scope', 'scope', 'scopes') ?? null,
            AuthBaseURL: this.PickSetting(raw, 'AuthBaseURL', 'authInstanceUrl', 'auth_instance_url', 'BaseURL') ?? null,
            RestBaseURL: this.PickSetting(raw, 'RestBaseURL', 'restInstanceUrl', 'rest_instance_url') ?? null,
            SoapBaseURL: this.PickSetting(raw, 'SoapBaseURL', 'soapInstanceUrl', 'soap_instance_url') ?? null,
            PathParams: {},
        };
        const parsed = ConfigSchema.safeParse(candidate);
        if (!parsed.success) {
            throw new Error(`SFMC configuration invalid: ${parsed.error.issues.map(i => i.message).join('; ')}`);
        }
        if (candidate.Subdomain.length === 0 && !candidate.AuthBaseURL) {
            throw new Error('SFMC configuration invalid: Subdomain is required unless an explicit AuthBaseURL override is supplied.');
        }
        return candidate;
    }

    /** The AUTH host: an explicit operator override, else the documented subdomain template. */
    private AuthBaseFor(config: SFMCConfig): string {
        if (config.AuthBaseURL) return config.AuthBaseURL;
        return this.SubstituteSubdomain(AUTH_HOST_TEMPLATE, config.Subdomain);
    }

    /**
     * Turns a minted token into the connector's auth context — and this is where the tenant's base URIs
     * are DECIDED: `rest_instance_url` / `soap_instance_url` off the token response first, then an
     * operator override, then the documented subdomain template. `BaseURLsFromToken` records which.
     */
    private BuildAuthContext(token: SFMCToken, config: SFMCConfig): SFMCAuthContext {
        const extra = token.Extra ?? {};
        const restFromToken = this.ScalarString(extra.rest_instance_url);
        const soapFromToken = this.ScalarString(extra.soap_instance_url);
        return {
            Token: token.AccessToken,
            ExpiresAt: new Date(token.ExpiresAt),
            RestBaseURL: restFromToken ?? config.RestBaseURL ?? this.SubstituteSubdomain(REST_HOST_TEMPLATE, config.Subdomain),
            SoapBaseURL: this.NormalizeSoapURL(soapFromToken ?? config.SoapBaseURL ?? this.SubstituteSubdomain(SOAP_HOST_TEMPLATE, config.Subdomain)),
            BaseURLsFromToken: restFromToken !== null || soapFromToken !== null,
        };
    }

    /** One token manager per connection, with the refresh margin widened for SFMC's ~20-minute token. */
    private TokenManagerFor(companyIntegration: MJCompanyIntegrationEntity): SFMCTokenManager {
        const key = companyIntegration.ID ?? companyIntegration.IntegrationID ?? 'default';
        let manager = this.tokenManagers.get(key);
        if (!manager) {
            manager = new SFMCTokenManager();
            manager.RefreshBufferMs = TOKEN_REFRESH_MARGIN_MS;
            this.tokenManagers.set(key, manager);
        }
        return manager;
    }

    private async LoadCredentialValues(credentialID: string, contextUser: UserInfo): Promise<Record<string, unknown>> {
        const md = new Metadata();
        const credential = await md.GetEntityObject<MJCredentialEntity>('MJ: Credentials', contextUser);
        const loaded = await credential.Load(credentialID);
        if (!loaded || !credential.Values) return {};
        try {
            const parsed: unknown = JSON.parse(credential.Values);
            return this.IsRecord(parsed) ? parsed : {};
        } catch {
            return {};
        }
    }

    /** `CompanyIntegration.Configuration` as a flat settings map (never throws on malformed JSON). */
    private ReadConnectionSettings(companyIntegration: MJCompanyIntegrationEntity): Record<string, unknown> {
        return this.ParseJsonRecord(companyIntegration?.Configuration ?? null);
    }

    /** A named member of the Integration-level `Configuration` (the vendor-wide evidenced facts block). */
    private ReadIntegrationConfigRecord(ci: MJCompanyIntegrationEntity, key: string): Record<string, unknown> | null {
        const integration = IntegrationEngineBase.Instance.GetIntegrationByID(ci.IntegrationID);
        const config = this.ParseJsonRecord(integration?.Configuration ?? null);
        const value = config[key];
        return this.IsRecord(value) ? value : null;
    }

    /** A string member of an IO's `Configuration`. */
    private ReadIOConfigString(obj: MJIntegrationObjectEntity, key: string): string | null {
        const value = this.ParseJsonRecord(obj?.Configuration ?? null)[key];
        return typeof value === 'string' && value.trim().length > 0 ? value.trim() : null;
    }

    /** An object member of an IO's `Configuration`. */
    private ReadIOConfigRecord(obj: MJIntegrationObjectEntity, key: string): Record<string, unknown> | null {
        const value = this.ParseJsonRecord(obj?.Configuration ?? null)[key];
        return this.IsRecord(value) ? value : null;
    }

    // ── XML parsing (prefix-agnostic, single pass) ───────────────────────────────────────────────

    /**
     * A minimal, single-pass XML reader sufficient for the partnerAPI's document shape: elements,
     * attributes, text, CDATA, self-closing tags, comments and the XML declaration. Element names are
     * reduced to their LOCAL name so `par:Results`, `Results` and `ns2:Results` all match, which is what
     * makes the parser robust against whichever prefix a stack happens to emit. Returns a synthetic root
     * whose children are the document's top-level elements.
     */
    public ParseXml(xml: string): XmlNode | null {
        if (!xml || xml.trim().length === 0) return null;
        const root: XmlNode = { Name: '#document', Attributes: {}, Children: [], Text: '' };
        const stack: XmlNode[] = [root];
        const tagRe = /<(\/)?([A-Za-z_][\w.\-]*(?::[A-Za-z_][\w.\-]*)?)((?:"[^"]*"|'[^']*'|[^>"'])*?)(\/)?>/g;
        let cursor = 0;
        let match: RegExpExecArray | null;
        const source = this.StripXmlNoise(xml);
        while ((match = tagRe.exec(source)) !== null) {
            const parent = stack[stack.length - 1];
            parent.Text += source.slice(cursor, match.index);
            cursor = tagRe.lastIndex;
            const [, closing, qualified, attrText, selfClosing] = match;
            const name = qualified.includes(':') ? qualified.slice(qualified.indexOf(':') + 1) : qualified;
            if (closing) {
                if (stack.length > 1) stack.pop();
                continue;
            }
            const node: XmlNode = { Name: name, Attributes: this.ParseAttributes(attrText ?? ''), Children: [], Text: '' };
            parent.Children.push(node);
            if (!selfClosing) stack.push(node);
        }
        stack[stack.length - 1].Text += source.slice(cursor);
        this.DecodeNodeText(root);
        return root;
    }

    /** Removes comments, the XML declaration and DOCTYPE, and unwraps CDATA into escaped text. */
    private StripXmlNoise(xml: string): string {
        return xml
            .replace(/<!--[\s\S]*?-->/g, '')
            .replace(/<\?[\s\S]*?\?>/g, '')
            .replace(/<!DOCTYPE[^>]*>/gi, '')
            .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, (_m, inner: string) => this.EscapeXml(inner));
    }

    private ParseAttributes(attrText: string): Record<string, string> {
        const out: Record<string, string> = {};
        for (const match of attrText.matchAll(/([A-Za-z_][\w.\-]*(?::[A-Za-z_][\w.\-]*)?)\s*=\s*("([^"]*)"|'([^']*)')/g)) {
            out[match[1]] = this.DecodeXml(match[3] ?? match[4] ?? '');
        }
        return out;
    }

    /** Decodes entity references in every node's text, depth-first. */
    private DecodeNodeText(node: XmlNode): void {
        node.Text = this.DecodeXml(node.Text);
        for (const child of node.Children) this.DecodeNodeText(child);
    }

    /** First descendant with the given local name (breadth-first), or null. */
    private FindFirst(node: XmlNode, localName: string): XmlNode | null {
        const queue: XmlNode[] = [...node.Children];
        while (queue.length > 0) {
            const current = queue.shift() as XmlNode;
            if (current.Name === localName) return current;
            for (const child of current.Children) queue.push(child);
        }
        return null;
    }

    /** Every descendant with the given local name (does not descend INTO a match). */
    private FindAll(node: XmlNode, localName: string): XmlNode[] {
        const out: XmlNode[] = [];
        const queue: XmlNode[] = [...node.Children];
        while (queue.length > 0) {
            const current = queue.shift() as XmlNode;
            if (current.Name === localName) { out.push(current); continue; }
            for (const child of current.Children) queue.push(child);
        }
        return out;
    }

    private TextOf(node: XmlNode | null): string | null {
        return node ? node.Text : null;
    }

    // ── Small utilities ──────────────────────────────────────────────────────────────────────────

    /** Narrows an unknown body to the structured SOAP request this connector's SOAP path posts. */
    private AsSoapRequest(body: unknown): SFMCSoapRequest | null {
        if (!this.IsRecord(body)) return null;
        const envelope = body.Envelope;
        const operation = body.Operation;
        if (typeof envelope !== 'string' || typeof operation !== 'string') return null;
        return { Operation: operation as SFMCSoapOperation, Envelope: envelope, ObjectType: this.ScalarString(body.ObjectType) ?? '' };
    }

    /** Narrows a normalized response body to its parsed partnerAPI payload, or null for a REST body. */
    private AsSoapBody(rawBody: unknown): SFMCSoapBody | null {
        if (!this.IsRecord(rawBody)) return null;
        const soap = rawBody._soap;
        if (!this.IsRecord(soap) || !Array.isArray(soap.Records)) return null;
        return soap as unknown as SFMCSoapBody;
    }

    /** Parses a REST body, tolerating an empty body and a non-JSON payload. */
    private ParseJsonBody(text: string): unknown {
        if (!text || text.trim().length === 0) return null;
        try { return JSON.parse(text); } catch { return text; }
    }

    /** Parses a JSON settings/config column into a record (never throws). */
    private ParseJsonRecord(value: string | null): Record<string, unknown> {
        if (!value) return {};
        try {
            const parsed: unknown = JSON.parse(value);
            return this.IsRecord(parsed) ? parsed : {};
        } catch {
            return {};
        }
    }

    /** The first array-valued member of an envelope (the generic collection-detection fallback). */
    private FirstArrayMember(body: Record<string, unknown>): unknown[] | null {
        for (const value of Object.values(body)) {
            if (Array.isArray(value)) return value;
        }
        return null;
    }

    /** Case-insensitive lookup across a settings map, returning the first non-empty match. */
    private PickSetting(settings: Record<string, unknown>, ...keys: string[]): string | null {
        for (const key of keys) {
            for (const [k, v] of Object.entries(settings)) {
                if (k.toLowerCase() !== key.toLowerCase()) continue;
                const text = this.ScalarString(v);
                if (text !== null && text.length > 0) return text;
            }
        }
        return null;
    }

    /** Substitutes the connection's subdomain into a documented host template. */
    private SubstituteSubdomain(template: string, subdomain: string): string {
        return template.replace('{subdomain}', subdomain);
    }

    /** Joins a base URI and a path without doubling or dropping the separator. */
    private JoinURL(baseURL: string, path: string): string {
        const base = baseURL.endsWith('/') ? baseURL.slice(0, -1) : baseURL;
        const suffix = path.startsWith('/') ? path : `/${path}`;
        return `${base}${suffix}`;
    }

    /** Host-only rendering of a URI, for messages that must not echo a full tenant endpoint with a query. */
    private HostOf(url: string): string {
        try { return new URL(url).host; } catch { return url; }
    }

    private IsRecord(value: unknown): value is Record<string, unknown> {
        return typeof value === 'object' && value !== null && !Array.isArray(value);
    }

    private ScalarString(value: unknown): string | null {
        if (value == null) return null;
        if (typeof value === 'string') return value;
        if (typeof value === 'number' || typeof value === 'boolean') return String(value);
        return null;
    }

    private ScalarNumber(value: unknown): number | null {
        if (typeof value === 'number' && Number.isFinite(value)) return value;
        if (typeof value === 'string' && value.trim().length > 0) {
            const parsed = Number(value);
            if (Number.isFinite(parsed)) return parsed;
        }
        return null;
    }

    private ScalarBoolean(value: unknown): boolean | null {
        if (typeof value === 'boolean') return value;
        if (typeof value === 'string') {
            const lower = value.trim().toLowerCase();
            if (lower === 'true') return true;
            if (lower === 'false') return false;
        }
        return null;
    }

    private ScalarText(value: unknown): string {
        if (value instanceof Date) return value.toISOString();
        if (value !== null && typeof value === 'object') return JSON.stringify(value);
        return String(value);
    }

    /** A record's string-valued members, for path-parameter substitution. */
    private StringValued(source: Record<string, unknown>): Record<string, string> {
        const out: Record<string, string> = {};
        for (const [key, value] of Object.entries(source)) {
            const text = this.ScalarString(value);
            if (text !== null) out[key] = text;
        }
        return out;
    }

    /** Bounded-concurrency task runner for the best-effort introspection sweep. */
    private async RunBoundedTasks<T>(items: T[], concurrency: number, worker: (item: T) => Promise<void>): Promise<void> {
        const queue = [...items];
        const lanes = Array.from({ length: Math.max(1, Math.min(concurrency, queue.length)) }, async () => {
            for (;;) {
                const next = queue.shift();
                if (next === undefined) return;
                await worker(next);
            }
        });
        await Promise.all(lanes);
    }

    /** Header list → a lowercase-keyed object. */
    private HeadersToObject(headers: Headers): Record<string, string> {
        const out: Record<string, string> = {};
        headers.forEach((value, key) => { out[key.toLowerCase()] = value; });
        return out;
    }

    /**
     * An error message safe to surface. SFMC bearer tokens are opaque high-entropy strings that a
     * verbose transport error could echo; any `Bearer <token>` / `<fueloauth>` fragment is redacted so a
     * credential can never reach a log, a sync artifact or a UI toast.
     */
    private SafeMessage(err: unknown): string {
        const message = err instanceof Error ? err.message : String(err);
        return this.ScrubSecrets(message);
    }

    /** Redacts bearer tokens, `<fueloauth>` payloads and client secrets from arbitrary text. */
    public ScrubSecrets(text: string): string {
        return text
            .replace(/(Bearer\s+)[A-Za-z0-9._\-]+/gi, '$1***')
            .replace(/(<fueloauth>)[\s\S]*?(<\/fueloauth>)/gi, '$1***$2')
            .replace(/(&lt;fueloauth&gt;)[\s\S]*?(&lt;\/fueloauth&gt;)/gi, '$1***$2')
            .replace(/(client_secret=)[^&\s"']+/gi, '$1***')
            .replace(/("access_token"\s*:\s*")[^"]*(")/gi, '$1***$2');
    }

    private EscapeXml(value: string): string {
        return value
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&apos;');
    }

    private DecodeXml(value: string): string {
        return value
            .replace(/&lt;/g, '<')
            .replace(/&gt;/g, '>')
            .replace(/&quot;/g, '"')
            .replace(/&apos;/g, "'")
            .replace(/&#x([0-9a-fA-F]+);/g, (_m, hex: string) => String.fromCodePoint(parseInt(hex, 16)))
            .replace(/&#(\d+);/g, (_m, dec: string) => String.fromCodePoint(Number(dec)))
            .replace(/&amp;/g, '&');
    }
}

/** Tree-shaking prevention — import and call from the package entry point / Open App bootstrap. */
export function LoadSFMCConnector(): void { /* no-op */ }
