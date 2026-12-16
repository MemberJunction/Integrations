import { describe, it, expect } from 'vitest';
import type { ExternalFieldSchema } from '@memberjunction/integration-engine';
import { BaseIntegrationConnector } from '@memberjunction/integration-engine';
import { DynamicsDataverseConnector } from '../DynamicsDataverseConnector.js';

const ENV = 'https://org.crm.dynamics.com';

const DEFS = [
    { LogicalName: 'account', EntitySetName: 'accounts', PrimaryIdAttribute: 'accountid' },
    { LogicalName: 'pa_chapter', EntitySetName: 'pa_chapters', PrimaryIdAttribute: 'pa_chapterid' },
    { LogicalName: 'pa_committeemember', EntitySetName: 'pa_committeemembers', PrimaryIdAttribute: 'pa_committeememberid' },
];

function makeConnector(sampledFields: ExternalFieldSchema[], defs: unknown[] = DEFS) {
    const connector = new DynamicsDataverseConnector();
    const calls: string[] = [];

    (connector as unknown as Record<string, unknown>).Authenticate = async () => ({
        Token: 'token',
        Config: { EnvironmentUrl: ENV, MaxRetries: 0 },
        BaseUrl: ENV,
        ApiBaseUrl: `${ENV}/api/data/v9.2`,
    });

    (connector as unknown as Record<string, unknown>).ExecuteOneRequest = async (url: string) => {
        calls.push(url);
        if (url.includes('/EntityDefinitions')) {
            return { Status: 200, Headers: {}, Body: { value: defs } };
        }
        return { Status: 200, Headers: {}, Body: { value: [] } };
    };

    // Stub the base class sampler to simulate PickKeyFromStats picking a wrong unique column
    const baseProto = BaseIntegrationConnector.prototype;
    const orig = baseProto.DiscoverFieldsViaFetch;
    baseProto.DiscoverFieldsViaFetch = async () => sampledFields.map(f => ({ ...f }));

    const cleanup = () => {
        baseProto.DiscoverFieldsViaFetch = orig;
    };

    return { connector, calls, cleanup };
}

describe('DynamicsDataverseConnector — authoritative PrimaryIdAttribute on DiscoverFieldsViaFetch', () => {
    it('stamps accountid as IsPrimaryKey=true and demotes wrongly-picked versionnumber to IsPrimaryKey=false', async () => {
        const sampled: ExternalFieldSchema[] = [
            { Name: 'versionnumber', Label: 'versionnumber', DataType: 'integer', IsRequired: false, IsUniqueKey: true, IsPrimaryKey: true, IsReadOnly: true },
            { Name: 'name', Label: 'name', DataType: 'string', IsRequired: false, IsUniqueKey: true, IsReadOnly: true },
            { Name: 'accountid', Label: 'accountid', DataType: 'string', IsRequired: false, IsUniqueKey: true, IsReadOnly: true },
        ];
        const { connector, cleanup } = makeConnector(sampled);
        try {
            const fields = await connector.DiscoverFieldsViaFetch({ IntegrationID: 'int-1' } as never, 'account', {} as never);
            const byName = new Map(fields.map(f => [f.Name, f]));
            expect(byName.get('accountid')?.IsPrimaryKey).toBe(true);
            expect(byName.get('accountid')?.IsUniqueKey).toBe(true);
            expect(byName.get('versionnumber')?.IsPrimaryKey).toBe(false);
            expect(byName.get('name')?.IsPrimaryKey).toBe(false);
        } finally {
            cleanup();
        }
    });

    it('stamps pa_committeememberid and demotes lookup column _pa_contactid_value', async () => {
        const sampled: ExternalFieldSchema[] = [
            { Name: '_pa_contactid_value', Label: '_pa_contactid_value', DataType: 'string', IsRequired: false, IsUniqueKey: true, IsPrimaryKey: true, IsReadOnly: true },
            { Name: 'pa_committeememberid', Label: 'pa_committeememberid', DataType: 'string', IsRequired: false, IsUniqueKey: true, IsReadOnly: true },
        ];
        const { connector, cleanup } = makeConnector(sampled);
        try {
            const fields = await connector.DiscoverFieldsViaFetch({ IntegrationID: 'int-1' } as never, 'pa_committeemember', {} as never);
            const byName = new Map(fields.map(f => [f.Name, f]));
            expect(byName.get('pa_committeememberid')?.IsPrimaryKey).toBe(true);
            expect(byName.get('_pa_contactid_value')?.IsPrimaryKey).toBe(false);
        } finally {
            cleanup();
        }
    });

    it('reuses PrimaryIdAttribute cached by DiscoverObjects without issuing an extra EntityDefinitions sweep', async () => {
        const sampled: ExternalFieldSchema[] = [
            { Name: 'pa_name', Label: 'pa_name', DataType: 'string', IsRequired: false, IsUniqueKey: true, IsPrimaryKey: true, IsReadOnly: true },
            { Name: 'pa_chapterid', Label: 'pa_chapterid', DataType: 'string', IsRequired: false, IsUniqueKey: true, IsReadOnly: true },
        ];
        const { connector, calls, cleanup } = makeConnector(sampled);
        try {
            await connector.DiscoverObjects({ IntegrationID: 'int-1' } as never, {} as never);
            const sweepsAfterDiscover = calls.filter(u => u.includes('/EntityDefinitions')).length;
            const fields = await connector.DiscoverFieldsViaFetch({ IntegrationID: 'int-1' } as never, 'pa_chapter', {} as never);
            const sweepsAfterFetch = calls.filter(u => u.includes('/EntityDefinitions')).length;

            expect(sweepsAfterDiscover).toBe(1);
            expect(sweepsAfterFetch).toBe(1);
            expect(fields.find(f => f.Name === 'pa_chapterid')?.IsPrimaryKey).toBe(true);
            expect(fields.find(f => f.Name === 'pa_name')?.IsPrimaryKey).toBe(false);
        } finally {
            cleanup();
        }
    });
});
