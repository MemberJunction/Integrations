/**
 * Fonteva no-creds SYNC tests — camelCase/API-name mapping, FDService wrapper parsing,
 * SOQL filter construction, and custom-field passthrough.
 *
 * Implements fontevacontext.md §4 (camelCase ↔ API-name mapping + wrapper), §5 (SOQL
 * filters), and the custom-column-capture contract. These are vitest unit tests against
 * the mocked connector — no MJAPI, no DB, no live calls. Reuses the MockedFontevaConnector
 * pattern from FontevaConnector.test.ts (overrides fetch + IntegrationEngineBase).
 *
 * SCOPE: record SYNC behavior only. FDService ACTION services (pay-an-order, item-price,
 * subscription-renewal) are out-of-scope Actions and are NOT tested here.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { FontevaConnector } from '../FontevaConnector.js';
import { IntegrationEngineBase } from '@memberjunction/integration-engine-base';
import type { MJCompanyIntegrationEntity, MJIntegrationObjectEntity } from '@memberjunction/core-entities';
import type { UserInfo } from '@memberjunction/core';
import { IntegrationEngine, type FetchBatchResult, type FetchContext } from '@memberjunction/integration-engine';
import {
    FDSERVICE_ORDERS,
    wrapFontevaService,
    CONTACT_WITH_CUSTOM_FIELDS,
    CUSTOM_FIELD_NAMES,
    SALES_ORDERS,
    SALES_ORDER_LINES,
    CONTACTS,
    ACCOUNTS,
    REGISTRATIONS,
    EVENTS,
    DUPLICATE_CONTACT_PAIR,
    MEMBER_VS_NONMEMBER_PRICE,
    ITEMS,
    FIXTURE_COUNTS,
    soqlResponse,
    describeResponse,
    fieldNamesOf,
} from './fixtures/fonteva-rich/fonteva-rich-fixtures.js';

// ─── Shared mock scaffolding (mirrors FontevaConnector.test.ts) ─────────

const contextUser = {} as UserInfo;

function createMockCompanyIntegration(configOverrides?: Record<string, unknown>): MJCompanyIntegrationEntity {
    const config = JSON.stringify({
        loginUrl: 'https://login.salesforce.com',
        clientId: 'test-consumer-key',
        username: 'test@example.com',
        privateKey: '-----BEGIN RSA PRIVATE KEY-----\nfake-key\n-----END RSA PRIVATE KEY-----',
        apiVersion: '61.0',
        ...configOverrides,
    });
    return {
        IntegrationID: 'fonteva-integration-id',
        Configuration: config,
        CredentialID: null,
    } as unknown as MJCompanyIntegrationEntity;
}

function mockTokenResponse(instanceUrl = 'https://na1.my.salesforce.com'): Response {
    return {
        ok: true, status: 200, headers: new Headers(),
        json: async () => ({ access_token: 'mock-token', instance_url: instanceUrl, token_type: 'Bearer' }),
        text: async () => '',
    } as unknown as Response;
}

function mockApiResponse(body: unknown, status = 200, headers?: Record<string, string>): Response {
    const h = new Headers(headers);
    return {
        ok: status >= 200 && status < 300, status, headers: h,
        json: async () => body, text: async () => JSON.stringify(body),
    } as unknown as Response;
}

/** Per-IO Configuration: friendly IO name → backing sObject + FDService path. */
const IO_CONFIGS: Record<string, {
    BackingSObject: string; Namespace: string; FDServiceWrapper: string;
    AccessPath: { primary: string; fdServicePath: string; salesforceSObjectPath: string; soqlObject: string };
}> = {
    SalesOrder: {
        BackingSObject: 'OrderApi__Sales_Order__c',
        Namespace: 'OrderApi',
        FDServiceWrapper: 'Order',
        AccessPath: {
            primary: 'FDService',
            fdServicePath: '/services/apexrest/FDService/OrderService',
            salesforceSObjectPath: '/services/data/v{version}/sobjects/OrderApi__Sales_Order__c',
            soqlObject: 'OrderApi__Sales_Order__c',
        },
    },
    Contact: {
        BackingSObject: 'Contact',
        Namespace: 'OrderApi',
        FDServiceWrapper: 'Contact',
        AccessPath: {
            primary: 'Salesforce',
            fdServicePath: '/services/apexrest/FDService/ContactService',
            salesforceSObjectPath: '/services/data/v{version}/sobjects/Contact',
            soqlObject: 'Contact',
        },
    },
};

function mockEngineObjects() {
    vi.spyOn(IntegrationEngineBase, 'Instance', 'get').mockReturnValue({
        GetIntegrationObject: (_integrationID: string, objectName: string): MJIntegrationObjectEntity | undefined => {
            const cfg = IO_CONFIGS[objectName];
            if (!cfg) return undefined;
            return { Configuration: JSON.stringify(cfg) } as unknown as MJIntegrationObjectEntity;
        },
        IntegrationObjects: [],
    } as unknown as IntegrationEngineBase);
}

// ─── Test suite ─────────────────────────────────────────────────────────

