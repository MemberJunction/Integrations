import { RegisterClass } from '@memberjunction/global';
import { Metadata, type IMetadataProvider, type UserInfo } from '@memberjunction/core';
import type { MJCompanyIntegrationEntity, MJCredentialEntity } from '@memberjunction/core-entities';
import {
    BaseIntegrationConnector,
    type ConnectionTestResult,
    type ExternalFieldSchema,
    type ExternalObjectSchema,
    type ExternalRecord,
    type FetchBatchResult,
    type FetchContext,
    type FetchWarning,
    type IntegrationObjectInfo,
    type SourceObjectInfo,
    type SourceSchemaInfo,
} from '@memberjunction/integration-engine';
import { mergeDeclaredWithSampledFields } from '@memberjunction/connector-schema-merge';
import {
    AdaptiveAuthProvider,
    parseAdaptiveConnectionConfig,
    parseAdaptiveCredentials,
    type AdaptiveConnectionConfig,
    type AdaptiveCredentials,
} from './AdaptiveAuth.js';
import {
    ADAPTIVE_CATALOG_OBJECTS,
    MODELED_SHEET_PREFIX,
    getAdaptiveCatalogObject,
    toExternalFieldSchema,
    toIntegrationObjectInfo,
} from './AdaptiveCatalog.js';
import {
    buildExternalID,
    escapeXml,
    isAdaptivePermissionError,
    parseAdaptiveBoolean,
    parseAdaptiveInteger,
    parseAdaptiveResponse,
    parseCsvRaw,
    type XmlNode,
} from './AdaptiveXml.js';

interface SampleAwareFetchContext extends FetchContext {
    IsDiscoverySample?: boolean;
    SampleTargetRecords?: number;
    DeadlineMs?: number;
}

interface ExtendedFetchBatchResult extends FetchBatchResult {
    SourceTotalRecords?: number;
}

interface AccountRootRef {
    code: string;
    isAssumption: boolean;
    includeDescendants: boolean;
}

interface AccountDataCursor {
    versionName: string | null;
    accountCode: string | null;
    rowOffset: number;
    emitted: number;
    incomplete: boolean;
}

interface ModeledSheetCursor {
    versionName: string | null;
    rowOffset: number;
    emitted: number;
    incomplete: boolean;
}

interface VersionDescriptor {
    name: string;
    type: string;
    isVirtual: boolean;
    isDefaultVersion: boolean;
}

interface CachedPlanContext {
    versionsExpiresAtMs: number;
    versions: VersionDescriptor[] | null;
    accountRootsExpiresAtMs: number;
    accountRoots: AccountRootRef[] | null;
}

interface CachedRecordPage {
    expiresAtMs: number;
    records: ExternalRecord[];
    sourceTotal?: number;
    truncated?: boolean;
}

const PLAN_CONTEXT_TTL_MS = 5 * 60 * 1000;
const INTROSPECT_CONCURRENCY = 4;

/**
 * Workday Adaptive Planning connector over the XML Web Services API (v40).
 * Supports Native credentials and Workday OAuth 2.0 JWT Bearer authentication,
 * read-only metadata sync, raw-shape AccountData export, and dynamic ModeledSheet sync.
 */
@RegisterClass(BaseIntegrationConnector, '@memberjunction/connector-adaptive')
@RegisterClass(BaseIntegrationConnector, 'AdaptiveConnector')
export class AdaptiveConnector extends BaseIntegrationConnector {
    private readonly authCache = new Map<string, AdaptiveAuthProvider>();
    private readonly planContextCache = new Map<string, CachedPlanContext>();
    private readonly metadataPageCache = new Map<string, CachedRecordPage>();
    private readonly dataSliceCache = new Map<string, CachedRecordPage>();

    public override get IntegrationName(): string {
        return 'Adaptive';
    }

    public override StableOrderingKey(_objectName: string): string | null {
        return null;
    }

    public override GetIntegrationObjects(): IntegrationObjectInfo[] {
        return ADAPTIVE_CATALOG_OBJECTS.map(toIntegrationObjectInfo);
    }

