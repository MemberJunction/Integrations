import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { RunView } from '@memberjunction/core';
import type { FetchContext, FetchBatchResult, RESTResponse, RESTAuthContext, CreateRecordContext, UpsertRecordContext } from '@memberjunction/integration-engine';
import { FieldMappingEngine, IntegrationEngine } from '@memberjunction/integration-engine';
import type { MJIntegrationObjectEntity, MJIntegrationObjectFieldEntity } from '@memberjunction/core-entities';
import { HubSpotConnector } from '../HubSpotConnector.js';

// --- Association write tests (mock only the HTTP transport boundary) ---

/** Captured outbound request, so tests can assert the exact shape sent to HubSpot. */
interface CapturedRequest {
    url: string;
    method: string;
    body: unknown;
}

/**
 * Test connector that overrides the HTTP transport boundary (MakeHTTPRequest) and
 * short-circuits auth. CRUD logic above the transport runs for real, so these tests
 * exercise CreateRecord/DeleteRecord end-to-end down to the wire request.
 */
class TestHubSpotConnector extends HubSpotConnector {
    public Captured: CapturedRequest[] = [];
    /** Queue of canned responses returned by MakeHTTPRequest, in call order. */
    public Responses: RESTResponse[] = [];

    constructor() {
        super();
        // Pre-seed the private auth cache so Authenticate() returns immediately (no token needed).
        (this as unknown as { _cachedAuth: RESTAuthContext })._cachedAuth = { Token: 'test-token' };
    }

    protected override async MakeHTTPRequest(
        _auth: RESTAuthContext,
        url: string,
        method: string,
        _headers: Record<string, string>,
        body?: unknown
    ): Promise<RESTResponse> {
        this.Captured.push({ url, method, body });
        const next = this.Responses.shift();
        if (!next) throw new Error(`TestHubSpotConnector: no canned response queued for ${method} ${url}`);
        return next;
    }
}

/** Builds a CreateRecordContext for an association object with the given FK attributes. */
function assocCreateCtx(objectName: string, attributes: Record<string, unknown>): CreateRecordContext {
    return { CompanyIntegration: {}, ContextUser: {}, ObjectName: objectName, Attributes: attributes };
}

/** Builds an UpsertRecordContext for a CRM object (e.g. contacts) with the given attributes. */
function upsertCtx(objectName: string, attributes: Record<string, unknown>, idProperty?: string): UpsertRecordContext {
    return { CompanyIntegration: {}, ContextUser: {}, ObjectName: objectName, Attributes: attributes, IDProperty: idProperty };
}

/** Convenience: a single canned batch/upsert response body that HubSpot returns for one input. */
function batchUpsertBody(id: string) {
    return { status: 'COMPLETE', results: [{ id, properties: {} }] };
}

describe('HubSpotConnector association create (request shape)', () => {
    it('sends from=deal, to=contact with HUBSPOT_DEFINED typeId 3 to the batch/create endpoint', async () => {
        const connector = new TestHubSpotConnector();
        connector.Responses.push({
            Status: 201,
            Body: { status: 'COMPLETE', results: [{ fromObjectId: 999, toObjectId: 111 }] },
        } as RESTResponse);

        await connector.CreateRecord(assocCreateCtx('assoc_contacts_deals', { contact_id: '111', deal_id: '999' }));

        expect(connector.Captured).toHaveLength(1);
        const req = connector.Captured[0];
        expect(req.url).toContain('/crm/v4/associations/deals/contacts/batch/create');
        const body = req.body as { inputs: Array<{ from: { id: string }; to: { id: string }; types: Array<{ associationCategory: string; associationTypeId: number }> }> };
        expect(body.inputs[0].from.id).toBe('999'); // deal is the wire 'from'
        expect(body.inputs[0].to.id).toBe('111');   // contact is the wire 'to'
        expect(body.inputs[0].types).toEqual([{ associationCategory: 'HUBSPOT_DEFINED', associationTypeId: 3 }]);
    });
});

describe('HubSpotConnector association create (response validation)', () => {
    it('returns Success=false when HubSpot reports a 2xx with numErrors (the silent-failure guard)', async () => {
        const connector = new TestHubSpotConnector();
        // Real response shape returned by HubSpot batch/create for an invalid contact id:
        connector.Responses.push({
            Status: 200,
            Body: {
                status: 'COMPLETE',
                results: [],
                errors: [{ status: 'error', category: 'VALIDATION_ERROR', message: 'CONTACT=99999999999 is not valid' }],
                numErrors: 1,
            },
        } as RESTResponse);

        const result = await connector.CreateRecord(assocCreateCtx('assoc_contacts_deals', { contact_id: '99999999999', deal_id: '999' }));

        expect(result.Success).toBe(false);
        expect(result.ErrorMessage).toContain('is not valid');
    });

    it('returns Success=false on a 2xx with empty results and no errors (the original empty-types no-op)', async () => {
        const connector = new TestHubSpotConnector();
        // The original bug: HubSpot accepts an empty types:[] request with a clean 2xx but links nothing.
        connector.Responses.push({
            Status: 201,
            Body: { status: 'COMPLETE', results: [] },
        } as RESTResponse);

        const result = await connector.CreateRecord(assocCreateCtx('assoc_contacts_deals', { contact_id: '111', deal_id: '999' }));

        expect(result.Success).toBe(false);
    });

    it('returns Success=true with ExternalID in pkFields order (not wire order) on a confirmed create', async () => {
        const connector = new TestHubSpotConnector();
        connector.Responses.push({
            Status: 201,
            Body: { status: 'COMPLETE', results: [{ fromObjectId: 999, toObjectId: 111 }] },
        } as RESTResponse);

        const result = await connector.CreateRecord(assocCreateCtx('assoc_contacts_deals', { contact_id: '111', deal_id: '999' }));

        expect(result.Success).toBe(true);
        // Stored key is contact_id|deal_id (pkFields order), even though the wire call was deal->contact.
        expect(result.ExternalID).toBe('111|999');
    });
});

