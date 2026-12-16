-- ============================================================================
-- MemberJunction PostgreSQL Migration
-- Platform/HigherLogicThriveCommunity: live-verified parity fixes.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS __mj;
SET search_path TO __mj, public;
SET standard_conforming_strings = on;

INSERT INTO __mj."CredentialType" ("ID", "Name", "Description", "Category", "FieldSchema", "IconClass", "ValidationEndpoint")
SELECT 'C4D8E219-7B3A-4F6E-9A51-2D8F6C4B1E70'::uuid, 'Higher Logic Thrive Community', 'Higher Logic Thrive Community API v2.0 credentials supporting direct IAM headers (HLIAMKey + HLPassword), pre-issued OIDC Bearer tokens, or user Login authentication, plus optional custom community domain BaseURL and Region.', 'Integration', '{"$schema":"http://json-schema.org/draft-07/schema#","type":"object","title":"Higher Logic Thrive Community","description":"Higher Logic Thrive Community API v2.0 credentials. Use IAMHeaders (HLIAMKey + HLPassword) for server-to-server integration keys, BearerToken for pre-issued OIDC access tokens, or Login for user-scoped Authentication/Login.","properties":{"AuthMode":{"type":"string","title":"Authentication Mode","description":"Use IAMHeaders (default) for IAM Key + IAM Password sent directly as HLIAMKey/HLPassword headers, BearerToken for a pre-issued OIDC token, or Login for Authentication/Login.","enum":["IAMHeaders","BearerToken","Login"],"default":"IAMHeaders","isSecret":false,"order":0},"BaseURL":{"type":"string","title":"Community Endpoint URL (Optional)","description":"Custom community domain (e.g., https://communities.yourorg.org — automatically normalized to /higherlogic/external/api) or full API URL. Leave blank to use the regional host.","isSecret":false,"order":1},"Region":{"type":"string","title":"Region","description":"Fixed regional host when BaseURL is blank (US: api.connectedcommunity.org, Canada: api.onlinecommunity.ca).","enum":["US","Canada"],"default":"US","isSecret":false,"order":2},"IAMKey":{"type":"string","title":"IAM Key (HLIAMKey)","description":"Higher Logic tenant IAM Key GUID sent in the HLIAMKey header.","isSecret":false,"order":3},"IAMPassword":{"type":"string","title":"IAM Password (HLPassword)","description":"Higher Logic IAM Password sent in the HLPassword header (IAMHeaders mode).","isSecret":true,"order":4},"Token":{"type":"string","title":"Bearer Token (BearerToken Mode)","description":"Pre-issued OIDC / API access token (skips HLIAMKey/HLPassword headers).","isSecret":true,"order":5},"LoginUsername":{"type":"string","title":"Login Username (Login Mode)","description":"Higher Logic user account username for POST /v2.0/Authentication/Login.","isSecret":false,"order":6},"LoginPassword":{"type":"string","title":"Login Password (Login Mode)","description":"Higher Logic user account password for POST /v2.0/Authentication/Login.","isSecret":true,"order":7}},"anyOf":[{"required":["IAMKey","IAMPassword"]},{"required":["Token"]},{"required":["LoginUsername","LoginPassword"]}]}', 'fa-solid fa-users', NULL
WHERE NOT EXISTS (SELECT 1 FROM __mj."CredentialType" WHERE "ID" = 'C4D8E219-7B3A-4F6E-9A51-2D8F6C4B1E70'::uuid OR "Name" = 'Higher Logic Thrive Community');

UPDATE __mj."Integration"
SET "CredentialTypeID" = (SELECT "ID" FROM __mj."CredentialType" WHERE "Name" = 'Higher Logic Thrive Community' LIMIT 1)
WHERE LOWER("Name") = 'higherlogic-thrive'
  AND EXISTS (SELECT 1 FROM __mj."CredentialType" WHERE "Name" = 'Higher Logic Thrive Community');

UPDATE __mj."IntegrationObject" o
SET "APIPath" = '/v2.0/Communities/GetViewableCommunities'
FROM __mj."Integration" i
WHERE o."IntegrationID" = i."ID" AND LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'Communities';

UPDATE __mj."IntegrationObject" o
SET "APIPath" = '/v2.0/Discussions/GetEligibleDiscussions'
FROM __mj."Integration" i
WHERE o."IntegrationID" = i."ID" AND LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'Discussions';

UPDATE __mj."IntegrationObject" o
SET "APIPath" = '/v2.0/Volunteer/GetVolunteerOpportunityList'
FROM __mj."Integration" i
WHERE o."IntegrationID" = i."ID" AND LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'VolunteerOpportunities';

