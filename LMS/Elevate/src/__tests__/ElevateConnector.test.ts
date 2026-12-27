import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import type {
    RESTAuthContext,
    RESTResponse,
    PaginationType,
    FetchContext,
    CreateRecordContext,
    UpdateRecordContext,
    DeleteRecordContext,
} from '@memberjunction/integration-engine';
import type {
    MJCompanyIntegrationEntity,
    MJIntegrationObjectEntity,
    MJIntegrationObjectFieldEntity,
} from '@memberjunction/core-entities';
import { FieldMappingEngine } from '@memberjunction/integration-engine';
import { ElevateConnector, ElevateAPIError } from '../ElevateConnector.js';

// ─── Fixtures ─────────────────────────────────────────────────────────────────
//
// PROVENANCE: spec-derived (see packages/Integration/connectors-registry/elevate/fixtures/PROVENANCE.json).
// The RealityProbe for this build was verdicts-only against the vendor's published demo host and copied
// NO response content, so there are no captured pages to descend from: every VALUE here is synthetic and
// every SHAPE traces to the derived spec, the vendor's worked examples, or a probe verdict (envelope key
// names, the `Field <name> doesn't exist` message, the yearly window partition). No PII, no tenant data,
// no credential bytes, no network, no mutation.

/** The Report API envelope, exactly as the probe recorded its key names. */
function envelope(items: Record<string, unknown>[], labels: Record<string, string>, count?: number): unknown {
    return { response: { labels, items, count: count ?? items.length } };
}

const productLabels = { id: 'Product ID', title: 'Title', remote_accounting_code: 'Accounting Code' };
const registrationLabels = {
    transaction_at: 'Transaction Date',
    modified_at: 'Modified Date',
    'product.title': 'Product Title',
    'user.member_id': 'Member ID',
    'payment.card_partial': 'Card (last 4)',
};
const earnedCreditLabels = {
    earning_method: 'Earning Method',
    updated_at: 'Updated Date',
    credit_type_label: 'Credit Type',
};

const productRows = [
    { id: 101, title: 'Introduction to Compliance', remote_accounting_code: 'GL-4100' },
    { id: 102, title: 'Retired Legacy Course', remote_accounting_code: 'GL-4200' },
];

const registrationRows = [
    {
        transaction_at: '2025-03-04T10:00:00',
        modified_at: '2025-03-05T09:00:00',
        product: { title: 'Introduction to Compliance', remote_accounting_code: 'GL-4100' },
        user: { member_id: 'M-0001', email: 'example+1@example.org' },
        payment: { card_partial: '1111' },
        // A per-tenant column the declared floor never carried — it MUST survive into ExternalRecord.Fields.
        site_custom_cohort: 'cohort-a',
    },
];

const userRows = [
    { member_id: 'M-0001', firstname: '<scrubbed-given-1>', lastname: '<scrubbed-family-1>', email: 'example+1@example.org' },
    { member_id: null, firstname: '<scrubbed-given-4>', lastname: '<scrubbed-family-4>', email: 'example+4@example.org' },
];

// ─── Test doubles ─────────────────────────────────────────────────────────────

interface CapturedRequest {
    url: string;
    method: string;
    headers: Record<string, string>;
    body: Record<string, unknown> | undefined;
}

interface CannedResponse {
    match?: (req: { url: string; method: string; body: Record<string, unknown> | undefined }) => boolean;
    response: RESTResponse;
}

function makeIO(over: Partial<MJIntegrationObjectEntity> & { ID: string; Name: string }): MJIntegrationObjectEntity {
    return {
        DisplayName: over.Name,
        Description: 'fixture',
        APIPath: '/api/reports',
        ResponseDataKey: 'response.items',
        DefaultPageSize: 0,
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsWrite: false,
        SupportsCreate: false,
        SupportsUpdate: false,
        SupportsDelete: false,
        SupportsIncrementalSync: false,
        IncrementalWatermarkField: null,
        StableOrderingKey: null,
        ContentHashApplicable: true,
        SyncStrategy: 'FullPullHashDiff',
        Configuration: null,
        DefaultQueryParams: null,
        Status: 'Active',
        Sequence: 0,
        CreateAPIPath: null, CreateMethod: null, CreateBodyShape: null, CreateBodyKey: null, CreateIDLocation: null,
        UpdateAPIPath: null, UpdateMethod: null, UpdateBodyShape: null, UpdateBodyKey: null, UpdateIDLocation: null,
        DeleteAPIPath: null, DeleteMethod: null, DeleteIDLocation: null,
        ...over,
    } as unknown as MJIntegrationObjectEntity;
}

function makeIOF(over: Partial<MJIntegrationObjectFieldEntity> & { Name: string }): MJIntegrationObjectFieldEntity {
    return {
        ID: `iof-${over.Name}`,
        DisplayName: over.Name,
        Type: 'String',
        Length: null, Precision: null, Scale: null, DefaultValue: null,
        IsPrimaryKey: false, IsRequired: false, IsReadOnly: false, IsUniqueKey: false,
        AllowsNull: true, Sequence: 0, Status: 'Active', Configuration: null,
        RelatedIntegrationObjectID: null, RelatedIntegrationObject: null, RelatedIntegrationObjectFieldName: null,
        ...over,
    } as unknown as MJIntegrationObjectFieldEntity;
}

/** IOF Configuration exactly as the metadata carries it: MJ column name + dot-path wire selector + landing path. */
function projectedIOF(name: string, wireSelector: string, sequence: number): MJIntegrationObjectFieldEntity {
    return makeIOF({
        Name: name,
        Sequence: sequence,
        Configuration: JSON.stringify({ wireSelector, responsePath: wireSelector.split('.') }),
    });
}

const productIO = makeIO({
    ID: 'io-product', Name: 'Product',
    StableOrderingKey: 'id',
    Configuration: JSON.stringify({
        resourceWireValue: 'product',
        readContract: { door: '/api/reports', method: 'POST', bodySelector: 'resource', responseCountKey: 'response.count', responseLabelsKey: 'response.labels' },
        accessPaths: [{ door: '/api/reports', method: 'POST', body: { resource: 'product' }, nesting: [], depth: 0 }],
    }),
});
const productIOFs = [
    makeIOF({ Name: 'id', Type: 'Integer', IsPrimaryKey: true, IsUniqueKey: true, IsReadOnly: true, Sequence: 0, Configuration: JSON.stringify({ wireSelector: 'id', responsePath: ['id'] }) }),
    makeIOF({ Name: 'remote_accounting_code', Sequence: 1, Configuration: JSON.stringify({ wireSelector: 'remote_accounting_code', responsePath: ['remote_accounting_code'] }) }),
    makeIOF({ Name: 'title', Sequence: 2, Configuration: JSON.stringify({ wireSelector: 'title', responsePath: ['title'] }) }),
];

const registrationIO = makeIO({
    ID: 'io-registration', Name: 'ProductRegistration',
    SupportsIncrementalSync: true,
    IncrementalWatermarkField: 'modified_at',
    SyncStrategy: 'WatermarkIncremental',
    SupportsWrite: true, SupportsCreate: true, SupportsDelete: true,
    CreateAPIPath: '/api/registrations', CreateMethod: 'POST', CreateBodyShape: 'flat', CreateIDLocation: 'body.registration_id',
    DeleteAPIPath: '/registrations/cancel', DeleteMethod: 'POST', DeleteIDLocation: 'body.registration_id',
    Configuration: JSON.stringify({
        resourceWireValue: 'productRegistration',
        readContract: { door: '/api/reports', method: 'POST', bodySelector: 'resource', responseCountKey: 'response.count', responseLabelsKey: 'response.labels' },
    }),
});
const registrationIOFs = [
    makeIOF({ Name: 'transaction_at', Type: 'Datetime', Sequence: 0, Configuration: JSON.stringify({ wireSelector: 'transaction_at', responsePath: ['transaction_at'] }) }),
    makeIOF({ Name: 'modified_at', Type: 'Datetime', IsReadOnly: true, Sequence: 1, Configuration: JSON.stringify({ wireSelector: 'modified_at', responsePath: ['modified_at'] }) }),
    projectedIOF('product_title', 'product.title', 2),
    projectedIOF('user_member_id', 'user.member_id', 3),
    projectedIOF('payment_card_partial', 'payment.card_partial', 4),
    // The record key AND write-only, at the same time — mirrors the shipped metadata verbatim.
    // IsPrimaryKey: the cancel API addresses exactly one registration by this value, so it IS the
    // record key. surface/excludeFromReadFieldSelector: the probe proved the READ door has no such
    // column (`Field registration_id doesn't exist`), and the allow-list is all-or-nothing, so asking
    // for it would fail the WHOLE query. Type is String, not Integer, because this column carries the
    // record's external identity from either provenance — the vendor's integer on create, and the
    // connector's minted content-hash identity on read (an INT column cannot hold a sha256).
    makeIOF({
        Name: 'registration_id', Type: 'String', IsPrimaryKey: true, IsReadOnly: true, Sequence: 5,
        Configuration: JSON.stringify({ surface: 'write-only', excludeFromReadFieldSelector: true }),
    }),
    makeIOF({
        Name: 'remote_user_id', Sequence: 6,
        Configuration: JSON.stringify({ surface: 'write-only', wireSelector: 'remote_user_id' }),
    }),
];

const userIO = makeIO({
    ID: 'io-user', Name: 'User',
    Configuration: JSON.stringify({ resourceWireValue: 'user' }),
});
const userIOFs = [
    makeIOF({ Name: 'member_id', Sequence: 0, Configuration: JSON.stringify({ wireSelector: 'member_id', responsePath: ['member_id'] }) }),
    makeIOF({ Name: 'firstname', Sequence: 1, Configuration: JSON.stringify({ wireSelector: 'firstname', responsePath: ['firstname'] }) }),
    makeIOF({ Name: 'lastname', Sequence: 2, Configuration: JSON.stringify({ wireSelector: 'lastname', responsePath: ['lastname'] }) }),
    makeIOF({ Name: 'email', Sequence: 3, Configuration: JSON.stringify({ wireSelector: 'email', responsePath: ['email'] }) }),
];

const earnedCreditIO = makeIO({
    ID: 'io-earnedcredit', Name: 'EarnedCredit',
    Configuration: JSON.stringify({ resourceWireValue: 'earnedCredit' }),
});
const earnedCreditIOFs = [
    makeIOF({ Name: 'earning_method', Sequence: 0, Configuration: JSON.stringify({ wireSelector: 'earning_method', responsePath: ['earning_method'] }) }),
    makeIOF({ Name: 'updated_at', Type: 'Datetime', Sequence: 1, Configuration: JSON.stringify({ wireSelector: 'updated_at', responsePath: ['updated_at'] }) }),
];

/** No `resourceWireValue` anywhere — the connector must refuse rather than guess a wire value. */
const unroutableIO = makeIO({ ID: 'io-unroutable', Name: 'Unroutable', Configuration: null });

/**
 * The canonical Mocked<Connector> pattern: overrides ONLY the transport boundary (`rawRequest`) and the
 * engine-cache seams. Every Elevate behaviour under test — envelope construction, the field allow-list,
 * date-window chunking, watermark math, identity, error classification, write routing — is the REAL
 * connector code. Nothing hits a live endpoint and nothing mutates.
 */
class MockedElevateConnector extends ElevateConnector {
    public Captured: CapturedRequest[] = [];
    public Canned: CannedResponse[] = [];
    public IOFixtures = new Map<string, MJIntegrationObjectEntity>();
    public IOFFixtures = new Map<string, MJIntegrationObjectFieldEntity[]>();

    protected override async rawRequest(
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown,
    ): Promise<RESTResponse> {
        const parsedBody = body as Record<string, unknown> | undefined;
        this.Captured.push({ url, method, headers, body: parsedBody });
        const idx = this.Canned.findIndex(c => !c.match || c.match({ url, method, body: parsedBody }));
        if (idx < 0) throw new Error(`MockedElevateConnector: no canned response for ${method} ${url}`);
        const [canned] = this.Canned.splice(idx, 1);
        return canned.response;
    }

    protected override GetCachedObject(_integrationID: string, objectName: string): MJIntegrationObjectEntity {
        const io = this.IOFixtures.get(objectName);
        if (!io) throw new Error(`IntegrationObject not found: "${objectName}"`);
        return io;
    }
    protected override GetCachedFields(objectID: string): MJIntegrationObjectFieldEntity[] {
        return this.IOFFixtures.get(objectID) ?? [];
    }
    protected override getCachedObjects(_integrationID: string): MJIntegrationObjectEntity[] {
        return [...this.IOFixtures.values()];
    }
    protected override tryGetIntegrationID(): string | null {
        return 'int-elevate';
    }

    // ── Public seams for direct unit assertions ──
    public PublicNormalize(body: unknown, key: string | null): Record<string, unknown>[] {
        return this.NormalizeResponse(body, key);
    }
    public PublicBuildHeaders(auth: RESTAuthContext): Record<string, string> {
        return this.BuildHeaders(auth);
    }
    public PublicAuthenticate(ci: MJCompanyIntegrationEntity): Promise<RESTAuthContext> {
        return this.Authenticate(ci, contextUser);
    }
    public PublicGetBaseURL(ci: MJCompanyIntegrationEntity, auth: RESTAuthContext): string {
        return this.GetBaseURL(ci, auth);
    }
    public PublicExtractPagination(body: unknown, type: PaginationType): { HasMore: boolean } {
        return this.ExtractPaginationInfo(body, type, 1, 0, 50);
    }
    /** The last request body the connector actually put on the wire. */
    public LastBody(): Record<string, unknown> {
        return this.Captured[this.Captured.length - 1].body as Record<string, unknown>;
    }
    /** Every `fields` allow-list the connector sent, in order. */
    public SelectorsSent(): string[][] {
        return this.Captured
            .filter(c => c.body != null && typeof c.body.fields === 'object')
            .map(c => Object.keys(c.body!.fields as Record<string, boolean>));
    }
}

const contextUser = { ID: 'test', Email: 'test@example.com', Name: 'test' } as unknown as Parameters<ElevateConnector['TestConnection']>[1];
const FIXTURE_KEY = 'fixture-placeholder-not-a-real-credential';

/** Reads a captured window filter back to [fromDay, toDay] from the vendor's operator form. */
function windowDays(r: CapturedRequest, field: string): [string, string] {
    const f = (r.body as { filters: Record<string, Record<string, string>> }).filters[field];
    return [f['>='].slice(0, 10), f['<='].slice(0, 10)];
}

function makeCI(configuration: Record<string, unknown>): MJCompanyIntegrationEntity {
    return {
        ID: 'ci-elevate',
        IntegrationID: 'int-elevate',
        Name: 'elevate',
        CredentialID: null,
        Configuration: JSON.stringify(configuration),
    } as unknown as MJCompanyIntegrationEntity;
}

const baseConfig = { siteUrl: 'https://learn.example.org', apiKey: FIXTURE_KEY };

function ok(body: unknown, headers: Record<string, string> = {}): RESTResponse {
    return { Status: 200, Body: body, Headers: headers };
}

