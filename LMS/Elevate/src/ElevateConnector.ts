import { RegisterClass } from '@memberjunction/global';
import { Metadata, type UserInfo } from '@memberjunction/core';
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
    ClassifyError,
    computeContentHash,
    serializeKeyValue,
    type RESTAuthContext,
    type RESTResponse,
    type PaginationState,
    type PaginationType,
    type RateLimitPolicy,
    type ConnectionTestResult,
    type ExternalObjectSchema,
    type ExternalFieldSchema,
    type FetchContext,
    type FetchBatchResult,
    type FetchWarning,
    type ExternalRecord,
    type SourceSchemaInfo,
    type SyncErrorCode,
    type ErrorSeverity,
    type UpdateRecordContext,
    type DeleteRecordContext,
    type CRUDResult,
} from '@memberjunction/integration-engine';
import { mergeDeclaredWithSampledFields } from '@memberjunction/connector-schema-merge';
import { parseReportsCatalog, type CatalogResource } from './ReportsCatalogPage.js';

// ─── Design note — WHY THE GENERIC REST READ PATH IS OVERRIDDEN ────────────────
//
// Elevate's Report API is NOT a REST collection API and the base class's generic per-operation
// GET-list CRUD does not fit it. Every declared object is read through ONE endpoint
// (`POST <siteUrl>/api/reports`) and the object is chosen by a BODY field, not by a URL path
// segment or query param. `Configuration.ReadContract.differsFromGenericCRUD` (metadata) states
// this verbatim: "exactly ONE endpoint serves every object, the HTTP method is POST (not GET),
// object selection is a BODY field ... and column selection is an explicit `fields` allow-list".
// A generic `GET <APIPath>` emission answers 301/404/405 on EVERY object, so `FetchChanges` is
// overridden here. That is an evidenced idiosyncrasy, not a shortcut — the WRITE surface stays on
// the base class's generic per-operation slots (see CreateRecord, which is NOT overridden).
//
// The four things this connector must get right, all of them metadata-routed:
//
//  1. THE ENVELOPE. Every read POSTs { api_key, format, resource, fields, filters } to the single
//     door. `resource` comes from the IO's `Configuration.resourceWireValue` (e.g. 'accountingCode',
//     which the RealityProbe proved correct against the vendor's own prose spelling 'accountCode');
//     the door path comes from `IntegrationObject.APIPath` ('/api/reports' — the server's own 301
//     Location target, NOT the documented trailing-slash form). Nothing is guessed in code.
//
//  2. THE FIELD ALLOW-LIST IS NOT PASS-THROUGH. The door returns ONLY the columns the request asks
//     for, and rejects the WHOLE query (HTTP 500) for one unrecognised name. The selector is built
//     from the object's declared IOFs — using each IOF's `Configuration.wireSelector`, which carries
//     the vendor's DOT-PATH form ('product.title', 'user.member_id') rather than the MJ column name —
//     UNIONED with the field names runtime discovery has learned for THIS connection from the door's
//     own `response.labels` dictionary AND then PROVEN acceptable by an out-of-band probe. A hardcoded
//     list would truncate every record to the build-time guess without ever showing up as an error;
//     an UNPROVEN learned name in a data read would put every row of the object behind a guess, because
//     the allow-list is all-or-nothing. Discovery is speculative; the data read never is.
//
//  3. FORMAT IS json WHENEVER A DOT-PATH SELECTOR IS USED. The vendor's own words: "CSV, being a
//     'flat' data format, is limited to only the values in the top-most layer of the API response".
//     csv is opt-in per connection AND refused when the selection is not flat.
//
//  4. BULK IS DATE-WINDOWED, NOT PAGED. The RealityProbe DECIDED pagination NEGATIVE at volume
//     (29,003 rows unfiltered == the sum of 15 all-HTTP-200 yearly windows; limit/offset/page/
//     per_page/page_size all inert), so no paging scheme is invented here. Large pulls are chunked
//     into consecutive non-overlapping windows on the object's DECLARED date field via
//     `{"<field>":{"date":[from,to]}}` — the exact filter shape the probe partitioned with — and every
//     single read verifies the door's own `response.count` against `response.items.length`, which is
//     the silent-truncation tripwire above the volume actually probed.
//
// There is NO vendor host: `GetBaseURL` derives strictly from the connection's own `siteUrl`. The
// vendor's published demo host and demo key are probe-only artefacts and appear NOWHERE in this file.
// The api_key travels in the request BODY, is injected at the single transport choke point, and is
// never logged, never embedded in an error message, and never written to a fixture.

/** Vendor-documented cap on how many times a rejected field name is dropped before the read gives up. */
const MAX_SELECTOR_REPAIRS = 8;

/** Hard ceiling on requests one object's chunked salvage may spend converging in a single fetch. */
const MAX_CHUNK_REQUESTS = 32;

/** Maximum times a single windowed query is halved when the door reports truncation. */
const MAX_WINDOW_SPLIT_DEPTH = 12;

/** Default window span, in days, for a chunked bulk pull — the probe partitioned by year. */
const DEFAULT_WINDOW_DAYS = 365;

/** Maximum 429 retries per request. A 500 from this door is a CLIENT error and is NEVER retried. */
const MAX_THROTTLE_RETRIES = 3;

/** Upper bound on any single honoured `Retry-After` sleep, so a hostile header cannot wedge a sync. */
const MAX_RETRY_AFTER_MS = 60_000;

/** Bound on the create-side `product_url` side-channel, so a long push cannot grow it without limit. */
const MAX_TRACKED_PRODUCT_URLS = 1_000;

/** Parsed per-connection credential. There is no vendor host, so `SiteUrl` is mandatory. */
interface ElevateCredentials {
    /** The client's OWN Elevate site root, e.g. `https://learn.example.org`. */
    SiteUrl?: string;
    /** The per-client Report/Registration API key. Travels in the request BODY on every call. */
    ApiKey?: string;
}

/** Resolved per-connection auth + routing context. */
interface ElevateAuthContext extends RESTAuthContext {
    /** Per-connection base URL derived from the connection's `siteUrl` — never a vendor default. */
    SiteUrl: string;
    /** The api_key injected into every request body. NEVER logged, NEVER put in an error message. */
    ApiKey: string;
    /** The IntegrationID this context was resolved for (metadata lookups off the request path). */
    IntegrationID: string;
}

/** The read contract for ONE object, entirely resolved from metadata. */
interface ElevateReadRoute {
    /** Door path, from `IntegrationObject.APIPath` (probe-corrected to the no-slash canonical form). */
    Door: string;
    /** Wire value for the envelope's `resource` selector, from the IO's `Configuration`. */
    Resource: string;
    /** Dotted path to the row array, from `IntegrationObject.ResponseDataKey`. */
    DataKey: string | null;
    /** Dotted path to the door's own total for the query — the completeness tripwire's left-hand side. */
    CountKey: string;
    /** Dotted path to the per-resource field→label dictionary that feeds runtime DiscoverFields. */
    LabelsKey: string;
}

/** One declared read column: the MJ column name plus how to ask for it and where it lands. */
interface ElevateReadColumn {
    /** MJ/IOF column name (flat, e.g. `product_title`). */
    Name: string;
    /** Wire selector the door accepts (dot-path, e.g. `product.title`). */
    WireSelector: string;
    /** Path into the response row where the value actually lands (e.g. `['product','title']`). */
    ResponsePath: string[];
    /** Whether it is (part of) the object's key. */
    IsKey: boolean;
    /** Whether schema sync added it (`MetadataSource` Discovered): seen on this site, but not proven requestable. */
    Discovered: boolean;
}

/** The checked `fields` allow-list for one data read. Everything in it is a wire selector. */
interface ElevateSelection {
    /** Every selector to send. */
    Selectors: string[];
    /** The part the object needs to be read safely: its key columns and its watermark. */
    Required: string[];
    /** The object's readable key columns, the ones chunks are joined on. */
    KeyColumns: ElevateReadColumn[];
    /**
     * Selectors the object can be read without: proven learned names, mapped catalog names, and columns that
     * schema sync saved as Discovered. Empty when nothing else would be left to ask for.
     */
    Optional: string[];
    /** The part of `Optional` that schema sync saved. On an object without a key these columns identify its records. */
    Saved: string[];
    /** Mapped names, and on an object without a readable key saved Discovered ones, that no probe has proven yet. */
    Unproven: string[];
}

/** One consecutive, non-overlapping date window of a chunked bulk pull. */
interface ElevateWindow {
    /** Inclusive lower bound, `YYYY-MM-DD`. */
    From: string;
    /** Inclusive upper bound, `YYYY-MM-DD`. */
    To: string;
}

/** A classified Elevate failure, derived from the observed error ENVELOPE rather than the status alone. */
export interface ElevateErrorClassification {
    /** Whether this response is a FAILURE at all. A 2xx carrying an error envelope is one. */
    IsError: boolean;
    /** Engine-level sync error code the run artifact reports. */
    Code: SyncErrorCode;
    /** Engine-level severity. */
    Severity: ErrorSeverity;
    /** Whether the engine may retry. A 500 from the read door is a CLIENT error → never retryable. */
    Retryable: boolean;
    /** Short machine-ish reason naming WHY this classification was chosen. */
    Reason: string;
    /** The unrecognised field name when the door rejected the `fields` allow-list, else null. */
    UnknownField: string | null;
}

/**
 * Typed transport failure. Carries the response headers so `ExtractRetryAfterMs` can honour
 * `Retry-After` off the error the engine sees, and the classification so callers do not re-parse.
 */
export class ElevateAPIError extends Error {
    public constructor(
        message: string,
        public readonly Status: number,
        public readonly Headers: Record<string, string>,
        public readonly Classification: ElevateErrorClassification,
    ) {
        super(message);
        this.name = 'ElevateAPIError';
    }
}

/**
 * Elevate LMS (Cadmium) connector.
 *
 * Reads ride the Report API's single POST door with a JSON envelope; writes ride the base class's
 * generic per-operation CRUD slots against the Registration API. Auth is a per-client `api_key`
 * carried in the request BODY.
 */
@RegisterClass(BaseIntegrationConnector, 'ElevateConnector')
export class ElevateConnector extends BaseRESTIntegrationConnector {

    /** Resolved auth per CompanyIntegration.ID. The api_key is static and has no refresh endpoint. */
    private authCache = new Map<string, ElevateAuthContext>();
    /** Field names the door's own `response.labels` dictionary has revealed, per connection+object. */
    private discoveredFieldNames = new Map<string, Set<string>>();
    /**
     * Learned field names this connection's door has PROVEN it accepts on a read, per connection+object.
     * Only these are ever allowed to join a DATA read's `fields` allow-list — see {@link VerifyLearnedFields}.
     * Lower-cased name → the spelling the door accepted.
     */
    private verifiedFieldNames = new Map<string, Map<string, string>>();
    /** One sampled value per discovered field name, used ONLY for runtime type inference. */
    private discoveredSamples = new Map<string, Map<string, unknown>>();

    /**
     * The tenant's own resource catalog, parsed from `<siteUrl>/api/reports`, per connection.
     * `null` means we tried and the page was unusable — cached so a dead page is fetched once, not
     * once per object.
     */
    private catalogPage = new Map<string, CatalogResource[] | null>();
    /** Lower-cased field names this connection's door REJECTED — never requested again for that object. */
    private rejectedFieldNames = new Map<string, Set<string>>();
    /** Lower-cased names metadata bars from reads (write-only columns), per connection+object. See {@link ExcludedReadNames}. */
    private excludedFieldNames = new Map<string, Set<string>>();
    /**
     * Sets of optional columns (lower-cased) that made an object's report fail together, per connection+object,
     * see {@link RunReportQuery}. A set is left out of every read that would ask for all of it. Any other column,
     * such as one mapped later, is still asked for.
     */
    private skippedOptional = new Map<string, Set<string>[]>();
    /**
     * Columns that failed alone with a 500 that names nothing, per connection+object. The door may simply be
     * down, so they only count as rejected once a read without them succeeds. Forgotten at the next fetch.
     */
    private suspectFields = new Map<string, Map<string, string>>();
    /** Proven field chunkings per connection+object, so later fetches skip the doomed full request. */
    private chunkPlans = new Map<string, string[][]>();
    /** Declared resources this connection accepted a probe query for. Absence NEVER deactivates. */
    private validatedResources = new Map<string, boolean>();

    /**
     * Why the last probe for a given cache key failed, verbatim.
     *
     * `ValidateResource` deliberately does not throw — a rejection must never deactivate an object.
     * But it also swallowed the REASON, so every distinct failure (a credential that would not load,
     * a rejected key, an unroutable host) reached the operator as one sentence blaming the site URL
     * and the API key. Keeping the text lets `TestConnection` say what actually happened.
     */
    private lastProbeFailure = new Map<string, string>();
    /**
     * `product_url` returned alongside a created registration, keyed by the new registration_id — the
     * learner's link, which the generic `CRUDResult` has no slot for. Bounded (oldest evicted) so a long
     * push cannot grow it without limit.
     */
    public readonly LastCreatedProductURLs = new Map<string, string>();
    /** Warnings already emitted, so the log stays honest rather than noisy. */
    private warnedOnce = new Set<string>();

    // ── Identity (T1 three-way invariant) ─────────────────────────────────────

    /** Verbatim `MJ: Integrations.Name`. Load-bearing: T1 compares this === the metadata Name. */
    public override get IntegrationName(): string {
        return 'elevate';
    }

    // ── Capability getters (kept in lockstep with the per-operation IO columns) ──

    /** POST /api/registrations exists (productRegistration only) — `CreateAPIPath`/`CreateMethod` are populated. */
    public override get SupportsCreate(): boolean { return true; }

    /**
     * FALSE. `Configuration.WriteCapability.update` (metadata): "No update endpoint is documented for
     * any resource anywhere in the corpus." No IO carries `UpdateAPIPath`. `UpdateRecord` below fails
     * loudly rather than no-opping or degrading into a create.
     */
    public override get SupportsUpdate(): boolean { return false; }

    /**
     * TRUE only in the sense the metadata declares: `POST /registrations/cancel` is a domain-specific
     * CANCEL on one productRegistration, not a generic hard DELETE, and it is NOT reflected on the
     * read side (`Configuration.DeleteSemantics` = 'none'). Deletion RECONCILIATION therefore needs a
     * periodic key sweep — this connector never claims a delete FEED.
     */
    public override get SupportsDelete(): boolean { return true; }

    /**
     * FALSE, permanently. `Configuration.DiscoveryAuthoritativeness` records `no-describe-endpoint` at
     * BOTH object and field level with `deactivationPermitted: false`. With no describe endpoint,
     * absence at runtime proves nothing: a thin query result must never deactivate a persisted object
     * or field, which would be tenant-visible data loss.
     */
    public override get DiscoveryIsAuthoritative(): boolean {
        return false;
    }

    // ── Sync-efficiency hooks (§7/§10) ────────────────────────────────────────

    /**
     * Rate limiting provably EXISTS (Elevate Release 2025.02, verbatim: "Introduced rate limiting for
     * Report API requests") but is UNQUANTIFIED — no ceiling, window, burst or `Retry-After` format is
     * documented anywhere. The only empirical evidence is the RealityProbe's own pacing result recorded
     * in `Configuration.PaginationDefaultsNote`: a pass at ~1.1s between requests was rate-limited
     * (429s on 4 windows); the re-paced pass at ~3.4s completed 15 windows all HTTP 200. That is an
     * OBSERVATION, not a vendor commitment, so the sustained rate published here is deliberately below
     * the slower of the two (≈0.29/s) and the engine's AIMD limiter does the pacing — this connector
     * never sleeps on its own. Burst 1: the door serves one query per request, there is nothing to batch.
     */
    public override get RateLimitPolicy(): RateLimitPolicy {
        return {
            TokensPerSec: 0.29,
            Burst: 1,
            ThrottleBackoffFactor: 0.5,
            SuccessRampPerCall: 0.02,
            MinTokensPerSec: 0.05,
        };
    }

    /** One in flight. The limit exists, its numbers do not, and the door is a reporting engine. */
    public override get MaxConcurrencyHint(): number { return 1; }

    /**
     * Honours `Retry-After` (delta-seconds AND the HTTP-date form) off the typed error the transport
     * threw, so the engine's AIMD bucket backs off by the vendor's own instruction. Returns undefined
     * when the response carried no header — the metadata records `retryAfterHeaderDocumented: false`,
     * so the header's absence is expected and must not be papered over with an invented number.
     */
    public override ExtractRetryAfterMs(error: unknown): number | undefined {
        if (!(error instanceof ElevateAPIError)) return undefined;
        if (error.Status !== 429 && error.Status !== 503) return undefined;
        const raw = error.Headers['retry-after'];
        if (raw == null) return error.Status === 429 ? 1_000 : undefined;
        const seconds = Number(raw);
        if (Number.isFinite(seconds) && seconds >= 0) return Math.min(MAX_RETRY_AFTER_MS, Math.ceil(seconds * 1000));
        const when = Date.parse(String(raw));
        if (Number.isFinite(when)) return Math.min(MAX_RETRY_AFTER_MS, Math.max(0, when - Date.now()));
        return undefined;
    }

    /**
     * Strictly whatever the metadata declares. Only `Product` still carries one (`id`, probe-confirmed
     * populated 1985/1985); `User.member_id` and `AccountingCode.id` were WITHDRAWN by the RealityProbe
     * because they are not populated on every row, and a null-bearing column is not a resume cursor.
     * Never synthesised here.
     */
    public override StableOrderingKey(objectName: string): string | null {
        const integrationID = this.tryGetIntegrationID();
        if (!integrationID) return null;
        try {
            return this.GetCachedObject(integrationID, objectName).StableOrderingKey ?? null;
        } catch {
            return null;
        }
    }

