---
"@memberjunction/connector-higher-logic-thrive-community": minor
---

Live-verified parity fixes for Higher Logic Thrive Community API v2.0:

- Send direct `HLIAMKey` and `HLPassword` headers for IAM credentials (while retaining `BearerToken` and explicit `Login` modes) and normalize bare custom community domain URLs to `/higherlogic/external/api`.
- Add a dedicated `Higher Logic Thrive Community` `CredentialType` with `AuthMode`, `BaseURL`, `Region`, `IAMKey`, `IAMPassword`, `Token`, `LoginUsername`, and `LoginPassword` fields (backwards-compatible with `Basic Auth` credentials).
- Fix null-array envelope handling in `NormalizeResponse`, switch `ResourceLibraryDocuments` to `POST`, pass default `groupingType=most_recent` on `Blogs`, iterate `type=0..5` on `AutomationRuleSchedules`, and query `Active=true/false` on `RegistrantClasses`.
- Add automatic parent-key fan-out for scoped child objects (`CommunityMembers`, `DiscussionPosts`, `EventRegistrants`, `EventSessions`, `DocumentAttachments`, `Volunteers`, `AutomationRuleContactData` with resumable `fan|` cursor yielding and `maxRecords <= 99`, `Comments`/`BlogComments` with `limit <= 50`, `Ideas`, `IdeaVoters`) plus IAM-key fallbacks for `Contacts` and `Discussions`.
- Handle write-only (`ExternalActivity`), param-required (`Tags`, `Questions`, `Answers`), and tenant-disabled HTTP 404 modules (`Ideation`) gracefully with explicit `FetchWarning`s.
- Slice `none`-paged endpoints to honor `BatchSize` (eliminating `CONNECTOR_UNBOUNDED_BATCH`), add `MaxRecordsPerObject` with `HLT_RECORD_LIMIT_REACHED` and orphan-deletion protection, fix missing primary keys on `IdeaVoters` and `RegistrantClasses`, widen 212 non-key `String` fields to `Length = -1` (`NVARCHAR(MAX)`), and ship paired SQL Server and PostgreSQL delta migrations (`V202612161530`).