function makeConnector(objects: Array<[MJIntegrationObjectEntity, MJIntegrationObjectFieldEntity[]]>): MockedElevateConnector {
    const c = new MockedElevateConnector();
    for (const [io, iofs] of objects) {
        c.IOFixtures.set(io.Name, io);
        c.IOFFixtures.set(io.ID, iofs);
    }
    return c;
}

function fetchCtx(ci: MJCompanyIntegrationEntity, objectName: string, over: Partial<FetchContext> = {}): FetchContext {
    return {
        CompanyIntegration: ci,
        ObjectName: objectName,
        WatermarkValue: null,
        BatchSize: 100,
        ContextUser: contextUser,
        ...over,
    } as FetchContext;
}

// ─── Tests ────────────────────────────────────────────────────────────────────

describe('ElevateConnector — identity and declared capabilities', () => {
    it('returns the verbatim MJ: Integrations.Name from the IntegrationName getter', () => {
        expect(new ElevateConnector().IntegrationName).toBe('elevate');
    });

    it('declares create and delete but NOT update — no update endpoint exists for any resource', () => {
        const c = new ElevateConnector();
        expect(c.SupportsCreate).toBe(true);
        expect(c.SupportsDelete).toBe(true);
        expect(c.SupportsUpdate).toBe(false);
    });

    it('never claims authoritative discovery — absence proves nothing without a describe endpoint', () => {
        expect(new ElevateConnector().DiscoveryIsAuthoritative).toBe(false);
    });

    it('publishes a conservative rate policy and single concurrency (limit exists, numbers do not)', () => {
        const c = new ElevateConnector();
        expect(c.RateLimitPolicy?.TokensPerSec).toBeGreaterThan(0);
        expect(c.RateLimitPolicy?.TokensPerSec).toBeLessThan(0.3);
        expect(c.MaxConcurrencyHint).toBe(1);
    });

    it('reads StableOrderingKey from metadata only — withdrawn keys stay null', () => {
        const c = makeConnector([[productIO, productIOFs], [userIO, userIOFs]]);
        expect(c.StableOrderingKey('Product')).toBe('id');
        expect(c.StableOrderingKey('User')).toBeNull();
    });
});

describe('ElevateConnector — the POST envelope read path', () => {
    let connector: MockedElevateConnector;
    let ci: MJCompanyIntegrationEntity;

    beforeEach(() => {
        connector = makeConnector([[productIO, productIOFs]]);
        ci = makeCI(baseConfig);
    });

    it('POSTs the { api_key, format, resource, fields } envelope to the ONE door, not a GET list', async () => {
        connector.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        await connector.FetchChanges(fetchCtx(ci, 'Product'));

        const req = connector.Captured[0];
        expect(req.method).toBe('POST');
        expect(req.url).toBe('https://learn.example.org/api/reports');
        expect(req.body).toMatchObject({ api_key: FIXTURE_KEY, format: 'json', resource: 'product' });
        expect(Object.keys(req.body!.fields as Record<string, boolean>).sort())
            .toEqual(['id', 'remote_accounting_code', 'title']);
        expect(Object.values(req.body!.fields as Record<string, boolean>).every(v => v === true)).toBe(true);
    });

    it('reads a whole-report answer of any size (#543)', async () => {
        // One report query is unpaged, so its size is the client's data size. Spreading it into push()
        // passes every row as an argument, which overflows the stack past roughly 100,000 rows.
        const rows = Array.from({ length: 200_000 }, (_, i) => ({ ...productRows[0], id: String(i + 1) }));
        connector.Canned.push({ response: ok(envelope(rows, productLabels)) });
        const batch = await connector.FetchChanges(fetchCtx(ci, 'Product'));
        expect(batch.Records).toHaveLength(200_000);
    });

    it('routes the resource wire value FROM METADATA and refuses to guess when it is absent', async () => {
        const c = makeConnector([[unroutableIO, []]]);
        await expect(c.FetchChanges(fetchCtx(ci, 'Unroutable')))
            .rejects.toThrow(/Configuration\.resourceWireValue/);
        expect(c.Captured).toHaveLength(0);
    });

    // A RUNTIME-DISCOVERED object has no declared Configuration at all — DiscoverObjects learns it
    // from this site's /api/reports page and can only report its name. Before the catalog became a
    // wire-value source, every such object was born unqueryable: FetchChanges threw, no fields were
    // ever learned, and it appeared in the table picker as "No fields found for this table" with no
    // way to ever sync it. That was all 18 discovered objects on a live tenant while the 5 declared
    // ones worked, which is what made it look like discovery had failed.
    describe('the catalog as a wire-value source', () => {
        const catalogIO = makeIO({ ID: 'io-quizaccess', Name: 'quizAccess', Configuration: null });
        const catalogIOFs = [
            makeIOF({ Name: 'id', Sequence: 0, IsPrimaryKey: true, Configuration: JSON.stringify({ wireSelector: 'id', responsePath: ['id'] }) }),
        ];
        const seedCatalog = (c: MockedElevateConnector, names: string[]): void => {
            (c as unknown as { catalogPage: Map<string, Array<{ Name: string; Fields: []; Relations: [] }>> })
                .catalogPage.set(ci.ID, names.map(n => ({ Name: n, Fields: [], Relations: [] })));
        };

        it('queries a discovered object using the resource name the site itself published', async () => {
            const c = makeConnector([[catalogIO, catalogIOFs]]);
            seedCatalog(c, ['quizAccess', 'surveyResult']);
            c.Canned.push({ response: ok(envelope([], { id: 'ID' })) });

            await c.FetchChanges(fetchCtx(ci, 'quizAccess'));

            expect(c.Captured).toHaveLength(1);
            expect((c.Captured[0].body as { resource?: string }).resource).toBe('quizAccess');
        });

        // The connector instance is new per run, and nothing had loaded this site's page before
        // FetchChanges resolved the route — the load happened later, inside RequestableSelectorsFor. So
        // whichever discovered objects a run started first found the page cache empty and failed with
        // "declares no Configuration.resourceWireValue" (6 objects per run on a live tenant, 2026-10-13).
        it('loads the catalog page BEFORE resolving a discovered object\'s route on the first fetch of a run', async () => {
            const c = makeConnector([[catalogIO, catalogIOFs]]);
            let pageLoads = 0;
            (c as unknown as { LoadCatalogPage: () => Promise<unknown> }).LoadCatalogPage = async () => {
                pageLoads++;
                seedCatalog(c, ['quizAccess']);
                return [{ Name: 'quizAccess', Fields: [], Relations: [] }];
            };
            c.Canned.push({ response: ok(envelope([], { id: 'ID' })) });

            await c.FetchChanges(fetchCtx(ci, 'quizAccess'));

            expect(pageLoads).toBeGreaterThanOrEqual(1);
            expect(c.Captured).toHaveLength(1);
            expect((c.Captured[0].body as { resource?: string }).resource).toBe('quizAccess');
        });

        it('sends the catalog\'s EXACT spelling, not the object\'s casing', async () => {
            // The wire value is what the site said. Matching is case-insensitive so a differently-
            // cased IntegrationObject still routes, but the string sent is the catalog's.
            const c = makeConnector([[makeIO({ ID: 'io-qa2', Name: 'QuizAccess', Configuration: null }), catalogIOFs]]);
            seedCatalog(c, ['quizAccess']);
            c.Canned.push({ response: ok(envelope([], { id: 'ID' })) });

            await c.FetchChanges(fetchCtx(ci, 'QuizAccess'));

            expect((c.Captured[0].body as { resource?: string }).resource).toBe('quizAccess');
        });

        it('still refuses an object the catalog does not list', async () => {
            // The refusal exists because the vendor's prose spells the accounting resource
            // "accountCode" and that is rejected with HTTP 500 — only "accountingCode" works. A name
            // absent from the catalog is exactly that kind of unproven guess and must stay refused.
            const c = makeConnector([[unroutableIO, []]]);
            seedCatalog(c, ['quizAccess']);
            await expect(c.FetchChanges(fetchCtx(ci, 'Unroutable')))
                .rejects.toThrow(/Configuration\.resourceWireValue/);
            expect(c.Captured).toHaveLength(0);
        });

        it('refuses when no catalog has been read for this connection', async () => {
            const c = makeConnector([[catalogIO, catalogIOFs]]);
            await expect(c.FetchChanges(fetchCtx(ci, 'quizAccess')))
                .rejects.toThrow(/Configuration\.resourceWireValue/);
        });

        it('never lets the catalog override a declared wire value', async () => {
            // Declared stays authoritative: the catalog is the THIRD source, consulted only when the
            // declaration is silent.
            const c = makeConnector([[productIO, productIOFs]]);
            seedCatalog(c, ['somethingElse', 'Product']);
            c.Canned.push({ response: ok(envelope([], { id: 'ID' })) });

            await c.FetchChanges(fetchCtx(ci, 'Product'));

            expect((c.Captured[0].body as { resource?: string }).resource).toBe('product');
        });
    });

    it('falls back to the depth-0 access path body selector — still metadata, never a literal in code', async () => {
        const io = makeIO({
            ID: 'io-ac', Name: 'AccountingCode',
            Configuration: JSON.stringify({
                accessPaths: [{ door: '/api/reports', method: 'POST', body: { resource: 'accountingCode' }, nesting: [], depth: 0 }],
            }),
        });
        const c = makeConnector([[io, [makeIOF({ Name: 'id', Type: 'Integer' })]]]);
        c.Canned.push({ response: ok(envelope([{ id: 4100 }], { id: 'Accounting Code ID' })) });
        await c.FetchChanges(fetchCtx(ci, 'AccountingCode'));
        expect(c.LastBody().resource).toBe('accountingCode');
    });

    it('asks for DOT-PATH wire selectors, not the flattened MJ column names', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        await c.FetchChanges(fetchCtx(c1(ci), 'ProductRegistration'));
        const selectors = Object.keys(c.LastBody().fields as Record<string, boolean>);
        expect(selectors).toContain('product.title');
        expect(selectors).toContain('user.member_id');
        expect(selectors).toContain('payment.card_partial');
        expect(selectors).not.toContain('product_title');
        expect(selectors).not.toContain('payment_card_partial');
    });

    it('EXCLUDES write-only columns from the read allow-list (registration_id would fail the whole query)', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        await c.FetchChanges(fetchCtx(c1(ci), 'ProductRegistration'));
        const selectors = Object.keys(c.LastBody().fields as Record<string, boolean>);
        expect(selectors).not.toContain('registration_id');
        expect(selectors).not.toContain('remote_user_id');
    });

    it('walks the DOTTED ResponseDataKey — response.items, never the first segment only', () => {
        const rows = connector.PublicNormalize(envelope(productRows, productLabels), 'response.items');
        expect(rows).toHaveLength(2);
        expect(connector.PublicNormalize(envelope(productRows, productLabels), 'response')).toEqual([]);
    });

    it('reports no pagination — the probe decided it negative at volume, so none is invented', () => {
        expect(connector.PublicExtractPagination(envelope(productRows, productLabels), 'None').HasMore).toBe(false);
        expect(connector.PublicExtractPagination(envelope(productRows, productLabels), 'Offset').HasMore).toBe(false);
    });
});

/** ProductRegistration reads need the window config off for the un-chunked assertions. */
function c1(ci: MJCompanyIntegrationEntity): MJCompanyIntegrationEntity {
    return ci;
}