    // ── Discovery (runtime, additive, NEVER deactivating) ─────────────────────

    /**
     * The declared catalog is the FLOOR, not the ceiling and not a code constant: it is seeded into the
     * engine cache from `metadata/integrations/elevate/.elevate.integration.json` and read back here via
     * the base implementation. On top of that floor this method VALIDATES each declared resource against
     * THIS connection with a minimal probe query — accepted ⇒ present.
     *
     * A probe that fails NEVER removes an object. `DiscoveryIsAuthoritative` is false and the metadata
     * records `deactivationPermitted: false`: with no describe endpoint, a rejection can mean a
     * per-tenant permission, a transient fault, or a genuinely absent resource, and those are not
     * distinguishable. The rejection is surfaced as a loud, once-per-connection warning instead.
     */
    public override async DiscoverObjects(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ExternalObjectSchema[]> {
        const declared: ExternalObjectSchema[] = [];
        const declaredWire = new Set<string>();
        for (const obj of this.getCachedObjects(companyIntegration.IntegrationID)) {
            await this.ValidateResource(companyIntegration, contextUser, obj.Name);
            declared.push({
                ID: obj.ID,
                Name: obj.Name,
                Label: obj.DisplayName ?? obj.Name,
                Description: obj.Description ?? undefined,
                SupportsIncrementalSync: obj.SupportsIncrementalSync,
                SupportsWrite: obj.SupportsWrite,
            });
            try { declaredWire.add(this.ReadRouteFor(obj).Resource.toLowerCase()); } catch { /* no wire value declared */ }
            declaredWire.add(obj.Name.toLowerCase());
        }

        // ADD whatever this site documents that the catalog does not. Purely additive: a resource the
        // page omits is left exactly as declared, because this page is evidence of PRESENCE only —
        // `DiscoveryIsAuthoritative` stays false and nothing here can deactivate.
        const page = await this.LoadCatalogPage(companyIntegration, contextUser);
        if (page) {
            for (const resource of page) {
                if (declaredWire.has(resource.Name.toLowerCase())) continue;
                declared.push({
                    Name: resource.Name,
                    Label: resource.Name,
                    Description: `Discovered from this site's Report API catalog (${resource.Fields.length} field(s)).`,
                    // The page states no watermark field and no write door, and inferring either from
                    // a field name is the kind of guess that ships a broken predicate. A discovered
                    // resource is read-only and full-sync until someone declares otherwise.
                    SupportsIncrementalSync: false,
                    SupportsWrite: false,
                });
            }
        }
        return declared;
    }

    /**
     * Two-stage, additive. Stage 1 is the declared floor from the engine cache (the base implementation).
     * Stage 2 probes THIS connection: every Report API response carries a `response.labels` dictionary
     * keying the resource's FULL retrievable field set to its display label — returned irrespective of
     * which columns the request asked for — so a site's configured custom/profile fields are reachable
     * per tenant without any describe endpoint. Discovered-only fields are appended, never substituted,
     * and a declared field is never dropped because a probe did not see it.
     */
    public override async DiscoverFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo,
    ): Promise<ExternalFieldSchema[]> {
        // A RUNTIME-DISCOVERED object has NO persisted IntegrationObject yet — the pipeline samples
        // before it persists — and the REST base's DiscoverFields opens with GetCachedObject, which
        // throws "IntegrationObject not found" for exactly those objects.
        //
        // That throw used to escape this method, and with it the engine's whole fallback: the pipeline
        // calls DiscoverFieldsViaFetch, its fetch fails on the same missing row, the engine catches and
        // falls back HERE, and this rethrew. The pipeline's own catch then persisted the object with an
        // EMPTY field list. Every object this site publishes beyond the declared few was therefore born
        // with no columns — "No fields found for this table" in the picker, and unsyncable — even though
        // the catalog fold-in below already knew all of them.
        //
        // A missing declared floor is not an error here. It means "nothing was declared", which is the
        // truth for a discovered object, and the catalog page below is then the whole surface.
        let declared: ExternalFieldSchema[] = [];
        try {
            declared = await super.DiscoverFields(companyIntegration, objectName, contextUser);
        } catch {
            /* not persisted yet → no declared floor; the catalog page supplies the fields. */
        }
        await this.LearnFieldsFromSource(companyIntegration, contextUser, objectName);

        // A declared column is claimed under BOTH names: its MJ column name (`product_title`) and the
        // dot-path wire selector the door labels it by (`product.title`). Matching on only one of them
        // would re-emit every projected column a second time under its wire name.
        const claimed = new Set<string>();
        for (const f of declared) claimed.add(f.Name.toLowerCase());
        try {
            const obj = this.GetCachedObject(companyIntegration.IntegrationID, objectName);
            for (const col of this.ReadColumnsFor(this.GetCachedFields(obj.ID))) {
                claimed.add(col.Name.toLowerCase());
                claimed.add(col.WireSelector.toLowerCase());
            }
        } catch {
            /* no cached object → the `declared` names above are all we can claim. */
        }

        const key = this.CacheKey(companyIntegration, objectName);
        const samples = this.discoveredSamples.get(key);
        // A write-only column must not come back as a readable one under its wire alias.
        for (const name of this.excludedFieldNames.get(key) ?? []) claimed.add(name);
        const extra: ExternalFieldSchema[] = [];

        // The site's own catalog page documents this resource's full field list. Fold it in FIRST:
        // it is the vendor's stated surface, whereas the streamed names below are whatever one probe
        // happened to return. Still additive — a declared field the page omits is untouched.
        const page = await this.LoadCatalogPage(companyIntegration, contextUser);
        if (page) {
            let wire = objectName;
            try { wire = this.ReadRouteFor(this.GetCachedObject(companyIntegration.IntegrationID, objectName), companyIntegration).Resource; } catch { /* discovered resources are named by their wire value */ }
            const resource = page.find(r => r.Name.toLowerCase() === wire.toLowerCase())
                ?? page.find(r => r.Name.toLowerCase() === objectName.toLowerCase());
            for (const f of resource?.Fields ?? []) {
                if (claimed.has(f.Name.toLowerCase()) || this.IsRejected(key, f.Name)) continue;
                claimed.add(f.Name.toLowerCase());
                const schema = this.SchemaForDiscoveredField(f.Name, samples?.get(f.Name));
                extra.push(f.Description ? { ...schema, Description: f.Description } : schema);
            }
        }
        for (const name of this.SortedNames(this.discoveredFieldNames.get(key))) {
            if (claimed.has(name.toLowerCase()) || this.IsRejected(key, name)) continue;
            // Labels-only names stay display metadata. `response.labels` flattens RELATED resources'
            // label groups into this resource's dictionary (categories_labels_sum5 on Product), and the
            // door rejects an entire query over one unknown selector — so a name becomes a queryable
            // column only once a streamed row has actually carried it (that is exactly what
            // discoveredSamples records; LearnLabels adds a sample only from observed row data).
            if (!samples?.has(name)) continue;
            extra.push(this.SchemaForDiscoveredField(name, samples.get(name)));
        }
        return [...declared, ...extra];
    }

    /**
     * Declared ∪ runtime-discovered, so a tenant's own columns reach the schema builder. Delegates the
     * union to the shared `mergeDeclaredWithSampledFields` helper (never-shrink by field name); the
     * connector supplies no merge logic of its own.
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<SourceSchemaInfo> {
        const info = await super.IntrospectSchema(companyIntegration, contextUser);
        await Promise.all(info.Objects.map(async (obj) => {
            try {
                const discovered = await this.DiscoverFields(companyIntegration, obj.ExternalName, contextUser);
                obj.Fields = mergeDeclaredWithSampledFields(obj.Fields, discovered);
            } catch (err) {
                this.WarnOnce(
                    `introspect:${obj.ExternalName}`,
                    `[elevate] Runtime field discovery for "${obj.ExternalName}" failed (${this.SafeMessage(err)}); ` +
                    `the DECLARED field floor still stands. Nothing was removed — absence proves nothing on a ` +
                    `source with no describe endpoint.`,
                );
            }
        }));
        return info;
    }

    // ── Connection test ───────────────────────────────────────────────────────

    /**
     * Runs the cheapest real read the door supports: a minimal single-column query against the first
     * declared resource. A 200 with the documented envelope proves the site URL, the api_key and the
     * door are all good together. The message never carries credential bytes.
     */
    public override async TestConnection(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ConnectionTestResult> {
        try {
            const objects = this.getCachedObjects(companyIntegration.IntegrationID);
            if (objects.length === 0) {
                return {
                    Success: false,
                    Message:
                        '[elevate] No ACTIVE IntegrationObjects are seeded for this integration, so there is no ' +
                        'resource to probe. Push metadata/integrations/elevate before testing the connection.',
                };
            }
            const probed = objects[0].Name;
            const accepted = await this.ValidateResource(companyIntegration, contextUser, probed);
            if (!accepted) {
                // Report the REASON, not a guess. The two named suspects were frequently both innocent:
                // the most common failure here was a credential whose site root is stored under a key
                // this connector did not read, which never reached the network at all.
                const reason = this.lastProbeFailure.get(this.CacheKey(companyIntegration, probed));
                return {
                    Success: false,
                    Message: reason
                        ? `[elevate] Could not read resource "${probed}" on this connection: ${reason}`
                        : `[elevate] The Report API door rejected a minimal query for resource "${probed}", ` +
                          'and reported no reason.',
                };
            }
            return {
                Success: true,
                Message: `[elevate] Report API reachable at the configured site; resource "${probed}" answered a ` +
                    'minimal query.',
            };
        } catch (err) {
            return { Success: false, Message: `[elevate] Connection test failed: ${this.SafeMessage(err)}` };
        }
    }

    // ── The READ path — POST envelope to ONE door, date-windowed ──────────────

    /**
     * OVERRIDDEN because Elevate's reads are a POST-with-a-JSON-envelope to a SINGLE endpoint with the
     * object chosen by a body field — the base class's generic per-operation GET-list CRUD would 404/405
     * on every object. Everything that varies per object (door path, `resource` wire value, response
     * keys, watermark field, window field) is routed FROM METADATA; nothing is a string guess in code.
     */
    public override async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        const companyIntegration = ctx.CompanyIntegration;
        // Load this site's /api/reports catalog BEFORE resolving the route. ReadRouteFor's third resource
        // source (CatalogResourceFor) reads the per-instance page cache, which was only filled later in this
        // method (RequestableSelectorsFor). The connector instance is new per run, so every config-less
        // DISCOVERED object a run started before some other object had loaded the page failed "declares no
        // Configuration.resourceWireValue" (6 objects per run on a live tenant, 2026-10-13). LoadCatalogPage is
        // memoised per connection and never throws (an unusable page is null).
        await this.LoadCatalogPage(companyIntegration, ctx.ContextUser);
        // ALWAYS-STREAM. Discovery samples an object BEFORE persisting it, so a runtime-discovered
        // object has no cached IntegrationObject on first contact — and this method used to open by
        // throwing on exactly that. The stream never ran for those objects: no statistical PK, no
        // observed widths, no data-only columns, ever. The site's own /api/reports page carries
        // everything a read needs — the wire value and the field selectors — so when the cache
        // misses, the route is synthesized from the page and the stream runs anyway. The contract
        // is explicit that discovery streams records for every table, always; a missing metadata
        // row is a persistence ordering detail and must not decide whether sampling happens.
        let obj: MJIntegrationObjectEntity;
        let iofs: MJIntegrationObjectFieldEntity[];
        let columns: ElevateReadColumn[];
        try {
            obj = this.GetCachedObject(companyIntegration.IntegrationID, ctx.ObjectName);
            iofs = this.GetCachedFields(obj.ID);
            columns = this.ReadColumnsFor(iofs);
        } catch (cacheMiss) {
            const synth = await this.SyntheticRouteFor(companyIntegration, ctx.ObjectName, ctx.ContextUser);
            if (!synth) throw cacheMiss;
            obj = synth.Object;
            iofs = [];
            columns = synth.Columns;
            // DIAG: one line, per synthetic fetch — resource + how many selectors we will actually send.
            // This is the fact every log-forensic theory kept guessing at. Remove once the empty-fetch
            // cause is fixed.
            console.log(`[elevate][synthetic] "${ctx.ObjectName}" resource=${synth.Object.Configuration} columns=${synth.Columns.length} selectors=[${synth.Columns.map(c => c.WireSelector).slice(0, 8).join(',')}]`);
        }
        this.excludedFieldNames.set(this.CacheKey(companyIntegration, obj.Name), this.ExcludedReadNames(iofs));
        const auth = await this.Authenticate(companyIntegration, ctx.ContextUser);
        const route = this.ReadRouteFor(obj, companyIntegration);
        const warnings: FetchWarning[] = [];

        // A suspicion the last fetch could not settle proves nothing about this one.
        this.suspectFields.delete(this.CacheKey(companyIntegration, obj.Name));
        const requestable = await this.RequestableSelectorsFor(companyIntegration, ctx.ContextUser, route, iofs);
        columns = this.WithSiteSpelling(companyIntegration, obj, columns, requestable);
        const watermarkColumn = this.WatermarkColumnFor(obj, columns);

        const windowField = watermarkColumn?.WireSelector ?? this.WindowFieldFor(obj);
        const plan = this.BuildWindowPlan(companyIntegration, ctx, windowField);
        // Chunk a BULK pull; keep a short delta as ONE precise `>=` query. Day-granularity windows
        // deliberately re-read the whole boundary day, which is safe but wasteful for a five-minute
        // delta — so a range that fits in a single chunk stays on the exact operator filter unless the
        // operator explicitly asked for a bounded window.
        const resuming = ctx.AfterKeyValue != null && String(ctx.AfterKeyValue).length > 0;
        const windows = plan.length > 1
            || (plan.length >= 1 && (resuming || this.HasExplicitWindowConfig(companyIntegration)))
            ? plan
            : [];
        const batchLimit = ctx.BatchSize && ctx.BatchSize > 0 ? ctx.BatchSize : Number.MAX_SAFE_INTEGER;

        // Prove any newly-learned per-tenant column BEFORE the data reads, scoped by the same filter the
        // first read will use. Nothing new to prove ⇒ no request. This is what keeps an unrecognised label
        // name off the data path entirely: Elevate's allow-list is all-or-nothing, so a speculative name in
        // a data read puts every row of the object behind a guess.
        const firstFilters = windows.length === 0
            ? this.WatermarkFilter(obj, ctx, windowField)
            : this.WindowWireFilter(windowField as string, windows[0]);
        await this.VerifyLearnedFields(auth, companyIntegration, obj, route, columns, firstFilters, warnings);

        let rows: Record<string, unknown>[] = [];
        let nextWindowStart: string | undefined;

        if (windows.length === 0) {
            // No declared date field, no lower bound to chunk from, or a delta that fits one chunk: ONE
            // query, and the completeness tripwire inside RunReportQuery is what proves it actually
            // returned everything.
            const filters = this.WatermarkFilter(obj, ctx, windowField);
            rows = await this.RunReportQuery(auth, companyIntegration, obj, route, columns, filters, warnings, ctx, requestable);
        } else {
            for (let i = 0; i < windows.length; i++) {
                if (rows.length >= batchLimit) {
                    nextWindowStart = windows[i].From;
                    break;
                }
                const windowRows = await this.RunWindow(
                    auth, companyIntegration, obj, route, columns, windowField!, windows[i], warnings, ctx, 0, requestable,
                );
                for (const row of windowRows) rows.push(row);
            }
        }

        const pkNames = this.PrimaryKeyNames(iofs);
        const records = rows.map(raw => this.WithRequestedNames(this.ToElevateRecord(
            this.WithColumnNames(this.applyTransformPreservingKeys(raw, obj, iofs), columns), ctx.ObjectName, pkNames, columns, watermarkColumn,
        ), ctx.RequestedSourceFields, requestable));
        this.AssertDistinctIdentities(companyIntegration, obj, columns, ctx, requestable, records);

        const result: FetchBatchResult = {
            Records: records,
            HasMore: nextWindowStart != null,
            Warnings: warnings.length > 0 ? warnings : undefined,
        };
        if (nextWindowStart != null) result.NextAfterKeyValue = nextWindowStart;

        // Max-SEEN watermark, and only on a batch that completed without throwing: a mid-iteration
        // failure propagates out of this method, so the watermark is never advanced over a partial read.
        const watermark = this.MaxWatermark(watermarkColumn, rows);
        if (watermark != null) result.NewWatermarkValue = watermark;
        return result;
    }

    // ── REST transport primitives ─────────────────────────────────────────────