describe('HubSpotConnector association create (runtime /labels resolution)', () => {
    it('resolves the typeId via /labels for a pair with no hardcoded typeId, picking the unlabeled HUBSPOT_DEFINED entry', async () => {
        const connector = new TestHubSpotConnector();
        // First call: /labels lookup. deals/companies exposes TWO HUBSPOT_DEFINED defaults — pick the unlabeled one (341).
        connector.Responses.push({
            Status: 200,
            Body: { results: [
                { category: 'HUBSPOT_DEFINED', typeId: 5, label: 'Primary' },
                { category: 'HUBSPOT_DEFINED', typeId: 341, label: null },
            ] },
        } as RESTResponse);
        // Second call: the create itself.
        connector.Responses.push({
            Status: 201,
            Body: { status: 'COMPLETE', results: [{ fromObjectId: 22, toObjectId: 33 }] },
        } as RESTResponse);

        const result = await connector.CreateRecord(assocCreateCtx('assoc_companies_deals', { company_id: '33', deal_id: '22' }));

        expect(result.Success).toBe(true);
        // Two captured requests: the /labels lookup, then the create.
        const labelsReq = connector.Captured.find(r => r.url.includes('/labels'));
        expect(labelsReq).toBeDefined();
        const createReq = connector.Captured.find(r => r.url.includes('batch/create'))!;
        const body = createReq.body as { inputs: Array<{ types: Array<{ associationCategory: string; associationTypeId: number }> }> };
        // Must NOT be empty types (the original bug); must be the unlabeled HUBSPOT_DEFINED typeId.
        expect(body.inputs[0].types).toEqual([{ associationCategory: 'HUBSPOT_DEFINED', associationTypeId: 341 }]);
    });
});

describe('HubSpotConnector association create (un-migrated pair via apiPath order + /labels)', () => {
    it('resolves typeId via /labels in apiPath order for a pair with no explicit wire config, never sending empty types', async () => {
        const connector = new TestHubSpotConnector();
        // assoc_deals_line_items has only pkFields+apiPath (no fromType/toType/typeId) — the un-migrated shape.
        connector.Responses.push({
            Status: 200,
            Body: { results: [{ category: 'HUBSPOT_DEFINED', typeId: 19, label: null }] },
        } as RESTResponse);
        connector.Responses.push({
            Status: 201,
            Body: { status: 'COMPLETE', results: [{ fromObjectId: 5, toObjectId: 7 }] },
        } as RESTResponse);

        const result = await connector.CreateRecord(assocCreateCtx('assoc_deals_line_items', { deal_id: '5', line_item_id: '7' }));

        expect(result.Success).toBe(true);
        // /labels was queried in apiPath order (deals/line_items), and create used the resolved id — not empty types.
        const labelsReq = connector.Captured.find(r => r.url.includes('/labels'))!;
        expect(labelsReq.url).toContain('/crm/v4/associations/deals/line_items/labels');
        const createReq = connector.Captured.find(r => r.url.includes('batch/create'))!;
        const body = createReq.body as { inputs: Array<{ types: Array<{ associationTypeId: number }> }> };
        expect(body.inputs[0].types).toEqual([{ associationCategory: 'HUBSPOT_DEFINED', associationTypeId: 19 }]);
    });
});

describe('HubSpotConnector association delete', () => {
    it('parses the stored key (contact|deal) and sends wire direction deal->contact to batch/archive', async () => {
        const connector = new TestHubSpotConnector();
        connector.Responses.push({ Status: 204, Body: {} } as RESTResponse);

        // ExternalID is in pkFields order: contact_id|deal_id
        const result = await connector.DeleteRecord({
            CompanyIntegration: {}, ContextUser: {}, ObjectName: 'assoc_contacts_deals', ExternalID: '111|999',
        });

        expect(result.Success).toBe(true);
        const req = connector.Captured[0];
        expect(req.url).toContain('/crm/v4/associations/deals/contacts/batch/archive');
        const body = req.body as { inputs: Array<{ from: { id: string }; to: { id: string } }> };
        expect(body.inputs[0].from.id).toBe('999'); // deal is the wire 'from'
        expect(body.inputs[0].to.id).toBe('111');   // contact is the wire 'to'
    });
});