describe('Fonteva rich fixture dataset (§11) — integrity + FK consistency', () => {
    it('has the dataset cardinality the spec calls for', () => {
        expect(FIXTURE_COUNTS.Account).toBe(3);
        expect(FIXTURE_COUNTS.Contact).toBe(10);
        expect(FIXTURE_COUNTS.Membership).toBe(4);
        expect(FIXTURE_COUNTS.Subscription).toBe(3);
        expect(FIXTURE_COUNTS.Item).toBe(5);
        expect(FIXTURE_COUNTS.Event).toBe(3);
        expect(FIXTURE_COUNTS.Registration).toBe(6);
        expect(FIXTURE_COUNTS.SalesOrder).toBe(4);
        expect(FIXTURE_COUNTS.SalesOrderLine).toBe(8);
        expect(FIXTURE_COUNTS.EPayment).toBe(3);
        expect(FIXTURE_COUNTS.Receipt).toBe(2);
        expect(FIXTURE_COUNTS.Journal).toBe(2);
        expect(FIXTURE_COUNTS.Store).toBe(2);
        expect(FIXTURE_COUNTS.CustomFields).toBe(5);
    });

    it('keys every record by a well-formed, unique Salesforce 18-char Id', () => {
        const all = [...ACCOUNTS, ...CONTACTS, ...ITEMS, ...EVENTS, ...REGISTRATIONS, ...SALES_ORDERS, ...SALES_ORDER_LINES];
        const ids = all.map(r => r.Id);
        expect(ids.every(id => /^[A-Za-z0-9]{15}AAA$/.test(id))).toBe(true);
        expect(new Set(ids).size).toBe(ids.length); // all unique
    });

    it('keeps order-line → order and registration → event/contact FKs referential', () => {
        const orderIds = new Set(SALES_ORDERS.map(o => o.Id));
        for (const line of SALES_ORDER_LINES) {
            expect(orderIds.has(line.OrderApi__Sales_Order__c as string)).toBe(true);
        }
        const eventIds = new Set(EVENTS.map(e => e.Id));
        const contactIds = new Set(CONTACTS.map(c => c.Id));
        for (const reg of REGISTRATIONS) {
            expect(eventIds.has(reg.EventApi__Event__c as string)).toBe(true);
            expect(contactIds.has(reg.EventApi__Contact__c as string)).toBe(true);
        }
    });

    it('carries the documented edge cases (duplicate, cancelled, failed pay, expired sub, member price)', () => {
        // Duplicate contact pair — distinct Ids, case-different same email.
        expect(DUPLICATE_CONTACT_PAIR.original.Id).not.toBe(DUPLICATE_CONTACT_PAIR.duplicate.Id);
        expect(DUPLICATE_CONTACT_PAIR.original.Email.toLowerCase())
            .toBe(DUPLICATE_CONTACT_PAIR.duplicate.Email.toLowerCase());
        // Cancelled registration present.
        expect(REGISTRATIONS.some(r => r.EventApi__Status__c === 'Cancelled')).toBe(true);
        // Member vs nonmember price pair: member price strictly cheaper.
        expect(MEMBER_VS_NONMEMBER_PRICE.memberPrice).toBeLessThan(MEMBER_VS_NONMEMBER_PRICE.listPrice);
        const item1 = ITEMS.find(i => i.Id === MEMBER_VS_NONMEMBER_PRICE.itemId);
        expect(item1?.OrderApi__Member_Price__c).toBe(MEMBER_VS_NONMEMBER_PRICE.memberPrice);
        // A tax line and an inactive item exist.
        expect(SALES_ORDER_LINES.some(l => l.OrderApi__Line_Type__c === 'Tax')).toBe(true);
        expect(ITEMS.some(i => i.OrderApi__Is_Active__c === false)).toBe(true);
    });
});

