import { describe, it, expect, vi, afterEach } from 'vitest';
import type {
    FetchContext,
    GetRecordContext,
    ListContext,
    SearchContext,
} from '@memberjunction/integration-engine';
import type { MJIntegrationObjectEntity } from '@memberjunction/core-entities';
import { HubSpotConnector } from '../HubSpotConnector.js';

/**
 * Regression tests for #524: non-CRM objects (especially `owners` at `/crm/v3/owners`)
 * must route through their declared non-CRM `apiPath` in `ListRecords`, `GetRecord`,
 * `SearchRecords`, and `FetchChanges`, preserve top-level fields, and throw loudly on
 * non-2xx responses (such as HTTP 403 when `crm.objects.owners.read` is missing).
 *
 * Every test drives a real `HubSpotConnector` through a faked `globalThis.fetch` so URL
 * construction, headers, HTTP status handling, and JSON parsing all execute for real.
 */

const COMPANY_INTEGRATION = {
    ID: 'ci-hubspot-1',
    IntegrationID: 'int-hubspot-1',
    Configuration: JSON.stringify({
        accessToken: 'test-pat-token',
        MinRequestIntervalMs: 0,
    }),
};

const CONTEXT_USER = { ID: 'user-1', Name: 'Test User' };

function jsonResponse(status: number, body: unknown): Response {
    return new Response(JSON.stringify(body), {
        status,
        headers: { 'content-type': 'application/json' },
    });
}

function listCtx(
    objectName: string,
    overrides: Partial<ListContext> = {}
): ListContext {
    return {
        CompanyIntegration: COMPANY_INTEGRATION,
        ContextUser: CONTEXT_USER,
        ObjectName: objectName,
        ...overrides,
    };
}

function getCtx(objectName: string, externalID: string): GetRecordContext {
    return {
        CompanyIntegration: COMPANY_INTEGRATION,
        ContextUser: CONTEXT_USER,
        ObjectName: objectName,
        ExternalID: externalID,
    };
}

function searchCtx(
    objectName: string,
    filters: Record<string, string>,
    overrides: Partial<SearchContext> = {}
): SearchContext {
    return {
        CompanyIntegration: COMPANY_INTEGRATION,
        ContextUser: CONTEXT_USER,
        ObjectName: objectName,
        Filters: filters,
        ...overrides,
    };
}

/** Subclass that supplies only the cached IntegrationObject metadata needed by FetchChanges. */
class CachedObjectHubSpotConnector extends HubSpotConnector {
    constructor(private readonly cachedCategory: string, private readonly cachedPath: string) {
        super();
    }

    protected override GetCachedObject(_integrationID: string, objectName: string): MJIntegrationObjectEntity {
        return {
            Name: objectName,
            Category: this.cachedCategory,
            APIPath: this.cachedPath,
        } as unknown as MJIntegrationObjectEntity;
    }
}

const OWNER_1 = {
    id: '101',
    email: 'alice@example.com',
    firstName: 'Alice',
    lastName: 'Anderson',
    userId: 5001,
    createdAt: '2025-01-10T00:00:00.000Z',
    updatedAt: '2025-06-01T12:00:00.000Z',
    archived: false,
    teams: [{ id: '1', name: 'Sales', primary: true }],
    type: 'PERSON',
};

const OWNER_2 = {
    id: '102',
    email: 'bob@example.com',
    firstName: 'Bob',
    lastName: 'Baker',
    userId: 5002,
    createdAt: '2025-02-15T00:00:00.000Z',
    updatedAt: '2026-02-01T12:00:00.000Z',
    archived: false,
    teams: [],
    type: 'PERSON',
};

const OWNER_3 = {
    id: '103',
    email: 'carol@example.com',
    firstName: 'Carol',
    lastName: 'Clark',
    userId: 5003,
    createdAt: '2025-03-20T00:00:00.000Z',
    updatedAt: '2026-03-01T12:00:00.000Z',
    archived: false,
    teams: [],
    type: 'PERSON',
};

const MISSING_SCOPE_403_BODY = {
    status: 'error',
    message: "This app hasn't been granted all required scopes to make this call (crm.objects.owners.read).",
    category: 'MISSING_SCOPES',
};

afterEach(() => {
    vi.restoreAllMocks();
});