// --- Idempotent contact upsert (idProperty=email) ---
// HubSpot's single-record PATCH .../{email}?idProperty=email does NOT create-on-missing
// (verified live: 404). The idempotent path is POST .../batch/upsert with a batch-of-one,
// which creates-on-missing and updates-on-existing without a 409 (verified live: 200, then 200).
describe('HubSpotConnector contact upsert (idProperty)', () => {
    it('issues ONE call to .../batch/upsert with idProperty=email — no separate search-then-create', async () => {
        const connector = new TestHubSpotConnector();
        connector.Responses.push({ Status: 201, Body: batchUpsertBody('225903727925') } as RESTResponse);

        const result = await connector.Upsert(upsertCtx('contacts', { email: 'contact@example.com', firstname: 'Test', lastname: 'Contact' }));

        // The whole point: exactly one wire call, so there is no gap for a concurrent writer to race into.
        expect(connector.Captured).toHaveLength(1);
        const req = connector.Captured[0];
        expect(req.method).toBe('POST');
        expect(req.url).toContain('/crm/v3/objects/contacts/batch/upsert');
        const body = req.body as { inputs: Array<{ idProperty: string; id: string; properties: Record<string, unknown> }> };
        expect(body.inputs).toHaveLength(1);
        expect(body.inputs[0].idProperty).toBe('email');
        expect(body.inputs[0].id).toBe('contact@example.com');
        expect(body.inputs[0].properties).toMatchObject({ email: 'contact@example.com', firstname: 'Test', lastname: 'Contact' });

        expect(result.Success).toBe(true);
        expect(result.ExternalID).toBe('225903727925');
    });

    it('an already-existing email returns 200 (update), NOT 409 — the race is defined out of existence', async () => {
        const connector = new TestHubSpotConnector();
        // HubSpot's response when the email already exists: batch/upsert UPDATES it and returns 2xx with the existing id.
        // (Live-verified: 1st upsert 200, 2nd upsert 200 — no 409.)
        connector.Responses.push({ Status: 200, Body: batchUpsertBody('225903727925') } as RESTResponse);

        const result = await connector.Upsert(upsertCtx('contacts', { email: 'contact@example.com', firstname: 'Test', lastname: 'Contact' }));

        // With search-then-create this path was a 409 (a concurrent writer fills the gap between the
        // search and the create); with the single idempotent batch/upsert it is a normal 200 update.
        // The collision is no longer a condition that can produce an error.
        expect(result.Success).toBe(true);
        expect(result.StatusCode).toBe(200);
        expect(result.ExternalID).toBe('225903727925');
        // Still exactly one wire call — no search precedes it.
        expect(connector.Captured).toHaveLength(1);
    });

    it('a real failure (401) still surfaces as CRUDResult.Success=false — errors are not swallowed', async () => {
        const connector = new TestHubSpotConnector();
        connector.Responses.push({ Status: 401, Body: { message: 'Authentication credentials not found' } } as RESTResponse);

        const result = await connector.Upsert(upsertCtx('contacts', { email: 'contact@example.com' }));

        // Only the duplicate case is benign; genuine failures stay loud.
        expect(result.Success).toBe(false);
        expect(result.StatusCode).toBe(401);
        expect(result.ErrorMessage).toContain('Authentication credentials not found');
    });

    it('a 2xx batch envelope reporting numErrors surfaces as failure — never trust a bare 2xx', async () => {
        const connector = new TestHubSpotConnector();
        // HubSpot can return 2xx while reporting per-input errors in the batch envelope.
        connector.Responses.push({
            Status: 200,
            Body: { status: 'COMPLETE', results: [], errors: [{ message: 'Property "email" is invalid' }], numErrors: 1 },
        } as RESTResponse);

        const result = await connector.Upsert(upsertCtx('contacts', { email: 'not-an-email' }));

        expect(result.Success).toBe(false);
        expect(result.ErrorMessage).toContain('is invalid');
    });

    it('a 2xx with a result that has no id surfaces as failure — never report success with an empty ExternalID', async () => {
        const connector = new TestHubSpotConnector();
        // Degenerate-but-2xx: a result object exists but carries no usable id. Reporting Success here
        // with ExternalID='' would silently break any later lookup keyed on the returned id.
        connector.Responses.push({ Status: 200, Body: { status: 'COMPLETE', results: [{ properties: {} }] } } as RESTResponse);

        const result = await connector.Upsert(upsertCtx('contacts', { email: 'contact@example.com' }));

        expect(result.Success).toBe(false);
        expect(result.ExternalID ?? '').not.toBe('225903727925'); // no fabricated id
    });

    it('CreateRecord on a duplicate email returns 409 — the behavior Upsert replaces (contrast anchor)', async () => {
        const connector = new TestHubSpotConnector();
        // Documents the bug permanently: plain create on an already-existing email collides.
        connector.Responses.push({
            Status: 409,
            Body: { message: 'Contact already exists. Existing ID: 225903727925' },
        } as RESTResponse);

        const result = await connector.CreateRecord(assocCreateCtx('contacts', { email: 'contact@example.com', firstname: 'Test' }));

        expect(result.Success).toBe(false);
        expect(result.StatusCode).toBe(409);
        // Pin the endpoint: CreateRecord for a CRM object MUST hit v3/objects (the create-only path that 409s),
        // NOT batch/upsert. Otherwise this contrast anchor would silently pass even if create regressed to upsert.
        expect(connector.Captured).toHaveLength(1);
        expect(connector.Captured[0].url).toContain('/crm/v3/objects/contacts');
        expect(connector.Captured[0].url).not.toContain('batch/upsert');
    });
});

// --- Unit tests (no DB or API required) ---
describe('HubSpotConnector (unit)', () => {
    describe('GetDefaultFieldMappings', () => {
        const connector = new HubSpotConnector();

        it('should return mappings for contacts', () => {
            const mappings = connector.GetDefaultFieldMappings('contacts', 'Contacts');
            expect(mappings.length).toBe(6);

            const emailMapping = mappings.find((m) => m.SourceFieldName === 'email');
            expect(emailMapping).toBeDefined();
            expect(emailMapping!.DestinationFieldName).toBe('Email');
            expect(emailMapping!.IsKeyField).toBe(true);

            const firstNameMapping = mappings.find((m) => m.SourceFieldName === 'firstname');
            expect(firstNameMapping!.DestinationFieldName).toBe('FirstName');
        });

        it('should return mappings for companies', () => {
            const mappings = connector.GetDefaultFieldMappings('companies', 'Companies');
            expect(mappings.length).toBe(5);

            const nameMapping = mappings.find((m) => m.SourceFieldName === 'name');
            expect(nameMapping).toBeDefined();
            expect(nameMapping!.DestinationFieldName).toBe('Name');
            expect(nameMapping!.IsKeyField).toBe(true);
        });

        it('should return mappings for deals', () => {
            const mappings = connector.GetDefaultFieldMappings('deals', 'Deals');
            expect(mappings.length).toBe(5);

            const dealMapping = mappings.find((m) => m.SourceFieldName === 'dealname');
            expect(dealMapping).toBeDefined();
            expect(dealMapping!.DestinationFieldName).toBe('Name');
            expect(dealMapping!.IsKeyField).toBe(true);
        });

        it('should return empty array for unknown objects', () => {
            const mappings = connector.GetDefaultFieldMappings('unknown_object', 'Unknown');
            expect(mappings).toEqual([]);
        });
    });

    describe('MapHubSpotType', () => {
        const connector = new HubSpotConnector();

        it('should map string types correctly', () => {
            expect(connector.MapHubSpotType('string', 'text')).toBe('string');
            expect(connector.MapHubSpotType('string', 'textarea')).toBe('text');
            expect(connector.MapHubSpotType('string', 'html')).toBe('html');
        });

        it('should map numeric and date types', () => {
            expect(connector.MapHubSpotType('number', 'number')).toBe('number');
            expect(connector.MapHubSpotType('date', 'date')).toBe('datetime');
            expect(connector.MapHubSpotType('datetime', 'date')).toBe('datetime');
        });

        it('should map boolean and enum types', () => {
            expect(connector.MapHubSpotType('bool', 'booleancheckbox')).toBe('boolean');
            expect(connector.MapHubSpotType('enumeration', 'select')).toBe('enum');
        });

        it('should pass through unknown types', () => {
            expect(connector.MapHubSpotType('custom_widget', 'widget')).toBe('custom_widget');
        });

        it('should map phone_number to string', () => {
            expect(connector.MapHubSpotType('phone_number', 'phonenumber')).toBe('string');
        });
    });

    describe('MapPropertyToField', () => {
        const connector = new HubSpotConnector();

        it('should convert a HubSpot property definition to field schema', () => {
            const result = connector.MapPropertyToField({
                name: 'email',
                label: 'Email',
                type: 'string',
                fieldType: 'text',
                groupName: 'contactinformation',
                description: 'Contact email',
                hasUniqueValue: true,
                calculated: false,
                externalOptions: false,
            });

            expect(result.Name).toBe('email');
            expect(result.Label).toBe('Email');
            expect(result.DataType).toBe('string');
            expect(result.IsUniqueKey).toBe(true);
            expect(result.IsReadOnly).toBe(false);
        });

        it('should mark calculated properties as read-only', () => {
            const result = connector.MapPropertyToField({
                name: 'hs_object_id',
                label: 'Object ID',
                type: 'number',
                fieldType: 'number',
                groupName: 'contactinformation',
                description: '',
                hasUniqueValue: true,
                calculated: true,
                externalOptions: false,
            });

            expect(result.IsReadOnly).toBe(true);
        });
    });

    describe('GetDefaultConfiguration', () => {
        const connector = new HubSpotConnector();

        it('should return HubSpot schema name', () => {
            const config = connector.GetDefaultConfiguration();
            expect(config.DefaultSchemaName).toBe('HubSpot');
        });
    });
});

