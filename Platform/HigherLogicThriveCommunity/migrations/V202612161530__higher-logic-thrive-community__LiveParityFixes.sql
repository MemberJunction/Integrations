-- Platform/HigherLogicThriveCommunity: live-verified parity fixes.
-- 1. Seeds dedicated "Higher Logic Thrive Community" CredentialType and links it to higherlogic-thrive.
-- 2. Updates verified top-level APIPath endpoints (Communities, Discussions, VolunteerOpportunities, Events).
-- 3. Fixes missing primary keys on IdeaVoters and RegistrantClasses and adds live-verified RegistrantClasses fields.
-- 4. Widens non-key String fields to Length = -1 (NVARCHAR(MAX)) to eliminate STRING_OVERFLOW_SKIPPED.

IF NOT EXISTS (SELECT 1 FROM [__mj].[CredentialType] WHERE [ID] = 'C4D8E219-7B3A-4F6E-9A51-2D8F6C4B1E70' OR [Name] = N'Higher Logic Thrive Community')
BEGIN
    INSERT INTO [__mj].[CredentialType] ([ID], [Name], [Description], [Category], [FieldSchema], [IconClass], [ValidationEndpoint])
    VALUES ('C4D8E219-7B3A-4F6E-9A51-2D8F6C4B1E70', N'Higher Logic Thrive Community', N'Higher Logic Thrive Community API v2.0 credentials supporting direct IAM headers (HLIAMKey + HLPassword), pre-issued OIDC Bearer tokens, or user Login authentication, plus optional custom community domain BaseURL and Region.', N'Integration', N'{"$schema":"http://json-schema.org/draft-07/schema#","type":"object","title":"Higher Logic Thrive Community","description":"Higher Logic Thrive Community API v2.0 credentials. Use IAMHeaders (HLIAMKey + HLPassword) for server-to-server integration keys, BearerToken for pre-issued OIDC access tokens, or Login for user-scoped Authentication/Login.","properties":{"AuthMode":{"type":"string","title":"Authentication Mode","description":"Use IAMHeaders (default) for IAM Key + IAM Password sent directly as HLIAMKey/HLPassword headers, BearerToken for a pre-issued OIDC token, or Login for Authentication/Login.","enum":["IAMHeaders","BearerToken","Login"],"default":"IAMHeaders","isSecret":false,"order":0},"BaseURL":{"type":"string","title":"Community Endpoint URL (Optional)","description":"Custom community domain (e.g., https://communities.yourorg.org — automatically normalized to /higherlogic/external/api) or full API URL. Leave blank to use the regional host.","isSecret":false,"order":1},"Region":{"type":"string","title":"Region","description":"Fixed regional host when BaseURL is blank (US: api.connectedcommunity.org, Canada: api.onlinecommunity.ca).","enum":["US","Canada"],"default":"US","isSecret":false,"order":2},"IAMKey":{"type":"string","title":"IAM Key (HLIAMKey)","description":"Higher Logic tenant IAM Key GUID sent in the HLIAMKey header.","isSecret":false,"order":3},"IAMPassword":{"type":"string","title":"IAM Password (HLPassword)","description":"Higher Logic IAM Password sent in the HLPassword header (IAMHeaders mode).","isSecret":true,"order":4},"Token":{"type":"string","title":"Bearer Token (BearerToken Mode)","description":"Pre-issued OIDC / API access token (skips HLIAMKey/HLPassword headers).","isSecret":true,"order":5},"LoginUsername":{"type":"string","title":"Login Username (Login Mode)","description":"Higher Logic user account username for POST /v2.0/Authentication/Login.","isSecret":false,"order":6},"LoginPassword":{"type":"string","title":"Login Password (Login Mode)","description":"Higher Logic user account password for POST /v2.0/Authentication/Login.","isSecret":true,"order":7}},"anyOf":[{"required":["IAMKey","IAMPassword"]},{"required":["Token"]},{"required":["LoginUsername","LoginPassword"]}]}', N'fa-solid fa-users', NULL);
END
GO

UPDATE [__mj].[Integration]
SET [CredentialTypeID] = (SELECT TOP 1 [ID] FROM [__mj].[CredentialType] WHERE [Name] = N'Higher Logic Thrive Community')
WHERE LOWER([Name]) = N'higherlogic-thrive'
  AND EXISTS (SELECT 1 FROM [__mj].[CredentialType] WHERE [Name] = N'Higher Logic Thrive Community');
GO

UPDATE o
SET o.[APIPath] = N'/v2.0/Communities/GetViewableCommunities'
FROM [__mj].[IntegrationObject] o
INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'Communities';
GO

UPDATE o
SET o.[APIPath] = N'/v2.0/Discussions/GetEligibleDiscussions'
FROM [__mj].[IntegrationObject] o
INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'Discussions';
GO

