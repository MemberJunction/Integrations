import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { RunView } from '@memberjunction/core';
import { ClassifyError, IsRetryableError } from '@memberjunction/integration-engine';
import type { FetchContext, FetchBatchResult, ExternalRecord, RESTResponse, RESTAuthContext } from '@memberjunction/integration-engine';
import { HubSpotConnector } from '../HubSpotConnector.js';

/**
 * Fetch completeness (#543): a fetch that did not read everything must never look like one that did.
 *
 * The engine trusts `HasMore: false`. It advances the watermark past whatever was not returned, and
 * on a full sync it archives or deletes every record it did not see. So each test drives the public
 * `FetchChanges` the way the engine does and asks one question: did an incomplete read say so?
 */

const WATERMARK = '2026-01-01T00:00:00.000Z';
const OLD_DATE = '2025-06-01T00:00:00.000Z';
const CHANGED_DATE = '2026-02-01T00:00:00.000Z';

interface PortalRecord {
    id: number;
    modified: string;
    /** Set when the record was deleted in HubSpot. */
    archivedAt?: string;
}

interface PortalRequest {
    url: URL;
    method: string;
    body: SearchBody | undefined;
}

interface SearchBody {
    filterGroups?: Array<{ filters: Array<{ propertyName: string; operator: string; value: string }> }>;
    sorts?: Array<{ propertyName: string; direction: string }>;
    after?: string;
    limit?: number;
}

const reply = (Status: number, Body: unknown): RESTResponse => ({ Status, Body, Headers: {} });
const failure = (status: number): RESTResponse => reply(status, { status: 'error', message: `portal said ${status}` });

/**
 * An in-memory HubSpot that enforces the limits HubSpot documents for CRM search
 * (https://developers.hubspot.com/docs/api-reference/search/guide): one sort per request, HTTP 400
 * past 10,000 results, and archived records never in search results.
 */
class PortalHubSpot extends HubSpotConnector {
    public Records: PortalRecord[] = [];
    public Requests: PortalRequest[] = [];
    /** The catalog category the engine would have cached for the object under test. */
    public Category = 'CRM';
    public APIPath = '';
    /** Answers a request itself (an outage, a missing scope, a non-CRM endpoint) when it returns a response. */
    public Intercept: (request: PortalRequest, index: number) => RESTResponse | undefined = () => undefined;

    protected override GetCachedObject(): ReturnType<HubSpotConnector['GetCachedObject']> {
        return { Name: 'object-under-test', Category: this.Category, APIPath: this.APIPath } as ReturnType<HubSpotConnector['GetCachedObject']>;
    }

    protected override async Authenticate(): Promise<RESTAuthContext> {
        return { Token: 'test-token' };
    }

    protected override async MakeHTTPRequest(
        _auth: RESTAuthContext,
        url: string,
        method: string,
        _headers: Record<string, string>,
        body?: unknown
    ): Promise<RESTResponse> {
        const request: PortalRequest = { url: new URL(url), method, body: body as SearchBody | undefined };
        const index = this.Requests.push(request) - 1;
        const intercepted = this.Intercept(request, index);
        if (intercepted) return intercepted;
        return request.url.pathname.endsWith('/search') ? this.Search(request.body ?? {}) : this.List(request.url);
    }

    private Search(body: SearchBody): RESTResponse {
        if ((body.sorts?.length ?? 0) > 1) return failure(400);
        const offset = Number(body.after ?? 0);
        const limit = body.limit ?? 10;
        if (offset + limit > 10_000) return failure(400);

        const matching = this.Records.filter(r => !r.archivedAt && this.Matches(r, body));
        const sortBy = body.sorts?.[0]?.propertyName;
        matching.sort((a, b) => (sortBy === 'hs_object_id' ? a.id - b.id : Date.parse(a.modified) - Date.parse(b.modified)));
        const page = matching.slice(offset, offset + limit);
        const next = offset + limit < matching.length ? String(offset + limit) : undefined;
        return reply(200, { total: matching.length, results: page.map(r => this.ToWire(r)), ...(next ? { paging: { next: { after: next } } } : {}) });
    }

    private Matches(record: PortalRecord, body: SearchBody): boolean {
        return (body.filterGroups ?? []).some(group => group.filters.every(f => {
            const actual = f.propertyName === 'hs_object_id' ? record.id : Date.parse(record.modified);
            const wanted = Number(f.value);
            if (f.operator === 'GTE') return actual >= wanted;
            if (f.operator === 'GT') return actual > wanted;
            if (f.operator === 'EQ') return actual === wanted;
            throw new Error(`portal does not model operator ${f.operator}`);
        }));
    }