// --- Requested properties (Integrations #425) ---

/** Exposes the two CRM read paths so tests can assert the properties each one asks HubSpot for. */
class PropertiesTestHubSpot extends TestHubSpotConnector {
    public runFullLoad(ctx: FetchContext): Promise<FetchBatchResult> {
        return (this as unknown as { FetchCRMFullLoad(c: FetchContext): Promise<FetchBatchResult> }).FetchCRMFullLoad(ctx);
    }
    public runIncremental(ctx: FetchContext): Promise<FetchBatchResult> {
        return (this as unknown as { FetchIncrementalChanges(c: FetchContext, w: string): Promise<FetchBatchResult> })
            .FetchIncrementalChanges(ctx, ctx.WatermarkValue ?? '');
    }
}

function propsCtx(objectName: string, watermark: string | null, requested?: string[]): FetchContext {
    return {
        CompanyIntegration: {},
        ContextUser: {},
        ObjectName: objectName,
        WatermarkValue: watermark,
        BatchSize: 100,
        RequestedSourceFields: requested,
    } as unknown as FetchContext;
}

/** The `properties=` list of a full-load GET URL. */
function urlProperties(url: string): string[] {
    return (new URL(url).searchParams.get('properties') ?? '').split(',');
}

const EMPTY_LIST: RESTResponse = { Status: 200, Body: { results: [] }, Headers: {} };
const EMPTY_SEARCH: RESTResponse = { Status: 200, Body: { results: [], total: 0 }, Headers: {} };

describe('HubSpotConnector requested properties (#425)', () => {
    it('full load requests a mapped custom property alongside the default list', async () => {
        const connector = new PropertiesTestHubSpot();
        connector.Responses.push(EMPTY_LIST);
        await connector.runFullLoad(propsCtx('contacts', null, ['email', 'custom_member_tier']));

        const props = urlProperties(connector.Captured[0].url);
        expect(props).toContain('custom_member_tier');
        expect(props).toContain('firstname');        // unmapped default property is kept
        expect(props).toContain('lastmodifieddate'); // watermark field
        expect(new Set(props).size).toBe(props.length);
    });

    it('incremental search requests a mapped custom property alongside the default list', async () => {
        const connector = new PropertiesTestHubSpot();
        connector.Responses.push(EMPTY_SEARCH, EMPTY_LIST); // live page, then archived (delete) page
        vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue(
            { Success: true, Results: [{ DeleteBehavior: 'SoftDelete' }] } as unknown as Awaited<ReturnType<RunView['RunView']>>
        );
        const ctx = propsCtx('contacts', '2026-01-01T00:00:00.000Z', ['custom_member_tier']);
        const live = await connector.runIncremental(ctx);
        await connector.runIncremental({ ...ctx, CurrentCursor: live.NextCursor });
        vi.restoreAllMocks();

        const [search, archivedList] = connector.Captured;
        for (const props of [(search.body as { properties: string[] }).properties, urlProperties(archivedList.url)]) {
            expect(props).toContain('custom_member_tier');
            expect(props).toContain('firstname');
        }
    });

    it('requests the default list when no fields are requested', async () => {
        const connector = new PropertiesTestHubSpot();
        connector.Responses.push(EMPTY_LIST);
        await connector.runFullLoad(propsCtx('deals', null));

        expect(urlProperties(connector.Captured[0].url)).toContain('dealname');
    });

    it('requests the deal primary company and contact owner/last-engaged by default', async () => {
        const connector = new PropertiesTestHubSpot();
        connector.Responses.push(EMPTY_LIST, EMPTY_LIST);
        await connector.runFullLoad(propsCtx('deals', null));
        await connector.runFullLoad(propsCtx('contacts', null));

        expect(urlProperties(connector.Captured[0].url)).toContain('hs_primary_associated_company');
        const contactProps = urlProperties(connector.Captured[1].url);
        expect(contactProps).toContain('hubspot_owner_id');
        expect(contactProps).toContain('hs_last_sales_activity_timestamp');
    });
});