UPDATE o
SET o.[APIPath] = N'/v2.0/Volunteer/GetVolunteerOpportunityList'
FROM [__mj].[IntegrationObject] o
INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'VolunteerOpportunities';
GO

UPDATE o
SET o.[APIPath] = N'/v2.0/Events/SearchCurrentAndFutureEvents'
FROM [__mj].[IntegrationObject] o
INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'Events';
GO

-- Fix missing primary keys on IdeaVoters.IdeationKey and RegistrantClasses.RegistrantClassKey
UPDATE f
SET f.[IsPrimaryKey] = 1, f.[IsUniqueKey] = 1, f.[IsRequired] = 1, f.[AllowsNull] = 0
FROM [__mj].[IntegrationObjectField] f
INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
WHERE LOWER(i.[Name]) = N'higherlogic-thrive'
  AND ((o.[Name] = N'IdeaVoters' AND f.[Name] = N'IdeationKey')
    OR (o.[Name] = N'RegistrantClasses' AND f.[Name] = N'RegistrantClassKey'));
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'RegistrantClassName'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '016F8AA0-0639-4E87-AA54-7DE44C1FBCA8', o.[ID], N'RegistrantClassName', N'Registrant Class Name', N'String', -1, 0, 0, 0, 1, 1, 1, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'RegistrantClassDescription'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '1BCFAF58-A830-4D01-AE34-8A41558074C0', o.[ID], N'RegistrantClassDescription', N'Registrant Class Description', N'String', -1, 0, 0, 0, 1, 1, 2, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'IsActive'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '5B55677B-E732-470F-AD86-CD5C7ABE5E37', o.[ID], N'IsActive', N'Is Active', N'Boolean', NULL, 0, 0, 0, 1, 1, 3, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'IsDefaultMember'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT 'E1BDCBC2-AF89-4435-AA22-6E803AC065F4', o.[ID], N'IsDefaultMember', N'Is Default Member', N'Boolean', NULL, 0, 0, 0, 1, 1, 4, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'IsDefaultNonMember'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '15374218-AF09-4F5F-AE5E-036DAAD0C5CA', o.[ID], N'IsDefaultNonMember', N'Is Default Non-Member', N'Boolean', NULL, 0, 0, 0, 1, 1, 5, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'Priority'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '96A325AE-FBD4-4629-A656-91188A16F29E', o.[ID], N'Priority', N'Priority', N'Int', NULL, 0, 0, 0, 1, 1, 6, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'SecurityGroupKey'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '2C583D9E-99FB-4F50-AAB4-BFE40C6E6BDB', o.[ID], N'SecurityGroupKey', N'Security Group Key', N'String', NULL, 0, 0, 0, 1, 1, 7, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'SecurityGroupName'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT 'FB89FC65-D3E8-4BBE-A22B-2FF1CDA2B85F', o.[ID], N'SecurityGroupName', N'Security Group Name', N'String', -1, 0, 0, 0, 1, 1, 8, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

IF NOT EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObjectField] f
    INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses' AND f.[Name] = N'SecurityGroupDescription'
) AND EXISTS (
    SELECT 1 FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses'
)
BEGIN
    INSERT INTO [__mj].[IntegrationObjectField] ([ID], [IntegrationObjectID], [Name], [DisplayName], [Type], [Length], [IsPrimaryKey], [IsUniqueKey], [IsRequired], [IsReadOnly], [AllowsNull], [Sequence], [Status])
    SELECT '2E2F8069-CC7E-4103-A786-B3822BF88E79', o.[ID], N'SecurityGroupDescription', N'Security Group Description', N'String', -1, 0, 0, 0, 1, 1, 9, N'Active'
    FROM [__mj].[IntegrationObject] o
    INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
    WHERE LOWER(i.[Name]) = N'higherlogic-thrive' AND o.[Name] = N'RegistrantClasses';
END
GO

-- Widen non-key String fields to Length = -1 (NVARCHAR(MAX))
UPDATE f
SET f.[Length] = -1
FROM [__mj].[IntegrationObjectField] f
INNER JOIN [__mj].[IntegrationObject] o ON o.[ID] = f.[IntegrationObjectID]
INNER JOIN [__mj].[Integration] i ON i.[ID] = o.[IntegrationID]
WHERE LOWER(i.[Name]) = N'higherlogic-thrive'
  AND LOWER(f.[Type]) = N'string'
  AND ISNULL(f.[IsPrimaryKey], 0) = 0
  AND ISNULL(f.[IsUniqueKey], 0) = 0
  AND f.[RelatedIntegrationObjectID] IS NULL
  AND f.[Name] NOT LIKE N'%Key'
  AND f.[Name] NOT LIKE N'%Code'
  AND f.[Name] NOT LIKE N'%Id'
  AND f.[Name] NOT LIKE N'%ID'
  AND (f.[Length] IS NULL OR f.[Length] <> -1);
GO