    private List(url: URL): RESTResponse {
        const wantArchived = url.searchParams.get('archived') === 'true';
        const afterId = Number(url.searchParams.get('after') ?? 0);
        const limit = Number(url.searchParams.get('limit') ?? 10);
        const matching = this.Records.filter(r => !!r.archivedAt === wantArchived && r.id > afterId).sort((a, b) => a.id - b.id);
        const page = matching.slice(0, limit);
        const next = matching.length > limit ? String(page[page.length - 1].id) : undefined;
        return reply(200, { results: page.map(r => this.ToWire(r)), ...(next ? { paging: { next: { after: next } } } : {}) });
    }

    private ToWire(r: PortalRecord): Record<string, unknown> {
        return {
            id: String(r.id),
            properties: { hs_object_id: String(r.id), hs_lastmodifieddate: r.modified, lastmodifieddate: r.modified },
            archived: !!r.archivedAt,
            ...(r.archivedAt ? { archivedAt: r.archivedAt } : {}),
        };
    }
}

function active(count: number, modified = CHANGED_DATE, firstId = 1): PortalRecord[] {
    return Array.from({ length: count }, (_, i) => ({ id: firstId + i, modified }));
}

function archived(count: number, archivedAt: string, firstId = 1): PortalRecord[] {
    return Array.from({ length: count }, (_, i) => ({ id: firstId + i, modified: OLD_DATE, archivedAt }));
}

interface ScanResult {
    Records: ExternalRecord[];
    Last: FetchBatchResult;
    Warnings: string[];
    LargestBatch: number;
    Batches: number;
}

/** Pages `FetchChanges` to the end exactly as the engine's loop does. */
async function scan(connector: HubSpotConnector, objectName: string, watermark: string | null): Promise<ScanResult> {
    const records: ExternalRecord[] = [];
    const warnings: string[] = [];
    let largest = 0;
    let cursor: string | undefined;
    for (let page = 0; page < 5_000; page++) {
        const ctx = {
            CompanyIntegration: { ID: 'ci-1', IntegrationID: 'int-1' },
            ContextUser: {},
            ObjectName: objectName,
            WatermarkValue: watermark,
            BatchSize: 100,
            CurrentCursor: cursor,
        } as unknown as FetchContext;
        const batch = await connector.FetchChanges(ctx);
        for (const r of batch.Records) records.push(r);
        for (const w of batch.Warnings ?? []) warnings.push(w.Code);
        largest = Math.max(largest, batch.Records.length);
        if (!batch.HasMore) return { Records: records, Last: batch, Warnings: warnings, LargestBatch: largest, Batches: page + 1 };
        cursor = batch.NextCursor;
    }
    throw new Error('runaway pagination loop');
}

/** The error a scan ended with; fails the test when the scan claimed to be complete. */
async function scanError(connector: HubSpotConnector, objectName: string, watermark: string | null): Promise<Error & { code?: string }> {
    try {
        const result = await scan(connector, objectName, watermark);
        throw new Error(`scan reported COMPLETE with ${result.Records.length} record(s)`);
    } catch (err) {
        return err as Error & { code?: string };
    }
}

const liveIds = (r: ScanResult): string[] => r.Records.filter(x => !x.IsDeleted).map(x => x.ExternalID);
const deletedIds = (r: ScanResult): string[] => r.Records.filter(x => x.IsDeleted).map(x => x.ExternalID);

function stubDeleteBehavior(behavior: 'SoftDelete' | 'HardDelete' | 'DoNothing'): void {
    stubRunView({ Success: true, Results: [{ DeleteBehavior: behavior }] });
}

function stubRunView(result: { Success: boolean; ErrorMessage?: string; Results: unknown[] }): void {
    vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue(result as unknown as Awaited<ReturnType<RunView['RunView']>>);
}

beforeEach(() => { stubDeleteBehavior('SoftDelete'); }); // the database default
afterEach(() => { vi.restoreAllMocks(); });

/** Every way this connector reads records, each set up so that its SECOND request is a later page. */
const FETCH_PATHS: Array<{ name: string; objectName: string; watermark: string | null; setup: (c: PortalHubSpot) => void }> = [
    { name: 'CRM full load', objectName: 'companies', watermark: null, setup: c => { c.Records = active(250); } },
    { name: 'CRM incremental search', objectName: 'companies', watermark: WATERMARK, setup: c => { c.Records = active(250); } },
    {
        name: 'non-CRM list', objectName: 'forms', watermark: null,
        setup: c => { c.Intercept = () => reply(200, { results: [{ id: 'f1' }], paging: { next: { after: 'p2' } } }); },
    },
    {
        name: 'parent fan-out', objectName: 'deal_pipeline_stages', watermark: null,
        setup: c => { c.Intercept = () => reply(200, { results: [{ id: 'p1' }] }); },
    },
];