describe('HubSpotConnector requested property names are normalized', () => {
    const messy = [' Custom_Tier ', 'custom_tier', 'EMAIL', '', '   ', 'hs_object_id', 'createdAt', 'archived', 'a&b=c d'];

    /** The property list of a request, whether it is a search body or a list URL. */
    async function sentProperties(watermark: string | null, cursor?: string): Promise<{ names: string[]; request: CapturedRequest }> {
        const connector = new PropertiesTestHubSpot();
        connector.Responses.push(watermark && !cursor ? EMPTY_SEARCH : EMPTY_LIST);
        vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue(
            { Success: true, Results: [{ DeleteBehavior: 'SoftDelete' }] } as unknown as Awaited<ReturnType<RunView['RunView']>>
        );
        const ctx = { ...propsCtx('contacts', watermark, messy), CurrentCursor: cursor } as FetchContext;
        await (watermark ? connector.runIncremental(ctx) : connector.runFullLoad(ctx));
        vi.restoreAllMocks();
        const [request] = connector.Captured;
        return { names: (request.body as { properties: string[] } | undefined)?.properties ?? urlProperties(request.url), request };
    }

    it.each([
        ['full load', null, undefined],
        ['incremental search', '2026-01-01T00:00:00.000Z', undefined],
        ['archived listing', '2026-01-01T00:00:00.000Z', JSON.stringify({ Phase: 'archived' })],
    ])('%s: trimmed, no blanks, no envelope fields, one spelling per name', async (_label, watermark, cursor) => {
        const { names, request } = await sentProperties(watermark, cursor);
        expect(names.filter(n => n.toLowerCase() === 'custom_tier')).toEqual(['custom_tier']);
        expect(names.filter(n => n.toLowerCase() === 'email')).toEqual(['email']);
        expect(names).toContain('a&b=c d');
        expect(names).toContain('firstname');
        for (const absent of ['', 'createdat', 'createdAt', 'archived']) expect(names).not.toContain(absent);
        expect(new Set(names.map(n => n.toLowerCase())).size).toBe(names.length);
        if (request.method === 'GET') {
            expect(request.url).toContain('a%26b%3Dc%20d');
            expect(request.url).toMatch(/properties=email,firstname/); // the separator itself stays a plain comma
        }
    });

    it('sends the default list when every requested name is blank', async () => {
        const connector = new PropertiesTestHubSpot();
        connector.Responses.push(EMPTY_LIST, EMPTY_LIST);
        await connector.runFullLoad(propsCtx('contacts', null));
        await connector.runFullLoad(propsCtx('contacts', null, ['', '  ']));
        expect(connector.Captured[1].url).toBe(connector.Captured[0].url);
    });
});

/** A portal whose records have a value for every property, enforcing HubSpot's documented request limits. */
class WideHubSpot extends PropertiesTestHubSpot {
    /** Live record ids, ascending. */
    public Live: number[] = [];
    public Archived: number[] = [];
    /** Ids deleted between the page and the batch read. */
    public Vanished = new Set<string>();
    /** How a batch read answers for a vanished id: with HubSpot's not-found error, or with nothing at all. */
    public ReportsNotFound = true;
    public PageSize = 100;

    protected override async MakeHTTPRequest(_auth: RESTAuthContext, url: string, method: string, _headers: Record<string, string>, body?: unknown): Promise<RESTResponse> {
        this.Captured.push({ url, method, body });
        const { pathname, searchParams } = new URL(url);
        const archived = searchParams.get('archived') === 'true';
        if (pathname.endsWith('/batch/read')) return this.BatchRead(body as BatchReadBody, archived);
        if (pathname.endsWith('/search')) return this.Search(body as WideSearchBody);
        if (url.length > 2_000) return { Status: 414, Body: { message: 'URI Too Long' }, Headers: {} };
        return this.Page(archived ? this.Archived : this.Live, Number(searchParams.get('after') ?? 0), urlProperties(url), archived);
    }

    private Search(body: WideSearchBody): RESTResponse {
        if (JSON.stringify(body).length > 3_000) return { Status: 400, Body: { message: 'request body is too long' }, Headers: {} };
        const after = body.filterGroups[0].filters.find(f => f.propertyName === 'hs_object_id')?.value;
        return this.Page(this.Live, Number(after ?? 0), body.properties, false);
    }

    private Page(ids: number[], after: number, properties: string[], archived: boolean): RESTResponse {
        const matching = ids.filter(id => id > after);
        const page = matching.slice(0, this.PageSize);
        const more = matching.length > page.length;
        return {
            Status: 200, Headers: {},
            Body: {
                total: matching.length,
                results: page.map(id => this.Wire(String(id), properties, archived, 'page')),
                ...(more ? { paging: { next: { after: String(page[page.length - 1]) } } } : {}),
            },
        };
    }

    private BatchRead(body: BatchReadBody, archived: boolean): RESTResponse {
        if (body.inputs.length > 100) return { Status: 400, Body: { message: 'too many inputs' }, Headers: {} };
        const pool = new Set((archived ? this.Archived : this.Live).map(String));
        const missing = body.inputs.filter(i => !pool.has(i.id) || this.Vanished.has(i.id)).map(i => i.id);
        const results = body.inputs.filter(i => !missing.includes(i.id)).map(i => this.Wire(i.id, body.properties, archived, 'batch')).reverse();
        if (missing.length === 0) return { Status: 200, Body: { status: 'COMPLETE', results }, Headers: {} };
        const errors = this.ReportsNotFound ? [{ status: 'error', category: 'OBJECT_NOT_FOUND', message: 'Could not get some objects', context: { ids: missing } }] : [];
        return { Status: 207, Body: { status: 'COMPLETE', results, numErrors: errors.length, errors }, Headers: {} };
    }

    /** Like HubSpot, a batch read always adds the modified date, by then a newer one than the page had. */
    private Wire(id: string, properties: string[], archived: boolean, source: 'page' | 'batch'): Record<string, unknown> {
        const modified = source === 'page' ? '2026-02-01T00:00:00.000Z' : '2026-03-01T00:00:00.000Z';
        const values = Object.fromEntries(properties.map(p => [p, `${p}:${id}`]));
        const dates = Object.fromEntries(['lastmodifieddate', 'hs_lastmodifieddate']
            .filter(p => source === 'batch' || properties.includes(p)).map(p => [p, modified]));
        return { id, properties: { ...values, ...dates }, archived, ...(archived ? { archivedAt: '2026-02-01T00:00:00.000Z' } : {}) };
    }

    public requests(kind: 'search' | 'batch' | 'list'): CapturedRequest[] {
        return this.Captured.filter(r => kind === (r.url.includes('/batch/read') ? 'batch' : r.url.includes('/search') ? 'search' : 'list'));
    }
}

