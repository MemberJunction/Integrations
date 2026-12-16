# @memberjunction/connector-higher-logic-thrive-community

## 0.4.0

### Minor Changes

- 244e17b: Live-verified parity fixes for Higher Logic Thrive Community API v2.0:

  - Send direct `HLIAMKey` and `HLPassword` headers for IAM credentials (while retaining `BearerToken` and explicit `Login` modes) and normalize bare custom community domain URLs to `/higherlogic/external/api`.
  - Add a dedicated `Higher Logic Thrive Community` `CredentialType` with `AuthMode`, `BaseURL`, `Region`, `IAMKey`, `IAMPassword`, `Token`, `LoginUsername`, and `LoginPassword` fields (backwards-compatible with `Basic Auth` credentials).
  - Fix null-array envelope handling in `NormalizeResponse`, switch `ResourceLibraryDocuments` to `POST`, pass default `groupingType=most_recent` on `Blogs`, iterate `type=0..5` on `AutomationRuleSchedules`, and query `Active=true/false` on `RegistrantClasses`.
  - Add automatic parent-key fan-out for scoped child objects (`CommunityMembers`, `DiscussionPosts`, `EventRegistrants`, `EventSessions`, `DocumentAttachments`, `Volunteers`, `AutomationRuleContactData` with resumable `fan|` cursor yielding and `maxRecords <= 99`, `Comments`/`BlogComments` with `limit <= 50`, `Ideas`, `IdeaVoters`) plus IAM-key fallbacks for `Contacts` and `Discussions`.
  - Handle write-only (`ExternalActivity`), param-required (`Tags`, `Questions`, `Answers`), and tenant-disabled HTTP 404 modules (`Ideation`) gracefully with explicit `FetchWarning`s.
  - Slice `none`-paged endpoints to honor `BatchSize` (eliminating `CONNECTOR_UNBOUNDED_BATCH`), add `MaxRecordsPerObject` with `HLT_RECORD_LIMIT_REACHED` and orphan-deletion protection, fix missing primary keys on `IdeaVoters` and `RegistrantClasses`, widen 212 non-key `String` fields to `Length = -1` (`NVARCHAR(MAX)`), and ship paired SQL Server and PostgreSQL delta migrations (`V202612161530`).

## 0.3.1

### Patch Changes

- 224b6f5: Wire `1,570` declared DAG-safe scalar `Configuration.ReferencedType` foreign-key relationships (`RelatedIntegrationObjectID` `@lookup` references and `RelatedIntegrationObjectFieldName`) across Salesforce (`1,509`), Fonteva (`56`), OpenWater (`3`), Impexium (`1`), and HigherLogicThriveCommunity (`1`) with paired SQL Server and PostgreSQL delta migrations (`V202611161330`). Migrations match by `(LOWER(Integration.Name), IntegrationObject.Name, IntegrationObjectField.Name)` and backfill `RelatedIntegrationObjectFieldName` when discovery already populated `RelatedIntegrationObjectID`. Also keeps live Salesforce `/describe` discovery DAG-safe (excluding `CreatedById`/`LastModifiedById`, polymorphic multi-target lookups, and multi-object cycle back-edges while preserving self-references, reading per-connection catalog edges via `GetRelatedIntegrationObjectIDs` when available, and handling pre-existing catalog cycles without stripping valid parent edges), clears two invalid SFMC `ReferencedType` metadata hints (`AutomationActivity.Sequence`, `AutomationNotification.Address`) via `JSON_MODIFY`/`jsonb` so other `Configuration` keys stay intact, removes unused legacy `metadata/additionalSchemaInfo.json` slices across 14 connectors, and adds a permanent CI lint gate (`lint:declared-fks`) in `pr.yml` and `release.yml`.

## 0.3.0

### Minor Changes

- 9efbf1e: Add opt-in private social objects (`InboxMessages`, `SentMessages`, `Friends`, `FriendRequests`) to Higher Logic Thrive Community, plus metered migration pacing (`migrationPacing`) and stateful sliding date-window slicing (`WindowCursor`) with adaptive window bisection across all 4 Higher Logic connectors (`HigherLogicThriveCommunity`, `MagnetMail`, `Informz`, and `HigherLogicVanilla`).

### Patch Changes

- Updated dependencies [904cc70]
  - @memberjunction/connector-schema-merge@1.1.1

## 0.2.2

### Patch Changes

- 06b2b4b: Allow MemberJunction 6.x as a peer. Every connector capped its `@memberjunction/*` peers at `<6.0.0`; the ceiling moves to `<7.0.0`, and `mj-app.json.mjVersionRange` moves with it so npm and `mjdev app register` agree. Floors are unchanged, so 5.x hosts are unaffected.

  Why the ceiling is the fix on a 6.x host: pnpm's `auto-install-peers` satisfies an unmet peer range by installing a **second** copy of `@memberjunction/core`, and two copies of core in one process is the failure that surfaces as thousands of unrelated-looking type errors. Business Central hit exactly this and was widened alone (#180, then #208 for the manifest); this brings the other 56 connectors, the two private platform packages, and the shared `connector-id-window-scan` package to the same range, so the duplicate cannot return transitively through a shared dependency either. The scaffolding scripts (`new-connector`, `scaffold-openapps`, `split-into-packages`) now mint `<7.0.0` too, so a new connector does not reintroduce the cap.

  Verified at compile time, not at runtime: all 61 packages in the repo (57 connectors, the two private platform packages, the two shared packages) type-check against `@memberjunction/*@6.1.0-edge.5` — the only 6.x published at the time; there is no stable 6.x yet — with every framework `.d.ts` resolved from the 6.x install and none from 5.x. That check is `npm run check:mj-compat` (`scripts/typecheck-against-mj.mjs`), added with this change so the claim can be re-run against any MJ version. It is API compatibility at the type level; the only runtime evidence on a 6.x host remains the Business Central team's edge deployment.

## 0.2.1

### Patch Changes

- 6ee916d: Relicense to the Business Source License 1.1.

  Metadata and documentation only: the `license` field moves to `BUSL-1.1` and the
  repo gains a LICENSE file. No runtime behaviour, API surface, or dependency
  changes. The bump exists so the new licence metadata reaches npm, since the
  registry shows the licence of the latest published version.

## 0.2.0

### Minor Changes

- 011d3a2: Higher Logic Thrive Community connector published as an Open App.