describe('ElevateConnector — the field allow-list is discovered, not frozen', () => {
    it('UNIONS runtime-discovered per-tenant columns into the request once the door has PROVEN them', async () => {
        const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
        const ci = makeCI(baseConfig);
        const body = envelope([{ earning_method: 'assessment', updated_at: '2025-04-01T12:00:00', credit_type_label: 'CME' }], earnedCreditLabels);
        c.Canned.push({ response: ok(body) }, { response: ok(body) }, { response: ok(body) }, { response: ok(body) });

        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        expect(c.SelectorsSent()[0].sort()).toEqual(['earning_method', 'updated_at']);

        // Second pass: the door's own `response.labels` dictionary taught the connector a column the
        // declared floor never carried. It is proven OUT OF BAND first (a probe asking for JUST that
        // column, so a rejection can cost no rows) and only THEN joins the data read — a hardcoded list
        // would never ask for it at all.
        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        expect(c.SelectorsSent()[1]).toEqual(['credit_type_label']);
        expect(c.SelectorsSent()[2].sort()).toEqual(['credit_type_label', 'earning_method', 'updated_at']);

        // Third pass: the proof is remembered for the connection — no second probe, straight to the read.
        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        expect(c.SelectorsSent()).toHaveLength(4);
        expect(c.SelectorsSent()[3].sort()).toEqual(['credit_type_label', 'earning_method', 'updated_at']);
    });

    it('proves a learned column OUT OF BAND: a rejected label never reaches a data read, so no row is lost', async () => {
        const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
        const ci = makeCI(baseConfig);
        const labels = { ...earnedCreditLabels, unsupported_label_field: 'Report-only Column' };
        const good = envelope([{ earning_method: 'assessment', updated_at: '2025-04-01T12:00:00' }], labels);
        c.Canned.push(
            { response: ok(good) },
            // The door rejects the whole query for one unrecognised name — and NAMES the offender. This
            // lands on the VERIFICATION probe, which is exactly the point: the data read is never exposed.
            { response: { Status: 500, Body: { error: { message: "Field unsupported_label_field doesn't exist" } }, Headers: {} } },
            { response: ok(good) },
            { response: ok(good) },
            { response: ok(good) },
        );

        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));                // learns the labels
        const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit')); // proves them, one is refused
        expect(batch.Records).toHaveLength(1);
        expect(c.SelectorsSent()[1]).toContain('unsupported_label_field');   // the probe asked
        expect(c.SelectorsSent()[2]).not.toContain('unsupported_label_field'); // the retried probe did not
        expect(c.SelectorsSent()[2]).toContain('credit_type_label');           // the good sibling survives
        expect(batch.Warnings?.some(w => w.Code === 'FIELD_REJECTED')).toBe(true);

        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        expect(c.SelectorsSent()[4]).not.toContain('unsupported_label_field');

        // THE INVARIANT: no request that actually READ DATA (i.e. carried the declared columns) ever
        // carried the unproven name. A bad label cannot zero this object's sync.
        const dataReads = c.SelectorsSent().filter(sel => sel.includes('earning_method'));
        expect(dataReads.length).toBeGreaterThan(0);
        for (const sel of dataReads) expect(sel).not.toContain('unsupported_label_field');
    });

    // THE LIVE FAILURE. This door answers a bad field name with a bare HTTP 500 and NO vendor
    // message, so `Classification.UnknownField` is null and the targeted repair has nothing to
    // aim at. Before bisection the connector surrendered the whole batch on that first refusal:
    // a real tenant learned 32 columns on one object and 26 on another and verified NONE of them,
    // every run, because the same few unusable names poisoned the same batch each time.
    it('isolates the offender by bisection when the door refuses WITHOUT naming a field', async () => {
        const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
        const ci = makeCI(baseConfig);
        const labels = { ...earnedCreditLabels, good_one: 'Good', bad_one: 'Rollup', good_two: 'Also Good' };
        const good = envelope([{ earning_method: 'assessment', updated_at: '2025-04-01T12:00:00' }], labels);
        const blind500 = { Status: 500, Body: {}, Headers: {} };

        c.Canned.push(
            { response: ok(good) },                                            // learn the labels
            // Any probe carrying `bad_one` fails, unattributed. Everything else succeeds.
            { match: ({ body }) => JSON.stringify((body as Record<string, unknown>)?.fields ?? {}).includes('bad_one'), response: blind500 },
            { match: ({ body }) => JSON.stringify((body as Record<string, unknown>)?.fields ?? {}).includes('bad_one'), response: blind500 },
            { match: ({ body }) => JSON.stringify((body as Record<string, unknown>)?.fields ?? {}).includes('bad_one'), response: blind500 },
            { match: ({ body }) => JSON.stringify((body as Record<string, unknown>)?.fields ?? {}).includes('bad_one'), response: blind500 },
            { response: ok(good) }, { response: ok(good) }, { response: ok(good) },
            { response: ok(good) }, { response: ok(good) }, { response: ok(good) },
        );

        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));

        // The offender was asked for ALONE at some point — that is what isolation means.
        const solo = c.SelectorsSent().filter(sel => sel.length === 1 && sel[0] === 'bad_one');
        expect(solo.length).toBeGreaterThan(0);
        expect(batch.Warnings?.some(w => w.Code === 'FIELD_REJECTED')).toBe(true);

        // And the good siblings were NOT discarded with it — the whole point.
        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        const later = c.SelectorsSent()[c.SelectorsSent().length - 1];
        expect(later).toContain('good_one');
        expect(later).toContain('good_two');
        expect(later).not.toContain('bad_one');
    });

    it('never lets an unproven name reach a data read, even while bisecting', async () => {
        const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
        const ci = makeCI(baseConfig);
        const labels = { ...earnedCreditLabels, bad_one: 'Rollup' };
        const good = envelope([{ earning_method: 'assessment', updated_at: '2025-04-01T12:00:00' }], labels);
        const blind = { match: ({ body }: { body?: Record<string, unknown> }) => JSON.stringify(body?.fields ?? {}).includes('bad_one'), response: { Status: 500, Body: {}, Headers: {} } };
        // The offender fails EVERY time it is asked for, including alone — that is what makes it
        // the offender. Canning a single failure would let the isolation probe succeed and prove
        // the opposite of the thing under test.
        c.Canned.push(
            { response: ok(good) },
            blind, blind, blind, blind,
            { response: ok(good) }, { response: ok(good) }, { response: ok(good) },
        );
        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
        await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));

        // A DATA read is one carrying the declared columns. None may carry an unproven name.
        const dataReads = c.SelectorsSent().filter(sel => sel.includes('earning_method'));
        expect(dataReads.length).toBeGreaterThan(0);
        for (const sel of dataReads) expect(sel).not.toContain('bad_one');
    });

    it('fails FAST when the door names a column the request never sent — it does not replay the same call', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI(baseConfig);
        // An error-in-a-200 naming a field that is NOT in this request's allow-list. Dropping it changes
        // no byte of the envelope, so a repair retry could only replay an identical, already-failed call
        // against a rate-limited door until the repair budget ran out.
        c.Canned.push({ response: ok({ error: { message: "Field never_requested_column doesn't exist" } }) });

        await expect(c.FetchChanges(fetchCtx(ci, 'Product'))).rejects.toThrow(/NOT in this request's `fields` allow-list/);
        expect(c.Captured).toHaveLength(1);
    });

    describe('engine-requested source fields are merged, never used to narrow', () => {
        /** Seeds this site's /api/reports page, the surface that makes an undeclared name requestable. */
        const seedPage = (c: MockedElevateConnector, ci: MJCompanyIntegrationEntity, resource: string, fields: string[]): void => {
            (c as unknown as { catalogPage: Map<string, unknown> }).catalogPage.set(ci.ID, [
                { Name: resource, Fields: fields.map(Name => ({ Name })), Relations: [] },
            ]);
        };
        const allProductColumns = ['id', 'remote_accounting_code', 'title'];

        it('keeps every declared column, so an unmapped key and unmapped columns still arrive', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
            const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product', { RequestedSourceFields: ['title'] }));
            expect(c.SelectorsSent()[0].sort()).toEqual(allProductColumns);
            expect(batch.Records.map(r => r.ExternalID)).toEqual(['101', '102']);
            expect(batch.Records[0].Fields).toHaveProperty('remote_accounting_code', 'GL-4100');
        });

        it('keeps an unmapped watermark column and resolves flattened names to their wire selectors once', async () => {
            const c = makeConnector([[registrationIO, registrationIOFs]]);
            c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
            const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration', {
                RequestedSourceFields: ['product_title', 'PRODUCT.TITLE'],
            }));
            expect(c.SelectorsSent()[0]).toEqual(['transaction_at', 'modified_at', 'product.title', 'user.member_id', 'payment.card_partial']);
            expect(batch.NewWatermarkValue).toBe('2025-03-05T09:00:00');
        });

        it('adds a mapped column the site catalog lists, trimmed and deduped case-insensitively', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            const ci = makeCI(baseConfig);
            seedPage(c, ci, 'product', [...allProductColumns, 'site_custom_tier']);
            c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
            await c.FetchChanges(fetchCtx(ci, 'Product', {
                RequestedSourceFields: [' site_custom_tier ', 'SITE_CUSTOM_TIER', 'TITLE', '', '   '],
            }));
            expect(c.SelectorsSent()[0]).toEqual(['id', 'remote_accounting_code', 'title', 'site_custom_tier']);
        });

        it('leaves out a mapped name nothing has proven requestable, so it cannot fail the read', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
            const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product', { RequestedSourceFields: ['no_such_column'] }));
            expect(c.SelectorsSent()).toHaveLength(1);
            expect(c.SelectorsSent()[0].sort()).toEqual(allProductColumns);
            expect(batch.Records).toHaveLength(2);
        });

        it('leaves out a mapped embedded-only column, which still reaches the record', async () => {
            const embedded = makeIOF({ Name: 'categories_labels_sum5', Sequence: 99, MetadataSource: 'Discovered' });
            const c = makeConnector([[productIO, [...productIOFs, embedded]]]);
            c.Canned.push({ response: ok(envelope(productRows.map(r => ({ ...r, categories_labels_sum5: 7 })), productLabels)) });
            const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product', { RequestedSourceFields: ['categories_labels_sum5'] }));
            expect(c.SelectorsSent()[0].sort()).toEqual(allProductColumns);
            expect(batch.Records[0].Fields).toHaveProperty('categories_labels_sum5', 7);
        });

        it('never requests a mapped WRITE-ONLY column, even when the site catalog lists it', async () => {
            const c = makeConnector([[registrationIO, registrationIOFs]]);
            const ci = makeCI(baseConfig);
            seedPage(c, ci, 'productRegistration', ['transaction_at', 'registration_id']);
            c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
            await c.FetchChanges(fetchCtx(ci, 'ProductRegistration', { RequestedSourceFields: ['registration_id', 'remote_user_id'] }));
            expect(c.SelectorsSent()[0]).not.toContain('registration_id');
            expect(c.SelectorsSent()[0]).not.toContain('remote_user_id');
        });

        it('keeps verified learned columns that are not mapped', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            const ci = makeCI(baseConfig);
            const body = envelope([{ earning_method: 'assessment', updated_at: '2025-04-01T12:00:00', credit_type_label: 'CME' }], earnedCreditLabels);
            c.Canned.push({ response: ok(body) }, { response: ok(body) }, { response: ok(body) });
            const ctx = fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['earning_method'] });
            await c.FetchChanges(ctx); // learns credit_type_label
            await c.FetchChanges(ctx); // proves it, then reads with it
            expect(c.SelectorsSent()[2].sort()).toEqual(['credit_type_label', 'earning_method', 'updated_at']);
        });

        it('drops a mapped column the door rejects after ONE repair, even when the door spells it differently', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            const ci = makeCI(baseConfig);
            seedPage(c, ci, 'product', [...allProductColumns, 'Site_Custom_Tier']);
            c.Canned.push(
                { response: { Status: 500, Body: { error: { message: "Field site_custom_tier doesn't exist" } }, Headers: {} } },
                { response: ok(envelope(productRows, productLabels)) },
            );
            const batch = await c.FetchChanges(fetchCtx(ci, 'Product', { RequestedSourceFields: ['Site_Custom_Tier'] }));
            expect(c.SelectorsSent()).toHaveLength(2);
            expect(c.SelectorsSent()[0]).toContain('Site_Custom_Tier');
            expect(c.SelectorsSent()[1].sort()).toEqual(allProductColumns);
            expect(batch.Records).toHaveLength(2);
            expect(batch.Warnings?.some(w => w.Code === 'FIELD_REJECTED')).toBe(true);
        });

        it('still refuses an object with no read column — mapped names cannot stand in for its missing fields', async () => {
            const c = makeConnector([[productIO, []]]);
            const ci = makeCI(baseConfig);
            seedPage(c, ci, 'product', allProductColumns);
            await expect(c.FetchChanges(fetchCtx(ci, 'Product', { RequestedSourceFields: ['title'] }))).rejects.toThrow(/No read-surface columns/);
            expect(c.Captured).toHaveLength(0);
        });
    });

    it('refuses to read an object with no read-surface column rather than sending a fieldless query', async () => {
        const io = makeIO({ ID: 'io-empty', Name: 'Empty', Configuration: JSON.stringify({ resourceWireValue: 'empty' }) });
        const c = makeConnector([[io, [makeIOF({ Name: 'w', Configuration: JSON.stringify({ surface: 'write-only' }) })]]]);
        await expect(c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Empty'))).rejects.toThrow(/No read-surface columns/);
    });
});

