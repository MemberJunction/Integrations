import { createSign } from 'node:crypto';
import { escapeXml } from './AdaptiveXml.js';

export const DEFAULT_ADAPTIVE_API_ENDPOINT = 'https://api.adaptiveplanning.com/api/v40';
export const DEFAULT_CALLER_NAME = 'MemberJunction-Adaptive';
export const DEFAULT_ACCOUNT_BATCH_SIZE = 5;
export const DEFAULT_REQUEST_TIMEOUT_MS = 30000;
export const DEFAULT_DATA_REQUEST_TIMEOUT_MS = 120000;
export const DEFAULT_MAX_RETRIES = 3;

export type AdaptiveAuthMode = 'Native' | 'WorkdayJWT';

export interface NativeAdaptiveCredentials {
    AuthMode: 'Native';
    ApiEndpoint: string;
    Login: string;
    Password: string;
    InstanceCode?: string;
    Locale?: string;
    CallerName: string;
}

export interface WorkdayJwtAdaptiveCredentials {
    AuthMode: 'WorkdayJWT';
    ApiEndpoint: string;
    WorkdayTokenUrl: string;
    WorkdayPlanningApiUrl: string;
    ClientId: string;
    Username: string;
    PrivateKeyPem: string;
    InstanceCode?: string;
    Locale?: string;
    CallerName: string;
}

export type AdaptiveCredentials = NativeAdaptiveCredentials | WorkdayJwtAdaptiveCredentials;

export interface AdaptiveConnectionConfig {
    /** Optional list of version names to sync for AccountData; null means all non-virtual, non-folder versions. */
    Versions: string[] | null;
    /** Optional list of account codes to export for AccountData instead of scanning all account roots. */
    Accounts: string[];
    /** Optional dimension names to request in exportData. */
    Dimensions: string[];
    /** Optional inclusive start period code (e.g., "01/2025") for exportData. */
    TimeSpanStart: string | null;
    /** Optional inclusive end period code (e.g., "12/2026") for exportData. */
    TimeSpanEnd: string | null;
    /** Optional explicit modeled sheet names when exportSheets permission is unavailable. */
    ModeledSheets: string[];
    /** Number of top-level account subtrees requested per exportData batch. */
    AccountBatchSize: number;
    /** Optional per-object record cap for fast validation or smoke syncs; null means unlimited. */
    MaxRecordsPerObject: number | null;
    /** HTTP timeout per metadata XML request in milliseconds. */
    RequestTimeoutMs: number;
    /** HTTP timeout per data export (exportData / exportConfigurableModelData) request in milliseconds. */
    DataRequestTimeoutMs: number;
    /** Maximum retry attempts for transient 429/5xx failures. */
    MaxRetries: number;
    /** Whether AccountData should include virtual/calculated versions when Versions is unset. */
    IncludeVirtualVersions: boolean;
}

interface CachedAccessToken {
    token: string;
    expiresAtMs: number;
}

/** Parses and validates either Native or Workday OAuth 2.0 JWT Bearer credentials. */
export function parseAdaptiveCredentials(raw: Record<string, unknown>): AdaptiveCredentials {
    const explicitMode = readString(raw.AuthMode ?? raw.authMode);
    const hasJwtFields = Boolean(readString(raw.WorkdayTokenUrl ?? raw.workdayTokenUrl) || readString(raw.PrivateKeyPem ?? raw.privateKeyPem));
    const authMode: AdaptiveAuthMode =
        explicitMode?.toLowerCase() === 'workdayjwt' || (!explicitMode && hasJwtFields) ? 'WorkdayJWT' : 'Native';

    const apiEndpoint = readString(raw.ApiEndpoint ?? raw.apiEndpoint) || DEFAULT_ADAPTIVE_API_ENDPOINT;
    const instanceCode = readString(raw.InstanceCode ?? raw.instanceCode) || undefined;
    const locale = readString(raw.Locale ?? raw.locale) || undefined;
    const callerName = readString(raw.CallerName ?? raw.callerName) || DEFAULT_CALLER_NAME;

    if (authMode === 'WorkdayJWT') {
        const workdayTokenUrl = requireField(raw.WorkdayTokenUrl ?? raw.workdayTokenUrl, 'WorkdayTokenUrl');
        const workdayPlanningApiUrl = requireField(raw.WorkdayPlanningApiUrl ?? raw.workdayPlanningApiUrl, 'WorkdayPlanningApiUrl');
        const clientId = requireField(raw.ClientId ?? raw.clientId, 'ClientId');
        const username = requireField(raw.Username ?? raw.username, 'Username');
        const privateKeyPem = requireField(raw.PrivateKeyPem ?? raw.privateKeyPem, 'PrivateKeyPem').replace(/\\n/g, '\n');

        return {
            AuthMode: 'WorkdayJWT',
            ApiEndpoint: apiEndpoint,
            WorkdayTokenUrl: workdayTokenUrl,
            WorkdayPlanningApiUrl: workdayPlanningApiUrl,
            ClientId: clientId,
            Username: username,
            PrivateKeyPem: privateKeyPem,
            InstanceCode: instanceCode,
            Locale: locale,
            CallerName: callerName,
        };
    }

    const login = requireField(raw.Login ?? raw.login ?? raw.Username ?? raw.username, 'Login');
    const password = requireField(raw.Password ?? raw.password, 'Password');

    return {
        AuthMode: 'Native',
        ApiEndpoint: apiEndpoint,
        Login: login,
        Password: password,
        InstanceCode: instanceCode,
        Locale: locale,
        CallerName: callerName,
    };
}

