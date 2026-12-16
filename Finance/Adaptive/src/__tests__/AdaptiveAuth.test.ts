import { describe, it, expect, vi } from 'vitest';
import { generateKeyPairSync, createVerify } from 'node:crypto';
import {
    parseAdaptiveCredentials,
    parseAdaptiveConnectionConfig,
    AdaptiveAuthProvider,
    DEFAULT_ADAPTIVE_API_ENDPOINT,
} from '../AdaptiveAuth.js';

describe('AdaptiveAuth', () => {
    describe('parseAdaptiveCredentials', () => {
        it('parses Native credentials and defaults ApiEndpoint to US v40', () => {
            const creds = parseAdaptiveCredentials({
                Login: 'user@example.com',
                Password: 'p&w<"test">',
                InstanceCode: 'MAIN',
            });
            expect(creds.AuthMode).toBe('Native');
            expect(creds.ApiEndpoint).toBe(DEFAULT_ADAPTIVE_API_ENDPOINT);
            expect(creds.InstanceCode).toBe('MAIN');
            if (creds.AuthMode === 'Native') {
                expect(creds.Login).toBe('user@example.com');
                expect(creds.Password).toBe('p&w<"test">');
            }
        });

        it('parses Workday OAuth 2.0 JWT Bearer credentials', () => {
            const creds = parseAdaptiveCredentials({
                AuthMode: 'WorkdayJWT',
                ApiEndpoint: 'https://api.adaptiveplanning.eu/api/v40',
                WorkdayTokenUrl: 'https://wd2-impl-services1.workday.com/ccx/oauth2/acme/token',
                WorkdayPlanningApiUrl: 'https://wd2-impl-services1.workday.com/ccx/api/planning/v1/acme/adaptiveAPIAccessToken',
                ClientId: 'client-123',
                Username: 'isu_adaptive',
                PrivateKeyPem: '-----BEGIN PRIVATE KEY-----\nTEST\n-----END PRIVATE KEY-----',
            });
            expect(creds.AuthMode).toBe('WorkdayJWT');
            expect(creds.ApiEndpoint).toBe('https://api.adaptiveplanning.eu/api/v40');
        });

        it('throws clearly when required credentials are missing', () => {
            expect(() => parseAdaptiveCredentials({})).toThrow(/Login/i);
            expect(() => parseAdaptiveCredentials({ AuthMode: 'WorkdayJWT', ClientId: 'abc' })).toThrow(/PrivateKeyPem|WorkdayTokenUrl/i);
        });
    });

    describe('AdaptiveAuthProvider', () => {
        it('builds escaped XML credentials for Native mode without HTTP calls', async () => {
            const creds = parseAdaptiveCredentials({
                Login: 'user@example.com',
                Password: 'a&b"c<d>',
                InstanceCode: 'INST1',
                Locale: 'en_US',
            });
            const fetchMock = vi.fn();
            const provider = new AdaptiveAuthProvider(creds, fetchMock as unknown as typeof fetch);
            const xml = await provider.GetCredentialsXml();
            expect(xml).toBe(
                '<credentials login="user@example.com" password="a&amp;b&quot;c&lt;d&gt;" instanceCode="INST1" locale="en_US"/>'
            );
            expect(fetchMock).not.toHaveBeenCalled();
        });

        it('signs an RS256 JWT assertion, exchanges for AdaptiveAPIAccessToken, and caches it', async () => {
            const { privateKey, publicKey } = generateKeyPairSync('rsa', {
                modulusLength: 2048,
                publicKeyEncoding: { type: 'spki', format: 'pem' },
                privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
            });

            const creds = parseAdaptiveCredentials({
                AuthMode: 'WorkdayJWT',
                WorkdayTokenUrl: 'https://wd.example.com/ccx/oauth2/acme/token',
                WorkdayPlanningApiUrl: 'https://wd.example.com/ccx/api/planning/v1/acme/adaptiveAPIAccessToken',
                ClientId: 'client-xyz',
                Username: 'isu_user',
                PrivateKeyPem: privateKey,
                InstanceCode: 'WD1',
            });

            let capturedAssertion = '';
            const fetchMock = vi.fn(async (url: string, init?: RequestInit) => {
                if (url === 'https://wd.example.com/ccx/oauth2/acme/token') {
                    const body = new URLSearchParams(String(init?.body ?? ''));
                    expect(body.get('grant_type')).toBe('urn:ietf:params:oauth:grant-type:jwt-bearer');
                    capturedAssertion = body.get('assertion') ?? '';
                    return new Response(JSON.stringify({ access_token: 'wd-access-1', expires_in: 3600 }), {
                        status: 200,
                        headers: { 'Content-Type': 'application/json' },
                    });
                }
                if (url === 'https://wd.example.com/ccx/api/planning/v1/acme/adaptiveAPIAccessToken') {
                    const headers = new Headers(init?.headers);
                    expect(headers.get('Authorization')).toBe('Bearer wd-access-1');
                    return new Response(JSON.stringify({ accessToken: 'adaptive-tok-999', expiresIn: 1800 }), {
                        status: 200,
                        headers: { 'Content-Type': 'application/json' },
                    });
                }
                throw new Error(`Unexpected URL: ${url}`);
            });

            const provider = new AdaptiveAuthProvider(creds, fetchMock as unknown as typeof fetch);
            const xml1 = await provider.GetCredentialsXml();
            const xml2 = await provider.GetCredentialsXml();

            expect(xml1).toBe('<credentials token="adaptive-tok-999" instanceCode="WD1"/>');
            expect(xml2).toBe(xml1);
            expect(fetchMock).toHaveBeenCalledTimes(2); // second call served from cache

            // Verify JWT signature against RSA public key
            const [headerB64, payloadB64, sigB64] = capturedAssertion.split('.');
            const verifier = createVerify('RSA-SHA256');
            verifier.update(`${headerB64}.${payloadB64}`);
            expect(verifier.verify(publicKey, Buffer.from(sigB64, 'base64url'))).toBe(true);
            const payload = JSON.parse(Buffer.from(payloadB64, 'base64url').toString('utf8'));
            expect(payload.iss).toBe('client-xyz');
            expect(payload.sub).toBe('isu_user');
            expect(payload.aud).toBe('wd');
        });

        it('applies a timeout AbortSignal to Workday token requests and names the step on timeout', async () => {
            const { privateKey } = generateKeyPairSync('rsa', { modulusLength: 2048 });
            const privateKeyPem = privateKey.export({ type: 'pkcs8', format: 'pem' }).toString();

            const seenSignals: Array<AbortSignal | null | undefined> = [];
            const fetchMock = vi.fn(async (_url: string | URL | Request, init?: RequestInit) => {
                seenSignals.push(init?.signal);
                const abortErr = new Error('The operation was aborted');
                abortErr.name = 'AbortError';
                throw abortErr;
            });

            const provider = new AdaptiveAuthProvider(
                parseAdaptiveCredentials({
                    AuthMode: 'WorkdayJWT',
                    WorkdayTokenUrl: 'https://wd2-impl-services1.workday.com/ccx/oauth2/acme/token',
                    WorkdayPlanningApiUrl:
                        'https://wd2-impl-services1.workday.com/ccx/api/adaptive/v1/acme/adaptiveAPIAccessToken',
                    ClientId: 'client-123',
                    Username: 'isu_adaptive',
                    PrivateKeyPem: privateKeyPem,
                }),
                fetchMock as unknown as typeof fetch,
                5000
            );

            await expect(provider.GetCredentialsXml()).rejects.toThrow(/Workday OAuth token.*timed out.*5000ms/i);
            expect(seenSignals[0]).toBeInstanceOf(AbortSignal);
        });
    });

    describe('parseAdaptiveConnectionConfig', () => {
        it('parses optional version/dimension/modeled-sheet filters with safe defaults', () => {
            expect(parseAdaptiveConnectionConfig(null)).toEqual({
                Versions: null,
                Accounts: [],
                Dimensions: [],
                TimeSpanStart: null,
                TimeSpanEnd: null,
                ModeledSheets: [],
                AccountBatchSize: 5,
                MaxRecordsPerObject: null,
                RequestTimeoutMs: 30000,
                DataRequestTimeoutMs: 120000,
                MaxRetries: 3,
                IncludeVirtualVersions: false,
            });

            const custom = parseAdaptiveConnectionConfig(
                JSON.stringify({
                    Versions: ['Actuals', 'Budget 2026'],
                    Accounts: ['REV', 'COGS'],
                    Dimensions: 'Product, Region',
                    TimeSpanStart: '01/2025',
                    TimeSpanEnd: '12/2026',
                    ModeledSheets: ['Workforce'],
                    AccountBatchSize: 10,
                    MaxRecordsPerObject: 50,
                })
            );
            expect(custom.Versions).toEqual(['Actuals', 'Budget 2026']);
            expect(custom.Accounts).toEqual(['REV', 'COGS']);
            expect(custom.Dimensions).toEqual(['Product', 'Region']);
            expect(custom.ModeledSheets).toEqual(['Workforce']);
            expect(custom.AccountBatchSize).toBe(10);
            expect(custom.MaxRecordsPerObject).toBe(50);
        });
    });
});
