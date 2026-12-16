import { describe, it, expect, vi } from 'vitest';
import type { UserInfo } from '@memberjunction/core';
import type { MJCompanyIntegrationEntity } from '@memberjunction/core-entities';
import { AdaptiveConnector } from '../AdaptiveConnector.js';
import { ADAPTIVE_CATALOG_OBJECTS, getAdaptiveCatalogObject } from '../AdaptiveCatalog.js';

const MOCK_USER = { ID: 'user-1', Name: 'Test User' } as unknown as UserInfo;

function makeCompanyIntegration(config?: Record<string, unknown>): MJCompanyIntegrationEntity {
    return {
        ID: 'ci-1',
        Configuration: config ? JSON.stringify(config) : null,
        CredentialID: null,
        APIKey: null,
    } as unknown as MJCompanyIntegrationEntity;
}

class TestableAdaptiveConnector extends AdaptiveConnector {
    public readonly sentCalls: Array<{ method: string; body: string }> = [];
    private readonly handler: (method: string, body: string) => string;

    constructor(handler: (method: string, body: string) => string) {
        super();
        this.handler = handler;
    }

    protected override async ResolveCredentials(): Promise<{
        AuthMode: 'Native';
        ApiEndpoint: string;
        Login: string;
        Password: string;
        CallerName: string;
    }> {
        return {
            AuthMode: 'Native',
            ApiEndpoint: 'https://api.adaptiveplanning.com/api/v40',
            Login: 'test@example.com',
            Password: 'secret',
            CallerName: 'MemberJunction-Test',
        };
    }

    protected override async PostXml(
        _endpoint: string,
        xmlBody: string,
        _timeoutMs: number,
        _maxRetries: number
    ): Promise<string> {
        const methodMatch = xmlBody.match(/\bmethod="([^"]+)"/);
        const method = methodMatch?.[1] ?? 'unknown';
        this.sentCalls.push({ method, body: xmlBody });
        return this.handler(method, xmlBody);
    }
}

describe('AdaptiveCatalog', () => {
    it('declares all core structural, optional, and AccountData objects with explicit primary keys', () => {
        expect(ADAPTIVE_CATALOG_OBJECTS.length).toBeGreaterThanOrEqual(22);
        for (const obj of ADAPTIVE_CATALOG_OBJECTS) {
            const pks = obj.Fields.filter((f) => f.IsPrimaryKey);
            expect(pks.length, `${obj.Name} must declare at least one IsPrimaryKey field`).toBeGreaterThanOrEqual(1);
            expect(obj.Description.length, `${obj.Name} description must be <= 255 chars`).toBeLessThanOrEqual(255);
            for (const f of obj.Fields) {
                expect(f.Description.length, `${obj.Name}.${f.Name} description must be <= 255 chars`).toBeLessThanOrEqual(255);
            }
        }
        expect(getAdaptiveCatalogObject('LevelAttribute')).toBeDefined();
        expect(getAdaptiveCatalogObject('AccountData')).toBeDefined();
    });
});

