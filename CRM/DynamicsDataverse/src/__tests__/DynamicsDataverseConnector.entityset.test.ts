import { describe, it, expect } from 'vitest';
import { DynamicsDataverseConnector } from '../DynamicsDataverseConnector.js';

/**
 * Entity-set path repair.
 *
 * A table that arrives through runtime discovery reaches the IO row carrying only its LOGICAL name,
 * because `ExternalObjectSchema` has no field for an API path. Joined onto the org root that yields
 * `<EnvironmentUrl>/pa_batchlog` — singular, and with no Web API segment — which Dataverse 404s.
 * The frozen catalog hides this for the 592 standard tables; a discovery-only leaf such as Protech
 * (UX 365) hits it on every object.
 */

const ENV = 'https://org.crm.dynamics.com';

/** Minimal DynamicsAuthContext — the repair only reads BaseUrl / ApiBaseUrl / Config. */
function authFor(apiVersion = 'v9.2'): Record<string, unknown> {
    return {
        Token: 'token',
        Config: { EnvironmentUrl: ENV, MaxRetries: 0 },
        BaseUrl: ENV,
        ApiBaseUrl: `${ENV}/api/data/${apiVersion}`,
    };
}

const DEFS = [
    { LogicalName: 'account', EntitySetName: 'accounts' },
    { LogicalName: 'pa_batchlog', EntitySetName: 'pa_batchlogs' },
    // Irregular plural — the reason the set name must be read, never derived by appending "s".
    { LogicalName: 'pa_country', EntitySetName: 'pa_countries' },
];

type Call = { url: string; method: string };