/** Parses optional non-secret connection configuration from CompanyIntegration.Configuration. */
export function parseAdaptiveConnectionConfig(configuration: string | null | undefined): AdaptiveConnectionConfig {
    const raw = readJsonObject(configuration);
    const versions = readStringList(raw.Versions ?? raw.versions);

    const rawMaxRecords = raw.MaxRecordsPerObject ?? raw.maxRecordsPerObject;
    const parsedMax =
        rawMaxRecords !== undefined && rawMaxRecords !== null && rawMaxRecords !== ''
            ? Number(rawMaxRecords)
            : NaN;

    return {
        Versions: versions.length > 0 ? versions : null,
        Accounts: readStringList(raw.Accounts ?? raw.accounts),
        Dimensions: readStringList(raw.Dimensions ?? raw.dimensions),
        TimeSpanStart: readString(raw.TimeSpanStart ?? raw.timeSpanStart) || null,
        TimeSpanEnd: readString(raw.TimeSpanEnd ?? raw.timeSpanEnd) || null,
        ModeledSheets: readStringList(raw.ModeledSheets ?? raw.modeledSheets),
        AccountBatchSize: clampInt(raw.AccountBatchSize ?? raw.accountBatchSize, DEFAULT_ACCOUNT_BATCH_SIZE, 1, 50),
        MaxRecordsPerObject: Number.isFinite(parsedMax) && parsedMax > 0 ? Math.floor(parsedMax) : null,
        RequestTimeoutMs: clampInt(raw.RequestTimeoutMs ?? raw.requestTimeoutMs, DEFAULT_REQUEST_TIMEOUT_MS, 2000, 300000),
        DataRequestTimeoutMs: clampInt(
            raw.DataRequestTimeoutMs ?? raw.dataRequestTimeoutMs ?? raw.RequestTimeoutMs ?? raw.requestTimeoutMs,
            DEFAULT_DATA_REQUEST_TIMEOUT_MS,
            5000,
            600000
        ),
        MaxRetries: clampInt(raw.MaxRetries ?? raw.maxRetries, DEFAULT_MAX_RETRIES, 0, 6),
        IncludeVirtualVersions: Boolean(raw.IncludeVirtualVersions ?? raw.includeVirtualVersions),
    };
}

/**
 * Resolves XML `<credentials .../>` blocks for either Native credentials or
 * Workday OAuth 2.0 JWT Bearer token exchange with in-memory token caching.
 */
export class AdaptiveAuthProvider {
    private readonly credentials: AdaptiveCredentials;
    private readonly fetchFn: typeof fetch;
    private readonly timeoutMs: number;
    private cachedToken: CachedAccessToken | null = null;

    constructor(
        credentials: AdaptiveCredentials,
        fetchFn: typeof fetch = fetch,
        timeoutMs: number = DEFAULT_REQUEST_TIMEOUT_MS
    ) {
        this.credentials = credentials;
        this.fetchFn = fetchFn;
        this.timeoutMs = timeoutMs;
    }

    public get Credentials(): AdaptiveCredentials {
        return this.credentials;
    }

    /** Returns the escaped XML `<credentials .../>` element for an Adaptive XML API call. */
    public async GetCredentialsXml(): Promise<string> {
        const attrs: string[] = [];
        if (this.credentials.AuthMode === 'Native') {
            attrs.push(`login="${escapeXml(this.credentials.Login)}"`);
            attrs.push(`password="${escapeXml(this.credentials.Password)}"`);
        } else {
            const token = await this.GetAdaptiveAccessToken();
            attrs.push(`token="${escapeXml(token)}"`);
        }

        if (this.credentials.InstanceCode) {
            attrs.push(`instanceCode="${escapeXml(this.credentials.InstanceCode)}"`);
        }
        if (this.credentials.Locale) {
            attrs.push(`locale="${escapeXml(this.credentials.Locale)}"`);
        }
        return `<credentials ${attrs.join(' ')}/>`;
    }

    /** Clears any cached Workday Adaptive access token (e.g., on auth expiry). */
    public InvalidateToken(): void {
        this.cachedToken = null;
    }