describe('FontevaConnector — camelCase mapping + FDService wrapper parsing (§4)', () => {
    let connector: FontevaConnector;
    let fetchSpy: ReturnType<typeof vi.spyOn>;
    let capturedUrls: string[];
    let capturedMethods: string[];

    beforeEach(() => {
        connector = new FontevaConnector();
        capturedUrls = [];
        capturedMethods = [];
        fetchSpy = vi.spyOn(globalThis, 'fetch');
        vi.mock('jsonwebtoken', () => ({ default: { sign: () => 'mock-jwt-assertion' } }));
    });
    afterEach(() => { vi.restoreAllMocks(); });

    function setupMock(apiResponses: Array<{ body: unknown; status?: number; headers?: Record<string, string> }>) {
        let i = 0;
        fetchSpy.mockImplementation(async (input: string | URL | Request, init?: RequestInit) => {
            const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
            if (url.includes('/services/oauth2/token')) return mockTokenResponse();
            capturedUrls.push(url);
            capturedMethods.push(init?.method ?? 'GET');
            const cfg = apiResponses[i] ?? apiResponses[apiResponses.length - 1];
            i++;
            return mockApiResponse(cfg.body, cfg.status ?? 200, cfg.headers);
        });
    }

    it('parses the {records:[...]} FDService envelope and surfaces camelCase fields verbatim', async () => {
        mockEngineObjects();
        // FDService OrderService returns camelCase wrapper records under `records`.
        setupMock([{ body: { records: FDSERVICE_ORDERS } }]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: '2026-01-01T00:00:00.000Z',
            BatchSize: 100,
            ContextUser: contextUser,
        };
        const result = await connector.FetchChanges(ctx);

        expect(capturedUrls[0]).toContain('/services/apexrest/FDService/OrderService');
        expect(result.Records.length).toBe(4);

        // The connector preserves the camelCase wrapper keys verbatim (isPosted, balanceDue) —
        // it does NOT eagerly remap them to OrderApi__Is_Posted__c. Full-record passthrough.
        const first = result.Records[0];
        expect(first.ExternalID).toBe(SALES_ORDERS[0].Id);
        expect(first.ObjectType).toBe('SalesOrder');
        expect(first.Fields).toHaveProperty('isPosted', true);
        expect(first.Fields).toHaveProperty('balanceDue', 0);
        expect(first.Fields).toHaveProperty('status', 'Posted');
        // The camelCase id maps onto ExternalID but stays in Fields too.
        expect(first.Fields).toHaveProperty('id', SALES_ORDERS[0].Id);
    });

    it('preserves a custom field carried through the FDService wrapper (custom-column capture)', async () => {
        mockEngineObjects();
        setupMock([{ body: { records: FDSERVICE_ORDERS } }]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: contextUser,
        };
        const result = await connector.FetchChanges(ctx);

        // The synthetic camelCase custom field `customExternalRef` must survive in Fields —
        // nothing hand-filtered the record down to a known subset.
        expect(result.Records[0].Fields).toHaveProperty('customExternalRef', 'EXT-1000');
        expect(result.Records[3].Fields).toHaveProperty('customExternalRef', 'EXT-1003');
    });

    it('handles the documented service wrapper shape and an empty data payload', async () => {
        mockEngineObjects();
        setupMock([{ body: wrapFontevaService([]) }]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: contextUser,
        };
        const result = await connector.FetchChanges(ctx);
        expect(result.Records.length).toBe(0);
        expect(result.HasMore).toBe(false);
        expect(result.NewWatermarkValue).toBeUndefined();
    });

    it('advances the watermark past the max SystemModstamp seen in an FDService batch', async () => {
        mockEngineObjects();
        // Records out of chronological order — connector must pick the MAX, not the last.
        const outOfOrder = [
            { id: 'a06000000000003AAA', name: 'SO-c', SystemModstamp: '2026-02-20T13:10:00.000Z' },
            { id: 'a06000000000001AAA', name: 'SO-a', SystemModstamp: '2026-02-20T13:00:00.000Z' },
            { id: 'a06000000000002AAA', name: 'SO-b', SystemModstamp: '2026-02-20T13:05:00.000Z' },
        ];
        setupMock([{ body: { records: outOfOrder } }]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 100,
            ContextUser: contextUser,
        };
        const result = await connector.FetchChanges(ctx);
        // Max is 13:10:00 (record 0), advanced +1ms — NOT 13:05:00 (the last record).
        expect(result.NewWatermarkValue).toBe('2026-02-20T13:10:00.001Z');
    });

    describe('documented { data: [...] } envelope, errors and diagnostics', () => {
        /** One FDService read of SalesOrder against a canned body. */
        async function read(body: unknown, overrides: Partial<FetchContext> = {}, status = 200) {
            mockEngineObjects();
            setupMock([{ body, status }]);
            return connector.FetchChanges({
                CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
                ObjectName: 'SalesOrder',
                WatermarkValue: '2026-01-01T00:00:00.000Z',
                BatchSize: 100,
                ContextUser: contextUser,
                ...overrides,
            });
        }
        const codes = (batch: { Warnings?: Array<{ Code: string }> }) => (batch.Warnings ?? []).map(w => w.Code);

        it('reads a populated documented wrapper: identity, mapped fields, overflow and watermark', async () => {
            const result = await read(wrapFontevaService(FDSERVICE_ORDERS), { RequestedSourceFields: ['name', 'isPosted'] });

            expect(result.Records.map(r => r.ExternalID)).toEqual(SALES_ORDERS.map(o => o.Id));
            expect(result.Records[0].ObjectType).toBe('SalesOrder');
            expect(result.Records[0].Fields).toMatchObject({ isPosted: true, name: FDSERVICE_ORDERS[0].name, customExternalRef: 'EXT-1000' });
            const latest = Math.max(...SALES_ORDERS.map(o => new Date(o.SystemModstamp).getTime()));
            expect(result.NewWatermarkValue).toBe(new Date(latest + 1).toISOString());
            expect(result.Records[0].ModifiedAt).toEqual(new Date(SALES_ORDERS[0].SystemModstamp));
            expect(result.Warnings).toBeUndefined();
        });

        it('reads a bare array, and a populated list wins over an empty one', async () => {
            expect((await read(FDSERVICE_ORDERS)).Records).toHaveLength(4);
            expect((await read({ records: [], data: FDSERVICE_ORDERS })).Records).toHaveLength(4);
            expect((await read({ records: FDSERVICE_ORDERS, data: [] })).Records).toHaveLength(4);
        });

        it.each([
            ['errors list', wrapFontevaService([], { errors: [{ code: 'E1', message: 'No access to orders' }] }), /No access to orders/],
            ['errors beside records', wrapFontevaService(FDSERVICE_ORDERS, { errors: [{ message: 'Partial failure' }] }), /Partial failure/],
            ['errorMap', wrapFontevaService([], { errorMap: { a1: 'bad row' } }), /bad row/],
            ['error text', { error: 'Service offline' }, /Service offline/],
            ['success false with a message', { success: false, message: 'Denied', data: [] }, /Denied/],
            ['success false alone', { success: false }, /success = false/],
            ['an error status code', wrapFontevaService([], { statusCode: '500', statusMessage: 'Apex failure' }), /Apex failure/],
            ['a Salesforce error array', [{ errorCode: 'INVALID_SESSION_ID', message: 'Session expired' }], /Session expired/],
        ])('throws on a vendor error reported with HTTP 200: %s', async (_label, body, message) => {
            await expect(read(body)).rejects.toThrow(message);
        });

        it.each([
            ['an object with only a message', { message: 'Something else' }],
            ['an unknown envelope', { items: FDSERVICE_ORDERS }],
            ['an empty object', {}],
            ['data that is not a list', wrapFontevaService({ id: 'a1' })],
            ['a list of non-objects', { data: ['a1', 'a2'] }],
            ['null', null],
            ['text', 'login page'],
        ])('throws on an unrecognized response instead of reporting zero records: %s', async (_label, body) => {
            await expect(read(body)).rejects.toThrow(/unrecognized response/);
        });

        it('falls back to LastModifiedDate in either casing, per record, when SystemModstamp is absent or null', async () => {
            const result = await read(wrapFontevaService([
                { id: 'a1', LastModifiedDate: '2026-02-01T00:00:00.000Z' },
                { id: 'a2', systemModstamp: null, lastModifiedDate: '2026-02-03T00:00:00.000Z' },
                { id: 'a3', systemModstamp: '2026-02-02T00:00:00.000Z', lastModifiedDate: '2026-01-05T00:00:00.000Z' },
            ]));
            expect(result.NewWatermarkValue).toBe('2026-02-03T00:00:00.001Z');
            expect(result.Records.map(r => r.ModifiedAt?.toISOString())).toEqual([
                '2026-02-01T00:00:00.000Z', '2026-02-03T00:00:00.000Z', '2026-02-02T00:00:00.000Z',
            ]);
            expect(result.Warnings).toBeUndefined();
        });

        it('reads the documented zoneless LastModifiedDate as UTC and backs the watermark off by the largest offset', async () => {
            const result = await read(wrapFontevaService([{ id: 'a1', LastModifiedDate: '2026-02-20 15:00:00' }]));
            expect(result.Records[0].ModifiedAt?.toISOString()).toBe('2026-02-20T15:00:00.000Z');
            expect(result.NewWatermarkValue).toBe('2026-02-20T01:00:00.000Z');
        });

        it('never moves the watermark back', async () => {
            const result = await read(wrapFontevaService([{ id: 'a1', LastModifiedDate: '2025-06-01T00:00:00.000Z' }]));
            expect(result.NewWatermarkValue).toBe('2026-01-01T00:00:00.000Z');
            expect(codes(result)).toEqual([]);
        });

        it.each([
            ['an empty id', { id: '' }, /record 2 without an Id/],
            ['a blank id', { id: '   ' }, /record 2 without an Id/],
            ['no id at all', { name: 'SO-2' }, /record 2 without an Id/],
            ['a null id', { id: null }, /record 2 without an Id/],
            ['an object id', { id: { value: 'a2' } }, /record 2 without an Id/],
            ['a Salesforce error', { errorCode: 'INSUFFICIENT_ACCESS', message: 'No access' }, /error in place of .* record 2.*No access/],
            ['an error text', { error: 'Row failed' }, /error in place of .* record 2.*Row failed/],
            ['an error beside an id', { id: 'a2', errorCode: 'UNKNOWN_EXCEPTION' }, /error in place of .* record 2/],
        ])('rejects the whole batch when one row among valid ones has %s', async (_label, bad, message) => {
            const rows = [{ id: 'a1', SystemModstamp: '2026-02-01T00:00:00Z' }, { SystemModstamp: '2026-02-02T00:00:00Z', ...bad }];
            await expect(read(wrapFontevaService(rows))).rejects.toThrow(message);
        });

        it('reads the Id in either casing, trimmed, past an empty one', async () => {
            const result = await read(wrapFontevaService([{ Id: ' a1 ' }, { id: '', Id: 'a2' }]));
            expect(result.Records.map(r => r.ExternalID)).toEqual(['a1', 'a2']);
        });

        it('warns when no record carries a change time', async () => {
            const result = await read(wrapFontevaService([{ id: 'a1', name: 'SO-1', SystemModstamp: null }]));
            expect(result.Records).toHaveLength(1);
            expect(result.NewWatermarkValue).toBeUndefined();
            expect(codes(result)).toEqual(['FDSERVICE_NO_WATERMARK']);
        });

        it('warns about mapped fields no returned record has, and points to SOQL', async () => {
            const result = await read(wrapFontevaService(FDSERVICE_ORDERS), {
                RequestedSourceFields: ['isPosted', 'OrderApi__Custom__c', ' OrderApi__Custom__c ', 'Tenant_Tier__c', ''],
            });
            expect(result.Records).toHaveLength(4);
            expect(codes(result)).toEqual(['FDSERVICE_FIELDS_MISSING']);
            expect(result.Warnings?.[0].Data).toEqual({ object: 'SalesOrder', fields: ['OrderApi__Custom__c', 'Tenant_Tier__c'] });
            expect(result.Warnings?.[0].Message).toContain('UseFDServiceForRead');
        });

        it('does not warn for a field only some records have, a flattened nested field, or an empty result', async () => {
            const rows = [
                { id: 'a1', SystemModstamp: '2026-02-01T00:00:00Z', billing: { city: 'Oslo' }, salesOrderR: null },
                { id: 'a2', SystemModstamp: '2026-02-01T00:00:00Z', memo: 'x' },
            ];
            const requested = ['memo', 'billing_city', 'salesOrderR_name'];
            expect((await read(wrapFontevaService(rows), { RequestedSourceFields: requested })).Warnings).toBeUndefined();
            expect((await read(wrapFontevaService(rows), { RequestedSourceFields: ['billing_zip'] })).Warnings?.[0].Data)
                .toMatchObject({ fields: ['billing_zip'] });
            expect((await read(wrapFontevaService([]), { RequestedSourceFields: ['anything'] })).Warnings).toBeUndefined();
        });
    });

    describe('paging through an FDService that honours filter, sort and limit', () => {
        type Row = Record<string, unknown> & { id: string };
        const sfId = (n: number) => `a06${String(n).padStart(12, '0')}AAA`;
        const WATERMARK = '2026-01-01T00:00:00.000Z';

        /** Serves `rows` as the vendor would: the stored change time is filtered on, whatever the row itself shows. */
        function serve(rows: Row[], options: { modified?: (row: Row) => string; date?: string; ignoreFilter?: boolean; ignoreSort?: boolean } = {}) {
            mockEngineObjects();
            const modified = options.modified ?? (row => String(row['SystemModstamp']));
            fetchSpy.mockImplementation(async (input: string | URL | Request) => {
                const url = String(input);
                if (url.includes('/services/oauth2/token')) return mockTokenResponse();
                capturedUrls.push(url);
                const params = new URL(url).searchParams;
                expect(params.get('sort')).toBe('Id');
                const filter = params.get('filter') ?? '';
                const since = /SystemModstamp >= (\S+)/.exec(filter)?.[1];
                const after = /Id > '([^']+)'/.exec(filter)?.[1];
                let found = options.ignoreSort ? [...rows] : [...rows].sort((a, b) => (a.id < b.id ? -1 : 1));
                if (since) found = found.filter(r => Date.parse(modified(r)) >= Date.parse(since));
                if (after && !options.ignoreFilter) found = found.filter(r => r.id > after);
                return mockApiResponse(wrapFontevaService(found.slice(0, Number(params.get('limit')))), 200, options.date ? { date: options.date } : {});
            });
        }

        /** Pages the way the engine does: the watermark stays until a batch returns a new one. */
        async function sync(overrides: Partial<FetchContext> = {}, onBatch: (batches: number) => void = () => undefined) {
            const batches: FetchBatchResult[] = [];
            let watermark: string | null = WATERMARK;
            let cursor: string | undefined;
            do {
                const batch: FetchBatchResult = await connector.FetchChanges({
                    CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
                    ObjectName: 'SalesOrder', BatchSize: 200, ContextUser: contextUser,
                    ...overrides, WatermarkValue: watermark, CurrentCursor: cursor,
                });
                batches.push(batch);
                watermark = batch.NewWatermarkValue ?? watermark;
                cursor = batch.NextCursor;
                onBatch(batches.length);
                if (batches.length > 20) throw new Error('paging does not end');
            } while (batches[batches.length - 1].HasMore);
            return { batches, ids: batches.flatMap(b => b.Records.map(r => r.ExternalID)), watermark };
        }

        it('reads all 201 records that share one timestamp, and returns the watermark only with the last page', async () => {
            const rows = Array.from({ length: 201 }, (_, i) => ({ id: sfId(201 - i), SystemModstamp: '2026-02-20T13:00:00.000Z' }));
            serve(rows);
            const { batches, ids, watermark } = await sync();

            expect(batches.map(b => [b.Records.length, b.HasMore, b.NewWatermarkValue])).toEqual([
                [200, true, undefined], [1, false, '2026-02-20T13:00:00.001Z'],
            ]);
            expect(new Set(ids).size).toBe(201);
            expect(watermark).toBe('2026-02-20T13:00:00.001Z');
            expect(new URL(capturedUrls[1]).searchParams.get('filter')).toBe(`SystemModstamp >= ${WATERMARK} AND Id > '${sfId(200)}'`);
        });

        it('reads every page of zoneless records, and applies the 14 hour lookback only to the final watermark', async () => {
            const rows = Array.from({ length: 5 }, (_, i) => ({ id: sfId(i), LastModifiedDate: '2026-02-20 15:00:00' }));
            serve(rows, { modified: () => '2026-02-20T10:00:00Z' });
            const { batches, ids } = await sync({ BatchSize: 2 });
            expect(ids).toEqual(rows.map(r => r.id));
            expect(batches.map(b => b.NewWatermarkValue)).toEqual([undefined, undefined, '2026-02-20T01:00:00.000Z']);
        });

        it('keeps the latest change of every page, and ends cleanly on an empty page after an exact multiple', async () => {
            serve([
                { id: sfId(1), SystemModstamp: '2026-02-25T00:00:00.000Z' }, { id: sfId(2), SystemModstamp: '2026-02-01T00:00:00.000Z' },
                { id: sfId(3), SystemModstamp: null, name: 'no time' }, { id: sfId(4), SystemModstamp: '2026-02-02T00:00:00.000Z' },
            ], { modified: () => '2026-02-01T00:00:00Z' });
            const { batches, watermark } = await sync({ BatchSize: 2 });
            expect(batches.map(b => [b.Records.length, b.HasMore])).toEqual([[2, true], [2, true], [0, false]]);
            expect(watermark).toBe('2026-02-25T00:00:00.001Z');
        });

        it('keeps the watermark before the start of a multi-page read, so a record changed behind it is read again', async () => {
            const rows: Row[] = [1, 2, 3].map(n => ({ id: sfId(n), SystemModstamp: '2026-02-01T00:00:00.000Z' }));
            const soon = (ms: number) => new Date(Date.now() + ms).toISOString();
            const missed = soon(1_000);
            serve(rows);
            const { watermark } = await sync({ BatchSize: 2 }, batches => {
                if (batches !== 1) return;
                rows[0]['SystemModstamp'] = missed;      // already read
                rows[2]['SystemModstamp'] = soon(5_000); // on the next page
            });
            expect(Date.parse(watermark!)).toBeLessThan(Date.parse(missed));
            expect(Date.parse(watermark!)).toBeGreaterThan(Date.now() - 6 * 60_000);
        });

        /** Runs the engine's own pull of one object, with its database parts replaced, and returns the watermark it saves. */
        async function enginePull(objectName: string, configuration: Record<string, unknown>, fullSync = true): Promise<string> {
            const Engine = IntegrationEngine as unknown as new () => Record<string, unknown> & { ProcessPullSync(...args: unknown[]): Promise<{ Success: boolean; Errors: unknown[] }> };
            const saved: string[] = [];
            const engine = Object.assign(new Engine(), {
                MaxBatchSize: 2,
                LoadFieldMaps: async () => [],
                rateLimit: async () => undefined,
                ApplyRecords: async () => undefined,
                DeleteOrphanedRecords: async () => undefined,
                CreateRunDetail: async () => undefined,
                matchEngine: { Resolve: async () => [] },
                watermarkService: { Load: async () => null, UpdateProgress: async () => undefined, Update: async (_id: string, value: string) => { saved.push(value); } },
            });
            const entityMap = { ID: 'em-1', ExternalObjectName: objectName, Entity: 'Orders', Configuration: null };
            await engine.ProcessPullSync({ connector, companyIntegration: createMockCompanyIntegration(configuration), fullSync }, entityMap, {}, contextUser, 0, 1);
            expect(saved).toHaveLength(1);
            return saved[0];
        }

        it.each([['full', true], ['first incremental', false]])('a %s sync saves that watermark, not the time it finished', async (_label, fullSync) => {
            serve([1, 2, 3].map(n => ({ id: sfId(n), SystemModstamp: '2026-02-20T13:00:00.000Z' })), { date: 'Fri, 20 Feb 2026 13:00:01 GMT' });
            expect(connector.MonotonicWatermark).toBe(false);
            expect(await enginePull('SalesOrder', { UseFDServiceForRead: true }, fullSync)).toBe('2026-02-20T12:55:01.000Z');
            expect(connector.MonotonicWatermark).toBe(true);
        });

        it('a full sync through SOQL still saves the time it finished', async () => {
            mockEngineObjects();
            setupMock([
                { body: describeResponse(['Id', 'SystemModstamp', 'IsDeleted', 'LastModifiedById']) },
                { body: soqlResponse(SALES_ORDERS) },
            ]);
            const started = Date.now();
            expect(Date.parse(await enginePull('SalesOrder', {}))).toBeGreaterThanOrEqual(started);
            expect(connector.MonotonicWatermark).toBe(false);
        });

        it('uses the server clock for that when it is behind this machine', async () => {
            serve([1, 2, 3].map(n => ({ id: sfId(n), SystemModstamp: '2026-02-20T13:00:00.000Z' })), { date: 'Fri, 20 Feb 2026 13:00:01 GMT' });
            expect((await sync({ BatchSize: 2 })).watermark).toBe('2026-02-20T12:55:01.000Z');
        });

        it('fails on a full page without any change time instead of ending the read there', async () => {
            const rows = Array.from({ length: 3 }, (_, i) => ({ id: sfId(i), name: `SO-${i}` }));
            serve(rows, { modified: () => '2026-02-01T00:00:00Z' });
            await expect(sync({ BatchSize: 2 })).rejects.toThrow(/full page of 2 .* none carries SystemModstamp or LastModifiedDate/);
        });

        it('fails when the service ignores the sort or the page filter', async () => {
            const rows = [3, 1, 2].map(n => ({ id: sfId(n), SystemModstamp: '2026-02-01T00:00:00Z' }));
            serve(rows, { ignoreSort: true });
            await expect(sync({ BatchSize: 2 })).rejects.toThrow(/out of Id order/);
            serve(rows, { ignoreFilter: true });
            await expect(sync({ BatchSize: 2 })).rejects.toThrow(/out of Id order/);
        });

        it.each(['page2', '{}', JSON.stringify({ AfterId: "x' OR Id != '", Ceiling: 1, Latest: 1, Missing: [] })])('rejects a cursor it did not issue: %s', async cursor => {
            serve([]);
            await expect(connector.FetchChanges({
                CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }), ObjectName: 'SalesOrder',
                WatermarkValue: null, BatchSize: 2, ContextUser: contextUser, CurrentCursor: cursor,
            })).rejects.toThrow(/page cursor is not one this connector issued/);
        });

        it('warns about a mapped field only when no page carried it', async () => {
            serve([
                { id: sfId(1), SystemModstamp: '2026-02-01T00:00:00Z' }, { id: sfId(2), SystemModstamp: '2026-02-01T00:00:00Z' },
                { id: sfId(3), SystemModstamp: '2026-02-01T00:00:00Z', memo: 'x' },
            ]);
            const { batches } = await sync({ BatchSize: 2, RequestedSourceFields: ['memo', 'Tier__c'] });
            expect(batches[0].Warnings).toBeUndefined();
            expect(batches[1].Warnings?.map(w => w.Data)).toEqual([{ object: 'SalesOrder', fields: ['Tier__c'] }]);
        });

        it('sends a limit even when the engine gives no batch size', async () => {
            serve([{ id: sfId(1), SystemModstamp: '2026-02-01T00:00:00Z' }]);
            await sync({ BatchSize: 0 });
            expect(new URL(capturedUrls[0]).searchParams.get('limit')).toBe('200');
        });
    });
});