/** Stubs the private one-shot transport so every request URL is observable. */
function harness(defs: unknown[] = DEFS) {
    const connector = new DynamicsDataverseConnector();
    const calls: Call[] = [];
    (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (url: string, method: string) => {
        calls.push({ url, method });
        const body = url.includes('/EntityDefinitions') ? { value: defs } : { value: [] };
        return { Status: 200, Headers: {}, Body: body };
    };
    const request = (url: string, method = 'GET') =>
        (connector as unknown as {
            MakeHTTPRequest(a: unknown, u: string, m: string, h: Record<string, string>): Promise<unknown>;
        }).MakeHTTPRequest(authFor(), url, method, {});
    return { connector, calls, request };
}

/** URLs actually put on the wire, minus the EntityDefinitions sweep. */
const dataCalls = (calls: Call[]) => calls.filter(c => !c.url.includes('/EntityDefinitions')).map(c => c.url);
const sweeps = (calls: Call[]) => calls.filter(c => c.url.includes('/EntityDefinitions')).length;

describe('DynamicsDataverseConnector — entity-set path repair', () => {
    it('leaves a frozen catalog path untouched and never sweeps for it', async () => {
        const { calls, request } = harness();
        await request(`${ENV}/api/data/v9.2/accounts?$top=50`);
        expect(dataCalls(calls)).toEqual([`${ENV}/api/data/v9.2/accounts?$top=50`]);
        expect(sweeps(calls)).toBe(0);
    });

    it('rewrites a discovered logical-name path into the Web API collection path', async () => {
        const { calls, request } = harness();
        await request(`${ENV}/pa_batchlog`);
        expect(dataCalls(calls)).toEqual([`${ENV}/api/data/v9.2/pa_batchlogs`]);
    });

    it('reads the irregular plural from EntityDefinitions instead of appending "s"', async () => {
        const { calls, request } = harness();
        await request(`${ENV}/pa_country`);
        expect(dataCalls(calls)).toEqual([`${ENV}/api/data/v9.2/pa_countries`]);
    });

    it('preserves the query string and the single-record key expression', async () => {
        const { calls, request } = harness();
        await request(`${ENV}/pa_batchlog?$select=pa_name&$top=10`);
        await request(`${ENV}/pa_batchlog(00000000-0000-0000-0000-000000000001)`, 'PATCH');
        expect(dataCalls(calls)).toEqual([
            `${ENV}/api/data/v9.2/pa_batchlogs?$select=pa_name&$top=10`,
            `${ENV}/api/data/v9.2/pa_batchlogs(00000000-0000-0000-0000-000000000001)`,
        ]);
    });

    it('resolves a path that already names the collection to itself', async () => {
        const { calls, request } = harness();
        await request(`${ENV}/pa_batchlogs`);
        expect(dataCalls(calls)).toEqual([`${ENV}/api/data/v9.2/pa_batchlogs`]);
    });

    it('takes the version segment from ApiBaseUrl rather than hardcoding v9.2', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: Call[] = [];
        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (url: string, method: string) => {
            calls.push({ url, method });
            return { Status: 200, Headers: {}, Body: url.includes('/EntityDefinitions') ? { value: DEFS } : { value: [] } };
        };
        await (connector as unknown as {
            MakeHTTPRequest(a: unknown, u: string, m: string, h: Record<string, string>): Promise<unknown>;
        }).MakeHTTPRequest(authFor('v9.1'), `${ENV}/pa_batchlog`, 'GET', {});
        expect(dataCalls(calls)).toEqual([`${ENV}/api/data/v9.1/pa_batchlogs`]);
    });

    it('never rewrites a foreign absolute URL (nextLink / deltaLink continuations)', async () => {
        const { calls, request } = harness();
        const deltaLink = 'https://other.crm.dynamics.com/api/data/v9.2/accounts?$deltatoken=abc';
        await request(deltaLink);
        expect(dataCalls(calls)).toEqual([deltaLink]);
        expect(sweeps(calls)).toBe(0);
    });

    it('sweeps EntityDefinitions once per environment, not once per request', async () => {
        const { calls, request } = harness();
        await request(`${ENV}/pa_batchlog`);
        await request(`${ENV}/pa_country`);
        await request(`${ENV}/account`);
        expect(sweeps(calls)).toBe(1);
        expect(dataCalls(calls)).toEqual([
            `${ENV}/api/data/v9.2/pa_batchlogs`,
            `${ENV}/api/data/v9.2/pa_countries`,
            `${ENV}/api/data/v9.2/accounts`,
        ]);
    });

    it('fails loudly on a name the environment does not expose, and does not re-sweep for it', async () => {
        const { calls, request } = harness();
        await expect(request(`${ENV}/pa_not_installed`)).rejects.toThrow(/matches no table or entity set/i);
        await expect(request(`${ENV}/pa_not_installed`)).rejects.toThrow(/matches no table or entity set/i);
        expect(sweeps(calls)).toBe(1);
        expect(dataCalls(calls)).toEqual([]);
    });

    it('follows EntityDefinitions paging so a table on a later page still resolves', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: Call[] = [];
        const nextLink = `${ENV}/api/data/v9.2/EntityDefinitions?$skiptoken=page2`;
        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (url: string, method: string) => {
            calls.push({ url, method });
            if (url.includes('$skiptoken=page2')) {
                return { Status: 200, Headers: {}, Body: { value: [{ LogicalName: 'pa_late', EntitySetName: 'pa_lates' }] } };
            }
            if (url.includes('/EntityDefinitions')) {
                return { Status: 200, Headers: {}, Body: { value: [DEFS[0]], '@odata.nextLink': nextLink } };
            }
            return { Status: 200, Headers: {}, Body: { value: [] } };
        };
        await (connector as unknown as {
            MakeHTTPRequest(a: unknown, u: string, m: string, h: Record<string, string>): Promise<unknown>;
        }).MakeHTTPRequest(authFor(), `${ENV}/pa_late`, 'GET', {});
        expect(dataCalls(calls)).toEqual([`${ENV}/api/data/v9.2/pa_lates`]);
    });

    it('coalesces concurrent cold-start requests so none bypass entity-set repair while EntityDefinitions is in flight', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: Call[] = [];
        let releaseSweep!: () => void;
        const sweepGate = new Promise<void>(resolve => { releaseSweep = resolve; });

        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (url: string, method: string) => {
            calls.push({ url, method });
            if (url.includes('/EntityDefinitions')) {
                await sweepGate;
                return { Status: 200, Headers: {}, Body: { value: DEFS } };
            }
            return { Status: 200, Headers: {}, Body: { value: [] } };
        };

        const req = (url: string) =>
            (connector as unknown as {
                MakeHTTPRequest(a: unknown, u: string, m: string, h: Record<string, string>): Promise<unknown>;
            }).MakeHTTPRequest(authFor(), url, 'GET', {});

        const p1 = req(`${ENV}/account`);
        const p2 = req(`${ENV}/pa_batchlog`);
        const p3 = req(`${ENV}/pa_country`);

        // Let all three callers reach RepairEntitySetURL before the sweep completes
        await Promise.resolve();
        await Promise.resolve();
        releaseSweep();

        await Promise.all([p1, p2, p3]);

        expect(sweeps(calls)).toBe(1);
        expect([...dataCalls(calls)].sort()).toEqual([
            `${ENV}/api/data/v9.2/accounts`,
            `${ENV}/api/data/v9.2/pa_batchlogs`,
            `${ENV}/api/data/v9.2/pa_countries`,
        ]);
    });
});

