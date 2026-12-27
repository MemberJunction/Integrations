import { RegisterClass } from '@memberjunction/global';
import type { UserInfo } from '@memberjunction/core';
import type { MJCompanyIntegrationEntity } from '@memberjunction/core-entities';
import { IntegrationEngineBase } from '@memberjunction/integration-engine-base';
import {
    BaseIntegrationConnector,
    type ExternalObjectSchema,
    type ExternalFieldSchema,
    type FetchContext,
    type FetchBatchResult,
    type FetchWarning,
    type ExternalRecord,
    type CRUDResult,
    type CreateRecordContext,
    type UpdateRecordContext,
    type DeleteRecordContext,
    type GetRecordContext,
    type SearchContext,
    type SearchResult,
    type SourceSchemaInfo,
    type IntrospectSchemaOptions,
} from '@memberjunction/integration-engine';
import { SalesforceConnector } from '@memberjunction/connector-salesforce';

// ─── Types ────────────────────────────────────────────────────────────

/**
 * Per-IntegrationObject Configuration shape for a Fonteva managed-package object.
 * Authored by the extractor into MJ: Integration Objects.Configuration. Drives the
 * IO-name ↔ backing-sObject mapping and the FDService alternate access path.
 *
 * NOTE: this is NOT a baked catalog — it is the runtime-read shape of the per-IO
 * metadata the connector consults to translate the friendly IO `Name` (e.g.
 * "Assignment") into the real Salesforce sObject API name (e.g.
 * "OrderApi__Assignment__c"). The object/field universe itself comes from
 * DiscoverObjects (live global describe) + the Declared metadata, never from a
 * constant in this file.
 */
interface FontevaObjectConfig {
    /** The real Salesforce sObject API name backing this IO (e.g. OrderApi__Assignment__c). */
    BackingSObject?: string;
    /** Managed-package namespace prefix (OrderApi | EventApi). */
    Namespace?: string;
    /** The FDService wrapper class name (e.g. "Assignment"). */
    FDServiceWrapper?: string;
    /** Access-path routing emitted by the extractor. */
    AccessPath?: {
        /** Which layer is the documented primary read path: "FDService" | "Salesforce". */
        primary?: string;
        /** /services/apexrest/FDService/<Service> — the Apex REST domain service path. */
        fdServicePath?: string;
        /** /services/data/v{version}/sobjects/<sObject> — the Salesforce platform path. */
        salesforceSObjectPath?: string;
        /** The sObject queried by SOQL on the platform layer. */
        soqlObject?: string;
    };
}

/**
 * Parsed view of the integration-level Configuration JSON that the Fonteva
 * connector reads at runtime. Only the fields the connector actually uses are
 * typed; the rest of the (documentation-heavy) Configuration is ignored.
 */
interface FontevaConnectionConfig {
    /** Managed-package namespace prefixes to scope discovery to (lower-cased). Default: ['orderapi','eventapi']. */
    ManagedPackageNamespaces: string[];
    /** Base path for FDService Apex REST domain services. Default: '/services/apexrest/FDService'. */
    FDServiceBasePath: string;
    /**
     * When true, read fetch routes through the FDService Apex REST domain services
     * (SearchRequest filter/sort/limit) instead of the default SOQL platform
     * layer. Default false — the SOQL platform path (reused verbatim from
     * SalesforceConnector) is the proven default; FDService is opt-in per connection.
     */
    UseFDServiceForRead: boolean;
}

/**
 * FDService SearchRequest parameters (restapi.fonteva.io Search Request section).
 * The documented `fields` param is left out on purpose — see `BuildFDServiceSearchParams`.
 */
interface FDServiceSearchParams {
    /** Comma-separated Salesforce Ids to filter by. */
    id?: string;
    /** URL-encoded SOQL WHERE fragment (a.k.a. whereClause). */
    filter?: string;
    /** Comma-separated field API names to sort by. */
    sort?: string;
    /** Sort direction. */
    sorDir?: string;
    /** Max records to return. */
    limit?: number;
}

/**
 * Where a multi-page FDService read has got to, sent to the engine as `NextCursor` and back as
 * `CurrentCursor`. The watermark is returned only with the last page, so what it is computed from travels here.
 */
interface FDServiceCursor {
    /** The Salesforce Id of the last record read. The next page holds only greater Ids. */
    AfterId: string;
    /** The time (epoch ms) this read may not move the watermark past. See `FDServiceWatermark`. */
    Ceiling: number;
    /** The latest change seen so far (epoch ms), as `FDServiceLatestChange` counts it. */
    Latest: number;
    /** Mapped fields no record has carried so far. */
    Missing: string[];
}

// ─── Constants ────────────────────────────────────────────────────────

const DEFAULT_MANAGED_PACKAGE_NAMESPACES = ['orderapi', 'eventapi'];
const DEFAULT_FDSERVICE_BASE_PATH = '/services/apexrest/FDService';