describe('ElevateConnector — an added column can never cost an object its rows, key or watermark', () => {
    const ci = makeCI(baseConfig);
    const blind500: RESTResponse = { Status: 500, Body: {}, Headers: {} };
    const unknown = (name: string): RESTResponse => ({ Status: 500, Body: { error: { message: `Field ${name} doesn't exist` } }, Headers: {} });

    /** The bounded retry of an unexplained 500 waits 2.5 s; nothing here depends on the wait. */
    beforeEach(() => {
        vi.spyOn(globalThis, 'setTimeout').mockImplementation(((fn: () => void) => { fn(); return 0; }) as unknown as typeof setTimeout);
    });
    afterEach(() => { vi.restoreAllMocks(); });

    /** Answers every report request from the selectors it carries, the way the door does. */
    const door = (c: MockedElevateConnector, answer: (selectors: string[], body: Record<string, unknown>) => RESTResponse): void => {
        (c as unknown as { rawRequest: unknown }).rawRequest = async (url: string, method: string, headers: Record<string, string>, body: Record<string, unknown>) => {
            c.Captured.push({ url, method, headers, body });
            return answer(Object.keys(body.fields as Record<string, boolean>), body);
        };
    };
    const seedPage = (c: MockedElevateConnector, resource: string, fields: string[]): void => {
        (c as unknown as { catalogPage: Map<string, unknown> }).catalogPage.set(ci.ID, [
            { Name: resource, Fields: fields.map(Name => ({ Name })), Relations: [] },
        ]);
    };
    /** A row carrying exactly the selectors asked for. */
    const rowsFor = (selectors: string[], labels: Record<string, string> = {}, count?: number): RESTResponse =>
        ok(envelope([1, 2].map(n => Object.fromEntries(selectors.map(s => [s, s.endsWith('_at') ? `2025-0${n}-01T00:00:00` : `${s}-${n}`]))), labels, count));
    const codes = (batch: { Warnings?: Array<{ Code: string }> }): string[] => (batch.Warnings ?? []).map(w => w.Code);
    const declared = ['id', 'remote_accounting_code', 'title'];

    describe('the selector list is re-checked after filtering and after every repair', () => {
        it('refuses a discovered object whose key the catalog page does not list, before any request', async () => {
            const io = makeIO({ ID: 'io-cart', Name: 'cart', MetadataSource: 'Discovered' });
            const iofs = [
                makeIOF({ Name: 'cart_id', IsPrimaryKey: true, MetadataSource: 'Discovered' }),
                makeIOF({ Name: 'total', Sequence: 1, MetadataSource: 'Discovered' }),
            ];
            const c = makeConnector([[productIO, productIOFs], [io, iofs]]);
            seedPage(c, 'cart', ['total', 'tier']);
            door(c, sel => rowsFor(sel));
            await expect(c.FetchChanges(fetchCtx(ci, 'cart', { RequestedSourceFields: ['tier'] }))).rejects.toThrow(/Refusing to read "cart".*"cart_id" is not listed/);
            expect(c.Captured).toHaveLength(0);
        });

        it('refuses to go on when the door rejects the key, instead of hashing a mapped field into the identity', async () => {
            const c = makeConnector([[productIO, [productIOFs[0]]]]); // `id` is the only declared selector
            seedPage(c, 'product', ['id', 'tier']);
            door(c, sel => sel.includes('id') ? unknown('id') : ok(envelope([{ tier: 'Gold' }, { tier: 'Gold' }], {})));
            await expect(c.FetchChanges(fetchCtx(ci, 'Product', { RequestedSourceFields: ['tier'] }))).rejects.toThrow(/No read-surface columns/);
            expect(c.SelectorsSent()).toEqual([['id', 'tier']]);

            const full = makeConnector([[productIO, productIOFs]]);
            door(full, sel => sel.includes('id') ? unknown('id') : rowsFor(sel));
            await expect(full.FetchChanges(fetchCtx(ci, 'Product'))).rejects.toThrow(/"id" was rejected by the door/);
            expect(full.Captured).toHaveLength(1);
        });

        it('refuses to go on when one component of a composite key is rejected', async () => {
            const composite = productIOFs.map(f => f.Name === 'title' ? makeIOF({ Name: 'title', Sequence: 2, IsPrimaryKey: true }) : f);
            const c = makeConnector([[productIO, composite]]);
            door(c, sel => sel.includes('title') ? unknown('title') : rowsFor(sel));
            await expect(c.FetchChanges(fetchCtx(ci, 'Product'))).rejects.toThrow(/"title" was rejected/);
            expect(c.Captured).toHaveLength(1);
        });

        it('refuses to go on when the door rejects the watermark', async () => {
            const c = makeConnector([[registrationIO, registrationIOFs]]);
            door(c, sel => sel.includes('modified_at') ? unknown('modified_at') : rowsFor(sel));
            await expect(c.FetchChanges(fetchCtx(ci, 'ProductRegistration'))).rejects.toThrow(/"modified_at" was rejected/);
            expect(c.Captured).toHaveLength(1);
        });

        it('refuses to quarantine the watermark during chunked salvage', async () => {
            const io = makeIO({ ...productIO, ID: 'io-inc', Name: 'Inc', SupportsIncrementalSync: true, IncrementalWatermarkField: 'title' } as Partial<MJIntegrationObjectEntity> & { ID: string; Name: string });
            const c = makeConnector([[io, productIOFs]]);
            door(c, sel => sel.includes('title') ? blind500 : rowsFor(sel));
            await expect(c.FetchChanges(fetchCtx(ci, 'Inc'))).rejects.toThrow(/it is the watermark/);
        });

        it('still reads an object whose only key is write-only, on its documented content-hash identity', async () => {
            const c = makeConnector([[registrationIO, registrationIOFs]]);
            c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
            const batch = await c.FetchChanges(fetchCtx(ci, 'ProductRegistration'));
            expect(batch.Records[0].ExternalID).toMatch(/^[0-9a-f]{64}$/);
        });

        it('still drops a rejected declared column that is neither key nor watermark', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            door(c, sel => sel.includes('title') ? unknown('title') : rowsFor(sel));
            const batch = await c.FetchChanges(fetchCtx(ci, 'Product'));
            expect(batch.Records.map(r => r.ExternalID)).toEqual(['id-1', 'id-2']);
            expect(codes(batch)).toEqual(['FIELD_REJECTED']);
        });
    });

    describe('a mapped catalog column the door cannot serve', () => {
        it('is sent in the catalog\'s exact spelling, not the mapping\'s', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            seedPage(c, 'product', [...declared, 'Site_Custom_Tier']);
            door(c, sel => rowsFor(sel));
            await c.FetchChanges(fetchCtx(ci, 'Product', { RequestedSourceFields: ['site_custom_tier', 'SITE_CUSTOM_TIER'] }));
            expect(c.SelectorsSent()).toEqual([[...declared, 'Site_Custom_Tier']]);
        });

        it('KEYLESS object, unnamed 500: is found out of band and left out; the rows and the good column arrive', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'bad_tier', 'good_tier']);
            door(c, sel => sel.includes('bad_tier') ? blind500 : rowsFor(sel));
            const requested = { RequestedSourceFields: ['good_tier', 'bad_tier'] };
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', requested));

            expect(batch.Records).toHaveLength(2);
            expect(batch.Records[0].Fields.good_tier).toBe('good_tier-1');
            expect(batch.Warnings?.find(w => w.Code === 'FIELD_REJECTED')?.Data).toMatchObject({ field: 'bad_tier' });

            // Remembered: the next read is one clean request.
            const before = c.Captured.length;
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', requested));
            expect(c.SelectorsSent().slice(before)).toEqual([['earning_method', 'updated_at', 'good_tier']]);
        });

        it('KEYLESS object too heavy with its added columns: falls back to its own columns, with a warning', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'tier']);
            door(c, sel => sel.length > 2 ? blind500 : rowsFor(sel)); // every column is fine alone
            const ctx = fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['tier'] });
            const batch = await c.FetchChanges(ctx);
            expect(batch.Records).toHaveLength(2);
            expect(c.SelectorsSent()).toEqual([
                ['earning_method', 'updated_at', 'tier'], ['earning_method', 'updated_at', 'tier'], ['tier'], ['earning_method', 'updated_at'],
                ['earning_method', 'updated_at', 'tier'], // one more chance before the column is given up
            ]);
            expect(batch.Warnings?.find(w => w.Code === 'ADDED_FIELDS_SKIPPED')?.Data).toMatchObject({ fields: ['tier'] });

            const next = await c.FetchChanges(ctx);
            expect(next.Records).toHaveLength(2);
            expect(c.SelectorsSent().slice(5)).toEqual([['earning_method', 'updated_at']]);
        });

        it('KEYLESS object that is down either way: fails after a bounded number of requests, and blames no column for good', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'tier']);
            let down = true;
            door(c, sel => down && !(sel.length === 1) ? blind500 : rowsFor(sel));
            const ctx = fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['tier'] });
            await expect(c.FetchChanges(ctx)).rejects.toThrow(ElevateAPIError);
            expect(c.Captured).toHaveLength(4);
            down = false;
            await c.FetchChanges(ctx);
            expect(c.SelectorsSent().at(-1)).toContain('tier');
        });

        it('does not change the ExternalID of a keyless record', async () => {
            const read = async (requested?: string[]): Promise<string[]> => {
                const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
                seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'tier']);
                door(c, sel => rowsFor(sel));
                return (await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: requested }))).Records.map(r => r.ExternalID);
            };
            expect(await read(['tier'])).toEqual(await read());
        });
    });

    describe('a column rejected by name during chunked salvage is repaired like any other', () => {
        const heavy = (limit: number, bad: () => string[]) => (sel: string[]): RESTResponse => {
            if (sel.length > limit) return blind500;
            const named = sel.find(s => bad().includes(s));
            return named ? unknown(named) : rowsFor(sel);
        };

        it('fresh salvage: drops the named column and salvages the rest', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            door(c, heavy(2, () => ['title']));
            const batch = await c.FetchChanges(fetchCtx(ci, 'Product'));
            expect(batch.Records.map(r => r.ExternalID)).toEqual(['id-1', 'id-2']);
            expect(batch.Records[0].Fields).toHaveProperty('remote_accounting_code');
            expect(codes(batch)).toContain('FIELD_REJECTED');
        });

        it('replay: a previously accepted column that turned invalid is dropped, and the plan is kept without it', async () => {
            const bad: string[] = [];
            const c = makeConnector([[productIO, [...productIOFs, makeIOF({ Name: 'extra', Sequence: 3 })]]]);
            door(c, heavy(2, () => bad));
            await c.FetchChanges(fetchCtx(ci, 'Product')); // learns the plan
            bad.push('title');
            const before = c.Captured.length;
            const batch = await c.FetchChanges(fetchCtx(ci, 'Product'));
            expect(batch.Records.map(r => r.ExternalID)).toEqual(['id-1', 'id-2']);
            expect(batch.Records[0].Fields).toMatchObject({ remote_accounting_code: 'remote_accounting_code-1', extra: 'extra-1' });
            expect(codes(batch)).toContain('FIELD_REJECTED');
            // Every request was a chunk: the doomed full report was never sent again.
            for (const sel of c.SelectorsSent().slice(before)) expect(sel.length).toBeLessThanOrEqual(2);
        });

        it('replay after a mapping change: a new mapped column the door rejects does not fail the read', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            seedPage(c, 'product', [...declared, 'tier', 'cohort']);
            door(c, heavy(2, () => ['tier']));
            await c.FetchChanges(fetchCtx(ci, 'Product'));
            const batch = await c.FetchChanges(fetchCtx(ci, 'Product', { RequestedSourceFields: ['tier', 'cohort'] }));
            expect(batch.Records.map(r => r.ExternalID)).toEqual(['id-1', 'id-2']);
            expect(batch.Records[0].Fields).toMatchObject({ title: 'title-1', cohort: 'cohort-1' });
            expect(batch.Warnings?.filter(w => w.Code === 'FIELD_REJECTED').map(w => w.Data?.field)).toEqual(['tier']);
        });

        it('replay: a rejected KEY fails the read', async () => {
            const bad: string[] = [];
            const c = makeConnector([[productIO, productIOFs]]);
            door(c, heavy(2, () => bad));
            await c.FetchChanges(fetchCtx(ci, 'Product'));
            bad.push('id');
            await expect(c.FetchChanges(fetchCtx(ci, 'Product'))).rejects.toThrow(/"id" was rejected/);
        });
    });

    describe('write-only exclusions and rejections hold under every spelling, across fetches', () => {
        const aliased = [
            ...earnedCreditIOFs,
            makeIOF({ Name: 'amount_paid', Sequence: 9, Configuration: JSON.stringify({ surface: 'write-only', wireSelector: 'payment.amount' }) }),
        ];
        const aliasNames = ['amount_paid', 'payment.amount'];

        it('never requests a write-only column by its wire alias, mapped, listed by the page, or saved as Discovered', async () => {
            const saved = makeIOF({ Name: 'payment.amount', Sequence: 10, MetadataSource: 'Discovered' });
            for (const iofs of [aliased, [...aliased, saved]]) {
                const c = makeConnector([[earnedCreditIO, iofs]]);
                seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'Payment.Amount', 'Amount_Paid']);
                door(c, sel => rowsFor(sel));
                await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['payment.amount', 'AMOUNT_PAID'] }));
                expect(c.SelectorsSent()).toEqual([['earning_method', 'updated_at']]);
            }
        });

        it('never verifies a write-only name the door lists in its labels, and never discovers it as a readable column', async () => {
            const c = makeConnector([[earnedCreditIO, aliased]]);
            door(c, sel => rowsFor(sel, { ...earnedCreditLabels, amount_paid: 'Paid', 'Payment.Amount': 'Paid' }));
            for (let i = 0; i < 3; i++) await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            const sent = c.SelectorsSent().flat().map(s => s.toLowerCase());
            for (const name of aliasNames) expect(sent).not.toContain(name);
            expect(sent).toContain('credit_type_label'); // an ordinary learned name still is

            seedPage(c, 'earnedCredit', ['earning_method', 'Payment.Amount']);
            const names = (await c.DiscoverFields(ci, 'EarnedCredit', contextUser)).map(f => f.Name.toLowerCase());
            expect(names.filter(n => n === 'payment.amount')).toEqual([]);
        });

        it('lets a readable declared column keep a name a write-only one also uses', async () => {
            const shared = makeIOF({ Name: 'method_to_write', Sequence: 9, Configuration: JSON.stringify({ surface: 'write-only', wireSelector: 'earning_method' }) });
            const c = makeConnector([[earnedCreditIO, [...earnedCreditIOFs, shared]]]);
            door(c, sel => rowsFor(sel));
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            expect(c.SelectorsSent()[0]).toContain('earning_method');
        });

        it('a rejection of `oops` also stops `Oops` from being verified or requested', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'oops']);
            door(c, sel => sel.some(s => s.toLowerCase() === 'oops') ? unknown('oops') : rowsFor(sel, { earning_method: 'M', Oops: 'Oops' }));
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['OOPS'] }));
            const before = c.Captured.length;
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['Oops'] }));
            expect(c.SelectorsSent().slice(before)).toEqual([['earning_method', 'updated_at']]);
            expect((await c.DiscoverFields(ci, 'EarnedCredit', contextUser)).map(f => f.Name.toLowerCase())).not.toContain('oops');
        });

        it('keeps requesting a verified column after it is saved as Discovered, although the page does not list it', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at']);
            door(c, sel => rowsFor(sel, earnedCreditLabels));
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit')); // learns credit_type_label
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit')); // proves it
            c.IOFFixtures.set(earnedCreditIO.ID, [...earnedCreditIOFs, makeIOF({ Name: 'credit_type_label', Sequence: 999, MetadataSource: 'Discovered' })]);
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            expect(c.SelectorsSent().at(-1)?.sort()).toEqual(['credit_type_label', 'earning_method', 'updated_at']);
            expect(batch.Records[0].Fields.credit_type_label).toBe('credit_type_label-1');
        });
    });

    describe('an outage never condemns a column', () => {
        const fields = ['earning_method', 'updated_at', 'tier', 'cohort'];
        const ctxFor = (...mapped: string[]) => fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: mapped });
        const start = (): MockedElevateConnector => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', fields);
            return c;
        };

        it.each([['one mapped column', ['tier']], ['several', ['tier', 'cohort']]])('down for every request, %s: fails, and asks for them again after recovery', async (_label, mapped) => {
            const c = start();
            let down = true;
            door(c, sel => down ? blind500 : rowsFor(sel));
            await expect(c.FetchChanges(ctxFor(...mapped))).rejects.toThrow(ElevateAPIError);
            expect(c.Captured.length).toBeLessThanOrEqual(4);
            down = false;
            const before = c.Captured.length;
            const batch = await c.FetchChanges(ctxFor(...mapped));
            expect(c.SelectorsSent().slice(before)).toEqual([['earning_method', 'updated_at', ...mapped]]);
            expect(batch.Records[0].Fields.tier).toBe('tier-1');
            expect(batch.Warnings).toBeUndefined();
        });

        it.each([401, 403, 429, 502, 503, 400])('HTTP %i while a column is probed alone is thrown, not held against the column', async status => {
            const c = start();
            let broken = true;
            door(c, sel => {
                if (!broken) return rowsFor(sel);
                return sel.length === 1 ? { Status: status, Body: {}, Headers: { 'retry-after': '0' } } : blind500;
            });
            await expect(c.FetchChanges(ctxFor('tier'))).rejects.toThrow(new RegExp(`HTTP ${status}`));
            broken = false;
            await c.FetchChanges(ctxFor('tier'));
            expect(c.SelectorsSent().at(-1)).toContain('tier');
        });

        it('a dropped connection while a column is probed alone is thrown, not held against the column', async () => {
            const c = start();
            let broken = true;
            door(c, sel => {
                if (broken && sel.length === 1) throw new Error('socket hang up');
                return broken ? blind500 : rowsFor(sel);
            });
            await expect(c.FetchChanges(ctxFor('tier'))).rejects.toThrow(/socket hang up/);
            broken = false;
            await c.FetchChanges(ctxFor('tier'));
            expect(c.SelectorsSent().at(-1)).toContain('tier');
        });

        it('an outage that ends between the probe and the read without the column does not cost the column', async () => {
            const c = start();
            let request = 0;
            door(c, sel => ++request <= 3 ? blind500 : rowsFor(sel)); // full, full, tier alone; then up
            const batch = await c.FetchChanges(ctxFor('tier'));
            expect(batch.Records[0].Fields.tier).toBe('tier-1');
            expect(batch.Warnings).toBeUndefined();
        });

        it('a learned column is not condemned by an outage or a refused credential either', async () => {
            for (const failure of [blind500, { Status: 401, Body: {}, Headers: {} } as RESTResponse]) {
                const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
                let down = false;
                const labels = { ...earnedCreditLabels, second_label: 'Second' };
                door(c, sel => down ? failure : rowsFor(sel, labels));
                await c.FetchChanges(fetchCtx(ci, 'EarnedCredit')); // learns two names
                down = true;
                await expect(c.FetchChanges(fetchCtx(ci, 'EarnedCredit'))).rejects.toThrow(ElevateAPIError);
                down = false;
                await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
                expect(c.SelectorsSent().at(-1)).toEqual(expect.arrayContaining(['credit_type_label', 'second_label']));
            }
        });

        /** Learns `names` from the labels, then runs a second fetch in which `failing` decides what fails. */
        const learnThenFail = async (names: string[], failing: (sel: string[], request: number) => boolean, failure: (request: number) => RESTResponse = () => blind500) => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            const labels = { earning_method: 'M', updated_at: 'U', ...Object.fromEntries(names.map(n => [n, n])) };
            door(c, sel => rowsFor(sel, labels));
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            let request = 0;
            door(c, sel => failing(sel, ++request) ? failure(request) : rowsFor(sel, labels));
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            door(c, sel => rowsFor(sel, labels));
            await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            return { c, batch, healthy: c.SelectorsSent().at(-1) };
        };

        it('learned columns that failed while the door was down are not condemned by a read that then succeeds', async () => {
            // Both names together, then each alone, then the door is back for the data read.
            const { batch, healthy } = await learnThenFail(['first_label', 'second_label'], (_sel, n) => n <= 3);
            expect(batch.Records).toHaveLength(2);
            expect(codes(batch)).not.toContain('FIELD_REJECTED');
            expect(healthy).toEqual(expect.arrayContaining(['first_label', 'second_label']));
        });

        it('a learned column that really fails is rejected without taking a healthy one with it', async () => {
            const { batch, healthy } = await learnThenFail(['bad_label', 'good_label'], (sel, n) => n <= 3 || sel.includes('bad_label'));
            expect(batch.Warnings?.filter(w => w.Code === 'FIELD_REJECTED').map(w => w.Data?.field)).toEqual(['bad_label']);
            expect(healthy).toContain('good_label');
            expect(healthy).not.toContain('bad_label');
        });

        it('learned columns whose second check meets an outage stay unproven, and the rows still arrive', async () => {
            const { batch, healthy } = await learnThenFail(['first_label', 'second_label'], (_sel, n) => n !== 4,
                n => n <= 3 ? blind500 : { Status: 502, Body: {}, Headers: {} });
            expect(batch.Records).toHaveLength(2);
            expect(codes(batch)).not.toContain('FIELD_REJECTED');
            expect(healthy).toEqual(expect.arrayContaining(['first_label', 'second_label']));
        });

        it('one bad mapped column does not condemn another that only failed during the outage', async () => {
            const c = start();
            let request = 0;
            // full, full; baseline answers; both together and each alone fail; then only `tier` still fails
            door(c, sel => ++request !== 3 && (request <= 6 || sel.includes('tier')) ? blind500 : rowsFor(sel));
            const batch = await c.FetchChanges(ctxFor('tier', 'cohort'));
            expect(batch.Records[0].Fields.cohort).toBe('cohort-1');
            expect(batch.Warnings?.map(w => [w.Code, w.Data?.field])).toEqual([['FIELD_REJECTED', 'tier']]);
        });

        it.each([['once', 1], ['for the whole read', Infinity]])('KEYED object: a column that fails alone %s while other chunks answer is asked for again', async (_label, times) => {
            const c = makeConnector([[productIO, productIOFs]]);
            let failures = 0;
            door(c, sel => sel.length > 2 || (sel.includes('title') && ++failures <= times) ? blind500 : rowsFor(sel));
            const first = await c.FetchChanges(fetchCtx(ci, 'Product'));
            expect(first.Records.map(r => r.ExternalID)).toEqual(['id-1', 'id-2']);
            expect(first.Records[0].Fields.title).toBe(times === 1 ? 'title-1' : undefined);
            expect(codes(first).includes('FIELD_UNFETCHABLE_AT_VOLUME')).toBe(times !== 1);

            door(c, sel => sel.length > 2 ? blind500 : rowsFor(sel)); // healthy, still heavy
            const before = c.Captured.length;
            const next = await c.FetchChanges(fetchCtx(ci, 'Product'));
            expect(next.Records[0].Fields).toMatchObject({ title: 'title-1', remote_accounting_code: 'remote_accounting_code-1' });
            expect(c.Captured.length - before).toBe(2); // the remembered chunks, not the doomed full report
        });

        it('KEYED object: an outage in the middle of a chunked read quarantines nothing', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            let mode: 'heavy' | 'down' = 'heavy';
            door(c, sel => {
                if (sel.length > 2 || mode === 'down') return blind500;
                mode = sel.includes('remote_accounting_code') ? 'down' : mode; // the first chunk answers, then nothing does
                return rowsFor(sel);
            });
            await expect(c.FetchChanges(fetchCtx(ci, 'Product'))).rejects.toThrow(ElevateAPIError);
            door(c, sel => sel.length > 2 ? blind500 : rowsFor(sel));
            const batch = await c.FetchChanges(fetchCtx(ci, 'Product'));
            expect(batch.Records[0].Fields).toMatchObject({ title: 'title-1', remote_accounting_code: 'remote_accounting_code-1' });
            expect(codes(batch)).not.toContain('FIELD_UNFETCHABLE_AT_VOLUME');
        });

        it('a fallback for one mapped column does not suppress another one mapped later', async () => {
            const c = start();
            door(c, sel => sel.length > 2 && sel.includes('tier') ? blind500 : rowsFor(sel)); // tier is fine alone, too heavy together
            expect(codes(await c.FetchChanges(ctxFor('tier')))).toEqual(['ADDED_FIELDS_SKIPPED']);
            for (const mapped of [['cohort'], ['tier', 'cohort']]) {
                const batch = await c.FetchChanges(ctxFor(...mapped));
                expect(batch.Records[0].Fields.cohort).toBe('cohort-1');
                expect(batch.Warnings).toBeUndefined();
            }
            // The remembered set stays remembered, in whatever order it is asked for.
            const before = c.Captured.length;
            await c.FetchChanges(ctxFor('TIER'));
            expect(c.SelectorsSent().slice(before)[0]).not.toContain('tier');
        });
    });

    describe('a column schema sync saved as Discovered', () => {
        const saved = (Name: string, over: Record<string, unknown> = {}) => makeIOF({ Name, Sequence: 90, MetadataSource: 'Discovered', ...over } as Partial<MJIntegrationObjectFieldEntity> & { Name: string });
        const withSaved = (...extra: MJIntegrationObjectFieldEntity[]) => makeConnector([[earnedCreditIO, [...earnedCreditIOFs, ...extra]]]);

        it('that fails the report without being named is isolated, mapped or not, and the baseline rows arrive', async () => {
            for (const mapped of [undefined, ['bad_tier', 'good_tier']]) {
                const c = withSaved(saved('bad_tier'), saved('good_tier'));
                seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'bad_tier', 'good_tier']);
                door(c, sel => sel.includes('bad_tier') ? blind500 : rowsFor(sel));
                const ctx = fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: mapped });
                const batch = await c.FetchChanges(ctx);
                expect(batch.Records).toHaveLength(2);
                expect(batch.Records[0].Fields).toMatchObject({ earning_method: 'earning_method-1', good_tier: 'good_tier-1' });
                expect(batch.Warnings?.map(w => [w.Code, w.Data?.field])).toEqual([['FIELD_REJECTED', 'bad_tier']]);
                const before = c.Captured.length;
                expect((await c.FetchChanges(ctx)).Records.map(r => r.ExternalID)).toEqual(batch.Records.map(r => r.ExternalID));
                expect(c.SelectorsSent().slice(before)).toEqual([['earning_method', 'updated_at', 'good_tier']]);
            }
        });

        it('that only makes the report too heavy is left out like a mapped one', async () => {
            const c = withSaved(saved('tier'));
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'tier']);
            door(c, sel => sel.length > 2 ? blind500 : rowsFor(sel));
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            expect(batch.Records).toHaveLength(2);
            expect(batch.Warnings?.map(w => w.Data?.fields)).toEqual([['tier']]);
        });

        /** Two records that differ in nothing but the saved `tier`. */
        const tierRows = (sel: string[]): RESTResponse => ok(envelope(['Gold', 'Silver'].map(tier =>
            Object.fromEntries(sel.map(s => [s, s === 'tier' ? tier : `${s}-1`]))), {}));

        it('stays in the read when a newly mapped column makes it too heavy, so keyless records keep their identities', async () => {
            const c = withSaved(saved('tier'));
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'tier', 'cohort']);
            door(c, sel => sel.length > 3 ? blind500 : tierRows(sel));
            const before = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['tier', 'cohort'] }));
            expect(batch.Records.map(r => r.Fields.tier)).toEqual(['Gold', 'Silver']);
            expect(new Set(batch.Records.map(r => r.ExternalID)).size).toBe(2);
            expect(batch.Records.map(r => r.ExternalID)).toEqual(before.Records.map(r => r.ExternalID));
            expect(batch.Warnings?.map(w => [w.Code, w.Data?.fields])).toEqual([['ADDED_FIELDS_SKIPPED', ['cohort']]]);
        });

        it.each([
            ['too heavy', (sel: string[]) => sel.length > 2],
            ['failing alone', (sel: string[]) => sel.includes('tier')],
        ])('%s: the read fails when two keyless records would get one ExternalID without it, every time', async (_label, fails) => {
            const c = withSaved(saved('tier'));
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'tier', 'cohort']);
            door(c, sel => fails(sel) ? blind500 : tierRows(sel));
            const ctx = fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['cohort'] });
            for (let i = 0; i < 2; i++) await expect(c.FetchChanges(ctx)).rejects.toThrow(/Refusing to read "EarnedCredit".*tier.*same identity/);
        });

        it('is asked for in the catalog\'s spelling and arrives under its saved name', async () => {
            const c = withSaved(saved('user_tier'));
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'User_Tier']);
            door(c, sel => rowsFor(sel));
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            expect(c.SelectorsSent()).toEqual([['earning_method', 'updated_at', 'User_Tier']]);
            expect(batch.Records[0].Fields).toMatchObject({ User_Tier: 'User_Tier-1', user_tier: 'User_Tier-1' });
        });

        it('still counts as the key: catalog spelling, real ExternalIDs, never dropped', async () => {
            const io = makeIO({ ID: 'io-cart', Name: 'cart', MetadataSource: 'Discovered' });
            const c = makeConnector([[productIO, productIOFs], [io, [saved('cart_id', { IsPrimaryKey: true, Sequence: 0 }), saved('total')]]]);
            seedPage(c, 'cart', ['Cart_ID', 'total']);
            door(c, sel => rowsFor(sel));
            expect((await c.FetchChanges(fetchCtx(ci, 'cart'))).Records.map(r => r.ExternalID)).toEqual(['Cart_ID-1', 'Cart_ID-2']);
            door(c, sel => sel.includes('Cart_ID') ? blind500 : rowsFor(sel));
            await expect(c.FetchChanges(fetchCtx(ci, 'cart'))).rejects.toThrow(ElevateAPIError);
        });

        it('on an object with nothing but Discovered columns is still isolated', async () => {
            const io = makeIO({ ID: 'io-log', Name: 'log', MetadataSource: 'Discovered' });
            const c = makeConnector([[productIO, productIOFs], [io, [saved('entry'), saved('stats')]]]);
            seedPage(c, 'log', ['entry', 'stats']);
            door(c, sel => sel.includes('stats') ? blind500 : rowsFor(sel));
            expect((await c.FetchChanges(fetchCtx(ci, 'log'))).Records[0].Fields).toMatchObject({ entry: 'entry-1' });
        });
    });

    describe('the declared watermark must be readable', () => {
        const incremental = (field: string) => makeIO({ ...productIO, ID: 'io-inc', Name: 'Inc', SupportsIncrementalSync: true, IncrementalWatermarkField: field } as Partial<MJIntegrationObjectEntity> & { ID: string; Name: string });
        const read = async (field: string, extra: MJIntegrationObjectFieldEntity[], watermark: string | null = null) => {
            const c = makeConnector([[incremental(field), [...productIOFs, ...extra]]]);
            door(c, sel => rowsFor(sel));
            return { c, run: () => c.FetchChanges(fetchCtx(ci, 'Inc', { WatermarkValue: watermark, RequestedSourceFields: ['title'] })) };
        };

        it.each([
            ['missing or inactive', [], /"changed_at" is not an active field of this object/],
            ['write-only', [makeIOF({ Name: 'changed_at', Configuration: JSON.stringify({ surface: 'write-only' }) })], /"changed_at" is write-only or excluded from reads/],
            ['excluded from reads', [makeIOF({ Name: 'changed_at', Configuration: JSON.stringify({ excludeFromReadFieldSelector: true }) })], /"changed_at" is write-only or excluded from reads/],
            ['Discovered and unknown to this site', [makeIOF({ Name: 'changed_at', MetadataSource: 'Discovered' })], /"changed_at" is not listed by this site/],
        ])('%s: refuses before any request', async (_label, extra, message) => {
            const { c, run } = await read('changed_at', extra);
            await expect(run()).rejects.toThrow(message);
            expect(c.Captured).toHaveLength(0);
        });

        it('does not demand one from an object that is not incremental', async () => {
            const io = makeIO({ ...productIO, IncrementalWatermarkField: 'changed_at' } as Partial<MJIntegrationObjectEntity> & { ID: string; Name: string });
            const c = makeConnector([[io, productIOFs]]);
            door(c, sel => rowsFor(sel));
            expect((await c.FetchChanges(fetchCtx(ci, 'Product'))).Records).toHaveLength(2);
        });

        it.each([['its MJ name', 'changed'], ['its wire selector', 'changed_at']])('aliased, declared by %s: is requested, filtered on and read by its wire selector', async (_label, field) => {
            const recent = new Date(Date.now() - 86_400_000).toISOString().slice(0, 10);
            const { c, run } = await read(field, [projectedIOF('changed', 'changed_at', 9)], recent);
            const batch = await run();
            expect(c.SelectorsSent()[0]).toContain('changed_at');
            expect(c.LastBody().filters).toEqual({ changed_at: { '>=': recent } });
            expect(batch.NewWatermarkValue).toBe('2025-02-01T00:00:00');
            expect(batch.Records[0].Fields.changed).toBe('2025-01-01T00:00:00');
            expect(batch.Records[0].ModifiedAt).toEqual(new Date('2025-01-01T00:00:00'));
        });

        it('nested: the value is read from its response path', async () => {
            const { c, run } = await read('meta_changed', [projectedIOF('meta_changed', 'meta.changed', 9)]);
            door(c, () => ok(envelope([{ id: 1, meta: { changed: '2025-03-01T00:00:00' } }, { id: 2, meta: { changed: '2025-01-01T00:00:00' } }], {})));
            expect((await run()).NewWatermarkValue).toBe('2025-03-01T00:00:00');
        });
    });

    describe('chunked reads', () => {
        /** The row object a real door returns: `user.firstname` arrives as { user: { firstname } }. */
        const nestedRows = (selectors: string[]): RESTResponse => ok(envelope([1, 2].map(n => {
            const row: Record<string, unknown> = { tags: ['a', 'b'], user: null };
            for (const selector of selectors) {
                const [parent, child] = selector.split('.');
                const value = `${selector}-${n}`;
                row[parent] = child ? { ...(row[parent] as Record<string, unknown> | null), [child]: value } : value;
            }
            return row;
        }), {}));

        it('keep the sibling fields of a nested object that two chunks share, fresh and replayed', async () => {
            const names = [projectedIOF('user_firstname', 'user.firstname', 1), projectedIOF('user_lastname', 'user.lastname', 2), projectedIOF('note', 'note', 3)];
            const c = makeConnector([[productIO, [productIOFs[0], ...names]]]);
            door(c, sel => sel.length > 2 ? blind500 : nestedRows(sel));
            for (const pass of ['fresh', 'replayed']) {
                const before = c.Captured.length;
                const batch = await c.FetchChanges(fetchCtx(ci, 'Product'));
                expect(batch.Records.map(r => r.ExternalID)).toEqual(['id-1', 'id-2']);
                expect(batch.Records[1].Fields).toMatchObject({
                    user: { firstname: 'user.firstname-2', lastname: 'user.lastname-2' },
                    user_firstname: 'user.firstname-2', user_lastname: 'user.lastname-2', note: 'note-2', tags: ['a', 'b'],
                });
                const widest = Math.max(...c.SelectorsSent().slice(before).map(s => s.length));
                if (pass === 'replayed') expect(widest).toBe(2); // only the remembered chunks
            }
        });

        it('a chunk refused over a column that only another chunk asked for does not condemn that column', async () => {
            const c = makeConnector([[productIO, productIOFs]]);
            seedPage(c, 'product', [...declared, 'tier']);
            let confused = true;
            door(c, sel => {
                if (sel.length > 2) return blind500;
                return confused && sel.includes('remote_accounting_code') ? unknown('tier') : rowsFor(sel);
            });
            const ctx = fetchCtx(ci, 'Product', { RequestedSourceFields: ['tier'] });
            await expect(c.FetchChanges(ctx)).rejects.toThrow(/"tier" was NOT in this request/);
            confused = false;
            const batch = await c.FetchChanges(ctx);
            expect(batch.Records[0].Fields.tier).toBe('tier-1');
            expect(codes(batch)).not.toContain('FIELD_REJECTED');

            confused = true; // and the same when the remembered chunks are replayed
            await expect(c.FetchChanges(ctx)).rejects.toThrow(/"tier" was NOT in this request/);
            confused = false;
            expect((await c.FetchChanges(ctx)).Records[0].Fields.tier).toBe('tier-1');
        });
    });

    describe('a mapping spelled in another case than the site', () => {
        const mapped = (record: { Fields: Record<string, unknown> }, SourceFieldName: string) => new FieldMappingEngine().Apply(
            [record as Parameters<FieldMappingEngine['Apply']>[0][number]],
            [{ SourceFieldName, DestinationFieldName: 'Tier', Status: 'Active', TransformPipeline: JSON.stringify([{ Type: 'coerce', Config: { TargetType: 'string' } }]) } as unknown as Parameters<FieldMappingEngine['Apply']>[1][number]],
            'Credits',
        )[0].MappedFields;

        it.each([['User_Tier', 'user_tier'], ['User.Tier', 'user.tier']])('site column %s, mapping %s: the destination gets the value', async (site, name) => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', site]);
            const [parent, child] = site.split('.');
            door(c, () => ok(envelope([{ earning_method: 'a', updated_at: 'b', [parent]: child ? { [child]: 'Gold' } : 'Gold' }], {})));
            const plain = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit'));
            const { Records: [record] } = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: [` ${name} `] }));
            expect(record.Fields[name]).toBe('Gold');
            expect(record.Fields).toHaveProperty([parent]);
            expect(mapped(record, name)).toEqual({ Tier: 'Gold' });
            expect(record.ExternalID).toBe(plain.Records[0].ExternalID);
        });

        it('saved user_tier, site User_Tier, mapping USER_TIER: equal values are no ambiguity', async () => {
            const c = makeConnector([[earnedCreditIO, [...earnedCreditIOFs, makeIOF({ Name: 'user_tier', Sequence: 90, MetadataSource: 'Discovered' })]]]);
            seedPage(c, 'earnedCredit', ['earning_method', 'updated_at', 'User_Tier']);
            door(c, sel => rowsFor(sel));
            const { Records: [record] } = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['USER_TIER'] }));
            expect(record.Fields).toMatchObject({ user_tier: 'User_Tier-1', User_Tier: 'User_Tier-1', USER_TIER: 'User_Tier-1' });
            expect(mapped(record, 'USER_TIER')).toEqual({ Tier: 'User_Tier-1' });
        });

        it('two site columns that differ only in case: neither is guessed', async () => {
            const c = makeConnector([[earnedCreditIO, earnedCreditIOFs]]);
            door(c, () => ok(envelope([{ earning_method: 'a', User_Tier: 'Gold', USER_TIER: 'Silver' }], {})));
            const batch = await c.FetchChanges(fetchCtx(ci, 'EarnedCredit', { RequestedSourceFields: ['user_tier'] }));
            expect(batch.Records[0].Fields).not.toHaveProperty('user_tier');
        });
    });

    it('keeps rejection warnings when a truncated window is split, and drops only the superseded completeness one', async () => {
        const windowedCI = makeCI({ ...baseConfig, elevateWindowStart: '2025-01-01', elevateWindowEnd: '2025-12-31' });
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        door(c, (sel, body) => {
            if (sel.includes('payment.card_partial')) return unknown('payment.card_partial');
            const range = (body.filters as Record<string, Record<string, string>>).modified_at;
            const wholeYear = range['>='].startsWith('2025-01-01') && range['<='].startsWith('2025-12-31');
            return rowsFor(sel, {}, wholeYear ? 9_999 : undefined);
        });
        const batch = await c.FetchChanges(fetchCtx(windowedCI, 'ProductRegistration'));
        expect(c.Captured).toHaveLength(4); // rejected, truncated, two halves
        expect(codes(batch)).toEqual(['FIELD_REJECTED']);
        expect(batch.Warnings?.[0].Data).toMatchObject({ field: 'payment.card_partial' });
    });
});