type HeaderCall = { url: string; method: string; headers: Record<string, string> };

function fetchHarness(options: {
    apiPath?: string;
    changeTracking?: boolean;
    maxPageSize?: number;
} = {}) {
    const connector = new DynamicsDataverseConnector();
    const calls: HeaderCall[] = [];
    const obj = {
        ID: 'obj-1',
        Name: 'account',
        APIPath: options.apiPath ?? '/account',
        ResponseDataKey: 'value',
        PaginationType: 'Cursor',
        DefaultPageSize: null,
        SupportsIncrementalSync: true,
        Configuration: options.changeTracking
            ? JSON.stringify({ changeTrackingHeader: 'Prefer: odata.track-changes' })
            : null,
    };

    (connector as unknown as Record<string, unknown>).GetCachedObject = () => obj;
    (connector as unknown as Record<string, unknown>).GetCachedFields = () => [
        { Name: 'accountid', IsPrimaryKey: true },
    ];
    (connector as unknown as Record<string, unknown>).Authenticate = async () => ({
        Token: 'token',
        Config: {
            EnvironmentUrl: ENV,
            MaxRetries: 0,
            ...(options.maxPageSize !== undefined ? { MaxPageSize: options.maxPageSize } : {}),
        },
        BaseUrl: ENV,
        ApiBaseUrl: `${ENV}/api/data/v9.2`,
    });
    (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (
        url: string,
        method: string,
        headers: Record<string, string>
    ) => {
        calls.push({ url, method, headers });
        if (url.includes('/EntityDefinitions')) {
            return { Status: 200, Headers: {}, Body: { value: DEFS } };
        }
        return { Status: 200, Headers: {}, Body: { value: [] } };
    };

    return { connector, calls };
}

describe('DynamicsDataverseConnector — Prefer odata.maxpagesize header', () => {
    it('sends odata.maxpagesize matching ctx.BatchSize on FetchChanges and omits it on the EntityDefinitions sweep', async () => {
        const { connector, calls } = fetchHarness();
        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 200,
            ContextUser: {} as never,
        });

        const sweepCall = calls.find(c => c.url.includes('/EntityDefinitions'));
        const dataCall = calls.find(c => c.url.includes('/api/data/v9.2/accounts'));
        expect(sweepCall).toBeDefined();
        expect(sweepCall?.headers.Prefer ?? '').not.toContain('odata.maxpagesize');
        expect(dataCall).toBeDefined();
        expect(dataCall?.headers.Prefer).toContain('odata.maxpagesize=200');
        expect(dataCall?.headers.Prefer).toContain('return=representation');
    });

    it('defaults to odata.maxpagesize=500 when BatchSize is omitted and caps larger BatchSize to Config.MaxPageSize', async () => {
        const { connector, calls } = fetchHarness({ apiPath: '/api/data/v9.2/accounts' });
        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            ContextUser: {} as never,
        });
        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 9000,
            ContextUser: {} as never,
        });

        expect(calls[0]?.headers.Prefer).toContain('odata.maxpagesize=500');
        expect(calls[1]?.headers.Prefer).toContain('odata.maxpagesize=500');
    });

    it('honors an explicit Config.MaxPageSize up to 5000 when BatchSize requests it', async () => {
        const { connector, calls } = fetchHarness({ apiPath: '/api/data/v9.2/accounts', maxPageSize: 1500 });
        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 1500,
            ContextUser: {} as never,
        });

        expect(calls[0]?.headers.Prefer).toContain('odata.maxpagesize=1500');
    });

    it('preserves odata.maxpagesize alongside odata.track-changes on delta fetches', async () => {
        const { connector, calls } = fetchHarness({
            apiPath: '/api/data/v9.2/accounts',
            changeTracking: true,
        });
        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 200,
            WatermarkValue: `${ENV}/api/data/v9.2/accounts?$deltatoken=tok1`,
            ContextUser: {} as never,
        });

        expect(calls[0]?.headers.Prefer).toContain('odata.track-changes');
        expect(calls[0]?.headers.Prefer).toContain('odata.maxpagesize=200');
        expect(calls[0]?.headers.Prefer).toContain('return=representation');
    });
});