describe('HubSpotConnector ListRecords for owners and non-CRM objects (#524)', () => {
    it('lists two pages of owners via /crm/v3/owners joined by after and preserves owner fields', async () => {
        const calls: Array<{ url: string; method: string; auth: string | undefined }> = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
            const url = String(input);
            const headers = (init?.headers ?? {}) as Record<string, string>;
            calls.push({ url, method: init?.method ?? 'GET', auth: headers['Authorization'] });
            const parsed = new URL(url);
            if (parsed.pathname !== '/crm/v3/owners') {
                return jsonResponse(404, { status: 'error', message: `unexpected path ${parsed.pathname}` });
            }
            if (!parsed.searchParams.get('after')) {
                return jsonResponse(200, {
                    results: [OWNER_1, OWNER_2],
                    paging: { next: { after: 'cursor-page-2' } },
                });
            }
            if (parsed.searchParams.get('after') === 'cursor-page-2') {
                return jsonResponse(200, {
                    results: [OWNER_3],
                });
            }
            return jsonResponse(400, { message: 'unexpected cursor' });
        });

        const connector = new HubSpotConnector();
        const page1 = await connector.ListRecords(listCtx('owners', { PageSize: 2 }));

        expect(page1.HasMore).toBe(true);
        expect(page1.NextCursor).toBe('cursor-page-2');
        expect(page1.Records).toHaveLength(2);
        expect(page1.Records[0].ExternalID).toBe('101');
        expect(page1.Records[0].ObjectType).toBe('owners');
        expect(page1.Records[0].Fields).toMatchObject({
            id: '101',
            email: 'alice@example.com',
            firstName: 'Alice',
            lastName: 'Anderson',
            userId: 5001,
            type: 'PERSON',
            archived: false,
        });
        expect(page1.Records[0].ModifiedAt).toEqual(new Date('2025-06-01T12:00:00.000Z'));

        const page2 = await connector.ListRecords(listCtx('owners', { PageSize: 2, Cursor: page1.NextCursor }));

        expect(page2.HasMore).toBe(false);
        expect(page2.NextCursor).toBeUndefined();
        expect(page2.Records).toHaveLength(1);
        expect(page2.Records[0].ExternalID).toBe('103');
        expect(page2.Records[0].Fields).toMatchObject({
            id: '103',
            email: 'carol@example.com',
            firstName: 'Carol',
            lastName: 'Clark',
        });

        expect(calls).toEqual([
            {
                url: 'https://api.hubapi.com/crm/v3/owners?limit=2',
                method: 'GET',
                auth: 'Bearer test-pat-token',
            },
            {
                url: 'https://api.hubapi.com/crm/v3/owners?limit=2&after=cursor-page-2',
                method: 'GET',
                auth: 'Bearer test-pat-token',
            },
        ]);
    });

    it('passes Filter query parameters such as email and archived to /crm/v3/owners', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, { results: [OWNER_1] });
        });

        const connector = new HubSpotConnector();
        const result = await connector.ListRecords(listCtx('owners', {
            Filter: { email: 'alice@example.com', archived: 'false' },
        }));

        expect(urls).toEqual([
            'https://api.hubapi.com/crm/v3/owners?limit=100&email=alice%40example.com&archived=false',
        ]);
        expect(result.Records).toHaveLength(1);
        expect(result.Records[0].Fields['email']).toBe('alice@example.com');
    });

    it('rejects a blank email filter in ListRecords instead of dropping it and returning all owners', async () => {
        const fetchSpy = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
            jsonResponse(200, { results: [OWNER_1, OWNER_2] })
        );

        const connector = new HubSpotConnector();
        await expect(
            connector.ListRecords(listCtx('owners', { Filter: { email: '' } }))
        ).rejects.toThrow(/owners.*email|email.*owners/i);
        await expect(
            connector.ListRecords(listCtx('owners', { Filter: { email: '   ' } }))
        ).rejects.toThrow(/owners.*email|email.*owners/i);
        expect(fetchSpy).not.toHaveBeenCalled();
    });

    it('rejects undeclared filter keys on owners in ListRecords and directs caller to SearchRecords', async () => {
        const fetchSpy = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
            jsonResponse(200, { results: [OWNER_1, OWNER_2, OWNER_3] })
        );

        const connector = new HubSpotConnector();
        await expect(
            connector.ListRecords(listCtx('owners', { Filter: { firstName: 'Carol' } }))
        ).rejects.toThrow(/owners.*firstName.*SearchRecords/i);
        await expect(
            connector.ListRecords(listCtx('owners', { Filter: { email: 'carol@example.com', firstName: 'Carol' } }))
        ).rejects.toThrow(/owners.*firstName.*SearchRecords/i);
        expect(fetchSpy).not.toHaveBeenCalled();
    });

    it('rejects undeclared filter keys on non-CRM objects without searchQueryParams and directs caller to SearchRecords', async () => {
        const fetchSpy = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
            jsonResponse(200, { results: [{ id: 'default', label: 'Sales Pipeline' }] })
        );

        const connector = new HubSpotConnector();
        await expect(
            connector.ListRecords(listCtx('deal_pipelines', { Filter: { label: 'Renewals' } }))
        ).rejects.toThrow(/deal_pipelines.*label.*supported query filters: none.*SearchRecords/i);
        await expect(
            connector.ListRecords(listCtx('deal_pipeline_stages', { Filter: { pipelineId: 'default', label: 'Qualified' } }))
        ).rejects.toThrow(/deal_pipeline_stages.*label.*supported query filters: none.*SearchRecords/i);
        expect(fetchSpy).not.toHaveBeenCalled();
    });

    it('allows declared searchQueryParams on non-owners non-CRM objects in ListRecords and rejects undeclared keys', async () => {
        const urls: string[] = [];
        const fetchSpy = vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const parsed = new URL(url);
            if (parsed.pathname === '/marketing/v3/forms') {
                return jsonResponse(200, { results: [{ id: 'f1', name: 'Contact Us', archived: true }] });
            }
            if (parsed.pathname === '/cms/v3/blogs/posts') {
                return jsonResponse(200, { results: [{ id: 'p1', name: 'Launch Post', slug: 'launch' }] });
            }
            if (parsed.pathname === '/scim/v2/Groups') {
                return jsonResponse(200, { totalResults: 1, Resources: [{ id: 'g3', displayName: 'Support' }] });
            }
            return jsonResponse(404, { message: `unexpected ${url}` });
        });

        const connector = new HubSpotConnector();
        const forms = await connector.ListRecords(listCtx('forms', {
            Filter: { archived: 'true', formTypes: 'hubspot' },
        }));
        expect(forms.Records.map(r => r.ExternalID)).toEqual(['f1']);

        const posts = await connector.ListRecords(listCtx('blog_posts', {
            Filter: { updatedAfter: '2026-01-01T00:00:00Z', archived: 'false' },
        }));
        expect(posts.Records.map(r => r.ExternalID)).toEqual(['p1']);

        const groups = await connector.ListRecords(listCtx('scim_groups', {
            Filter: { filter: 'displayName eq "Support"' },
        }));
        expect(groups.Records.map(r => r.ExternalID)).toEqual(['g3']);

        expect(urls).toEqual([
            'https://api.hubapi.com/marketing/v3/forms?limit=100&archived=true&formTypes=hubspot',
            'https://api.hubapi.com/cms/v3/blogs/posts?limit=100&updatedAfter=2026-01-01T00%3A00%3A00Z&archived=false',
            'https://api.hubapi.com/scim/v2/Groups?startIndex=1&count=100&filter=displayName%20eq%20%22Support%22',
        ]);

        const callCountAfterValid = fetchSpy.mock.calls.length;
        await expect(
            connector.ListRecords(listCtx('forms', { Filter: { name: 'Contact Us' } }))
        ).rejects.toThrow(/forms.*name.*archived, formTypes.*SearchRecords/i);
        await expect(
            connector.ListRecords(listCtx('blog_posts', { Filter: { slug: 'launch' } }))
        ).rejects.toThrow(/blog_posts.*slug.*SearchRecords/i);
        await expect(
            connector.ListRecords(listCtx('scim_groups', { Filter: { displayName: 'Support' } }))
        ).rejects.toThrow(/scim_groups.*displayName.*filter.*SearchRecords/i);
        expect(fetchSpy.mock.calls.length).toBe(callCountAfterValid);
    });

    it.each([401, 403, 404, 500])('throws loudly on HTTP %i when listing owners instead of returning an empty list', async status => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(status, status === 403 ? MISSING_SCOPE_403_BODY : { status: 'error', message: `hubspot ${status}` });
        });

        const connector = new HubSpotConnector();
        await expect(connector.ListRecords(listCtx('owners'))).rejects.toThrow(
            new RegExp(`owners.*HTTP ${status}|HTTP ${status}.*owners`, 'i')
        );
        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/owners?limit=100']);
    });

    it('throws when /crm/v3/owners returns 200 with a malformed body', async () => {
        vi.spyOn(globalThis, 'fetch').mockResolvedValue(
            new Response('<html>gateway error</html>', { status: 200, headers: { 'content-type': 'text/html' } })
        );

        const connector = new HubSpotConnector();
        await expect(connector.ListRecords(listCtx('owners'))).rejects.toThrow(/owners/i);
    });

    it('routes other non-CRM objects through their declared apiPath and non-id pkField', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const path = new URL(url).pathname;
            if (path === '/crm/v3/pipelines/deals') {
                return jsonResponse(200, { results: [{ id: 'default', label: 'Sales Pipeline', displayOrder: 0 }] });
            }
            if (path === '/events/v3/event-definitions') {
                return jsonResponse(200, {
                    results: [{
                        id: 'evt-99',
                        name: 'pe12345_cart_abandoned',
                        fullyQualifiedName: 'pe12345_cart_abandoned',
                        label: 'Cart Abandoned',
                        primaryObject: 'CONTACT',
                    }],
                });
            }
            if (path === '/crm/v3/lists/77/memberships') {
                return jsonResponse(200, {
                    results: [{ recordId: '50123', membershipTimestamp: '2026-01-15T10:00:00.000Z' }],
                    total: 1,
                });
            }
            return jsonResponse(404, { message: `unexpected ${path}` });
        });

        const connector = new HubSpotConnector();
        const pipelines = await connector.ListRecords(listCtx('deal_pipelines'));
        expect(pipelines.Records[0]).toMatchObject({
            ExternalID: 'default',
            ObjectType: 'deal_pipelines',
            Fields: { id: 'default', label: 'Sales Pipeline', displayOrder: 0 },
        });

        // event_definitions uses GET /events/v3/event-definitions?limit=... returning { results: [...] }
        // with pkField: 'name' (must take precedence over the record's numeric/string 'id').
        const eventDefs = await connector.ListRecords(listCtx('event_definitions'));
        expect(eventDefs.Records[0]).toMatchObject({
            ExternalID: 'pe12345_cart_abandoned',
            ObjectType: 'event_definitions',
            Fields: {
                id: 'evt-99',
                name: 'pe12345_cart_abandoned',
                label: 'Cart Abandoned',
            },
        });

        // list_memberships uses GET /crm/v3/lists/{listId}/memberships?limit=... returning { results: [...] }
        // with pkField: 'recordId' and no 'id' field at all.
        const memberships = await connector.ListRecords(listCtx('list_memberships', {
            Filter: { listId: '77' },
        }));
        expect(memberships.Records[0]).toMatchObject({
            ExternalID: '50123',
            ObjectType: 'list_memberships',
            Fields: { recordId: '50123', membershipTimestamp: '2026-01-15T10:00:00.000Z' },
        });

        expect(urls).toEqual([
            'https://api.hubapi.com/crm/v3/pipelines/deals?limit=100',
            'https://api.hubapi.com/events/v3/event-definitions?limit=100',
            'https://api.hubapi.com/crm/v3/lists/77/memberships?limit=100',
        ]);
    });

    it('supports SCIM pagination for scim_users in ListRecords', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const start = new URL(url).searchParams.get('startIndex');
            if (start === '1') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [{ id: 'u1', userName: 'a@example.com' }, { id: 'u2', userName: 'b@example.com' }],
                });
            }
            return jsonResponse(200, {
                totalResults: 3,
                Resources: [{ id: 'u3', userName: 'c@example.com' }],
            });
        });

        const connector = new HubSpotConnector();
        const p1 = await connector.ListRecords(listCtx('scim_users', { PageSize: 2 }));
        expect(p1.HasMore).toBe(true);
        expect(p1.NextCursor).toBe('3');
        expect(p1.TotalCount).toBe(3);
        expect(p1.Records.map(r => r.ExternalID)).toEqual(['u1', 'u2']);

        const p2 = await connector.ListRecords(listCtx('scim_users', { PageSize: 2, Cursor: p1.NextCursor }));
        expect(p2.HasMore).toBe(false);
        expect(p2.NextCursor).toBeUndefined();
        expect(p2.Records.map(r => r.ExternalID)).toEqual(['u3']);

        expect(urls).toEqual([
            'https://api.hubapi.com/scim/v2/Users?startIndex=1&count=2',
            'https://api.hubapi.com/scim/v2/Users?startIndex=3&count=2',
        ]);
    });

    it('supports two-page SCIM pagination for scim_groups in ListRecords', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const parsed = new URL(url);
            const start = parsed.searchParams.get('startIndex');
            if (start === '1') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [
                        { id: 'g1', displayName: 'Sales' },
                        { id: 'g2', displayName: 'Engineering' },
                    ],
                });
            }
            if (start === '3') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [{ id: 'g3', displayName: 'Support' }],
                });
            }
            return jsonResponse(400, { message: `unexpected scim_groups url ${url}` });
        });

        const connector = new HubSpotConnector();
        const p1 = await connector.ListRecords(listCtx('scim_groups', { PageSize: 2 }));
        expect(p1.HasMore).toBe(true);
        expect(p1.NextCursor).toBe('3');
        expect(p1.TotalCount).toBe(3);
        expect(p1.Records.map(r => r.ExternalID)).toEqual(['g1', 'g2']);
        expect(p1.Records[0].Fields['displayName']).toBe('Sales');

        const p2 = await connector.ListRecords(listCtx('scim_groups', { PageSize: 2, Cursor: p1.NextCursor }));
        expect(p2.HasMore).toBe(false);
        expect(p2.NextCursor).toBeUndefined();
        expect(p2.TotalCount).toBe(3);
        expect(p2.Records.map(r => r.ExternalID)).toEqual(['g3']);
        expect(p2.Records[0].Fields['displayName']).toBe('Support');

        expect(urls).toEqual([
            'https://api.hubapi.com/scim/v2/Groups?startIndex=1&count=2',
            'https://api.hubapi.com/scim/v2/Groups?startIndex=3&count=2',
        ]);
    });

    it('substitutes path placeholders from Filter for parameterized non-CRM objects and throws when missing', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, { results: [{ id: 'stage-1', label: 'Qualified' }] });
        });

        const connector = new HubSpotConnector();
        await expect(connector.ListRecords(listCtx('deal_pipeline_stages'))).rejects.toThrow(/pipelineId/);
        expect(urls).toHaveLength(0);

        const stages = await connector.ListRecords(listCtx('deal_pipeline_stages', {
            Filter: { pipelineId: 'default' },
        }));
        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/pipelines/deals/default/stages?limit=100']);
        expect(stages.Records[0].ExternalID).toBe('stage-1');
    });

    it('continues routing CRM objects like contacts to /crm/v3/objects/contacts', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, {
                results: [{
                    id: '9001',
                    properties: { email: 'lead@example.com', firstname: 'Lead' },
                    createdAt: '2026-01-01T00:00:00.000Z',
                    updatedAt: '2026-01-02T00:00:00.000Z',
                    archived: false,
                }],
            });
        });

        const connector = new HubSpotConnector();
        const result = await connector.ListRecords(listCtx('contacts', { PageSize: 10 }));
        const parsed = new URL(urls[0]);
        expect(parsed.pathname).toBe('/crm/v3/objects/contacts');
        expect(parsed.searchParams.get('limit')).toBe('10');
        expect(parsed.searchParams.get('properties')).toContain('email');
        expect(result.Records[0].ExternalID).toBe('9001');
        expect(result.Records[0].Fields['email']).toBe('lead@example.com');
    });
});