/** The largest offset any time zone has from UTC (+14:00). */
const MAX_UTC_OFFSET_MS = 14 * 60 * 60 * 1000;

/** Page size for an FDService read when the engine gives none. A read without `limit` could not tell a full page from the end. */
const DEFAULT_FDSERVICE_PAGE_SIZE = 200;

/** How far before the start of a multi-page FDService read its watermark stays, for clock differences and open transactions. */
const FDSERVICE_SCAN_MARGIN_MS = 5 * 60 * 1000;

// ─── FontevaConnector ──────────────────────────────────────────────────

/**
 * Fonteva AMS connector.
 *
 * Fonteva is a Salesforce **managed package** (the OrderApi__ and EventApi__
 * namespaces), so it rides the core Salesforce REST infrastructure verbatim.
 * This connector therefore COMPOSES on {@link SalesforceConnector}, reusing —
 * unchanged — its:
 *   - Salesforce OAuth2 bearer authentication (JWT-bearer / client-credentials),
 *   - global describe object discovery (`/services/data/vXX/sobjects/`),
 *   - per-object `/describe` field discovery,
 *   - SOQL incremental fetch with `nextRecordsUrl` cursor pagination,
 *   - `SystemModstamp` watermark incremental sync,
 *   - generic sObject CRUD (POST/PATCH/DELETE) and the `BuildCreatedResult`
 *     loud-fail-on-empty-ID write contract.
 *
 * The Fonteva-specific layer added here is intentionally thin:
 *   1. **Namespace scoping** — `DiscoverObjects` filters the inherited Salesforce
 *      global describe down to the managed-package namespaces (OrderApi__ /
 *      EventApi__), so the connector surfaces ONLY Fonteva AMS objects (the
 *      standard SF CRM objects are the SalesforceConnector's job).
 *   2. **IO-name ↔ backing-sObject translation** — the friendly IO `Name`
 *      ("Assignment") is mapped to its real sObject API name
 *      ("OrderApi__Assignment__c", read from the IO's Configuration) before
 *      every inherited Salesforce operation, and the returned records'
 *      `ObjectType` is rewritten back to the IO name for engine identity.
 *   3. **FDService domain services** — the `/services/apexrest/FDService/*` Apex
 *      REST services are wired as an opt-in read path with the documented
 *      SearchRequest filter/sort/limit query params.
 *
 * Discovery is the live global-describe MECHANISM (no baked catalog); the object
 * universe is Declared (docs) + Discovered (runtime describe). Writes use the
 * inherited generic sObject CRUD; FDService write shapes are not idiosyncratic
 * enough to warrant overriding the sObject write path (the metadata routes all
 * writes through the platform sObject endpoints).
 */
@RegisterClass(BaseIntegrationConnector, '@memberjunction/connector-fonteva')
export class FontevaConnector extends SalesforceConnector {

    private _fontevaConfig: FontevaConnectionConfig | null = null;
    /** Whether this instance has read anything through FDService. See {@link MonotonicWatermark}. */
    private readFDService = false;

    // ─── Identity (three-way invariant) ──────────────────────────────

    public override get IntegrationName(): string { return 'Fonteva'; }

    /**
     * AUTHORITATIVE discovery (inherited rationale): the scoped global describe
     * enumerates the COMPLETE set of Fonteva managed-package objects the
     * credentials expose, so absence in a refresh genuinely means the object was
     * removed and the engine may safely deactivate it. Kept explicit so the
     * Fonteva-scoped filter doesn't quietly inherit a non-authoritative default.
     */
    public override get DiscoveryIsAuthoritative(): boolean { return true; }

    /**
     * Makes the engine save the watermark an FDService read returns. By default it saves the time a full sync
     * FINISHED instead, which would skip every record that changed behind the read while later pages were read.
     *
     * The engine asks once per object, after its last page, and does not say which object. An instance lives for
     * one run and may read other objects through SOQL, so this turns true with the first FDService read and stays
     * true. A SOQL object finished after that saves the latest change it read (`SystemModstamp`) instead of the
     * finish time. That is never later than what was read, so it can repeat records but not skip any. A
     * connection without FDService reads keeps the engine's default.
     */
    public override get MonotonicWatermark(): boolean { return this.readFDService; }

    // ─── Config ──────────────────────────────────────────────────────