describe('DynamicsDataverseConnector — modifiedon incremental sync', () => {
    it('appends $filter=modifiedon ge and $orderby=modifiedon asc when WatermarkValue is set and advances NewWatermarkValue', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: HeaderCall[] = [];
        const obj = {
            ID: 'obj-1',
            Name: 'account',
            APIPath: '/account',
            ResponseDataKey: 'value',
            SupportsPagination: true,
            PaginationType: 'Cursor',
            DefaultPageSize: null,
            SupportsIncrementalSync: true,
            Configuration: null,
        };

        (connector as unknown as Record<string, unknown>).GetCachedObject = () => obj;
        (connector as unknown as Record<string, unknown>).GetCachedFields = () => [
            { Name: 'accountid', IsPrimaryKey: true },
            { Name: 'modifiedon', IsPrimaryKey: false },
        ];
        (connector as unknown as Record<string, unknown>).Authenticate = async () => ({
            Token: 'token',
            Config: { EnvironmentUrl: ENV, MaxRetries: 0 },
            BaseUrl: ENV,
            ApiBaseUrl: `${ENV}/api/data/v9.2`,
        });
        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (
            url: string,
            method: string,
            headers: Record<string, string>
        ) => {
            calls.push({ url, method, headers });
            if (url.includes('/EntityDefinitions')) {
                return { Status: 200, Headers: {}, Body: { value: DEFS } };
            }
            return {
                Status: 200,
                Headers: {},
                Body: {
                    value: [
                        { accountid: 'a-1', modifiedon: '2026-12-15T20:00:00Z' },
                        { accountid: 'a-2', modifiedon: '2026-12-15T20:05:30Z' },
                    ],
                },
            };
        };

        const result = await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 200,
            WatermarkValue: '2026-12-15T19:58:13.000Z',
            ContextUser: {} as never,
        });

        const dataCall = calls.find(c => c.url.includes('/api/data/v9.2/accounts'));
        expect(dataCall).toBeDefined();
        const parsed = new URL(dataCall!.url);
        expect(parsed.searchParams.get('$filter')).toBe('modifiedon ge 2026-12-15T19:58:13.000Z');
        expect(parsed.searchParams.get('$orderby')).toBe('modifiedon asc');
        expect(result.NewWatermarkValue).toBe('2026-12-15T20:05:30.000Z');

        // Continuation cursor (@odata.nextLink) must be followed verbatim without duplicating $filter
        const nextLink = `${ENV}/api/data/v9.2/accounts?$skiptoken=page2`;
        calls.length = 0;
        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 200,
            WatermarkValue: '2026-12-15T19:58:13.000Z',
            CurrentCursor: nextLink,
            ContextUser: {} as never,
        });
        expect(calls[0]?.url).toBe(nextLink);
    });

    it('combines modifiedon watermark filter with an existing $filter query param on APIPath', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: HeaderCall[] = [];
        const obj = {
            ID: 'obj-1',
            Name: 'account',
            APIPath: '/api/data/v9.2/accounts?$filter=statecode eq 0',
            ResponseDataKey: 'value',
            PaginationType: 'Cursor',
            DefaultPageSize: null,
            SupportsIncrementalSync: true,
            Configuration: null,
        };

        (connector as unknown as Record<string, unknown>).GetCachedObject = () => obj;
        (connector as unknown as Record<string, unknown>).GetCachedFields = () => [
            { Name: 'accountid', IsPrimaryKey: true },
            { Name: 'modifiedon', IsPrimaryKey: false },
        ];
        (connector as unknown as Record<string, unknown>).Authenticate = async () => ({
            Token: 'token',
            Config: { EnvironmentUrl: ENV, MaxRetries: 0 },
            BaseUrl: ENV,
            ApiBaseUrl: `${ENV}/api/data/v9.2`,
        });
        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (
            url: string,
            method: string,
            headers: Record<string, string>
        ) => {
            calls.push({ url, method, headers });
            return { Status: 200, Headers: {}, Body: { value: [] } };
        };

        await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'account',
            BatchSize: 200,
            WatermarkValue: '2026-12-15T19:58:13Z',
            ContextUser: {} as never,
        });

        const parsed = new URL(calls[0]!.url);
        expect(parsed.searchParams.get('$filter')).toBe('(statecode eq 0) and (modifiedon ge 2026-12-15T19:58:13.000Z)');
        expect(parsed.searchParams.get('$orderby')).toBe('modifiedon asc');
    });

    it('returns null from StableOrderingKey when an object supports modifiedon incremental sync so the engine preserves watermarks', () => {
        const connector = new DynamicsDataverseConnector();
        const objects: Record<string, { ID: string; Name: string; SupportsIncrementalSync: boolean; Configuration: string }> = {
            account: {
                ID: 'obj-account',
                Name: 'account',
                SupportsIncrementalSync: true,
                Configuration: JSON.stringify({ primaryIdAttribute: 'accountid' }),
            },
            intersect_rel: {
                ID: 'obj-intersect',
                Name: 'intersect_rel',
                SupportsIncrementalSync: true,
                Configuration: JSON.stringify({ primaryIdAttribute: 'intersect_relid' }),
            },
        };
        const fieldsByObj: Record<string, Array<{ Name: string; IsPrimaryKey: boolean }>> = {
            'obj-account': [
                { Name: 'accountid', IsPrimaryKey: true },
                { Name: 'modifiedon', IsPrimaryKey: false },
            ],
            'obj-intersect': [
                { Name: 'intersect_relid', IsPrimaryKey: true },
            ],
        };

        (connector as unknown as Record<string, unknown>).tryGetCachedObject = (name: string) => objects[name] ?? null;
        (connector as unknown as Record<string, unknown>).GetCachedFields = (id: string) => fieldsByObj[id] ?? [];

        expect(connector.StableOrderingKey('account')).toBeNull();
        expect(connector.StableOrderingKey('intersect_rel')).toBe('intersect_relid');
    });

    it('applies modifiedon incremental filter even when a discovered catalog object has SupportsIncrementalSync=false', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: HeaderCall[] = [];
        const obj = {
            ID: 'obj-discovered',
            Name: 'custom_item',
            APIPath: '/api/data/v9.2/custom_items',
            ResponseDataKey: 'value',
            SupportsPagination: true,
            PaginationType: 'Cursor',
            DefaultPageSize: null,
            SupportsIncrementalSync: false,
            Configuration: JSON.stringify({ primaryIdAttribute: 'custom_itemid' }),
        };

        (connector as unknown as Record<string, unknown>).GetCachedObject = () => obj;
        (connector as unknown as Record<string, unknown>).tryGetCachedObject = () => obj;
        (connector as unknown as Record<string, unknown>).GetCachedFields = () => [
            { Name: 'custom_itemid', IsPrimaryKey: true },
            { Name: 'modifiedon', IsPrimaryKey: false },
        ];
        (connector as unknown as Record<string, unknown>).Authenticate = async () => ({
            Token: 'token',
            Config: { EnvironmentUrl: ENV, MaxRetries: 0 },
            BaseUrl: ENV,
            ApiBaseUrl: `${ENV}/api/data/v9.2`,
        });
        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (
            url: string,
            method: string,
            headers: Record<string, string>
        ) => {
            calls.push({ url, method, headers });
            return {
                Status: 200,
                Headers: {},
                Body: {
                    value: [{ custom_itemid: 'p-1', modifiedon: '2026-12-16T01:00:00Z' }],
                },
            };
        };

        expect(connector.StableOrderingKey('custom_item')).toBeNull();

        const result = await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'custom_item',
            BatchSize: 200,
            WatermarkValue: '2026-12-15T05:37:20.929Z',
            ContextUser: {} as never,
        });

        const parsed = new URL(calls[0]!.url);
        expect(parsed.searchParams.get('$filter')).toBe('modifiedon ge 2026-12-15T05:37:20.929Z');
        expect(parsed.searchParams.get('$orderby')).toBe('modifiedon asc');
        expect(result.NewWatermarkValue).toBe('2026-12-16T01:00:00.000Z');
    });

    it('orders initial backfill by modifiedon asc and emits NewWatermarkValue across initial and cursor pages', async () => {
        const connector = new DynamicsDataverseConnector();
        const calls: HeaderCall[] = [];
        const obj = {
            ID: 'obj-backfill',
            Name: 'custom_order',
            APIPath: '/api/data/v9.2/custom_orders',
            ResponseDataKey: 'value',
            SupportsPagination: true,
            PaginationType: 'Cursor',
            DefaultPageSize: null,
            SupportsIncrementalSync: false,
            Configuration: JSON.stringify({ primaryIdAttribute: 'custom_orderid' }),
        };

        (connector as unknown as Record<string, unknown>).GetCachedObject = () => obj;
        (connector as unknown as Record<string, unknown>).GetCachedFields = () => [
            { Name: 'custom_orderid', IsPrimaryKey: true },
            { Name: 'modifiedon', IsPrimaryKey: false },
        ];
        (connector as unknown as Record<string, unknown>).Authenticate = async () => ({
            Token: 'token',
            Config: { EnvironmentUrl: ENV, MaxRetries: 0 },
            BaseUrl: ENV,
            ApiBaseUrl: `${ENV}/api/data/v9.2`,
        });

        const nextLink = `${ENV}/api/data/v9.2/custom_orders?$orderby=modifiedon%20asc&$skiptoken=page2`;
        let callNum = 0;
        (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (
            url: string,
            method: string,
            headers: Record<string, string>
        ) => {
            calls.push({ url, method, headers });
            callNum++;
            if (callNum === 1) {
                return {
                    Status: 200,
                    Headers: {},
                    Body: {
                        value: [
                            { custom_orderid: 'r-1', modifiedon: '2024-06-15T10:00:00Z' },
                            { custom_orderid: 'r-2', modifiedon: '2024-06-15T12:30:00Z' },
                        ],
                        '@odata.nextLink': nextLink,
                    },
                };
            }
            return {
                Status: 200,
                Headers: {},
                Body: {
                    value: [
                        { custom_orderid: 'r-3', modifiedon: '2025-01-10T08:45:00Z' },
                    ],
                },
            };
        };

        const page1 = await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'custom_order',
            BatchSize: 2,
            ContextUser: {} as never,
        });

        const parsed1 = new URL(calls[0]!.url);
        expect(parsed1.searchParams.get('$filter')).toBeNull();
        expect(parsed1.searchParams.get('$orderby')).toBe('modifiedon asc');
        expect(page1.NewWatermarkValue).toBe('2024-06-15T12:30:00.000Z');
        expect(page1.HasMore).toBe(true);
        expect(page1.NextCursor).toBe(nextLink);

        const page2 = await connector.FetchChanges({
            CompanyIntegration: { IntegrationID: 'int-1' } as never,
            ObjectName: 'custom_order',
            BatchSize: 2,
            CurrentCursor: nextLink,
            ContextUser: {} as never,
        });

        expect(calls[1]!.url).toBe(nextLink);
        expect(page2.NewWatermarkValue).toBe('2025-01-10T08:45:00.000Z');
        expect(page2.HasMore).toBe(false);
    });
});