describe('HubSpotConnector GetRecord for owners and non-CRM objects (#524)', () => {
    it('fetches a single owner from /crm/v3/owners/{id} and preserves top-level fields', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, OWNER_1);
        });

        const connector = new HubSpotConnector();
        const owner = await connector.GetRecord(getCtx('owners', '101'));

        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/owners/101']);
        expect(owner).not.toBeNull();
        expect(owner!.ExternalID).toBe('101');
        expect(owner!.ObjectType).toBe('owners');
        expect(owner!.Fields).toMatchObject({
            id: '101',
            email: 'alice@example.com',
            firstName: 'Alice',
            lastName: 'Anderson',
        });
        expect(owner!.ModifiedAt).toEqual(new Date('2025-06-01T12:00:00.000Z'));
    });

    it('returns null when /crm/v3/owners/{id} responds with 404', async () => {
        vi.spyOn(globalThis, 'fetch').mockResolvedValue(jsonResponse(404, { message: 'Owner not found' }));

        const connector = new HubSpotConnector();
        expect(await connector.GetRecord(getCtx('owners', '99999'))).toBeNull();
    });

    it('throws loudly on HTTP 403 for GetRecord on owners', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(403, MISSING_SCOPE_403_BODY);
        });

        const connector = new HubSpotConnector();
        await expect(connector.GetRecord(getCtx('owners', '101'))).rejects.toThrow(/owners.*HTTP 403|HTTP 403.*owners/i);
        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/owners/101']);
    });

    it('unwraps the { list: { ... } } ListFetchResponse envelope for GetRecord on lists', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, {
                list: {
                    listId: '611',
                    listVersion: 1,
                    name: 'VIP Contacts',
                    objectTypeId: '0-1',
                    processingStatus: 'COMPLETE',
                    processingType: 'DYNAMIC',
                    updatedAt: '2026-02-10T08:30:00.000Z',
                },
            });
        });

        const connector = new HubSpotConnector();
        const list = await connector.GetRecord(getCtx('lists', '611'));

        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/lists/611']);
        expect(list).not.toBeNull();
        expect(list!.ExternalID).toBe('611');
        expect(list!.ObjectType).toBe('lists');
        expect(list!.Fields).toMatchObject({
            listId: '611',
            name: 'VIP Contacts',
            objectTypeId: '0-1',
            processingType: 'DYNAMIC',
        });
        expect(list!.Fields['list']).toBeUndefined();
        expect(list!.ModifiedAt).toEqual(new Date('2026-02-10T08:30:00.000Z'));
    });

    it('throws loudly when a non-CRM GetRecord response has no pkField/id identity (such as an unknown wrapper)', async () => {
        vi.spyOn(globalThis, 'fetch').mockResolvedValue(
            jsonResponse(200, { folder: { id: '42', name: 'Sales Lists' } })
        );

        const connector = new HubSpotConnector();
        await expect(connector.GetRecord(getCtx('list_folders', '42'))).rejects.toThrow(
            /list_folders.*id|id.*list_folders/i
        );
    });

    it('throws loudly when GetRecord on lists receives a response missing the list envelope or listId', async () => {
        const connector = new HubSpotConnector();

        vi.spyOn(globalThis, 'fetch').mockResolvedValueOnce(
            jsonResponse(200, { unexpected: { listId: '611' } })
        );
        await expect(connector.GetRecord(getCtx('lists', '611'))).rejects.toThrow(/lists.*list/i);

        vi.spyOn(globalThis, 'fetch').mockResolvedValueOnce(
            jsonResponse(200, { list: { name: 'Missing ID' } })
        );
        await expect(connector.GetRecord(getCtx('lists', '611'))).rejects.toThrow(/lists.*listId/i);
    });

    it('routes GetRecord for other non-CRM objects through apiPath and rejects unresolved placeholders', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, { id: 'default', label: 'Sales Pipeline' });
        });

        const connector = new HubSpotConnector();
        const pipeline = await connector.GetRecord(getCtx('deal_pipelines', 'default'));
        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/pipelines/deals/default']);
        expect(pipeline?.Fields['label']).toBe('Sales Pipeline');

        await expect(connector.GetRecord(getCtx('deal_pipeline_stages', 'stage-1'))).rejects.toThrow(/pipelineId/);
        await expect(connector.GetRecord(getCtx('owners', ''))).rejects.toThrow(/ExternalID/);
    });
});

