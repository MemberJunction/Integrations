# Adaptive — Supported & Proven

> **Evidence tier:** 🟢 Live-vendor (real API + real account)  ·  **Last verified:** 2026-12-15  ·  **Proof DB(s):** —

> 🟢 **Probed live against `https://api.adaptiveplanning.com/api/v40` with Native Adaptive credentials.**
> Fourteen metadata export endpoints (`exportInstances`, `exportVersions`, `exportAccounts`, `exportLevels`, `exportDimensions`, `exportDimensionFamilies`, `exportAttributes`, `exportActiveCurrencies`, `exportTime`, `exportCalendar`, `exportLocales`, `exportRoles`, `exportGroups`, `exportPermissionSets`) and `exportData` (streaming CSV) were verified live for schema shape, attribute names, recursive nesting, and permission error envelopes. Full MJ database sync row counts have not yet been captured into a proof DB.

## What this connector supports

**22 objects** declared across **173 fields** (source: `metadata/integration/.adaptive.integration.json`), plus dynamic `ModeledSheet:<Name>` objects discovered at runtime via `exportSheets` or explicit connection config. 0 declare a write path; 22 are read-only (pull). 0 declare timestamp watermarks (`AccountData` paginates via `(Version, Account subtree)` cursor).

| Object | Pull | Push (C/U/D) | Incremental |
|---|---|---|---|
| Account | ✓ | — (read-only) | — |
| AccountData | ✓ | — (read-only) | — |
| Attribute | ✓ | — (read-only) | — |
| AttributeValue | ✓ | — (read-only) | — |
| Calendar | ✓ | — (read-only) | — |
| Currency | ✓ | — (read-only) | — |
| Dimension | ✓ | — (read-only) | — |
| DimensionFamily | ✓ | — (read-only) | — |
| DimensionValue | ✓ | — (read-only) | — |
| Group | ✓ | — (read-only) | — |
| Instance | ✓ | — (read-only) | — |
| Level | ✓ | — (read-only) | — |
| LevelAttribute | ✓ | — (read-only) | — |
| Locale | ✓ | — (read-only) | — |
| PermissionSet | ✓ | — (read-only) | — |
| Role | ✓ | — (read-only) | — |
| Sheet | ✓ | — (read-only) | — |
| TimePeriod | ✓ | — (read-only) | — |
| TimeStratum | ✓ | — (read-only) | — |
| TransactionDefinition | ✓ | — (read-only) | — |
| User | ✓ | — (read-only) | — |
| Version | ✓ | — (read-only) | — |

> **"Declares a write path" is a capability declaration, not a proven behaviour.** What has actually
> been executed against a live system is in the next section, and nothing else should be read as proven.

## What is proven

### Pull (read)

- **Live XML API v40 contract and compiled connector verified.** `TestConnection`, `DiscoverObjects`, 14 structural metadata methods, `LevelAttribute` extraction, `AccountData` (`stream="true"` CDATA CSV), and permission-denied warning behavior (`User`, `Sheet`, `TransactionDefinition`) were verified live against a real Adaptive Planning instance (`v40`).
- **46 Vitest unit and behavioral tests** cover recursive XML tree flattening (`Account`, `Level`, `LevelAttribute`, `DimensionValue`, `AttributeValue`, `TimeStratum`, `TimePeriod`), `<standard-sheet>` / `<modeled-sheet>` / `<cube-sheet>` parsing, `<modeled-sheet isGetAllRows="true" includeAllColumns="true">` export requests, stable row-ID enforcement for modeled sheets, fixed-identity `AccountData` `RowKey` generation, non-error keyed warning handling, parent-preserving account subtree expansion (`includeDescendants="false"` on expanded parents), `VERSION_FOLDER` exclusion and invalid-version skip resilience, incomplete-scan signaling (`SourceTotalRecords`) on capped/skipped syncs, stable name/code cursor resume, export/token timeouts without abort retries, `ctx.BatchSize` offset pagination, empty-slice skipping, `P_` identifier prefixing for digit-leading CSV period columns, optional `Accounts`/`MaxRecordsPerObject` subset filtering, `IntrospectSchema` sample-union column discovery, Native credentials, and Workday OAuth 2.0 RS256 JWT Bearer token exchange.
- **Proof DB row counts pending** — local MJ E2E sync verified; proof DB snapshot pending CI capture.

### Push (write / bidirectional)

- **Status: Not supported in v1.** This connector is read-only (Pull).

## Residual gap (honest)

- **Workday OAuth 2.0 JWT Bearer live verification** — covered by RS256 cryptographic + HTTP exchange unit tests; not yet exercised against a live Workday-unified tenant.
- **Permission-gated endpoints (`exportUsers`, `exportSheets`, `exportTransactionDefinition`, `exportConfigurableModelData`)** — authorization error handling verified live; positive responses require a login with `User Admin`, `IMP`/`MOD`, and `MANAGE_TX` roles.
- **Full end-to-end MJ database sync** — proof DB row counts pending first tenant install and sync run.
- **Rate-limit / backoff under load** — not stress-tested.

---

_Capability section derived from `metadata/integration/.adaptive.integration.json` on 2026-12-15._