describe('FontevaConnector — SOQL filter construction (§5)', () => {
    let connector: FontevaConnector;
    let fetchSpy: ReturnType<typeof vi.spyOn>;
    let capturedUrls: string[];

    beforeEach(() => {
        connector = new FontevaConnector();
        capturedUrls = [];
        fetchSpy = vi.spyOn(globalThis, 'fetch');
        vi.mock('jsonwebtoken', () => ({ default: { sign: () => 'mock-jwt-assertion' } }));
    });
    afterEach(() => { vi.restoreAllMocks(); });

    function setupMock(apiResponses: Array<{ body: unknown; status?: number }>) {
        let i = 0;
        fetchSpy.mockImplementation(async (input: string | URL | Request) => {
            const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
            if (url.includes('/services/oauth2/token')) return mockTokenResponse();
            capturedUrls.push(url);
            const cfg = apiResponses[i] ?? apiResponses[apiResponses.length - 1];
            i++;
            return mockApiResponse(cfg.body, cfg.status ?? 200);
        });
    }

    it('builds a SOQL WHERE SystemModstamp >= <ts> watermark filter against the backing sObject', async () => {
        mockEngineObjects();
        setupMock([
            { body: describeResponse(['Id', 'SystemModstamp', 'IsDeleted', 'LastModifiedById', 'OrderApi__Is_Posted__c']) },
            { body: soqlResponse(SALES_ORDERS) },
        ]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration(),
            ObjectName: 'SalesOrder',
            WatermarkValue: '2026-02-15T00:00:00.000Z',
            BatchSize: 2000,
            ContextUser: contextUser,
        };
        await connector.FetchChanges(ctx);

        const soqlUrl = decodeURIComponent(capturedUrls.find(u => u.includes('/query')) ?? '');
        expect(soqlUrl).toContain('FROM OrderApi__Sales_Order__c');
        expect(soqlUrl).toContain('WHERE SystemModstamp >= 2026-02-15T00:00:00.000Z');
        expect(soqlUrl).toContain('ORDER BY SystemModstamp ASC');
    });

    it('omits the WHERE clause on a first full sync (no watermark)', async () => {
        mockEngineObjects();
        setupMock([
            { body: describeResponse(['Id', 'SystemModstamp', 'IsDeleted', 'LastModifiedById']) },
            { body: soqlResponse(SALES_ORDERS) },
        ]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration(),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 2000,
            ContextUser: contextUser,
        };
        await connector.FetchChanges(ctx);

        const soqlUrl = decodeURIComponent(capturedUrls.find(u => u.includes('/query')) ?? '');
        expect(soqlUrl).toContain('FROM OrderApi__Sales_Order__c');
        expect(soqlUrl).not.toContain('WHERE');
        // ORDER BY watermark column still present for stable pagination.
        expect(soqlUrl).toContain('ORDER BY SystemModstamp ASC');
    });

    it('URL-encodes the SOQL query (spaces, >=, colons) on the wire', async () => {
        mockEngineObjects();
        setupMock([
            { body: describeResponse(['Id', 'SystemModstamp', 'IsDeleted', 'LastModifiedById']) },
            { body: soqlResponse(SALES_ORDERS) },
        ]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration(),
            ObjectName: 'SalesOrder',
            WatermarkValue: '2026-02-15T00:00:00.000Z',
            BatchSize: 2000,
            ContextUser: contextUser,
        };
        await connector.FetchChanges(ctx);

        // The RAW (un-decoded) SOQL URL must be percent-encoded — spaces as %20, '>' as %3E,
        // ':' as %3A — proving the connector does not ship a raw, un-encoded query string.
        const rawUrl = capturedUrls.find(u => u.includes('/query')) ?? '';
        expect(rawUrl).toContain('q=');
        expect(rawUrl).toContain('%20'); // encoded space
        expect(rawUrl).toContain('%3E'); // encoded '>'
        expect(rawUrl).toContain('%3A'); // encoded ':'
        expect(rawUrl).not.toMatch(/q=SELECT /); // not a raw, unencoded query
    });

    it('uses queryAll (soft-deleted included) for the standard sObject family', async () => {
        mockEngineObjects();
        setupMock([
            { body: describeResponse(['Id', 'SystemModstamp', 'IsDeleted', 'LastModifiedById']) },
            { body: soqlResponse(SALES_ORDERS) },
        ]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration(),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 2000,
            ContextUser: contextUser,
        };
        await connector.FetchChanges(ctx);
        // The fetch query goes to /queryAll (not /query) so IsDeleted rows are returned.
        expect(capturedUrls.some(u => u.includes('/queryAll?q='))).toBe(true);
    });

    it('FDService filter escapes a SystemModstamp watermark and URL-encodes the param', async () => {
        mockEngineObjects();
        setupMock([{ body: { records: FDSERVICE_ORDERS } }]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: '2026-02-15T00:00:00.000Z',
            BatchSize: 50,
            ContextUser: contextUser,
        };
        await connector.FetchChanges(ctx);

        const url = capturedUrls[0];
        // URLSearchParams encodes ' ' as '+', '>' as %3E, '=' as %3D, ':' as %3A.
        expect(url).toContain('filter=SystemModstamp+%3E%3D+2026-02-15T00%3A00%3A00.000Z');
        expect(url).toContain('limit=50');
        expect(url).toContain('sort=Id');
        expect(url).toContain('sorDir=ASC');
    });

    // `fields` only ever REDUCES an FDService response, and it takes API names while the mapped names are
    // camelCase wrapper names. Sending it would lose the key, the watermark and unmapped columns.
    it('never sends the FDService fields param, even when the engine supplies RequestedSourceFields', async () => {
        mockEngineObjects();
        setupMock([{ body: { records: FDSERVICE_ORDERS } }]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 50,
            ContextUser: contextUser,
            RequestedSourceFields: ['name', 'isPosted'],
        };
        const result = await connector.FetchChanges(ctx);

        const params = new URL(capturedUrls[0]).searchParams;
        expect(params.has('fields')).toBe(false);
        expect(params.get('limit')).toBe('50');
        expect(params.get('sort')).toBe('Id');

        // Key, watermark and unmapped columns all survive although none of them is mapped.
        expect(result.Records.map(r => r.ExternalID)).toEqual(SALES_ORDERS.map(o => o.Id));
        expect(result.NewWatermarkValue).toBeDefined();
        expect(result.Records[0].Fields).toHaveProperty('customExternalRef', 'EXT-1000');
    });

    it('sends the same FDService request with and without RequestedSourceFields', async () => {
        mockEngineObjects();
        setupMock([{ body: { records: FDSERVICE_ORDERS } }]);
        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration({ UseFDServiceForRead: true }),
            ObjectName: 'SalesOrder',
            WatermarkValue: '2026-02-15T00:00:00.000Z',
            BatchSize: 50,
            ContextUser: contextUser,
        };
        await connector.FetchChanges(ctx);
        await connector.FetchChanges({ ...ctx, RequestedSourceFields: ['isPosted'] });

        expect(capturedUrls).toHaveLength(2);
        expect(capturedUrls[1]).toBe(capturedUrls[0]);
    });

    it('SOQL path selects every queryable field regardless of RequestedSourceFields', async () => {
        mockEngineObjects();
        setupMock([
            { body: describeResponse(['Id', 'SystemModstamp', 'IsDeleted', 'LastModifiedById', 'OrderApi__Total__c', 'Tenant_Custom__c']) },
            { body: soqlResponse(SALES_ORDERS) },
        ]);
        await connector.FetchChanges({
            CompanyIntegration: createMockCompanyIntegration(),
            ObjectName: 'SalesOrder',
            WatermarkValue: null,
            BatchSize: 2000,
            ContextUser: contextUser,
            RequestedSourceFields: ['OrderApi__Total__c'],
        });

        const soql = new URL(capturedUrls.find(u => u.includes('/query')) ?? '').searchParams.get('q') ?? '';
        for (const name of ['Id', 'SystemModstamp', 'OrderApi__Total__c', 'Tenant_Custom__c']) expect(soql).toContain(name);
    });
});