    /**
     * Resolves the per-connection credential. Elevate's api_key is a single static per-client string
     * with no authorize/token endpoint, no scopes and no documented expiry, so there is nothing to
     * refresh and the resolved context is cached per CompanyIntegration. The credential is read through
     * the standard `MJ: Credentials` record when the connection carries one, with the connection's own
     * `Configuration` JSON as the fallback — no inline crypto anywhere.
     */
    protected override async Authenticate(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ElevateAuthContext> {
        const cached = this.authCache.get(companyIntegration.ID);
        if (cached) return cached;

        const creds = await this.LoadCredentials(companyIntegration, contextUser);
        const siteUrl = this.NormalizeSiteUrl(creds.SiteUrl);
        if (!siteUrl) {
            throw new Error(
                '[elevate] No Elevate site URL configured. Elevate is deployed PER CLIENT — there is no shared ' +
                'vendor API host — so the connection must supply "siteUrl" (the client\'s own Elevate site root) ' +
                'on its credential or Configuration JSON.',
            );
        }
        if (!/^https?:\/\//i.test(siteUrl)) {
            throw new Error(`[elevate] Configured siteUrl "${siteUrl}" is not an absolute http(s) URL.`);
        }
        const apiKey = (creds.ApiKey ?? '').trim();
        if (!apiKey) {
            throw new Error(
                '[elevate] No API key configured. Elevate carries its credential as an `api_key` field in the ' +
                'BODY of every Report/Registration API request, so no call can be made without it. Supply ' +
                '"apiKey" on the connection credential (issued out-of-band by the client\'s Project Manager).',
            );
        }

        const ctx: ElevateAuthContext = {
            SiteUrl: siteUrl,
            ApiKey: apiKey,
            IntegrationID: companyIntegration.IntegrationID,
        };
        this.authCache.set(companyIntegration.ID, ctx);
        return ctx;
    }

    /**
     * Transport headers ONLY. Elevate's credential does NOT travel in a header or a query string on any
     * of its three POST operations — `Configuration.AuthHeaderPattern` is deliberately null and
     * `AuthCredentialParamLocation` is 'body'. Reaching for the generic Bearer/Basic header path for
     * this vendor is wrong, and no credential byte is ever placed here.
     */
    protected override BuildHeaders(_auth: RESTAuthContext): Record<string, string> {
        return { 'Content-Type': 'application/json', 'Accept': 'application/json' };
    }

    /**
     * The single wire choke point. It owns four vendor-specific concerns:
     *   1. Injecting `api_key` into the request BODY (never a header, never a query param, never logged).
     *   2. Treating a VENDOR ERROR ENVELOPE as a failure even on a 2xx — the read door has been observed
     *      answering `{ error: { message } }` and the write endpoints document `{ error_messages: {...} }`
     *      with no status code shown, so a body-blind success check would sync zero rows silently.
     *   3. Honouring 429 (and 503 carrying `Retry-After`) with bounded adaptive backoff.
     *   4. NEVER retrying a 500 — this door returns 500 for CLIENT errors (wrong resource name,
     *      non-existent field), and blind-retrying burns the unquantified rate-limit budget replaying a
     *      request that can never succeed.
     */
    protected override async MakeHTTPRequest(
        auth: RESTAuthContext,
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown,
    ): Promise<RESTResponse> {
        const ctx = auth as ElevateAuthContext;
        const payload = this.WithCredential(ctx, body);

        let attempt = 0;
        for (;;) {
            const response = await this.rawRequest(url, method, headers, payload);
            const classification = this.ClassifyElevateResponse(response.Status, response.Body);
            if (!classification.IsError) return response;

            const retryable = classification.Retryable && attempt < MAX_THROTTLE_RETRIES;
            if (!retryable) {
                throw new ElevateAPIError(
                    `[elevate] HTTP ${response.Status} (${classification.Reason}) from ${this.PathOf(url)}` +
                    `${classification.UnknownField ? ` — unknown field "${classification.UnknownField}"` : ''}` +
                    `: ${this.Redact(ctx, this.VendorMessage(response.Body) ?? 'no vendor message')}`,
                    response.Status,
                    response.Headers,
                    classification,
                );
            }
            attempt++;
            const probe = new ElevateAPIError('throttled', response.Status, response.Headers, classification);
            await this.Sleep(this.ExtractRetryAfterMs(probe) ?? Math.min(MAX_RETRY_AFTER_MS, 1_000 * 2 ** attempt));
        }
    }

    /**
     * Strips the Report API envelope. The shape was OBSERVED by the RealityProbe (key names only):
     * `{ response: { labels: {...}, items: [...], count: N } }`, so the rows are the array at the
     * metadata-declared `ResponseDataKey` = `response.items`. A dotted key is walked, never split on the
     * first segment only — declaring `response.items` and reading `response` would return zero rows.
     */
    protected override NormalizeResponse(rawBody: unknown, responseDataKey: string | null): Record<string, unknown>[] {
        const target = responseDataKey ? this.ReadPath(rawBody, responseDataKey.split('.')) : rawBody;
        if (!Array.isArray(target)) return [];
        return target.filter((r): r is Record<string, unknown> => r != null && typeof r === 'object' && !Array.isArray(r));
    }

    /**
     * ALWAYS `HasMore: false`. Pagination was PROBED AND DECIDED NEGATIVE at volume: 29,003 unfiltered
     * rows equalled the sum of 15 all-HTTP-200 yearly windows, and none of limit/offset/page/per_page/
     * page_size changed the row count. There is no scheme to extract, and inventing one would silently
     * truncate. Bulk beyond the probed ceiling is bounded by DATE WINDOWS in `FetchChanges`, not pages.
     */
    protected override ExtractPaginationInfo(
        _rawBody: unknown,
        _paginationType: PaginationType,
        _currentPage: number,
        _currentOffset: number,
        _pageSize: number,
    ): PaginationState {
        return { HasMore: false };
    }

    /** The connection's OWN Elevate site root. There is no vendor host and no fallback default. */
    protected override GetBaseURL(_companyIntegration: MJCompanyIntegrationEntity, auth: RESTAuthContext): string {
        return (auth as ElevateAuthContext).SiteUrl;
    }

    /**
     * Projects each declared dot-path column onto its flat MJ column name (`product.title` lands at
     * `raw.product.title`, the IOF is named `product_title`) while PRESERVING the complete source row:
     * the spread keeps every key the door returned so the framework's custom-column capture can still
     * see a per-tenant column this build never declared.
     */
    protected override TransformRecord(
        raw: Record<string, unknown>,
        _obj: MJIntegrationObjectEntity,
        fields: MJIntegrationObjectFieldEntity[],
    ): Record<string, unknown> {
        const columns = this.ReadColumnsFor(fields).filter(c => c.ResponsePath.length > 1);
        if (columns.length === 0) return raw;
        const projected: Record<string, unknown> = { ...raw };
        for (const col of columns) {
            if (col.Name in projected) continue;
            const value = this.ReadPath(raw, col.ResponsePath);
            if (value !== undefined) projected[col.Name] = value;
        }
        return projected;
    }

    // ── Write surface (generic slots, one idiosyncratic verb) ─────────────────

    // `CreateRecord` is DELIBERATELY NOT overridden. It stays on the base class's generic
    // per-operation path, which reads `CreateAPIPath` (`/api/registrations`), `CreateMethod` (`POST`),
    // `CreateBodyShape` (`flat`) and `CreateIDLocation` (`body.registration_id`) straight off the
    // IntegrationObject row. The vendor treats the call as an UPSERT keyed on `remote_user_id` (the SSO
    // identity), so a repeat for the same learner/product does not mint a duplicate person. The only
    // vendor-specific part — reading `registration_id` (and `product_url`) out of a DOTTED body
    // location — rides the `ExtractIDFromResponse` hook below, not a re-implemented CreateRecord.

    /**
     * Reads the created record's id from a DOTTED body location. The base helper understands only
     * `body` / `header`; Elevate declares `body.registration_id`, and `registration_id` is the ONLY
     * handle the Cancellation API accepts, so losing it here would make every cancel impossible.
     * `product_url` from the same body is stashed on {@link LastCreatedProductURLs}.
     */
    protected override ExtractIDFromResponse(response: RESTResponse, idLocation: string | null): string | undefined {
        if (idLocation && idLocation.startsWith('body.')) {
            const value = this.ReadPath(response.Body, idLocation.slice('body.'.length).split('.'));
            const id = value == null ? undefined : String(value);
            if (id != null) {
                const productURL = this.ReadPath(response.Body, ['product_url']);
                if (typeof productURL === 'string' && productURL.length > 0) {
                    if (this.LastCreatedProductURLs.size >= MAX_TRACKED_PRODUCT_URLS) {
                        const oldest = this.LastCreatedProductURLs.keys().next();
                        if (!oldest.done) this.LastCreatedProductURLs.delete(oldest.value);
                    }
                    this.LastCreatedProductURLs.set(id, productURL);
                }
            }
            return id;
        }
        return super.ExtractIDFromResponse(response, idLocation);
    }

    /** Reads the vendor's message out of either observed envelope: `{error:{message}}` / `{error_messages:{}}`. */
    protected override ExtractErrorMessage(response: RESTResponse): string | undefined {
        return this.VendorMessage(response.Body) ?? super.ExtractErrorMessage(response);
    }

    /**
     * ALWAYS fails, explicitly. No update endpoint is documented for ANY Elevate resource, so there is
     * nothing to call: no IO carries `UpdateAPIPath`. This method exists so the failure is a classified,
     * visible NOT-SUPPORTED rather than a silent no-op — and it must never degrade into a create, which
     * would mint a second registration for the same learner.
     */
    public override async UpdateRecord(ctx: UpdateRecordContext): Promise<CRUDResult> {
        const message =
            `[elevate] UPDATE_NOT_SUPPORTED (CONFIGURATION_ERROR): the Elevate API exposes no update ` +
            `endpoint for "${ctx.ObjectName}" (or for any other resource) — only registration create and ` +
            `registration cancel exist. Refusing to fall back to a create, which would mint a duplicate ` +
            `registration. External ID "${ctx.ExternalID}" was left untouched.`;
        return { Success: false, StatusCode: 501, ErrorMessage: message };
    }

    /**
     * OVERRIDDEN for one reason: the id location. Elevate's cancel is a POST whose `registration_id`
     * travels in the BODY (`DeleteIDLocation` = `body.registration_id`), and the base class's generic
     * delete sends NO body at all for a non-path id location — the call would arrive without the id and
     * cancel nothing. Everything else is still read from metadata: the verb comes from `DeleteMethod`
     * (POST, never assumed DELETE) and the path is used EXACTLY as declared — `/registrations/cancel`
     * genuinely has no `/api/` prefix, and "fixing" it would 404.
     */
    public override async DeleteRecord(ctx: DeleteRecordContext): Promise<CRUDResult> {
        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const obj = this.GetCachedObject(companyIntegration.IntegrationID, ctx.ObjectName);
        if (!obj.DeleteAPIPath || !obj.DeleteMethod) {
            return {
                Success: false,
                StatusCode: 501,
                ErrorMessage:
                    `[elevate] DELETE_NOT_SUPPORTED (CONFIGURATION_ERROR): "${ctx.ObjectName}" declares no ` +
                    `DeleteAPIPath/DeleteMethod. Elevate's only delete-shaped operation is the registration cancel.`,
            };
        }
        const idLocation = obj.DeleteIDLocation ?? 'body';
        if (!idLocation.startsWith('body')) {
            return {
                Success: false,
                StatusCode: 501,
                ErrorMessage:
                    `[elevate] DELETE_NOT_SUPPORTED (CONFIGURATION_ERROR): DeleteIDLocation "${idLocation}" is not a ` +
                    `body location; Elevate's cancel carries its id in the request body.`,
            };
        }
        if (!idLocation.includes('.')) {
            return {
                Success: false,
                StatusCode: 501,
                ErrorMessage:
                    `[elevate] DELETE_NOT_SUPPORTED (CONFIGURATION_ERROR): DeleteIDLocation is "${idLocation}" but does ` +
                    `not NAME the body key the cancel endpoint expects (metadata declares "body.registration_id"). ` +
                    `Refusing to guess a field name — a POST with the wrong key cancels nothing and still returns 200.`,
            };
        }
        const idKey = idLocation.slice(idLocation.indexOf('.') + 1);

        const auth = await this.Authenticate(companyIntegration, contextUser);
        const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), obj.DeleteAPIPath);
        const body: Record<string, unknown> = {};
        body[idKey] = ctx.ExternalID;