describe('ElevateConnector — format', () => {
    it('defaults to json', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(c.LastBody().format).toBe('json');
    });

    it('REFUSES csv when the selection uses dot-paths — csv is flat and would drop every sub-column', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        await c.FetchChanges(fetchCtx(makeCI({ ...baseConfig, elevateFormat: 'csv' }), 'ProductRegistration'));
        expect(c.LastBody().format).toBe('json');
    });

    it('honours csv only when the caller asks AND every selector is flat', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        await c.FetchChanges(fetchCtx(makeCI({ ...baseConfig, elevateFormat: 'csv' }), 'Product'));
        expect(c.LastBody().format).toBe('csv');
    });
});

describe('ElevateConnector — date-windowed bulk extraction', () => {
    const windowed = { ...baseConfig, elevateWindowStart: '2025-01-01', elevateWindowEnd: '2026-12-31', elevateWindowDays: 365 };

    it('chunks into CONSECUTIVE, NON-OVERLAPPING windows on the declared watermark field', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push(
            { response: ok(envelope(registrationRows, registrationLabels)) },
            { response: ok(envelope([{ ...registrationRows[0], transaction_at: '2026-02-10T08:15:00', modified_at: '2026-02-10T08:16:00' }], registrationLabels)) },
        );
        const batch = await c.FetchChanges(fetchCtx(makeCI(windowed), 'ProductRegistration'));

        expect(c.Captured).toHaveLength(2);
        // The vendor's own documented filter form: operator keys with full datetimes. The old
        // { date: [from, to] } shape matched NOTHING on the wire — zero rows on 29k-row tables, live.
        expect(c.Captured[0].body!.filters).toEqual({ modified_at: { '>=': '2025-01-01 00:00:00', '<=': '2025-12-31 23:59:59' } });
        expect(c.Captured[1].body!.filters).toEqual({ modified_at: { '>=': '2026-01-01 00:00:00', '<=': '2026-12-31 23:59:59' } });
        expect(batch.Records).toHaveLength(2);
        expect(batch.HasMore).toBe(false);
    });

    it('never windows an object whose metadata declares no watermark, even when window config is present', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        await c.FetchChanges(fetchCtx(makeCI(windowed), 'Product'));
        expect(c.Captured).toHaveLength(1);
        expect(c.LastBody().filters).toBeUndefined();
    });

    it('SPLITS a window adaptively when the door reports more rows than it returned', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        const truncated = envelope(registrationRows, registrationLabels, 9_999);
        c.Canned.push(
            { response: ok(truncated) },                                    // 2025 window: truncated
            { response: ok(envelope(registrationRows, registrationLabels)) }, // first half: complete
            { response: ok(envelope(registrationRows, registrationLabels)) }, // second half: complete
            { response: ok(envelope(registrationRows, registrationLabels)) }, // 2026 window: complete
        );
        const batch = await c.FetchChanges(fetchCtx(makeCI(windowed), 'ProductRegistration'));

        expect(c.Captured).toHaveLength(4);
        const halves = [c.Captured[1], c.Captured[2]].map(r => windowDays(r, 'modified_at'));
        expect(halves[0][0]).toBe('2025-01-01');
        expect(halves[1][1]).toBe('2025-12-31');
        // The halves meet without a gap and without an overlap.
        expect(new Date(halves[1][0]).getTime() - new Date(halves[0][1]).getTime()).toBe(86_400_000);
        expect((batch.Warnings ?? []).some(w => w.Code === 'INCOMPLETE_READ')).toBe(false);
    });

    it('stops at BatchSize and hands back a resume cursor the engine feeds to the next call', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        const first = await c.FetchChanges(fetchCtx(makeCI(windowed), 'ProductRegistration', { BatchSize: 1 }));
        expect(first.HasMore).toBe(true);
        expect(first.NextAfterKeyValue).toBe('2026-01-01');

        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        const second = await c.FetchChanges(fetchCtx(makeCI(windowed), 'ProductRegistration', { BatchSize: 1, AfterKeyValue: first.NextAfterKeyValue }));
        expect(windowDays(c.Captured[1], 'modified_at')[0]).toBe('2026-01-01');
        expect(second.HasMore).toBe(false);
    });

    it('CONTINUES on the window plan when the engine hands back a resume cursor, never restarting the range', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        // No explicit window config: a single remaining chunk would normally collapse to one `>=` query,
        // which on a RESUME would re-read the whole range from the original watermark.
        await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration', {
            WatermarkValue: '2026-08-01T00:00:00', AfterKeyValue: '2026-08-20',
        }));
        // Intent preserved in the vendor's wire form: the resume chunk is BOUNDED (has an upper
        // bound) and starts at the cursor — never an open-ended >= from the original watermark.
        const filters = c.LastBody().filters as Record<string, Record<string, string>>;
        expect(filters.modified_at['>=']).toBe('2026-08-20 00:00:00');
        expect(filters.modified_at['<=']).toBeDefined();
    });

    it('raises INCOMPLETE_READ when an UNCHUNKABLE object comes back truncated — never a silent success', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels, 50_000)) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        const warn = batch.Warnings?.find(w => w.Code === 'INCOMPLETE_READ');
        expect(warn).toBeDefined();
        expect(warn?.Data).toMatchObject({ reportedCount: 50_000, returnedCount: 2 });
    });
});

