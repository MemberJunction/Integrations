# @memberjunction/connector-microsoft-dynamics-365-dataverse

## 1.2.5

### Patch Changes

- 13bf5dd: Cache `PrimaryIdAttribute` from Dataverse `EntityDefinitions` and stamp it as the authoritative primary key on `DiscoverFieldsViaFetch` results (demoting any other sampled column), preventing sampled tables from receiving arbitrary unique columns as their primary key.

## 1.2.4

### Patch Changes

- ae261aa: Protech AMS (UX 365) published as an Open App, and a discovered Dataverse table can finally be read.

  **The Dataverse fix.** A table that arrives through runtime discovery could never be read, only
  enumerated. `ExternalObjectSchema` — the engine type `DiscoverObjects` returns — has no field for an
  API path, so the only name that survives into the IO row is the table's LOGICAL name. Joined onto the
  org root that produces `<EnvironmentUrl>/pa_batchlog`: singular, and missing the `/api/data/<version>/`
  segment entirely. Dataverse answers 404. The connector already selected `EntitySetName` from
  `EntityDefinitions` and filtered on it being present, then discarded it.

  Requests now pass through a repair that rewrites such a path to
  `<EnvironmentUrl>/api/data/<version>/<entityset>`, resolving the set name from `EntityDefinitions`
  rather than appending an "s" — `pa_country` is `pa_countries`. The version segment comes from the
  connection's `ApiBaseUrl`, so a tenant pinned to another `ApiVersion` keeps it.

  It lives in `MakeHTTPRequest` because that is the only hook that is both async and sees every URL:
  the base class's `BuildFullURL` is private, and `BuildPaginatedURL` / `SubstituteIDInPath` are
  synchronous and cannot await the lookup. One place therefore covers read, change-tracking delta and
  all CRUD. The repair is idempotent — anything already under `/api/data/` is returned untouched — so
  `@odata.nextLink` and `@odata.deltaLink` continuations, which come back absolute and versioned, are
  followed verbatim as before.

  Cost is bounded: the lookup is only reached by a path that actually needs repair, the
  `EntityDefinitions` sweep runs at most once per environment and is seeded for free by any describe
  already in flight, and a name the environment does not expose fails loudly with the offending path
  named instead of being re-swept on every request.

  **Why this blocked Protech specifically.** Dataverse has hidden this behind its 592 pre-seeded
  standard tables, whose `APIPath` is absolute in the frozen catalog. Protech declares no catalog at
  all: it is a thin nominal leaf whose entire `pa_*` schema is solution-installed and therefore only
  ever discovered. Every one of its objects took the broken path, which is why live probing found the
  tables and their columns but no rows. The same latent bug affected any customer's own custom tables
  on a plain Dataverse connection.

  **Protech itself** is a 22-line leaf over `DynamicsDataverseConnector` — Entra ID client-credentials
  auth, runtime `EntityDefinitions` discovery, change-tracking incremental sync and OData CRUD are all
  inherited. Its peer ceiling also moves to `<7.0.0`, matching the repo-wide range its parent already
  shipped in 1.2.3; leaving it at `<6.0.0` would have had pnpm's `auto-install-peers` pull a second
  copy of `@memberjunction/core` on a 6.x host.

  Live reads against a real Protech tenant remain unproven — `docs/SUPPORT.md` still records the
  structural tier honestly, and the IP/app-registration access path is unchanged.

## 1.2.3

### Patch Changes

- 06b2b4b: Allow MemberJunction 6.x as a peer. Every connector capped its `@memberjunction/*` peers at `<6.0.0`; the ceiling moves to `<7.0.0`, and `mj-app.json.mjVersionRange` moves with it so npm and `mjdev app register` agree. Floors are unchanged, so 5.x hosts are unaffected.

  Why the ceiling is the fix on a 6.x host: pnpm's `auto-install-peers` satisfies an unmet peer range by installing a **second** copy of `@memberjunction/core`, and two copies of core in one process is the failure that surfaces as thousands of unrelated-looking type errors. Business Central hit exactly this and was widened alone (#180, then #208 for the manifest); this brings the other 56 connectors, the two private platform packages, and the shared `connector-id-window-scan` package to the same range, so the duplicate cannot return transitively through a shared dependency either. The scaffolding scripts (`new-connector`, `scaffold-openapps`, `split-into-packages`) now mint `<7.0.0` too, so a new connector does not reintroduce the cap.

  Verified at compile time, not at runtime: all 61 packages in the repo (57 connectors, the two private platform packages, the two shared packages) type-check against `@memberjunction/*@6.1.0-edge.5` — the only 6.x published at the time; there is no stable 6.x yet — with every framework `.d.ts` resolved from the 6.x install and none from 5.x. That check is `npm run check:mj-compat` (`scripts/typecheck-against-mj.mjs`), added with this change so the claim can be re-run against any MJ version. It is API compatibility at the type level; the only runtime evidence on a 6.x host remains the Business Central team's edge deployment.