    /** Validates connectivity by calling exportInstances and returning instance details. */
    public async TestConnection(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<ConnectionTestResult> {
        try {
            const creds = await this.ResolveCredentials(companyIntegration, contextUser);
            const config = parseAdaptiveConnectionConfig(companyIntegration.Configuration);
            const resp = await this.CallXmlMethod(companyIntegration, creds, config, 'exportInstances');
            const instancesNode = resp.outputNode?.children.find((c) => c.tag === 'instances');
            const first = instancesNode?.children.find((c) => c.tag === 'instance');
            const name = first?.attrs.name || first?.attrs.code || 'Adaptive Planning';
            const versionMatch = creds.ApiEndpoint.match(/\/(v\d+)\b/i);
            return {
                Success: true,
                Message: `Connected to ${name}${first?.attrs.tenantEnv ? ` (${first.attrs.tenantEnv})` : ''}`,
                ServerVersion: versionMatch?.[1] ?? 'v40',
            };
        } catch (err) {
            return {
                Success: false,
                Message: err instanceof Error ? err.message : String(err),
            };
        }
    }

    /** Lists declared objects plus any Modeled Sheets discovered via exportSheets or config. */
    public async DiscoverObjects(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<ExternalObjectSchema[]> {
        const objects: ExternalObjectSchema[] = ADAPTIVE_CATALOG_OBJECTS.map((obj) => ({
            Name: obj.Name,
            Label: obj.DisplayName,
            Description: obj.Description,
            SupportsIncrementalSync: obj.SupportsIncrementalSync,
            SupportsWrite: false,
        }));

        const modeledSheetNames = await this.DiscoverModeledSheetNames(companyIntegration, contextUser);
        for (const sheetName of modeledSheetNames) {
            objects.push({
                Name: `${MODELED_SHEET_PREFIX}${sheetName}`,
                Label: `Modeled Sheet: ${sheetName}`,
                Description: `Raw rows from Adaptive Planning modeled sheet "${sheetName}".`,
                SupportsIncrementalSync: false,
                SupportsWrite: false,
            });
        }

        return objects;
    }

    /** Returns declared fields for static objects or header-probed fields for dynamic modeled sheets. */
    public async DiscoverFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo
    ): Promise<ExternalFieldSchema[]> {
        const catalogObj = getAdaptiveCatalogObject(objectName);
        if (catalogObj) {
            return catalogObj.Fields.map(toExternalFieldSchema);
        }

        if (objectName.startsWith(MODELED_SHEET_PREFIX)) {
            const baseFields: ExternalFieldSchema[] = [
                {
                    Name: 'RowKey',
                    Label: 'Row Key',
                    Description: 'Deterministic composite key for the modeled sheet row.',
                    DataType: 'nvarchar',
                    IsRequired: true,
                    AllowsNull: false,
                    IsPrimaryKey: true,
                    IsUniqueKey: true,
                    IsReadOnly: true,
                    MaxLength: 700,
                },
                {
                    Name: 'Version',
                    Label: 'Version',
                    Description: 'Adaptive Planning version name exported for this row.',
                    DataType: 'nvarchar',
                    IsRequired: false,
                    AllowsNull: true,
                    IsPrimaryKey: false,
                    IsUniqueKey: false,
                    IsReadOnly: true,
                    MaxLength: 255,
                },
            ];

            try {
                const sampleCtx: SampleAwareFetchContext = {
                    CompanyIntegration: companyIntegration,
                    ObjectName: objectName,
                    WatermarkValue: null,
                    BatchSize: 50,
                    ContextUser: contextUser,
                    IsDiscoverySample: true,
                    SampleTargetRecords: 20,
                };
                const sample = await this.FetchModeledSheetBatch(sampleCtx);
                const seen = new Set(baseFields.map((f) => f.Name));
                for (const rec of sample.Records) {
                    for (const key of Object.keys(rec.Fields)) {
                        if (seen.has(key)) continue;
                        seen.add(key);
                        baseFields.push({
                            Name: key,
                            Label: key,
                            Description: `Column "${key}" discovered from modeled sheet export.`,
                            DataType: 'nvarchar',
                            IsRequired: false,
                            AllowsNull: true,
                            IsPrimaryKey: false,
                            IsUniqueKey: false,
                            IsReadOnly: true,
                            MaxLength: 255,
                        });
                    }
                }
            } catch (err) {
                if (err instanceof Error && /stable row identifier/i.test(err.message)) {
                    throw err;
                }
                // Keep base key fields if sampling fails during field discovery.
            }
            return baseFields;
        }

        throw new Error(`Unknown Workday Adaptive Planning object: ${objectName}`);
    }

    /**
     * Unions declared object schemas with live bounded data samples so tenant-specific
     * AccountData period/dimension columns and ModeledSheet columns are discovered before sync.
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<SourceSchemaInfo> {
        const schema = await super.IntrospectSchema(companyIntegration, contextUser);

        await runBounded(schema.Objects, INTROSPECT_CONCURRENCY, async (obj: SourceObjectInfo) => {
            try {
                const sampled = await this.DiscoverFieldsViaFetch(companyIntegration, obj.ExternalName, contextUser);
                obj.Fields = mergeDeclaredWithSampledFields(obj.Fields, sampled);
            } catch {
                // Keep declared fields when sampling an object fails or is unauthorized.
            }
        });

        return schema;
    }

    /** Fetches records for metadata objects, raw AccountData slices, or dynamic modeled sheets. */
    public async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        if (ctx.ObjectName === 'AccountData') {
            return this.FetchAccountDataBatch(ctx);
        }
        if (ctx.ObjectName.startsWith(MODELED_SHEET_PREFIX)) {
            return this.FetchModeledSheetBatch(ctx);
        }

        const catalogObj = getAdaptiveCatalogObject(ctx.ObjectName);
        if (!catalogObj) {
            throw new Error(`Unknown Workday Adaptive Planning object: ${ctx.ObjectName}`);
        }

        const creds = await this.ResolveCredentials(ctx.CompanyIntegration, ctx.ContextUser);
        const config = parseAdaptiveConnectionConfig(ctx.CompanyIntegration.Configuration);
        const offset = parseMetadataOffsetCursor(ctx.CurrentCursor);
        const cacheKey = `${ctx.CompanyIntegration.ID}:${creds.ApiEndpoint}:${creds.InstanceCode ?? ''}:${ctx.ObjectName}`;

        try {
            let allRecords: ExternalRecord[];
            let sourceTotal: number | undefined;
            let truncated = false;
            const cached = offset > 0 ? this.metadataPageCache.get(cacheKey) : undefined;
            if (cached && cached.expiresAtMs > Date.now()) {
                allRecords = cached.records;
                sourceTotal = cached.sourceTotal;
                truncated = Boolean(cached.truncated);
            } else {
                const resp = await this.CallXmlMethod(
                    ctx.CompanyIntegration,
                    creds,
                    config,
                    catalogObj.XMLMethod,
                    '',
                    '',
                    ctx
                );
                const extracted = this.ExtractMetadataRecords(ctx.ObjectName, resp.outputNode);
                if (config.MaxRecordsPerObject !== null && extracted.length > config.MaxRecordsPerObject) {
                    allRecords = extracted.slice(0, config.MaxRecordsPerObject);
                    sourceTotal = extracted.length;
                    truncated = true;
                } else {
                    allRecords = extracted;
                }
            }

            const pageSize = ctx.BatchSize > 0 ? ctx.BatchSize : allRecords.length;
            const page = allRecords.slice(offset, offset + pageSize);
            const nextOffset = offset + page.length;
            const hasMore = nextOffset < allRecords.length;

            if (hasMore) {
                this.metadataPageCache.set(cacheKey, {
                    records: allRecords,
                    sourceTotal,
                    truncated,
                    expiresAtMs: Date.now() + PLAN_CONTEXT_TTL_MS,
                });
            } else {
                this.metadataPageCache.delete(cacheKey);
            }

            const warnings: FetchWarning[] = [];
            if (!hasMore && truncated && sourceTotal !== undefined) {
                warnings.push({
                    Code: 'ADAPTIVE_RECORD_LIMIT_REACHED',
                    Message: `${ctx.ObjectName} capped at MaxRecordsPerObject=${config.MaxRecordsPerObject} (${sourceTotal} available); marking scan incomplete to prevent orphan deletion.`,
                });
            }

            const result: ExtendedFetchBatchResult = {
                Records: page,
                HasMore: hasMore,
                NextCursor: hasMore ? `o=${nextOffset}` : undefined,
                Warnings: warnings.length > 0 ? warnings : undefined,
            };
            if (!hasMore && truncated && sourceTotal !== undefined) {
                result.SourceTotalRecords = sourceTotal;
            }
            return result;
        } catch (err) {
            if (catalogObj.OptionalPermission && isAdaptivePermissionError(err)) {
                const warning: FetchWarning = {
                    Code: 'ADAPTIVE_PERMISSION_DENIED',
                    Message: `${ctx.ObjectName} skipped: requires ${catalogObj.OptionalPermission} permission (${err instanceof Error ? err.message : String(err)})`,
                };
                return {
                    Records: [],
                    HasMore: false,
                    NextCursor: undefined,
                    Warnings: [warning],
                };
            }
            throw err;
        }
    }

    // ── AccountData (exportData) raw-shape cursor slicing ──────────────────────