interface BatchReadBody { inputs: Array<{ id: string }>; properties: string[] }
interface WideSearchBody { filterGroups: Array<{ filters: Array<{ propertyName: string; value: string }> }>; properties: string[] }

describe('HubSpotConnector wide mappings stay inside HubSpot\'s request limits', () => {
    const WATERMARK = '2026-01-01T00:00:00.000Z';
    const custom = Array.from({ length: 180 }, (_, i) => `custom_member_property_${i}`);
    const ids = (from: number, count: number): number[] => Array.from({ length: count }, (_, i) => from + i);

    beforeEach(() => {
        vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue(
            { Success: true, Results: [{ DeleteBehavior: 'SoftDelete' }] } as unknown as Awaited<ReturnType<RunView['RunView']>>
        );
    });
    afterEach(() => { vi.restoreAllMocks(); });

    /** Pages one read to the end, the way the engine does. */
    async function readAll(connector: WideHubSpot, watermark: string | null, requested: string[] | undefined = custom) {
        const records: FetchBatchResult['Records'] = [];
        const warnings: string[] = [];
        let cursor: string | undefined;
        for (let page = 0; page < 50; page++) {
            const ctx = { ...propsCtx('contacts', watermark, requested), CurrentCursor: cursor } as FetchContext;
            const batch = await (watermark ? connector.runIncremental(ctx) : connector.runFullLoad(ctx));
            records.push(...batch.Records);
            warnings.push(...(batch.Warnings ?? []).map(w => w.Code));
            if (!batch.HasMore) return { records, warnings, last: batch };
            cursor = batch.NextCursor;
        }
        throw new Error('runaway pagination loop');
    }

    /** Every default and custom property arrived, each on its own record. */
    function expectComplete(records: FetchBatchResult['Records']): void {
        for (const record of records) {
            for (const name of ['email', 'firstname', 'createdate', ...custom]) expect(record.Fields[name]).toBe(`${name}:${record.ExternalID}`);
        }
    }

    it('incremental search: the body stays under 3,000 characters and every property arrives, across pages', async () => {
        const connector = new WideHubSpot();
        connector.Live = ids(1, 250);
        const { records, warnings } = await readAll(connector, WATERMARK);

        expect(records.map(r => r.ExternalID)).toEqual(ids(1, 250).map(String));
        expectComplete(records);
        expect(warnings).toEqual([]);
        expect(connector.requests('search')).toHaveLength(3);
        for (const search of connector.requests('search')) {
            expect(JSON.stringify(search.body).length).toBeLessThan(3_000);
            expect((search.body as WideSearchBody).properties).toEqual(['lastmodifieddate', 'createdate']);
        }
        for (const batch of connector.requests('batch')) {
            const body = batch.body as BatchReadBody;
            expect(body.inputs.length).toBeLessThanOrEqual(100);
            expect(body.properties.length).toBeLessThanOrEqual(100);
        }
    });

    it('full load: every URL stays bounded and every property arrives, across pages', async () => {
        const connector = new WideHubSpot();
        connector.Live = ids(1, 230);
        const { records, last } = await readAll(connector, null);

        expect(records).toHaveLength(230);
        expectComplete(records);
        for (const request of connector.Captured) expect(request.url.length).toBeLessThanOrEqual(2_000);
        for (const batch of connector.requests('batch')) expect(batch.url).not.toContain('archived');
        // The modified date the page saw is kept, so an edit made in between is read again, never skipped.
        expect(last.NewWatermarkValue).toBe('2026-02-01T00:00:00.000Z');
    });

    it('archived listing: bounded URL, archived batch read, and only for the records that count', async () => {
        const connector = new WideHubSpot();
        connector.Archived = ids(500, 3);
        const { records } = await readAll(connector, WATERMARK);

        expect(records.map(r => [r.ExternalID, r.IsDeleted])).toEqual([['500', true], ['501', true], ['502', true]]);
        expectComplete(records);
        for (const list of connector.requests('list')) expect(list.url.length).toBeLessThanOrEqual(2_000);
        expect(connector.requests('batch').length).toBeGreaterThan(0);
        for (const batch of connector.requests('batch')) expect(new URL(batch.url).searchParams.get('archived')).toBe('true');

        const old = new WideHubSpot();
        old.Archived = ids(500, 3);
        await readAll(old, '2026-06-01T00:00:00.000Z'); // all archived before this
        expect(old.requests('batch')).toHaveLength(0);
    });

    it('archived listing: a delete is kept even when its properties can no longer be read', async () => {
        const connector = new WideHubSpot();
        connector.Archived = ids(500, 2);
        connector.Vanished.add('501');
        const { records } = await readAll(connector, WATERMARK);
        expect(records.map(r => [r.ExternalID, r.IsDeleted])).toEqual([['500', true], ['501', true]]);
    });

    it.each([['full load', null], ['incremental', WATERMARK]])('%s: an ordinary mapping is still one request per page, with no batch read', async (_label, watermark) => {
        const connector = new WideHubSpot();
        connector.Live = ids(1, 5);
        const { records } = await readAll(connector, watermark, ['custom_member_tier']);
        expect(records[0].Fields.custom_member_tier).toBe('custom_member_tier:1');
        expect(connector.requests('batch')).toHaveLength(0);
        expect(connector.Captured).toHaveLength(watermark ? 2 : 1); // incremental adds the archived listing
    });

    it.each([['full load', null], ['incremental', WATERMARK]])('%s: a record deleted between the two requests is left out with a warning, not half-written', async (_label, watermark) => {
        const connector = new WideHubSpot();
        connector.PageSize = 3;
        connector.Live = ids(1, 6);
        connector.Vanished = new Set(['3', '4']);
        const { records, warnings } = await readAll(connector, watermark);
        expect(records.map(r => r.ExternalID)).toEqual(['1', '2', '5', '6']); // the scan moved past both
        expectComplete(records);
        expect(warnings).toEqual(['RECORDS_DELETED_DURING_READ', 'RECORDS_DELETED_DURING_READ']);
    });

    it.each([['full load', null], ['incremental', WATERMARK]])('%s: a record missing without explanation is an error, not a silent loss', async (_label, watermark) => {
        const connector = new WideHubSpot();
        connector.Live = ids(1, 3);
        connector.Vanished.add('2');
        connector.ReportsNotFound = false;
        await expect(readAll(connector, watermark)).rejects.toThrow(/did not return 1 requested record\(s\) \(2\)/);
    });

    /** One wide full load of three records whose batch reads are changed by `alter`. */
    async function readAltered(alter: (body: Record<string, unknown>) => Record<string, unknown>, status = 200, vanished: string[] = []) {
        const connector = new WideHubSpot();
        connector.Live = ids(1, 3);
        connector.Vanished = new Set(vanished);
        const target = connector as unknown as { BatchRead: (body: BatchReadBody, archived: boolean) => RESTResponse };
        const original = target.BatchRead.bind(connector);
        vi.spyOn(target, 'BatchRead').mockImplementation((body, archived) =>
            ({ Status: status, Body: alter(original(body, archived).Body as Record<string, unknown>), Headers: {} }));
        return readAll(connector, null);
    }
    const validation = { status: 'error', category: 'VALIDATION_ERROR', message: 'Property values were not available' };
    const notFound = (...missing: string[]) => ({ status: 'error', category: 'OBJECT_NOT_FOUND', message: 'gone', context: { ids: missing } });
    const firstResult = (body: Record<string, unknown>, change: Record<string, unknown>) =>
        ({ ...body, results: (body.results as Record<string, unknown>[]).map((r, i) => (i === 0 ? { ...r, ...change } : r)) });

    it.each(['CANCELED', 'PENDING', 'PROCESSING', undefined])('a batch read with status %s is an error although HTTP says 200', async status => {
        await expect(readAltered(body => ({ ...body, status }))).rejects.toThrow(/status .* instead of "COMPLETE"/);
    });

    it.each([
        ['a validation error', { numErrors: 1, errors: [validation] }, /reported an error: .*VALIDATION_ERROR/],
        ['a validation error beside a not-found one', { numErrors: 2, errors: [notFound('9'), validation] }, /reported an error/],
        ['a not-found error that names no id', { numErrors: 1, errors: [{ ...notFound(), context: {} }] }, /reported an error/],
        ['a not-found error about a record nobody asked for', { numErrors: 1, errors: [notFound('999')] }, /reported an error/],
        ['a not-found error about a record it also returned', { numErrors: 1, errors: [notFound('2')] }, /returned record 2 and also reported it as not found/],
        ['an error count without errors', { numErrors: 1 }, /reported 1 error\(s\) but described only 0/],
        ['errors that are not a list', { errors: { message: 'x' } }, /unknown form/],
    ])('a 207 batch read with every id present and %s is an error', async (_label, extra, message) => {
        await expect(readAltered(body => ({ ...body, ...extra }), 207)).rejects.toThrow(message);
    });

    it.each([
        ['no properties', { properties: undefined }],
        ['null properties', { properties: null }],
        ['a list for properties', { properties: ['x'] }],
        ['an empty id', { id: '' }],
        ['no id', { id: undefined }],
    ])('a batch result with %s is an error, not a record with cleared fields', async (_label, change) => {
        await expect(readAltered(body => firstResult(body, change))).rejects.toThrow(/without an id or properties/);
    });

    it('a not-found report covers several ids whether numErrors counts entries or ids', async () => {
        for (const numErrors of [1, 2]) {
            const { records } = await readAltered(body => ('errors' in body ? { ...body, numErrors } : body), 207, ['1', '3']);
            expect(records.map(r => r.ExternalID)).toEqual(['2']);
        }
    });

    it('a failed batch read is an error, not a page of partial records', async () => {
        const connector = new WideHubSpot();
        connector.Live = ids(1, 3);
        vi.spyOn(connector as unknown as { BatchRead: () => RESTResponse }, 'BatchRead').mockReturnValue({ Status: 502, Body: { message: 'bad gateway' }, Headers: {} });
        await expect(readAll(connector, WATERMARK)).rejects.toThrow(/HTTP 502/);
    });
});