## 1.2.2

### Patch Changes

- 6ee916d: Relicense to the Business Source License 1.1.

  Metadata and documentation only: the `license` field moves to `BUSL-1.1` and the
  repo gains a LICENSE file. No runtime behaviour, API surface, or dependency
  changes. The bump exists so the new licence metadata reaches npm, since the
  registry shows the licence of the latest published version.

## 1.2.1

### Patch Changes

- e6976ad: Give the six keyless read-only Dataverse catalog objects their documented primary key, so they stop
  being silently dropped at tenant setup.

  A catalog object with no `IsPrimaryKey` field never becomes an MJ entity at all. `SoftPKClassifier`
  runs a cascade at setup — universal-convention, naming heuristic, statistical and composite inference
  over sample rows, then a one-shot LLM — before a synthetic identity-hash fallback that is **off by
  default**. None of those tiers fires for these six: the naming heuristic matches only
  `<object>Id | <objectSingular>Id | id | uuid | guid`, so `appmoduleroleid`, `indexid`,
  `indexattributeid`, `ribbonmetadatarowid`, `roletemplateprivilegeid` and `dependencyid` all miss. The
  verdict is `Confident=false`, and per the classifier's own contract the pipeline then "leaves the IO
  row PK-less; no `__mj.Entity` is created for it until a PK resolves (the runtime D7 rule)". An
  operator who picks "all objects" during setup gets six rows that never materialize — a quieter
  failure than the writable keyless case, which at least reads green before failing to save.

  Every key here is the vendor's own. Each Dataverse table publishes a `PrimaryIdAttribute` in
  Microsoft's table/entity reference — the column the Web API addresses a single record by — and in all
  six cases that attribute is **already a declared field** on the catalog row, so this only sets the
  `IsPrimaryKey` flag on a column that exists. Nothing is created and nothing is inferred.

  | Object                    | Key                       | Microsoft's `PrimaryIdAttribute`                                                                                                                                                    |
  | ------------------------- | ------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
  | `appmoduleroles`          | `appmoduleroleid`         | `appmoduleroleid`. The sibling `appmoduleroleidunique` is the solution-sync identifier, not the record key — the same pairing Dataverse uses across every solution-component table. |
  | `entityindex`             | `indexid`                 | `indexid`, "Unique identifier of the index id".                                                                                                                                     |
  | `indexattributes`         | `indexattributeid`        | `indexattributeid`, "Unique identifier of the index attribute". The declared `indexid` is the parent FK.                                                                            |
  | `ribbonmetadatatoprocess` | `ribbonmetadatarowid`     | `ribbonmetadatarowid`, "Unique identifier for Ribbon Metadata Instance To Process".                                                                                                 |
  | `roletemplateprivileges`  | `roletemplateprivilegeid` | `roletemplateprivilegeid`, "Unique identifier of the role template privileges". The declared `roletemplateid` and `privilegeid` are the two FKs this intersect row joins.           |
  | `runtimedependency`       | `dependencyid`            | `dependencyid`, "Unique identifier of a dependency".                                                                                                                                |

  Each is independently corroborated **from inside this repository**, without consulting the docs at
  all: the catalog row's own `Description` — written by the connector's live, credentialed
  `EntityDefinitions` discovery against a real org — already spells out `PK <column> (GUID)`, naming
  exactly the column stamped here in all six cases. The catalog has recorded the right key since it was
  seeded; only the `IsPrimaryKey` flag that MJ actually reads was never set.

  **Four sibling objects are deliberately left keyless.** `subscriptionstatisticsoffline`,
  `subscriptionstatisticsoutlook`, `subscriptionsyncentryoffline` and `subscriptionsyncentryoutlook`
  each document `PrimaryIdAttribute = subscriptionid`, which _is_ a declared field — but their own
  column sets show a finer row grain than one row per subscription: the statistics tables declare
  `objecttypecode` SystemRequired alongside it, and the sync-entry tables declare `objectid` and
  `objecttypecode` SystemRequired. Dataverse requires every table to name a `PrimaryIdAttribute`, and
  for these internal offline/Outlook-sync bookkeeping tables it names the leading column of a composite
  key. Stamping `subscriptionid` would hand MJ a key that repeats across rows, collapsing many records
  into one on every sync — a silent data loss strictly worse than the current "no entity". They stay
  keyless until a live round-trip settles the real grain.

  **Why a stamp and not a deprecation.** `DynamicsDataverseConnector.DiscoverObjects` has no baked
  object list: it parses the credentialed `EntityDefinitions` describe endpoint at runtime and
  enumerates "the COMPLETE credentialed gamut (standard + custom + solution-installed)".
  `IntegrationSchemaSync` implements REACTIVATE-on-rediscover, so any `Status` change away from
  `Active` on a table the org still exposes would be flipped straight back on the next discovery. For
  this connector a stamp is the only disposition that holds.

  Nothing else in the 592-object catalog moves and no object ends up with more than one primary key —
  both asserted by the generator that produced the metadata edit and the migration together. Metadata
  and the delta migration move in lockstep in both dialects; the `V202606271409` seed is untouched, so
  no existing UUID is re-minted and no Flyway checksum breaks.