    private async FetchAccountDataBatch(ctx: SampleAwareFetchContext): Promise<ExtendedFetchBatchResult> {
        const creds = await this.ResolveCredentials(ctx.CompanyIntegration, ctx.ContextUser);
        const config = parseAdaptiveConnectionConfig(ctx.CompanyIntegration.Configuration);
        const versions = await this.LoadVersions(ctx.CompanyIntegration, creds, config, ctx);
        const accountRoots: AccountRootRef[] =
            config.Accounts.length > 0
                ? config.Accounts.map((code) => ({ code, isAssumption: false, includeDescendants: true }))
                : await this.LoadAccountRoots(ctx.CompanyIntegration, creds, config, ctx);

        const warnings: FetchWarning[] = [];
        const isFirstCall = !ctx.CurrentCursor;
        if (isFirstCall && Boolean(config.TimeSpanStart) !== Boolean(config.TimeSpanEnd)) {
            warnings.push({
                Code: 'ADAPTIVE_PARTIAL_TIMESPAN',
                Message: 'Only one of TimeSpanStart/TimeSpanEnd was configured; both are required to filter periods, so all periods will be exported.',
            });
        }

        const { selected: targetVersions, missing: missingVersions } = this.SelectTargetVersions(versions, config);
        if (isFirstCall && missingVersions.length > 0) {
            warnings.push({
                Code: 'ADAPTIVE_UNKNOWN_VERSION',
                Message: `Configured version(s) not found or not exportable: ${missingVersions.join(', ')}.`,
            });
        }

        if (targetVersions.length === 0 || accountRoots.length === 0) {
            return {
                Records: [],
                HasMore: false,
                NextCursor: undefined,
                Warnings: warnings.length > 0 ? warnings : undefined,
            };
        }

        const accountBatches = chunkArray(accountRoots, config.AccountBatchSize);
        const parsedCursor = parseAccountDataCursor(ctx.CurrentCursor);
        let versionIndex = resolveVersionIndex(targetVersions, parsedCursor.versionName);
        let accountBatchIndex = resolveAccountBatchIndex(accountBatches, parsedCursor.accountCode);
        let rowOffset = parsedCursor.rowOffset;
        let emitted = parsedCursor.emitted;
        let incomplete = parsedCursor.incomplete;
        const collected: ExternalRecord[] = [];
        const targetSampleCount = ctx.SampleTargetRecords ?? 50;
        const maxPerObject = ctx.IsDiscoverySample ? null : config.MaxRecordsPerObject;

        while (versionIndex < targetVersions.length) {
            if (maxPerObject !== null && emitted >= maxPerObject) {
                warnings.push({
                    Code: 'ADAPTIVE_RECORD_LIMIT_REACHED',
                    Message: `AccountData capped at MaxRecordsPerObject=${maxPerObject}; marking scan incomplete to prevent orphan deletion.`,
                });
                return {
                    Records: collected,
                    HasMore: false,
                    NextCursor: undefined,
                    Warnings: warnings,
                    SourceTotalRecords: emitted + 1,
                };
            }

            const versionName = targetVersions[versionIndex];
            const acctBatch = accountBatches[accountBatchIndex];
            const firstCode = acctBatch[0]?.code ?? '';
            const sliceKey = `${ctx.CompanyIntegration.ID}:AccountData:${versionName}:${firstCode}`;

            let sliceRecords: ExternalRecord[];
            const cachedSlice = rowOffset > 0 ? this.dataSliceCache.get(sliceKey) : undefined;
            if (cachedSlice && cachedSlice.expiresAtMs > Date.now()) {
                sliceRecords = cachedSlice.records;
            } else {
                const innerXml = buildExportDataInnerXml(versionName, acctBatch, config);
                try {
                    const resp = await this.CallXmlMethod(
                        ctx.CompanyIntegration,
                        creds,
                        config,
                        'exportData',
                        innerXml,
                        'stream="true"',
                        ctx
                    );
                    const { headers, rows } = parseCsvRaw(resp.outputText);
                    sliceRecords = projectExportDataRows(versionName, headers, rows, config.Dimensions);
                } catch (err) {
                    if (isInvalidVersionError(err)) {
                        warnings.push({
                            Code: 'ADAPTIVE_VERSION_SKIPPED',
                            Message: `Version "${versionName}" skipped for AccountData: ${err instanceof Error ? err.message : String(err)}`,
                        });
                        incomplete = true;
                        versionIndex += 1;
                        accountBatchIndex = 0;
                        rowOffset = 0;
                        continue;
                    }
                    throw err;
                }
            }

            if (ctx.IsDiscoverySample) {
                for (const record of sliceRecords) collected.push(record);
                if (accountBatchIndex + 1 < accountBatches.length) {
                    accountBatchIndex += 1;
                } else {
                    versionIndex += 1;
                    accountBatchIndex = 0;
                }
                rowOffset = 0;
                if (
                    collected.length >= targetSampleCount ||
                    (ctx.DeadlineMs !== undefined && Date.now() >= ctx.DeadlineMs)
                ) {
                    return {
                        Records: collected,
                        HasMore: false,
                        NextCursor: undefined,
                        Warnings: warnings.length > 0 ? warnings : undefined,
                    };
                }
                continue;
            }

            if (sliceRecords.length <= rowOffset) {
                this.dataSliceCache.delete(sliceKey);
                if (accountBatchIndex + 1 < accountBatches.length) {
                    accountBatchIndex += 1;
                } else {
                    versionIndex += 1;
                    accountBatchIndex = 0;
                }
                rowOffset = 0;
                continue;
            }

            const remainingCap = maxPerObject !== null ? Math.max(0, maxPerObject - emitted) : Infinity;
            const pageLimit = Math.min(ctx.BatchSize > 0 ? ctx.BatchSize : sliceRecords.length, remainingCap);
            const page = sliceRecords.slice(rowOffset, rowOffset + pageLimit);
            const nextRowOffset = rowOffset + page.length;
            const nextEmitted = emitted + page.length;

            if (maxPerObject !== null && nextEmitted >= maxPerObject) {
                const moreRowsExist =
                    nextRowOffset < sliceRecords.length ||
                    accountBatchIndex + 1 < accountBatches.length ||
                    versionIndex + 1 < targetVersions.length;
                this.dataSliceCache.delete(sliceKey);
                if (moreRowsExist) {
                    warnings.push({
                        Code: 'ADAPTIVE_RECORD_LIMIT_REACHED',
                        Message: `AccountData capped at MaxRecordsPerObject=${maxPerObject}; marking scan incomplete to prevent orphan deletion.`,
                    });
                }
                const cappedResult: ExtendedFetchBatchResult = {
                    Records: page,
                    HasMore: false,
                    NextCursor: undefined,
                    Warnings: warnings.length > 0 ? warnings : undefined,
                };
                if (moreRowsExist || incomplete) {
                    cappedResult.SourceTotalRecords = nextEmitted + 1;
                }
                return cappedResult;
            }

            let nextVersionIdx = versionIndex;
            let nextAcctIdx = accountBatchIndex;
            let cursorRowOffset = 0;
            if (nextRowOffset < sliceRecords.length) {
                this.dataSliceCache.set(sliceKey, {
                    records: sliceRecords,
                    expiresAtMs: Date.now() + PLAN_CONTEXT_TTL_MS,
                });
                cursorRowOffset = nextRowOffset;
            } else {
                this.dataSliceCache.delete(sliceKey);
                if (accountBatchIndex + 1 < accountBatches.length) {
                    nextAcctIdx = accountBatchIndex + 1;
                } else {
                    nextVersionIdx = versionIndex + 1;
                    nextAcctIdx = 0;
                }
            }

            const hasMore = nextVersionIdx < targetVersions.length;
            const result: ExtendedFetchBatchResult = {
                Records: page,
                HasMore: hasMore,
                NextCursor: hasMore
                    ? formatAccountDataCursor(
                          {
                              versionName: targetVersions[nextVersionIdx],
                              accountCode: accountBatches[nextAcctIdx][0]?.code ?? '',
                              rowOffset: cursorRowOffset,
                              emitted: nextEmitted,
                              incomplete,
                          },
                          maxPerObject !== null
                      )
                    : undefined,
                Warnings: warnings.length > 0 ? warnings : undefined,
            };
            if (!hasMore && incomplete) {
                result.SourceTotalRecords = nextEmitted + 1;
            }
            return result;
        }

        const doneResult: ExtendedFetchBatchResult = {
            Records: collected,
            HasMore: false,
            NextCursor: undefined,
            Warnings: warnings.length > 0 ? warnings : undefined,
        };
        if (incomplete) {
            doneResult.SourceTotalRecords = emitted + collected.length + 1;
        }
        return doneResult;
    }

    // ── ModeledSheet:<Name> (exportConfigurableModelData) ────────────────────