describe('ElevateConnector — incremental sync', () => {
    it('sends ONE precise >= filter on the DECLARED watermark for a short delta, and reports the max SEEN value', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        const yesterday = new Date(Date.now() - 86_400_000).toISOString();
        const rows = [
            { ...registrationRows[0], modified_at: '2025-03-05T09:00:00' },
            { ...registrationRows[0], modified_at: '2025-09-01T00:00:00' },
            { ...registrationRows[0], modified_at: '2025-06-01T00:00:00' },
        ];
        c.Canned.push({ response: ok(envelope(rows, registrationLabels)) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration', { WatermarkValue: yesterday }));

        expect(c.Captured).toHaveLength(1);
        // Sub-day precision is PRESERVED: a short delta is not rounded down to a whole-day window.
        expect(c.LastBody().filters).toEqual({ modified_at: { '>=': yesterday } });
        expect(batch.NewWatermarkValue).toBe('2025-09-01T00:00:00');
    });

    it('CHUNKS a long catch-up from the watermark rather than issuing one unbounded query', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        for (let i = 0; i < 20; i++) c.Canned.push({ response: ok(envelope([], registrationLabels)) });
        await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration', { WatermarkValue: '2020-01-01T00:00:00' }));

        expect(c.Captured.length).toBeGreaterThan(1);
        const spans = c.Captured.map(r => windowDays(r, 'modified_at'));
        expect(spans[0][0]).toBe('2020-01-01');
        for (let i = 1; i < spans.length; i++) {
            // consecutive and non-overlapping: each window starts the day after the previous one ended
            expect(new Date(spans[i][0]).getTime() - new Date(spans[i - 1][1]).getTime()).toBe(86_400_000);
        }
    });

    it('runs a FULL SCAN for an object with no declared watermark — no delta path is synthesised', async () => {
        const c = makeConnector([[userIO, userIOFs]]);
        c.Canned.push({ response: ok(envelope(userRows, { member_id: 'Member ID' })) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'User', { WatermarkValue: '2025-03-01T00:00:00' }));
        expect(c.LastBody().filters).toBeUndefined();
        expect(batch.NewWatermarkValue).toBeUndefined();
    });

    it('leaves the watermark untouched when a window fails mid-iteration', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        const windowed = { ...baseConfig, elevateWindowStart: '2025-01-01', elevateWindowEnd: '2026-12-31', elevateWindowDays: 365 };
        c.Canned.push(
            { response: ok(envelope(registrationRows, registrationLabels)) },
            { response: { Status: 500, Body: { error: { message: 'Wrong resource name.' } }, Headers: {} } },
        );
        await expect(c.FetchChanges(fetchCtx(makeCI(windowed), 'ProductRegistration'))).rejects.toThrow(ElevateAPIError);
    });
});

describe('ElevateConnector — record identity and full-record pass-through', () => {
    it('uses the declared primary key when every component is populated', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(batch.Records.map(r => r.ExternalID)).toEqual(['101', '102']);
    });

    it('falls back to a CONTENT HASH for a demoted/keyless object, including a null-key row', async () => {
        const c = makeConnector([[userIO, userIOFs]]);
        c.Canned.push({ response: ok(envelope(userRows, { member_id: 'Member ID' })) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'User'));
        expect(batch.Records).toHaveLength(2);
        for (const record of batch.Records) {
            expect(record.ExternalID).toMatch(/^[0-9a-f]{64}$/);
            expect(record.Fields.ID).toBe(record.ExternalID);
        }
        expect(batch.Records[0].ExternalID).not.toBe(batch.Records[1].ExternalID);
    });

    it('keeps identity STABLE across passes when the source adds volatile bytes (the two-pass drift class)', async () => {
        const c = makeConnector([[userIO, userIOFs]]);
        const ci = makeCI(baseConfig);
        c.Canned.push({ response: ok(envelope(userRows, { member_id: 'Member ID' })) });
        const pass1 = await c.FetchChanges(fetchCtx(ci, 'User'));

        const noisy = userRows.map(r => ({ ...r, __audit_fetched_at: `${Date.now()}-${Math.random()}` }));
        c.Canned.push({ response: ok(envelope(noisy, { member_id: 'Member ID' })) });
        const pass2 = await c.FetchChanges(fetchCtx(ci, 'User'));

        expect(pass2.Records.map(r => r.ExternalID)).toEqual(pass1.Records.map(r => r.ExternalID));
        expect(pass2.Records).toHaveLength(pass1.Records.length);
    });

    it('passes the COMPLETE source row through to Fields, including undeclared per-tenant columns', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration'));
        const fields = batch.Records[0].Fields;
        expect(fields.site_custom_cohort).toBe('cohort-a');
        expect(fields.product).toEqual({ title: 'Introduction to Compliance', remote_accounting_code: 'GL-4100' });
    });

    it('back-fills the minted identity into the DECLARED PK so a read-sourced row is addressable, without changing ExternalID', async () => {
        // registration_id is the record key (the cancel API addresses one registration by it) AND is
        // unreadable through the Report door. Those two facts have to hold together: the identity the
        // connector mints for a read-sourced row must land IN the declared PK column — otherwise the
        // persisted row has a NULL key and its save cannot select itself back — while the record's
        // ExternalID stays the content hash it has always been, so stamping the PK moves no identity.
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration'));
        const record = batch.Records[0];

        expect(record.ExternalID).toMatch(/^[0-9a-f]{64}$/);              // content-hash identity, unchanged
        expect(record.Fields.registration_id).toBe(record.ExternalID);    // …and it POPULATES the declared PK
        expect(registrationRows[0]).not.toHaveProperty('registration_id'); // the door never supplied it
    });

    it('projects dot-path columns onto their flat MJ column names without dropping the nested original', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok(envelope(registrationRows, registrationLabels)) });
        const batch = await c.FetchChanges(fetchCtx(makeCI(baseConfig), 'ProductRegistration'));
        const fields = batch.Records[0].Fields;
        expect(fields.product_title).toBe('Introduction to Compliance');
        expect(fields.user_member_id).toBe('M-0001');
        expect(fields.payment_card_partial).toBe('1111');
        expect(batch.Records[0].ModifiedAt?.toISOString()).toContain('2025-03-05');
    });
});