describe('HubSpotConnector fills a mapping spelled in another case than HubSpot (#425)', () => {
    const WATERMARK = '2026-01-01T00:00:00.000Z';
    const wide = Array.from({ length: 180 }, (_, i) => `custom_member_property_${i}`);
    const ARCHIVED = JSON.stringify({ Phase: 'archived' });

    async function readOne(watermark: string | null, cursor: string | undefined, requested: string[]) {
        const connector = new WideHubSpot();
        connector.Live = [1];
        connector.Archived = [1];
        vi.spyOn(RunView.prototype, 'RunView').mockResolvedValue(
            { Success: true, Results: [{ DeleteBehavior: 'SoftDelete' }] } as unknown as Awaited<ReturnType<RunView['RunView']>>
        );
        const ctx = { ...propsCtx('contacts', watermark, requested), CurrentCursor: cursor } as FetchContext;
        const batch = await (watermark ? connector.runIncremental(ctx) : connector.runFullLoad(ctx));
        vi.restoreAllMocks();
        return batch.Records[0];
    }

    /** Runs a record through the engine's own mapping step, with a transform that turns a missing value into null. */
    function mapped(record: FetchBatchResult['Records'][number], sourceField: string) {
        const fieldMap = {
            SourceFieldName: sourceField, DestinationFieldName: 'Tier', Status: 'Active',
            TransformPipeline: JSON.stringify([{ Type: 'coerce', Config: { TargetType: 'string' } }]),
        } as unknown as Parameters<FieldMappingEngine['Apply']>[1][number];
        return new FieldMappingEngine().Apply([record], [fieldMap], 'Contacts')[0].MappedFields;
    }

    it.each([
        ['full load', null, undefined, []],
        ['full load, wide', null, undefined, wide],
        ['incremental search', WATERMARK, undefined, []],
        ['incremental search, wide', WATERMARK, undefined, wide],
        ['archived listing', WATERMARK, ARCHIVED, []],
        ['archived listing, wide', WATERMARK, ARCHIVED, wide],
    ])('%s: the destination gets the value and HubSpot\'s own key stays', async (_label, watermark, cursor, others) => {
        const record = await readOne(watermark, cursor, [' Custom_Tier ', ...others]);
        expect(record.Fields).toMatchObject({ Custom_Tier: 'custom_tier:1', custom_tier: 'custom_tier:1' });
        expect(record.ExternalID).toBe('1');
        expect(mapped(record, 'Custom_Tier')).toEqual({ Tier: 'custom_tier:1' });
    });

    it('adds nothing for a name HubSpot returned as asked, did not return, or returned in several spellings', () => {
        const alias = (fields: Record<string, unknown>, names: string[]) =>
            (new HubSpotConnector() as unknown as { AliasRequestedFields(f: Record<string, unknown>, n: string[]): Record<string, unknown> }).AliasRequestedFields(fields, names);
        expect(alias({ tier: 'a' }, ['tier', 'other', ''])).toEqual({ tier: 'a' });
        expect(alias({ tier: 'a', Tier: 'b' }, ['TIER'])).toEqual({ tier: 'a', Tier: 'b' });
    });
});