    private async FetchModeledSheetBatch(ctx: SampleAwareFetchContext): Promise<ExtendedFetchBatchResult> {
        const sheetName = ctx.ObjectName.slice(MODELED_SHEET_PREFIX.length);
        const creds = await this.ResolveCredentials(ctx.CompanyIntegration, ctx.ContextUser);
        const config = parseAdaptiveConnectionConfig(ctx.CompanyIntegration.Configuration);
        const versions = await this.LoadVersions(ctx.CompanyIntegration, creds, config, ctx);

        const warnings: FetchWarning[] = [];
        const isFirstCall = !ctx.CurrentCursor;
        if (isFirstCall && Boolean(config.TimeSpanStart) !== Boolean(config.TimeSpanEnd)) {
            warnings.push({
                Code: 'ADAPTIVE_PARTIAL_TIMESPAN',
                Message: 'Only one of TimeSpanStart/TimeSpanEnd was configured; both are required to filter periods, so all periods will be exported.',
            });
        }

        const { selected: targetVersions, missing: missingVersions } = this.SelectTargetVersions(versions, config);
        if (isFirstCall && missingVersions.length > 0) {
            warnings.push({
                Code: 'ADAPTIVE_UNKNOWN_VERSION',
                Message: `Configured version(s) not found or not exportable: ${missingVersions.join(', ')}.`,
            });
        }
        if (targetVersions.length === 0) {
            return {
                Records: [],
                HasMore: false,
                NextCursor: undefined,
                Warnings: warnings.length > 0 ? warnings : undefined,
            };
        }

        const parsedCursor = parseModeledSheetCursor(ctx.CurrentCursor);
        let versionIndex = resolveVersionIndex(targetVersions, parsedCursor.versionName);
        let rowOffset = parsedCursor.rowOffset;
        let emitted = parsedCursor.emitted;
        let incomplete = parsedCursor.incomplete;
        const collected: ExternalRecord[] = [];
        const targetSampleCount = ctx.SampleTargetRecords ?? 50;
        const maxPerObject = ctx.IsDiscoverySample ? null : config.MaxRecordsPerObject;

        while (versionIndex < targetVersions.length) {
            if (maxPerObject !== null && emitted >= maxPerObject) {
                warnings.push({
                    Code: 'ADAPTIVE_RECORD_LIMIT_REACHED',
                    Message: `ModeledSheet:${sheetName} capped at MaxRecordsPerObject=${maxPerObject}; marking scan incomplete to prevent orphan deletion.`,
                });
                return {
                    Records: collected,
                    HasMore: false,
                    NextCursor: undefined,
                    Warnings: warnings,
                    SourceTotalRecords: emitted + 1,
                };
            }

            const versionName = targetVersions[versionIndex];
            const sliceKey = `${ctx.CompanyIntegration.ID}:ModeledSheet:${sheetName}:${versionName}`;

            let sliceRecords: ExternalRecord[];
            const cachedSlice = rowOffset > 0 ? this.dataSliceCache.get(sliceKey) : undefined;
            if (cachedSlice && cachedSlice.expiresAtMs > Date.now()) {
                sliceRecords = cachedSlice.records;
            } else {
                const timeSpanBlock =
                    config.TimeSpanStart && config.TimeSpanEnd
                        ? `\n  <filters>\n    <timeSpan start="${escapeXml(config.TimeSpanStart)}" end="${escapeXml(config.TimeSpanEnd)}"/>\n  </filters>`
                        : '';
                const innerXml = [
                    `<version name="${escapeXml(versionName)}" isDefault="false"/>`,
                    `<modeled-sheet name="${escapeXml(sheetName)}" isGetAllRows="true" includeAllColumns="true"/>`,
                ].join('\n  ') + timeSpanBlock;

                try {
                    const resp = await this.CallXmlMethod(
                        ctx.CompanyIntegration,
                        creds,
                        config,
                        'exportConfigurableModelData',
                        innerXml,
                        '',
                        ctx
                    );
                    const { headers, rows } = parseCsvRaw(resp.outputText);
                    sliceRecords = projectModeledSheetRows(sheetName, versionName, headers, rows);
                } catch (err) {
                    if (isAdaptivePermissionError(err)) {
                        return {
                            Records: [],
                            HasMore: false,
                            NextCursor: undefined,
                            Warnings: [
                                ...warnings,
                                {
                                    Code: 'ADAPTIVE_PERMISSION_DENIED',
                                    Message: `Modeled sheet "${sheetName}" denied: ${err instanceof Error ? err.message : String(err)}`,
                                },
                            ],
                        };
                    }
                    if (isInvalidVersionError(err)) {
                        warnings.push({
                            Code: 'ADAPTIVE_VERSION_SKIPPED',
                            Message: `Version "${versionName}" skipped for ModeledSheet:${sheetName}: ${err instanceof Error ? err.message : String(err)}`,
                        });
                        incomplete = true;
                        versionIndex += 1;
                        rowOffset = 0;
                        continue;
                    }
                    throw err;
                }
            }

            if (ctx.IsDiscoverySample) {
                for (const record of sliceRecords) collected.push(record);
                versionIndex += 1;
                rowOffset = 0;
                if (
                    collected.length >= targetSampleCount ||
                    (ctx.DeadlineMs !== undefined && Date.now() >= ctx.DeadlineMs)
                ) {
                    return {
                        Records: collected,
                        HasMore: false,
                        NextCursor: undefined,
                        Warnings: warnings.length > 0 ? warnings : undefined,
                    };
                }
                continue;
            }

            if (sliceRecords.length <= rowOffset) {
                this.dataSliceCache.delete(sliceKey);
                versionIndex += 1;
                rowOffset = 0;
                continue;
            }

            const remainingCap = maxPerObject !== null ? Math.max(0, maxPerObject - emitted) : Infinity;
            const pageLimit = Math.min(ctx.BatchSize > 0 ? ctx.BatchSize : sliceRecords.length, remainingCap);
            const page = sliceRecords.slice(rowOffset, rowOffset + pageLimit);
            const nextRowOffset = rowOffset + page.length;
            const nextEmitted = emitted + page.length;

            if (maxPerObject !== null && nextEmitted >= maxPerObject) {
                const moreRowsExist = nextRowOffset < sliceRecords.length || versionIndex + 1 < targetVersions.length;
                this.dataSliceCache.delete(sliceKey);
                if (moreRowsExist) {
                    warnings.push({
                        Code: 'ADAPTIVE_RECORD_LIMIT_REACHED',
                        Message: `ModeledSheet:${sheetName} capped at MaxRecordsPerObject=${maxPerObject}; marking scan incomplete to prevent orphan deletion.`,
                    });
                }
                const cappedResult: ExtendedFetchBatchResult = {
                    Records: page,
                    HasMore: false,
                    NextCursor: undefined,
                    Warnings: warnings.length > 0 ? warnings : undefined,
                };
                if (moreRowsExist || incomplete) {
                    cappedResult.SourceTotalRecords = nextEmitted + 1;
                }
                return cappedResult;
            }

            let nextVersionIdx = versionIndex;
            let cursorRowOffset = 0;
            if (nextRowOffset < sliceRecords.length) {
                this.dataSliceCache.set(sliceKey, {
                    records: sliceRecords,
                    expiresAtMs: Date.now() + PLAN_CONTEXT_TTL_MS,
                });
                cursorRowOffset = nextRowOffset;
            } else {
                this.dataSliceCache.delete(sliceKey);
                nextVersionIdx = versionIndex + 1;
            }

            const hasMore = nextVersionIdx < targetVersions.length;
            const result: ExtendedFetchBatchResult = {
                Records: page,
                HasMore: hasMore,
                NextCursor: hasMore
                    ? formatModeledSheetCursor(
                          {
                              versionName: targetVersions[nextVersionIdx],
                              rowOffset: cursorRowOffset,
                              emitted: nextEmitted,
                              incomplete,
                          },
                          maxPerObject !== null
                      )
                    : undefined,
                Warnings: warnings.length > 0 ? warnings : undefined,
            };
            if (!hasMore && incomplete) {
                result.SourceTotalRecords = nextEmitted + 1;
            }
            return result;
        }

        const doneResult: ExtendedFetchBatchResult = {
            Records: collected,
            HasMore: false,
            NextCursor: undefined,
            Warnings: warnings.length > 0 ? warnings : undefined,
        };
        if (incomplete) {
            doneResult.SourceTotalRecords = emitted + collected.length + 1;
        }
        return doneResult;
    }

    // ── Metadata XML extractors ──────────────────────────────────────────────