    private async GetAdaptiveAccessToken(): Promise<string> {
        if (this.credentials.AuthMode !== 'WorkdayJWT') {
            throw new Error('GetAdaptiveAccessToken requires WorkdayJWT auth mode');
        }

        const now = Date.now();
        if (this.cachedToken && this.cachedToken.expiresAtMs - 60_000 > now) {
            return this.cachedToken.token;
        }

        const assertion = createWorkdayJwtAssertion(
            this.credentials.ClientId,
            this.credentials.Username,
            this.credentials.PrivateKeyPem,
            Math.floor(now / 1000)
        );

        const tokenBody = new URLSearchParams({
            grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            assertion,
        });
        const wdRes = await this.fetchWithTimeout(
            this.credentials.WorkdayTokenUrl,
            {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: tokenBody.toString(),
            },
            'Workday OAuth token exchange'
        );
        if (!wdRes.ok) {
            throw new Error(`Workday OAuth token exchange failed with HTTP ${wdRes.status}`);
        }
        const wdJson = (await wdRes.json()) as Record<string, unknown>;
        const wdAccessToken = readString(wdJson.access_token);
        if (!wdAccessToken) {
            throw new Error('Workday OAuth token response did not contain access_token');
        }

        const adaptiveRes = await this.fetchWithTimeout(
            this.credentials.WorkdayPlanningApiUrl,
            {
                method: 'GET',
                headers: { Authorization: `Bearer ${wdAccessToken}`, Accept: 'application/json' },
            },
            'Workday adaptiveAPIAccessToken request'
        );
        if (!adaptiveRes.ok) {
            throw new Error(`Workday adaptiveAPIAccessToken request failed with HTTP ${adaptiveRes.status}`);
        }
        const adaptiveJson = (await adaptiveRes.json()) as Record<string, unknown>;
        const adaptiveToken = readString(adaptiveJson.accessToken ?? adaptiveJson.access_token ?? adaptiveJson.token);
        if (!adaptiveToken) {
            throw new Error('Workday adaptiveAPIAccessToken response did not contain an access token');
        }

        const expiresInSec = Number(adaptiveJson.expiresIn ?? adaptiveJson.expires_in ?? wdJson.expires_in ?? 1800);
        const ttlMs = Number.isFinite(expiresInSec) && expiresInSec > 0 ? expiresInSec * 1000 : 1800 * 1000;
        this.cachedToken = { token: adaptiveToken, expiresAtMs: now + ttlMs };
        return adaptiveToken;
    }

    private async fetchWithTimeout(url: string, init: RequestInit, label: string): Promise<Response> {
        const controller = new AbortController();
        const timer = setTimeout(() => controller.abort(), this.timeoutMs);
        try {
            return await this.fetchFn(url, { ...init, signal: controller.signal });
        } catch (err) {
            if (err instanceof Error && err.name === 'AbortError') {
                throw new Error(`${label} timed out after ${this.timeoutMs}ms`);
            }
            throw err;
        } finally {
            clearTimeout(timer);
        }
    }
}

/** Creates an RS256-signed JWT assertion for Workday OAuth 2.0 JWT Bearer Grant. */
export function createWorkdayJwtAssertion(
    clientId: string,
    username: string,
    privateKeyPem: string,
    nowSec: number = Math.floor(Date.now() / 1000)
): string {
    const header = Buffer.from(JSON.stringify({ alg: 'RS256', typ: 'JWT' }), 'utf8').toString('base64url');
    const payload = Buffer.from(
        JSON.stringify({
            iss: clientId,
            sub: username,
            aud: 'wd',
            iat: nowSec,
            exp: nowSec + 300,
        }),
        'utf8'
    ).toString('base64url');

    const signingInput = `${header}.${payload}`;
    const signer = createSign('RSA-SHA256');
    signer.update(signingInput);
    signer.end();
    const signature = signer.sign(privateKeyPem).toString('base64url');
    return `${signingInput}.${signature}`;
}

function readString(value: unknown): string {
    return typeof value === 'string' ? value.trim() : '';
}

function requireField(value: unknown, fieldName: string): string {
    const str = readString(value);
    if (!str) {
        throw new Error(`Adaptive Planning credentials missing required field: ${fieldName}`);
    }
    return str;
}

function readStringList(value: unknown): string[] {
    if (Array.isArray(value)) {
        return value.map((v) => readString(v)).filter((v) => v.length > 0);
    }
    if (typeof value === 'string') {
        return value
            .split(',')
            .map((v) => v.trim())
            .filter((v) => v.length > 0);
    }
    return [];
}

function readJsonObject(text: string | null | undefined): Record<string, unknown> {
    if (!text) return {};
    try {
        const parsed: unknown = JSON.parse(text);
        return parsed !== null && typeof parsed === 'object' && !Array.isArray(parsed)
            ? (parsed as Record<string, unknown>)
            : {};
    } catch {
        return {};
    }
}

function clampInt(value: unknown, fallback: number, min: number, max: number): number {
    const n = typeof value === 'number' ? value : typeof value === 'string' ? Number(value) : NaN;
    if (!Number.isFinite(n)) return fallback;
    return Math.min(max, Math.max(min, Math.trunc(n)));
}