describe('HubSpotConnector GetRecord on an instance that never pulled', () => {
    const wide = Array.from({ length: 180 }, (_, i) => `custom_member_property_${i}`);
    const ci = { ID: 'ci-1', IntegrationID: 'int-hubspot' };

    /** The fields schema sync saved for contacts, or null when it never saved the object. */
    let saved: string[] | null = null;
    beforeEach(() => { saved = null; });

    /** Answers a get-one with the properties the URL asks for, and a batch read like {@link WideHubSpot}. */
    class OneRecordHubSpot extends WideHubSpot {
        public Values: Record<string, string> = {};
        protected override GetCachedObject(integrationID: string, objectName: string): MJIntegrationObjectEntity {
            if (!saved || integrationID !== ci.IntegrationID || objectName !== 'contacts') throw new Error('IntegrationObject not found');
            return { ID: 'io-contacts' } as unknown as MJIntegrationObjectEntity;
        }
        protected override GetCachedFields(objectID: string): MJIntegrationObjectFieldEntity[] {
            return (objectID === 'io-contacts' ? saved ?? [] : []).map(Name => ({ Name })) as unknown as MJIntegrationObjectFieldEntity[];
        }
        protected override async MakeHTTPRequest(auth: RESTAuthContext, url: string, method: string, headers: Record<string, string>, body?: unknown): Promise<RESTResponse> {
            if (!new URL(url).pathname.endsWith('/contacts/1')) return super.MakeHTTPRequest(auth, url, method, headers, body);
            this.Captured.push({ url, method, body });
            const properties = Object.fromEntries(urlProperties(url).map(p => [p, this.Values[p] ?? `${p}:1`]));
            return { Status: 200, Body: { id: '1', properties, updatedAt: '2026-02-01T00:00:00.000Z', archived: false }, Headers: {} };
        }
    }
    function connect(values: Record<string, string> = {}): OneRecordHubSpot {
        const connector = new OneRecordHubSpot();
        connector.Live = [1];
        connector.Values = values;
        return connector;
    }
    const get = (connector: OneRecordHubSpot) =>
        connector.GetRecord({ CompanyIntegration: ci, ContextUser: {}, ObjectName: 'contacts', ExternalID: '1' } as unknown as Parameters<HubSpotConnector['GetRecord']>[0]);

    it('asks for the saved custom properties beside the default ones, and no envelope field', async () => {
        saved = ['email', 'Member_Tier', 'createdAt', 'archived'];
        const connector = connect();
        const record = await get(connector);
        const asked = urlProperties(connector.Captured[0].url);
        expect(connector.Captured).toHaveLength(1);
        expect(asked).toEqual(expect.arrayContaining(['email', 'firstname', 'member_tier']));
        for (const name of ['createdat', 'archived']) expect(asked.map(p => p.toLowerCase())).not.toContain(name);
        expect(record?.Fields).toMatchObject({ email: 'email:1', member_tier: 'member_tier:1', Member_Tier: 'member_tier:1' });
        expect(record?.ModifiedAt).toEqual(new Date('2026-02-01T00:00:00.000Z'));
    });

    it('asks for the default properties when the object is not saved', async () => {
        const connector = connect();
        await get(connector);
        expect(urlProperties(connector.Captured[0].url)).toContain('email');
    });

    it('reads properties that do not fit in the URL by id, and returns null when the record is deleted meanwhile', async () => {
        saved = wide;
        const connector = connect();
        const record = await get(connector);
        for (const { url } of connector.Captured) expect(url.length).toBeLessThanOrEqual(2_000);
        expect(connector.requests('batch').length).toBeGreaterThan(0);
        for (const name of ['email', ...wide]) expect(record?.Fields[name]).toBe(`${name}:1`);

        const deleted = connect();
        deleted.Vanished.add('1');
        expect(await get(deleted)).toBeNull();
    });

    it('lets the engine push our edit of a custom property, and lets SourceWins keep one HubSpot changed', async () => {
        saved = ['email', 'member_tier'];
        const engine = Object.assign(Object.create(IntegrationEngine.prototype) as object, { rateLimit: async () => undefined }) as unknown as {
            computePushCombine(...args: unknown[]): Promise<{ attributes: Record<string, unknown> }>;
        };
        const push = async (inHubSpot: string) => {
            const ours = { Tier: 'Silver', Email: 'a@example.com' };
            const change = { RecordID: 'r1', Fields: { ...ours, __mj_integration_LastSyncedSnapshot: JSON.stringify({ ...ours, Tier: 'Gold' }) } };
            const maps = [{ SourceFieldName: 'member_tier', DestinationFieldName: 'Tier' }, { SourceFieldName: 'email', DestinationFieldName: 'Email' }];
            return (await engine.computePushCombine(change, { connector: connect({ member_tier: inHubSpot, email: ours.Email }), companyIntegration: ci },
                { ExternalObjectName: 'contacts', ConflictResolution: 'SourceWins' }, maps, ours, '1', {}, undefined)).attributes;
        };
        expect(await push('Gold')).toEqual({ member_tier: 'Silver' });
        expect(await push('Platinum')).toEqual({});
    });
});