    private ExtractMetadataRecords(objectName: string, outputNode: XmlNode | null): ExternalRecord[] {
        if (!outputNode) return [];

        switch (objectName) {
            case 'Instance':
                return this.ExtractFlatElements(outputNode, 'instances', 'instance', 'code', {
                    intFields: ['sessionTimeout'],
                });
            case 'Version':
                return this.ExtractRecursiveElements(outputNode, 'versions', 'version', 'id', {
                    boolFields: [
                        'isVirtual',
                        'isDefaultVersion',
                        'isLocked',
                        'hasAuditTrail',
                        'enabledForWorkflow',
                        'isImportable',
                        'isPredictive',
                    ],
                });
            case 'Account':
                return this.ExtractRecursiveElements(outputNode, 'accounts', 'account', 'id', {
                    intFields: ['decimalPrecision'],
                    boolFields: [
                        'isAssumption',
                        'suppressZeroes',
                        'isDefaultRoot',
                        'isLinked',
                        'isSystem',
                        'isIntercompany',
                        'startExpanded',
                        'hasSalaryDetail',
                        'isBreakbackEligible',
                        'enableActuals',
                        'isGroup',
                        'hasFormula',
                        'isContra',
                    ],
                });
            case 'Level':
                return this.ExtractRecursiveElements(outputNode, 'levels', 'level', 'id', {
                    boolFields: ['isElimination', 'isLinked', 'hasChildren'],
                });
            case 'LevelAttribute':
                return this.ExtractLevelAttributes(outputNode);
            case 'Dimension':
                return this.ExtractFlatElements(outputNode, 'dimensions', 'dimension', 'id', {
                    boolFields: ['autoCreate', 'listDimension', 'keepSorted', 'useOnLevels'],
                });
            case 'DimensionValue':
                return this.ExtractDimensionValues(outputNode);
            case 'DimensionFamily':
                return this.ExtractFlatElements(outputNode, 'families', 'family', 'id', {});
            case 'Attribute':
                return this.ExtractFlatElements(outputNode, 'attributes', 'attribute', 'id', {
                    boolFields: ['autoCreate', 'keepSorted'],
                });
            case 'AttributeValue':
                return this.ExtractAttributeValues(outputNode);
            case 'Currency':
                return this.ExtractFlatElements(outputNode, 'currencies', 'currency', 'id', {
                    intFields: ['precision'],
                    boolFields: ['isReportingCurrency', 'userDefined', 'isCorporateCurrency'],
                });
            case 'Calendar':
                return this.ExtractFlatElements(outputNode, 'calendars', 'calendar', 'id', {
                    boolFields: ['isDefault'],
                });
            case 'TimeStratum':
                return this.ExtractTimeChildren(outputNode, 'stratum', ['isDefault', 'inUse']);
            case 'TimePeriod':
                return this.ExtractTimeChildren(outputNode, 'period', []);
            case 'Locale':
                return this.ExtractFlatElements(outputNode, 'locales', 'locale', 'code', {
                    boolFields: ['isDefault'],
                });
            case 'Role':
                return this.ExtractFlatElements(outputNode, 'roles', 'role', 'id', {});
            case 'Group':
                return this.ExtractFlatElements(outputNode, 'groups', 'group', 'id', {
                    boolFields: ['isGlobal'],
                });
            case 'PermissionSet':
                return this.ExtractFlatElements(outputNode, 'permission_sets', 'permission_set', 'id', {});
            case 'User':
                return this.ExtractFlatElements(outputNode, 'users', 'user', 'id', {
                    boolFields: ['enabled'],
                });
            case 'Sheet':
                return this.ExtractSheets(outputNode);
            case 'TransactionDefinition':
                return this.ExtractTransactionDefinitions(outputNode);
            default:
                return [];
        }
    }

    private ExtractFlatElements(
        outputNode: XmlNode,
        containerTag: string,
        itemTag: string,
        pkAttr: string,
        types: { boolFields?: string[]; intFields?: string[] }
    ): ExternalRecord[] {
        const container = outputNode.children.find((c) => c.tag === containerTag) ?? outputNode;
        const records: ExternalRecord[] = [];
        for (const child of container.children) {
            if (child.tag !== itemTag) continue;
            const fields = coerceAttrs(child.attrs, types.boolFields ?? [], types.intFields ?? []);
            const id = String(fields[pkAttr] ?? '');
            if (!id) continue;
            records.push({
                ExternalID: id,
                ObjectType: itemTag,
                Fields: fields,
            });
        }
        return records;
    }

    private ExtractRecursiveElements(
        outputNode: XmlNode,
        containerTag: string,
        itemTag: string,
        pkAttr: string,
        types: { boolFields?: string[]; intFields?: string[] }
    ): ExternalRecord[] {
        const container = outputNode.children.find((c) => c.tag === containerTag) ?? outputNode;
        const records: ExternalRecord[] = [];

        const walk = (node: XmlNode, parentId: string | null): void => {
            const fields = coerceAttrs(node.attrs, types.boolFields ?? [], types.intFields ?? []);
            fields.parentId = parentId;
            const id = String(fields[pkAttr] ?? '');
            if (id) {
                records.push({
                    ExternalID: id,
                    ObjectType: itemTag,
                    Fields: fields,
                });
            }
            for (const child of node.children) {
                if (child.tag === itemTag) {
                    walk(child, id || parentId);
                }
            }
        };

        for (const child of container.children) {
            if (child.tag === itemTag) {
                walk(child, null);
            }
        }
        return records;
    }

    private ExtractLevelAttributes(outputNode: XmlNode): ExternalRecord[] {
        const container = outputNode.children.find((c) => c.tag === 'levels') ?? outputNode;
        const records: ExternalRecord[] = [];

        const walk = (levelNode: XmlNode): void => {
            const levelId = levelNode.attrs.id ?? '';
            const attrsContainer = levelNode.children.find((c) => c.tag === 'attributes');
            if (levelId && attrsContainer) {
                for (const attr of attrsContainer.children) {
                    if (attr.tag !== 'attribute') continue;
                    const attributeId = attr.attrs.attributeId ?? '';
                    const valueId = attr.attrs.valueId ?? '';
                    const compositeId = buildExternalID([levelId, attributeId, valueId]);
                    records.push({
                        ExternalID: compositeId,
                        ObjectType: 'LevelAttribute',
                        Fields: {
                            id: compositeId,
                            levelId,
                            attributeId: attributeId || null,
                            name: attr.attrs.name ?? null,
                            valueId: valueId || null,
                            value: attr.attrs.value ?? null,
                        },
                    });
                }
            }
            for (const child of levelNode.children) {
                if (child.tag === 'level') walk(child);
            }
        };

        for (const child of container.children) {
            if (child.tag === 'level') walk(child);
        }
        return records;
    }

    private ExtractDimensionValues(outputNode: XmlNode): ExternalRecord[] {
        const container = outputNode.children.find((c) => c.tag === 'dimensions') ?? outputNode;
        const records: ExternalRecord[] = [];

        const walkVal = (node: XmlNode, dimensionId: string, parentId: string | null): void => {
            const id = node.attrs.id ?? '';
            if (id) {
                records.push({
                    ExternalID: id,
                    ObjectType: 'DimensionValue',
                    Fields: {
                        ...node.attrs,
                        dimensionId,
                        parentId,
                    },
                });
            }
            for (const child of node.children) {
                if (child.tag === 'dimensionValue') {
                    walkVal(child, dimensionId, id || parentId);
                }
            }
        };

        for (const dim of container.children) {
            if (dim.tag !== 'dimension') continue;
            const dimId = dim.attrs.id ?? '';
            for (const child of dim.children) {
                if (child.tag === 'dimensionValue') {
                    walkVal(child, dimId, null);
                }
            }
        }
        return records;
    }

    private ExtractAttributeValues(outputNode: XmlNode): ExternalRecord[] {
        const container = outputNode.children.find((c) => c.tag === 'attributes') ?? outputNode;
        const records: ExternalRecord[] = [];

        const walkVal = (node: XmlNode, attributeId: string, parentId: string | null): void => {
            const id = node.attrs.id ?? '';
            if (id) {
                records.push({
                    ExternalID: id,
                    ObjectType: 'AttributeValue',
                    Fields: {
                        ...node.attrs,
                        attributeId,
                        parentId,
                    },
                });
            }
            for (const child of node.children) {
                if (child.tag === 'attributeValue') {
                    walkVal(child, attributeId, id || parentId);
                }
            }
        };

        for (const attr of container.children) {
            if (attr.tag !== 'attribute') continue;
            const attrId = attr.attrs.id ?? '';
            for (const child of attr.children) {
                if (child.tag === 'attributeValue') {
                    walkVal(child, attrId, null);
                }
            }
        }
        return records;
    }

