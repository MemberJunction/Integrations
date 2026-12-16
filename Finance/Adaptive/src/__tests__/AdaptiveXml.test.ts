import { describe, it, expect } from 'vitest';
import {
    escapeXml,
    parseXmlTree,
    parseAdaptiveResponse,
    parseAdaptiveBoolean,
    parseCsvRaw,
    buildExternalID,
    isAdaptivePermissionError,
    AdaptiveApiError,
} from '../AdaptiveXml.js';

describe('AdaptiveXml', () => {
    describe('escapeXml', () => {
        it('escapes XML special characters cleanly', () => {
            expect(escapeXml(`a & b < c > "d" 'e'`)).toBe('a &amp; b &lt; c &gt; &quot;d&quot; &apos;e&apos;');
        });
    });

    describe('parseAdaptiveBoolean', () => {
        it('normalizes both 1/0 and true/false encodings', () => {
            expect(parseAdaptiveBoolean('1')).toBe(true);
            expect(parseAdaptiveBoolean('true')).toBe(true);
            expect(parseAdaptiveBoolean('TRUE')).toBe(true);
            expect(parseAdaptiveBoolean('0')).toBe(false);
            expect(parseAdaptiveBoolean('false')).toBe(false);
            expect(parseAdaptiveBoolean('FALSE')).toBe(false);
            expect(parseAdaptiveBoolean('')).toBeNull();
            expect(parseAdaptiveBoolean(undefined)).toBeNull();
        });
    });

    describe('parseXmlTree', () => {
        it('parses deeply nested recursive accounts with parent relationships intact', () => {
            const xml = `<?xml version="1.0" encoding="UTF-8"?>
<response success="true">
  <output>
    <accounts seqNo="42">
      <account id="1" code="REV" name="Revenue &amp; Sales" isGroup="1">
        <account id="2" code="4000" name="Product Revenue" isGroup="0">
          <account id="3" code="4010" name="SaaS Subscriptions" isGroup="0"/>
        </account>
      </account>
    </accounts>
  </output>
</response>`;
            const root = parseXmlTree(xml);
            expect(root.tag).toBe('response');
            const accounts = root.children[0].children[0];
            expect(accounts.tag).toBe('accounts');
            expect(accounts.attrs.seqNo).toBe('42');
            const rev = accounts.children[0];
            expect(rev.attrs.id).toBe('1');
            expect(rev.attrs.name).toBe('Revenue & Sales');
            const prod = rev.children[0];
            expect(prod.attrs.id).toBe('2');
            const saas = prod.children[0];
            expect(saas.attrs.id).toBe('3');
            expect(saas.children).toHaveLength(0);
        });

        it('parses recursive levels with embedded attributes elements', () => {
            const xml = `<?xml version="1.0" encoding="UTF-8"?>
<response success="true">
  <output>
    <levels seqNo="10">
      <level id="10" name="Total Company" currency="USD" hasChildren="1">
        <attributes>
          <attribute attributeId="5" name="Region" valueId="50" value="Global"/>
        </attributes>
        <level id="11" name="US East" currency="USD" hasChildren="0">
          <attributes>
            <attribute attributeId="5" name="Region" valueId="51" value="North America"/>
          </attributes>
        </level>
      </level>
    </levels>
  </output>
</response>`;
            const root = parseXmlTree(xml);
            const totalCo = root.children[0].children[0].children[0];
            expect(totalCo.tag).toBe('level');
            expect(totalCo.attrs.id).toBe('10');
            const attrsNode = totalCo.children.find((c) => c.tag === 'attributes');
            expect(attrsNode?.children[0].attrs.value).toBe('Global');
            const childLevel = totalCo.children.find((c) => c.tag === 'level');
            expect(childLevel?.attrs.id).toBe('11');
        });
    });

    describe('parseAdaptiveResponse', () => {
        it('accepts bare <response> streaming envelope with CDATA CSV output', () => {
            const xml = `<?xml version="1.0" encoding="UTF-8"?>
<response>
  <output><![CDATA[Account Name,Account Code,Level Name,04/2021,05/2021
"Product Revenue","4000","US Sales",1000.5,2000.25]]></output>
</response>`;
            const parsed = parseAdaptiveResponse(xml, 'exportData');
            expect(parsed.outputText).toContain('Account Name,Account Code');
        });

        it('throws AdaptiveApiError on streaming <response> error without success attribute', () => {
            const xml = `<?xml version="1.0" encoding="UTF-8"?>
<response>
  <messages>
    <message key="exception-caught">Caught Exception: Empty account list not supported for v39 and beyond</message>
  </messages>
</response>`;
            expect(() => parseAdaptiveResponse(xml, 'exportData')).toThrow(AdaptiveApiError);
            try {
                parseAdaptiveResponse(xml, 'exportData');
            } catch (err) {
                expect(err).toBeInstanceOf(AdaptiveApiError);
                expect((err as AdaptiveApiError).MessageKey).toBe('exception-caught');
                expect(isAdaptivePermissionError(err)).toBe(false);
            }
        });

        it('detects authorization and permission errors cleanly', () => {
            const authFailureXml = `<response success="false"><messages><message key="error-authorization-failure">User does not have required permission for exportSheets API.</message></messages></response>`;
            try {
                parseAdaptiveResponse(authFailureXml, 'exportSheets');
                expect.unreachable('should have thrown');
            } catch (err) {
                expect(err).toBeInstanceOf(AdaptiveApiError);
                expect(isAdaptivePermissionError(err)).toBe(true);
            }

            const userAdminXml = `<response success="false"><messages><message key="exception-caught">Caught Exception: Insufficient permissions: this API requires User Admin permission</message></messages></response>`;
            try {
                parseAdaptiveResponse(userAdminXml, 'exportUsers');
                expect.unreachable('should have thrown');
            } catch (err) {
                expect(isAdaptivePermissionError(err)).toBe(true);
            }

            const modelPermXml = `<response success="false"><messages><message type="ERROR">User does not have permission to export model</message></messages></response>`;
            try {
                parseAdaptiveResponse(modelPermXml, 'exportModeledSheet');
                expect.unreachable('should have thrown');
            } catch (err) {
                expect(isAdaptivePermissionError(err)).toBe(true);
            }
        });

        it('does not throw on non-error keyed warning messages when success="true" and output is present', () => {
            const xml = `<?xml version="1.0" encoding="UTF-8"?>
<response success="true">
  <messages>
    <message key="warn-partial-info" type="WARNING">Non-fatal export notice</message>
  </messages>
  <output><instances><instance code="MAIN" name="Acme"/></instances></output>
</response>`;
            const parsed = parseAdaptiveResponse(xml, 'exportInstances');
            expect(parsed.outputNode).not.toBeNull();
        });
    });

    describe('parseCsvRaw', () => {
        it('parses RFC-4180 CSV preserving raw headers and column values without unpivoting', () => {
            const csv = `Account Name,Account Code,Level Name,04/2021,05/2021\r\n"Revenue, ""Core""","4000","US Sales",1234.50,\r\n"COGS","5000","US Sales",-400,500.25`;
            const { headers, rows } = parseCsvRaw(csv);
            expect(headers).toEqual(['Account Name', 'Account Code', 'Level Name', '04/2021', '05/2021']);
            expect(rows).toHaveLength(2);
            expect(rows[0]).toEqual({
                'Account Name': 'Revenue, "Core"',
                'Account Code': '4000',
                'Level Name': 'US Sales',
                '04/2021': '1234.50',
                '05/2021': null,
            });
            expect(rows[1]['04/2021']).toBe('-400');
            expect(rows[1]['05/2021']).toBe('500.25');
        });
    });

    describe('buildExternalID', () => {
        it('joins short key tuples without pipe characters and hashes keys above 400 chars', () => {
            const key = buildExternalID(['Actuals', '4000', 'US | Sales']);
            expect(key).not.toContain('|');
            expect(key).toBe('Actuals::4000::US _ Sales');
            const longKey = buildExternalID(['Actuals', 'x'.repeat(500)]);
            expect(longKey.startsWith('ap:')).toBe(true);
            expect(longKey.length).toBeLessThanOrEqual(400);
            expect(buildExternalID(['Actuals', 'x'.repeat(500)])).toBe(longKey);
        });
    });
});