describe('HubSpotConnector SearchRecords for owners and non-CRM objects (#524)', () => {
    it('queries /crm/v3/owners?email=... directly when filtering owners by email', async () => {
        const requests: Array<{ url: string; method: string }> = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
            requests.push({ url: String(input), method: init?.method ?? 'GET' });
            return jsonResponse(200, { results: [OWNER_1] });
        });

        const connector = new HubSpotConnector();
        const result = await connector.SearchRecords(searchCtx('owners', { email: 'alice@example.com' }));

        expect(requests).toEqual([
            { url: 'https://api.hubapi.com/crm/v3/owners?limit=100&email=alice%40example.com', method: 'GET' },
        ]);
        expect(result.Records).toHaveLength(1);
        expect(result.Records[0].ExternalID).toBe('101');
        expect(result.Records[0].Fields['email']).toBe('alice@example.com');
        expect(result.HasMore).toBe(false);
    });

    it('filters owners client-side across pages for non-query-param fields without sending invalid params', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const after = new URL(url).searchParams.get('after');
            if (!after) {
                return jsonResponse(200, {
                    results: [OWNER_1, OWNER_2],
                    paging: { next: { after: 'page-2' } },
                });
            }
            return jsonResponse(200, { results: [OWNER_3] });
        });

        const connector = new HubSpotConnector();
        const result = await connector.SearchRecords(searchCtx('owners', { firstName: 'Carol' }));

        expect(urls).toEqual([
            'https://api.hubapi.com/crm/v3/owners?limit=100',
            'https://api.hubapi.com/crm/v3/owners?limit=100&after=page-2',
        ]);
        expect(result.Records).toHaveLength(1);
        expect(result.Records[0].ExternalID).toBe('103');
        expect(result.Records[0].Fields['email']).toBe('carol@example.com');
        expect(result.HasMore).toBe(false);
    });

    it('rejects a blank email filter in SearchRecords instead of returning the unfiltered owner list', async () => {
        const fetchSpy = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
            jsonResponse(200, { results: [OWNER_1, OWNER_2, OWNER_3] })
        );

        const connector = new HubSpotConnector();
        await expect(
            connector.SearchRecords(searchCtx('owners', { email: '' }))
        ).rejects.toThrow(/owners.*email|email.*owners/i);
        await expect(
            connector.SearchRecords(searchCtx('owners', { email: '   ' }))
        ).rejects.toThrow(/owners.*email|email.*owners/i);
        await expect(
            connector.SearchRecords(searchCtx('owners', { firstName: '' }))
        ).rejects.toThrow(/owners.*firstName|firstName.*owners/i);
        expect(fetchSpy).not.toHaveBeenCalled();
    });

    it('throws loudly on HTTP 403 for SearchRecords on owners', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(403, MISSING_SCOPE_403_BODY);
        });

        const connector = new HubSpotConnector();
        await expect(connector.SearchRecords(searchCtx('owners', { email: 'alice@example.com' }))).rejects.toThrow(
            /owners.*HTTP 403|HTTP 403.*owners/i
        );
        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/owners?limit=100&email=alice%40example.com']);
    });

    it('continues routing CRM objects like contacts to POST /crm/v3/objects/contacts/search', async () => {
        const requests: Array<{ url: string; method: string }> = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
            requests.push({ url: String(input), method: init?.method ?? 'GET' });
            return jsonResponse(200, {
                total: 1,
                results: [{ id: '9001', properties: { email: 'lead@example.com' } }],
            });
        });

        const connector = new HubSpotConnector();
        const result = await connector.SearchRecords(searchCtx('contacts', { email: 'lead@example.com' }));

        expect(requests).toEqual([
            { url: 'https://api.hubapi.com/crm/v3/objects/contacts/search', method: 'POST' },
        ]);
        expect(result.Records[0].ExternalID).toBe('9001');
    });

    it('supports SearchRecords on other non-CRM objects like deal_pipelines and Page > 1 on owners', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const parsed = new URL(url);
            if (parsed.pathname === '/crm/v3/pipelines/deals') {
                return jsonResponse(200, {
                    results: [
                        { id: 'default', label: 'Sales Pipeline' },
                        { id: 'renewals', label: 'Renewals' },
                    ],
                });
            }
            if (parsed.pathname === '/crm/v3/owners') {
                const after = parsed.searchParams.get('after');
                if (!after) {
                    return jsonResponse(200, {
                        results: [OWNER_1],
                        paging: { next: { after: 'tok+2==' } },
                    });
                }
                if (after === 'tok+2==') {
                    return jsonResponse(200, { results: [OWNER_2] });
                }
            }
            return jsonResponse(404, { message: `unexpected ${url}` });
        });

        const connector = new HubSpotConnector();
        const pipelines = await connector.SearchRecords(searchCtx('deal_pipelines', { label: 'Renewals' }));
        expect(pipelines.Records).toHaveLength(1);
        expect(pipelines.Records[0].ExternalID).toBe('renewals');

        const page2 = await connector.SearchRecords(searchCtx('owners', {}, { Page: 2, PageSize: 1 }));
        expect(page2.Records).toHaveLength(1);
        expect(page2.Records[0].ExternalID).toBe('102');
        expect(page2.HasMore).toBe(false);

        expect(urls).toEqual([
            'https://api.hubapi.com/crm/v3/pipelines/deals?limit=100',
            'https://api.hubapi.com/crm/v3/owners?limit=1',
            'https://api.hubapi.com/crm/v3/owners?limit=1&after=tok%2B2%3D%3D',
        ]);
    });

    it('supports two-page SCIM pagination for scim_groups in SearchRecords', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const parsed = new URL(url);
            const start = parsed.searchParams.get('startIndex');
            if (start === '1') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [
                        { id: 'g1', displayName: 'Sales' },
                        { id: 'g2', displayName: 'Engineering' },
                    ],
                });
            }
            if (start === '3') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [{ id: 'g3', displayName: 'Support' }],
                });
            }
            return jsonResponse(400, { message: `unexpected scim_groups url ${url}` });
        });

        const connector = new HubSpotConnector();
        // Client-side filter must scan across both SCIM pages using startIndex/count instead of stopping after page 1.
        const filtered = await connector.SearchRecords(searchCtx('scim_groups', { displayName: 'Support' }, { PageSize: 2 }));
        expect(filtered.Records).toHaveLength(1);
        expect(filtered.Records[0].ExternalID).toBe('g3');
        expect(filtered.HasMore).toBe(false);

        // Direct page selection jumps straight to startIndex = (Page - 1) * PageSize + 1.
        const page2 = await connector.SearchRecords(searchCtx('scim_groups', {}, { Page: 2, PageSize: 2 }));
        expect(page2.Records.map(r => r.ExternalID)).toEqual(['g3']);
        expect(page2.TotalCount).toBe(3);
        expect(page2.HasMore).toBe(false);

        expect(urls).toEqual([
            'https://api.hubapi.com/scim/v2/Groups?startIndex=1&count=2',
            'https://api.hubapi.com/scim/v2/Groups?startIndex=3&count=2',
            'https://api.hubapi.com/scim/v2/Groups?startIndex=3&count=2',
        ]);
    });

    it('sends declared searchQueryParams server-side and filters remaining keys client-side on non-owners objects', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, {
                results: [
                    { id: 'ml-1', slug: 'intro', organizerUserId: '42', name: 'Intro Call' },
                    { id: 'ml-2', slug: 'demo', organizerUserId: '42', name: 'Product Demo' },
                ],
            });
        });

        const connector = new HubSpotConnector();
        const result = await connector.SearchRecords(searchCtx('meeting_scheduler', {
            organizerUserId: '42',
            slug: 'demo',
        }));

        expect(urls).toEqual([
            'https://api.hubapi.com/scheduler/v3/meetings/meeting-links?limit=100&organizerUserId=42',
        ]);
        expect(result.Records).toHaveLength(1);
        expect(result.Records[0].ExternalID).toBe('ml-2');
        expect(result.Records[0].Fields['slug']).toBe('demo');
    });
});