    private ExtractTimeChildren(outputNode: XmlNode, targetTag: string, boolFields: string[]): ExternalRecord[] {
        const timeNodes = outputNode.children.filter((c) => c.tag === 'time');
        const roots = timeNodes.length > 0 ? timeNodes : [outputNode];
        const records: ExternalRecord[] = [];

        for (const timeNode of roots) {
            const calendarId = timeNode.attrs.calendarId ?? null;
            const walk = (node: XmlNode, parentId: string | null): void => {
                const fields = coerceAttrs(node.attrs, boolFields, []);
                fields.calendarId = calendarId;
                fields.parentId = parentId;
                const id = String(fields.id ?? '');
                if (id) {
                    records.push({
                        ExternalID: id,
                        ObjectType: targetTag,
                        Fields: fields,
                    });
                }
                for (const child of node.children) {
                    if (child.tag === targetTag) {
                        walk(child, id || parentId);
                    }
                }
            };
            for (const child of timeNode.children) {
                if (child.tag === targetTag) {
                    walk(child, null);
                }
            }
        }
        return records;
    }

    private ExtractSheets(outputNode: XmlNode): ExternalRecord[] {
        const container = outputNode.children.find((c) => c.tag === 'sheets') ?? outputNode;
        const records: ExternalRecord[] = [];
        for (const child of container.children) {
            const derivedType = sheetTypeFromTag(child.tag, child.attrs.type);
            if (!derivedType) continue;
            const id = child.attrs.id ?? '';
            if (!id) continue;
            records.push({
                ExternalID: id,
                ObjectType: 'Sheet',
                Fields: {
                    id,
                    name: child.attrs.name ?? null,
                    type: derivedType,
                    description: child.attrs.description ?? null,
                },
            });
        }
        return records;
    }

    private ExtractTransactionDefinitions(outputNode: XmlNode): ExternalRecord[] {
        const records: ExternalRecord[] = [];
        const walk = (node: XmlNode): void => {
            if (node.tag === 'transactionDefinition' || node.tag === 'definition' || node.tag === 'sheet') {
                const id = node.attrs.id || node.attrs.code || node.attrs.name || '';
                if (id) {
                    records.push({
                        ExternalID: id,
                        ObjectType: 'TransactionDefinition',
                        Fields: {
                            id,
                            name: node.attrs.name ?? null,
                            code: node.attrs.code ?? null,
                            description: node.attrs.description ?? null,
                        },
                    });
                }
            }
            for (const child of node.children) walk(child);
        };
        walk(outputNode);
        return records;
    }

    // ── Discovery & Plan Context helpers ─────────────────────────────────────