    /**
     * Parses the integration-level Configuration JSON for the Fonteva-specific
     * knobs (managed-package namespaces, FDService base path, opt-in FDService
     * read). Tolerant of missing/invalid Configuration — falls back to documented
     * defaults so a freshly-seeded integration works without extra config.
     */
    private GetFontevaConfig(companyIntegration: MJCompanyIntegrationEntity): FontevaConnectionConfig {
        if (this._fontevaConfig) return this._fontevaConfig;

        const defaults: FontevaConnectionConfig = {
            ManagedPackageNamespaces: [...DEFAULT_MANAGED_PACKAGE_NAMESPACES],
            FDServiceBasePath: DEFAULT_FDSERVICE_BASE_PATH,
            UseFDServiceForRead: false,
        };

        const raw = companyIntegration.Configuration;
        if (!raw) {
            this._fontevaConfig = defaults;
            return defaults;
        }

        try {
            const parsed = JSON.parse(raw) as Record<string, unknown>;
            const namespaces = Array.isArray(parsed['ManagedPackageNamespaces'])
                ? (parsed['ManagedPackageNamespaces'] as unknown[])
                    .filter((n): n is string => typeof n === 'string')
                    .map(n => n.toLowerCase())
                : defaults.ManagedPackageNamespaces;
            const fdBasePath = typeof parsed['FDServiceBasePath'] === 'string'
                ? parsed['FDServiceBasePath'] as string
                : defaults.FDServiceBasePath;
            const useFDService = parsed['UseFDServiceForRead'] === true;

            this._fontevaConfig = {
                ManagedPackageNamespaces: namespaces.length > 0 ? namespaces : defaults.ManagedPackageNamespaces,
                FDServiceBasePath: fdBasePath,
                UseFDServiceForRead: useFDService,
            };
        } catch {
            this._fontevaConfig = defaults;
        }
        return this._fontevaConfig;
    }

    // ─── Discovery (scoped to the managed-package namespaces) ────────

    /**
     * Discovers Fonteva objects by reusing the inherited Salesforce global
     * describe and filtering it to the managed-package namespaces. NO baked
     * catalog — the list comes entirely from the live `/sobjects/` describe; this
     * method only scopes it and presents the friendly (namespace-stripped) IO name.
     */
    public override async DiscoverObjects(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<ExternalObjectSchema[]> {
        const cfg = this.GetFontevaConfig(companyIntegration);
        const all = await super.DiscoverObjects(companyIntegration, contextUser);
        const sObjectToIOName = this.BuildBackingSObjectReverseMap(companyIntegration);

        return all
            .filter(o => this.IsInManagedPackage(o.Name, cfg.ManagedPackageNamespaces))
            .map(o => ({
                ...o,
                // Prefer the DECLARED IO name whose Configuration.BackingSObject matches this sObject —
                // this lets IOs whose name diverges from the mechanical derivation map correctly
                // (Term → OrderApi__Renewal__c, EventChatterGroup → EventApi__Event_Chatter_Groups__c).
                // Fall back to the mechanical namespace-strip + PascalCase when no declared mapping exists
                // (a genuinely Discovered object the metadata doesn't yet name).
                Name: sObjectToIOName.get(o.Name.toLowerCase()) ?? this.SObjectToFriendlyName(o.Name),
            }));
    }

    /**
     * Builds a reverse map (lower-cased backing sObject API name → declared IO Name) from the
     * loaded metadata — the inverse of {@link ResolveBackingSObject}. Used at discovery time so a
     * discovered sObject resolves to the IO the metadata actually declares for it, instead of a
     * mechanically-derived name that may not round-trip (singular/plural, wrapper-vs-sObject renames).
     * Returns an empty map when the engine cache isn't populated (e.g. unit tests) — callers then
     * fall back to {@link SObjectToFriendlyName}.
     */
    private BuildBackingSObjectReverseMap(companyIntegration: MJCompanyIntegrationEntity): Map<string, string> {
        const map = new Map<string, string>();
        try {
            const ios = IntegrationEngineBase.Instance.IntegrationObjects.filter(
                io => io.IntegrationID === companyIntegration.IntegrationID
            );
            for (const io of ios) {
                if (!io.Configuration) continue;
                try {
                    const objCfg = JSON.parse(io.Configuration) as FontevaObjectConfig;
                    if (objCfg.BackingSObject) map.set(objCfg.BackingSObject.toLowerCase(), io.Name);
                } catch { /* unparseable Configuration — skip this IO */ }
            }
        } catch { /* engine cache unavailable — caller falls back to mechanical derivation */ }
        return map;
    }

    /**
     * Discovers fields for a Fonteva object. Translates the friendly IO name back
     * to its backing sObject API name, then reuses the inherited Salesforce
     * `/describe` field discovery verbatim.
     */
    public override async DiscoverFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo
    ): Promise<ExternalFieldSchema[]> {
        const sObject = this.ResolveBackingSObject(companyIntegration, objectName);
        return super.DiscoverFields(companyIntegration, sObject, contextUser);
    }