        const response = await this.MakeHTTPRequest(auth, url, obj.DeleteMethod, this.BuildHeaders(auth), body);
        if (response.Status >= 200 && response.Status < 300) {
            return { Success: true, StatusCode: response.Status, ExternalID: ctx.ExternalID };
        }
        return {
            Success: false,
            StatusCode: response.Status,
            ErrorMessage: this.ExtractErrorMessage(response) ?? `HTTP ${response.Status} on cancel`,
        };
    }

    // ── Error classification ──────────────────────────────────────────────────

    /**
     * Classifies from the observed error ENVELOPE, not the status alone. Two shapes exist and they are
     * NOT shared between surfaces (`Configuration.ErrorResponseShape.surfaceSplit`): the read door
     * answers `{ error: { message } }` (observed at HTTP 500) and the write endpoints document
     * `{ error_messages: { field: message } }` with NO status code ever shown. A 2xx carrying either is
     * a FAILURE — treating it as a successful empty read is exactly how a sync reports zero rows and
     * green at the same time.
     */
    public ClassifyElevateResponse(status: number, body: unknown): ElevateErrorClassification {
        const vendorMessage = this.VendorMessage(body);
        const unknownField = this.UnknownFieldFrom(vendorMessage);

        if (status === 429) {
            return { IsError: true, Code: 'RATE_LIMIT_EXCEEDED', Severity: 'Warning', Retryable: true, Reason: 'throttled', UnknownField: null };
        }
        if (status === 503) {
            return { IsError: true, Code: 'NETWORK_TIMEOUT', Severity: 'Warning', Retryable: true, Reason: 'service-unavailable', UnknownField: null };
        }
        if (unknownField != null) {
            return {
                IsError: true, Code: 'CONFIGURATION_ERROR', Severity: 'Critical', Retryable: false,
                Reason: 'unknown-field-in-allow-list', UnknownField: unknownField,
            };
        }
        if (vendorMessage != null && /wrong resource name/i.test(vendorMessage)) {
            return {
                IsError: true, Code: 'CONFIGURATION_ERROR', Severity: 'Critical', Retryable: false,
                Reason: 'unknown-resource', UnknownField: null,
            };
        }
        if (vendorMessage != null) {
            // A vendor error envelope on ANY status, 2xx included. NEVER retryable: this door answers
            // HTTP 500 for client-side mistakes, so a retry can only burn the rate-limit budget.
            const classified = ClassifyError(new Error(vendorMessage));
            return {
                IsError: true,
                Code: classified.Code === 'UNKNOWN_ERROR' ? 'CONNECTOR_ERROR' : classified.Code,
                Severity: classified.Severity, Retryable: false,
                Reason: status >= 200 && status < 300 ? 'vendor-error-in-2xx' : 'vendor-error-envelope',
                UnknownField: null,
            };
        }
        if (status < 200 || status >= 300) {
            return {
                IsError: true, Code: status === 401 || status === 403 ? 'CONFIGURATION_ERROR' : 'CONNECTOR_ERROR',
                Severity: 'Critical', Retryable: false, Reason: `http-${status}`, UnknownField: null,
            };
        }
        return { IsError: false, Code: 'UNKNOWN_ERROR', Severity: 'Info', Retryable: false, Reason: 'ok', UnknownField: null };
    }

    // ── Transport seam (test subclasses override THIS, not MakeHTTPRequest) ───

    /** The raw HTTP call. Isolated so a mocked subclass can capture the wire without losing the behaviour above. */
    protected async rawRequest(
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown,
    ): Promise<RESTResponse> {
        const response = await fetch(url, {
            method,
            headers,
            body: body !== undefined ? JSON.stringify(body) : undefined,
            redirect: 'manual',
        });
        const respHeaders: Record<string, string> = {};
        response.headers.forEach((v, k) => { respHeaders[k.toLowerCase()] = v; });
        const text = await response.text();
        let parsed: unknown = null;
        if (text.length > 0) {
            try { parsed = JSON.parse(text); } catch { parsed = text; }
        }
        return { Status: response.status, Body: parsed, Headers: respHeaders };
    }

    // ── Metadata accessors (seams; test subclasses override these) ────────────

    /** All ACTIVE IntegrationObjects for this integration; `[]` when the engine cache is unavailable. */
    protected getCachedObjects(integrationID: string): MJIntegrationObjectEntity[] {
        try {
            return IntegrationEngineBase.Instance.GetActiveIntegrationObjects(integrationID);
        } catch {
            return [];
        }
    }

    /** The IntegrationID for this integration, or null when the engine cache is unavailable. */
    protected tryGetIntegrationID(): string | null {
        try {
            return IntegrationEngineBase.Instance.GetIntegrationByName(this.IntegrationName)?.ID ?? null;
        } catch {
            return null;
        }
    }

    // ── Read-path internals ───────────────────────────────────────────────────

    /**
     * Runs ONE report query and returns its rows. Two safety behaviours ride here because both are
     * per-query facts, not per-object ones:
     *   • THE COMPLETENESS TRIPWIRE — `response.count` is the door's own total for the query; when it
     *     exceeds `response.items.length` the read was silently truncated, which is the only protection
     *     that survives above the 29,003 rows the probe actually measured.
     *   • THE ALLOW-LIST REPAIR — a SAFETY NET for DECLARED columns (a wrong `wireSelector` in metadata)
     *     and mapped catalog columns: the door rejects the WHOLE query for one unrecognised column and
     *     names the offender, so that name is dropped, remembered and the query retried. Runtime-discovered
     *     names never rely on it — they are proven out of band by {@link VerifyLearnedFields} before they
     *     may enter a data read — and the repair refuses to act when the named column was not in the
     *     request it just sent, because dropping it changes nothing and the retry would replay an
     *     identical, already-failed call.
     *
     * The repair covers every request a read can make: the full report, a replayed chunk plan and a fresh
     * chunked salvage. {@link SelectionFor} re-checks the reduced list each time, so a repair can never
     * continue without the key or the watermark.
     */
    private async RunReportQuery(
        auth: ElevateAuthContext,
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        route: ElevateReadRoute,
        columns: ElevateReadColumn[],
        filters: Record<string, unknown> | null,
        warnings: FetchWarning[],
        ctx?: FetchContext,
        requestable?: Map<string, string>,
    ): Promise<Record<string, unknown>[]> {
        const key = this.CacheKey(companyIntegration, obj.Name);
        const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), route.Door);
        const headers = this.BuildHeaders(auth);

        let retried500 = false;
        let isolated = false;
        let leaveOut = new Set<string>();
        let skipped: string[] = [];
        const mapped = new Set((ctx?.RequestedSourceFields ?? []).map(name => name.trim().toLowerCase()));
        let fullSelectors: string[] | null = null;
        let repairs = 0;

        const query = async (selectors: string[]): Promise<Record<string, unknown>[]> => {
            const body = this.BuildEnvelope(companyIntegration, route.Resource, selectors, filters);
            const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);
            const rows = this.NormalizeResponse(response.Body, route.DataKey);
            // DIAG: the fact. resource, selector count, filters shape, rows the door returned.
            console.log(`[elevate][query] "${obj.Name}" resource=${route.Resource} selectors=${selectors.length} filters=${filters ? JSON.stringify(filters).slice(0,120) : 'none'} -> rows=${rows.length}`);
            this.LearnLabels(key, response.Body, route, rows);
            this.CheckCompleteness(obj, response.Body, route, rows.length, filters, warnings);
            return rows;
        };

        /**
         * Accepts rows, and remembers the columns they were read without: that the read works without them shows
         * the door is up and they are at fault. Because an outage can also end between two requests, the full
         * request first gets one more chance. Leaving out a good column would clear it in every record, and
         * change the ExternalID of records that are identified by a hash of their columns.
         *
         * That request proves nothing about one of several suspects, because one bad column fails it for all, nor
         * about a learned column, which no data read may carry before it is proven. Those are each asked for alone
         * once more, now that the door has answered. Returns null when some of them answer too: the caller reads
         * again, with those.
         */
        const accept = async (rows: Record<string, unknown>[]): Promise<Record<string, unknown>[] | null> => {
            let suspects = [...(this.suspectFields.get(key)?.values() ?? [])];
            const full = fullSelectors?.filter(s => !this.IsRejected(key, s)) ?? [];
            const inFull = new Set(full.map(s => s.toLowerCase()));
            let explained = false; // the full request failed over a column it named, which clears the suspects
            if ([...suspects, ...skipped].some(s => inFull.has(s.toLowerCase()))) {
                const complete = await query(full).catch(err => {
                    if (!this.IsColumnFailure(err)) throw err;
                    explained = err.Classification.UnknownField != null;
                    return null;
                });
                if (complete != null) {
                    rows = complete;
                    skipped = [];
                    leaveOut = new Set();
                    suspects = suspects.filter(s => !inFull.has(s.toLowerCase()));
                }
            }
            this.suspectFields.delete(key);
            let failedAgain = suspects;
            if (suspects.length > 1 || explained || suspects.some(s => !inFull.has(s.toLowerCase()))) {
                try {
                    for (const name of suspects) await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, [name], warnings);
                } catch (err) {
                    // An outage. Without a column nobody mapped or saved the rows are complete, so they still count.
                    if (suspects.some(s => inFull.has(s.toLowerCase()) || mapped.has(s.toLowerCase()))) throw err;
                    this.suspectFields.delete(key);
                    return rows;
                }
                failedAgain = suspects.filter(name => this.IsSuspect(key, name));
                this.suspectFields.delete(key);
            }
            for (const name of failedAgain) this.RejectSuspect(key, obj, name, warnings);
            if (suspects.some(name => !this.IsRejected(key, name))) return null;
            if (skipped.length > 0) {
                this.skippedOptional.set(key, [...(this.skippedOptional.get(key) ?? []), new Set(skipped.map(s => s.toLowerCase()))]);
                warnings.push({
                    Code: 'ADDED_FIELDS_SKIPPED',
                    Message: `"${obj.Name}" could only be read without the mapped or discovered column(s) ${skipped.join(', ')}: with them the door failed the whole report without naming a column. They are left out for the rest of this run.`,
                    Data: { objectName: obj.Name, fields: skipped },
                });
            }
            return rows;
        };

        for (;;) {
            const selection = this.CurrentSelection(companyIntegration, obj, columns, ctx, requestable, leaveOut);
            const selectors = selection.Selectors;
            const salvage = (plan?: string[][]): Promise<Record<string, unknown>[] | null> =>
                this.ChunkedReportSalvage(auth, companyIntegration, obj, route, filters, warnings, selection, plan);
            let failure: ElevateAPIError;
            try {
                // A connection that already proved this object only answers in field chunks goes straight to
                // the proven chunking — replaying the doomed full request would just spend the door's time
                // twice. A stale plan (selector drift, a chunk dying again) falls through to the normal path.
                const plan = this.chunkPlans.get(key);
                if (plan) {
                    const replayed = await salvage(plan);
                    if (replayed != null) {
                        const accepted = await accept(replayed);
                        if (accepted) return accepted;
                        continue;
                    }
                    this.chunkPlans.delete(key);
                }
                const accepted = await accept(await query(selectors));
                if (accepted) return accepted;
                continue;
            } catch (err) {
                // Anything that is not this door's own answer (a transport failure, an abort) is not repairable.
                if (!(err instanceof ElevateAPIError)) throw err;
                failure = err;
            }

            if (failure.Classification.UnknownField == null) {
                // Only the UNEXPLAINED 500 is worth another request: a classified rejection (unknown resource)
                // is deterministic and replaying it is pure waste.
                if (failure.Classification.Reason !== 'http-500') throw failure;
                if (!retried500) {
                    // The same query has answered 71k rows one day and 500 the next. ONE bounded retry absorbs
                    // that flake; a repeat is a real fault.
                    retried500 = true;
                    await new Promise((res) => setTimeout(res, 2500));
                    continue;
                }
                fullSelectors ??= selectors;
                // A mapped column the catalog page lists, or a saved Discovered one, that the door cannot serve also
                // fails like this. Ask for the unproven ones apart from the data, and read on without those it refuses.
                if (!isolated && selection.Unproven.length > 0) {
                    isolated = true;
                    // Isolating one column among many takes many requests, so first make sure there is something to
                    // find: a door that fails without the optional columns too is down, or the report too heavy.
                    const baseline = selectors.filter(s => !selection.Optional.includes(s));
                    if (selection.KeyColumns.length === 0 && selection.Unproven.length > 1 && !selection.Unproven.some(name => baseline.includes(name))) {
                        try {
                            await query(baseline);
                        } catch (err) {
                            if (!(err instanceof ElevateAPIError) || err.Classification.UnknownField == null) throw err;
                        }
                    }
                    await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, selection.Unproven, warnings);
                    if (selection.Unproven.some(name => this.IsRejected(key, name) || this.IsSuspect(key, name))) continue;
                }
                // Otherwise the report is too heavy: on some sites its cost is additive per column and anything
                // slow is killed mid-generation, so the full allow-list can be unfetchable while every subset
                // answers. Fetch it in PK-joined chunks. An object with no readable key cannot be joined, so
                // there the optional columns go first.
                const extras = selection.Optional.length > 0;
                let named: ElevateAPIError | null = null;
                if (!extras || selection.KeyColumns.length > 0) {
                    try {
                        const salvaged = await salvage();
                        if (salvaged != null) {
                            const accepted = await accept(salvaged);
                            if (accepted) return accepted;
                            continue;
                        }
                    } catch (err) {
                        if (!(err instanceof ElevateAPIError) || err.Classification.UnknownField == null) throw err;
                        named = err;
                    }
                }
                if (named == null) {
                    if (!extras) throw failure;
                    // The saved columns go last: on an object without a key they are part of every record's identity.
                    const unsaved = selection.KeyColumns.length > 0 ? [] : selection.Optional.filter(s => !selection.Saved.includes(s));
                    skipped = [...skipped, ...(unsaved.length > 0 ? unsaved : selection.Optional)];
                    leaveOut = new Set([...skipped.map(s => s.toLowerCase()), ...leaveOut]);
                    continue;
                }
                failure = named;
            }

            const rejected = failure.Classification.UnknownField as string;
            if (repairs++ >= MAX_SELECTOR_REPAIRS) throw failure;
            if (!selectors.some(s => s.toLowerCase() === rejected.toLowerCase())) {
                // Dropping the name changes no byte of the envelope, so retrying can only replay an identical,
                // already-failed request against a rate-limited door until the repair budget runs out.
                throw this.RejectionOfUnsentColumn(failure, selectors, obj);
            }
            this.RememberRejected(key, rejected);
            this.DropFromChunkPlan(key, rejected);
            this.WarnOnce(
                `rejected-field:${key}:${rejected}`,
                `[elevate] The door rejected column "${rejected}" on "${obj.Name}" and Elevate's \`fields\` ` +
                'allow-list is ALL-OR-NOTHING, so the whole query failed. Dropping that column for this ' +
                'connection and retrying. If it is a DECLARED column, the metadata wire selector is wrong.',
            );
            warnings.push({
                Code: 'FIELD_REJECTED',
                Message: `Elevate rejected column "${rejected}" on "${obj.Name}"; it was dropped from the read selector.`,
                Data: { objectName: obj.Name, field: rejected },
            });
        }
    }

    /**
     * The error for a rejection that names a column the failing request did NOT ask for. No repair can act on it,
     * and the column must not be remembered as rejected, so the classification names no field. It says which
     * request was sent, because the fault is in the routing rather than in the columns.
     */
    private RejectionOfUnsentColumn(failure: ElevateAPIError, sent: string[], obj: MJIntegrationObjectEntity): ElevateAPIError {
        const rejected = failure.Classification.UnknownField;
        return new ElevateAPIError(
            `${failure.message} — but "${rejected}" was NOT in this request's \`fields\` allow-list ` +
            `(sent: ${sent.slice(0, 12).join(', ')}${sent.length > 12 ? ', …' : ''}), so the ` +
            'all-or-nothing repair cannot act on it. The rejection does not describe the request ' +
            `that was sent for "${obj.Name}" — check the door/resource routing, not the selector.`,
            failure.Status,
            failure.Headers,
            { ...failure.Classification, Reason: 'rejection-of-unsent-column', UnknownField: null },
        );
    }

    /** Whether the door blames the request's columns: it named one, or failed with the 500 it gives for one it cannot serve. */
    private IsColumnFailure(err: unknown): err is ElevateAPIError {
        if (!(err instanceof ElevateAPIError) || err.Classification.Reason === 'unknown-resource') return false;
        if (err.Classification.UnknownField != null) return ![401, 403, 429, 503].includes(err.Status);
        return err.Status === 500 && err.Classification.Reason !== 'rejection-of-unsent-column';
    }

    /** Whether a failure says that nothing can be read right now: no answer, no access, a throttle or a gateway error. */
    private IsOutage(err: unknown): boolean {
        return !(err instanceof ElevateAPIError) || [401, 403, 429].includes(err.Status) || err.Status > 500;
    }

    /** Rebuilds a remembered chunk plan without a column the door just rejected, or forgets it when nothing is left. */
    private DropFromChunkPlan(key: string, field: string): void {
        const plan = this.chunkPlans.get(key);
        if (!plan) return;
        const reduced = plan
            .map(chunk => chunk.filter(s => s.toLowerCase() !== field.toLowerCase()))
            .filter(chunk => chunk.length > 0);
        if (reduced.length > 0) this.chunkPlans.set(key, reduced);
        else this.chunkPlans.delete(key);
    }

    /**
     * FIELD-CHUNKED SALVAGE for an UNNAMED 500 — the door failing the report itself rather than naming
     * a bad column. On some sites report generation cost is additive per column and a front proxy (or
     * the app itself) kills any report that runs too long, so the full allow-list can be unfetchable
     * while every subset of it answers fine. This extends the selector war of attrition from "bad name"
     * to "too heavy": split the selectors, fetch the pieces, join the rows back by primary key.
     *
     *   • every chunk carries ALL PK selectors — the join key. A keyless object cannot be chunk-joined
     *     (row order across separate reports is not a contract), so salvage refuses, says why, and the
     *     original error propagates;
     *   • a chunk that still dies is split again, down to a single column; a column whose report dies
     *     twice even alone is left out of THIS read with a loud warning and the REST of the object
     *     still lands — the whole object minus one column beats no object at all. That needs a request that
     *     succeeds AFTER it died, because in an outage every column dies alone. An unnamed 500 proves nothing
     *     about the next read, so the column stays in the remembered chunks and is asked for again. The
     *     watermark is the exception: it is never left out, the read fails instead;
     *   • a chunk the door refuses by NAMING a column throws, and {@link RunReportQuery} repairs it;
     *   • the proven chunking is remembered per connection+object, so the next fetch goes straight to
     *     the working chunks instead of dying on the full request first.
     *
     * Returns the joined rows, or null when salvage cannot apply (keyless object, nothing to split, or
     * a remembered plan that no longer covers the selector set) — the caller then propagates the error
     * or falls back to the ordinary path.
     */
    private async ChunkedReportSalvage(
        auth: ElevateAuthContext,
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        route: ElevateReadRoute,
        filters: Record<string, unknown> | null,
        warnings: FetchWarning[],
        selection: ElevateSelection,
        rememberedPlan?: string[][],
    ): Promise<Record<string, unknown>[] | null> {
        const key = this.CacheKey(companyIntegration, obj.Name);
        const selectors = selection.Selectors;
        const pkCols = selection.KeyColumns;
        const pkSelectors = pkCols.map(c => c.WireSelector).filter(s => selectors.includes(s));
        if (pkCols.length === 0 || pkSelectors.length !== pkCols.length) {
            this.WarnOnce(
                `chunk-keyless:${key}`,
                `[elevate] "${obj.Name}" died on an unexplained 500 and cannot be fetched in field chunks: ` +
                'its primary key selectors are missing from the read, so chunk rows cannot be joined (row ' +
                'order across separate reports is not a contract). Declare a primary key for the object to ' +
                'enable chunked salvage.',
            );
            warnings.push({
                Code: 'CHUNKED_FETCH_UNAVAILABLE',
                Message: `"${obj.Name}" cannot be chunk-fetched: no primary key selectors to join chunk rows on.`,
                Data: { objectName: obj.Name },
            });
            return null;
        }

        const rest = selectors.filter(s => !pkSelectors.includes(s));
        if (rest.length === 0) return null;
        if (rest.length < 2 && !rememberedPlan) return null;

        // A remembered plan replays proven chunks; a fresh salvage starts from one halving. A plan that
        // no longer covers the current selector set is stale — refuse so the caller re-learns.
        let seedChunks: string[][];
        if (rememberedPlan) {
            const covered = new Set(rememberedPlan.flat());
            if (rest.some(s => !covered.has(s))) return null;
            seedChunks = rememberedPlan
                .map(chunk => chunk.filter(s => rest.includes(s)))
                .filter(chunk => chunk.length > 0);
            if (seedChunks.length === 0) return null;
        } else {
            const mid = Math.ceil(rest.length / 2);
            seedChunks = [rest.slice(0, mid), rest.slice(mid)];
        }

        const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), route.Door);
        const headers = this.BuildHeaders(auth);
        let requestsSpent = 0;

        const fetchChunk = async (cols: string[]): Promise<Record<string, unknown>[] | null> => {
            if (requestsSpent >= MAX_CHUNK_REQUESTS) {
                throw new Error(
                    `[elevate] Chunked salvage for "${obj.Name}" spent ${MAX_CHUNK_REQUESTS} requests ` +
                    'without converging on a fetchable chunking.',
                );
            }
            requestsSpent++;
            const sent = [...pkSelectors, ...cols];
            const body = this.BuildEnvelope(companyIntegration, route.Resource, sent, filters);
            try {
                const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);
                const rows = this.NormalizeResponse(response.Body, route.DataKey);
                console.log(`[elevate][chunk] "${obj.Name}" resource=${route.Resource} chunk=${cols.length}+${pkSelectors.length}pk filters=${filters ? JSON.stringify(filters).slice(0, 120) : 'none'} -> rows=${rows.length}`);
                this.LearnLabels(key, response.Body, route, rows);
                this.CheckCompleteness(obj, response.Body, route, rows.length, filters, warnings);
                return rows;
            } catch (err) {
                if (!(err instanceof ElevateAPIError)) throw err;
                const named = err.Classification.UnknownField;
                if (named != null && !sent.some(s => s.toLowerCase() === named.toLowerCase())) throw this.RejectionOfUnsentColumn(err, sent, obj);
                if (err.Classification.Reason !== 'http-500' || named != null) throw err;
                // DIAG failure twin: a chunk that dies must be as visible as one that answers.
                console.warn(`[elevate][chunk] "${obj.Name}" resource=${route.Resource} chunk=${cols.length}+${pkSelectors.length}pk -> ${this.SafeMessage(err)}`);
                return null;
            }
        };

        const fetched: Array<{ cols: string[]; rows: Record<string, unknown>[] }> = [];
        const pending: string[][] = [...seedChunks];
        const retried = new Set<string>();
        const died: string[] = [];
        let answeredSince = false;
        while (pending.length > 0) {
            // Every column died alone and no request answered: the door is down, so a second try tells nothing.
            if (fetched.length === 0 && pending.every(chunk => chunk.length === 1 && retried.has(chunk[0]))) return null;
            const cols = pending.shift() as string[];
            const rows = await fetchChunk(cols);
            if (rows != null) {
                fetched.push({ cols, rows });
                answeredSince = true;
                continue;
            }
            if (cols.length === 1 && !retried.has(cols[0])) {
                retried.add(cols[0]);
                pending.push(cols); // once more, after the other chunks
                continue;
            }
            if (cols.length === 1) {
                if (selection.Required.includes(cols[0])) {
                    throw new Error(
                        `[elevate] Column "${cols[0]}" on "${obj.Name}" makes the door's report die even when requested ` +
                        'alone, and it is the watermark, so reading on without it would stop incremental sync silently.',
                    );
                }
                died.push(cols[0]);
                answeredSince = false;
                continue;
            }
            const mid = Math.ceil(cols.length / 2);
            pending.unshift(cols.slice(0, mid), cols.slice(mid));
        }
        if (fetched.length === 0) return null;
        // The key alone is the cheapest request that shows whether the door still answers.
        if (died.length > 0 && !answeredSince && await fetchChunk([]) == null) return null;
        for (const col of died) {
            this.WarnOnce(
                `chunk-left-out:${key}:${col}`,
                `[elevate] Column "${col}" on "${obj.Name}" makes the door's report die even when ` +
                'requested alone (unexplained 500), so this read goes on without it. The next read asks for it again.',
            );
            warnings.push({
                Code: 'FIELD_UNFETCHABLE_AT_VOLUME',
                Message: `Column "${col}" on "${obj.Name}" makes the door's report die even when requested alone; the object was read without it this time.`,
                Data: { objectName: obj.Name, field: col },
            });
        }

        // Join chunk rows by PK tuple. The first chunk seeds; later chunks merge field-by-field. A row
        // whose PK cannot be read joins nothing: kept from the seed chunk (it is still a real record),
        // dropped from later chunks (there is nothing safe to attach it to) — both counted and warned.
        const joinCols = pkCols.filter(c => pkSelectors.includes(c.WireSelector));
        const keyOf = (row: Record<string, unknown>): string | null => {
            const parts = joinCols.map(c => this.ReadPath(row, c.ResponsePath));
            if (parts.some(v => v == null || v === '')) return null;
            return parts.map(v => String(v)).join(' ');
        };
        const joined = new Map<string, Record<string, unknown>>();
        const seedless: Record<string, unknown>[] = [];
        let dropped = 0;
        fetched.forEach(({ rows }, index) => {
            for (const row of rows) {
                const rowKey = keyOf(row);
                if (rowKey == null) {
                    if (index === 0) seedless.push(row);
                    else dropped++;
                    continue;
                }
                const existing = joined.get(rowKey);
                joined.set(rowKey, existing ? this.MergeRows(existing, row) : row);
            }
        });
        const perChunkRows = fetched.map(f => f.rows.length);
        if (dropped > 0 || seedless.length > 0 || new Set(perChunkRows).size > 1) {
            warnings.push({
                Code: 'CHUNK_JOIN_ANOMALIES',
                Message: `Chunked fetch of "${obj.Name}" joined uneven pieces (rows changing between chunk requests, or rows with unreadable keys); the next full sync converges them.`,
                Data: { objectName: obj.Name, perChunkRows, rowsWithoutKey: seedless.length, droppedFromLaterChunks: dropped },
            });
        }

        this.chunkPlans.set(key, [...fetched.map(f => f.cols), ...died.map(col => [col])]);
        warnings.push({
            Code: 'CHUNKED_FETCH_ENGAGED',
            Message: `"${obj.Name}" could not be fetched in one report (unexplained 500) and was fetched in ${fetched.length} field chunks joined on [${pkSelectors.join(', ')}].`,
            Data: { objectName: obj.Name, chunks: fetched.length, requestsSpent, rows: joined.size + seedless.length },
        });
        console.log(`[elevate][chunked] "${obj.Name}" resource=${route.Resource} chunks=${fetched.length} requests=${requestsSpent} -> rows=${joined.size + seedless.length}`);
        return [...joined.values(), ...seedless];
    }

    /**
     * Two parts of the same row, joined into a new object. Chunks can each hold some of the columns of one nested
     * object (`user.firstname` in one, `user.lastname` in the other), so nested objects are joined the same way.
     * Lists and plain values are taken whole, the later part winning, except that an empty value never replaces
     * one the other part carries.
     */
    private MergeRows(first: Record<string, unknown>, second: Record<string, unknown>): Record<string, unknown> {
        const out = { ...first };
        for (const [name, value] of Object.entries(second)) {
            if (value == null && out[name] != null) continue;
            const a = this.PlainObject(out[name]);
            const b = this.PlainObject(value);
            out[name] = a && b ? this.MergeRows(a, b) : value;
        }
        return out;
    }

    /** The value when it is a nested JSON object, not a list, a date or a plain value. */
    private PlainObject(value: unknown): Record<string, unknown> | null {
        return Object.prototype.toString.call(value) === '[object Object]' ? value as Record<string, unknown> : null;
    }

    /**
     * Runs one date window, halving it when the door reports truncation. That is the ADAPTIVE sizing the
     * probe's evidence calls for: it does not assume a chunk size is small enough, it verifies each chunk
     * against the door's own count and splits until every chunk is provably complete.
     */
    private async RunWindow(
        auth: ElevateAuthContext,
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        route: ElevateReadRoute,
        columns: ElevateReadColumn[],
        windowField: string,
        window: ElevateWindow,
        warnings: FetchWarning[],
        ctx: FetchContext,
        depth: number,
        requestable?: Map<string, string>,
    ): Promise<Record<string, unknown>[]> {
        const before = warnings.length;
        const filters = this.WindowWireFilter(windowField, window);
        const rows = await this.RunReportQuery(auth, companyIntegration, obj, route, columns, filters, warnings, ctx, requestable);

        const truncated = warnings.slice(before).some(w => w.Code === 'INCOMPLETE_READ');
        if (!truncated || depth >= MAX_WINDOW_SPLIT_DEPTH) return rows;

        const halves = this.SplitWindow(window);
        if (halves == null) return rows;   // one-day window: nothing left to split — the warning stands.

        // The halves supersede what the parent says about completeness and about columns it could not fetch: they
        // report both again. A rejected column is remembered, so they never report that one.
        const superseded = ['INCOMPLETE_READ', 'FIELD_UNFETCHABLE_AT_VOLUME'];
        const kept = warnings.splice(before).filter(w => !superseded.includes(w.Code));
        for (const warning of kept) warnings.push(warning);
        const out: Record<string, unknown>[] = [];
        for (const half of halves) {
            const halfRows = await this.RunWindow(
                auth, companyIntegration, obj, route, columns, windowField, half, warnings, ctx, depth + 1, requestable,
            );
            for (const row of halfRows) out.push(row);
        }
        return out;
    }

    /**
     * Builds the request envelope. Key order is deliberate and stable — `resource` sits next to
     * `format` so a captured request is self-describing. `api_key` is NOT added here; it is injected at
     * the transport choke point so no caller can accidentally log or persist an envelope carrying it.
     */
    private BuildEnvelope(
        companyIntegration: MJCompanyIntegrationEntity,
        resource: string,
        selectors: string[],
        filters: Record<string, unknown> | null,
    ): Record<string, unknown> {
        const fields: Record<string, boolean> = {};
        for (const s of selectors) fields[s] = true;
        const envelope: Record<string, unknown> = {
            format: this.ResolveFormat(companyIntegration, selectors),
            resource,
            fields,
        };
        if (filters != null && Object.keys(filters).length > 0) envelope.filters = filters;
        return envelope;
    }

    /**
     * json unless the connection explicitly asks for csv AND every selector is flat. The vendor is
     * explicit that CSV "is limited to only the values in the top-most layer of the API response", so a
     * dot-path selection silently loses its columns in csv — the request is forced back to json and the
     * downgrade is announced rather than quietly honoured.
     */
    private ResolveFormat(companyIntegration: MJCompanyIntegrationEntity, selectors: string[]): string {
        const requested = this.ConfigString(companyIntegration, ['elevateFormat', 'format']);
        if (requested?.toLowerCase() !== 'csv') return 'json';
        const nested = selectors.filter(s => s.includes('.'));
        if (nested.length === 0) return 'csv';
        this.WarnOnce(
            'csv-refused',
            `[elevate] This connection asked for format=csv, but the read selector contains dot-path ` +
            `sub-resource columns (${nested.slice(0, 3).join(', ')}${nested.length > 3 ? ', …' : ''}). CSV is flat ` +
            'and would silently drop every column below the top layer, so the request is being sent as json.',
        );
        return 'json';
    }

    /**
     * Elevate's door RETURNS more than it ACCEPTS: every row embeds related-resource aggregates
     * (products_labels_* …), so names proven by row data are real columns — but naming one in the
     * `fields` allow-list draws HTTP 500 "Field … doesn't exist" and the whole query dies. Only
     * three surfaces are proven REQUESTABLE: declared metadata, the site's own catalog page, and
     * names VerifyLearnedFields has probed (handled inside SelectionFor). Everything else still
     * arrives embedded in the response, so excluding it from the request loses no data —
     * ToElevateRecord keeps the whole raw row.
     *
     * Returns each lower-cased name with the exact spelling to send, which for a catalog name is the page's.
     */
    private async RequestableSelectorsFor(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        route: ElevateReadRoute,
        iofs: MJIntegrationObjectFieldEntity[],
    ): Promise<Map<string, string>> {
        const requestable = new Map<string, string>();
        const page = await this.LoadCatalogPage(companyIntegration, contextUser);
        const resource = page?.find(r => r.Name.toLowerCase() === route.Resource.toLowerCase());
        for (const f of resource?.Fields ?? []) requestable.set(f.Name.toLowerCase(), f.Name);
        for (const col of this.ReadColumnsFor(iofs.filter(i => i.MetadataSource !== 'Discovered'))) {
            requestable.set(col.WireSelector.toLowerCase(), col.WireSelector);
            requestable.set(col.Name.toLowerCase(), col.WireSelector);
        }
        // The metadata's read exclusions (write-only columns such as registration_id) outrank the page.
        for (const name of this.ExcludedReadNames(iofs)) requestable.delete(name);
        return requestable;
    }

    /**
     * Lower-cased names a read must never ask for: the write-only and explicitly excluded columns, under
     * BOTH their metadata name and their wire alias. A name that a declared READABLE column also uses is
     * readable; one that only a Discovered column uses is not, because discovery may have picked it up
     * from the alias itself.
     */
    private ExcludedReadNames(iofs: MJIntegrationObjectFieldEntity[]): Set<string> {
        const readable = this.ReadColumnsFor(iofs.filter(f => f.MetadataSource !== 'Discovered'));
        const names = new Set<string>();
        for (const f of iofs) {
            if (this.ReadColumnsFor([f]).length > 0) continue;
            names.add(f.Name.toLowerCase());
            const wire = this.FirstString(this.ParseJSONObject(f.Configuration), ['wireSelector']);
            if (wire) names.add(wire.toLowerCase());
        }
        for (const col of readable) {
            names.delete(col.Name.toLowerCase());
            names.delete(col.WireSelector.toLowerCase());
        }
        return names;
    }

    /**
     * The `fields` allow-list for one DATA read: the DECLARED read-surface wire selectors UNIONED with the
     * per-tenant column names this connection's door has PROVEN it accepts (see {@link VerifyLearnedFields}),
     * minus anything the door has already rejected. A build-time-only list would truncate every record to
     * what this build thought to ask for; the union is what makes a site's configured custom/profile
     * columns reachable.
     *
     * The union is over VERIFIED names, never over freshly-learned ones. Elevate's allow-list is
     * ALL-OR-NOTHING — one unrecognised name fails the WHOLE query — so folding an unproven label name
     * into a data read makes every row of that object hostage to a guess: the read has to fail at least
     * once, and it zeroes the object outright if the door's message does not NAME the offender (the
     * repair below can only act on a named column). Unproven names are therefore proven OUT OF BAND
     * first; a rejection there costs one probe and never a row.
     *
     * `FetchContext.RequestedSourceFields`, when the engine supplies it, only ever ADDS to the union; it
     * never narrows it. Dropping unmapped columns would lose the key, the watermark and everything that
     * flows into CustomOverflow. A requested name that is neither a declared column nor verified is added
     * only when it is REQUESTABLE (this site's catalog page lists it), in the page's own spelling. Any
     * other name stays out: it is either embedded in the row anyway or unknown to the door, and one
     * unknown name fails the whole query.
     *
     * A column schema sync saved as Discovered came from the catalog page or from response labels, so being saved
     * does not prove the door serves it. Unless it is the key or the watermark, it stays optional like a mapped
     * name: it is asked for, but an unexplained failure may leave it out ({@link RunReportQuery}).
     *
     * `leaveOut` holds the lower-cased optional selectors this read has to do without.
     *
     * THROWS when the resulting list is not safe to read with, which a rejection can cause at any point:
     *   • a readable key column or the watermark is missing. Reading on would change every ExternalID to a
     *     hash of whatever is left, or stop incremental sync. (A write-only key such as `registration_id`
     *     was never readable; those objects keep their documented content-hash identity.) The declared
     *     watermark must be there even when no active, readable field carries it.
     *   • none of the object's own columns is left. Added names cannot stand in for them, because the
     *     identity of a keyless record is a hash of its own columns.
     */
    private SelectionFor(
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        columns: ElevateReadColumn[],
        ctx: FetchContext | undefined,
        requestable: Map<string, string> | undefined,
        leaveOut: ReadonlySet<string>,
    ): ElevateSelection {
        const key = this.CacheKey(companyIntegration, obj.Name);
        const verified = this.verifiedFieldNames.get(key) ?? new Map<string, string>();
        const excluded = this.excludedFieldNames.get(key) ?? new Set<string>();
        const barred = (name: string): boolean => this.IsRejected(key, name) || this.IsSuspect(key, name) || excluded.has(name.toLowerCase());
        const watermark = this.WatermarkColumnFor(obj, columns);

        // `claimed` includes columns skipped below, so an added name cannot bring back one that was left out.
        const claimed = new Set<string>();
        const own = new Map<string, { Selector: string; Optional: boolean }>();
        for (const col of columns) {
            const wire = col.WireSelector.toLowerCase();
            const names = [wire, col.Name.toLowerCase()];
            for (const name of names) claimed.add(name);
            if (barred(col.WireSelector)) continue;
            if (requestable && !names.some(name => requestable.has(name) || verified.has(name))) continue;
            const optional = col.Discovered && !col.IsKey && col !== watermark;
            if (!optional || !own.has(wire)) own.set(wire, { Selector: col.WireSelector, Optional: optional });
        }

        const added: string[] = [];
        const unproven: string[] = [];
        const add = (name: string): boolean => {
            if (claimed.has(name.toLowerCase()) || barred(name) || leaveOut.has(name.toLowerCase())) return false;
            claimed.add(name.toLowerCase());
            added.push(name);
            return true;
        };
        for (const name of this.SortedNames(new Set(verified.values()))) add(name);
        for (const requested of ctx?.RequestedSourceFields ?? []) {
            const spelling = requestable?.get(requested.trim().toLowerCase());
            if (spelling != null && add(spelling)) unproven.push(spelling);
        }

        // An object made of nothing but Discovered columns has no other columns to fall back on.
        const canDropSaved = [...own.values()].some(c => !c.Optional);
        const asked = [...own.values()].filter(c => !(c.Optional && canDropSaved && leaveOut.has(c.Selector.toLowerCase())));
        const saved = asked.filter(c => c.Optional).map(c => c.Selector);
        const kept = asked.map(c => c.Selector);

        const keyColumns = columns.filter(c => c.IsKey);
        const required = keyColumns.map(c => c.WireSelector);
        if (watermark) required.push(watermark.WireSelector);
        else if (obj.SupportsIncrementalSync && obj.IncrementalWatermarkField) required.push(obj.IncrementalWatermarkField);
        this.AssertReadable(obj, key, columns, kept, required, requestable, ctx);
        return {
            Selectors: [...kept, ...added],
            Required: [...new Set(required)],
            KeyColumns: keyColumns,
            Optional: [...added, ...(canDropSaved ? saved : [])],
            Saved: canDropSaved ? saved : [],
            // An object with a readable key finds a bad saved column by itself, when it is read in chunks.
            Unproven: [...unproven, ...(keyColumns.length > 0 ? [] : saved.filter(name => !verified.has(name.toLowerCase())))],
        };
    }

    /** {@link SelectionFor}, also without the sets of optional columns this object could not be read with before. */
    private CurrentSelection(
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        columns: ElevateReadColumn[],
        ctx: FetchContext | undefined,
        requestable: Map<string, string> | undefined,
        leaveOut: ReadonlySet<string>,
    ): ElevateSelection {
        const selection = this.SelectionFor(companyIntegration, obj, columns, ctx, requestable, leaveOut);
        const optional = new Set(selection.Optional.map(s => s.toLowerCase()));
        const skipped = this.skippedOptional.get(this.CacheKey(companyIntegration, obj.Name)) ?? [];
        const failing = skipped.filter(set => [...set].every(name => optional.has(name)));
        if (failing.length === 0) return selection;
        return this.SelectionFor(companyIntegration, obj, columns, ctx, requestable, new Set([...leaveOut, ...failing.flatMap(set => [...set])]));
    }

    /**
     * Refuses a read that had to leave out saved columns of an object without a key when two of its records then
     * get the same ExternalID. Those columns are part of the identity hash, so the two may be different records
     * that only a left-out column tells apart, and the engine would write one over the other.
     */
    private AssertDistinctIdentities(
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        columns: ElevateReadColumn[],
        ctx: FetchContext,
        requestable: Map<string, string>,
        records: ExternalRecord[],
    ): void {
        if (columns.some(c => c.IsKey) || new Set(records.map(r => r.ExternalID)).size === records.length) return;
        const key = this.CacheKey(companyIntegration, obj.Name);
        const sent = new Set(this.CurrentSelection(companyIntegration, obj, columns, ctx, requestable, new Set()).Selectors.map(s => s.toLowerCase()));
        const leftOut = columns.filter(c => c.Discovered).map(c => c.WireSelector).filter(wire => {
            const name = wire.toLowerCase();
            return !sent.has(name) && (requestable.has(name) || this.verifiedFieldNames.get(key)?.has(name));
        });
        if (leftOut.length === 0) return;
        this.skippedOptional.delete(key); // the next read tries the full report again
        throw new Error(
            `[elevate] Refusing to read "${obj.Name}": the door only answered without column(s) ${leftOut.join(', ')}, and without them ` +
            'two or more records have the same identity, because this object has no key. Reading on could write one record over another. ' +
            'Map fewer added columns on this object, or declare a key for it.',
        );
    }

    /**
     * The column that carries the object's declared watermark, matched by name or wire selector. Null when the
     * object is not incremental, or when no readable field carries it, which {@link AssertReadable} refuses.
     */
    private WatermarkColumnFor(obj: MJIntegrationObjectEntity, columns: ElevateReadColumn[]): ElevateReadColumn | null {
        const name = obj.SupportsIncrementalSync ? (obj.IncrementalWatermarkField ?? '').toLowerCase() : '';
        if (name === '') return null;
        return columns.find(c => c.Name.toLowerCase() === name) ?? columns.find(c => c.WireSelector.toLowerCase() === name) ?? null;
    }

    /**
     * The columns with every Discovered one asked for in this site's own spelling: the catalog page's, else the
     * one a probe proved. A saved name can differ from it in case, and the row then carries the site's spelling.
     */
    private WithSiteSpelling(
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        columns: ElevateReadColumn[],
        requestable: Map<string, string>,
    ): ElevateReadColumn[] {
        const verified = this.verifiedFieldNames.get(this.CacheKey(companyIntegration, obj.Name));
        return columns.map(col => {
            if (!col.Discovered) return col;
            const wire = col.WireSelector.toLowerCase();
            const spelling = requestable.get(wire) ?? verified?.get(wire);
            if (spelling == null || spelling === col.WireSelector) return col;
            return { ...col, WireSelector: spelling, ResponsePath: spelling.split('.') };
        });
    }

    /** The two refusals {@link SelectionFor} documents. `own` is what is left of the object's own columns. */
    private AssertReadable(
        obj: MJIntegrationObjectEntity,
        key: string,
        columns: ElevateReadColumn[],
        own: string[],
        required: string[],
        requestable: Map<string, string> | undefined,
        ctx: FetchContext | undefined,
    ): void {
        const rejected = this.rejectedFieldNames.get(key) ?? new Set<string>();
        // Say WHICH input was empty: "no fields reached the connector" (columns=0 — a cold or empty field
        // read) and "fields filtered out" (columns>0) are different bugs with the same message otherwise.
        const diag = `[diag: object=${obj.ID} columns=${columns.length} requestable=${requestable ? requestable.size : 'none'} ` +
            `rejected=${rejected.size} requestedSourceFields=${ctx?.RequestedSourceFields?.length ?? 0}]`;
        if (own.length === 0) {
            throw new Error(
                `[elevate] No read-surface columns are ${columns.length === 0 ? 'declared' : 'left to request'} for "${obj.Name}", so no \`fields\` allow-list ` +
                'can be built. Elevate returns ONLY the columns a request names, so a fieldless query is useless. ' + diag,
            );
        }
        const sent = new Set(own.map(s => s.toLowerCase()));
        const missing = required.filter(s => !sent.has(s.toLowerCase()));
        if (missing.length > 0) {
            const known = new Set(columns.map(c => c.WireSelector.toLowerCase()));
            const reason = (name: string): string => {
                if (rejected.has(name)) return 'was rejected by the door';
                if (this.IsSuspect(key, name)) return 'makes the door fail';
                if (this.excludedFieldNames.get(key)?.has(name)) return 'is write-only or excluded from reads';
                return known.has(name) ? 'is not listed by this site\'s /api/reports page' : 'is not an active field of this object';
            };
            const why = missing.map(s => `"${s}" ${reason(s.toLowerCase())}`);
            throw new Error(
                `[elevate] Refusing to read "${obj.Name}": key or watermark column ${why.join(', ')}. Reading without it ` +
                'would silently change record identity or stop incremental sync. Correct the field in the ' +
                `integration metadata (its wire selector, or which field is the key). ${diag}`,
            );
        }
    }

    /**
     * Proves — OUT OF BAND, before any data read — which of the names runtime discovery has learned for
     * this connection+object the door will actually accept in a `fields` allow-list. This is the whole
     * reason a learned label can no longer zero an object's sync:
     *
     *   • the DATA read only ever asks for DECLARED columns ∪ names proven here, so an unrecognised
     *     label can never fail it — named in the door's message or not;
     *   • a rejection costs exactly this probe (never a row), the offending name is remembered as
     *     rejected for the connection and is never asked for again;
     *   • a probe that fails for ANY OTHER reason leaves the names UNVERIFIED rather than rejected —
     *     absence of proof is not proof of absence, and the next sync re-attempts them. An outage, a
     *     throttle or a refused credential is thrown, because the data read would only meet it again.
     *
     * Zero-cost when there is nothing new to prove (the overwhelmingly common case): with no unproven
     * name the method makes no request at all. The probe is scoped by the SAME filter the imminent read
     * uses, so proving a column on a watermarked object does not drag the whole resource across the wire.
     */
    private async VerifyLearnedFields(
        auth: ElevateAuthContext,
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        route: ElevateReadRoute,
        columns: ElevateReadColumn[],
        filters: Record<string, unknown> | null,
        warnings: FetchWarning[],
    ): Promise<void> {
        const key = this.CacheKey(companyIntegration, obj.Name);
        let candidates = this.PendingLearnedFields(key, columns);
        if (candidates.length === 0) return;

        const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), route.Door);
        const headers = this.BuildHeaders(auth);

        for (let repair = 0; repair <= MAX_SELECTOR_REPAIRS && candidates.length > 0; repair++) {
            const body = this.BuildEnvelope(companyIntegration, route.Resource, candidates, filters);
            try {
                const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);
                this.LearnLabels(key, response.Body, route, this.NormalizeResponse(response.Body, route.DataKey));
                this.MarkVerified(key, candidates);
                return;
            } catch (err) {
                if (this.IsOutage(err)) throw err;
                const named = err instanceof ElevateAPIError ? err.Classification.UnknownField : null;
                if (named == null || !candidates.some(c => c.toLowerCase() === named.toLowerCase())) {
                    // The door refused the batch WITHOUT naming a field — the live case is a bare
                    // HTTP 500 with no vendor message, which this API returns for any client error
                    // including one unusable name among thirty. Giving up here discarded every
                    // candidate on the first refusal: a real tenant learned 32 columns on one object
                    // and 26 on another, and verified NONE of them, run after run, because the same
                    // few unusable names poisoned the same batch every time.
                    //
                    // The names in question are not junk. `LearnLabels` reads the door's own
                    // `response.labels` dictionary, which mixes queryable columns with relation and
                    // rollup keys (`user`, `product`, `stats`, `count`) that are not read selectors.
                    // They cannot be told apart by name, only by asking.
                    //
                    // So ask in halves. Bisection isolates the offenders in O(log n) requests
                    // instead of surrendering the whole set, and every column the door does accept
                    // gets verified. Only reached when the vendor declines to name the field: when
                    // it names one, the cheaper targeted repair below still runs first.
                    let reason: unknown = err;
                    if (candidates.length > 1 && named == null && this.IsColumnFailure(err)) {
                        const mid = Math.ceil(candidates.length / 2);
                        try {
                            await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, candidates.slice(0, mid), warnings);
                            await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, candidates.slice(mid), warnings);
                            return;
                        } catch (probeErr) {
                            if (this.IsOutage(probeErr)) throw probeErr;
                            reason = probeErr;
                        }
                    }
                    this.WarnOnce(
                        `verify-failed:${key}`,
                        `[elevate] Could not prove runtime-discovered column(s) ${candidates.join(', ')} on ` +
                        `"${obj.Name}" (${this.SafeMessage(reason)}). They stay UNVERIFIED — not rejected — and are ` +
                        'left OUT of the read selector for now, so the object still syncs on its declared ' +
                        'columns. The next sync re-attempts them.',
                    );
                    return;
                }
                this.RememberRejected(key, named);
                this.WarnOnce(
                    `rejected-field:${key}:${named}`,
                    `[elevate] The door rejected runtime-discovered column "${named}" on "${obj.Name}". It was ` +
                    'refused during OUT-OF-BAND verification, so no data read ever carried it and no row was ' +
                    'lost. It will not be asked for again on this connection.',
                );
                warnings.push({
                    Code: 'FIELD_REJECTED',
                    Message: `Elevate rejected runtime-discovered column "${named}" on "${obj.Name}"; it was dropped before any data read.`,
                    Data: { objectName: obj.Name, field: named, phase: 'verification' },
                });
                candidates = candidates.filter(c => c.toLowerCase() !== named.toLowerCase());
            }
        }
    }

    /** Learned names not yet proven, not already rejected, and not already covered by a declared column. */
    private PendingLearnedFields(key: string, columns: ElevateReadColumn[]): string[] {
        const learned = this.discoveredFieldNames.get(key);
        if (!learned || learned.size === 0) return [];
        const skip = new Set([
            ...columns.flatMap(c => [c.Name.toLowerCase(), c.WireSelector.toLowerCase()]),
            ...(this.verifiedFieldNames.get(key)?.keys() ?? []),
            ...(this.excludedFieldNames.get(key) ?? []),
        ]);
        const pending: string[] = [];
        for (const name of this.SortedNames(learned)) {
            if (skip.has(name.toLowerCase()) || this.IsRejected(key, name)) continue;
            skip.add(name.toLowerCase());
            pending.push(name);
        }
        return pending;
    }

    /**
     * Verify ONE subset of candidate columns, halving on an unattributed refusal.
     *
     * Separate from {@link VerifyLearnedFields} because that method owns "what is still pending on
     * this connection" (dedupe against declared/verified/rejected), while this owns "does the door
     * accept exactly these". Recursing through the outer method would re-derive the pending set on
     * every level and lose the half being tested.
     *
     * A subset of ONE that still fails is only a SUSPECT, because in an outage every column fails alone.
     * It counts as rejected once a read without it succeeds ({@link RunReportQuery}); if that fails too,
     * the suspicion is dropped. Only an HTTP 500 can make a suspect: any other failure (no answer, 401,
     * 403, 429, a gateway error) says nothing about the column and is thrown. Depth is also bounded.
     */
    private async VerifyFieldSubset(
        auth: ElevateAuthContext,
        companyIntegration: MJCompanyIntegrationEntity,
        obj: MJIntegrationObjectEntity,
        route: ElevateReadRoute,
        filters: Record<string, unknown> | null,
        key: string,
        subset: string[],
        warnings: FetchWarning[],
        depth = 0,
    ): Promise<void> {
        if (subset.length === 0) return;
        const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), route.Door);
        const headers = this.BuildHeaders(auth);
        try {
            const body = this.BuildEnvelope(companyIntegration, route.Resource, subset, filters);
            const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);
            this.LearnLabels(key, response.Body, route, this.NormalizeResponse(response.Body, route.DataKey));
            this.MarkVerified(key, subset);
            return;
        } catch (err) {
            if (!this.IsColumnFailure(err)) throw err;
            const named = err.Classification.UnknownField;
            if (named != null && !subset.some(c => c.toLowerCase() === named.toLowerCase())) throw this.RejectionOfUnsentColumn(err, subset, obj);
            if (named != null) {
                // The door named it — no need to keep halving.
                this.RememberRejected(key, named);
                warnings.push({
                    Code: 'FIELD_REJECTED',
                    Message: `Elevate rejected column "${named}" on "${obj.Name}"; it was left out of the read.`,
                    Data: { objectName: obj.Name, field: named, phase: 'verification' },
                });
                const rest = subset.filter(c => c.toLowerCase() !== named.toLowerCase());
                await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, rest, warnings, depth + 1);
                return;
            }
            if (subset.length === 1) {
                // Isolated by bisection: this column, alone, is what the door refuses, unless it refuses everything.
                const suspects = this.suspectFields.get(key) ?? new Map<string, string>();
                this.suspectFields.set(key, suspects.set(subset[0].toLowerCase(), subset[0]));
                return;
            }
            if (depth >= MAX_SELECTOR_REPAIRS) {
                this.WarnOnce(
                    `verify-depth:${key}`,
                    `[elevate] Stopped isolating runtime-discovered columns on "${obj.Name}" after ` +
                    `${MAX_SELECTOR_REPAIRS} levels (${this.SafeMessage(err)}). The remaining ${subset.length} ` +
                    'stay UNVERIFIED — not rejected — so the object still syncs on what it has and the next ' +
                    'sync re-attempts them.',
                );
                return;
            }
            const mid = Math.ceil(subset.length / 2);
            await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, subset.slice(0, mid), warnings, depth + 1);
            await this.VerifyFieldSubset(auth, companyIntegration, obj, route, filters, key, subset.slice(mid), warnings, depth + 1);
        }
    }

    /** Turns a suspect into a rejected column, once a read without it has succeeded. */
    private RejectSuspect(key: string, obj: MJIntegrationObjectEntity, name: string, warnings: FetchWarning[]): void {
        this.RememberRejected(key, name);
        this.WarnOnce(
            `rejected-field:${key}:${name}`,
            `[elevate] The door failed when asked for column "${name}" on "${obj.Name}" ALONE and answered ` +
            'without it, so it will not be asked for again on this connection. The door names no field on ' +
            'these refusals, so it was identified by isolation.',
        );
        warnings.push({
            Code: 'FIELD_REJECTED',
            Message: `Elevate refused column "${name}" on "${obj.Name}" in isolation; it was left out of the read.`,
            Data: { objectName: obj.Name, field: name, phase: 'verification-bisect' },
        });
    }

    /** Whether a column failed alone during this fetch and nothing has shown yet whether it was at fault. */
    private IsSuspect(key: string, field: string): boolean {
        return this.suspectFields.get(key)?.has(field.toLowerCase()) ?? false;
    }

    /** Records the learned names this connection's door answered a read for. */
    private MarkVerified(key: string, names: string[]): void {
        const verified = this.verifiedFieldNames.get(key) ?? new Map<string, string>();
        for (const name of names) verified.set(name.toLowerCase(), name);
        this.verifiedFieldNames.set(key, verified);
    }

    /**
     * Records the per-resource field dictionary the door returns on EVERY call (`response.labels`) as
     * runtime-discovered column names for this connection, plus one sampled value each for type
     * inference. This is discovery from a real runtime surface, not a build-time sample: nothing here is
     * written back to the declared metadata.
     */
    private LearnLabels(
        key: string,
        rawBody: unknown,
        route: ElevateReadRoute,
        rows: Record<string, unknown>[],
    ): void {
        const labels = this.ReadPath(rawBody, route.LabelsKey.split('.'));
        if (labels == null || typeof labels !== 'object' || Array.isArray(labels)) return;
        const known = this.discoveredFieldNames.get(key) ?? new Set<string>();
        const samples = this.discoveredSamples.get(key) ?? new Map<string, unknown>();
        const excluded = this.excludedFieldNames.get(key);
        for (const name of Object.keys(labels as Record<string, unknown>)) {
            if (excluded?.has(name.toLowerCase())) continue;
            known.add(name);
            if (!samples.has(name)) {
                const observed = rows.find(r => r[name] != null);
                if (observed) samples.set(name, observed[name]);
            }
        }
        this.discoveredFieldNames.set(key, known);
        this.discoveredSamples.set(key, samples);
    }

    /** Remembers a column this connection's door refused, so it is never requested for that object again. */
    private RememberRejected(key: string, field: string): void {
        const set = this.rejectedFieldNames.get(key) ?? new Set<string>();
        set.add(field.toLowerCase());
        this.rejectedFieldNames.set(key, set);
    }

    /** Case-insensitive: the door may spell a rejected name differently from the selector we sent. */
    private IsRejected(key: string, field: string): boolean {
        return this.rejectedFieldNames.get(key)?.has(field.toLowerCase()) ?? false;
    }

    /**
     * The silent-truncation tripwire. `response.count` is the door's OWN total for the query; when it
     * disagrees with the number of rows actually returned, the read was capped. Raised as a FetchWarning
     * so the engine surfaces it in the structured run artifact instead of it being a swallowed console line.
     */
    private CheckCompleteness(
        obj: MJIntegrationObjectEntity,
        rawBody: unknown,
        route: ElevateReadRoute,
        returned: number,
        filters: Record<string, unknown> | null,
        warnings: FetchWarning[],
    ): void {
        const reported = this.ReadPath(rawBody, route.CountKey.split('.'));
        if (typeof reported !== 'number' || !Number.isFinite(reported)) return;
        if (reported <= returned) return;
        warnings.push({
            Code: 'INCOMPLETE_READ',
            Message:
                `Elevate reported ${reported} row(s) for "${obj.Name}" but returned ${returned}. The door has no ` +
                'pagination control (probed negative), so the query must be narrowed by a date window — set ' +
                '"elevateWindowStart"/"elevateWindowDays" on the connection Configuration if this object has no ' +
                'watermark to chunk from.',
            Data: { objectName: obj.Name, reportedCount: reported, returnedCount: returned, filtered: filters != null },
        });
    }

    // ── Window planning ───────────────────────────────────────────────────────

    /**
     * The date column a bulk pull is chunked on — strictly the object's DECLARED
     * `IncrementalWatermarkField`, and nothing else. For productRegistration that is `modified_at`: the
     * probe-proven UPDATE watermark, deliberately not `transaction_at`, which is insert time and cannot
     * see an edit. `null` for every other object, and then NO window is ever synthesised.
     *
     * A date-shaped column is NOT enough to justify a filter here. `EarnedCredit.updated_at` looks like a
     * watermark and the metadata explicitly WITHHOLDS incremental capability for it: filters-envelope
     * reachability for that resource is unproven, so chunking on it would apply an unevidenced filter and
     * would silently drop every row whose column is null. Honour what the probe proved; do not re-derive it.
     */
    private WindowFieldFor(obj: MJIntegrationObjectEntity): string | null {
        return obj.IncrementalWatermarkField ?? null;
    }

    /**
     * Consecutive, NON-OVERLAPPING windows over `[start, end]`. The start is the sync watermark when the
     * engine supplied one (so a delta pass re-reads only what changed), the resume cursor when a prior
     * batch stopped mid-plan, or the connection's declared `elevateWindowStart`. With no lower bound at
     * all the plan is EMPTY and the object is read in one query — verified by the completeness tripwire
     * rather than assumed complete.
     */
    private BuildWindowPlan(
        companyIntegration: MJCompanyIntegrationEntity,
        ctx: FetchContext,
        windowField: string | null,
    ): ElevateWindow[] {
        if (windowField == null) return [];
        const resume = this.ToDayString(ctx.AfterKeyValue ?? null);
        const watermark = this.ToDayString(ctx.WatermarkValue);
        const configured = this.ToDayString(this.ConfigString(companyIntegration, ['elevateWindowStart']));
        const start = resume ?? watermark ?? configured;
        if (start == null) return [];

        const end = this.ToDayString(this.ConfigString(companyIntegration, ['elevateWindowEnd'])) ?? this.Today();
        if (end < start) return [];

        const days = this.ConfigNumber(companyIntegration, ['elevateWindowDays']) ?? DEFAULT_WINDOW_DAYS;
        const span = Number.isFinite(days) && days >= 1 ? Math.floor(days) : DEFAULT_WINDOW_DAYS;

        const windows: ElevateWindow[] = [];
        let cursor = start;
        while (cursor <= end && windows.length < 4_000) {
            const to = this.MinDay(this.AddDays(cursor, span - 1), end);
            windows.push({ From: cursor, To: to });
            cursor = this.AddDays(to, 1);
        }
        return windows;
    }

    /** Halves a window, or null when it is already a single day and cannot be narrowed further. */
    private SplitWindow(window: ElevateWindow): ElevateWindow[] | null {
        const spanDays = this.DayDiff(window.From, window.To);
        if (spanDays < 1) return null;
        const mid = this.AddDays(window.From, Math.floor(spanDays / 2));
        return [{ From: window.From, To: mid }, { From: this.AddDays(mid, 1), To: window.To }];
    }

    /**
     * The delta filter for an UNCHUNKED incremental read. Only ever built from the object's own declared
     * watermark; an object whose metadata declares none runs a FULL SCAN, and no delta path is invented
     * for it.
     */
    /**
     * The wire form of one date window, exactly as the vendor documents filters on its own
     * catalog page: comparison-operator keys with full datetimes —
     *   "filters": { "transaction_at": { ">=": "2021-04-06 00:00:00", ... } }
     * The previous `{ date: [from, to] }` shape was an invention the door silently matched
     * NOTHING against: every windowed read returned zero rows on a table with tens of
     * thousands (live, three different fields). Inclusive bounds at day resolution preserve
     * the deliberate boundary-day re-read; identity dedup absorbs the overlap.
     */
    private WindowWireFilter(windowField: string, window: ElevateWindow): Record<string, unknown> {
        return {
            [windowField]: { '>=': `${window.From} 00:00:00`, '<=': `${window.To} 23:59:59` },
        };
    }

    private WatermarkFilter(
        obj: MJIntegrationObjectEntity,
        ctx: FetchContext,
        wireField: string | null,
    ): Record<string, unknown> | null {
        if (!obj.SupportsIncrementalSync || !wireField) return null;
        if (ctx.WatermarkValue == null || ctx.WatermarkValue.length === 0) return null;
        const filters: Record<string, unknown> = {};
        filters[wireField] = { '>=': ctx.WatermarkValue };
        return filters;
    }

    /** Whether the connection explicitly asked for a bounded/chunked pull rather than the default. */
    private HasExplicitWindowConfig(companyIntegration: MJCompanyIntegrationEntity): boolean {
        const cfg = this.ParseJSONObject(companyIntegration.Configuration);
        if (!cfg) return false;
        return ['elevateWindowStart', 'elevateWindowEnd', 'elevateWindowDays'].some(k => cfg[k] != null);
    }

    /** Max-SEEN watermark across the batch (never "most recent row"), or null when the object has none. */
    private MaxWatermark(column: ElevateReadColumn | null, rows: Record<string, unknown>[]): string | null {
        if (!column) return null;
        let max: string | null = null;
        for (const row of rows) {
            const value = this.ReadPath(row, column.ResponsePath) ?? row[column.Name];
            if (value == null) continue;
            const asString = value instanceof Date ? value.toISOString() : String(value);
            if (asString.length === 0) continue;
            if (max == null || asString > max) max = asString;
        }
        return max;
    }

    // ── Record assembly ───────────────────────────────────────────────────────

    /**
     * Builds one ExternalRecord. Identity is STABLE ACROSS PASSES by construction:
     *   • when the object's DECLARED primary key is fully populated, the ExternalID is that key;
     *   • otherwise — every Elevate object except Product, whose keys the RealityProbe demoted or
     *     falsified — the identity is a content hash over the DECLARED READ PROJECTION only, never over
     *     the whole raw row. That distinction is the point: hashing the raw row makes identity a
     *     function of any volatile or per-tenant byte the door happens to add, which is the drift class
     *     the two-pass idempotency rung exists to catch.
     * `Fields` still carries the COMPLETE source row (plus the flattened projections) so the framework's
     * custom-column capture sees everything the door returned.
     */
    private ToElevateRecord(
        raw: Record<string, unknown>,
        objectType: string,
        pkFieldNames: string[],
        columns: ElevateReadColumn[],
        watermarkColumn: ElevateReadColumn | null,
    ): ExternalRecord {
        const allPkPresent = pkFieldNames.length > 0
            && pkFieldNames.every(name => raw[name] != null && serializeKeyValue(raw[name]).length > 0);
        const composite = pkFieldNames.map(name => serializeKeyValue(raw[name])).join('|');
        const resolvedID = allPkPresent ? composite : computeContentHash(this.IdentityBasis(raw, columns));

        let fields = raw;
        if (!allPkPresent && pkFieldNames.length === 1
            && (raw[pkFieldNames[0]] == null || serializeKeyValue(raw[pkFieldNames[0]]).length === 0)) {
            fields = { ...raw };
            fields[pkFieldNames[0]] = resolvedID;
        }

        const record: ExternalRecord = { ExternalID: resolvedID, ObjectType: objectType, Fields: fields };
        const watermark = watermarkColumn ? raw[watermarkColumn.Name] ?? this.ReadPath(raw, watermarkColumn.ResponsePath) : null;
        if (watermark != null) {
            const when = new Date(String(watermark));
            if (!Number.isNaN(when.getTime())) record.ModifiedAt = when;
        }
        return record;
    }

    /**
     * The row with every column also under its MJ name, for columns that arrive under another one (a wire
     * selector, or this site's own spelling of a saved name). Keys and mappings are looked up by the MJ name.
     */
    private WithColumnNames(raw: Record<string, unknown>, columns: ElevateReadColumn[]): Record<string, unknown> {
        const named: Record<string, unknown> = {};
        for (const col of columns) {
            const value = col.Name in raw ? undefined : this.ReadPath(raw, col.ResponsePath);
            if (value !== undefined) named[col.Name] = value;
        }
        return Object.keys(named).length > 0 ? { ...raw, ...named } : raw;
    }

    /**
     * The record with each mapped field also under the mapping's own spelling. The engine looks up a mapping's
     * source field exactly, so a mapping to `user_tier` would miss the `User_Tier` this site returns and clear the
     * destination. The value comes from the key that matches ignoring case, else from the nested place the
     * catalog's selector points to. Matching keys with different values are left alone, because picking one would
     * be a guess. Equal ones are not: a saved `user_tier` is itself a copy of the site's `User_Tier`.
     */
    private WithRequestedNames(record: ExternalRecord, requested: string[] | undefined, requestable: Map<string, string>): ExternalRecord {
        const returned = Object.keys(record.Fields);
        const named: Record<string, unknown> = {};
        for (const name of (requested ?? []).map(n => n.trim())) {
            if (name === '' || Object.hasOwn(record.Fields, name)) continue;
            const matches = returned.filter(key => key.toLowerCase() === name.toLowerCase());
            const selector = requestable.get(name.toLowerCase());
            const values = matches.map(key => record.Fields[key]);
            const value = values.length > 0 ? (values.every(v => Object.is(v, values[0])) ? values[0] : undefined)
                : selector ? this.ReadPath(record.Fields, selector.split('.')) : undefined;
            if (value !== undefined) named[name] = value;
        }
        return Object.keys(named).length > 0 ? { ...record, Fields: { ...record.Fields, ...named } } : record;
    }

    /** The stable projection a keyless record's identity hashes over: declared columns only, by MJ name. */
    private IdentityBasis(raw: Record<string, unknown>, columns: ElevateReadColumn[]): Record<string, unknown> {
        const basis: Record<string, unknown> = {};
        for (const col of columns) {
            const value = col.Name in raw ? raw[col.Name] : this.ReadPath(raw, col.ResponsePath);
            if (value !== undefined) basis[col.Name] = value;
        }
        return Object.keys(basis).length > 0 ? basis : raw;
    }

    /** Declared PK names in Sequence order, mirroring the base class's `['ID']` synthetic fallback. */
    private PrimaryKeyNames(fields: MJIntegrationObjectFieldEntity[]): string[] {
        const pk = fields.filter(f => f.IsPrimaryKey).sort((a, b) => a.Sequence - b.Sequence).map(f => f.Name);
        return pk.length > 0 ? pk : ['ID'];
    }

    // ── Metadata routing helpers ──────────────────────────────────────────────

    /**
     * The read route for one object. Throws rather than GUESSING a wire value — but this site's own
     * catalog is not a guess.
     *
     * Three sources, in order: the declared `resourceWireValue`, the declared access path's own body
     * selector, then the resource name this site returned from `/api/reports`. The third exists because
     * a runtime-discovered object has no declared Configuration at all: `DiscoverObjects` learns it from
     * the catalog page and can only report its name. Without this the object is born unqueryable —
     * `DiscoverFieldsViaFetch` fails, no fields are ever learned, and it shows up in the picker with
     * "No fields found for this table" and can never sync. That was every discovered object.
     *
     * The refusal below still stands for anything the catalog does NOT list, which is what it was
     * written to prevent: the vendor's own prose spells the accounting resource "accountCode", and that
     * spelling is rejected with HTTP 500 — the proven wire value is "accountingCode". The catalog is
     * evidence of the exact opposite kind, because the site returns the string verbatim rather than
     * describing it in prose.
     */
    private ReadRouteFor(obj: MJIntegrationObjectEntity, companyIntegration?: MJCompanyIntegrationEntity): ElevateReadRoute {
        const cfg = this.ObjectConfig(obj);
        const readContract = this.AsObject(cfg?.readContract);
        const resource = this.FirstString(cfg, ['resourceWireValue'])
            ?? this.AccessPathResource(cfg)
            ?? this.CatalogResourceFor(obj, companyIntegration);
        if (!resource) {
            throw new Error(
                `[elevate] IntegrationObject "${obj.Name}" declares no Configuration.resourceWireValue. Elevate ` +
                'selects the object with a BODY field, so without the wire value there is no query to send — and ' +
                'guessing it in code is exactly how the vendor\'s own prose spelling "accountCode" (rejected with ' +
                'HTTP 500) would get shipped instead of the proven "accountingCode".',
            );
        }
        // PROVENANCE, not trust: a runtime-discovered resource was surfaced BY the declared access
        // path's own catalog page, so it reads through that path's door. Its persisted APIPath is
        // whatever the pipeline stamped at persist time (the schema type carries no route, so the
        // engine defaults it to the bare object name) — this connector never authored it, and
        // trusting it sent every discovered read to a door that does not exist (HTTP 405 live).
        // The declared template is metadata, so a site that declares a different door is followed.
        const template = obj.MetadataSource === 'Discovered'
            ? this.DeclaredTemplateFor(obj.IntegrationID)
            : undefined;
        if (obj.MetadataSource === 'Discovered' && !template) {
            throw new Error(
                `[elevate] Discovered object "${obj.Name}" has no declared access path to inherit its ` +
                'door from — the declared metadata floor is missing for this integration.',
            );
        }
        return {
            Door: template?.APIPath ?? obj.APIPath,
            Resource: resource,
            DataKey: template?.ResponseDataKey ?? obj.ResponseDataKey,
            CountKey: this.FirstString(readContract, ['responseCountKey']) ?? 'response.count',
            LabelsKey: this.FirstString(readContract, ['responseLabelsKey']) ?? 'response.labels',
        };
    }

    /** The first DECLARED object of this integration: the access-path template discovered objects inherit. */
    private DeclaredTemplateFor(integrationID: string): MJIntegrationObjectEntity | undefined {
        return this.getCachedObjects(integrationID).find(o => o.MetadataSource !== 'Discovered');
    }

    /**
     * Third resource source: the resource name THIS site listed at `/api/reports`.
     *
     * Read from the already-populated per-connection cache, never fetched here — this method is
     * synchronous and is called from inside `LoadCatalogPage` itself while building the page's own
     * sanity gate. At that moment the cache is unset, so this returns undefined and the gate stays
     * built from declared wire values only, which is what makes it a gate.
     *
     * Matching is case-insensitive but the value returned is the catalog's EXACT string: the wire
     * value is what the site said, not what the object happens to be called.
     */
    private CatalogResourceFor(
        obj: MJIntegrationObjectEntity,
        companyIntegration?: MJCompanyIntegrationEntity,
    ): string | undefined {
        if (!companyIntegration) return undefined;
        const page = this.catalogPage.get(companyIntegration.ID);
        if (!page) return undefined;
        const wanted = obj.Name.toLowerCase();
        return page.find(r => r.Name.toLowerCase() === wanted)?.Name;
    }

    /**
     * A complete read route for an object that exists ONLY in this site's /api/reports catalog —
     * no persisted IntegrationObject, no declared fields. Everything is taken from evidence:
     * the wire value and field selectors are the page's own strings, and the door + response keys
     * are borrowed from this integration's declared objects (every Elevate object reads through
     * the same single POST door). Null when the page does not list the object — then the original
     * cache miss stands, because there is genuinely nothing to route by.
     */
    private async SyntheticRouteFor(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo,
    ): Promise<{ Object: MJIntegrationObjectEntity; Columns: ElevateReadColumn[] } | null> {
        const page = await this.LoadCatalogPage(companyIntegration, contextUser);
        const resource = page?.find(r => r.Name.toLowerCase() === objectName.toLowerCase());
        if (!resource || resource.Fields.length === 0) return null;
        const object = {
            ID: `synthetic:${resource.Name}`,
            Name: objectName,
            DisplayName: resource.Name,
            Description: 'Synthesized from this site\'s report catalog for first-contact stream sampling.',
            IntegrationID: companyIntegration.IntegrationID,
            // Discovered ⇒ ReadRouteFor inherits Door/DataKey from the declared access path — the
            // one mechanism, no literals here.
            MetadataSource: 'Discovered',
            IncrementalWatermarkField: null,
            SupportsIncrementalSync: false,
            SupportsWrite: false,
            Configuration: JSON.stringify({ resourceWireValue: resource.Name }),
        } as unknown as MJIntegrationObjectEntity;
        const columns: ElevateReadColumn[] = resource.Fields.map(f => ({
            Name: f.Name, WireSelector: f.Name, ResponsePath: [f.Name], IsKey: false, Discovered: false,
        }));
        return { Object: object, Columns: columns };
    }

    /** Fallback resource resolution: the depth-0 access path's own body selector. Still metadata, not code. */
    private AccessPathResource(cfg: Record<string, unknown> | null): string | undefined {
        const paths = cfg?.accessPaths;
        if (!Array.isArray(paths)) return undefined;
        for (const entry of paths) {
            const path = this.AsObject(entry);
            if (path == null || (typeof path.depth === 'number' && path.depth !== 0)) continue;
            const body = this.AsObject(path.body);
            const resource = body ? body.resource : undefined;
            if (typeof resource === 'string' && resource.length > 0) return resource;
        }
        return undefined;
    }

    /**
     * The object's READ-surface columns. A field is excluded when the metadata marks it write-only or
     * explicitly excludes it from the read selector — `registration_id` is exactly that case: the probe
     * FALSIFIED it as a read column (`Field registration_id doesn't exist`) while it remains the only
     * handle the cancel API accepts. Sending it would fail the WHOLE query for the object.
     */
    private ReadColumnsFor(fields: MJIntegrationObjectFieldEntity[]): ElevateReadColumn[] {
        const out: ElevateReadColumn[] = [];
        for (const f of fields) {
            const cfg = this.ParseJSONObject(f.Configuration);
            if (this.FirstString(cfg, ['surface']) === 'write-only') continue;
            if (cfg?.excludeFromReadFieldSelector === true) continue;
            const wire = this.FirstString(cfg, ['wireSelector']) ?? f.Name;
            const path = Array.isArray(cfg?.responsePath)
                ? (cfg!.responsePath as unknown[]).filter((p): p is string => typeof p === 'string')
                : wire.split('.');
            out.push({
                Name: f.Name, WireSelector: wire, ResponsePath: path.length > 0 ? path : [f.Name],
                IsKey: f.IsPrimaryKey === true, Discovered: f.MetadataSource === 'Discovered',
            });
        }
        return out;
    }

    /** Parsed `Configuration` JSON for one IntegrationObject. */
    private ObjectConfig(obj: MJIntegrationObjectEntity): Record<string, unknown> | null {
        return this.ParseJSONObject(obj.Configuration);
    }

    // ── Runtime validation probes ─────────────────────────────────────────────

    /**
     * Probes one declared resource against THIS connection with the cheapest possible query. Accepted ⇒
     * present. A rejection is remembered and warned about but NEVER removes the object — with no describe
     * endpoint, absence proves nothing, and deactivating on a thin result is tenant-visible data loss.
     */
    /**
     * Fetch and parse this connection's own resource catalog from `<siteUrl>/api/reports`.
     *
     * A plain GET of the URL the Report API posts to. No credential is sent — the page is not
     * credential-gated on the deployment this was built against, and sending a key on a GET the
     * vendor never documented would be inventing a protocol.
     *
     * Every failure path returns `null` and is cached, so an unusable page costs ONE request per
     * connection and the declared catalog simply stands. Nothing here can remove an object.
     */
    private async LoadCatalogPage(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<CatalogResource[] | null> {
        const key = companyIntegration.ID;
        const cached = this.catalogPage.get(key);
        if (cached !== undefined) return cached;

        let parsed: CatalogResource[] | null = null;
        try {
            const auth = await this.Authenticate(companyIntegration, contextUser);
            const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), '/api/reports');
            const response = await fetch(url, { method: 'GET', headers: { Accept: 'text/html' } });
            if (response.ok) {
                // Gate on the resources the declared catalog already asserts: if the page does not
                // describe those, its shape is not the one this parser understands and every
                // conclusion from it is suspect.
                const known = this.getCachedObjects(companyIntegration.IntegrationID)
                    .map(o => { try { return this.ReadRouteFor(o).Resource; } catch { return null; } })
                    .filter((r): r is string => r != null);
                parsed = parseReportsCatalog(await response.text(), known);
            }
        } catch {
            parsed = null;
        }

        if (parsed === null) {
            this.WarnOnce(
                `catalog-page:${key}`,
                '[elevate] Could not read this site\'s resource catalog at /api/reports — the declared ' +
                'catalog stands. Objects and fields this site has but the catalog does not will not appear.',
            );
        }
        this.catalogPage.set(key, parsed);
        return parsed;
    }

    private async ValidateResource(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        objectName: string,
    ): Promise<boolean> {
        const key = this.CacheKey(companyIntegration, objectName);
        const cached = this.validatedResources.get(key);
        if (cached != null) return cached;

        let accepted = false;
        try {
            const obj = this.GetCachedObject(companyIntegration.IntegrationID, objectName);
            const iofs = this.GetCachedFields(obj.ID);
            this.excludedFieldNames.set(key, this.ExcludedReadNames(iofs));
            const columns = this.ReadColumnsFor(iofs);
            if (columns.length === 0) {
                this.WarnOnce(
                    `no-read-columns:${objectName}`,
                    `[elevate] "${objectName}" declares no read-surface column, so no probe query can be formed. ` +
                    'The object is still reported as present — discovery here is additive, never deactivating.',
                );
                this.validatedResources.set(key, false);
                return false;
            }
            const auth = await this.Authenticate(companyIntegration, contextUser);
            const route = this.ReadRouteFor(obj, companyIntegration);
            const url = this.JoinURL(this.GetBaseURL(companyIntegration, auth), route.Door);
            const probeFields: Record<string, boolean> = {};
            probeFields[columns[0].WireSelector] = true;
            const response = await this.MakeHTTPRequest(auth, url, 'POST', this.BuildHeaders(auth), {
                format: 'json', resource: route.Resource, fields: probeFields,
            });
            this.LearnLabels(key, response.Body, route, this.NormalizeResponse(response.Body, route.DataKey));
            accepted = true;
        } catch (err) {
            this.lastProbeFailure.set(key, this.SafeMessage(err));
            this.WarnOnce(
                `probe-failed:${objectName}`,
                `[elevate] Declared resource "${objectName}" did not accept a minimal probe query on this ` +
                `connection (${this.SafeMessage(err)}). It is STILL reported by discovery: Elevate publishes no ` +
                'describe endpoint, so a rejection may be a per-tenant permission or a transient fault, and ' +
                'deactivating on it would delete real metadata.',
            );
        }
        this.validatedResources.set(key, accepted);
        return accepted;
    }

    /** Runs one read so the door's `response.labels` dictionary can be harvested for this connection. */
    private async LearnFieldsFromSource(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        objectName: string,
    ): Promise<void> {
        try {
            await this.ValidateResource(companyIntegration, contextUser, objectName);
        } catch {
            /* ValidateResource already warned; the declared floor stands. */
        }
    }

    /** An `ExternalFieldSchema` for a column only runtime discovery has seen. Types inferred, never asserted. */
    private SchemaForDiscoveredField(name: string, sample: unknown): ExternalFieldSchema {
        return {
            Name: name,
            Label: name,
            Description: 'Discovered at runtime from the Elevate Report API `response.labels` dictionary for this connection.',
            DataType: this.InferType(sample),
            IsRequired: false,
            AllowsNull: true,
            IsUniqueKey: false,
            IsReadOnly: true,
            IsPrimaryKey: false,
            IsForeignKey: false,
        };
    }

    /** Conservative runtime type inference from one observed value. Unknown ⇒ String, never a guessed width. */
    private InferType(sample: unknown): string {
        if (typeof sample === 'boolean') return 'Boolean';
        if (typeof sample === 'number') return Number.isInteger(sample) ? 'Integer' : 'Decimal';
        if (typeof sample === 'string' && /^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2})/.test(sample)) return 'Datetime';
        return 'String';
    }

    // ── Credential resolution ─────────────────────────────────────────────────

    /** Credential record first, connection Configuration second. No inline crypto; nothing is logged. */
    private async LoadCredentials(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
    ): Promise<ElevateCredentials> {
        let fromCredential: ElevateCredentials | null = null;
        if (companyIntegration.CredentialID) {
            try {
                const md = new Metadata();
                const credential = await md.GetEntityObject<MJCredentialEntity>('MJ: Credentials', contextUser);
                const loaded = await credential.Load(companyIntegration.CredentialID);
                if (loaded && credential.Values) fromCredential = this.ParseCredentialJSON(credential.Values);
            } catch {
                // A credential the connection cannot load is a configuration problem, not a crash: the
                // Configuration fallback below still applies and Authenticate reports what is missing.
            }
        }
        const fromConfig = this.ParseCredentialJSON(companyIntegration.Configuration);
        return {
            SiteUrl: fromCredential?.SiteUrl ?? fromConfig?.SiteUrl,
            ApiKey: fromCredential?.ApiKey ?? fromConfig?.ApiKey,
        };
    }

    /**
     * The connection's site ROOT, with a door path removed if one was pasted in with it.
     *
     * `GetBaseURL` returns this verbatim and `JoinURL` then appends the object's own door
     * (`/api/reports`), so a `siteUrl` that already carries the door produced
     * `…/api/reports/api/reports`. That is a 404/405, `ValidateResource` swallows it, and
     * `TestConnection` reports "rejected a minimal query — check the site URL and the API key" —
     * naming two things that are both correct. Observed against a real tenant whose key and every
     * declared resource worked (86,074 ProductRegistration rows) while the connection would not save.
     *
     * The door paths are the ones this connector can append: `/api/reports` (read, and its `/form`
     * variant) and `/api/registrations` (write). Only a TRAILING occurrence is stripped, and only
     * whole path segments, so a site genuinely hosted under a directory of another name is untouched.
     *
     * @param raw The configured value, which may be null/undefined.
     * @returns The trimmed site root with no trailing slash, or '' when nothing was configured.
     */
    private NormalizeSiteUrl(raw: string | null | undefined): string {
        return (raw ?? '')
            .trim()
            .replace(/\/+$/, '')
            .replace(/\/api\/reports\/form$/i, '')
            .replace(/\/api\/(?:reports|registrations)$/i, '')
            .replace(/\/+$/, '');
    }

    /** Extracts the two Elevate credential fields from a credential/Configuration JSON string. */
    private ParseCredentialJSON(json: string | null): ElevateCredentials | null {
        const parsed = this.ParseJSONObject(json);
        if (!parsed) return null;
        return {
            // `endpoint` is appended, NOT prepended: this integration declares CredentialTypeID
            // "API Key with Endpoint", whose schema is {apiKey, endpoint}, so every connection made
            // through the standard credential UI stores the site root under `endpoint`. That key was
            // missing here, so SiteUrl resolved to undefined and Authenticate threw "No Elevate site
            // URL configured" BEFORE any HTTP call — which ValidateResource reported as the door
            // rejecting the query. A correct key and a correct URL failed identically, and the
            // message blamed both. Adding it last keeps an explicitly-set siteUrl authoritative, so
            // this is purely additive for every connection that already works.
            SiteUrl: this.FirstString(parsed, ['siteUrl', 'SiteUrl', 'site_url', 'BaseURL', 'baseURL', 'BaseUrl', 'baseUrl', 'endpoint', 'Endpoint', 'endpointUrl', 'endpointURL']),
            ApiKey: this.FirstString(parsed, ['apiKey', 'ApiKey', 'api_key', 'APIKey', 'key']),
        };
    }

    // ── Small utilities ───────────────────────────────────────────────────────

    /** Merges the credential into the request body. The ONLY place the api_key ever touches the wire. */
    private WithCredential(auth: ElevateAuthContext, body: unknown): Record<string, unknown> {
        const merged: Record<string, unknown> = { api_key: auth.ApiKey };
        const asObject = this.AsObject(body);
        if (asObject) Object.assign(merged, asObject);
        return merged;
    }

    /** Removes any occurrence of the credential from a string before it reaches a log or an error. */
    private Redact(auth: ElevateAuthContext, text: string): string {
        if (!auth.ApiKey) return text;
        return text.split(auth.ApiKey).join('***');
    }

    /** The vendor's message from either observed envelope, or undefined when the body carries no error. */
    private VendorMessage(body: unknown): string | undefined {
        const obj = this.AsObject(body);
        if (!obj) return undefined;
        const error = this.AsObject(obj.error);
        if (error && typeof error.message === 'string') return error.message;
        if (typeof obj.error === 'string' && obj.error.length > 0) return obj.error;
        const messages = this.AsObject(obj.error_messages);
        if (messages) {
            const parts = Object.entries(messages).map(([k, v]) => `${k}: ${String(v)}`);
            return parts.length > 0 ? parts.join('; ') : 'error_messages';
        }
        return undefined;
    }

    /** Pulls the offending column out of the door's own `Field <name> doesn't exist` message. */
    private UnknownFieldFrom(message: string | undefined): string | null {
        if (!message) return null;
        const m = /field\s+([A-Za-z0-9_.]+)\s+does\s*n[o']?t\s+exist/i.exec(message);
        return m ? m[1] : null;
    }

    /** Walks a dotted path into a parsed body. Returns undefined at the first missing/non-object segment. */
    private ReadPath(source: unknown, path: string[]): unknown {
        let cursor: unknown = source;
        for (const segment of path) {
            const asObject = this.AsObject(cursor);
            if (!asObject || !(segment in asObject)) return undefined;
            cursor = asObject[segment];
        }
        return cursor;
    }

    /** Joins a base URL with an API path exactly as declared — no path is invented or normalised away. */
    private JoinURL(baseURL: string, apiPath: string): string {
        const base = baseURL.endsWith('/') ? baseURL.slice(0, -1) : baseURL;
        const path = apiPath.startsWith('/') ? apiPath : `/${apiPath}`;
        return `${base}${path}`;
    }

    /** Path-only view of a URL, for messages that must never carry a query string or a credential. */
    private PathOf(url: string): string {
        try { return new URL(url).pathname; } catch { return url; }
    }

    /** Cache key scoping a per-tenant discovery to one connection + object. */
    private CacheKey(companyIntegration: MJCompanyIntegrationEntity, objectName: string): string {
        return `${companyIntegration.ID}::${objectName}`;
    }

    /** Deterministic ordering so discovery output is byte-stable across passes. */
    private SortedNames(names: Set<string> | undefined): string[] {
        return names ? [...names].sort((a, b) => (a < b ? -1 : a > b ? 1 : 0)) : [];
    }

    /** A narrowing cast to a plain object, or null. */
    private AsObject(value: unknown): Record<string, unknown> | null {
        return value != null && typeof value === 'object' && !Array.isArray(value)
            ? value as Record<string, unknown>
            : null;
    }

    /** First non-empty string value among `keys` on a parsed object. */
    private FirstString(source: Record<string, unknown> | null | undefined, keys: string[]): string | undefined {
        if (!source) return undefined;
        for (const key of keys) {
            const v = source[key];
            if (typeof v === 'string' && v.trim().length > 0) return v.trim();
        }
        return undefined;
    }

    /** A trimmed string from the connection Configuration JSON. */
    private ConfigString(companyIntegration: MJCompanyIntegrationEntity, keys: string[]): string | undefined {
        return this.FirstString(this.ParseJSONObject(companyIntegration.Configuration), keys);
    }

    /** A finite number from the connection Configuration JSON. */
    private ConfigNumber(companyIntegration: MJCompanyIntegrationEntity, keys: string[]): number | undefined {
        const cfg = this.ParseJSONObject(companyIntegration.Configuration);
        if (!cfg) return undefined;
        for (const key of keys) {
            const v = cfg[key];
            const n = typeof v === 'number' ? v : typeof v === 'string' ? Number(v) : NaN;
            if (Number.isFinite(n)) return n;
        }
        return undefined;
    }

    /** Tolerant JSON-object parse; malformed configuration degrades to "absent" rather than crashing a sync. */
    private ParseJSONObject(json: string | null | undefined): Record<string, unknown> | null {
        if (!json || json.trim().length === 0) return null;
        try { return this.AsObject(JSON.parse(json)); } catch { return null; }
    }

    /** `YYYY-MM-DD` for today, in UTC — the granularity the probe partitioned with. */
    private Today(): string {
        return new Date().toISOString().slice(0, 10);
    }

    /** Normalises a watermark/config value to `YYYY-MM-DD`, or null when it is not a usable date. */
    private ToDayString(value: string | null | undefined): string | null {
        if (value == null) return null;
        const trimmed = String(value).trim();
        if (trimmed.length === 0) return null;
        if (/^\d{4}-\d{2}-\d{2}$/.test(trimmed)) return trimmed;
        const parsed = Date.parse(trimmed);
        return Number.isFinite(parsed) ? new Date(parsed).toISOString().slice(0, 10) : null;
    }

    /** `YYYY-MM-DD` + n days, UTC. */
    private AddDays(day: string, n: number): string {
        const base = Date.parse(`${day}T00:00:00.000Z`);
        return new Date(base + n * 86_400_000).toISOString().slice(0, 10);
    }

    /** Whole days between two `YYYY-MM-DD` values. */
    private DayDiff(from: string, to: string): number {
        return Math.round((Date.parse(`${to}T00:00:00.000Z`) - Date.parse(`${from}T00:00:00.000Z`)) / 86_400_000);
    }

    /** The earlier of two `YYYY-MM-DD` values (lexicographic order is chronological for this format). */
    private MinDay(a: string, b: string): string {
        return a <= b ? a : b;
    }

    /** Sleeps, bounded. Only ever reached on a 429/503 with a honoured `Retry-After`. */
    private async Sleep(ms: number): Promise<void> {
        const bounded = Math.max(0, Math.min(MAX_RETRY_AFTER_MS, ms));
        if (bounded === 0) return;
        await new Promise<void>(resolve => setTimeout(resolve, bounded));
    }

    /** An error message safe to log: never carries credential bytes. */
    private SafeMessage(err: unknown): string {
        const raw = err instanceof Error ? err.message : String(err);
        for (const auth of this.authCache.values()) {
            if (auth.ApiKey && raw.includes(auth.ApiKey)) return this.Redact(auth, raw);
        }
        return raw;
    }

    /** Emits a warning at most once per connector lifetime, so the log stays honest rather than noisy. */
    private WarnOnce(key: string, message: string): void {
        if (this.warnedOnce.has(key)) return;
        this.warnedOnce.add(key);
        console.warn(message);
    }
}