    private async DiscoverModeledSheetNames(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<string[]> {
        const config = parseAdaptiveConnectionConfig(companyIntegration.Configuration);
        const found = new Set<string>(config.ModeledSheets);

        try {
            const creds = await this.ResolveCredentials(companyIntegration, contextUser);
            const resp = await this.CallXmlMethod(companyIntegration, creds, config, 'exportSheets');
            const sheetsContainer = resp.outputNode?.children.find((c) => c.tag === 'sheets') ?? resp.outputNode;
            for (const sheet of sheetsContainer?.children ?? []) {
                const derivedType = sheetTypeFromTag(sheet.tag, sheet.attrs.type);
                const name = sheet.attrs.name ?? '';
                if (name && derivedType === 'MODELED') {
                    found.add(name);
                }
            }
        } catch (err) {
            if (!isAdaptivePermissionError(err)) {
                // Non-permission failures still keep explicit ModeledSheets from config.
            }
        }

        return [...found];
    }

    private GetOrCreatePlanCache(
        companyIntegration: MJCompanyIntegrationEntity,
        creds: AdaptiveCredentials
    ): CachedPlanContext {
        const cacheKey = `${companyIntegration.ID}:${creds.ApiEndpoint}:${creds.InstanceCode ?? ''}`;
        let cached = this.planContextCache.get(cacheKey);
        if (!cached) {
            cached = {
                versionsExpiresAtMs: 0,
                versions: null,
                accountRootsExpiresAtMs: 0,
                accountRoots: null,
            };
            this.planContextCache.set(cacheKey, cached);
        }
        return cached;
    }

    private async LoadVersions(
        companyIntegration: MJCompanyIntegrationEntity,
        creds: AdaptiveCredentials,
        config: AdaptiveConnectionConfig,
        ctx?: FetchContext
    ): Promise<VersionDescriptor[]> {
        const cache = this.GetOrCreatePlanCache(companyIntegration, creds);
        if (cache.versions && cache.versionsExpiresAtMs > Date.now()) {
            return cache.versions;
        }

        const versionsResp = await this.CallXmlMethod(companyIntegration, creds, config, 'exportVersions', '', '', ctx);
        const versionRecords = this.ExtractMetadataRecords('Version', versionsResp.outputNode);
        const versions = versionRecords
            .map((r) => ({
                name: String(r.Fields.name ?? ''),
                type: String(r.Fields.type ?? '').toUpperCase(),
                isVirtual: Boolean(r.Fields.isVirtual),
                isDefaultVersion: Boolean(r.Fields.isDefaultVersion),
            }))
            .filter((v) => v.name.length > 0);

        cache.versions = versions;
        cache.versionsExpiresAtMs = Date.now() + PLAN_CONTEXT_TTL_MS;
        return versions;
    }

    private async LoadAccountRoots(
        companyIntegration: MJCompanyIntegrationEntity,
        creds: AdaptiveCredentials,
        config: AdaptiveConnectionConfig,
        ctx?: FetchContext
    ): Promise<AccountRootRef[]> {
        const cache = this.GetOrCreatePlanCache(companyIntegration, creds);
        if (cache.accountRoots && cache.accountRootsExpiresAtMs > Date.now()) {
            return cache.accountRoots;
        }

        const accountsResp = await this.CallXmlMethod(companyIntegration, creds, config, 'exportAccounts', '', '', ctx);
        const accountsContainer =
            accountsResp.outputNode?.children.find((c) => c.tag === 'accounts') ?? accountsResp.outputNode;

        const seenCodes = new Set<string>();
        const accountRoots: AccountRootRef[] = [];
        const addRoot = (node: XmlNode, includeDescendants: boolean): void => {
            const code = node.attrs.code?.trim();
            if (!code || seenCodes.has(code)) return;
            seenCodes.add(code);
            accountRoots.push({
                code,
                isAssumption: parseAdaptiveBoolean(node.attrs.isAssumption) === true,
                includeDescendants,
            });
        };

        let frontier: XmlNode[] = (accountsContainer?.children ?? []).filter((c) => c.tag === 'account');
        for (let depth = 0; depth < 2 && frontier.length > 0 && frontier.length < 8; depth++) {
            const expanded: XmlNode[] = [];
            let didExpand = false;
            for (const node of frontier) {
                const childAccts = node.children.filter((c) => c.tag === 'account');
                const hasCodedChild = childAccts.some((c) => Boolean(c.attrs.code?.trim()));
                if (hasCodedChild) {
                    // Retain the coded parent itself (without descendants) so parent-level rows are not dropped.
                    addRoot(node, false);
                    expanded.push(...childAccts);
                    didExpand = true;
                } else {
                    expanded.push(node);
                }
            }
            if (!didExpand) break;
            frontier = expanded;
        }

        const collectFirstCoded = (node: XmlNode): void => {
            const code = node.attrs.code?.trim();
            if (code) {
                addRoot(node, true);
                return;
            }
            for (const child of node.children) {
                if (child.tag === 'account') collectFirstCoded(child);
            }
        };
        for (const node of frontier) {
            collectFirstCoded(node);
        }

        cache.accountRoots = accountRoots;
        cache.accountRootsExpiresAtMs = Date.now() + PLAN_CONTEXT_TTL_MS;
        return accountRoots;
    }

    private SelectTargetVersions(
        versions: VersionDescriptor[],
        config: AdaptiveConnectionConfig
    ): { selected: string[]; missing: string[] } {
        const isExportable = (v: VersionDescriptor): boolean =>
            !isVersionFolderType(v.type) && (config.IncludeVirtualVersions || !v.isVirtual);

        if (config.Versions && config.Versions.length > 0) {
            if (config.Versions.includes('*')) {
                return { selected: versions.filter(isExportable).map((v) => v.name), missing: [] };
            }
            const exportableByName = new Set(
                versions.filter((v) => !isVersionFolderType(v.type)).map((v) => v.name)
            );
            const selected: string[] = [];
            const missing: string[] = [];
            for (const requested of config.Versions) {
                if (exportableByName.has(requested)) {
                    if (!selected.includes(requested)) selected.push(requested);
                } else {
                    missing.push(requested);
                }
            }
            return { selected, missing };
        }

        return { selected: versions.filter(isExportable).map((v) => v.name), missing: [] };
    }

    // ── Credentials & HTTP XML transport ─────────────────────────────────────

    protected async ResolveCredentials(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<AdaptiveCredentials> {
        let rawCreds: Record<string, unknown> = {};

        const credentialId = companyIntegration.CredentialID;
        if (credentialId) {
            const md = new Metadata();
            const credEntity = await md.GetEntityObject<MJCredentialEntity>(
                'MJ: Credentials',
                contextUser as unknown as UserInfo
            );
            const loaded = await credEntity.Load(credentialId);
            if (loaded && credEntity.Values) {
                rawCreds = JSON.parse(credEntity.Values) as Record<string, unknown>;
            }
        } else if (companyIntegration.APIKey) {
            rawCreds = JSON.parse(companyIntegration.APIKey) as Record<string, unknown>;
        } else if (companyIntegration.Configuration) {
            const cfg = JSON.parse(companyIntegration.Configuration) as Record<string, unknown>;
            if (cfg.Login || cfg.login || cfg.WorkdayTokenUrl || cfg.workdayTokenUrl) {
                rawCreds = cfg;
            }
        }

        return parseAdaptiveCredentials(rawCreds);
    }

    private GetAuthProvider(
        companyIntegration: MJCompanyIntegrationEntity,
        creds: AdaptiveCredentials,
        timeoutMs: number
    ): AdaptiveAuthProvider {
        const key = `${companyIntegration.ID}:${creds.AuthMode}:${creds.ApiEndpoint}:${creds.InstanceCode ?? ''}`;
        let provider = this.authCache.get(key);
        if (!provider) {
            provider = new AdaptiveAuthProvider(creds, fetch, timeoutMs);
            this.authCache.set(key, provider);
        }
        return provider;
    }

    private async CallXmlMethod(
        companyIntegration: MJCompanyIntegrationEntity,
        creds: AdaptiveCredentials,
        config: AdaptiveConnectionConfig,
        method: string,
        innerXml = '',
        extraCallAttrs = '',
        ctx?: FetchContext
    ) {
        const auth = this.GetAuthProvider(companyIntegration, creds, config.RequestTimeoutMs);
        const credXml = await auth.GetCredentialsXml();
        const extra = extraCallAttrs ? ` ${extraCallAttrs}` : '';
        const xmlBody = [
            '<?xml version="1.0" encoding="UTF-8"?>',
            `<call method="${escapeXml(method)}" callerName="${escapeXml(creds.CallerName)}"${extra}>`,
            `  ${credXml}`,
            ...(innerXml ? [`  ${innerXml}`] : []),
            '</call>',
        ].join('\n');

        const isDataExport = method === 'exportData' || method === 'exportConfigurableModelData';
        const timeoutMs = isDataExport ? config.DataRequestTimeoutMs : config.RequestTimeoutMs;

        if (ctx?.RateLimitAcquire) {
            await ctx.RateLimitAcquire();
        }
        try {
            const responseXml = await this.PostXml(creds.ApiEndpoint, xmlBody, timeoutMs, config.MaxRetries, method);
            ctx?.RateLimitReport?.();
            return parseAdaptiveResponse(responseXml, method);
        } catch (err) {
            ctx?.RateLimitReport?.(err);
            throw err;
        }
    }

    protected async PostXml(
        endpoint: string,
        xmlBody: string,
        timeoutMs: number,
        maxRetries: number,
        methodName = 'XML'
    ): Promise<string> {
        let lastErr: unknown;

        for (let attempt = 0; attempt <= maxRetries; attempt++) {
            const controller = new AbortController();
            const timer = setTimeout(() => controller.abort(), timeoutMs);
            try {
                const res = await fetch(endpoint, {
                    method: 'POST',
                    headers: { 'Content-Type': 'text/xml; charset=utf-8' },
                    body: xmlBody,
                    signal: controller.signal,
                });
                const text = await res.text();
                if (res.ok) {
                    return text;
                }
                if ((res.status === 429 || res.status >= 500) && attempt < maxRetries) {
                    await delay(Math.min(500 * 2 ** attempt, 5000));
                    continue;
                }
                throw new Error(`Adaptive Planning ${methodName} HTTP ${res.status}: ${text.slice(0, 300)}`);
            } catch (err) {
                if (err instanceof Error && err.name === 'AbortError') {
                    throw new Error(`Adaptive Planning ${methodName} timed out after ${timeoutMs}ms`);
                }
                lastErr = err;
                if (attempt < maxRetries && isTransientError(err)) {
                    await delay(Math.min(500 * 2 ** attempt, 5000));
                    continue;
                }
                throw err;
            } finally {
                clearTimeout(timer);
            }
        }

        throw lastErr instanceof Error ? lastErr : new Error(String(lastErr));
    }
}

// ── Pure helpers ─────────────────────────────────────────────────────────────

function buildExportDataInnerXml(
    versionName: string,
    accounts: AccountRootRef[],
    config: AdaptiveConnectionConfig
): string {
    const accountTags = accounts
        .map(
            (a) =>
                `<account code="${escapeXml(a.code)}" isAssumption="${a.isAssumption ? 'true' : 'false'}" includeDescendants="${a.includeDescendants ? 'true' : 'false'}"/>`
        )
        .join('\n      ');

    const timeSpanTag =
        config.TimeSpanStart && config.TimeSpanEnd
            ? `\n    <timeSpan start="${escapeXml(config.TimeSpanStart)}" end="${escapeXml(config.TimeSpanEnd)}"/>`
            : '';

    const dimensionsBlock =
        config.Dimensions.length > 0
            ? `\n  <dimensions>\n${config.Dimensions.map((d) => `    <dimension name="${escapeXml(d)}"/>`).join('\n')}\n  </dimensions>`
            : '';

    return [
        `<version name="${escapeXml(versionName)}" isDefault="false"/>`,
        `<format useInternalCodes="true" includeUnmappedItems="false"/>`,
        `<filters>`,
        `    <accounts>`,
        `      ${accountTags}`,
        `    </accounts>${timeSpanTag}`,
        `  </filters>${dimensionsBlock}`,
    ].join('\n  ');
}

/** Prefixes digit-leading CSV headers with P_ so SQL and GraphQL identifiers stay valid. */
function normalizeCsvFieldName(header: string): string {
    const trimmed = header.trim();
    if (/^[0-9]/.test(trimmed)) {
        return `P_${trimmed.replace(/[^A-Za-z0-9_]+/g, '_')}`;
    }
    return trimmed;
}

function normalizeCsvRowFields(row: Record<string, string | null>): Record<string, string | null> {
    const out: Record<string, string | null> = {};
    for (const [key, val] of Object.entries(row)) {
        out[normalizeCsvFieldName(key)] = val;
    }
    return out;
}

function projectExportDataRows(
    versionName: string,
    headers: string[],
    rows: Record<string, string | null>[],
    configuredDimensions: string[]
): ExternalRecord[] {
    const headerByLower = new Map<string, string>();
    for (const h of headers) {
        headerByLower.set(h.trim().toLowerCase(), h);
    }

    const accountCodeHeader = headerByLower.get('account code') ?? headerByLower.get('account name');
    const levelNameHeader = headerByLower.get('level name');
    const dimHeaders = configuredDimensions
        .map((d) => headerByLower.get(d.trim().toLowerCase()))
        .filter((h): h is string => Boolean(h));

    const records: ExternalRecord[] = [];

    for (const row of rows) {
        const keyParts = [
            versionName,
            accountCodeHeader ? (row[accountCodeHeader] ?? '') : '',
            levelNameHeader ? (row[levelNameHeader] ?? '') : '',
            ...dimHeaders.map((h) => row[h] ?? ''),
        ];
        const rowKey = buildExternalID(keyParts);
        records.push({
            ExternalID: rowKey,
            ObjectType: 'AccountData',
            Fields: {
                RowKey: rowKey,
                Version: versionName,
                ...normalizeCsvRowFields(row),
            },
        });
    }

    return records;
}

const MODELED_SHEET_ID_HEADER_RE = /^(internal\s*id|row\s*id|id|code)$/i;

function projectModeledSheetRows(
    sheetName: string,
    versionName: string,
    headers: string[],
    rows: Record<string, string | null>[]
): ExternalRecord[] {
    if (rows.length === 0) return [];

    const idHeader = headers.find((h) => MODELED_SHEET_ID_HEADER_RE.test(h.trim()));
    if (!idHeader) {
        throw new Error(
            `Modeled sheet "${sheetName}" export has no stable row identifier column (expected InternalID, Row ID, ID, or Code; got: ${headers.join(', ')})`
        );
    }

    const records: ExternalRecord[] = [];
    for (let i = 0; i < rows.length; i++) {
        const row = rows[i];
        const rawId = row[idHeader]?.trim();
        if (!rawId) {
            throw new Error(
                `Modeled sheet "${sheetName}" row ${i + 1} has an empty "${idHeader}" value; a stable row identifier is required.`
            );
        }
        const rowKey = buildExternalID([versionName, rawId]);
        records.push({
            ExternalID: rowKey,
            ObjectType: 'ModeledSheet',
            Fields: {
                RowKey: rowKey,
                Version: versionName,
                ...normalizeCsvRowFields(row),
            },
        });
    }

    return records;
}

function sheetTypeFromTag(tag: string, explicitType?: string): string | null {
    const lower = tag.toLowerCase();
    if (lower === 'standard-sheet') return 'STANDARD';
    if (lower === 'modeled-sheet') return 'MODELED';
    if (lower === 'cube-sheet') return 'CUBE';
    if (lower === 'sheet') {
        const t = explicitType?.trim().toUpperCase();
        if (!t) return 'STANDARD';
        if (t.includes('MODEL')) return 'MODELED';
        if (t.includes('CUBE')) return 'CUBE';
        return t;
    }
    return null;
}

function coerceAttrs(
    attrs: Record<string, string>,
    boolFields: string[],
    intFields: string[]
): Record<string, unknown> {
    const boolSet = new Set(boolFields);
    const intSet = new Set(intFields);
    const out: Record<string, unknown> = {};
    for (const [key, val] of Object.entries(attrs)) {
        if (boolSet.has(key)) {
            out[key] = parseAdaptiveBoolean(val);
        } else if (intSet.has(key)) {
            out[key] = parseAdaptiveInteger(val);
        } else {
            out[key] = val === '' ? null : val;
        }
    }
    return out;
}

function parseMetadataOffsetCursor(cursor: string | undefined): number {
    if (!cursor) return 0;
    const m = cursor.match(/^o=(\d+)$/);
    return m ? Number(m[1]) : 0;
}

function parseAccountDataCursor(cursor: string | undefined): AccountDataCursor {
    const empty: AccountDataCursor = { versionName: null, accountCode: null, rowOffset: 0, emitted: 0, incomplete: false };
    if (!cursor) return empty;
    const params = new Map<string, string>();
    for (const part of cursor.split('|')) {
        const eq = part.indexOf('=');
        if (eq > 0) params.set(part.slice(0, eq), part.slice(eq + 1));
    }
    const rawV = params.get('vn');
    const rawA = params.get('ac');
    return {
        versionName: rawV !== undefined ? decodeURIComponent(rawV) : null,
        accountCode: rawA !== undefined ? decodeURIComponent(rawA) : null,
        rowOffset: Number(params.get('o') ?? '0') || 0,
        emitted: Number(params.get('t') ?? '0') || 0,
        incomplete: params.get('inc') === '1',
    };
}

function formatAccountDataCursor(cursor: AccountDataCursor, includeEmitted = false): string {
    const parts = [
        `vn=${encodeURIComponent(cursor.versionName ?? '')}`,
        `ac=${encodeURIComponent(cursor.accountCode ?? '')}`,
    ];
    if (cursor.rowOffset > 0) parts.push(`o=${cursor.rowOffset}`);
    if (includeEmitted && cursor.emitted > 0) parts.push(`t=${cursor.emitted}`);
    if (cursor.incomplete) parts.push('inc=1');
    return parts.join('|');
}

function parseModeledSheetCursor(cursor: string | undefined): ModeledSheetCursor {
    const empty: ModeledSheetCursor = { versionName: null, rowOffset: 0, emitted: 0, incomplete: false };
    if (!cursor) return empty;
    const params = new Map<string, string>();
    for (const part of cursor.split('|')) {
        const eq = part.indexOf('=');
        if (eq > 0) params.set(part.slice(0, eq), part.slice(eq + 1));
    }
    const rawV = params.get('vn');
    return {
        versionName: rawV !== undefined ? decodeURIComponent(rawV) : null,
        rowOffset: Number(params.get('o') ?? '0') || 0,
        emitted: Number(params.get('t') ?? '0') || 0,
        incomplete: params.get('inc') === '1',
    };
}

function formatModeledSheetCursor(cursor: ModeledSheetCursor, includeEmitted = false): string {
    const parts = [`vn=${encodeURIComponent(cursor.versionName ?? '')}`];
    if (cursor.rowOffset > 0) parts.push(`o=${cursor.rowOffset}`);
    if (includeEmitted && cursor.emitted > 0) parts.push(`t=${cursor.emitted}`);
    if (cursor.incomplete) parts.push('inc=1');
    return parts.join('|');
}

function resolveVersionIndex(targetVersions: string[], versionName: string | null): number {
    if (!versionName) return 0;
    const idx = targetVersions.indexOf(versionName);
    return idx >= 0 ? idx : 0;
}

function resolveAccountBatchIndex(accountBatches: AccountRootRef[][], accountCode: string | null): number {
    if (!accountCode) return 0;
    const idx = accountBatches.findIndex((batch) => batch.some((a) => a.code === accountCode));
    return idx >= 0 ? idx : 0;
}

function isVersionFolderType(type: string): boolean {
    return type === 'VERSION_FOLDER' || type.endsWith('_FOLDER') || type === 'FOLDER';
}

function isInvalidVersionError(err: unknown): boolean {
    if (!(err instanceof Error)) return false;
    return /version is not valid|invalid version|version not found/i.test(err.message);
}

function chunkArray<T>(items: T[], size: number): T[][] {
    const out: T[][] = [];
    for (let i = 0; i < items.length; i += size) {
        out.push(items.slice(i, i + size));
    }
    return out;
}

async function runBounded<T>(items: T[], limit: number, worker: (item: T) => Promise<void>): Promise<void> {
    let idx = 0;
    const workers = Array.from({ length: Math.min(limit, items.length) }, async () => {
        while (idx < items.length) {
            const current = items[idx++];
            await worker(current);
        }
    });
    await Promise.all(workers);
}

function isTransientError(err: unknown): boolean {
    if (!(err instanceof Error)) return false;
    return /ECONNRESET|ETIMEDOUT|ENOTFOUND|fetch failed/i.test(err.message);
}

function delay(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
}