describe('HubSpotConnector FetchChanges for owners (#524)', () => {
    function ownersFetchCtx(overrides: Partial<FetchContext> = {}): FetchContext {
        return {
            CompanyIntegration: COMPANY_INTEGRATION,
            ContextUser: CONTEXT_USER,
            ObjectName: 'owners',
            WatermarkValue: null,
            BatchSize: 2,
            ...overrides,
        } as unknown as FetchContext;
    }

    it('pages two batches joined by after via /crm/v3/owners', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const after = new URL(url).searchParams.get('after');
            if (!after) {
                return jsonResponse(200, {
                    results: [OWNER_1, OWNER_2],
                    paging: { next: { after: 'next-owners-page' } },
                });
            }
            return jsonResponse(200, { results: [OWNER_3] });
        });

        const connector = new CachedObjectHubSpotConnector('Owners & Teams', '/crm/v3/owners');
        const batch1 = await connector.FetchChanges(ownersFetchCtx());
        expect(batch1.HasMore).toBe(true);
        expect(batch1.NextCursor).toBe('next-owners-page');
        expect(batch1.Records.map(r => r.ExternalID)).toEqual(['101', '102']);

        const batch2 = await connector.FetchChanges(ownersFetchCtx({ CurrentCursor: batch1.NextCursor }));
        expect(batch2.HasMore).toBe(false);
        expect(batch2.Records.map(r => r.ExternalID)).toEqual(['103']);

        expect(urls).toEqual([
            'https://api.hubapi.com/crm/v3/owners?limit=2',
            'https://api.hubapi.com/crm/v3/owners?limit=2&after=next-owners-page',
        ]);
    });

    it('throws loudly on HTTP 403 (missing crm.objects.owners.read scope) and never returns an empty list', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(403, MISSING_SCOPE_403_BODY);
        });

        const connector = new CachedObjectHubSpotConnector('Owners & Teams', '/crm/v3/owners');
        await expect(connector.FetchChanges(ownersFetchCtx())).rejects.toThrow(/owners.*HTTP 403|HTTP 403.*owners/i);
        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/owners?limit=2']);
    });

    it('does not append invalid updatedAfter param on incremental owners fetch and filters client-side by updatedAt', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            urls.push(String(input));
            return jsonResponse(200, { results: [OWNER_1, OWNER_2, OWNER_3] });
        });

        const connector = new CachedObjectHubSpotConnector('Owners & Teams', '/crm/v3/owners');
        const result = await connector.FetchChanges(ownersFetchCtx({
            BatchSize: 100,
            WatermarkValue: '2026-01-01T00:00:00.000Z',
        }));

        expect(urls).toEqual(['https://api.hubapi.com/crm/v3/owners?limit=100']);
        expect(urls[0]).not.toContain('updatedAfter');
        // OWNER_1 was updated in 2025 (before watermark); OWNER_2 and OWNER_3 were updated in 2026.
        expect(result.Records.map(r => r.ExternalID)).toEqual(['102', '103']);
        expect(result.NewWatermarkValue).toBe('2026-03-01T12:00:00.000Z');
    });

    it('throws loudly on HTTP 500 on page 2 of owners fetch instead of ending the scan early', async () => {
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const after = new URL(String(input)).searchParams.get('after');
            if (!after) {
                return jsonResponse(200, {
                    results: [OWNER_1],
                    paging: { next: { after: 'page-2' } },
                });
            }
            return jsonResponse(500, { status: 'error', message: 'internal error' });
        });

        const connector = new CachedObjectHubSpotConnector('Owners & Teams', '/crm/v3/owners');
        const batch1 = await connector.FetchChanges(ownersFetchCtx({ BatchSize: 1 }));
        expect(batch1.HasMore).toBe(true);

        await expect(
            connector.FetchChanges(ownersFetchCtx({ BatchSize: 1, CurrentCursor: batch1.NextCursor }))
        ).rejects.toThrow(/owners.*HTTP 500|HTTP 500.*owners/i);
    });

    it('pages two batches of scim_groups using SCIM startIndex/count pagination in FetchChanges', async () => {
        const urls: string[] = [];
        vi.spyOn(globalThis, 'fetch').mockImplementation(async input => {
            const url = String(input);
            urls.push(url);
            const start = new URL(url).searchParams.get('startIndex');
            if (start === '1') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [
                        { id: 'g1', displayName: 'Sales' },
                        { id: 'g2', displayName: 'Engineering' },
                    ],
                });
            }
            if (start === '3') {
                return jsonResponse(200, {
                    totalResults: 3,
                    Resources: [{ id: 'g3', displayName: 'Support' }],
                });
            }
            return jsonResponse(400, { message: `unexpected scim_groups url ${url}` });
        });

        const connector = new CachedObjectHubSpotConnector('Identity Provisioning (SCIM)', '/scim/v2/Groups');
        const batch1 = await connector.FetchChanges(ownersFetchCtx({ ObjectName: 'scim_groups', BatchSize: 2 }));
        expect(batch1.HasMore).toBe(true);
        expect(batch1.NextCursor).toBe('3');
        expect(batch1.Records.map(r => r.ExternalID)).toEqual(['g1', 'g2']);

        const batch2 = await connector.FetchChanges(ownersFetchCtx({
            ObjectName: 'scim_groups',
            BatchSize: 2,
            CurrentCursor: batch1.NextCursor,
        }));
        expect(batch2.HasMore).toBe(false);
        expect(batch2.NextCursor).toBeUndefined();
        expect(batch2.Records.map(r => r.ExternalID)).toEqual(['g3']);

        expect(urls).toEqual([
            'https://api.hubapi.com/scim/v2/Groups?startIndex=1&count=2',
            'https://api.hubapi.com/scim/v2/Groups?startIndex=3&count=2',
        ]);
    });
});