describe('ElevateConnector — auth, base URL and credential hygiene', () => {
    it('derives the base URL from the connection siteUrl — no vendor host is baked anywhere', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI({ siteUrl: 'https://tenant-a.example.net/', apiKey: FIXTURE_KEY });
        const auth = await c.PublicAuthenticate(ci);
        expect(c.PublicGetBaseURL(ci, auth)).toBe('https://tenant-a.example.net');
    });

    it('fails loudly when the connection supplies no site URL', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        await expect(c.PublicAuthenticate(makeCI({ apiKey: FIXTURE_KEY }))).rejects.toThrow(/site URL/i);
    });

    // The connection was created through the standard credential UI, which writes the shape declared
    // by this integration's own CredentialTypeID ("API Key with Endpoint"): {apiKey, endpoint}. The
    // site root therefore arrives under `endpoint`, which was missing from the alias list — so SiteUrl
    // resolved to undefined and Authenticate threw BEFORE any HTTP call, on a connection whose key and
    // URL were both correct. ValidateResource reported that as the door rejecting the query, so a live
    // tenant read "check the site URL and the API key" while curl against the same pair returned 200.
    it('accepts the site root under `endpoint`, the key the credential type actually writes', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI({ endpoint: 'https://tenant-a.example.net', apiKey: FIXTURE_KEY });
        const auth = await c.PublicAuthenticate(ci);
        expect(c.PublicGetBaseURL(ci, auth)).toBe('https://tenant-a.example.net');
    });

    it('still prefers an explicit siteUrl when both are present', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI({ siteUrl: 'https://explicit.example.net', endpoint: 'https://fallback.example.net', apiKey: FIXTURE_KEY });
        const auth = await c.PublicAuthenticate(ci);
        expect(c.PublicGetBaseURL(ci, auth)).toBe('https://explicit.example.net');
    });

    // A tenant handed over its site URL with the door path already on it. GetBaseURL returns siteUrl
    // verbatim and JoinURL then appends /api/reports, so every call went to /api/reports/api/reports —
    // a 404/405 that ValidateResource swallows, leaving TestConnection to report "check the site URL
    // and the API key" about a key and a tenant that were both fine (86,074 rows were reachable).
    it.each([
        ['https://tenant-a.example.net/api/reports', 'the read door'],
        ['https://tenant-a.example.net/api/reports/', 'the read door with a trailing slash'],
        ['https://tenant-a.example.net/api/reports/form', 'the form variant'],
        ['https://tenant-a.example.net/api/registrations', 'the write door'],
        ['https://tenant-a.example.net/API/Reports', 'the door in a different case'],
    ])('strips a pasted door path from siteUrl: %s (%s)', async (configured) => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI({ siteUrl: configured, apiKey: FIXTURE_KEY });
        const auth = await c.PublicAuthenticate(ci);
        expect(c.PublicGetBaseURL(ci, auth)).toBe('https://tenant-a.example.net');
    });

    it('appends the door exactly once when siteUrl already carried it', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        await c.FetchChanges(fetchCtx(makeCI({ siteUrl: 'https://learn.example.org/api/reports', apiKey: FIXTURE_KEY }), 'Product'));
        expect(c.Captured[0].url).toBe('https://learn.example.org/api/reports');
    });

    // Only whole trailing segments are stripped, so a site genuinely served from a directory keeps it.
    it.each([
        'https://tenant-a.example.net/lms',
        'https://tenant-a.example.net/api/reportsdata',
        'https://tenant-a.example.net/api/reports/extra',
    ])('leaves a legitimate site path intact: %s', async (configured) => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI({ siteUrl: configured, apiKey: FIXTURE_KEY });
        const auth = await c.PublicAuthenticate(ci);
        expect(c.PublicGetBaseURL(ci, auth)).toBe(configured);
    });

    it('fails loudly when the connection supplies no api_key', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        await expect(c.PublicAuthenticate(makeCI({ siteUrl: 'https://learn.example.org' }))).rejects.toThrow(/API key/i);
    });

    it('never puts the credential in a header — it travels in the body and nowhere else', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI(baseConfig);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        await c.FetchChanges(fetchCtx(ci, 'Product'));
        const headers = c.Captured[0].headers;
        expect(JSON.stringify(headers)).not.toContain(FIXTURE_KEY);
        expect(headers.Authorization).toBeUndefined();
        expect(c.PublicBuildHeaders(await c.PublicAuthenticate(ci))).toEqual({
            'Content-Type': 'application/json', 'Accept': 'application/json',
        });
    });

    it('redacts the credential out of an error message even when the vendor echoes it', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        // An UNEXPLAINED 500 gets one bounded retry, so the failure must be durable: two canned copies.
        const echo = { response: { Status: 500, Body: { error: { message: `bad key ${FIXTURE_KEY}` } }, Headers: {} } };
        c.Canned.push(echo, echo, echo, echo);
        await expect(c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product')))
            .rejects.toThrow(/\*\*\*/);
        await expect(c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product')).catch(e => { throw new Error(String((e as Error).message)); }))
            .rejects.not.toThrow(new RegExp(FIXTURE_KEY));
    });
});

describe('ElevateConnector — error classification', () => {
    let connector: MockedElevateConnector;

    beforeEach(() => { connector = makeConnector([[productIO, productIOFs]]); });

    it('treats an error envelope carried by an HTTP 200 as a FAILURE, not a successful empty read', async () => {
        connector.Canned.push({ response: ok({ error: { message: 'Something went wrong' } }) });
        await expect(connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'))).rejects.toThrow(ElevateAPIError);
    });

    it('classifies a 2xx error_messages write envelope as a failure too', () => {
        const c = connector.ClassifyElevateResponse(200, { error_messages: { product: 'The requested product could not be found.' } });
        expect(c.IsError).toBe(true);
        expect(c.Retryable).toBe(false);
    });

    it('NEVER retries a 500 — this door returns 500 for client-side mistakes', async () => {
        connector.Canned.push({ response: { Status: 500, Body: { error: { message: 'Wrong resource name.' } }, Headers: {} } });
        await expect(connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'))).rejects.toThrow(ElevateAPIError);
        expect(connector.Captured).toHaveLength(1);
    });

    it('requests only requestable names — an embedded-only column stays OUT of the allow-list but IN the record', async () => {
        // The door RETURNS more than it ACCEPTS: row-embedded aggregates (products_labels_*) are
        // real columns but naming one in `fields` draws a 500. Persisted embedded-only columns must
        // therefore never re-enter the request — while their data still arrives in the raw row.
        const embeddedIOF = makeIOF({
            Name: 'categories_labels_sum5', Sequence: 99, MetadataSource: 'Discovered',
            Configuration: JSON.stringify({ wireSelector: 'categories_labels_sum5', responsePath: ['categories_labels_sum5'] }),
        });
        const c = makeConnector([[productIO, [...productIOFs, embeddedIOF]]]);
        const ci = makeCI(baseConfig);
        (c as unknown as { catalogPage: Map<string, Array<{ Name: string; Fields: Array<{ Name: string }>; Relations: string[] }>> })
            .catalogPage.set(ci.ID, [{ Name: 'product', Fields: productIOFs.map(f => ({ Name: f.Name })), Relations: [] }]);
        const rowWithEmbedded = productRows.map(r => ({ ...r, categories_labels_sum5: 7 }));
        c.Canned.push({ response: ok(envelope(rowWithEmbedded, productLabels)) });
        const batch = await c.FetchChanges(fetchCtx(ci, 'Product'));
        const sent = c.Captured[0].body as { fields: Record<string, boolean> };
        expect(Object.keys(sent.fields)).not.toContain('categories_labels_sum5');
        expect(Object.keys(sent.fields)).toContain('id');
        expect(batch.Records[0].Fields['categories_labels_sum5']).toBe(7);
    });

    it('retries an UNEXPLAINED 500 exactly once — heavy reports flake', async () => {
        // Live: the same EarnedCredit query answered 71k rows one day and 500 (no message) the next.
        connector.Canned.push(
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: ok(envelope(productRows, productLabels)) },
        );
        const batch = await connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(batch.Records.length).toBeGreaterThan(0);
        expect(connector.Captured).toHaveLength(2);
    });

    it('a second unexplained 500 propagates after chunked salvage also fails — the retry is bounded', async () => {
        // full request 500s, the bounded retry 500s, then salvage tries each column alone
        // ([id,remote_accounting_code] and [id,title]) — both die too, both get quarantined,
        // salvage yields nothing, and the ORIGINAL error still propagates.
        connector.Canned.push(
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
        );
        await expect(connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'))).rejects.toThrow(ElevateAPIError);
        expect(connector.Captured).toHaveLength(4);
    });

    it('an unfetchable full report is salvaged in PK-joined field chunks', async () => {
        // Live: a site whose report cost is additive per column and whose proxy kills slow reports —
        // the full allow-list dies with an EMPTY 500 while every subset answers fine.
        const isChunk = (fields: string[]) => (req: { body: Record<string, unknown> | undefined }) => {
            const sent = Object.keys((req.body?.fields as Record<string, boolean>) ?? {});
            return fields.every(f => sent.includes(f)) && sent.length === fields.length;
        };
        connector.Canned.push(
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
            {
                match: isChunk(['id', 'remote_accounting_code']),
                response: ok(envelope(productRows.map(r => ({ id: r.id, remote_accounting_code: r.remote_accounting_code })), productLabels)),
            },
            {
                match: isChunk(['id', 'title']),
                response: ok(envelope(productRows.map(r => ({ id: r.id, title: r.title })), productLabels)),
            },
        );
        const batch = await connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(batch.Records).toHaveLength(2);
        const one = batch.Records.find(r => r.Fields['id'] === 101);
        expect(one?.Fields['title']).toBe('Introduction to Compliance');
        expect(one?.Fields['remote_accounting_code']).toBe('GL-4100');
        // every chunk request carried the PK — the join key
        for (const sent of connector.SelectorsSent().slice(2)) expect(sent).toContain('id');
        expect(connector.Captured).toHaveLength(4);
    });

    it('a column whose report dies even alone is left out and the rest of the object still lands', async () => {
        const hasField = (f: string) => (req: { body: Record<string, unknown> | undefined }) =>
            Object.keys((req.body?.fields as Record<string, boolean>) ?? {}).includes(f);
        connector.Canned.push(
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
            {
                match: hasField('remote_accounting_code'),
                response: ok(envelope(productRows.map(r => ({ id: r.id, remote_accounting_code: r.remote_accounting_code })), productLabels)),
            },
            { match: hasField('title'), response: { Status: 500, Body: {}, Headers: {} } },
            { match: hasField('title'), response: { Status: 500, Body: {}, Headers: {} } }, // asked for alone once more
            { response: ok(envelope(productRows.map(r => ({ id: r.id })), productLabels)) }, // the key alone: the door is up
        );
        const batch = await connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(batch.Records).toHaveLength(2);
        expect(batch.Records[0].Fields['remote_accounting_code']).toBeDefined();
        expect(batch.Records[0].Fields['title']).toBeUndefined();
    });

    it('a keyless object refuses chunk salvage — row order across reports is not a contract', async () => {
        const keylessIOFs = productIOFs.map(f => makeIOF({
            Name: f.Name, Sequence: f.Sequence, Configuration: f.Configuration,
        }));
        const c = makeConnector([[productIO, keylessIOFs]]);
        c.Canned.push(
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
        );
        await expect(c.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'))).rejects.toThrow(ElevateAPIError);
        expect(c.Captured).toHaveLength(2); // no chunk requests were attempted
    });

    it('the proven chunk plan is replayed on the next fetch — no doomed full request first', async () => {
        const isChunk = (fields: string[]) => (req: { body: Record<string, unknown> | undefined }) => {
            const sent = Object.keys((req.body?.fields as Record<string, boolean>) ?? {});
            return fields.every(f => sent.includes(f)) && sent.length === fields.length;
        };
        const chunkResponses = () => [
            {
                match: isChunk(['id', 'remote_accounting_code']),
                response: ok(envelope(productRows.map(r => ({ id: r.id, remote_accounting_code: r.remote_accounting_code })), productLabels)),
            },
            {
                match: isChunk(['id', 'title']),
                response: ok(envelope(productRows.map(r => ({ id: r.id, title: r.title })), productLabels)),
            },
        ];
        connector.Canned.push(
            { response: { Status: 500, Body: {}, Headers: {} } },
            { response: { Status: 500, Body: {}, Headers: {} } },
            ...chunkResponses(),
        );
        await connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(connector.Captured).toHaveLength(4);

        connector.Canned.push(...chunkResponses());
        const again = await connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'));
        expect(again.Records).toHaveLength(2);
        // exactly two more requests, both chunks — the full request was never replayed
        expect(connector.Captured).toHaveLength(6);
        for (const sent of connector.SelectorsSent().slice(4)) expect(sent.length).toBe(2);
    });

    it('classifies an unknown resource and an unknown field distinctly, naming the field', () => {
        const resource = connector.ClassifyElevateResponse(500, { error: { message: 'Wrong resource name.' } });
        expect(resource.Reason).toBe('unknown-resource');
        const field = connector.ClassifyElevateResponse(500, { error: { message: "Field payment_card_partial doesn't exist" } });
        expect(field.Reason).toBe('unknown-field-in-allow-list');
        expect(field.UnknownField).toBe('payment_card_partial');
    });

    it('treats a clean 2xx as no error at all', () => {
        expect(connector.ClassifyElevateResponse(200, envelope(productRows, productLabels)).IsError).toBe(false);
    });

    it('honours Retry-After in both the delta-seconds and the HTTP-date forms', () => {
        const seconds = new ElevateAPIError('t', 429, { 'retry-after': '12' }, connector.ClassifyElevateResponse(429, null));
        expect(connector.ExtractRetryAfterMs(seconds)).toBe(12_000);

        const when = new Date(Date.now() + 5_000).toUTCString();
        const dated = new ElevateAPIError('t', 429, { 'retry-after': when }, connector.ClassifyElevateResponse(429, null));
        expect(connector.ExtractRetryAfterMs(dated)).toBeGreaterThan(1_000);

        const notThrottled = new ElevateAPIError('t', 500, { 'retry-after': '12' }, connector.ClassifyElevateResponse(500, null));
        expect(connector.ExtractRetryAfterMs(notThrottled)).toBeUndefined();
    });

    it('surfaces a 301 from the documented trailing-slash door form instead of following it into a GET', async () => {
        connector.Canned.push({ response: { Status: 301, Body: null, Headers: { location: 'https://learn.example.org/api/reports' } } });
        await expect(connector.FetchChanges(fetchCtx(makeCI(baseConfig), 'Product'))).rejects.toThrow(/HTTP 301/);
    });
});

describe('ElevateConnector — runtime discovery is additive and never deactivating', () => {
    it('still reports a declared object whose probe was rejected', async () => {
        const c = makeConnector([[productIO, productIOFs], [userIO, userIOFs]]);
        c.Canned.push(
            { match: req => (req.body?.resource as string) === 'product', response: { Status: 500, Body: { error: { message: 'Wrong resource name.' } }, Headers: {} } },
            { response: ok(envelope(userRows, { member_id: 'Member ID' })) },
        );
        const objects = await c.DiscoverObjects(makeCI(baseConfig), contextUser);
        expect(objects.map(o => o.Name).sort()).toEqual(['Product', 'User']);
    });

    it('unions runtime-discovered columns into DiscoverFields without duplicating declared dot-paths', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        const ci = makeCI(baseConfig);
        c.Canned.push({ response: ok(envelope(registrationRows, { ...registrationLabels, site_custom_cohort: 'Cohort' })) });
        const fields = await c.DiscoverFields(ci, 'ProductRegistration', contextUser);
        const names = fields.map(f => f.Name);
        expect(names).toContain('product_title');
        expect(names).not.toContain('product.title');       // the wire alias of a declared column
        expect(names).toContain('site_custom_cohort');       // a genuine per-tenant column
        expect(fields.find(f => f.Name === 'site_custom_cohort')?.IsReadOnly).toBe(true);
    });

    it('produces byte-identical discovery on a second pass (no non-determinism)', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const ci = makeCI(baseConfig);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        const first = await c.DiscoverFields(ci, 'Product', contextUser);
        const second = await c.DiscoverFields(ci, 'Product', contextUser);
        expect(JSON.stringify(second)).toBe(JSON.stringify(first));
    });

    it('TestConnection probes a real resource and never leaks the credential into its message', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        c.Canned.push({ response: ok(envelope(productRows, productLabels)) });
        const result = await c.TestConnection(makeCI(baseConfig), contextUser);
        expect(result.Success).toBe(true);
        expect(result.Message).not.toContain(FIXTURE_KEY);
    });
});