describe('HubSpot fetch completeness (#543)', () => {
    describe.each(FETCH_PATHS)('$name', ({ objectName, watermark, setup }) => {
        function portalFailingOn(requestIndex: number, response: RESTResponse): PortalHubSpot {
            const portal = new PortalHubSpot();
            setup(portal);
            const healthy = portal.Intercept;
            portal.Intercept = (request, index) => (index === requestIndex ? response : healthy(request, index));
            return portal;
        }

        it.each([400, 401, 500, 502, 503, 504])('HTTP %i on the first request is an error, not an empty object', async status => {
            const err = await scanError(portalFailingOn(0, failure(status)), objectName, watermark);
            expect(err.message).toContain(`HTTP ${status}`);
            expect(err.message).toContain(`portal said ${status}`);
            expect(err.code).toBeUndefined();
        });

        it.each([400, 401, 403, 500, 502, 503, 504])('HTTP %i after the first request is an error, not the end of the data', async status => {
            const err = await scanError(portalFailingOn(1, failure(status)), objectName, watermark);
            expect(err.message).toContain(`HTTP ${status}`);
        });

        it.each([403, 404])('HTTP %i on the first request says the account cannot serve the object', async status => {
            const err = await scanError(portalFailingOn(0, failure(status)), objectName, watermark);
            expect(err.code).toBe('OBJECT_UNAVAILABLE');
            expect(err.message).toContain(`portal said ${status}`);
        });

        it('a 200 whose body could not be read is an error, not an empty page', async () => {
            // MakeHTTPRequest hands back {} for a body that is not JSON (an HTML error page, a cut-off response).
            const err = await scanError(portalFailingOn(1, reply(200, {})), objectName, watermark);
            expect(err.message).not.toContain('COMPLETE');
        });

        it('only a server-side outage is retried within the run', async () => {
            const outage = await scanError(portalFailingOn(1, failure(502)), objectName, watermark);
            expect(IsRetryableError(ClassifyError(outage).Code)).toBe(true);
            const rejected = await scanError(portalFailingOn(1, failure(401)), objectName, watermark);
            expect(IsRetryableError(ClassifyError(rejected).Code)).toBe(false);
        });
    });

    describe('objects this connector cannot read at all', () => {
        it.each(['custom_coded_actions', 'timeline_event_templates'])('%s needs a Developer App id, so it is unavailable, not empty', async objectName => {
            const portal = new PortalHubSpot();
            expect((await scanError(portal, objectName, null)).code).toBe('OBJECT_UNAVAILABLE');
            expect(portal.Requests).toHaveLength(0);
        });

        it('a first response in an unfamiliar shape is reported instead of read as "no records"', async () => {
            const portal = new PortalHubSpot();
            portal.Intercept = () => reply(200, { portalId: 1, timeZone: 'UTC' });
            expect((await scan(portal, 'account_info', null)).Warnings).toEqual(['UNRECOGNIZED_RESPONSE']);
        });

        it('a failed read of the parent ids in MJ is an error, not "no associations"', async () => {
            const portal = new PortalHubSpot();
            portal.Category = 'Association';
            portal.APIPath = '/crm/v4/associations/contacts/companies';
            stubRunView({ Success: false, ErrorMessage: 'db is down', Results: [] });
            const err = await scanError(portal, 'contact_companies', null);
            expect(err.message).toContain('db is down');
        });
    });

    describe('parent fan-out', () => {
        it('a parent deleted mid-scan (404) does not stop the others, and is reported', async () => {
            const portal = new PortalHubSpot();
            portal.Intercept = ({ url }) => {
                if (url.pathname.endsWith('/pipelines/deals')) return reply(200, { results: [{ id: 'gone' }, { id: 'p2' }] });
                return url.pathname.includes('/gone/') ? failure(404) : reply(200, { results: [{ id: 's1' }] });
            };
            const result = await scan(portal, 'deal_pipeline_stages', null);
            expect(liveIds(result)).toEqual(['s1']);
            expect(result.Warnings).toContain('PARENT_NOT_FOUND');
        });

        it('every parent answering 404 means the object is unavailable, not empty', async () => {
            const portal = new PortalHubSpot();
            portal.Intercept = ({ url }) => (url.pathname.endsWith('/pipelines/deals') ? reply(200, { results: [{ id: 'p1' }, { id: 'p2' }] }) : failure(404));
            const err = await scanError(portal, 'deal_pipeline_stages', null);
            expect(err.code).toBe('OBJECT_UNAVAILABLE');
        });
    });

    describe('incremental scans past the 10,000-result search cap', () => {
        it('reads every one of 12,000 changes that share one timestamp, each exactly once', async () => {
            const portal = new PortalHubSpot();
            portal.Records = active(12_000);
            const ids = liveIds(await scan(portal, 'companies', WATERMARK));
            expect(ids).toHaveLength(12_000);
            expect(new Set(ids).size).toBe(12_000);
            const searches = portal.Requests.filter(r => r.url.pathname.endsWith('/search'));
            expect(searches.every(r => r.body?.sorts?.length === 1)).toBe(true); // a second sort is an HTTP 400 (#424)
        });

        it('does not skip a record when another one is edited during the scan', async () => {
            const portal = new PortalHubSpot();
            portal.Records = active(300).map((r, i) => ({ ...r, modified: new Date(Date.parse(CHANGED_DATE) + i * 1000).toISOString() }));
            portal.Intercept = (_request, index) => {
                // Between page 1 and page 2, the first record is edited and jumps to the end of any date order.
                if (index === 1) portal.Records[0].modified = '2026-03-01T00:00:00.000Z';
                return undefined;
            };
            expect(new Set(liveIds(await scan(portal, 'companies', WATERMARK))).size).toBe(300);
        });

        it('stops loudly if HubSpot does not honour the id order the scan depends on', async () => {
            const portal = new PortalHubSpot();
            // Text order puts 10 before 9; paging on "greater than the last id" would then skip records.
            portal.Intercept = ({ url }) => (url.pathname.endsWith('/search')
                ? reply(200, { total: 2, results: [10, 9].map(id => ({ id: String(id), properties: { hs_lastmodifieddate: CHANGED_DATE }, archived: false })) })
                : undefined);
            const err = await scanError(portal, 'companies', WATERMARK);
            expect(err.message).toMatch(/order/i);
        });

        it('stops loudly when HubSpot reports matches but returns an empty page', async () => {
            const portal = new PortalHubSpot();
            portal.Intercept = ({ url }) => (url.pathname.endsWith('/search') ? reply(200, { total: 25_000, results: [] }) : undefined);
            const err = await scanError(portal, 'companies', WATERMARK);
            expect(err.message).toContain('25000');
        });
    });

    describe('watermark', () => {
        it('is the latest change seen on ANY page, reported only when the whole scan is done', async () => {
            const portal = new PortalHubSpot();
            portal.Records = active(250);
            portal.Records[0].modified = '2026-02-20T00:00:00.000Z'; // lowest id, so it arrives on page 1
            const result = await scan(portal, 'companies', WATERMARK);
            expect(result.Last.NewWatermarkValue).toBe('2026-02-20T00:00:00.000Z');
        });

        it('never passes the start of the scan, so an edit made while scanning is read next time', async () => {
            const portal = new PortalHubSpot();
            const startedAt = Date.now();
            portal.Records = [{ id: 1, modified: CHANGED_DATE }, { id: 2, modified: new Date(startedAt + 3_600_000).toISOString() }];
            const result = await scan(portal, 'companies', WATERMARK);
            expect(Date.parse(result.Last.NewWatermarkValue ?? '')).toBeLessThanOrEqual(startedAt);
        });

        it('never moves backwards', async () => {
            const portal = new PortalHubSpot();
            const recent = new Date(Date.now() - 1_000).toISOString();
            portal.Records = [{ id: 1, modified: recent }];
            const result = await scan(portal, 'companies', recent);
            expect(result.Last.NewWatermarkValue).toBeUndefined();
        });
    });

    describe('delete detection', () => {
        it('reports records archived since the watermark, and only those', async () => {
            const portal = new PortalHubSpot();
            portal.Records = [...active(3), ...archived(2, CHANGED_DATE, 10), ...archived(2, OLD_DATE, 20)];
            const result = await scan(portal, 'companies', WATERMARK);
            expect(deletedIds(result)).toEqual(['10', '11']);
            expect(liveIds(result)).toEqual(['1', '2', '3']);
        });

        it('never reports a live record as deleted, whatever the archived listing returns', async () => {
            stubDeleteBehavior('HardDelete');
            const portal = new PortalHubSpot();
            portal.Records = active(3);
            portal.Intercept = ({ url }) => (url.searchParams.get('archived') === 'true'
                ? reply(200, { results: [{ id: '1', properties: {}, archived: false }] })
                : undefined);
            expect(deletedIds(await scan(portal, 'companies', WATERMARK))).toEqual([]);
        });

        it('handles a mass delete one page at a time instead of one huge batch', async () => {
            const portal = new PortalHubSpot();
            portal.Records = archived(130_000, CHANGED_DATE);
            const result = await scan(portal, 'companies', WATERMARK);
            expect(deletedIds(result)).toHaveLength(130_000);
            expect(result.LargestBatch).toBeLessThanOrEqual(100);
        }, 120_000);

        it('passes over old deletes without handing the engine a run of empty batches', async () => {
            const portal = new PortalHubSpot();
            portal.Records = [...archived(5_000, OLD_DATE), ...archived(1, CHANGED_DATE, 9_000)];
            const result = await scan(portal, 'companies', WATERMARK);
            expect(deletedIds(result)).toEqual(['9000']);
            // The engine reports five empty batches in a row as a pagination bug.
            expect(result.Batches).toBeLessThan(5);
        });

        it('stops if the archived listing hands back the page it was just given', async () => {
            const portal = new PortalHubSpot();
            portal.Intercept = ({ url }) => (url.searchParams.get('archived') === 'true'
                ? reply(200, { results: [], paging: { next: { after: 'same' } } })
                : undefined);
            expect((await scanError(portal, 'companies', WATERMARK)).message).toContain('same');
        });

        it('keeps a deleted record that carries no archivedAt, because dropping it would lose the delete', async () => {
            const portal = new PortalHubSpot();
            portal.Intercept = ({ url }) => (url.searchParams.get('archived') === 'true'
                ? reply(200, { results: [{ id: '7', properties: {}, archived: true }] })
                : undefined);
            expect(deletedIds(await scan(portal, 'companies', WATERMARK))).toEqual(['7']);
        });

        it.each([401, 500, 502])('HTTP %i while reading deletes holds the watermark', async status => {
            const portal = new PortalHubSpot();
            portal.Records = active(3);
            portal.Intercept = ({ url }) => (url.searchParams.get('archived') === 'true' ? failure(status) : undefined);
            expect((await scanError(portal, 'companies', WATERMARK)).message).toContain(`HTTP ${status}`);
        });

        it('an object with no archived listing still syncs, and says deletes are not detected', async () => {
            const portal = new PortalHubSpot();
            portal.Records = active(3);
            portal.Intercept = ({ url }) => (url.searchParams.get('archived') === 'true' ? failure(400) : undefined);
            const result = await scan(portal, 'companies', WATERMARK);
            expect(result.Warnings).toContain('DELETE_DETECTION_UNAVAILABLE');
            expect(result.Last.NewWatermarkValue).toBe(CHANGED_DATE);
        });

        it('an unreadable delete behavior is an error, not "deletes do not matter"', async () => {
            stubRunView({ Success: false, ErrorMessage: 'db is down', Results: [] });
            expect((await scanError(new PortalHubSpot(), 'companies', WATERMARK)).message).toContain('db is down');
        });

        it('does not read deletes for a map that ignores them', async () => {
            stubDeleteBehavior('DoNothing');
            const portal = new PortalHubSpot();
            portal.Records = [...active(3), ...archived(2, CHANGED_DATE, 10)];
            const result = await scan(portal, 'companies', WATERMARK);
            expect(deletedIds(result)).toEqual([]);
            expect(portal.Requests.some(r => r.url.searchParams.has('archived'))).toBe(false);
            expect(result.Last.NewWatermarkValue).toBe(CHANGED_DATE);
        });

        it('reads the delete setting the way the engine does: live, and from active maps only', async () => {
            // The engine bypasses the cache here. A cached answer made the two disagree right after the
            // setting changed: deletes were emitted for a DoNothing map, and the engine failed the run.
            vi.spyOn(RunView.prototype, 'RunView').mockImplementation(async params => {
                const sameAsEngine = params.BypassCache === true && String(params.ExtraFilter).includes("Status='Active'");
                return { Success: true, Results: [{ DeleteBehavior: sameAsEngine ? 'DoNothing' : 'SoftDelete' }] } as unknown as Awaited<ReturnType<RunView['RunView']>>;
            });
            const portal = new PortalHubSpot();
            portal.Records = [...active(3), ...archived(2, CHANGED_DATE, 10)];
            expect(deletedIds(await scan(portal, 'companies', WATERMARK))).toEqual([]);
        });
    });
});