UPDATE __mj."IntegrationObject" o
SET "APIPath" = '/v2.0/Events/SearchCurrentAndFutureEvents'
FROM __mj."Integration" i
WHERE o."IntegrationID" = i."ID" AND LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'Events';

UPDATE __mj."IntegrationObjectField" f
SET "IsPrimaryKey" = TRUE, "IsUniqueKey" = TRUE, "IsRequired" = TRUE, "AllowsNull" = FALSE
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE f."IntegrationObjectID" = o."ID" AND LOWER(i."Name") = 'higherlogic-thrive'
  AND ((o."Name" = 'IdeaVoters' AND f."Name" = 'IdeationKey')
    OR (o."Name" = 'RegistrantClasses' AND f."Name" = 'RegistrantClassKey'));

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '016F8AA0-0639-4E87-AA54-7DE44C1FBCA8'::uuid, o."ID", 'RegistrantClassName', 'Registrant Class Name', 'String', -1, FALSE, FALSE, FALSE, TRUE, TRUE, 1, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'RegistrantClassName'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '1BCFAF58-A830-4D01-AE34-8A41558074C0'::uuid, o."ID", 'RegistrantClassDescription', 'Registrant Class Description', 'String', -1, FALSE, FALSE, FALSE, TRUE, TRUE, 2, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'RegistrantClassDescription'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '5B55677B-E732-470F-AD86-CD5C7ABE5E37'::uuid, o."ID", 'IsActive', 'Is Active', 'Boolean', NULL, FALSE, FALSE, FALSE, TRUE, TRUE, 3, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'IsActive'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT 'E1BDCBC2-AF89-4435-AA22-6E803AC065F4'::uuid, o."ID", 'IsDefaultMember', 'Is Default Member', 'Boolean', NULL, FALSE, FALSE, FALSE, TRUE, TRUE, 4, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'IsDefaultMember'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '15374218-AF09-4F5F-AE5E-036DAAD0C5CA'::uuid, o."ID", 'IsDefaultNonMember', 'Is Default Non-Member', 'Boolean', NULL, FALSE, FALSE, FALSE, TRUE, TRUE, 5, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'IsDefaultNonMember'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '96A325AE-FBD4-4629-A656-91188A16F29E'::uuid, o."ID", 'Priority', 'Priority', 'Int', NULL, FALSE, FALSE, FALSE, TRUE, TRUE, 6, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'Priority'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '2C583D9E-99FB-4F50-AAB4-BFE40C6E6BDB'::uuid, o."ID", 'SecurityGroupKey', 'Security Group Key', 'String', NULL, FALSE, FALSE, FALSE, TRUE, TRUE, 7, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'SecurityGroupKey'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT 'FB89FC65-D3E8-4BBE-A22B-2FF1CDA2B85F'::uuid, o."ID", 'SecurityGroupName', 'Security Group Name', 'String', -1, FALSE, FALSE, FALSE, TRUE, TRUE, 8, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'SecurityGroupName'
  );

INSERT INTO __mj."IntegrationObjectField" ("ID", "IntegrationObjectID", "Name", "DisplayName", "Type", "Length", "IsPrimaryKey", "IsUniqueKey", "IsRequired", "IsReadOnly", "AllowsNull", "Sequence", "Status")
SELECT '2E2F8069-CC7E-4103-A786-B3822BF88E79'::uuid, o."ID", 'SecurityGroupDescription', 'Security Group Description', 'String', -1, FALSE, FALSE, FALSE, TRUE, TRUE, 9, 'Active'
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE LOWER(i."Name") = 'higherlogic-thrive' AND o."Name" = 'RegistrantClasses'
  AND NOT EXISTS (
    SELECT 1 FROM __mj."IntegrationObjectField" f2
    WHERE f2."IntegrationObjectID" = o."ID" AND f2."Name" = 'SecurityGroupDescription'
  );

UPDATE __mj."IntegrationObjectField" f
SET "Length" = -1
FROM __mj."IntegrationObject" o
INNER JOIN __mj."Integration" i ON i."ID" = o."IntegrationID"
WHERE f."IntegrationObjectID" = o."ID" AND LOWER(i."Name") = 'higherlogic-thrive'
  AND LOWER(f."Type") = 'string'
  AND COALESCE(f."IsPrimaryKey", FALSE) = FALSE
  AND COALESCE(f."IsUniqueKey", FALSE) = FALSE
  AND f."RelatedIntegrationObjectID" IS NULL
  AND f."Name" NOT LIKE '%Key'
  AND f."Name" NOT LIKE '%Code'
  AND f."Name" NOT LIKE '%Id'
  AND f."Name" NOT LIKE '%ID'
  AND (f."Length" IS NULL OR f."Length" <> -1);