describe('AdaptiveConnector', () => {
    it('exposes the integration name', () => {
        expect(new AdaptiveConnector().IntegrationName).toBe('Adaptive');
    });

    it('tests connection using exportInstances', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            expect(method).toBe('exportInstances');
            return `<response success="true"><output><instances><instance code="MAIN" name="Acme Corp" tenantEnv="prod" systemCurrency="USD"/></instances></output></response>`;
        });

        const result = await connector.TestConnection(makeCompanyIntegration(), MOCK_USER);
        expect(result.Success).toBe(true);
        expect(result.Message).toContain('Acme Corp');
        expect(result.ServerVersion).toBe('v40');
    });

    it('returns failure from TestConnection on API error', async () => {
        const connector = new TestableAdaptiveConnector(
            () => `<response success="false"><messages><message key="error-auth">Invalid credentials</message></messages></response>`
        );
        const result = await connector.TestConnection(makeCompanyIntegration(), MOCK_USER);
        expect(result.Success).toBe(false);
        expect(result.Message).toContain('Invalid credentials');
    });

    it('discovers declared objects plus dynamic ModeledSheets when exportSheets is permitted', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportSheets') {
                return `<response success="true"><output><sheets>
                    <sheet id="1" name="Income Statement" type="STANDARD"/>
                    <sheet id="2" name="Workforce Plan" type="MODELED"/>
                </sheets></output></response>`;
            }
            return `<response success="true"><output/></response>`;
        });

        const objects = await connector.DiscoverObjects(makeCompanyIntegration(), MOCK_USER);
        const names = objects.map((o) => o.Name);
        expect(names).toContain('Version');
        expect(names).toContain('LevelAttribute');
        expect(names).toContain('AccountData');
        expect(names).toContain('ModeledSheet:Workforce Plan');
        expect(names).not.toContain('ModeledSheet:Income Statement');
    });

    it('gracefully skips exportSheets authorization errors and honors explicit config ModeledSheets', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportSheets') {
                return `<response success="false"><messages><message key="error-authorization-failure">User does not have required permission for exportSheets API.</message></messages></response>`;
            }
            return `<response success="true"><output/></response>`;
        });

        const objects = await connector.DiscoverObjects(
            makeCompanyIntegration({ ModeledSheets: ['CapEx Model'] }),
            MOCK_USER
        );
        expect(objects.map((o) => o.Name)).toContain('ModeledSheet:CapEx Model');
    });

    it('flattens recursive accounts with parentId and normalized booleans', async () => {
        const connector = new TestableAdaptiveConnector(() => `<response success="true"><output><accounts seqNo="1">
            <account id="10" code="REV" name="Revenue" isGroup="1" isAssumption="0">
                <account id="11" code="4000" name="Product Revenue" isGroup="0" isAssumption="0" owningSheetId="3"/>
            </account>
        </accounts></output></response>`);

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'Account',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(batch.HasMore).toBe(false);
        expect(batch.Records).toHaveLength(2);
        expect(batch.Records[0].ExternalID).toBe('10');
        expect(batch.Records[0].Fields.parentId).toBeNull();
        expect(batch.Records[0].Fields.isGroup).toBe(true);
        expect(batch.Records[1].ExternalID).toBe('11');
        expect(batch.Records[1].Fields.parentId).toBe('10');
        expect(batch.Records[1].Fields.isGroup).toBe(false);
    });

    it('extracts both recursive Level rows and LevelAttribute rows from exportLevels', async () => {
        const levelsXml = `<response success="true"><output><levels seqNo="5">
            <level id="100" name="Total" currency="USD" hasChildren="1">
                <attributes>
                    <attribute attributeId="1" name="Region" valueId="10" value="Global"/>
                </attributes>
                <level id="101" name="North America" currency="USD" hasChildren="0">
                    <attributes>
                        <attribute attributeId="1" name="Region" valueId="11" value="NA"/>
                        <attribute attributeId="2" name="Channel" valueId="20" value="Direct"/>
                    </attributes>
                </level>
            </level>
        </levels></output></response>`;

        const connector = new TestableAdaptiveConnector(() => levelsXml);

        const levelBatch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'Level',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(levelBatch.Records).toHaveLength(2);
        expect(levelBatch.Records[1].Fields.parentId).toBe('100');

        const attrBatch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'LevelAttribute',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(attrBatch.Records).toHaveLength(3);
        expect(attrBatch.Records[0].ExternalID).toBe('100::1::10');
        expect(attrBatch.Records[0].Fields.levelId).toBe('100');
        expect(attrBatch.Records[0].Fields.attributeId).toBe('1');
        expect(attrBatch.Records[0].Fields.valueId).toBe('10');
        expect(attrBatch.Records[0].Fields.value).toBe('Global');
    });

    it('slices AccountData across all non-virtual versions and account subtrees preserving raw CSV columns', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions>
                    <version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/>
                    <version id="2" name="Budget 2026" type="PLAN" isVirtual="0" isDefaultVersion="0"/>
                    <version id="3" name="Virtual Variance" type="PLAN" isVirtual="1" isDefaultVersion="0"/>
                </versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts>
                    <account id="10" code="REV" name="Revenue" isAssumption="0"/>
                    <account id="20" code="EXP" name="Expense" isAssumption="0"/>
                </accounts></output></response>`;
            }
            if (method === 'exportData') {
                const verMatch = body.match(/<version name="([^"]+)"/);
                const acctMatch = body.match(/<account code="([^"]+)"/);
                const ver = verMatch?.[1] ?? 'Unknown';
                const acct = acctMatch?.[1] ?? 'Unknown';
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,04/2021,05/2021
"${acct} Line","${acct}","US Sales",${ver === 'Actuals' ? '100,200' : '150,250'}]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ AccountBatchSize: 1 });
        const allRecords = [];
        let cursor: string | undefined;
        let pages = 0;

        do {
            const batch = await connector.FetchChanges({
                CompanyIntegration: ci,
                ObjectName: 'AccountData',
                WatermarkValue: null,
                BatchSize: 100,
                ContextUser: MOCK_USER,
                CurrentCursor: cursor,
            });
            allRecords.push(...batch.Records);
            cursor = batch.NextCursor;
            pages++;
            if (!batch.HasMore) break;
        } while (pages < 10);

        // 2 non-virtual versions (Virtual Variance skipped) x 2 account roots = 4 slices
        expect(pages).toBe(4);
        expect(allRecords).toHaveLength(4);
        expect(allRecords[0].Fields.Version).toBe('Actuals');
        expect(allRecords[0].Fields['Account Code']).toBe('REV');
        expect(allRecords[0].Fields['P_04_2021']).toBe('100');
        expect(allRecords[0].Fields['P_05_2021']).toBe('200');
        expect(allRecords[0].ExternalID).toBe('Actuals::REV::US Sales');

        expect(allRecords[2].Fields.Version).toBe('Budget 2026');
        expect(allRecords[2].Fields['P_04_2021']).toBe('150');
        expect(allRecords[2].ExternalID).toBe('Budget 2026::REV::US Sales');

        // Confirm v39+ explicit account filter with includeDescendants="true"
        const exportDataCalls = connector.sentCalls.filter((c) => c.method === 'exportData');
        expect(exportDataCalls).toHaveLength(4);
        expect(exportDataCalls[0].body).toContain('includeDescendants="true"');
        expect(exportDataCalls[0].body).toContain('stream="true"');
    });

    it('expands a single top-level root account into child subtrees so exportData stays cleanly sliced', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions>
                    <version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/>
                </versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts>
                    <account id="1" code="ALL" name="All Accounts" isGroup="1" isAssumption="0">
                        <account id="2" code="REV" name="Revenue" isGroup="1" isAssumption="0"/>
                        <account id="3" code="COGS" name="Cost of Goods" isGroup="1" isAssumption="0"/>
                        <account id="4" code="OPEX" name="Operating Expenses" isGroup="1" isAssumption="0"/>
                    </account>
                </accounts></output></response>`;
            }
            if (method === 'exportData') {
                const acctMatch = body.match(/<account code="([^"]+)"/);
                const acct = acctMatch?.[1] ?? 'Unknown';
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,04/2021
"${acct}","${acct}","US Sales",100]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ AccountBatchSize: 1 });
        const first = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        // With 1 wrapper root kept (includeDescendants=false) plus 3 expanded child subtrees and AccountBatchSize=1,
        // slice 1 stays on Actuals and advances to the first child subtree (REV).
        expect(first.HasMore).toBe(true);
        expect(first.NextCursor).toBe('vn=Actuals|ac=REV');
    });

    it('unions declared AccountData fields with live sampled CSV period columns in IntrospectSchema', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,04/2021,05/2021
"Revenue","4000","US Sales",1000,2000]]></output></response>`;
            }
            if (method === 'exportSheets') {
                return `<response success="false"><messages><message key="error-authorization-failure">Denied</message></messages></response>`;
            }
            return `<response success="true"><output/></response>`;
        });

        const schema = await connector.IntrospectSchema(makeCompanyIntegration(), MOCK_USER);
        const acctData = schema.Objects.find((o) => o.ExternalName === 'AccountData');
        expect(acctData).toBeDefined();
        const fieldNames = acctData!.Fields.map((f) => f.Name);
        expect(fieldNames).toContain('RowKey');
        expect(fieldNames).toContain('Version');
        expect(fieldNames).toContain('P_04_2021');
        expect(fieldNames).toContain('P_05_2021');
    });

    it('fetches dynamic ModeledSheet rows preserving raw CSV columns', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Budget 2026" type="PLAN" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportConfigurableModelData') {
                expect(body).toContain('name="Workforce Plan"');
                expect(body).toContain('isGetAllRows="true"');
                return `<response><output><![CDATA[Row ID,Level Name,Employee Title,01/2026,02/2026
"r-1","Engineering","Staff Engineer",15000,15000]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'ModeledSheet:Workforce Plan',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(batch.HasMore).toBe(false);
        expect(batch.Records).toHaveLength(1);
        expect(batch.Records[0].Fields.Version).toBe('Budget 2026');
        expect(batch.Records[0].Fields['Employee Title']).toBe('Staff Engineer');
        expect(batch.Records[0].Fields['P_01_2026']).toBe('15000');
    });

    it('returns empty batch with warning when an optional permission-gated object is denied', async () => {
        const connector = new TestableAdaptiveConnector(() =>
            `<response success="false"><messages><message key="exception-caught">Caught Exception: Insufficient permissions: this API requires User Admin permission</message></messages></response>`
        );

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'User',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(batch.Records).toHaveLength(0);
        expect(batch.HasMore).toBe(false);
        expect(batch.Warnings?.length).toBeGreaterThan(0);
    });

    it('excludes VERSION_FOLDER entries when fetching AccountData', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions>
                    <version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/>
                    <version id="2" name="Archive Folder" type="VERSION_FOLDER" isVirtual="0" isDefaultVersion="0">
                        <version id="3" name="Budget 2026" type="PLANNING" isVirtual="0" isDefaultVersion="0"/>
                    </version>
                </versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                if (body.includes('name="Archive Folder"')) {
                    return `<response><messages><message type="ERROR">Version is not valid.</message></messages></response>`;
                }
                const ver = body.match(/<version name="([^"]+)"/)?.[1] ?? 'Unknown';
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"Revenue","REV","US",100]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ AccountBatchSize: 5 });
        const allRecords = [];
        let cursor: string | undefined;
        for (let i = 0; i < 10; i++) {
            const batch = await connector.FetchChanges({
                CompanyIntegration: ci,
                ObjectName: 'AccountData',
                WatermarkValue: null,
                BatchSize: 100,
                ContextUser: MOCK_USER,
                CurrentCursor: cursor,
            });
            allRecords.push(...batch.Records);
            cursor = batch.NextCursor;
            if (!batch.HasMore) break;
        }

        expect(allRecords.map((r) => r.Fields.Version)).toEqual(['Actuals', 'Budget 2026']);
        const folderCalls = connector.sentCalls.filter((c) => c.method === 'exportData' && c.body.includes('Archive Folder'));
        expect(folderCalls).toHaveLength(0);
    });

    it('skips invalid versions with a warning instead of aborting remaining AccountData versions', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions>
                    <version id="1" name="Broken Version" type="PLANNING" isVirtual="0" isDefaultVersion="0"/>
                    <version id="2" name="Budget 2026" type="PLANNING" isVirtual="0" isDefaultVersion="0"/>
                </versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                if (body.includes('Broken Version')) {
                    return `<response><messages><message type="ERROR">Version is not valid.</message></messages></response>`;
                }
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"Revenue","REV","US",250]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ AccountBatchSize: 5 });
        const allRecords = [];
        const allWarnings = [];
        let cursor: string | undefined;
        for (let i = 0; i < 10; i++) {
            const batch = await connector.FetchChanges({
                CompanyIntegration: ci,
                ObjectName: 'AccountData',
                WatermarkValue: null,
                BatchSize: 100,
                ContextUser: MOCK_USER,
                CurrentCursor: cursor,
            });
            allRecords.push(...batch.Records);
            if (batch.Warnings) allWarnings.push(...batch.Warnings);
            cursor = batch.NextCursor;
            if (!batch.HasMore) break;
        }

        expect(allRecords).toHaveLength(1);
        expect(allRecords[0].Fields.Version).toBe('Budget 2026');
        expect(allWarnings.some((w) => w.Code === 'ADAPTIVE_VERSION_SKIPPED')).toBe(true);
    });

    it('advances past empty AccountData slices without returning empty batches', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts>
                    <account id="1" code="EMPTY1" name="Empty 1" isAssumption="0"/>
                    <account id="2" code="EMPTY2" name="Empty 2" isAssumption="0"/>
                    <account id="3" code="REV" name="Revenue" isAssumption="0"/>
                </accounts></output></response>`;
            }
            if (method === 'exportData') {
                if (body.includes('code="REV"')) {
                    return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"Revenue","REV","US",500]]></output></response>`;
                }
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration({ AccountBatchSize: 1 }),
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(batch.Records).toHaveLength(1);
        expect(batch.Records[0].Fields['Account Code']).toBe('REV');
        expect(batch.HasMore).toBe(false);
    });

    it('honors ctx.BatchSize with offset pagination on metadata objects using one XML call', async () => {
        const connector = new TestableAdaptiveConnector(() => `<response success="true"><output><levels>
            <level id="1" name="L1"/><level id="2" name="L2"/><level id="3" name="L3"/>
            <level id="4" name="L4"/><level id="5" name="L5"/>
        </levels></output></response>`);

        const ci = makeCompanyIntegration();
        const pageSizes: number[] = [];
        const allIds: string[] = [];
        let cursor: string | undefined;

        for (let i = 0; i < 10; i++) {
            const batch = await connector.FetchChanges({
                CompanyIntegration: ci,
                ObjectName: 'Level',
                WatermarkValue: null,
                BatchSize: 2,
                ContextUser: MOCK_USER,
                CurrentCursor: cursor,
            });
            pageSizes.push(batch.Records.length);
            allIds.push(...batch.Records.map((r) => r.ExternalID));
            cursor = batch.NextCursor;
            if (!batch.HasMore) break;
        }

        expect(pageSizes).toEqual([2, 2, 1]);
        expect(allIds).toEqual(['1', '2', '3', '4', '5']);
        expect(connector.sentCalls.filter((c) => c.method === 'exportLevels')).toHaveLength(1);
    });

    it('honors ctx.BatchSize within an AccountData slice without re-calling exportData', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"Rev","REV","L1",1
"Rev","REV","L2",2
"Rev","REV","L3",3
"Rev","REV","L4",4
"Rev","REV","L5",5]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ AccountBatchSize: 5 });
        const pageSizes: number[] = [];
        const allLevels: string[] = [];
        let cursor: string | undefined;

        for (let i = 0; i < 10; i++) {
            const batch = await connector.FetchChanges({
                CompanyIntegration: ci,
                ObjectName: 'AccountData',
                WatermarkValue: null,
                BatchSize: 2,
                ContextUser: MOCK_USER,
                CurrentCursor: cursor,
            });
            pageSizes.push(batch.Records.length);
            allLevels.push(...batch.Records.map((r) => String(r.Fields['Level Name'])));
            cursor = batch.NextCursor;
            if (!batch.HasMore) break;
        }

        expect(pageSizes).toEqual([2, 2, 1]);
        expect(allLevels).toEqual(['L1', 'L2', 'L3', 'L4', 'L5']);
        expect(connector.sentCalls.filter((c) => c.method === 'exportData')).toHaveLength(1);
    });

    it('supports optional Accounts and MaxRecordsPerObject configuration for fast subset syncs', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportLevels') {
                return `<response success="true"><output><levels>
                    <level id="1" name="L1"/><level id="2" name="L2"/><level id="3" name="L3"/><level id="4" name="L4"/>
                </levels></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"Rev","REV","L1",1
"Rev","REV","L2",2
"Rev","REV","L3",3
"Rev","REV","L4",4]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ Accounts: ['REV'], MaxRecordsPerObject: 2 });

        const levelBatch = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'Level',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(levelBatch.Records).toHaveLength(2);
        expect(levelBatch.HasMore).toBe(false);

        const dataBatch = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(dataBatch.Records).toHaveLength(2);
        expect(dataBatch.HasMore).toBe(false);
        expect(connector.sentCalls.filter((c) => c.method === 'exportAccounts')).toHaveLength(0);
    });

    it('prefixes digit-leading CSV period headers so generated SQL and GraphQL column names are valid identifiers', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026,02/2026
"Revenue","REV","US",100,200]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(batch.Records).toHaveLength(1);
        expect(batch.Records[0].Fields['P_01_2026']).toBe('100');
        expect(batch.Records[0].Fields['P_02_2026']).toBe('200');
        expect(batch.Records[0].Fields['01/2026']).toBeUndefined();
        for (const key of Object.keys(batch.Records[0].Fields)) {
            const sqlCandidate = key.replace(/[^A-Za-z0-9_]+/g, '_');
            expect(sqlCandidate).toMatch(/^[A-Za-z_][A-Za-z0-9_]*$/);
        }
    });

    it('discovers and parses standard-sheet, modeled-sheet, and cube-sheet elements from exportSheets', async () => {
        const sheetsXml = `<response success="true"><output><sheets>
            <standard-sheet id="101" name="Operating Expenses" description="OpEx"/>
            <modeled-sheet id="1" name="Personnel" description="Headcount"/>
            <cube-sheet id="50" name="Sales Cube" description="Allocations"/>
        </sheets></output></response>`;
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportSheets') return sheetsXml;
            return `<response success="true"><output/></response>`;
        });

        const discovered = await connector.DiscoverObjects(makeCompanyIntegration(), MOCK_USER);
        expect(discovered.map((o) => o.Name)).toContain('ModeledSheet:Personnel');
        expect(discovered.map((o) => o.Name)).not.toContain('ModeledSheet:Operating Expenses');
        expect(discovered.map((o) => o.Name)).not.toContain('ModeledSheet:Sales Cube');

        const sheetBatch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'Sheet',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(sheetBatch.Records).toHaveLength(3);
        expect(sheetBatch.Records.map((r) => ({ id: r.ExternalID, type: r.Fields.type }))).toEqual([
            { id: '101', type: 'STANDARD' },
            { id: '1', type: 'MODELED' },
            { id: '50', type: 'CUBE' },
        ]);
    });

    it('sends <modeled-sheet> with isGetAllRows="true" and includeAllColumns="true" for ModeledSheet exports', async () => {
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Budget 2026" type="PLANNING" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportConfigurableModelData') {
                expect(body).toContain('<modeled-sheet');
                expect(body).toContain('name="Personnel"');
                expect(body).toContain('isGetAllRows="true"');
                expect(body).toContain('includeAllColumns="true"');
                expect(body).not.toContain('<sheet ');
                return `<response><output><![CDATA[InternalID,Level Name,Employee Title,01/2026
"row-99","Engineering","Staff Engineer",15000]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration(),
            ObjectName: 'ModeledSheet:Personnel',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(batch.Records).toHaveLength(1);
        expect(batch.Records[0].ExternalID).toBe('Budget 2026::row-99');
    });

    it('rejects a ModeledSheet export that has no stable row identifier column instead of hashing cell values', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Budget 2026" type="PLANNING" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportConfigurableModelData') {
                return `<response><output><![CDATA[Level Name,Employee Title,01/2026
"Engineering","Staff Engineer",15000]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        await expect(
            connector.FetchChanges({
                CompanyIntegration: makeCompanyIntegration(),
                ObjectName: 'ModeledSheet:NoIdSheet',
                WatermarkValue: null,
                BatchSize: 100,
                ContextUser: MOCK_USER,
            })
        ).rejects.toThrow(/stable row identifier/i);
    });

    it('builds AccountData RowKey only from Version, Account Code, Level Name, and configured Dimensions regardless of period header format', async () => {
        let value = 100;
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,Region,Q1-FY26,2026,P01-2026
"Revenue","REV","US","West",${value},${value + 1},${value + 2}]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ Dimensions: ['Region'] });
        const run1 = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        value = 9999;
        const run2 = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(run1.Records[0].ExternalID).toBe('Actuals::REV::US::West');
        expect(run2.Records[0].ExternalID).toBe(run1.Records[0].ExternalID);
    });

    it('preserves expanded parent accounts with includeDescendants="false" so parent rows are not lost', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts>
                    <account id="1" code="ALL" name="All Accounts" isGroup="1" isAssumption="0">
                        <account id="2" code="REV" name="Revenue" isGroup="1" isAssumption="0"/>
                        <account id="3" code="COGS" name="Cost of Goods" isGroup="1" isAssumption="0"/>
                    </account>
                </accounts></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"All","ALL","US",100]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration({ AccountBatchSize: 10 }),
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        const exportCall = connector.sentCalls.find((c) => c.method === 'exportData');
        expect(exportCall?.body).toContain('<account code="ALL" isAssumption="false" includeDescendants="false"/>');
        expect(exportCall?.body).toContain('<account code="REV" isAssumption="false" includeDescendants="true"/>');
        expect(exportCall?.body).toContain('<account code="COGS" isAssumption="false" includeDescendants="true"/>');
    });

    it('warns and reports SourceTotalRecords when MaxRecordsPerObject truncates or a version is skipped so orphans are not deleted', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportLevels') {
                return `<response success="true"><output><levels>
                    <level id="1" name="L1"/><level id="2" name="L2"/><level id="3" name="L3"/><level id="4" name="L4"/>
                </levels></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const batch = (await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration({ MaxRecordsPerObject: 2 }),
            ObjectName: 'Level',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        })) as { Records: unknown[]; HasMore: boolean; Warnings?: Array<{ Code: string }>; SourceTotalRecords?: number };

        expect(batch.Records).toHaveLength(2);
        expect(batch.HasMore).toBe(false);
        expect(batch.Warnings?.some((w) => w.Code === 'ADAPTIVE_RECORD_LIMIT_REACHED')).toBe(true);
        expect(batch.SourceTotalRecords).toBe(4);
    });

    it('uses stable version name and account code in AccountData cursor so mid-run version insertions do not shift slices', async () => {
        let includeExtraVersion = false;
        const connector = new TestableAdaptiveConnector((method, body) => {
            if (method === 'exportVersions') {
                const extra = includeExtraVersion
                    ? '<version id="0" name="New Preceding Version" type="PLANNING" isVirtual="0" isDefaultVersion="0"/>'
                    : '';
                return `<response success="true"><output><versions>
                    ${extra}
                    <version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/>
                    <version id="2" name="Budget 2026" type="PLANNING" isVirtual="0" isDefaultVersion="0"/>
                </versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts>
                    <account id="10" code="REV" name="Revenue" isAssumption="0"/>
                    <account id="20" code="EXP" name="Expense" isAssumption="0"/>
                </accounts></output></response>`;
            }
            if (method === 'exportData') {
                const ver = body.match(/<version name="([^"]+)"/)?.[1] ?? 'Unknown';
                const acct = body.match(/<account code="([^"]+)"/)?.[1] ?? 'Unknown';
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"${acct}","${acct}","US",100]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const ci = makeCompanyIntegration({ AccountBatchSize: 1 });
        const page1 = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });
        expect(page1.Records[0].Fields.Version).toBe('Actuals');
        expect(page1.Records[0].Fields['Account Code']).toBe('REV');
        expect(page1.NextCursor).toContain('Actuals');
        expect(page1.NextCursor).toContain('EXP');

        // Simulate cache expiry + new version inserted at index 0 before resuming from NextCursor
        includeExtraVersion = true;
        (connector as unknown as { planContextCache: Map<string, unknown> }).planContextCache.clear();

        const page2 = await connector.FetchChanges({
            CompanyIntegration: ci,
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
            CurrentCursor: page1.NextCursor,
        });
        expect(page2.Records[0].Fields.Version).toBe('Actuals');
        expect(page2.Records[0].Fields['Account Code']).toBe('EXP');
    });

    it('uses a longer default timeout for exportData, does not retry AbortError, and names method and timeout in the error', async () => {
        const seenTimeouts: number[] = [];
        class TimeoutTestConnector extends AdaptiveConnector {
            protected override async ResolveCredentials() {
                return {
                    AuthMode: 'Native' as const,
                    ApiEndpoint: 'https://api.adaptiveplanning.com/api/v40',
                    Login: 'test@example.com',
                    Password: 'secret',
                    CallerName: 'MemberJunction-Test',
                };
            }
            protected override async PostXml(
                endpoint: string,
                xmlBody: string,
                timeoutMs: number,
                maxRetries: number,
                methodName?: string
            ): Promise<string> {
                if (xmlBody.includes('method="exportVersions"')) {
                    return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
                }
                if (xmlBody.includes('method="exportAccounts"')) {
                    return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
                }
                seenTimeouts.push(timeoutMs);
                return super.PostXml(endpoint, xmlBody, timeoutMs, maxRetries, methodName);
            }
        }

        const originalFetch = globalThis.fetch;
        let fetchAttempts = 0;
        globalThis.fetch = vi.fn(async () => {
            fetchAttempts++;
            const err = new Error('The operation was aborted');
            err.name = 'AbortError';
            throw err;
        }) as unknown as typeof fetch;

        try {
            const connector = new TimeoutTestConnector();
            await expect(
                connector.FetchChanges({
                    CompanyIntegration: makeCompanyIntegration(),
                    ObjectName: 'AccountData',
                    WatermarkValue: null,
                    BatchSize: 100,
                    ContextUser: MOCK_USER,
                })
            ).rejects.toThrow(/exportData.*timed out.*120000ms/i);
            expect(seenTimeouts[0]).toBeGreaterThanOrEqual(120000);
            expect(fetchAttempts).toBe(1);
        } finally {
            globalThis.fetch = originalFetch;
        }
    });

    it('emits warnings for partial TimeSpan configuration and unknown configured version names', async () => {
        const connector = new TestableAdaptiveConnector((method) => {
            if (method === 'exportVersions') {
                return `<response success="true"><output><versions><version id="1" name="Actuals" type="ACTUALS" isVirtual="0" isDefaultVersion="1"/></versions></output></response>`;
            }
            if (method === 'exportAccounts') {
                return `<response success="true"><output><accounts><account id="10" code="REV" name="Revenue" isAssumption="0"/></accounts></output></response>`;
            }
            if (method === 'exportData') {
                return `<response><output><![CDATA[Account Name,Account Code,Level Name,01/2026
"Revenue","REV","US",100]]></output></response>`;
            }
            throw new Error(`Unexpected method ${method}`);
        });

        const batch = await connector.FetchChanges({
            CompanyIntegration: makeCompanyIntegration({
                TimeSpanStart: '01/2026',
                Versions: ['DoesNotExist'],
            }),
            ObjectName: 'AccountData',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: MOCK_USER,
        });

        expect(batch.Records).toHaveLength(0);
        expect(batch.Warnings?.some((w) => w.Code === 'ADAPTIVE_PARTIAL_TIMESPAN')).toBe(true);
        expect(batch.Warnings?.some((w) => w.Code === 'ADAPTIVE_UNKNOWN_VERSION')).toBe(true);
    });
});
