import { createHash } from 'node:crypto';

/** Upper bound for ExternalID to fit safely within SQL Server NVARCHAR(450) composite index keys. */
export const MAX_EXTERNAL_ID_LENGTH = 400;

export interface XmlNode {
    tag: string;
    attrs: Record<string, string>;
    text: string;
    children: XmlNode[];
}

export interface AdaptiveResponse {
    root: XmlNode;
    outputNode: XmlNode | null;
    outputText: string;
}

export interface ParsedCsv {
    headers: string[];
    rows: Record<string, string | null>[];
}

/** Error returned by the Workday Adaptive Planning XML API. */
export class AdaptiveApiError extends Error {
    public readonly Method: string;
    public readonly MessageKey: string | null;
    public readonly MessageType: string | null;

    constructor(method: string, message: string, messageKey: string | null = null, messageType: string | null = null) {
        super(`Adaptive Planning ${method} failed: ${message}`);
        this.name = 'AdaptiveApiError';
        this.Method = method;
        this.MessageKey = messageKey;
        this.MessageType = messageType;
    }
}

/** Escapes XML special characters for safe interpolation into XML attributes and text nodes. */
export function escapeXml(value: string): string {
    return value
        .replace(/&/g, '&amp;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;');
}

/** Decodes standard XML entities back to plain text. */
export function unescapeXml(value: string): string {
    return value
        .replace(/&quot;/g, '"')
        .replace(/&apos;/g, "'")
        .replace(/&lt;/g, '<')
        .replace(/&gt;/g, '>')
        .replace(/&#(\d+);/g, (_, code: string) => String.fromCharCode(Number(code)))
        .replace(/&#x([0-9a-fA-F]+);/g, (_, hex: string) => String.fromCharCode(parseInt(hex, 16)))
        .replace(/&amp;/g, '&');
}

/** Normalizes Adaptive Planning boolean strings ("1"/"0" and "true"/"false"). */
export function parseAdaptiveBoolean(value: string | null | undefined): boolean | null {
    if (value === null || value === undefined) return null;
    const trimmed = value.trim().toLowerCase();
    if (trimmed === '') return null;
    if (trimmed === '1' || trimmed === 'true') return true;
    if (trimmed === '0' || trimmed === 'false') return false;
    return null;
}

/** Parses an integer string or returns null when empty/invalid. */
export function parseAdaptiveInteger(value: string | null | undefined): number | null {
    if (value === null || value === undefined || value.trim() === '') return null;
    const n = Number(value);
    return Number.isInteger(n) ? n : null;
}

/**
 * Stack-based XML tree parser that preserves recursive nested elements, attributes,
 * text content, and CDATA sections.
 */
export function parseXmlTree(xml: string): XmlNode {
    const virtualRoot: XmlNode = { tag: '#document', attrs: {}, text: '', children: [] };
    const stack: XmlNode[] = [virtualRoot];
    let pos = 0;
    const len = xml.length;

    while (pos < len) {
        const lt = xml.indexOf('<', pos);
        if (lt === -1) {
            const tail = xml.slice(pos);
            if (tail && stack.length > 1) {
                stack[stack.length - 1].text += unescapeXml(tail);
            }
            break;
        }

        if (lt > pos && stack.length > 1) {
            stack[stack.length - 1].text += unescapeXml(xml.slice(pos, lt));
        }

        if (xml.startsWith('<![CDATA[', lt)) {
            const end = xml.indexOf(']]>', lt + 9);
            const cdataEnd = end === -1 ? len : end;
            if (stack.length > 1) {
                stack[stack.length - 1].text += xml.slice(lt + 9, cdataEnd);
            }
            pos = end === -1 ? len : end + 3;
            continue;
        }

        if (xml.startsWith('<!--', lt)) {
            const end = xml.indexOf('-->', lt + 4);
            pos = end === -1 ? len : end + 3;
            continue;
        }

        if (xml.startsWith('<?', lt)) {
            const end = xml.indexOf('?>', lt + 2);
            pos = end === -1 ? len : end + 2;
            continue;
        }

        if (xml.startsWith('<!', lt)) {
            const end = xml.indexOf('>', lt + 2);
            pos = end === -1 ? len : end + 1;
            continue;
        }

        const gt = findTagClose(xml, lt + 1);
        if (gt === -1) break;

        const rawTag = xml.slice(lt + 1, gt).trim();
        pos = gt + 1;

        if (rawTag.startsWith('/')) {
            const closeName = rawTag.slice(1).trim();
            for (let i = stack.length - 1; i >= 1; i--) {
                if (stack[i].tag === closeName) {
                    stack.length = i;
                    break;
                }
            }
            continue;
        }

        const selfClosing = rawTag.endsWith('/');
        const tagBody = selfClosing ? rawTag.slice(0, -1).trim() : rawTag;
        const nameMatch = tagBody.match(/^([A-Za-z_][\w:.-]*)/);
        if (!nameMatch) continue;

        const tag = nameMatch[1];
        const attrPart = tagBody.slice(tag.length);
        const attrs: Record<string, string> = {};
        const attrRe = /([A-Za-z_][\w:.-]*)\s*=\s*(?:"([^"]*)"|'([^']*)')/g;
        let am: RegExpExecArray | null;
        while ((am = attrRe.exec(attrPart)) !== null) {
            attrs[am[1]] = unescapeXml(am[2] ?? am[3] ?? '');
        }

        const node: XmlNode = { tag, attrs, text: '', children: [] };
        stack[stack.length - 1].children.push(node);
        if (!selfClosing) {
            stack.push(node);
        }
    }

    if (virtualRoot.children.length === 0) {
        throw new Error('Empty or invalid XML response');
    }
    return virtualRoot.children[0];
}

function findTagClose(xml: string, start: number): number {
    let quote: string | null = null;
    for (let i = start; i < xml.length; i++) {
        const ch = xml[i];
        if (quote) {
            if (ch === quote) quote = null;
        } else if (ch === '"' || ch === "'") {
            quote = ch;
        } else if (ch === '>') {
            return i;
        }
    }
    return -1;
}

/**
 * Parses an Adaptive Planning XML response, validating both standard (`success="true|false"`)
 * and streaming (bare `<response>`) envelopes.
 */
export function parseAdaptiveResponse(xml: string, method: string): AdaptiveResponse {
    const root = parseXmlTree(xml);
    const messagesNode = root.children.find((c) => c.tag === 'messages');
    const outputNode = root.children.find((c) => c.tag === 'output') ?? null;

    const messageNodes = messagesNode
        ? messagesNode.children.filter((c) => c.tag === 'message' || c.tag === 'msg')
        : [];
    const errorMessage = messageNodes.find(
        (m) =>
            root.attrs.success === 'false' ||
            m.attrs.type?.toUpperCase() === 'ERROR' ||
            (m.attrs.key !== undefined && m.attrs.key !== '') ||
            outputNode === null
    );

    if (root.attrs.success === 'false' || errorMessage) {
        const first = errorMessage ?? messageNodes[0];
        const text = first?.text.trim() || `API call returned success="${root.attrs.success ?? 'false'}"`;
        throw new AdaptiveApiError(method, text, first?.attrs.key ?? null, first?.attrs.type ?? null);
    }

    return {
        root,
        outputNode,
        outputText: outputNode?.text ?? '',
    };
}

/** Returns true when an error indicates the caller lacks permission for an optional Adaptive API method. */
export function isAdaptivePermissionError(err: unknown): boolean {
    if (!(err instanceof AdaptiveApiError)) return false;
    if (err.MessageKey === 'error-authorization-failure') return true;
    return /insufficient permissions|does not have (?:required |any of the required )?permission/i.test(err.message);
}

/** Parses an RFC-4180 CSV payload while preserving raw column headers and values verbatim. */
export function parseCsvRaw(csvText: string): ParsedCsv {
    const trimmed = csvText.replace(/^\uFEFF/, '');
    const matrix: string[][] = [];
    let row: string[] = [];
    let field = '';
    let inQuotes = false;

    for (let i = 0; i < trimmed.length; i++) {
        const ch = trimmed[i];
        if (inQuotes) {
            if (ch === '"') {
                if (trimmed[i + 1] === '"') {
                    field += '"';
                    i++;
                } else {
                    inQuotes = false;
                }
            } else {
                field += ch;
            }
        } else if (ch === '"') {
            inQuotes = true;
        } else if (ch === ',') {
            row.push(field);
            field = '';
        } else if (ch === '\r' || ch === '\n') {
            if (ch === '\r' && trimmed[i + 1] === '\n') i++;
            row.push(field);
            field = '';
            if (row.length > 1 || row[0] !== '') {
                matrix.push(row);
            }
            row = [];
        } else {
            field += ch;
        }
    }

    if (field.length > 0 || row.length > 0) {
        row.push(field);
        if (row.length > 1 || row[0] !== '') {
            matrix.push(row);
        }
    }

    if (matrix.length === 0) {
        return { headers: [], rows: [] };
    }

    const headers = matrix[0].map((h) => h.trim());
    const rows: Record<string, string | null>[] = [];
    for (let r = 1; r < matrix.length; r++) {
        const values = matrix[r];
        const record: Record<string, string | null> = {};
        for (let c = 0; c < headers.length; c++) {
            const rawVal = values[c] ?? '';
            record[headers[c]] = rawVal === '' ? null : rawVal;
        }
        rows.push(record);
    }

    return { headers, rows };
}

/**
 * Joins composite key values on '::' (stripping '|' so MJ's composite PK separator never collides),
 * falling back to a deterministic SHA-256 digest when the joined key exceeds MAX_EXTERNAL_ID_LENGTH.
 */
export function buildExternalID(keyValues: string[]): string {
    const joined = keyValues.map((v) => v.replace(/\|/g, '_')).join('::');
    if (joined.length <= MAX_EXTERNAL_ID_LENGTH) return joined;
    return `ap:${createHash('sha256').update(joined, 'utf8').digest('hex')}`;
}