describe('FontevaConnector — custom-field passthrough (SOQL path)', () => {
    let connector: FontevaConnector;
    let fetchSpy: ReturnType<typeof vi.spyOn>;

    beforeEach(() => {
        connector = new FontevaConnector();
        fetchSpy = vi.spyOn(globalThis, 'fetch');
        vi.mock('jsonwebtoken', () => ({ default: { sign: () => 'mock-jwt-assertion' } }));
    });
    afterEach(() => { vi.restoreAllMocks(); });

    function setupMock(apiResponses: Array<{ body: unknown; status?: number }>) {
        let i = 0;
        fetchSpy.mockImplementation(async (input: string | URL | Request) => {
            const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
            if (url.includes('/services/oauth2/token')) return mockTokenResponse();
            const cfg = apiResponses[i] ?? apiResponses[apiResponses.length - 1];
            i++;
            return mockApiResponse(cfg.body, cfg.status ?? 200);
        });
    }

    it('preserves all 5 unmapped custom __c fields in Fields and strips only the attributes blob', async () => {
        mockEngineObjects();
        const fieldNames = fieldNamesOf([CONTACT_WITH_CUSTOM_FIELDS]);
        setupMock([
            { body: describeResponse(fieldNames) },
            { body: soqlResponse([CONTACT_WITH_CUSTOM_FIELDS]) },
        ]);

        const ctx: FetchContext = {
            CompanyIntegration: createMockCompanyIntegration(),
            ObjectName: 'Contact',
            WatermarkValue: null,
            BatchSize: 2000,
            ContextUser: contextUser,
        };
        const result = await connector.FetchChanges(ctx);

        expect(result.Records.length).toBe(1);
        const fields = result.Records[0].Fields;
        // Every custom field the metadata does NOT declare must survive in Fields.
        for (const name of CUSTOM_FIELD_NAMES) {
            expect(fields).toHaveProperty(name);
        }
        expect(fields['OrderApi__Custom_Loyalty_Tier__c']).toBe('Platinum');
        expect(fields['EventApi__Custom_Dietary_Pref__c']).toBe('Vegetarian');
        // The Salesforce envelope blob is the only sanctioned removal.
        expect(fields).not.toHaveProperty('attributes');
        // Standard mapped fields still present.
        expect(fields).toHaveProperty('Email', 'example+1@example.com');
    });
});