    /**
     * Full schema introspection scoped to the managed-package namespaces. Defers
     * entirely to the inherited Salesforce introspection (which calls
     * DiscoverObjects — overridden here to scope — then `/describe`s each), but
     * re-resolves any caller-supplied ObjectNames (friendly IO names) to their
     * backing sObjects so the inherited describe loop targets real sObjects.
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo,
        options?: IntrospectSchemaOptions
    ): Promise<SourceSchemaInfo> {
        if (options?.ObjectNames && options.ObjectNames.length > 0) {
            const resolved = options.ObjectNames.map(n => this.ResolveBackingSObject(companyIntegration, n));
            return super.IntrospectSchema(companyIntegration, contextUser, { ...options, ObjectNames: resolved });
        }
        return super.IntrospectSchema(companyIntegration, contextUser, options);
    }

    // ─── Fetch (SOQL platform layer reused; FDService opt-in) ────────

    /**
     * Fetches changed records. Default path reuses the inherited Salesforce SOQL
     * incremental fetch (SystemModstamp watermark + nextRecordsUrl cursor)
     * verbatim, with the IO name translated to its backing sObject. When the
     * connection opts into FDService reads (`UseFDServiceForRead`), routes through
     * the FDService Apex REST domain service instead.
     */
    public override async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        const cfg = this.GetFontevaConfig(ctx.CompanyIntegration);
        const ioName = ctx.ObjectName;
        const objCfg = this.GetObjectConfig(ctx.CompanyIntegration, ioName);

        if (cfg.UseFDServiceForRead && objCfg?.AccessPath?.fdServicePath) {
            this.readFDService = true;
            const batch = await this.FetchViaFDService(ctx, objCfg, cfg);
            return this.RewriteObjectType(batch, ioName);
        }