describe('ElevateConnector — writes (generic slots, one idiosyncratic verb)', () => {
    const ci = makeCI(baseConfig);

    it('creates through the GENERIC per-operation path: flat body to the declared create path', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok({ product_url: 'https://learn.example.org/p/101', registration_id: 55501 }) });
        const ctx: CreateRecordContext = {
            CompanyIntegration: ci, ObjectName: 'ProductRegistration', ContextUser: contextUser,
            Attributes: {
                remote_user_id: 'SSO-9', firstname: '<scrubbed-given-1>', lastname: '<scrubbed-family-1>',
                email: 'example+1@example.org', remote_product_id: '101',
            },
        };
        const result = await c.CreateRecord(ctx);

        expect(c.Captured[0].method).toBe('POST');
        expect(c.Captured[0].url).toBe('https://learn.example.org/api/registrations');
        expect(c.Captured[0].body).toMatchObject({ api_key: FIXTURE_KEY, remote_user_id: 'SSO-9', remote_product_id: '101' });
        expect(result.Success).toBe(true);
        expect(result.ExternalID).toBe('55501');
        expect(c.LastCreatedProductURLs.get('55501')).toBe('https://learn.example.org/p/101');
    });

    it('refuses to update — explicitly, without touching the network and without degrading to a create', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        const ctx: UpdateRecordContext = {
            CompanyIntegration: ci, ObjectName: 'ProductRegistration', ContextUser: contextUser,
            ExternalID: '55501', Attributes: { amount_paid: '10.00' },
        };
        const result = await c.UpdateRecord(ctx);
        expect(result.Success).toBe(false);
        expect(result.ErrorMessage).toMatch(/UPDATE_NOT_SUPPORTED/);
        expect(result.ErrorMessage).toMatch(/CONFIGURATION_ERROR/);
        expect(c.Captured).toHaveLength(0);
    });

    it('cancels with the DECLARED verb and path, carrying registration_id in the BODY', async () => {
        const c = makeConnector([[registrationIO, registrationIOFs]]);
        c.Canned.push({ response: ok({}) });
        const ctx: DeleteRecordContext = {
            CompanyIntegration: ci, ObjectName: 'ProductRegistration', ContextUser: contextUser, ExternalID: '55501',
        };
        const result = await c.DeleteRecord(ctx);

        expect(c.Captured[0].method).toBe('POST');                                   // from DeleteMethod, never assumed DELETE
        expect(c.Captured[0].url).toBe('https://learn.example.org/registrations/cancel'); // exactly as declared — no /api/ prefix
        expect(c.Captured[0].body).toEqual({ api_key: FIXTURE_KEY, registration_id: '55501' });
        expect(result.Success).toBe(true);
    });

    it('refuses to cancel when DeleteIDLocation does not NAME the body key — never guesses a field name', async () => {
        const io = makeIO({
            ...registrationIO, ID: 'io-reg-loose', Name: 'LooseRegistration',
            DeleteAPIPath: '/registrations/cancel', DeleteMethod: 'POST', DeleteIDLocation: 'body',
        } as Partial<MJIntegrationObjectEntity> & { ID: string; Name: string });
        const c = makeConnector([[io, registrationIOFs]]);
        const result = await c.DeleteRecord({
            CompanyIntegration: ci, ObjectName: 'LooseRegistration', ContextUser: contextUser, ExternalID: '55501',
        });
        expect(result.Success).toBe(false);
        expect(result.ErrorMessage).toMatch(/does not NAME the body key/);
        expect(c.Captured).toHaveLength(0);
    });

    it('refuses to cancel an object that declares no delete slot', async () => {
        const c = makeConnector([[productIO, productIOFs]]);
        const result = await c.DeleteRecord({
            CompanyIntegration: ci, ObjectName: 'Product', ContextUser: contextUser, ExternalID: '101',
        });
        expect(result.Success).toBe(false);
        expect(result.ErrorMessage).toMatch(/DELETE_NOT_SUPPORTED/);
        expect(c.Captured).toHaveLength(0);
    });
});

// EVERY object this site publishes must yield its columns, INCLUDING the ones with no
// persisted IntegrationObject — which is every runtime-discovered object, because the
// pipeline samples before it persists.
//
// The break this pins: BaseRESTIntegrationConnector.DiscoverFields opens with
// GetCachedObject, which throws "IntegrationObject not found" for exactly those objects.
// That throw escaped this method and defeated the engine's own fallback — the pipeline
// calls DiscoverFieldsViaFetch, its fetch fails on the same missing row, the engine
// catches and falls back HERE, and this rethrew. The pipeline then persisted the object
// with an EMPTY field list. On a live tenant that was 18 of 23 objects: listed in the
// picker, "No fields found for this table", permanently unsyncable.
//
// Site-agnostic by construction: the expectations below are derived from the catalog page
// alone, so any Elevate site's own page drives its own result.
describe('every catalogued object yields fields without a persisted IntegrationObject', () => {
    const CATALOG: Array<[string, number]> = [
        ['accountingCode', 1], ['cart', 5], ['category', 10], ['discountUsage', 5],
        ['earnedCredit', 27], ['liveInPerson', 12], ['package', 23], ['payment', 18],
        ['product', 23], ['productManaged', 23], ['productRegistration', 26],
        ['productType', 2], ['quiz', 11], ['quizAccess', 7], ['quizAnswer', 7],
        ['quizResult', 11], ['quizUser', 11], ['speaker', 5], ['survey', 6],
        ['surveyAnswer', 9], ['surveyResult', 8], ['user', 24], ['webContent', 10],
    ];

    const ci = makeCI(baseConfig);

    /** A connector with an EMPTY engine cache — nothing is persisted, as during discovery. */
    function unpersistedConnector(): MockedElevateConnector {
        const c = makeConnector([]);
        (c as unknown as { catalogPage: Map<string, Array<{ Name: string; Fields: Array<{ Name: string }>; Relations: string[] }>> })
            .catalogPage.set(ci.ID, CATALOG.map(([name, n]) => ({
                Name: name,
                Fields: Array.from({ length: n }, (_v, i) => ({ Name: `${name}_f${i}` })),
                Relations: [],
            })));
        return c;
    }

    it('returns the page\'s fields for ALL 23 objects, none of them persisted', async () => {
        const c = unpersistedConnector();
        const got: Array<[string, number]> = [];
        for (const [name] of CATALOG) {
            const fields = await c.DiscoverFields(ci, name, contextUser);
            got.push([name, fields.length]);
        }
        // Every object must yield at least what the page documents — none may come back empty.
        expect(got.filter(([, n]) => n === 0)).toEqual([]);
        expect(got).toEqual(CATALOG);
    });

    it('does not depend on the object name matching a declared one', async () => {
        // A site publishing a resource nobody declared still gets its columns.
        const c = makeConnector([]);
        (c as unknown as { catalogPage: Map<string, unknown> }).catalogPage.set(ci.ID, [
            { Name: 'somethingNobodyDeclared', Fields: [{ Name: 'a' }, { Name: 'b' }], Relations: [] },
        ]);
        const fields = await c.DiscoverFields(ci, 'somethingNobodyDeclared', contextUser);
        expect(fields.map(f => f.Name).sort()).toEqual(['a', 'b']);
    });

    it('still returns nothing when the site published no catalog at all', async () => {
        // No page, no persisted object → genuinely nothing to say, and it must not throw.
        const c = makeConnector([]);
        (c as unknown as { catalogPage: Map<string, unknown> }).catalogPage.set(ci.ID, null);
        await expect(c.DiscoverFields(ci, 'quizAccess', contextUser)).resolves.toEqual([]);
    });
});

// ALWAYS-STREAM. Discovery must stream records for EVERY object on first contact — including one
// that exists only in this site's /api/reports catalog, with no persisted IntegrationObject and no
// declared fields. The contract is explicit ("always do stream discovery"); the cache miss is a
// persistence-ordering detail and must not decide whether sampling happens.
//
// Before this, FetchChanges opened by throwing on exactly those objects, so the stream never ran:
// no statistical primary key, no observed widths, no data-only columns — the page's field NAMES
// were the ceiling of what discovery could ever learn about them.
describe('always-stream: FetchChanges for an object that exists only in the catalog', () => {
    const ci = makeCI(baseConfig);
    const seedPage = (c: MockedElevateConnector): void => {
        (c as unknown as { catalogPage: Map<string, unknown> }).catalogPage.set(ci.ID, [
            { Name: 'quizAccess', Fields: [{ Name: 'id' }, { Name: 'user_id' }, { Name: 'minutes_accessed' }], Relations: [] },
        ]);
    };

    it('streams records using the page\'s wire value and field selectors', async () => {
        // First contact for quizAccess itself, with the integration's declared floor present —
        // which is every real install (the metadata migration seeds it). A connector with NO
        // declared metadata at all cannot know its door; that refusal is pinned below.
        const c = makeConnector([[productIO, productIOFs]]);
        seedPage(c);
        c.Canned.push({ match: (r) => (r.body as { resource?: string })?.resource === 'quizAccess',
                        response: ok(envelope(
            [{ id: 'qa-1', user_id: 'u-1', minutes_accessed: '12' }],
            { id: 'ID', user_id: 'User', minutes_accessed: 'Minutes' }
        )) });

        const result = await c.FetchChanges(fetchCtx(ci, 'quizAccess'));

        expect(result.Records).toHaveLength(1);
        expect(result.Records[0].Fields['id']).toBe('qa-1');
        expect(c.Captured).toHaveLength(1);
        const body = c.Captured[0].body as { resource?: string; fields?: Record<string, boolean> };
        expect(body.resource).toBe('quizAccess');
        expect(Object.keys(body.fields ?? {}).sort()).toEqual(['id', 'minutes_accessed', 'user_id']);
    });

    it('a PERSISTED discovered object reads through the declared door, not its stamped APIPath', async () => {
        // Live regression: the pipeline persists runtime objects with APIPath = the bare object
        // name (the schema type carries no route), and trusting it sent every read to /cart,
        // /quiz, … — HTTP 405 on all 18 discovered tables. Provenance rules: discovered objects
        // inherit the declared access path that surfaced them.
        const poisoned = makeIO({
            ID: 'io-cart', Name: 'cart', Configuration: null,
            MetadataSource: 'Discovered', APIPath: 'cart', ResponseDataKey: '',
        });
        const poisonedIOFs = [
            makeIOF({ Name: 'id', Sequence: 0, IsPrimaryKey: true, MetadataSource: 'Discovered',
                      Configuration: JSON.stringify({ wireSelector: 'id', responsePath: ['id'] }) }),
        ];
        const c = makeConnector([[productIO, productIOFs], [poisoned, poisonedIOFs]]);
        (c as unknown as { catalogPage: Map<string, unknown> }).catalogPage.set(ci.ID, [
            { Name: 'cart', Fields: [{ Name: 'id' }], Relations: [] },
        ]);
        c.Canned.push({ match: (r) => (r.body as { resource?: string })?.resource === 'cart',
                        response: ok(envelope([{ id: 'c-1' }], { id: 'ID' })) });

        await c.FetchChanges(fetchCtx(ci, 'cart'));

        expect(c.Captured[0].url).toContain('/api/reports');
        expect(c.Captured[0].url).not.toContain('/cart');
    });

    it('REFUSES to guess a door when the integration declares no metadata at all', async () => {
        const c = makeConnector([]);   // zero declared objects — no access path to inherit
        seedPage(c);
        await expect(c.FetchChanges(fetchCtx(ci, 'quizAccess'))).rejects.toThrow(/no declared access path/);
        expect(c.Captured).toHaveLength(0);
    });

    it('borrows the door and response keys from the integration\'s declared objects', async () => {
        const c = makeConnector([[productIO, productIOFs]]);   // one declared object to borrow from
        seedPage(c);
        c.Canned.push({ match: (r) => (r.body as { resource?: string })?.resource === 'quizAccess',
                        response: ok(envelope([{ id: 'qa-2' }], { id: 'ID' })) });

        await c.FetchChanges(fetchCtx(ci, 'quizAccess'));

        expect(c.Captured[0].url).toContain('/api/reports');
    });

    it('still throws the original cache miss when the page does not list the object', async () => {
        // No page entry means there is genuinely nothing to route by — synthesis must not invent
        // a wire value, which is the guess the HTTP-500 "accountCode" spelling proved fatal.
        const c = makeConnector([]);
        seedPage(c);
        await expect(c.FetchChanges(fetchCtx(ci, 'somethingElse'))).rejects.toThrow(/not found/i);
        expect(c.Captured).toHaveLength(0);
    });
});

