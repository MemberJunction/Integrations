#!/usr/bin/env node
/**
 * lint-unbounded-spread.mjs — do not spread an array of records into `push()`.
 *
 * THE BUG CLASS this guards. `target.push(...rows)` passes every row as a function argument, and V8
 * keeps arguments on the stack. Past roughly 100,000 of them the call throws `Maximum call stack size
 * exceeded`. It works in every test and on every small tenant, then fails on the largest one: the sync
 * engine lost every nightly run of a ~126k-contact portal this way (#543, MemberJunction/MJ#5675).
 *
 * THE RULE. `for (const row of rows) target.push(row);` has no limit and reads the same. (`[...a, ...b]`
 * is fine too: an array literal does not pass arguments.)
 *
 * ALLOWED holds the uses where the spread array has a small bound that does not depend on how much data
 * the tenant has — normally one vendor page. Each entry states the bound and the exact number of uses,
 * so a new spread in a listed file still fails, and a removed one must leave the list.
 */
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, dirname, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = dirname(dirname(fileURLToPath(import.meta.url)));
const SKIP_DIRS = new Set(['node_modules', 'dist', '.git', '.github', '.changeset', '.claude', '.turbo', '__tests__', 'scripts', 'migrations', 'migrations-pg']);
const SPREAD_INTO_PUSH = /\.(?:push|unshift)\(\s*\.\.\./g;

const ONE_PAGE = 'one vendor page at a time';
const ALLOWED = {
  'AMS/Impexium/src/ImpexiumConnector.ts': { uses: 1, bound: ONE_PAGE },
  'AMS/MemberSuite/src/MemberSuiteConnector.ts': { uses: 1, bound: ONE_PAGE },
  'AMS/NetForum/src/NetForumConnector.ts': { uses: 1, bound: 'warnings for one object' },
  'AMS/WildApricot/src/WildApricotConnector.ts': { uses: 1, bound: ONE_PAGE },
  'AMS/YourMembership/src/YourMembershipConnector.ts': { uses: 1, bound: 'one concurrency chunk (3 members)' },
  'CRM/NeonCRM/src/NeonCRMConnector.ts': { uses: 2, bound: ONE_PAGE },
  'Events/OpenWater/src/OpenWaterConnector.ts': { uses: 1, bound: ONE_PAGE },
  'Events/Spektrix/src/SpektrixConnector.ts': { uses: 3, bound: 'configured expand names, and warnings' },
  'Finance/Adaptive/src/AdaptiveConnector.ts': { uses: 3, bound: 'discovery samples, and the child accounts of one account' },
  'LMS/PathLMS/src/PathLMSConnector.ts': { uses: 1, bound: 'the children of one node in one page' },
  'LMS/Reach360/src/Reach360Connector.ts': { uses: 1, bound: ONE_PAGE },
  'LMS/Totara/src/TotaraConnector.ts': { uses: 3, bound: 'the records of one web-service response' },
  'Marketing/Informz/src/InformzConnector.ts': { uses: 2, bound: 'one capped date window, and field names' },
  'Marketing/Rasa/src/RasaConnector.ts': { uses: 1, bound: 'the nested values of one record' },
  'Platform/WordPress/src/WordPressConnector.ts': { uses: 1, bound: 'warnings for one fetch' },
  'Shared/IdWindowScan/src/index.ts': { uses: 1, bound: 'the records of a single id' }
};

function findSources(dir, out = []) {
  for (const entry of readdirSync(dir)) {
    if (SKIP_DIRS.has(entry)) continue;
    const p = join(dir, entry);
    if (statSync(p).isDirectory()) findSources(p, out);
    else if (entry.endsWith('.ts') && !entry.endsWith('.test.ts') && !entry.endsWith('.d.ts')) out.push(p);
  }
  return out;
}

const problems = [];
const unseen = new Set(Object.keys(ALLOWED));

for (const file of findSources(ROOT)) {
  const rel = relative(ROOT, file).split('\\').join('/');
  const src = readFileSync(file, 'utf-8');
  const lines = [...src.matchAll(SPREAD_INTO_PUSH)].map((m) => src.slice(0, m.index).split('\n').length);
  const allowed = ALLOWED[rel]?.uses ?? 0;
  if (lines.length > 0) unseen.delete(rel);
  if (lines.length > allowed) {
    problems.push(`${rel}: ${lines.length} spread(s) into push(), ${allowed} allowed (line ${lines.join(', ')})`);
  } else if (lines.length < allowed && lines.length > 0) {
    problems.push(`${rel}: only ${lines.length} of ${allowed} allowed spread(s) remain — lower the number in ALLOWED`);
  }
}
for (const rel of unseen) problems.push(`${rel}: listed in ALLOWED but has no spread into push() — remove the entry`);

if (problems.length === 0) {
  console.log('✓ unbounded-spread gate: no connector spreads an unbounded array into push().');
  process.exit(0);
}

console.error(`\n✗ ${problems.length} problem(s):\n`);
for (const p of problems) console.error(`    ${p}`);
console.error(
  '\n  push(...rows) passes every row as an argument and overflows the stack past ~100,000 of them.\n' +
    '  Fix: for (const row of rows) target.push(row);\n' +
    '  If the array has a small bound that does not grow with the tenant, add it to ALLOWED in this\n' +
    '  script with that bound.'
);
process.exit(1);