        const sObject = objCfg?.BackingSObject ?? this.ResolveBackingSObject(ctx.CompanyIntegration, ioName);
        const batch = await super.FetchChanges({ ...ctx, ObjectName: sObject });
        return this.RewriteObjectType(batch, ioName);
    }

    // ─── CRUD (generic sObject path reused; IO name → sObject) ───────

    public override async CreateRecord(ctx: CreateRecordContext): Promise<CRUDResult> {
        const sObject = this.ResolveBackingSObject(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ObjectName);
        return super.CreateRecord({ ...ctx, ObjectName: sObject });
    }

    public override async UpdateRecord(ctx: UpdateRecordContext): Promise<CRUDResult> {
        const sObject = this.ResolveBackingSObject(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ObjectName);
        return super.UpdateRecord({ ...ctx, ObjectName: sObject });
    }

    public override async DeleteRecord(ctx: DeleteRecordContext): Promise<CRUDResult> {
        const sObject = this.ResolveBackingSObject(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ObjectName);
        return super.DeleteRecord({ ...ctx, ObjectName: sObject });
    }

    public override async GetRecord(ctx: GetRecordContext): Promise<ExternalRecord | null> {
        const sObject = this.ResolveBackingSObject(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ObjectName);
        const record = await super.GetRecord({ ...ctx, ObjectName: sObject });
        if (record) record.ObjectType = ctx.ObjectName;
        return record;
    }

    public override async SearchRecords(ctx: SearchContext): Promise<SearchResult> {
        const sObject = this.ResolveBackingSObject(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ObjectName);
        const result = await super.SearchRecords({ ...ctx, ObjectName: sObject });
        for (const r of result.Records) r.ObjectType = ctx.ObjectName;
        return result;
    }

    // ─── FDService Apex REST domain services ─────────────────────────

    /**
     * Reads one page of records through a Fonteva FDService Apex REST domain service using the
     * documented SearchRequest parameters (filter / sort / limit). FDService returns the wrapper
     * records (camelCase properties) under `data`, with the universal `id` property carrying the
     * Salesforce Id.
     *
     * FDService documents no page token or offset, so the read pages on the Salesforce Id: records are
     * sorted by Id and each page asks for Ids after the last one read, beside the unchanged watermark
     * filter. The change time cannot be the page key: it is not unique, and the documented responses carry
     * only a `LastModifiedDate` without a time zone, which is not the `SystemModstamp` a filter compares.
     *
     * A full page means there may be more, so it returns `HasMore`. The watermark comes with the last page only.
     */
    private async FetchViaFDService(
        ctx: FetchContext,
        objCfg: FontevaObjectConfig,
        cfg: FontevaConnectionConfig
    ): Promise<FetchBatchResult> {
        const cursor = this.ParseFDServiceCursor(ctx.CurrentCursor, ctx.ObjectName);
        const auth = await this.AuthenticateForFonteva(ctx.CompanyIntegration, ctx.ContextUser);
        const servicePath = objCfg.AccessPath?.fdServicePath ?? this.BuildFDServicePath(cfg, objCfg);

        const limit = ctx.BatchSize > 0 ? ctx.BatchSize : DEFAULT_FDSERVICE_PAGE_SIZE;
        const query = this.EncodeFDServiceParams(this.BuildFDServiceSearchParams(ctx.WatermarkValue, limit, cursor));
        const url = `${this.FontevaApiBase(auth)}${servicePath}?${query}`;

        const startedAt = Date.now();
        const response = await this.MakeFontevaRequest(auth, url, 'GET', this.FontevaHeaders(auth));
        if (response.Status < 200 || response.Status >= 300) {
            throw new Error(`Fonteva FDService GET ${url} returned HTTP ${response.Status}: ${this.PreviewFonteva(response.Body)}`);
        }

        const records = response.Status === 204 ? [] : this.ParseFDServiceRecords(response.Body, ctx.ObjectName);
        const hasMore = records.length >= limit;
        if (cursor || hasMore) this.AssertFDServicePageOrder(records, cursor?.AfterId, ctx.ObjectName);

        const latest = this.FDServiceLatestChange(records, cursor?.Latest ?? null);
        const missing = this.FDServiceMissingFields(ctx.RequestedSourceFields, records, cursor);
        if (hasMore) {
            const next = this.NextFDServiceCursor(records, latest, missing, cursor?.Ceiling ?? this.FDServiceScanCeiling(startedAt, response.Headers), ctx.ObjectName);
            return { Records: records, HasMore: true, NextCursor: JSON.stringify(next) };
        }

        const newWatermark = this.FDServiceWatermark(latest, cursor?.Ceiling ?? null, ctx.WatermarkValue);
        const anyRead = cursor !== null || records.length > 0;
        const warnings = anyRead ? this.FDServiceWarnings(ctx.ObjectName, missing, newWatermark) : [];
        return {
            Records: records,
            HasMore: false,
            NewWatermarkValue: newWatermark ?? undefined,
            ...(warnings.length > 0 ? { Warnings: warnings } : {}),
        };
    }

    /** Reads back a cursor this connector issued, or null on the first page. Throws on anything else, because restarting or guessing could lose records. */
    private ParseFDServiceCursor(raw: string | undefined, objectName: string): FDServiceCursor | null {
        if (!raw) return null;
        let parsed: unknown = null;
        try { parsed = JSON.parse(raw); } catch { /* reported below */ }
        if (this.IsPlainObject(parsed)) {
            const { AfterId, Ceiling, Latest, Missing } = parsed;
            if (typeof AfterId === 'string' && this.IsFilterSafeId(AfterId) && typeof Ceiling === 'number' && typeof Latest === 'number' && Array.isArray(Missing)) {
                return { AfterId, Ceiling, Latest, Missing: Missing.filter((m): m is string => typeof m === 'string') };
            }
        }
        throw new Error(`Fonteva FDService cannot continue reading "${objectName}": the page cursor is not one this connector issued (${raw.slice(0, 200)})`);
    }

    /**
     * The cursor for the page after a full one. Throws when the read cannot continue safely: the last Id cannot
     * go in a filter, or no record so far has a change time. In the second case the read would end without a
     * watermark, and the engine would then save the time it finished, skipping every change made while it ran.
     */
    private NextFDServiceCursor(records: ExternalRecord[], latest: number | null, missing: string[], ceiling: number, objectName: string): FDServiceCursor {
        const afterId = records[records.length - 1].ExternalID;
        if (!this.IsFilterSafeId(afterId)) {
            throw new Error(`Fonteva FDService returned a full page of "${objectName}" ending in "${afterId}", which is not a Salesforce Id, so the rest of the records cannot be read`);
        }
        if (latest === null) {
            throw new Error(`Fonteva FDService returned a full page of ${records.length} "${objectName}" record(s) and none carries SystemModstamp or LastModifiedDate, so changes made while the remaining pages are read could not be tracked. Set UseFDServiceForRead to false to read this connection through SOQL.`);
        }
        return { AfterId: afterId, Ceiling: ceiling, Latest: latest, Missing: missing };
    }

    private IsFilterSafeId(id: string): boolean {
        return /^[A-Za-z0-9]+$/.test(id);
    }

    /**
     * Throws unless a page is sorted by Id and holds only Ids after the cursor. A service that ignored `sort` or
     * `filter` would otherwise make the read skip records, or repeat the same page. Salesforce sorts Ids by
     * character code; the last three characters of an 18-character Id are only a checksum of the first 15.
     */
    private AssertFDServicePageOrder(records: ExternalRecord[], afterId: string | undefined, objectName: string): void {
        let previous = afterId?.slice(0, 15);
        for (const { ExternalID } of records) {
            const id = ExternalID.slice(0, 15);
            if (previous !== undefined && id <= previous) {
                throw new Error(`Fonteva FDService returned "${objectName}" records out of Id order (${ExternalID} after ${previous}), so paging through them would lose records. Set UseFDServiceForRead to false to read this connection through SOQL.`);
            }
            previous = id;
        }
    }

    /** The latest time a multi-page read may save as its watermark: when it started, by the earlier of this machine's clock and the server's, less a margin. */
    private FDServiceScanCeiling(startedAt: number, headers: Record<string, string> | undefined): number {
        const serverTime = Date.parse(headers?.['date'] ?? '');
        return (Number.isNaN(serverTime) ? startedAt : Math.min(startedAt, serverTime)) - FDSERVICE_SCAN_MARGIN_MS;
    }

    /**
     * Builds the SearchRequest params for one page (watermark and page cursor → filter).
     *
     * `ctx.RequestedSourceFields` is deliberately NOT sent. The vendor documents `fields` only as a way
     * "to reduce the number of fields that are returned", so sending the mapped fields would drop `id`
     * (ExternalID), `SystemModstamp` (watermark) and every unmapped column (CustomOverflow). Merging them
     * with the declared fields does not work either: `fields` takes Salesforce API names
     * (`OrderApi__Is_Posted__c`), while the declared and mapped names for this path are the camelCase
     * wrapper names FDService returns (`isPosted`), and a merged list would still hide columns the
     * metadata does not know about. Leaving `fields` off keeps the service's full response.
     */
    private BuildFDServiceSearchParams(watermark: string | null, limit: number, cursor: FDServiceCursor | null): FDServiceSearchParams {
        const filters: string[] = [];
        if (watermark) filters.push(`SystemModstamp >= ${this.FormatFDServiceDateTime(watermark)}`);
        if (cursor) filters.push(`Id > '${cursor.AfterId}'`);
        return {
            limit,
            sort: 'Id',
            sorDir: 'ASC',
            ...(filters.length > 0 ? { filter: filters.join(' AND ') } : {}),
        };
    }

    private EncodeFDServiceParams(params: FDServiceSearchParams): string {
        const usp = new URLSearchParams();
        if (params.id) usp.set('id', params.id);
        if (params.filter) usp.set('filter', params.filter);
        if (params.sort) usp.set('sort', params.sort);
        if (params.sorDir) usp.set('sorDir', params.sorDir);
        if (params.limit != null) usp.set('limit', String(params.limit));
        return usp.toString();
    }

    private FormatFDServiceDateTime(value: string): string {
        return value.includes('T') ? value : `${value}T00:00:00.000Z`;
    }

    /**
     * Parses an FDService response into ExternalRecords. The documented envelope is
     * `{ statusMessage, statusCode, metadata, errors, errorMap, data: [...] }`; a
     * `records` array and a bare array are accepted too. Preserves the FULL record into
     * Fields for custom-column capture — no narrow projection.
     *
     * Throws when the envelope reports an error, or when no record list can be found in
     * it: reading either as "zero records" would look like a clean, empty sync. Throws too when
     * any row is an error or has no Id, because accepting the rest would move the watermark past it.
     */
    private ParseFDServiceRecords(body: unknown, objectType: string): ExternalRecord[] {
        const failure = this.FDServiceFailure(body);
        if (failure) throw new Error(`Fonteva FDService reported an error for "${objectType}": ${failure}`);
        const list = this.FDServiceRecordList(body);
        if (!list) {
            throw new Error(`Fonteva FDService returned an unrecognized response for "${objectType}" (expected a list under "data" or "records"): ${this.PreviewFonteva(body)}`);
        }
        return list.map((raw, index) => {
            const stamp = this.FDServiceModifiedAt(raw);
            return {
                ExternalID: this.RequireFDServiceId(raw, index, objectType),
                ObjectType: objectType,
                Fields: { ...raw }, // full record pass-through (custom-column capture contract)
                ModifiedAt: stamp ? new Date(stamp.Time) : undefined,
            };
        });
    }

    /** The Salesforce Id of one returned row. Throws when the row is an error or carries no Id. */
    private RequireFDServiceId(raw: Record<string, unknown>, index: number, objectType: string): string {
        if (['errorCode', 'error', 'errors'].some(key => this.HasContent(raw[key]))) {
            throw new Error(`Fonteva FDService returned an error in place of "${objectType}" record ${index + 1}: ${this.PreviewFonteva(raw)}`);
        }
        const id = [raw['id'], raw['Id']].find((v): v is string => typeof v === 'string' && v.trim() !== '');
        if (id === undefined) {
            throw new Error(`Fonteva FDService returned "${objectType}" record ${index + 1} without an Id: ${this.PreviewFonteva(raw)}`);
        }
        return id.trim();
    }

    /** The record list in an FDService response, or null when there is none. A populated list wins over an empty one. */
    private FDServiceRecordList(body: unknown): Record<string, unknown>[] | null {
        const candidates = Array.isArray(body)
            ? [body]
            : this.IsPlainObject(body) ? [body['data'], body['records']].filter((v): v is unknown[] => Array.isArray(v)) : [];
        const list = candidates.find(c => c.length > 0) ?? candidates[0];
        if (!list || !list.every((item): item is Record<string, unknown> => this.IsPlainObject(item))) return null;
        return list;
    }

    /** What an HTTP 200 FDService response says went wrong, or null when it reports no error. */
    private FDServiceFailure(body: unknown): string | null {
        if (Array.isArray(body)) {
            // Salesforce's own error shape: [{ errorCode, message }].
            const isErrorList = body.length > 0
                && body.every(item => this.IsPlainObject(item) && 'errorCode' in item && !('id' in item) && !('Id' in item));
            return isErrorList ? this.PreviewFonteva(body) : null;
        }
        if (!this.IsPlainObject(body)) return null;
        const reported = [body['errors'], body['error'], body['errorMap']].filter(v => this.HasContent(v));
        const failed = body['success'] === false || Number(body['statusCode'] ?? 0) >= 400;
        if (reported.length === 0 && !failed) return null;
        const details = [...reported, body['statusCode'], body['statusMessage'], body['message']].filter(v => this.HasContent(v));
        return details.length > 0 ? details.map(d => this.PreviewFonteva(d)).join('; ') : 'success = false';
    }

    private HasContent(value: unknown): boolean {
        if (value === null || value === undefined || value === false || value === '') return false;
        if (Array.isArray(value)) return value.length > 0;
        return typeof value === 'object' ? Object.keys(value).length > 0 : true;
    }

    private IsPlainObject(value: unknown): value is Record<string, unknown> {
        return typeof value === 'object' && value !== null && !Array.isArray(value);
    }

    /**
     * When a wrapper record last changed: `SystemModstamp`, else `LastModifiedDate`. The documented
     * Get Orders response carries only the latter, and the wrappers return either casing, often null.
     *
     * Fonteva documents the value as `2022-10-19 03:19:11`, without a time zone. It is read as UTC, never
     * in this machine's own zone, and `Zoneless` tells the watermark that the true instant is uncertain.
     */
    private FDServiceModifiedAt(raw: Record<string, unknown>): { Time: number; Zoneless: boolean } | null {
        for (const key of ['SystemModstamp', 'systemModstamp', 'LastModifiedDate', 'lastModifiedDate']) {
            const value = raw[key];
            if (typeof value !== 'string' || value.trim() === '') continue;
            const text = value.trim();
            const zoneless = /^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2}(\.\d+)?)?$/.test(text);
            const time = new Date(zoneless ? `${text.replace(' ', 'T')}Z` : text).getTime();
            if (!Number.isNaN(time)) return { Time: time, Zoneless: zoneless };
        }
        return null;
    }

    /**
     * The latest change in a page or before it, +1ms so the next `>=` filter excludes the boundary cluster
     * (mirrors the SOQL path). A time without a zone counts as up to 14 hours earlier (the largest UTC
     * offset), which re-reads a few records instead of skipping changes. Null when nothing carries a time.
     */
    private FDServiceLatestChange(records: ExternalRecord[], previous: number | null): number | null {
        let latest = previous;
        for (const record of records) {
            const stamp = this.FDServiceModifiedAt(record.Fields);
            if (!stamp) continue;
            const time = stamp.Zoneless ? stamp.Time - MAX_UTC_OFFSET_MS : stamp.Time + 1;
            latest = latest === null ? time : Math.max(latest, time);
        }
        return latest;
    }

    /**
     * The next watermark: the latest change seen, but never past the ceiling of a multi-page read. Such a read
     * is in Id order, so a record can change after its page was read while a later page shows a newer change;
     * staying before the start of the read makes the next sync pick the first change up. `LastModifiedDate` is
     * never later than the `SystemModstamp` the filter uses, so the result can fall before `current`; the
     * watermark never moves back for that.
     */
    private FDServiceWatermark(latest: number | null, ceiling: number | null, current: string | null): string | null {
        if (latest === null) return null;
        const next = ceiling === null ? latest : Math.min(latest, ceiling);
        const currentTime = current ? new Date(this.FormatFDServiceDateTime(current)).getTime() : NaN;
        return current && currentTime >= next ? current : new Date(next).toISOString();
    }

    /** The mapped fields that no record of this read has carried so far. */
    private FDServiceMissingFields(requested: string[] | undefined, records: ExternalRecord[], cursor: FDServiceCursor | null): string[] {
        const candidates = cursor?.Missing ?? [...new Set((requested ?? []).map(f => f.trim()))].filter(name => name !== '');
        return candidates.filter(name => !records.some(r => this.CarriesField(r.Fields, name)));
    }

    /** Diagnostics for what a finished FDService read could not deliver. */
    private FDServiceWarnings(objectName: string, missing: string[], newWatermark: string | null): FetchWarning[] {
        const warnings: FetchWarning[] = [];
        if (missing.length > 0) {
            warnings.push({
                Code: 'FDSERVICE_FIELDS_MISSING',
                Message: `FDService does not return mapped field(s) ${missing.join(', ')} for "${objectName}", so they stay empty. If they are Salesforce or custom fields, set UseFDServiceForRead to false to read this connection through SOQL.`,
                Data: { object: objectName, fields: missing },
            });
        }
        if (newWatermark === null) {
            warnings.push({
                Code: 'FDSERVICE_NO_WATERMARK',
                Message: `No "${objectName}" record FDService returned carries SystemModstamp or LastModifiedDate, so this read cannot tell how far it got. Set UseFDServiceForRead to false to sync incrementally through SOQL.`,
                Data: { object: objectName },
            });
        }
        return warnings;
    }

    /**
     * Whether a wrapper record supplies a mapped field. Names match exactly, as the engine reads them. The
     * engine flattens nested objects to `parent_child`, so a mapped `parent_child` counts as supplied when
     * the record has that child, or when `parent` is null and so has no children to show.
     */
    private CarriesField(fields: Record<string, unknown>, name: string): boolean {
        if (name in fields) return true;
        return Object.entries(fields).some(([key, value]) => {
            if (!name.startsWith(`${key}_`)) return false;
            return value === null || (this.IsPlainObject(value) && this.CarriesField(value, name.slice(key.length + 1)));
        });
    }

    private BuildFDServicePath(cfg: FontevaConnectionConfig, objCfg: FontevaObjectConfig): string {
        const wrapper = objCfg.FDServiceWrapper ?? 'Order';
        return `${cfg.FDServiceBasePath}/${wrapper}Service`;
    }

    // ─── Backing-sObject resolution ──────────────────────────────────

    /**
     * Resolves the friendly IO `Name` to its backing Salesforce sObject API name.
     * Reads the IO's Configuration.BackingSObject from the engine cache; falls
     * back to a namespace-prefixed PascalSnake derivation when metadata isn't
     * loaded (e.g. unit tests) or the IO already IS a fully-qualified sObject.
     */
    private ResolveBackingSObject(companyIntegration: MJCompanyIntegrationEntity, ioName: string): string {
        const objCfg = this.GetObjectConfig(companyIntegration, ioName);
        if (objCfg?.BackingSObject) return objCfg.BackingSObject;
        // Already a fully-qualified managed-package sObject — pass through unchanged.
        if (/__c$/i.test(ioName)) return ioName;
        return ioName; // best-effort: unmapped name used verbatim (describe will surface a clear error)
    }

    /** Reads + parses the per-IO Configuration from the engine cache. Returns null if unavailable. */
    private GetObjectConfig(companyIntegration: MJCompanyIntegrationEntity, ioName: string): FontevaObjectConfig | null {
        try {
            const obj = IntegrationEngineBase.Instance.GetIntegrationObject(companyIntegration.IntegrationID, ioName);
            if (!obj?.Configuration) return null;
            return JSON.parse(obj.Configuration) as FontevaObjectConfig;
        } catch {
            return null;
        }
    }

    // ─── Namespace + name helpers ────────────────────────────────────

    private IsInManagedPackage(sObjectName: string, namespaces: string[]): boolean {
        const lower = sObjectName.toLowerCase();
        return namespaces.some(ns => lower.startsWith(`${ns}__`));
    }

    /**
     * Presents a managed-package sObject API name as a friendly IO name by
     * stripping the namespace prefix and the `__c` suffix and PascalCasing the
     * snake segments (e.g. OrderApi__Sales_Order_Line__c → SalesOrderLine).
     */
    private SObjectToFriendlyName(sObjectName: string): string {
        const withoutNamespace = sObjectName.replace(/^[A-Za-z]+__/i, '');
        const withoutSuffix = withoutNamespace.replace(/__c$/i, '');
        return withoutSuffix
            .split('_')
            .filter(seg => seg.length > 0)
            .map(seg => seg.charAt(0).toUpperCase() + seg.slice(1))
            .join('');
    }

    /** Rewrites a fetch batch's record ObjectType from the backing sObject back to the IO name. */
    private RewriteObjectType(batch: FetchBatchResult, ioName: string): FetchBatchResult {
        for (const r of batch.Records) r.ObjectType = ioName;
        return batch;
    }

    // ─── Reuse-friendly thin wrappers over inherited protected helpers ──
    // SalesforceConnector exposes Authenticate / BuildHeaders / MakeHTTPRequest /
    // GetBaseURL as protected; these named wrappers keep the FDService code paths
    // readable and route ALL FDService HTTP through the same auth + mock-redirect
    // surface the inherited SOQL path uses (so FDService is mock-testable too).

    private async AuthenticateForFonteva(companyIntegration: MJCompanyIntegrationEntity, contextUser: UserInfo) {
        return this.Authenticate(companyIntegration, contextUser);
    }

    private FontevaHeaders(auth: Awaited<ReturnType<FontevaConnector['AuthenticateForFonteva']>>): Record<string, string> {
        return this.BuildHeaders(auth);
    }

    private async MakeFontevaRequest(
        auth: Awaited<ReturnType<FontevaConnector['AuthenticateForFonteva']>>,
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown
    ) {
        return this.MakeHTTPRequest(auth, url, method, headers, body);
    }

    private FontevaApiBase(auth: Awaited<ReturnType<FontevaConnector['AuthenticateForFonteva']>>): string {
        return this.GetBaseURL(auth.CompanyIntegration, auth);
    }

    private PreviewFonteva(body: unknown): string {
        if (typeof body === 'string') return body.slice(0, 500);
        try { return JSON.stringify(body).slice(0, 500); } catch { return String(body); }
    }
}

/** Tree-shaking prevention: referenced from index.ts so the @RegisterClass survives bundling. */
export function LoadFontevaConnector(): void { /* no-op */ }