## 1.2.0

### Minor Changes

- 37cfe35: Sample-union discovery for describe-endpoint connectors: each connector wires MJ's existing `DiscoverFieldsViaFetch` sampler into its declared catalog inside `IntrospectSchema`, unioned per object via the shared pure helper `mergeDeclaredWithSampledFields` — real widths and MJ-discovered custom columns land before the first sync (no `nvarchar(255)` overflow / `STRING_OVERFLOW_SKIPPED`). Connectors with no `IntrospectSchema` of their own get the standard `super.IntrospectSchema → sample → merge → return` override; connectors that already own an `IntrospectSchema` (HubSpot, Salesforce, Nimble AMS, YourMembership) are WRAPPED — their existing logic/caching is preserved and the union runs on the built result before return (Fonteva inherits it via Salesforce's `super`).

  The width rule is NEVER-SHRINK: `MaxLength = max(declared, measured)`. It only ever widens, so connectors that already carry real declared widths from their describe API (Salesforce/Fonteva) are never truncated below the real width, while connectors whose declared catalog has no width still adopt MJ's measured value. Connectors add no discovery/merge/sync logic of their own; MJ owns measurement, type/PK inference, persistence and reconcile. `DiscoverFields` is unchanged (no recursion). Schema-less / already-streaming connectors (PropFuel, FileFeed, RelationalDB, MJtoMJ, ORCID) are unaffected.

## 1.1.0

### Minor Changes

- fe75578: Fix the PostgreSQL seed migration so `mj app install` succeeds on PostgreSQL.

  The 1.0.0 PostgreSQL migration (`migrations-pg/*.pg.sql`) was generated with a stale SS→PG converter (CLI 5.36, which predates the boolean SP-argument coercion shipped in 5.40.x). It emitted the integration-catalog `spCreate*` calls with integer `_Clear` flags (`p_<col>_Clear := 1`) against `BOOLEAN` parameters. Because PostgreSQL resolves function overloads by exact argument type and has no implicit `integer → boolean` cast for a named argument, every such call aborted on apply with:

  ```
  ERROR: function __mj.spCreateIntegrationObject(... p_<col>_clear => integer ...) does not exist
  ```

  Regenerated each `.pg.sql` with CLI 5.43.0, which emits native `:= TRUE`/`:= FALSE`. The same regeneration also corrects a second 5.36 defect: identifier-quoting (`."Configuration"`) leaking into string literals inside seeded descriptions and `Configuration` JSON.

  SQL Server migrations (`migrations/*.sql`) are unchanged — this is a PostgreSQL-only fix.

## 1.0.0

### Major Changes

- 50cb849: Initial release: self-contained Open App shipping its Integration metadata (objects + fields) and credential type. Strict-TypeScript build clean.
