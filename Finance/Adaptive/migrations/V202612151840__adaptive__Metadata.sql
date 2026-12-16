-- Adaptive Connector — connector metadata seed
-- Seeds the core __mj integration catalog (CredentialType / Integration / IntegrationObject / IntegrationObjectField).
-- Generated from Finance/Adaptive/metadata and AdaptiveCatalog.ts.

-- Save MJ: Credential Types (core SP call only)
DECLARE @ID_ad350bc1 UNIQUEIDENTIFIER,
@Name_ad350bc1 NVARCHAR(100),
@Description_ad350bc1 NVARCHAR(MAX),
@Category_ad350bc1 NVARCHAR(50),
@FieldSchema_ad350bc1 NVARCHAR(MAX),
@IconClass_ad350bc1 NVARCHAR(100),
@ValidationEndpoint_ad350bc1 NVARCHAR(500)
SET
  @ID_ad350bc1 = '4A91B62E-8C43-4F7D-A219-5E7B8C3D1F40'
SET
  @Name_ad350bc1 = N'Adaptive'
SET
  @Description_ad350bc1 = N'Workday Adaptive Planning XML Web Services API credentials supporting both Native login/password and Workday OAuth 2.0 JWT Bearer Grant authentication.'
SET
  @Category_ad350bc1 = N'Integration'
SET
  @FieldSchema_ad350bc1 = N'{"$schema":"http://json-schema.org/draft-07/schema#","type":"object","title":"Workday Adaptive Planning","description":"Workday Adaptive Planning XML Web Services API credentials. Supports both Native Adaptive credentials (Login + Password) and Workday OAuth 2.0 JWT Bearer Grant (WorkdayTokenUrl + WorkdayPlanningApiUrl + ClientId + Username + PrivateKeyPem).","properties":{"AuthMode":{"type":"string","title":"Authentication Mode","description":"Use ''Native'' for standalone Adaptive Planning login/password accounts or ''WorkdayJWT'' for Workday-unified OAuth 2.0 JWT Bearer tenants.","enum":["Native","WorkdayJWT"],"default":"Native","isSecret":false,"order":0},"ApiEndpoint":{"type":"string","title":"XML API Endpoint","description":"Regional Workday Adaptive Planning XML Web Services endpoint (US default: https://api.adaptiveplanning.com/api/v40; EU: https://api.adaptiveplanning.eu/api/v40; SG: https://sgapi.adaptiveplanning.com/api/v40).","default":"https://api.adaptiveplanning.com/api/v40","isSecret":false,"order":1},"InstanceCode":{"type":"string","title":"Instance Code (Optional)","description":"Target instance code from Administration > General Setup > Code. Leave blank to use the user''s default instance.","isSecret":false,"order":2},"Login":{"type":"string","title":"Login (Native Mode)","description":"Dedicated Adaptive Planning integration user email/login (required when AuthMode is Native).","isSecret":false,"order":3},"Password":{"type":"string","title":"Password (Native Mode)","description":"Password for the Adaptive Planning integration user (required when AuthMode is Native).","isSecret":true,"order":4},"WorkdayTokenUrl":{"type":"string","title":"Workday OAuth Token URL (WorkdayJWT Mode)","description":"Workday OAuth 2.0 token endpoint (e.g., https://{host}/ccx/oauth2/{tenant}/token).","isSecret":false,"order":5},"WorkdayPlanningApiUrl":{"type":"string","title":"Workday Adaptive Token URL (WorkdayJWT Mode)","description":"Workday planning API token endpoint (e.g., https://{host}/ccx/api/planning/v1/{tenant}/adaptiveAPIAccessToken).","isSecret":false,"order":6},"ClientId":{"type":"string","title":"API Client ID (WorkdayJWT Mode)","description":"Client ID of the Workday API Client configured with JWT Bearer Grant and Adaptive Planning scope.","isSecret":false,"order":7},"Username":{"type":"string","title":"Integration System User (WorkdayJWT Mode)","description":"Workday ISU username placed in the JWT ''sub'' claim.","isSecret":false,"order":8},"PrivateKeyPem":{"type":"string","title":"X.509 Private Key PEM (WorkdayJWT Mode)","description":"PEM-encoded RSA private key matching the X.509 certificate uploaded to the Workday API Client.","isSecret":true,"format":"password","order":9},"Locale":{"type":"string","title":"Locale (Optional)","description":"Optional Adaptive API locale code (e.g., en_US).","isSecret":false,"order":10}},"anyOf":[{"required":["Login","Password"]},{"required":["WorkdayTokenUrl","WorkdayPlanningApiUrl","ClientId","Username","PrivateKeyPem"]}]}'
SET
  @IconClass_ad350bc1 = N'fa-solid fa-chart-line'
EXEC [__mj].spCreateCredentialType @ID = @ID_ad350bc1,
  @Name = @Name_ad350bc1,
  @Description = @Description_ad350bc1,
  @Category = @Category_ad350bc1,
  @FieldSchema = @FieldSchema_ad350bc1,
  @IconClass = @IconClass_ad350bc1,
  @ValidationEndpoint = @ValidationEndpoint_ad350bc1,
  @ValidationEndpoint_Clear = 1;

GO

-- Save MJ: Integrations (core SP call only)
DECLARE @Name_65e279f6 NVARCHAR(100),
@Description_65e279f6 NVARCHAR(255),
@NavigationBaseURL_65e279f6 NVARCHAR(500),
@ClassName_65e279f6 NVARCHAR(100),
@ImportPath_65e279f6 NVARCHAR(100),
@BatchMaxRequestCount_65e279f6 INT,
@BatchRequestWaitTime_65e279f6 INT,
@ID_65e279f6 UNIQUEIDENTIFIER,
@CredentialTypeID_65e279f6 UNIQUEIDENTIFIER,
@Icon_65e279f6 NVARCHAR(MAX),
@Configuration_65e279f6 NVARCHAR(MAX)
SET
  @Name_65e279f6 = N'Adaptive'
SET
  @Description_65e279f6 = N'Workday Adaptive Planning FP&A connector (XML Web Services API v40). Read-only sync of versions, accounts, levels, level attributes, dimensions, attributes, currencies, calendars, time periods, security roles, raw AccountData, and modeled sheets.'
SET
  @NavigationBaseURL_65e279f6 = N'https://login.adaptiveplanning.com'
SET
  @ClassName_65e279f6 = N'@memberjunction/connector-adaptive'
SET
  @ImportPath_65e279f6 = N'@memberjunction/connector-adaptive'
SET
  @BatchMaxRequestCount_65e279f6 = -1
SET
  @BatchRequestWaitTime_65e279f6 = -1
SET
  @ID_65e279f6 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @CredentialTypeID_65e279f6 = '4A91B62E-8C43-4F7D-A219-5E7B8C3D1F40'
SET
  @Icon_65e279f6 = N'fa-solid fa-chart-line'
SET
  @Configuration_65e279f6 = N'{"DeclaredAgainst":{"sourceUrl":"https://doc.workday.com/en-us/adaptive-planning.html","apiVersion":"v40","accessedAt":"2026-12-15","liveProbedAt":"2026-12-15","note":"Catalog attributes and exportData CSV shape verified live against https://api.adaptiveplanning.com/api/v40 on 2026-12-15."},"AuthFlow":"native-xml-or-workday-jwt","DefaultSyncDirection":"Pull","WriteCapability":{"supported":false},"DiscoveryIsAuthoritative":false}'
EXEC [__mj].spCreateIntegration @Name = @Name_65e279f6,
  @Description = @Description_65e279f6,
  @NavigationBaseURL = @NavigationBaseURL_65e279f6,
  @ClassName = @ClassName_65e279f6,
  @ImportPath = @ImportPath_65e279f6,
  @BatchMaxRequestCount = @BatchMaxRequestCount_65e279f6,
  @BatchRequestWaitTime = @BatchRequestWaitTime_65e279f6,
  @ID = @ID_65e279f6,
  @CredentialTypeID = @CredentialTypeID_65e279f6,
  @Icon = @Icon_65e279f6,
  @Configuration = @Configuration_65e279f6;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_3c86e829 UNIQUEIDENTIFIER,
@IntegrationID_3c86e829 UNIQUEIDENTIFIER,
@Name_3c86e829 NVARCHAR(255),
@DisplayName_3c86e829 NVARCHAR(255),
@Description_3c86e829 NVARCHAR(MAX),
@Category_3c86e829 NVARCHAR(100),
@APIPath_3c86e829 NVARCHAR(500),
@ResponseDataKey_3c86e829 NVARCHAR(255),
@DefaultPageSize_3c86e829 INT,
@SupportsPagination_3c86e829 BIT,
@PaginationType_3c86e829 NVARCHAR(20),
@SupportsIncrementalSync_3c86e829 BIT,
@SupportsWrite_3c86e829 BIT,
@DefaultQueryParams_3c86e829 NVARCHAR(MAX),
@Configuration_3c86e829 NVARCHAR(MAX),
@Sequence_3c86e829 INT,
@Status_3c86e829 NVARCHAR(25),
@WriteAPIPath_3c86e829 NVARCHAR(500),
@WriteMethod_3c86e829 NVARCHAR(10),
@DeleteMethod_3c86e829 NVARCHAR(10),
@IsCustom_3c86e829 BIT,
@CreateAPIPath_3c86e829 NVARCHAR(MAX),
@CreateMethod_3c86e829 NVARCHAR(20),
@CreateBodyShape_3c86e829 NVARCHAR(50),
@CreateBodyKey_3c86e829 NVARCHAR(100),
@CreateIDLocation_3c86e829 NVARCHAR(20),
@UpdateAPIPath_3c86e829 NVARCHAR(MAX),
@UpdateMethod_3c86e829 NVARCHAR(20),
@UpdateBodyShape_3c86e829 NVARCHAR(50),
@UpdateBodyKey_3c86e829 NVARCHAR(100),
@UpdateIDLocation_3c86e829 NVARCHAR(20),
@DeleteAPIPath_3c86e829 NVARCHAR(MAX),
@DeleteIDLocation_3c86e829 NVARCHAR(20),
@IncrementalWatermarkField_3c86e829 NVARCHAR(255),
@MetadataSource_3c86e829 NVARCHAR(20),
@SupportsCreate_3c86e829 BIT,
@SupportsUpdate_3c86e829 BIT,
@SupportsDelete_3c86e829 BIT,
@SyncStrategy_3c86e829 NVARCHAR(50),
@ContentHashApplicable_3c86e829 BIT,
@StableOrderingKey_3c86e829 NVARCHAR(255)
SET
  @ID_3c86e829 = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @IntegrationID_3c86e829 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_3c86e829 = N'Instance'
SET
  @DisplayName_3c86e829 = N'Instance'
SET
  @Description_3c86e829 = N'Workday Adaptive Planning instances accessible to the API credential.'
SET
  @Category_3c86e829 = N'System'
SET
  @APIPath_3c86e829 = N'/api/v40#exportInstances'
SET
  @DefaultPageSize_3c86e829 = 100
SET
  @SupportsPagination_3c86e829 = 0
SET
  @PaginationType_3c86e829 = N'None'
SET
  @SupportsIncrementalSync_3c86e829 = 0
SET
  @SupportsWrite_3c86e829 = 0
SET
  @Sequence_3c86e829 = 1
SET
  @Status_3c86e829 = N'Active'
SET
  @WriteMethod_3c86e829 = N'POST'
SET
  @DeleteMethod_3c86e829 = N'DELETE'
SET
  @IsCustom_3c86e829 = 0
SET
  @MetadataSource_3c86e829 = N'Declared'
SET
  @SupportsCreate_3c86e829 = 0
SET
  @SupportsUpdate_3c86e829 = 0
SET
  @SupportsDelete_3c86e829 = 0
SET
  @ContentHashApplicable_3c86e829 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_3c86e829,
  @IntegrationID = @IntegrationID_3c86e829,
  @Name = @Name_3c86e829,
  @DisplayName = @DisplayName_3c86e829,
  @Description = @Description_3c86e829,
  @Category = @Category_3c86e829,
  @APIPath = @APIPath_3c86e829,
  @ResponseDataKey = @ResponseDataKey_3c86e829,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_3c86e829,
  @SupportsPagination = @SupportsPagination_3c86e829,
  @PaginationType = @PaginationType_3c86e829,
  @SupportsIncrementalSync = @SupportsIncrementalSync_3c86e829,
  @SupportsWrite = @SupportsWrite_3c86e829,
  @DefaultQueryParams = @DefaultQueryParams_3c86e829,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_3c86e829,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_3c86e829,
  @Status = @Status_3c86e829,
  @WriteAPIPath = @WriteAPIPath_3c86e829,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_3c86e829,
  @DeleteMethod = @DeleteMethod_3c86e829,
  @IsCustom = @IsCustom_3c86e829,
  @CreateAPIPath = @CreateAPIPath_3c86e829,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_3c86e829,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_3c86e829,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_3c86e829,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_3c86e829,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_3c86e829,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_3c86e829,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_3c86e829,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_3c86e829,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_3c86e829,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_3c86e829,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_3c86e829,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_3c86e829,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_3c86e829,
  @SupportsCreate = @SupportsCreate_3c86e829,
  @SupportsUpdate = @SupportsUpdate_3c86e829,
  @SupportsDelete = @SupportsDelete_3c86e829,
  @SyncStrategy = @SyncStrategy_3c86e829,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_3c86e829,
  @StableOrderingKey = @StableOrderingKey_3c86e829,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_8e590956 UNIQUEIDENTIFIER,
@IntegrationID_8e590956 UNIQUEIDENTIFIER,
@Name_8e590956 NVARCHAR(255),
@DisplayName_8e590956 NVARCHAR(255),
@Description_8e590956 NVARCHAR(MAX),
@Category_8e590956 NVARCHAR(100),
@APIPath_8e590956 NVARCHAR(500),
@ResponseDataKey_8e590956 NVARCHAR(255),
@DefaultPageSize_8e590956 INT,
@SupportsPagination_8e590956 BIT,
@PaginationType_8e590956 NVARCHAR(20),
@SupportsIncrementalSync_8e590956 BIT,
@SupportsWrite_8e590956 BIT,
@DefaultQueryParams_8e590956 NVARCHAR(MAX),
@Configuration_8e590956 NVARCHAR(MAX),
@Sequence_8e590956 INT,
@Status_8e590956 NVARCHAR(25),
@WriteAPIPath_8e590956 NVARCHAR(500),
@WriteMethod_8e590956 NVARCHAR(10),
@DeleteMethod_8e590956 NVARCHAR(10),
@IsCustom_8e590956 BIT,
@CreateAPIPath_8e590956 NVARCHAR(MAX),
@CreateMethod_8e590956 NVARCHAR(20),
@CreateBodyShape_8e590956 NVARCHAR(50),
@CreateBodyKey_8e590956 NVARCHAR(100),
@CreateIDLocation_8e590956 NVARCHAR(20),
@UpdateAPIPath_8e590956 NVARCHAR(MAX),
@UpdateMethod_8e590956 NVARCHAR(20),
@UpdateBodyShape_8e590956 NVARCHAR(50),
@UpdateBodyKey_8e590956 NVARCHAR(100),
@UpdateIDLocation_8e590956 NVARCHAR(20),
@DeleteAPIPath_8e590956 NVARCHAR(MAX),
@DeleteIDLocation_8e590956 NVARCHAR(20),
@IncrementalWatermarkField_8e590956 NVARCHAR(255),
@MetadataSource_8e590956 NVARCHAR(20),
@SupportsCreate_8e590956 BIT,
@SupportsUpdate_8e590956 BIT,
@SupportsDelete_8e590956 BIT,
@SyncStrategy_8e590956 NVARCHAR(50),
@ContentHashApplicable_8e590956 BIT,
@StableOrderingKey_8e590956 NVARCHAR(255)
SET
  @ID_8e590956 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @IntegrationID_8e590956 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_8e590956 = N'Version'
SET
  @DisplayName_8e590956 = N'Version'
SET
  @Description_8e590956 = N'Actuals, budgets, forecasts, and sub-versions defined in Adaptive Planning.'
SET
  @Category_8e590956 = N'Planning Structure'
SET
  @APIPath_8e590956 = N'/api/v40#exportVersions'
SET
  @DefaultPageSize_8e590956 = 100
SET
  @SupportsPagination_8e590956 = 0
SET
  @PaginationType_8e590956 = N'None'
SET
  @SupportsIncrementalSync_8e590956 = 0
SET
  @SupportsWrite_8e590956 = 0
SET
  @Sequence_8e590956 = 2
SET
  @Status_8e590956 = N'Active'
SET
  @WriteMethod_8e590956 = N'POST'
SET
  @DeleteMethod_8e590956 = N'DELETE'
SET
  @IsCustom_8e590956 = 0
SET
  @MetadataSource_8e590956 = N'Declared'
SET
  @SupportsCreate_8e590956 = 0
SET
  @SupportsUpdate_8e590956 = 0
SET
  @SupportsDelete_8e590956 = 0
SET
  @ContentHashApplicable_8e590956 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_8e590956,
  @IntegrationID = @IntegrationID_8e590956,
  @Name = @Name_8e590956,
  @DisplayName = @DisplayName_8e590956,
  @Description = @Description_8e590956,
  @Category = @Category_8e590956,
  @APIPath = @APIPath_8e590956,
  @ResponseDataKey = @ResponseDataKey_8e590956,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_8e590956,
  @SupportsPagination = @SupportsPagination_8e590956,
  @PaginationType = @PaginationType_8e590956,
  @SupportsIncrementalSync = @SupportsIncrementalSync_8e590956,
  @SupportsWrite = @SupportsWrite_8e590956,
  @DefaultQueryParams = @DefaultQueryParams_8e590956,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_8e590956,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_8e590956,
  @Status = @Status_8e590956,
  @WriteAPIPath = @WriteAPIPath_8e590956,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_8e590956,
  @DeleteMethod = @DeleteMethod_8e590956,
  @IsCustom = @IsCustom_8e590956,
  @CreateAPIPath = @CreateAPIPath_8e590956,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_8e590956,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_8e590956,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_8e590956,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_8e590956,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_8e590956,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_8e590956,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_8e590956,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_8e590956,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_8e590956,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_8e590956,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_8e590956,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_8e590956,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_8e590956,
  @SupportsCreate = @SupportsCreate_8e590956,
  @SupportsUpdate = @SupportsUpdate_8e590956,
  @SupportsDelete = @SupportsDelete_8e590956,
  @SyncStrategy = @SyncStrategy_8e590956,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_8e590956,
  @StableOrderingKey = @StableOrderingKey_8e590956,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_99ccfc0c UNIQUEIDENTIFIER,
@IntegrationID_99ccfc0c UNIQUEIDENTIFIER,
@Name_99ccfc0c NVARCHAR(255),
@DisplayName_99ccfc0c NVARCHAR(255),
@Description_99ccfc0c NVARCHAR(MAX),
@Category_99ccfc0c NVARCHAR(100),
@APIPath_99ccfc0c NVARCHAR(500),
@ResponseDataKey_99ccfc0c NVARCHAR(255),
@DefaultPageSize_99ccfc0c INT,
@SupportsPagination_99ccfc0c BIT,
@PaginationType_99ccfc0c NVARCHAR(20),
@SupportsIncrementalSync_99ccfc0c BIT,
@SupportsWrite_99ccfc0c BIT,
@DefaultQueryParams_99ccfc0c NVARCHAR(MAX),
@Configuration_99ccfc0c NVARCHAR(MAX),
@Sequence_99ccfc0c INT,
@Status_99ccfc0c NVARCHAR(25),
@WriteAPIPath_99ccfc0c NVARCHAR(500),
@WriteMethod_99ccfc0c NVARCHAR(10),
@DeleteMethod_99ccfc0c NVARCHAR(10),
@IsCustom_99ccfc0c BIT,
@CreateAPIPath_99ccfc0c NVARCHAR(MAX),
@CreateMethod_99ccfc0c NVARCHAR(20),
@CreateBodyShape_99ccfc0c NVARCHAR(50),
@CreateBodyKey_99ccfc0c NVARCHAR(100),
@CreateIDLocation_99ccfc0c NVARCHAR(20),
@UpdateAPIPath_99ccfc0c NVARCHAR(MAX),
@UpdateMethod_99ccfc0c NVARCHAR(20),
@UpdateBodyShape_99ccfc0c NVARCHAR(50),
@UpdateBodyKey_99ccfc0c NVARCHAR(100),
@UpdateIDLocation_99ccfc0c NVARCHAR(20),
@DeleteAPIPath_99ccfc0c NVARCHAR(MAX),
@DeleteIDLocation_99ccfc0c NVARCHAR(20),
@IncrementalWatermarkField_99ccfc0c NVARCHAR(255),
@MetadataSource_99ccfc0c NVARCHAR(20),
@SupportsCreate_99ccfc0c BIT,
@SupportsUpdate_99ccfc0c BIT,
@SupportsDelete_99ccfc0c BIT,
@SyncStrategy_99ccfc0c NVARCHAR(50),
@ContentHashApplicable_99ccfc0c BIT,
@StableOrderingKey_99ccfc0c NVARCHAR(255)
SET
  @ID_99ccfc0c = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @IntegrationID_99ccfc0c = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_99ccfc0c = N'Account'
SET
  @DisplayName_99ccfc0c = N'Account'
SET
  @Description_99ccfc0c = N'Chart of accounts hierarchy (GL, custom, cube, modeled, metric, and assumption accounts).'
SET
  @Category_99ccfc0c = N'Planning Structure'
SET
  @APIPath_99ccfc0c = N'/api/v40#exportAccounts'
SET
  @DefaultPageSize_99ccfc0c = 100
SET
  @SupportsPagination_99ccfc0c = 0
SET
  @PaginationType_99ccfc0c = N'None'
SET
  @SupportsIncrementalSync_99ccfc0c = 0
SET
  @SupportsWrite_99ccfc0c = 0
SET
  @Sequence_99ccfc0c = 3
SET
  @Status_99ccfc0c = N'Active'
SET
  @WriteMethod_99ccfc0c = N'POST'
SET
  @DeleteMethod_99ccfc0c = N'DELETE'
SET
  @IsCustom_99ccfc0c = 0
SET
  @MetadataSource_99ccfc0c = N'Declared'
SET
  @SupportsCreate_99ccfc0c = 0
SET
  @SupportsUpdate_99ccfc0c = 0
SET
  @SupportsDelete_99ccfc0c = 0
SET
  @ContentHashApplicable_99ccfc0c = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_99ccfc0c,
  @IntegrationID = @IntegrationID_99ccfc0c,
  @Name = @Name_99ccfc0c,
  @DisplayName = @DisplayName_99ccfc0c,
  @Description = @Description_99ccfc0c,
  @Category = @Category_99ccfc0c,
  @APIPath = @APIPath_99ccfc0c,
  @ResponseDataKey = @ResponseDataKey_99ccfc0c,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_99ccfc0c,
  @SupportsPagination = @SupportsPagination_99ccfc0c,
  @PaginationType = @PaginationType_99ccfc0c,
  @SupportsIncrementalSync = @SupportsIncrementalSync_99ccfc0c,
  @SupportsWrite = @SupportsWrite_99ccfc0c,
  @DefaultQueryParams = @DefaultQueryParams_99ccfc0c,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_99ccfc0c,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_99ccfc0c,
  @Status = @Status_99ccfc0c,
  @WriteAPIPath = @WriteAPIPath_99ccfc0c,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_99ccfc0c,
  @DeleteMethod = @DeleteMethod_99ccfc0c,
  @IsCustom = @IsCustom_99ccfc0c,
  @CreateAPIPath = @CreateAPIPath_99ccfc0c,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_99ccfc0c,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_99ccfc0c,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_99ccfc0c,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_99ccfc0c,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_99ccfc0c,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_99ccfc0c,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_99ccfc0c,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_99ccfc0c,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_99ccfc0c,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_99ccfc0c,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_99ccfc0c,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_99ccfc0c,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_99ccfc0c,
  @SupportsCreate = @SupportsCreate_99ccfc0c,
  @SupportsUpdate = @SupportsUpdate_99ccfc0c,
  @SupportsDelete = @SupportsDelete_99ccfc0c,
  @SyncStrategy = @SyncStrategy_99ccfc0c,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_99ccfc0c,
  @StableOrderingKey = @StableOrderingKey_99ccfc0c,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_f03893ce UNIQUEIDENTIFIER,
@IntegrationID_f03893ce UNIQUEIDENTIFIER,
@Name_f03893ce NVARCHAR(255),
@DisplayName_f03893ce NVARCHAR(255),
@Description_f03893ce NVARCHAR(MAX),
@Category_f03893ce NVARCHAR(100),
@APIPath_f03893ce NVARCHAR(500),
@ResponseDataKey_f03893ce NVARCHAR(255),
@DefaultPageSize_f03893ce INT,
@SupportsPagination_f03893ce BIT,
@PaginationType_f03893ce NVARCHAR(20),
@SupportsIncrementalSync_f03893ce BIT,
@SupportsWrite_f03893ce BIT,
@DefaultQueryParams_f03893ce NVARCHAR(MAX),
@Configuration_f03893ce NVARCHAR(MAX),
@Sequence_f03893ce INT,
@Status_f03893ce NVARCHAR(25),
@WriteAPIPath_f03893ce NVARCHAR(500),
@WriteMethod_f03893ce NVARCHAR(10),
@DeleteMethod_f03893ce NVARCHAR(10),
@IsCustom_f03893ce BIT,
@CreateAPIPath_f03893ce NVARCHAR(MAX),
@CreateMethod_f03893ce NVARCHAR(20),
@CreateBodyShape_f03893ce NVARCHAR(50),
@CreateBodyKey_f03893ce NVARCHAR(100),
@CreateIDLocation_f03893ce NVARCHAR(20),
@UpdateAPIPath_f03893ce NVARCHAR(MAX),
@UpdateMethod_f03893ce NVARCHAR(20),
@UpdateBodyShape_f03893ce NVARCHAR(50),
@UpdateBodyKey_f03893ce NVARCHAR(100),
@UpdateIDLocation_f03893ce NVARCHAR(20),
@DeleteAPIPath_f03893ce NVARCHAR(MAX),
@DeleteIDLocation_f03893ce NVARCHAR(20),
@IncrementalWatermarkField_f03893ce NVARCHAR(255),
@MetadataSource_f03893ce NVARCHAR(20),
@SupportsCreate_f03893ce BIT,
@SupportsUpdate_f03893ce BIT,
@SupportsDelete_f03893ce BIT,
@SyncStrategy_f03893ce NVARCHAR(50),
@ContentHashApplicable_f03893ce BIT,
@StableOrderingKey_f03893ce NVARCHAR(255)
SET
  @ID_f03893ce = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @IntegrationID_f03893ce = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_f03893ce = N'Level'
SET
  @DisplayName_f03893ce = N'Level'
SET
  @Description_f03893ce = N'Organizational hierarchy nodes (companies, business units, departments, cost centers).'
SET
  @Category_f03893ce = N'Planning Structure'
SET
  @APIPath_f03893ce = N'/api/v40#exportLevels'
SET
  @DefaultPageSize_f03893ce = 100
SET
  @SupportsPagination_f03893ce = 0
SET
  @PaginationType_f03893ce = N'None'
SET
  @SupportsIncrementalSync_f03893ce = 0
SET
  @SupportsWrite_f03893ce = 0
SET
  @Sequence_f03893ce = 4
SET
  @Status_f03893ce = N'Active'
SET
  @WriteMethod_f03893ce = N'POST'
SET
  @DeleteMethod_f03893ce = N'DELETE'
SET
  @IsCustom_f03893ce = 0
SET
  @MetadataSource_f03893ce = N'Declared'
SET
  @SupportsCreate_f03893ce = 0
SET
  @SupportsUpdate_f03893ce = 0
SET
  @SupportsDelete_f03893ce = 0
SET
  @ContentHashApplicable_f03893ce = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_f03893ce,
  @IntegrationID = @IntegrationID_f03893ce,
  @Name = @Name_f03893ce,
  @DisplayName = @DisplayName_f03893ce,
  @Description = @Description_f03893ce,
  @Category = @Category_f03893ce,
  @APIPath = @APIPath_f03893ce,
  @ResponseDataKey = @ResponseDataKey_f03893ce,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_f03893ce,
  @SupportsPagination = @SupportsPagination_f03893ce,
  @PaginationType = @PaginationType_f03893ce,
  @SupportsIncrementalSync = @SupportsIncrementalSync_f03893ce,
  @SupportsWrite = @SupportsWrite_f03893ce,
  @DefaultQueryParams = @DefaultQueryParams_f03893ce,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_f03893ce,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_f03893ce,
  @Status = @Status_f03893ce,
  @WriteAPIPath = @WriteAPIPath_f03893ce,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_f03893ce,
  @DeleteMethod = @DeleteMethod_f03893ce,
  @IsCustom = @IsCustom_f03893ce,
  @CreateAPIPath = @CreateAPIPath_f03893ce,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_f03893ce,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_f03893ce,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_f03893ce,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_f03893ce,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_f03893ce,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_f03893ce,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_f03893ce,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_f03893ce,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_f03893ce,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_f03893ce,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_f03893ce,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_f03893ce,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_f03893ce,
  @SupportsCreate = @SupportsCreate_f03893ce,
  @SupportsUpdate = @SupportsUpdate_f03893ce,
  @SupportsDelete = @SupportsDelete_f03893ce,
  @SyncStrategy = @SyncStrategy_f03893ce,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_f03893ce,
  @StableOrderingKey = @StableOrderingKey_f03893ce,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_1929fe7d UNIQUEIDENTIFIER,
@IntegrationID_1929fe7d UNIQUEIDENTIFIER,
@Name_1929fe7d NVARCHAR(255),
@DisplayName_1929fe7d NVARCHAR(255),
@Description_1929fe7d NVARCHAR(MAX),
@Category_1929fe7d NVARCHAR(100),
@APIPath_1929fe7d NVARCHAR(500),
@ResponseDataKey_1929fe7d NVARCHAR(255),
@DefaultPageSize_1929fe7d INT,
@SupportsPagination_1929fe7d BIT,
@PaginationType_1929fe7d NVARCHAR(20),
@SupportsIncrementalSync_1929fe7d BIT,
@SupportsWrite_1929fe7d BIT,
@DefaultQueryParams_1929fe7d NVARCHAR(MAX),
@Configuration_1929fe7d NVARCHAR(MAX),
@Sequence_1929fe7d INT,
@Status_1929fe7d NVARCHAR(25),
@WriteAPIPath_1929fe7d NVARCHAR(500),
@WriteMethod_1929fe7d NVARCHAR(10),
@DeleteMethod_1929fe7d NVARCHAR(10),
@IsCustom_1929fe7d BIT,
@CreateAPIPath_1929fe7d NVARCHAR(MAX),
@CreateMethod_1929fe7d NVARCHAR(20),
@CreateBodyShape_1929fe7d NVARCHAR(50),
@CreateBodyKey_1929fe7d NVARCHAR(100),
@CreateIDLocation_1929fe7d NVARCHAR(20),
@UpdateAPIPath_1929fe7d NVARCHAR(MAX),
@UpdateMethod_1929fe7d NVARCHAR(20),
@UpdateBodyShape_1929fe7d NVARCHAR(50),
@UpdateBodyKey_1929fe7d NVARCHAR(100),
@UpdateIDLocation_1929fe7d NVARCHAR(20),
@DeleteAPIPath_1929fe7d NVARCHAR(MAX),
@DeleteIDLocation_1929fe7d NVARCHAR(20),
@IncrementalWatermarkField_1929fe7d NVARCHAR(255),
@MetadataSource_1929fe7d NVARCHAR(20),
@SupportsCreate_1929fe7d BIT,
@SupportsUpdate_1929fe7d BIT,
@SupportsDelete_1929fe7d BIT,
@SyncStrategy_1929fe7d NVARCHAR(50),
@ContentHashApplicable_1929fe7d BIT,
@StableOrderingKey_1929fe7d NVARCHAR(255)
SET
  @ID_1929fe7d = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @IntegrationID_1929fe7d = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_1929fe7d = N'LevelAttribute'
SET
  @DisplayName_1929fe7d = N'Level Attribute'
SET
  @Description_1929fe7d = N'Attribute value assignments attached to organizational levels from exportLevels.'
SET
  @Category_1929fe7d = N'Planning Structure'
SET
  @APIPath_1929fe7d = N'/api/v40#exportLevels/LevelAttribute'
SET
  @DefaultPageSize_1929fe7d = 100
SET
  @SupportsPagination_1929fe7d = 0
SET
  @PaginationType_1929fe7d = N'None'
SET
  @SupportsIncrementalSync_1929fe7d = 0
SET
  @SupportsWrite_1929fe7d = 0
SET
  @Sequence_1929fe7d = 5
SET
  @Status_1929fe7d = N'Active'
SET
  @WriteMethod_1929fe7d = N'POST'
SET
  @DeleteMethod_1929fe7d = N'DELETE'
SET
  @IsCustom_1929fe7d = 0
SET
  @MetadataSource_1929fe7d = N'Declared'
SET
  @SupportsCreate_1929fe7d = 0
SET
  @SupportsUpdate_1929fe7d = 0
SET
  @SupportsDelete_1929fe7d = 0
SET
  @ContentHashApplicable_1929fe7d = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_1929fe7d,
  @IntegrationID = @IntegrationID_1929fe7d,
  @Name = @Name_1929fe7d,
  @DisplayName = @DisplayName_1929fe7d,
  @Description = @Description_1929fe7d,
  @Category = @Category_1929fe7d,
  @APIPath = @APIPath_1929fe7d,
  @ResponseDataKey = @ResponseDataKey_1929fe7d,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_1929fe7d,
  @SupportsPagination = @SupportsPagination_1929fe7d,
  @PaginationType = @PaginationType_1929fe7d,
  @SupportsIncrementalSync = @SupportsIncrementalSync_1929fe7d,
  @SupportsWrite = @SupportsWrite_1929fe7d,
  @DefaultQueryParams = @DefaultQueryParams_1929fe7d,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_1929fe7d,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_1929fe7d,
  @Status = @Status_1929fe7d,
  @WriteAPIPath = @WriteAPIPath_1929fe7d,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_1929fe7d,
  @DeleteMethod = @DeleteMethod_1929fe7d,
  @IsCustom = @IsCustom_1929fe7d,
  @CreateAPIPath = @CreateAPIPath_1929fe7d,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_1929fe7d,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_1929fe7d,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_1929fe7d,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_1929fe7d,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_1929fe7d,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_1929fe7d,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_1929fe7d,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_1929fe7d,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_1929fe7d,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_1929fe7d,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_1929fe7d,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_1929fe7d,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_1929fe7d,
  @SupportsCreate = @SupportsCreate_1929fe7d,
  @SupportsUpdate = @SupportsUpdate_1929fe7d,
  @SupportsDelete = @SupportsDelete_1929fe7d,
  @SyncStrategy = @SyncStrategy_1929fe7d,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_1929fe7d,
  @StableOrderingKey = @StableOrderingKey_1929fe7d,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_bc159ce7 UNIQUEIDENTIFIER,
@IntegrationID_bc159ce7 UNIQUEIDENTIFIER,
@Name_bc159ce7 NVARCHAR(255),
@DisplayName_bc159ce7 NVARCHAR(255),
@Description_bc159ce7 NVARCHAR(MAX),
@Category_bc159ce7 NVARCHAR(100),
@APIPath_bc159ce7 NVARCHAR(500),
@ResponseDataKey_bc159ce7 NVARCHAR(255),
@DefaultPageSize_bc159ce7 INT,
@SupportsPagination_bc159ce7 BIT,
@PaginationType_bc159ce7 NVARCHAR(20),
@SupportsIncrementalSync_bc159ce7 BIT,
@SupportsWrite_bc159ce7 BIT,
@DefaultQueryParams_bc159ce7 NVARCHAR(MAX),
@Configuration_bc159ce7 NVARCHAR(MAX),
@Sequence_bc159ce7 INT,
@Status_bc159ce7 NVARCHAR(25),
@WriteAPIPath_bc159ce7 NVARCHAR(500),
@WriteMethod_bc159ce7 NVARCHAR(10),
@DeleteMethod_bc159ce7 NVARCHAR(10),
@IsCustom_bc159ce7 BIT,
@CreateAPIPath_bc159ce7 NVARCHAR(MAX),
@CreateMethod_bc159ce7 NVARCHAR(20),
@CreateBodyShape_bc159ce7 NVARCHAR(50),
@CreateBodyKey_bc159ce7 NVARCHAR(100),
@CreateIDLocation_bc159ce7 NVARCHAR(20),
@UpdateAPIPath_bc159ce7 NVARCHAR(MAX),
@UpdateMethod_bc159ce7 NVARCHAR(20),
@UpdateBodyShape_bc159ce7 NVARCHAR(50),
@UpdateBodyKey_bc159ce7 NVARCHAR(100),
@UpdateIDLocation_bc159ce7 NVARCHAR(20),
@DeleteAPIPath_bc159ce7 NVARCHAR(MAX),
@DeleteIDLocation_bc159ce7 NVARCHAR(20),
@IncrementalWatermarkField_bc159ce7 NVARCHAR(255),
@MetadataSource_bc159ce7 NVARCHAR(20),
@SupportsCreate_bc159ce7 BIT,
@SupportsUpdate_bc159ce7 BIT,
@SupportsDelete_bc159ce7 BIT,
@SyncStrategy_bc159ce7 NVARCHAR(50),
@ContentHashApplicable_bc159ce7 BIT,
@StableOrderingKey_bc159ce7 NVARCHAR(255)
SET
  @ID_bc159ce7 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @IntegrationID_bc159ce7 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_bc159ce7 = N'Dimension'
SET
  @DisplayName_bc159ce7 = N'Dimension'
SET
  @Description_bc159ce7 = N'Custom analytical dimensions (such as Product, Customer, Project, or Region).'
SET
  @Category_bc159ce7 = N'Planning Structure'
SET
  @APIPath_bc159ce7 = N'/api/v40#exportDimensions'
SET
  @DefaultPageSize_bc159ce7 = 100
SET
  @SupportsPagination_bc159ce7 = 0
SET
  @PaginationType_bc159ce7 = N'None'
SET
  @SupportsIncrementalSync_bc159ce7 = 0
SET
  @SupportsWrite_bc159ce7 = 0
SET
  @Sequence_bc159ce7 = 6
SET
  @Status_bc159ce7 = N'Active'
SET
  @WriteMethod_bc159ce7 = N'POST'
SET
  @DeleteMethod_bc159ce7 = N'DELETE'
SET
  @IsCustom_bc159ce7 = 0
SET
  @MetadataSource_bc159ce7 = N'Declared'
SET
  @SupportsCreate_bc159ce7 = 0
SET
  @SupportsUpdate_bc159ce7 = 0
SET
  @SupportsDelete_bc159ce7 = 0
SET
  @ContentHashApplicable_bc159ce7 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_bc159ce7,
  @IntegrationID = @IntegrationID_bc159ce7,
  @Name = @Name_bc159ce7,
  @DisplayName = @DisplayName_bc159ce7,
  @Description = @Description_bc159ce7,
  @Category = @Category_bc159ce7,
  @APIPath = @APIPath_bc159ce7,
  @ResponseDataKey = @ResponseDataKey_bc159ce7,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_bc159ce7,
  @SupportsPagination = @SupportsPagination_bc159ce7,
  @PaginationType = @PaginationType_bc159ce7,
  @SupportsIncrementalSync = @SupportsIncrementalSync_bc159ce7,
  @SupportsWrite = @SupportsWrite_bc159ce7,
  @DefaultQueryParams = @DefaultQueryParams_bc159ce7,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_bc159ce7,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_bc159ce7,
  @Status = @Status_bc159ce7,
  @WriteAPIPath = @WriteAPIPath_bc159ce7,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_bc159ce7,
  @DeleteMethod = @DeleteMethod_bc159ce7,
  @IsCustom = @IsCustom_bc159ce7,
  @CreateAPIPath = @CreateAPIPath_bc159ce7,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_bc159ce7,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_bc159ce7,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_bc159ce7,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_bc159ce7,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_bc159ce7,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_bc159ce7,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_bc159ce7,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_bc159ce7,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_bc159ce7,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_bc159ce7,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_bc159ce7,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_bc159ce7,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_bc159ce7,
  @SupportsCreate = @SupportsCreate_bc159ce7,
  @SupportsUpdate = @SupportsUpdate_bc159ce7,
  @SupportsDelete = @SupportsDelete_bc159ce7,
  @SyncStrategy = @SyncStrategy_bc159ce7,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_bc159ce7,
  @StableOrderingKey = @StableOrderingKey_bc159ce7,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_1285b14c UNIQUEIDENTIFIER,
@IntegrationID_1285b14c UNIQUEIDENTIFIER,
@Name_1285b14c NVARCHAR(255),
@DisplayName_1285b14c NVARCHAR(255),
@Description_1285b14c NVARCHAR(MAX),
@Category_1285b14c NVARCHAR(100),
@APIPath_1285b14c NVARCHAR(500),
@ResponseDataKey_1285b14c NVARCHAR(255),
@DefaultPageSize_1285b14c INT,
@SupportsPagination_1285b14c BIT,
@PaginationType_1285b14c NVARCHAR(20),
@SupportsIncrementalSync_1285b14c BIT,
@SupportsWrite_1285b14c BIT,
@DefaultQueryParams_1285b14c NVARCHAR(MAX),
@Configuration_1285b14c NVARCHAR(MAX),
@Sequence_1285b14c INT,
@Status_1285b14c NVARCHAR(25),
@WriteAPIPath_1285b14c NVARCHAR(500),
@WriteMethod_1285b14c NVARCHAR(10),
@DeleteMethod_1285b14c NVARCHAR(10),
@IsCustom_1285b14c BIT,
@CreateAPIPath_1285b14c NVARCHAR(MAX),
@CreateMethod_1285b14c NVARCHAR(20),
@CreateBodyShape_1285b14c NVARCHAR(50),
@CreateBodyKey_1285b14c NVARCHAR(100),
@CreateIDLocation_1285b14c NVARCHAR(20),
@UpdateAPIPath_1285b14c NVARCHAR(MAX),
@UpdateMethod_1285b14c NVARCHAR(20),
@UpdateBodyShape_1285b14c NVARCHAR(50),
@UpdateBodyKey_1285b14c NVARCHAR(100),
@UpdateIDLocation_1285b14c NVARCHAR(20),
@DeleteAPIPath_1285b14c NVARCHAR(MAX),
@DeleteIDLocation_1285b14c NVARCHAR(20),
@IncrementalWatermarkField_1285b14c NVARCHAR(255),
@MetadataSource_1285b14c NVARCHAR(20),
@SupportsCreate_1285b14c BIT,
@SupportsUpdate_1285b14c BIT,
@SupportsDelete_1285b14c BIT,
@SyncStrategy_1285b14c NVARCHAR(50),
@ContentHashApplicable_1285b14c BIT,
@StableOrderingKey_1285b14c NVARCHAR(255)
SET
  @ID_1285b14c = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @IntegrationID_1285b14c = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_1285b14c = N'DimensionValue'
SET
  @DisplayName_1285b14c = N'Dimension Value'
SET
  @Description_1285b14c = N'Hierarchical member values belonging to each custom dimension.'
SET
  @Category_1285b14c = N'Planning Structure'
SET
  @APIPath_1285b14c = N'/api/v40#exportDimensions/DimensionValue'
SET
  @DefaultPageSize_1285b14c = 100
SET
  @SupportsPagination_1285b14c = 0
SET
  @PaginationType_1285b14c = N'None'
SET
  @SupportsIncrementalSync_1285b14c = 0
SET
  @SupportsWrite_1285b14c = 0
SET
  @Sequence_1285b14c = 7
SET
  @Status_1285b14c = N'Active'
SET
  @WriteMethod_1285b14c = N'POST'
SET
  @DeleteMethod_1285b14c = N'DELETE'
SET
  @IsCustom_1285b14c = 0
SET
  @MetadataSource_1285b14c = N'Declared'
SET
  @SupportsCreate_1285b14c = 0
SET
  @SupportsUpdate_1285b14c = 0
SET
  @SupportsDelete_1285b14c = 0
SET
  @ContentHashApplicable_1285b14c = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_1285b14c,
  @IntegrationID = @IntegrationID_1285b14c,
  @Name = @Name_1285b14c,
  @DisplayName = @DisplayName_1285b14c,
  @Description = @Description_1285b14c,
  @Category = @Category_1285b14c,
  @APIPath = @APIPath_1285b14c,
  @ResponseDataKey = @ResponseDataKey_1285b14c,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_1285b14c,
  @SupportsPagination = @SupportsPagination_1285b14c,
  @PaginationType = @PaginationType_1285b14c,
  @SupportsIncrementalSync = @SupportsIncrementalSync_1285b14c,
  @SupportsWrite = @SupportsWrite_1285b14c,
  @DefaultQueryParams = @DefaultQueryParams_1285b14c,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_1285b14c,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_1285b14c,
  @Status = @Status_1285b14c,
  @WriteAPIPath = @WriteAPIPath_1285b14c,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_1285b14c,
  @DeleteMethod = @DeleteMethod_1285b14c,
  @IsCustom = @IsCustom_1285b14c,
  @CreateAPIPath = @CreateAPIPath_1285b14c,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_1285b14c,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_1285b14c,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_1285b14c,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_1285b14c,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_1285b14c,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_1285b14c,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_1285b14c,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_1285b14c,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_1285b14c,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_1285b14c,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_1285b14c,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_1285b14c,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_1285b14c,
  @SupportsCreate = @SupportsCreate_1285b14c,
  @SupportsUpdate = @SupportsUpdate_1285b14c,
  @SupportsDelete = @SupportsDelete_1285b14c,
  @SyncStrategy = @SyncStrategy_1285b14c,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_1285b14c,
  @StableOrderingKey = @StableOrderingKey_1285b14c,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_0f16e8bd UNIQUEIDENTIFIER,
@IntegrationID_0f16e8bd UNIQUEIDENTIFIER,
@Name_0f16e8bd NVARCHAR(255),
@DisplayName_0f16e8bd NVARCHAR(255),
@Description_0f16e8bd NVARCHAR(MAX),
@Category_0f16e8bd NVARCHAR(100),
@APIPath_0f16e8bd NVARCHAR(500),
@ResponseDataKey_0f16e8bd NVARCHAR(255),
@DefaultPageSize_0f16e8bd INT,
@SupportsPagination_0f16e8bd BIT,
@PaginationType_0f16e8bd NVARCHAR(20),
@SupportsIncrementalSync_0f16e8bd BIT,
@SupportsWrite_0f16e8bd BIT,
@DefaultQueryParams_0f16e8bd NVARCHAR(MAX),
@Configuration_0f16e8bd NVARCHAR(MAX),
@Sequence_0f16e8bd INT,
@Status_0f16e8bd NVARCHAR(25),
@WriteAPIPath_0f16e8bd NVARCHAR(500),
@WriteMethod_0f16e8bd NVARCHAR(10),
@DeleteMethod_0f16e8bd NVARCHAR(10),
@IsCustom_0f16e8bd BIT,
@CreateAPIPath_0f16e8bd NVARCHAR(MAX),
@CreateMethod_0f16e8bd NVARCHAR(20),
@CreateBodyShape_0f16e8bd NVARCHAR(50),
@CreateBodyKey_0f16e8bd NVARCHAR(100),
@CreateIDLocation_0f16e8bd NVARCHAR(20),
@UpdateAPIPath_0f16e8bd NVARCHAR(MAX),
@UpdateMethod_0f16e8bd NVARCHAR(20),
@UpdateBodyShape_0f16e8bd NVARCHAR(50),
@UpdateBodyKey_0f16e8bd NVARCHAR(100),
@UpdateIDLocation_0f16e8bd NVARCHAR(20),
@DeleteAPIPath_0f16e8bd NVARCHAR(MAX),
@DeleteIDLocation_0f16e8bd NVARCHAR(20),
@IncrementalWatermarkField_0f16e8bd NVARCHAR(255),
@MetadataSource_0f16e8bd NVARCHAR(20),
@SupportsCreate_0f16e8bd BIT,
@SupportsUpdate_0f16e8bd BIT,
@SupportsDelete_0f16e8bd BIT,
@SyncStrategy_0f16e8bd NVARCHAR(50),
@ContentHashApplicable_0f16e8bd BIT,
@StableOrderingKey_0f16e8bd NVARCHAR(255)
SET
  @ID_0f16e8bd = 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B'
SET
  @IntegrationID_0f16e8bd = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_0f16e8bd = N'DimensionFamily'
SET
  @DisplayName_0f16e8bd = N'Dimension Family'
SET
  @Description_0f16e8bd = N'Mappings relating groups of accounts to their applicable dimensions.'
SET
  @Category_0f16e8bd = N'Planning Structure'
SET
  @APIPath_0f16e8bd = N'/api/v40#exportDimensionFamilies'
SET
  @DefaultPageSize_0f16e8bd = 100
SET
  @SupportsPagination_0f16e8bd = 0
SET
  @PaginationType_0f16e8bd = N'None'
SET
  @SupportsIncrementalSync_0f16e8bd = 0
SET
  @SupportsWrite_0f16e8bd = 0
SET
  @Sequence_0f16e8bd = 8
SET
  @Status_0f16e8bd = N'Active'
SET
  @WriteMethod_0f16e8bd = N'POST'
SET
  @DeleteMethod_0f16e8bd = N'DELETE'
SET
  @IsCustom_0f16e8bd = 0
SET
  @MetadataSource_0f16e8bd = N'Declared'
SET
  @SupportsCreate_0f16e8bd = 0
SET
  @SupportsUpdate_0f16e8bd = 0
SET
  @SupportsDelete_0f16e8bd = 0
SET
  @ContentHashApplicable_0f16e8bd = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_0f16e8bd,
  @IntegrationID = @IntegrationID_0f16e8bd,
  @Name = @Name_0f16e8bd,
  @DisplayName = @DisplayName_0f16e8bd,
  @Description = @Description_0f16e8bd,
  @Category = @Category_0f16e8bd,
  @APIPath = @APIPath_0f16e8bd,
  @ResponseDataKey = @ResponseDataKey_0f16e8bd,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_0f16e8bd,
  @SupportsPagination = @SupportsPagination_0f16e8bd,
  @PaginationType = @PaginationType_0f16e8bd,
  @SupportsIncrementalSync = @SupportsIncrementalSync_0f16e8bd,
  @SupportsWrite = @SupportsWrite_0f16e8bd,
  @DefaultQueryParams = @DefaultQueryParams_0f16e8bd,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_0f16e8bd,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_0f16e8bd,
  @Status = @Status_0f16e8bd,
  @WriteAPIPath = @WriteAPIPath_0f16e8bd,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_0f16e8bd,
  @DeleteMethod = @DeleteMethod_0f16e8bd,
  @IsCustom = @IsCustom_0f16e8bd,
  @CreateAPIPath = @CreateAPIPath_0f16e8bd,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_0f16e8bd,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_0f16e8bd,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_0f16e8bd,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_0f16e8bd,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_0f16e8bd,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_0f16e8bd,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_0f16e8bd,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_0f16e8bd,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_0f16e8bd,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_0f16e8bd,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_0f16e8bd,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_0f16e8bd,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_0f16e8bd,
  @SupportsCreate = @SupportsCreate_0f16e8bd,
  @SupportsUpdate = @SupportsUpdate_0f16e8bd,
  @SupportsDelete = @SupportsDelete_0f16e8bd,
  @SyncStrategy = @SyncStrategy_0f16e8bd,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_0f16e8bd,
  @StableOrderingKey = @StableOrderingKey_0f16e8bd,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_af119c9c UNIQUEIDENTIFIER,
@IntegrationID_af119c9c UNIQUEIDENTIFIER,
@Name_af119c9c NVARCHAR(255),
@DisplayName_af119c9c NVARCHAR(255),
@Description_af119c9c NVARCHAR(MAX),
@Category_af119c9c NVARCHAR(100),
@APIPath_af119c9c NVARCHAR(500),
@ResponseDataKey_af119c9c NVARCHAR(255),
@DefaultPageSize_af119c9c INT,
@SupportsPagination_af119c9c BIT,
@PaginationType_af119c9c NVARCHAR(20),
@SupportsIncrementalSync_af119c9c BIT,
@SupportsWrite_af119c9c BIT,
@DefaultQueryParams_af119c9c NVARCHAR(MAX),
@Configuration_af119c9c NVARCHAR(MAX),
@Sequence_af119c9c INT,
@Status_af119c9c NVARCHAR(25),
@WriteAPIPath_af119c9c NVARCHAR(500),
@WriteMethod_af119c9c NVARCHAR(10),
@DeleteMethod_af119c9c NVARCHAR(10),
@IsCustom_af119c9c BIT,
@CreateAPIPath_af119c9c NVARCHAR(MAX),
@CreateMethod_af119c9c NVARCHAR(20),
@CreateBodyShape_af119c9c NVARCHAR(50),
@CreateBodyKey_af119c9c NVARCHAR(100),
@CreateIDLocation_af119c9c NVARCHAR(20),
@UpdateAPIPath_af119c9c NVARCHAR(MAX),
@UpdateMethod_af119c9c NVARCHAR(20),
@UpdateBodyShape_af119c9c NVARCHAR(50),
@UpdateBodyKey_af119c9c NVARCHAR(100),
@UpdateIDLocation_af119c9c NVARCHAR(20),
@DeleteAPIPath_af119c9c NVARCHAR(MAX),
@DeleteIDLocation_af119c9c NVARCHAR(20),
@IncrementalWatermarkField_af119c9c NVARCHAR(255),
@MetadataSource_af119c9c NVARCHAR(20),
@SupportsCreate_af119c9c BIT,
@SupportsUpdate_af119c9c BIT,
@SupportsDelete_af119c9c BIT,
@SyncStrategy_af119c9c NVARCHAR(50),
@ContentHashApplicable_af119c9c BIT,
@StableOrderingKey_af119c9c NVARCHAR(255)
SET
  @ID_af119c9c = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @IntegrationID_af119c9c = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_af119c9c = N'Attribute'
SET
  @DisplayName_af119c9c = N'Attribute'
SET
  @Description_af119c9c = N'Custom attribute definitions attached to levels, accounts, or dimensions.'
SET
  @Category_af119c9c = N'Planning Structure'
SET
  @APIPath_af119c9c = N'/api/v40#exportAttributes'
SET
  @DefaultPageSize_af119c9c = 100
SET
  @SupportsPagination_af119c9c = 0
SET
  @PaginationType_af119c9c = N'None'
SET
  @SupportsIncrementalSync_af119c9c = 0
SET
  @SupportsWrite_af119c9c = 0
SET
  @Sequence_af119c9c = 9
SET
  @Status_af119c9c = N'Active'
SET
  @WriteMethod_af119c9c = N'POST'
SET
  @DeleteMethod_af119c9c = N'DELETE'
SET
  @IsCustom_af119c9c = 0
SET
  @MetadataSource_af119c9c = N'Declared'
SET
  @SupportsCreate_af119c9c = 0
SET
  @SupportsUpdate_af119c9c = 0
SET
  @SupportsDelete_af119c9c = 0
SET
  @ContentHashApplicable_af119c9c = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_af119c9c,
  @IntegrationID = @IntegrationID_af119c9c,
  @Name = @Name_af119c9c,
  @DisplayName = @DisplayName_af119c9c,
  @Description = @Description_af119c9c,
  @Category = @Category_af119c9c,
  @APIPath = @APIPath_af119c9c,
  @ResponseDataKey = @ResponseDataKey_af119c9c,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_af119c9c,
  @SupportsPagination = @SupportsPagination_af119c9c,
  @PaginationType = @PaginationType_af119c9c,
  @SupportsIncrementalSync = @SupportsIncrementalSync_af119c9c,
  @SupportsWrite = @SupportsWrite_af119c9c,
  @DefaultQueryParams = @DefaultQueryParams_af119c9c,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_af119c9c,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_af119c9c,
  @Status = @Status_af119c9c,
  @WriteAPIPath = @WriteAPIPath_af119c9c,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_af119c9c,
  @DeleteMethod = @DeleteMethod_af119c9c,
  @IsCustom = @IsCustom_af119c9c,
  @CreateAPIPath = @CreateAPIPath_af119c9c,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_af119c9c,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_af119c9c,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_af119c9c,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_af119c9c,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_af119c9c,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_af119c9c,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_af119c9c,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_af119c9c,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_af119c9c,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_af119c9c,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_af119c9c,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_af119c9c,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_af119c9c,
  @SupportsCreate = @SupportsCreate_af119c9c,
  @SupportsUpdate = @SupportsUpdate_af119c9c,
  @SupportsDelete = @SupportsDelete_af119c9c,
  @SyncStrategy = @SyncStrategy_af119c9c,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_af119c9c,
  @StableOrderingKey = @StableOrderingKey_af119c9c,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_593982bd UNIQUEIDENTIFIER,
@IntegrationID_593982bd UNIQUEIDENTIFIER,
@Name_593982bd NVARCHAR(255),
@DisplayName_593982bd NVARCHAR(255),
@Description_593982bd NVARCHAR(MAX),
@Category_593982bd NVARCHAR(100),
@APIPath_593982bd NVARCHAR(500),
@ResponseDataKey_593982bd NVARCHAR(255),
@DefaultPageSize_593982bd INT,
@SupportsPagination_593982bd BIT,
@PaginationType_593982bd NVARCHAR(20),
@SupportsIncrementalSync_593982bd BIT,
@SupportsWrite_593982bd BIT,
@DefaultQueryParams_593982bd NVARCHAR(MAX),
@Configuration_593982bd NVARCHAR(MAX),
@Sequence_593982bd INT,
@Status_593982bd NVARCHAR(25),
@WriteAPIPath_593982bd NVARCHAR(500),
@WriteMethod_593982bd NVARCHAR(10),
@DeleteMethod_593982bd NVARCHAR(10),
@IsCustom_593982bd BIT,
@CreateAPIPath_593982bd NVARCHAR(MAX),
@CreateMethod_593982bd NVARCHAR(20),
@CreateBodyShape_593982bd NVARCHAR(50),
@CreateBodyKey_593982bd NVARCHAR(100),
@CreateIDLocation_593982bd NVARCHAR(20),
@UpdateAPIPath_593982bd NVARCHAR(MAX),
@UpdateMethod_593982bd NVARCHAR(20),
@UpdateBodyShape_593982bd NVARCHAR(50),
@UpdateBodyKey_593982bd NVARCHAR(100),
@UpdateIDLocation_593982bd NVARCHAR(20),
@DeleteAPIPath_593982bd NVARCHAR(MAX),
@DeleteIDLocation_593982bd NVARCHAR(20),
@IncrementalWatermarkField_593982bd NVARCHAR(255),
@MetadataSource_593982bd NVARCHAR(20),
@SupportsCreate_593982bd BIT,
@SupportsUpdate_593982bd BIT,
@SupportsDelete_593982bd BIT,
@SyncStrategy_593982bd NVARCHAR(50),
@ContentHashApplicable_593982bd BIT,
@StableOrderingKey_593982bd NVARCHAR(255)
SET
  @ID_593982bd = 'BDB51AB5-584F-4BEF-8D2F-482B87477986'
SET
  @IntegrationID_593982bd = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_593982bd = N'AttributeValue'
SET
  @DisplayName_593982bd = N'Attribute Value'
SET
  @Description_593982bd = N'Hierarchical member values belonging to each custom attribute.'
SET
  @Category_593982bd = N'Planning Structure'
SET
  @APIPath_593982bd = N'/api/v40#exportAttributes/AttributeValue'
SET
  @DefaultPageSize_593982bd = 100
SET
  @SupportsPagination_593982bd = 0
SET
  @PaginationType_593982bd = N'None'
SET
  @SupportsIncrementalSync_593982bd = 0
SET
  @SupportsWrite_593982bd = 0
SET
  @Sequence_593982bd = 10
SET
  @Status_593982bd = N'Active'
SET
  @WriteMethod_593982bd = N'POST'
SET
  @DeleteMethod_593982bd = N'DELETE'
SET
  @IsCustom_593982bd = 0
SET
  @MetadataSource_593982bd = N'Declared'
SET
  @SupportsCreate_593982bd = 0
SET
  @SupportsUpdate_593982bd = 0
SET
  @SupportsDelete_593982bd = 0
SET
  @ContentHashApplicable_593982bd = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_593982bd,
  @IntegrationID = @IntegrationID_593982bd,
  @Name = @Name_593982bd,
  @DisplayName = @DisplayName_593982bd,
  @Description = @Description_593982bd,
  @Category = @Category_593982bd,
  @APIPath = @APIPath_593982bd,
  @ResponseDataKey = @ResponseDataKey_593982bd,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_593982bd,
  @SupportsPagination = @SupportsPagination_593982bd,
  @PaginationType = @PaginationType_593982bd,
  @SupportsIncrementalSync = @SupportsIncrementalSync_593982bd,
  @SupportsWrite = @SupportsWrite_593982bd,
  @DefaultQueryParams = @DefaultQueryParams_593982bd,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_593982bd,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_593982bd,
  @Status = @Status_593982bd,
  @WriteAPIPath = @WriteAPIPath_593982bd,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_593982bd,
  @DeleteMethod = @DeleteMethod_593982bd,
  @IsCustom = @IsCustom_593982bd,
  @CreateAPIPath = @CreateAPIPath_593982bd,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_593982bd,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_593982bd,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_593982bd,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_593982bd,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_593982bd,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_593982bd,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_593982bd,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_593982bd,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_593982bd,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_593982bd,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_593982bd,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_593982bd,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_593982bd,
  @SupportsCreate = @SupportsCreate_593982bd,
  @SupportsUpdate = @SupportsUpdate_593982bd,
  @SupportsDelete = @SupportsDelete_593982bd,
  @SyncStrategy = @SyncStrategy_593982bd,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_593982bd,
  @StableOrderingKey = @StableOrderingKey_593982bd,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_7e2a04b6 UNIQUEIDENTIFIER,
@IntegrationID_7e2a04b6 UNIQUEIDENTIFIER,
@Name_7e2a04b6 NVARCHAR(255),
@DisplayName_7e2a04b6 NVARCHAR(255),
@Description_7e2a04b6 NVARCHAR(MAX),
@Category_7e2a04b6 NVARCHAR(100),
@APIPath_7e2a04b6 NVARCHAR(500),
@ResponseDataKey_7e2a04b6 NVARCHAR(255),
@DefaultPageSize_7e2a04b6 INT,
@SupportsPagination_7e2a04b6 BIT,
@PaginationType_7e2a04b6 NVARCHAR(20),
@SupportsIncrementalSync_7e2a04b6 BIT,
@SupportsWrite_7e2a04b6 BIT,
@DefaultQueryParams_7e2a04b6 NVARCHAR(MAX),
@Configuration_7e2a04b6 NVARCHAR(MAX),
@Sequence_7e2a04b6 INT,
@Status_7e2a04b6 NVARCHAR(25),
@WriteAPIPath_7e2a04b6 NVARCHAR(500),
@WriteMethod_7e2a04b6 NVARCHAR(10),
@DeleteMethod_7e2a04b6 NVARCHAR(10),
@IsCustom_7e2a04b6 BIT,
@CreateAPIPath_7e2a04b6 NVARCHAR(MAX),
@CreateMethod_7e2a04b6 NVARCHAR(20),
@CreateBodyShape_7e2a04b6 NVARCHAR(50),
@CreateBodyKey_7e2a04b6 NVARCHAR(100),
@CreateIDLocation_7e2a04b6 NVARCHAR(20),
@UpdateAPIPath_7e2a04b6 NVARCHAR(MAX),
@UpdateMethod_7e2a04b6 NVARCHAR(20),
@UpdateBodyShape_7e2a04b6 NVARCHAR(50),
@UpdateBodyKey_7e2a04b6 NVARCHAR(100),
@UpdateIDLocation_7e2a04b6 NVARCHAR(20),
@DeleteAPIPath_7e2a04b6 NVARCHAR(MAX),
@DeleteIDLocation_7e2a04b6 NVARCHAR(20),
@IncrementalWatermarkField_7e2a04b6 NVARCHAR(255),
@MetadataSource_7e2a04b6 NVARCHAR(20),
@SupportsCreate_7e2a04b6 BIT,
@SupportsUpdate_7e2a04b6 BIT,
@SupportsDelete_7e2a04b6 BIT,
@SyncStrategy_7e2a04b6 NVARCHAR(50),
@ContentHashApplicable_7e2a04b6 BIT,
@StableOrderingKey_7e2a04b6 NVARCHAR(255)
SET
  @ID_7e2a04b6 = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @IntegrationID_7e2a04b6 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_7e2a04b6 = N'Currency'
SET
  @DisplayName_7e2a04b6 = N'Currency'
SET
  @Description_7e2a04b6 = N'Active local and reporting currencies configured on the instance.'
SET
  @Category_7e2a04b6 = N'Reference'
SET
  @APIPath_7e2a04b6 = N'/api/v40#exportActiveCurrencies'
SET
  @DefaultPageSize_7e2a04b6 = 100
SET
  @SupportsPagination_7e2a04b6 = 0
SET
  @PaginationType_7e2a04b6 = N'None'
SET
  @SupportsIncrementalSync_7e2a04b6 = 0
SET
  @SupportsWrite_7e2a04b6 = 0
SET
  @Sequence_7e2a04b6 = 11
SET
  @Status_7e2a04b6 = N'Active'
SET
  @WriteMethod_7e2a04b6 = N'POST'
SET
  @DeleteMethod_7e2a04b6 = N'DELETE'
SET
  @IsCustom_7e2a04b6 = 0
SET
  @MetadataSource_7e2a04b6 = N'Declared'
SET
  @SupportsCreate_7e2a04b6 = 0
SET
  @SupportsUpdate_7e2a04b6 = 0
SET
  @SupportsDelete_7e2a04b6 = 0
SET
  @ContentHashApplicable_7e2a04b6 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_7e2a04b6,
  @IntegrationID = @IntegrationID_7e2a04b6,
  @Name = @Name_7e2a04b6,
  @DisplayName = @DisplayName_7e2a04b6,
  @Description = @Description_7e2a04b6,
  @Category = @Category_7e2a04b6,
  @APIPath = @APIPath_7e2a04b6,
  @ResponseDataKey = @ResponseDataKey_7e2a04b6,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_7e2a04b6,
  @SupportsPagination = @SupportsPagination_7e2a04b6,
  @PaginationType = @PaginationType_7e2a04b6,
  @SupportsIncrementalSync = @SupportsIncrementalSync_7e2a04b6,
  @SupportsWrite = @SupportsWrite_7e2a04b6,
  @DefaultQueryParams = @DefaultQueryParams_7e2a04b6,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_7e2a04b6,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_7e2a04b6,
  @Status = @Status_7e2a04b6,
  @WriteAPIPath = @WriteAPIPath_7e2a04b6,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_7e2a04b6,
  @DeleteMethod = @DeleteMethod_7e2a04b6,
  @IsCustom = @IsCustom_7e2a04b6,
  @CreateAPIPath = @CreateAPIPath_7e2a04b6,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_7e2a04b6,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_7e2a04b6,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_7e2a04b6,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_7e2a04b6,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_7e2a04b6,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_7e2a04b6,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_7e2a04b6,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_7e2a04b6,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_7e2a04b6,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_7e2a04b6,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_7e2a04b6,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_7e2a04b6,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_7e2a04b6,
  @SupportsCreate = @SupportsCreate_7e2a04b6,
  @SupportsUpdate = @SupportsUpdate_7e2a04b6,
  @SupportsDelete = @SupportsDelete_7e2a04b6,
  @SyncStrategy = @SyncStrategy_7e2a04b6,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_7e2a04b6,
  @StableOrderingKey = @StableOrderingKey_7e2a04b6,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_c8553eb7 UNIQUEIDENTIFIER,
@IntegrationID_c8553eb7 UNIQUEIDENTIFIER,
@Name_c8553eb7 NVARCHAR(255),
@DisplayName_c8553eb7 NVARCHAR(255),
@Description_c8553eb7 NVARCHAR(MAX),
@Category_c8553eb7 NVARCHAR(100),
@APIPath_c8553eb7 NVARCHAR(500),
@ResponseDataKey_c8553eb7 NVARCHAR(255),
@DefaultPageSize_c8553eb7 INT,
@SupportsPagination_c8553eb7 BIT,
@PaginationType_c8553eb7 NVARCHAR(20),
@SupportsIncrementalSync_c8553eb7 BIT,
@SupportsWrite_c8553eb7 BIT,
@DefaultQueryParams_c8553eb7 NVARCHAR(MAX),
@Configuration_c8553eb7 NVARCHAR(MAX),
@Sequence_c8553eb7 INT,
@Status_c8553eb7 NVARCHAR(25),
@WriteAPIPath_c8553eb7 NVARCHAR(500),
@WriteMethod_c8553eb7 NVARCHAR(10),
@DeleteMethod_c8553eb7 NVARCHAR(10),
@IsCustom_c8553eb7 BIT,
@CreateAPIPath_c8553eb7 NVARCHAR(MAX),
@CreateMethod_c8553eb7 NVARCHAR(20),
@CreateBodyShape_c8553eb7 NVARCHAR(50),
@CreateBodyKey_c8553eb7 NVARCHAR(100),
@CreateIDLocation_c8553eb7 NVARCHAR(20),
@UpdateAPIPath_c8553eb7 NVARCHAR(MAX),
@UpdateMethod_c8553eb7 NVARCHAR(20),
@UpdateBodyShape_c8553eb7 NVARCHAR(50),
@UpdateBodyKey_c8553eb7 NVARCHAR(100),
@UpdateIDLocation_c8553eb7 NVARCHAR(20),
@DeleteAPIPath_c8553eb7 NVARCHAR(MAX),
@DeleteIDLocation_c8553eb7 NVARCHAR(20),
@IncrementalWatermarkField_c8553eb7 NVARCHAR(255),
@MetadataSource_c8553eb7 NVARCHAR(20),
@SupportsCreate_c8553eb7 BIT,
@SupportsUpdate_c8553eb7 BIT,
@SupportsDelete_c8553eb7 BIT,
@SyncStrategy_c8553eb7 NVARCHAR(50),
@ContentHashApplicable_c8553eb7 BIT,
@StableOrderingKey_c8553eb7 NVARCHAR(255)
SET
  @ID_c8553eb7 = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @IntegrationID_c8553eb7 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_c8553eb7 = N'Calendar'
SET
  @DisplayName_c8553eb7 = N'Calendar'
SET
  @Description_c8553eb7 = N'Fiscal calendars configured in Adaptive Planning.'
SET
  @Category_c8553eb7 = N'Time'
SET
  @APIPath_c8553eb7 = N'/api/v40#exportCalendar'
SET
  @DefaultPageSize_c8553eb7 = 100
SET
  @SupportsPagination_c8553eb7 = 0
SET
  @PaginationType_c8553eb7 = N'None'
SET
  @SupportsIncrementalSync_c8553eb7 = 0
SET
  @SupportsWrite_c8553eb7 = 0
SET
  @Sequence_c8553eb7 = 12
SET
  @Status_c8553eb7 = N'Active'
SET
  @WriteMethod_c8553eb7 = N'POST'
SET
  @DeleteMethod_c8553eb7 = N'DELETE'
SET
  @IsCustom_c8553eb7 = 0
SET
  @MetadataSource_c8553eb7 = N'Declared'
SET
  @SupportsCreate_c8553eb7 = 0
SET
  @SupportsUpdate_c8553eb7 = 0
SET
  @SupportsDelete_c8553eb7 = 0
SET
  @ContentHashApplicable_c8553eb7 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_c8553eb7,
  @IntegrationID = @IntegrationID_c8553eb7,
  @Name = @Name_c8553eb7,
  @DisplayName = @DisplayName_c8553eb7,
  @Description = @Description_c8553eb7,
  @Category = @Category_c8553eb7,
  @APIPath = @APIPath_c8553eb7,
  @ResponseDataKey = @ResponseDataKey_c8553eb7,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_c8553eb7,
  @SupportsPagination = @SupportsPagination_c8553eb7,
  @PaginationType = @PaginationType_c8553eb7,
  @SupportsIncrementalSync = @SupportsIncrementalSync_c8553eb7,
  @SupportsWrite = @SupportsWrite_c8553eb7,
  @DefaultQueryParams = @DefaultQueryParams_c8553eb7,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_c8553eb7,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_c8553eb7,
  @Status = @Status_c8553eb7,
  @WriteAPIPath = @WriteAPIPath_c8553eb7,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_c8553eb7,
  @DeleteMethod = @DeleteMethod_c8553eb7,
  @IsCustom = @IsCustom_c8553eb7,
  @CreateAPIPath = @CreateAPIPath_c8553eb7,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_c8553eb7,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_c8553eb7,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_c8553eb7,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_c8553eb7,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_c8553eb7,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_c8553eb7,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_c8553eb7,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_c8553eb7,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_c8553eb7,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_c8553eb7,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_c8553eb7,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_c8553eb7,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_c8553eb7,
  @SupportsCreate = @SupportsCreate_c8553eb7,
  @SupportsUpdate = @SupportsUpdate_c8553eb7,
  @SupportsDelete = @SupportsDelete_c8553eb7,
  @SyncStrategy = @SyncStrategy_c8553eb7,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_c8553eb7,
  @StableOrderingKey = @StableOrderingKey_c8553eb7,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_4e440c36 UNIQUEIDENTIFIER,
@IntegrationID_4e440c36 UNIQUEIDENTIFIER,
@Name_4e440c36 NVARCHAR(255),
@DisplayName_4e440c36 NVARCHAR(255),
@Description_4e440c36 NVARCHAR(MAX),
@Category_4e440c36 NVARCHAR(100),
@APIPath_4e440c36 NVARCHAR(500),
@ResponseDataKey_4e440c36 NVARCHAR(255),
@DefaultPageSize_4e440c36 INT,
@SupportsPagination_4e440c36 BIT,
@PaginationType_4e440c36 NVARCHAR(20),
@SupportsIncrementalSync_4e440c36 BIT,
@SupportsWrite_4e440c36 BIT,
@DefaultQueryParams_4e440c36 NVARCHAR(MAX),
@Configuration_4e440c36 NVARCHAR(MAX),
@Sequence_4e440c36 INT,
@Status_4e440c36 NVARCHAR(25),
@WriteAPIPath_4e440c36 NVARCHAR(500),
@WriteMethod_4e440c36 NVARCHAR(10),
@DeleteMethod_4e440c36 NVARCHAR(10),
@IsCustom_4e440c36 BIT,
@CreateAPIPath_4e440c36 NVARCHAR(MAX),
@CreateMethod_4e440c36 NVARCHAR(20),
@CreateBodyShape_4e440c36 NVARCHAR(50),
@CreateBodyKey_4e440c36 NVARCHAR(100),
@CreateIDLocation_4e440c36 NVARCHAR(20),
@UpdateAPIPath_4e440c36 NVARCHAR(MAX),
@UpdateMethod_4e440c36 NVARCHAR(20),
@UpdateBodyShape_4e440c36 NVARCHAR(50),
@UpdateBodyKey_4e440c36 NVARCHAR(100),
@UpdateIDLocation_4e440c36 NVARCHAR(20),
@DeleteAPIPath_4e440c36 NVARCHAR(MAX),
@DeleteIDLocation_4e440c36 NVARCHAR(20),
@IncrementalWatermarkField_4e440c36 NVARCHAR(255),
@MetadataSource_4e440c36 NVARCHAR(20),
@SupportsCreate_4e440c36 BIT,
@SupportsUpdate_4e440c36 BIT,
@SupportsDelete_4e440c36 BIT,
@SyncStrategy_4e440c36 NVARCHAR(50),
@ContentHashApplicable_4e440c36 BIT,
@StableOrderingKey_4e440c36 NVARCHAR(255)
SET
  @ID_4e440c36 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @IntegrationID_4e440c36 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_4e440c36 = N'TimeStratum'
SET
  @DisplayName_4e440c36 = N'Time Stratum'
SET
  @Description_4e440c36 = N'Time hierarchy levels (such as Year, Quarter, and Month) from exportTime.'
SET
  @Category_4e440c36 = N'Time'
SET
  @APIPath_4e440c36 = N'/api/v40#exportTime/TimeStratum'
SET
  @DefaultPageSize_4e440c36 = 100
SET
  @SupportsPagination_4e440c36 = 0
SET
  @PaginationType_4e440c36 = N'None'
SET
  @SupportsIncrementalSync_4e440c36 = 0
SET
  @SupportsWrite_4e440c36 = 0
SET
  @Sequence_4e440c36 = 13
SET
  @Status_4e440c36 = N'Active'
SET
  @WriteMethod_4e440c36 = N'POST'
SET
  @DeleteMethod_4e440c36 = N'DELETE'
SET
  @IsCustom_4e440c36 = 0
SET
  @MetadataSource_4e440c36 = N'Declared'
SET
  @SupportsCreate_4e440c36 = 0
SET
  @SupportsUpdate_4e440c36 = 0
SET
  @SupportsDelete_4e440c36 = 0
SET
  @ContentHashApplicable_4e440c36 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_4e440c36,
  @IntegrationID = @IntegrationID_4e440c36,
  @Name = @Name_4e440c36,
  @DisplayName = @DisplayName_4e440c36,
  @Description = @Description_4e440c36,
  @Category = @Category_4e440c36,
  @APIPath = @APIPath_4e440c36,
  @ResponseDataKey = @ResponseDataKey_4e440c36,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_4e440c36,
  @SupportsPagination = @SupportsPagination_4e440c36,
  @PaginationType = @PaginationType_4e440c36,
  @SupportsIncrementalSync = @SupportsIncrementalSync_4e440c36,
  @SupportsWrite = @SupportsWrite_4e440c36,
  @DefaultQueryParams = @DefaultQueryParams_4e440c36,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_4e440c36,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_4e440c36,
  @Status = @Status_4e440c36,
  @WriteAPIPath = @WriteAPIPath_4e440c36,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_4e440c36,
  @DeleteMethod = @DeleteMethod_4e440c36,
  @IsCustom = @IsCustom_4e440c36,
  @CreateAPIPath = @CreateAPIPath_4e440c36,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_4e440c36,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_4e440c36,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_4e440c36,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_4e440c36,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_4e440c36,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_4e440c36,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_4e440c36,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_4e440c36,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_4e440c36,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_4e440c36,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_4e440c36,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_4e440c36,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_4e440c36,
  @SupportsCreate = @SupportsCreate_4e440c36,
  @SupportsUpdate = @SupportsUpdate_4e440c36,
  @SupportsDelete = @SupportsDelete_4e440c36,
  @SyncStrategy = @SyncStrategy_4e440c36,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_4e440c36,
  @StableOrderingKey = @StableOrderingKey_4e440c36,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_dd7427cb UNIQUEIDENTIFIER,
@IntegrationID_dd7427cb UNIQUEIDENTIFIER,
@Name_dd7427cb NVARCHAR(255),
@DisplayName_dd7427cb NVARCHAR(255),
@Description_dd7427cb NVARCHAR(MAX),
@Category_dd7427cb NVARCHAR(100),
@APIPath_dd7427cb NVARCHAR(500),
@ResponseDataKey_dd7427cb NVARCHAR(255),
@DefaultPageSize_dd7427cb INT,
@SupportsPagination_dd7427cb BIT,
@PaginationType_dd7427cb NVARCHAR(20),
@SupportsIncrementalSync_dd7427cb BIT,
@SupportsWrite_dd7427cb BIT,
@DefaultQueryParams_dd7427cb NVARCHAR(MAX),
@Configuration_dd7427cb NVARCHAR(MAX),
@Sequence_dd7427cb INT,
@Status_dd7427cb NVARCHAR(25),
@WriteAPIPath_dd7427cb NVARCHAR(500),
@WriteMethod_dd7427cb NVARCHAR(10),
@DeleteMethod_dd7427cb NVARCHAR(10),
@IsCustom_dd7427cb BIT,
@CreateAPIPath_dd7427cb NVARCHAR(MAX),
@CreateMethod_dd7427cb NVARCHAR(20),
@CreateBodyShape_dd7427cb NVARCHAR(50),
@CreateBodyKey_dd7427cb NVARCHAR(100),
@CreateIDLocation_dd7427cb NVARCHAR(20),
@UpdateAPIPath_dd7427cb NVARCHAR(MAX),
@UpdateMethod_dd7427cb NVARCHAR(20),
@UpdateBodyShape_dd7427cb NVARCHAR(50),
@UpdateBodyKey_dd7427cb NVARCHAR(100),
@UpdateIDLocation_dd7427cb NVARCHAR(20),
@DeleteAPIPath_dd7427cb NVARCHAR(MAX),
@DeleteIDLocation_dd7427cb NVARCHAR(20),
@IncrementalWatermarkField_dd7427cb NVARCHAR(255),
@MetadataSource_dd7427cb NVARCHAR(20),
@SupportsCreate_dd7427cb BIT,
@SupportsUpdate_dd7427cb BIT,
@SupportsDelete_dd7427cb BIT,
@SyncStrategy_dd7427cb NVARCHAR(50),
@ContentHashApplicable_dd7427cb BIT,
@StableOrderingKey_dd7427cb NVARCHAR(255)
SET
  @ID_dd7427cb = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @IntegrationID_dd7427cb = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_dd7427cb = N'TimePeriod'
SET
  @DisplayName_dd7427cb = N'Time Period'
SET
  @Description_dd7427cb = N'Fiscal time periods and date boundaries from exportTime.'
SET
  @Category_dd7427cb = N'Time'
SET
  @APIPath_dd7427cb = N'/api/v40#exportTime/TimePeriod'
SET
  @DefaultPageSize_dd7427cb = 100
SET
  @SupportsPagination_dd7427cb = 0
SET
  @PaginationType_dd7427cb = N'None'
SET
  @SupportsIncrementalSync_dd7427cb = 0
SET
  @SupportsWrite_dd7427cb = 0
SET
  @Sequence_dd7427cb = 14
SET
  @Status_dd7427cb = N'Active'
SET
  @WriteMethod_dd7427cb = N'POST'
SET
  @DeleteMethod_dd7427cb = N'DELETE'
SET
  @IsCustom_dd7427cb = 0
SET
  @MetadataSource_dd7427cb = N'Declared'
SET
  @SupportsCreate_dd7427cb = 0
SET
  @SupportsUpdate_dd7427cb = 0
SET
  @SupportsDelete_dd7427cb = 0
SET
  @ContentHashApplicable_dd7427cb = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_dd7427cb,
  @IntegrationID = @IntegrationID_dd7427cb,
  @Name = @Name_dd7427cb,
  @DisplayName = @DisplayName_dd7427cb,
  @Description = @Description_dd7427cb,
  @Category = @Category_dd7427cb,
  @APIPath = @APIPath_dd7427cb,
  @ResponseDataKey = @ResponseDataKey_dd7427cb,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_dd7427cb,
  @SupportsPagination = @SupportsPagination_dd7427cb,
  @PaginationType = @PaginationType_dd7427cb,
  @SupportsIncrementalSync = @SupportsIncrementalSync_dd7427cb,
  @SupportsWrite = @SupportsWrite_dd7427cb,
  @DefaultQueryParams = @DefaultQueryParams_dd7427cb,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_dd7427cb,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_dd7427cb,
  @Status = @Status_dd7427cb,
  @WriteAPIPath = @WriteAPIPath_dd7427cb,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_dd7427cb,
  @DeleteMethod = @DeleteMethod_dd7427cb,
  @IsCustom = @IsCustom_dd7427cb,
  @CreateAPIPath = @CreateAPIPath_dd7427cb,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_dd7427cb,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_dd7427cb,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_dd7427cb,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_dd7427cb,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_dd7427cb,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_dd7427cb,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_dd7427cb,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_dd7427cb,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_dd7427cb,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_dd7427cb,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_dd7427cb,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_dd7427cb,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_dd7427cb,
  @SupportsCreate = @SupportsCreate_dd7427cb,
  @SupportsUpdate = @SupportsUpdate_dd7427cb,
  @SupportsDelete = @SupportsDelete_dd7427cb,
  @SyncStrategy = @SyncStrategy_dd7427cb,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_dd7427cb,
  @StableOrderingKey = @StableOrderingKey_dd7427cb,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_e98f8e9d UNIQUEIDENTIFIER,
@IntegrationID_e98f8e9d UNIQUEIDENTIFIER,
@Name_e98f8e9d NVARCHAR(255),
@DisplayName_e98f8e9d NVARCHAR(255),
@Description_e98f8e9d NVARCHAR(MAX),
@Category_e98f8e9d NVARCHAR(100),
@APIPath_e98f8e9d NVARCHAR(500),
@ResponseDataKey_e98f8e9d NVARCHAR(255),
@DefaultPageSize_e98f8e9d INT,
@SupportsPagination_e98f8e9d BIT,
@PaginationType_e98f8e9d NVARCHAR(20),
@SupportsIncrementalSync_e98f8e9d BIT,
@SupportsWrite_e98f8e9d BIT,
@DefaultQueryParams_e98f8e9d NVARCHAR(MAX),
@Configuration_e98f8e9d NVARCHAR(MAX),
@Sequence_e98f8e9d INT,
@Status_e98f8e9d NVARCHAR(25),
@WriteAPIPath_e98f8e9d NVARCHAR(500),
@WriteMethod_e98f8e9d NVARCHAR(10),
@DeleteMethod_e98f8e9d NVARCHAR(10),
@IsCustom_e98f8e9d BIT,
@CreateAPIPath_e98f8e9d NVARCHAR(MAX),
@CreateMethod_e98f8e9d NVARCHAR(20),
@CreateBodyShape_e98f8e9d NVARCHAR(50),
@CreateBodyKey_e98f8e9d NVARCHAR(100),
@CreateIDLocation_e98f8e9d NVARCHAR(20),
@UpdateAPIPath_e98f8e9d NVARCHAR(MAX),
@UpdateMethod_e98f8e9d NVARCHAR(20),
@UpdateBodyShape_e98f8e9d NVARCHAR(50),
@UpdateBodyKey_e98f8e9d NVARCHAR(100),
@UpdateIDLocation_e98f8e9d NVARCHAR(20),
@DeleteAPIPath_e98f8e9d NVARCHAR(MAX),
@DeleteIDLocation_e98f8e9d NVARCHAR(20),
@IncrementalWatermarkField_e98f8e9d NVARCHAR(255),
@MetadataSource_e98f8e9d NVARCHAR(20),
@SupportsCreate_e98f8e9d BIT,
@SupportsUpdate_e98f8e9d BIT,
@SupportsDelete_e98f8e9d BIT,
@SyncStrategy_e98f8e9d NVARCHAR(50),
@ContentHashApplicable_e98f8e9d BIT,
@StableOrderingKey_e98f8e9d NVARCHAR(255)
SET
  @ID_e98f8e9d = '64AD0B9F-086C-48E4-BADE-A17B8D947CFC'
SET
  @IntegrationID_e98f8e9d = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_e98f8e9d = N'Locale'
SET
  @DisplayName_e98f8e9d = N'Locale'
SET
  @Description_e98f8e9d = N'Formatting locales enabled on the Adaptive Planning instance.'
SET
  @Category_e98f8e9d = N'Reference'
SET
  @APIPath_e98f8e9d = N'/api/v40#exportLocales'
SET
  @DefaultPageSize_e98f8e9d = 100
SET
  @SupportsPagination_e98f8e9d = 0
SET
  @PaginationType_e98f8e9d = N'None'
SET
  @SupportsIncrementalSync_e98f8e9d = 0
SET
  @SupportsWrite_e98f8e9d = 0
SET
  @Sequence_e98f8e9d = 15
SET
  @Status_e98f8e9d = N'Active'
SET
  @WriteMethod_e98f8e9d = N'POST'
SET
  @DeleteMethod_e98f8e9d = N'DELETE'
SET
  @IsCustom_e98f8e9d = 0
SET
  @MetadataSource_e98f8e9d = N'Declared'
SET
  @SupportsCreate_e98f8e9d = 0
SET
  @SupportsUpdate_e98f8e9d = 0
SET
  @SupportsDelete_e98f8e9d = 0
SET
  @ContentHashApplicable_e98f8e9d = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_e98f8e9d,
  @IntegrationID = @IntegrationID_e98f8e9d,
  @Name = @Name_e98f8e9d,
  @DisplayName = @DisplayName_e98f8e9d,
  @Description = @Description_e98f8e9d,
  @Category = @Category_e98f8e9d,
  @APIPath = @APIPath_e98f8e9d,
  @ResponseDataKey = @ResponseDataKey_e98f8e9d,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_e98f8e9d,
  @SupportsPagination = @SupportsPagination_e98f8e9d,
  @PaginationType = @PaginationType_e98f8e9d,
  @SupportsIncrementalSync = @SupportsIncrementalSync_e98f8e9d,
  @SupportsWrite = @SupportsWrite_e98f8e9d,
  @DefaultQueryParams = @DefaultQueryParams_e98f8e9d,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_e98f8e9d,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_e98f8e9d,
  @Status = @Status_e98f8e9d,
  @WriteAPIPath = @WriteAPIPath_e98f8e9d,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_e98f8e9d,
  @DeleteMethod = @DeleteMethod_e98f8e9d,
  @IsCustom = @IsCustom_e98f8e9d,
  @CreateAPIPath = @CreateAPIPath_e98f8e9d,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_e98f8e9d,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_e98f8e9d,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_e98f8e9d,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_e98f8e9d,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_e98f8e9d,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_e98f8e9d,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_e98f8e9d,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_e98f8e9d,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_e98f8e9d,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_e98f8e9d,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_e98f8e9d,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_e98f8e9d,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_e98f8e9d,
  @SupportsCreate = @SupportsCreate_e98f8e9d,
  @SupportsUpdate = @SupportsUpdate_e98f8e9d,
  @SupportsDelete = @SupportsDelete_e98f8e9d,
  @SyncStrategy = @SyncStrategy_e98f8e9d,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_e98f8e9d,
  @StableOrderingKey = @StableOrderingKey_e98f8e9d,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_c8b50a52 UNIQUEIDENTIFIER,
@IntegrationID_c8b50a52 UNIQUEIDENTIFIER,
@Name_c8b50a52 NVARCHAR(255),
@DisplayName_c8b50a52 NVARCHAR(255),
@Description_c8b50a52 NVARCHAR(MAX),
@Category_c8b50a52 NVARCHAR(100),
@APIPath_c8b50a52 NVARCHAR(500),
@ResponseDataKey_c8b50a52 NVARCHAR(255),
@DefaultPageSize_c8b50a52 INT,
@SupportsPagination_c8b50a52 BIT,
@PaginationType_c8b50a52 NVARCHAR(20),
@SupportsIncrementalSync_c8b50a52 BIT,
@SupportsWrite_c8b50a52 BIT,
@DefaultQueryParams_c8b50a52 NVARCHAR(MAX),
@Configuration_c8b50a52 NVARCHAR(MAX),
@Sequence_c8b50a52 INT,
@Status_c8b50a52 NVARCHAR(25),
@WriteAPIPath_c8b50a52 NVARCHAR(500),
@WriteMethod_c8b50a52 NVARCHAR(10),
@DeleteMethod_c8b50a52 NVARCHAR(10),
@IsCustom_c8b50a52 BIT,
@CreateAPIPath_c8b50a52 NVARCHAR(MAX),
@CreateMethod_c8b50a52 NVARCHAR(20),
@CreateBodyShape_c8b50a52 NVARCHAR(50),
@CreateBodyKey_c8b50a52 NVARCHAR(100),
@CreateIDLocation_c8b50a52 NVARCHAR(20),
@UpdateAPIPath_c8b50a52 NVARCHAR(MAX),
@UpdateMethod_c8b50a52 NVARCHAR(20),
@UpdateBodyShape_c8b50a52 NVARCHAR(50),
@UpdateBodyKey_c8b50a52 NVARCHAR(100),
@UpdateIDLocation_c8b50a52 NVARCHAR(20),
@DeleteAPIPath_c8b50a52 NVARCHAR(MAX),
@DeleteIDLocation_c8b50a52 NVARCHAR(20),
@IncrementalWatermarkField_c8b50a52 NVARCHAR(255),
@MetadataSource_c8b50a52 NVARCHAR(20),
@SupportsCreate_c8b50a52 BIT,
@SupportsUpdate_c8b50a52 BIT,
@SupportsDelete_c8b50a52 BIT,
@SyncStrategy_c8b50a52 NVARCHAR(50),
@ContentHashApplicable_c8b50a52 BIT,
@StableOrderingKey_c8b50a52 NVARCHAR(255)
SET
  @ID_c8b50a52 = '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF'
SET
  @IntegrationID_c8b50a52 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_c8b50a52 = N'Role'
SET
  @DisplayName_c8b50a52 = N'Role'
SET
  @Description_c8b50a52 = N'Security roles and assigned permissions configured in Adaptive Planning.'
SET
  @Category_c8b50a52 = N'Security'
SET
  @APIPath_c8b50a52 = N'/api/v40#exportRoles'
SET
  @DefaultPageSize_c8b50a52 = 100
SET
  @SupportsPagination_c8b50a52 = 0
SET
  @PaginationType_c8b50a52 = N'None'
SET
  @SupportsIncrementalSync_c8b50a52 = 0
SET
  @SupportsWrite_c8b50a52 = 0
SET
  @Sequence_c8b50a52 = 16
SET
  @Status_c8b50a52 = N'Active'
SET
  @WriteMethod_c8b50a52 = N'POST'
SET
  @DeleteMethod_c8b50a52 = N'DELETE'
SET
  @IsCustom_c8b50a52 = 0
SET
  @MetadataSource_c8b50a52 = N'Declared'
SET
  @SupportsCreate_c8b50a52 = 0
SET
  @SupportsUpdate_c8b50a52 = 0
SET
  @SupportsDelete_c8b50a52 = 0
SET
  @ContentHashApplicable_c8b50a52 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_c8b50a52,
  @IntegrationID = @IntegrationID_c8b50a52,
  @Name = @Name_c8b50a52,
  @DisplayName = @DisplayName_c8b50a52,
  @Description = @Description_c8b50a52,
  @Category = @Category_c8b50a52,
  @APIPath = @APIPath_c8b50a52,
  @ResponseDataKey = @ResponseDataKey_c8b50a52,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_c8b50a52,
  @SupportsPagination = @SupportsPagination_c8b50a52,
  @PaginationType = @PaginationType_c8b50a52,
  @SupportsIncrementalSync = @SupportsIncrementalSync_c8b50a52,
  @SupportsWrite = @SupportsWrite_c8b50a52,
  @DefaultQueryParams = @DefaultQueryParams_c8b50a52,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_c8b50a52,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_c8b50a52,
  @Status = @Status_c8b50a52,
  @WriteAPIPath = @WriteAPIPath_c8b50a52,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_c8b50a52,
  @DeleteMethod = @DeleteMethod_c8b50a52,
  @IsCustom = @IsCustom_c8b50a52,
  @CreateAPIPath = @CreateAPIPath_c8b50a52,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_c8b50a52,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_c8b50a52,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_c8b50a52,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_c8b50a52,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_c8b50a52,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_c8b50a52,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_c8b50a52,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_c8b50a52,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_c8b50a52,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_c8b50a52,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_c8b50a52,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_c8b50a52,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_c8b50a52,
  @SupportsCreate = @SupportsCreate_c8b50a52,
  @SupportsUpdate = @SupportsUpdate_c8b50a52,
  @SupportsDelete = @SupportsDelete_c8b50a52,
  @SyncStrategy = @SyncStrategy_c8b50a52,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_c8b50a52,
  @StableOrderingKey = @StableOrderingKey_c8b50a52,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_6599ea3b UNIQUEIDENTIFIER,
@IntegrationID_6599ea3b UNIQUEIDENTIFIER,
@Name_6599ea3b NVARCHAR(255),
@DisplayName_6599ea3b NVARCHAR(255),
@Description_6599ea3b NVARCHAR(MAX),
@Category_6599ea3b NVARCHAR(100),
@APIPath_6599ea3b NVARCHAR(500),
@ResponseDataKey_6599ea3b NVARCHAR(255),
@DefaultPageSize_6599ea3b INT,
@SupportsPagination_6599ea3b BIT,
@PaginationType_6599ea3b NVARCHAR(20),
@SupportsIncrementalSync_6599ea3b BIT,
@SupportsWrite_6599ea3b BIT,
@DefaultQueryParams_6599ea3b NVARCHAR(MAX),
@Configuration_6599ea3b NVARCHAR(MAX),
@Sequence_6599ea3b INT,
@Status_6599ea3b NVARCHAR(25),
@WriteAPIPath_6599ea3b NVARCHAR(500),
@WriteMethod_6599ea3b NVARCHAR(10),
@DeleteMethod_6599ea3b NVARCHAR(10),
@IsCustom_6599ea3b BIT,
@CreateAPIPath_6599ea3b NVARCHAR(MAX),
@CreateMethod_6599ea3b NVARCHAR(20),
@CreateBodyShape_6599ea3b NVARCHAR(50),
@CreateBodyKey_6599ea3b NVARCHAR(100),
@CreateIDLocation_6599ea3b NVARCHAR(20),
@UpdateAPIPath_6599ea3b NVARCHAR(MAX),
@UpdateMethod_6599ea3b NVARCHAR(20),
@UpdateBodyShape_6599ea3b NVARCHAR(50),
@UpdateBodyKey_6599ea3b NVARCHAR(100),
@UpdateIDLocation_6599ea3b NVARCHAR(20),
@DeleteAPIPath_6599ea3b NVARCHAR(MAX),
@DeleteIDLocation_6599ea3b NVARCHAR(20),
@IncrementalWatermarkField_6599ea3b NVARCHAR(255),
@MetadataSource_6599ea3b NVARCHAR(20),
@SupportsCreate_6599ea3b BIT,
@SupportsUpdate_6599ea3b BIT,
@SupportsDelete_6599ea3b BIT,
@SyncStrategy_6599ea3b NVARCHAR(50),
@ContentHashApplicable_6599ea3b BIT,
@StableOrderingKey_6599ea3b NVARCHAR(255)
SET
  @ID_6599ea3b = '926A420A-9DB5-46C1-9375-BC27876DF88E'
SET
  @IntegrationID_6599ea3b = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_6599ea3b = N'Group'
SET
  @DisplayName_6599ea3b = N'Group'
SET
  @Description_6599ea3b = N'User security groups configured in Adaptive Planning.'
SET
  @Category_6599ea3b = N'Security'
SET
  @APIPath_6599ea3b = N'/api/v40#exportGroups'
SET
  @DefaultPageSize_6599ea3b = 100
SET
  @SupportsPagination_6599ea3b = 0
SET
  @PaginationType_6599ea3b = N'None'
SET
  @SupportsIncrementalSync_6599ea3b = 0
SET
  @SupportsWrite_6599ea3b = 0
SET
  @Sequence_6599ea3b = 17
SET
  @Status_6599ea3b = N'Active'
SET
  @WriteMethod_6599ea3b = N'POST'
SET
  @DeleteMethod_6599ea3b = N'DELETE'
SET
  @IsCustom_6599ea3b = 0
SET
  @MetadataSource_6599ea3b = N'Declared'
SET
  @SupportsCreate_6599ea3b = 0
SET
  @SupportsUpdate_6599ea3b = 0
SET
  @SupportsDelete_6599ea3b = 0
SET
  @ContentHashApplicable_6599ea3b = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_6599ea3b,
  @IntegrationID = @IntegrationID_6599ea3b,
  @Name = @Name_6599ea3b,
  @DisplayName = @DisplayName_6599ea3b,
  @Description = @Description_6599ea3b,
  @Category = @Category_6599ea3b,
  @APIPath = @APIPath_6599ea3b,
  @ResponseDataKey = @ResponseDataKey_6599ea3b,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_6599ea3b,
  @SupportsPagination = @SupportsPagination_6599ea3b,
  @PaginationType = @PaginationType_6599ea3b,
  @SupportsIncrementalSync = @SupportsIncrementalSync_6599ea3b,
  @SupportsWrite = @SupportsWrite_6599ea3b,
  @DefaultQueryParams = @DefaultQueryParams_6599ea3b,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_6599ea3b,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_6599ea3b,
  @Status = @Status_6599ea3b,
  @WriteAPIPath = @WriteAPIPath_6599ea3b,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_6599ea3b,
  @DeleteMethod = @DeleteMethod_6599ea3b,
  @IsCustom = @IsCustom_6599ea3b,
  @CreateAPIPath = @CreateAPIPath_6599ea3b,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_6599ea3b,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_6599ea3b,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_6599ea3b,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_6599ea3b,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_6599ea3b,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_6599ea3b,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_6599ea3b,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_6599ea3b,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_6599ea3b,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_6599ea3b,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_6599ea3b,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_6599ea3b,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_6599ea3b,
  @SupportsCreate = @SupportsCreate_6599ea3b,
  @SupportsUpdate = @SupportsUpdate_6599ea3b,
  @SupportsDelete = @SupportsDelete_6599ea3b,
  @SyncStrategy = @SyncStrategy_6599ea3b,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_6599ea3b,
  @StableOrderingKey = @StableOrderingKey_6599ea3b,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_69da2bbd UNIQUEIDENTIFIER,
@IntegrationID_69da2bbd UNIQUEIDENTIFIER,
@Name_69da2bbd NVARCHAR(255),
@DisplayName_69da2bbd NVARCHAR(255),
@Description_69da2bbd NVARCHAR(MAX),
@Category_69da2bbd NVARCHAR(100),
@APIPath_69da2bbd NVARCHAR(500),
@ResponseDataKey_69da2bbd NVARCHAR(255),
@DefaultPageSize_69da2bbd INT,
@SupportsPagination_69da2bbd BIT,
@PaginationType_69da2bbd NVARCHAR(20),
@SupportsIncrementalSync_69da2bbd BIT,
@SupportsWrite_69da2bbd BIT,
@DefaultQueryParams_69da2bbd NVARCHAR(MAX),
@Configuration_69da2bbd NVARCHAR(MAX),
@Sequence_69da2bbd INT,
@Status_69da2bbd NVARCHAR(25),
@WriteAPIPath_69da2bbd NVARCHAR(500),
@WriteMethod_69da2bbd NVARCHAR(10),
@DeleteMethod_69da2bbd NVARCHAR(10),
@IsCustom_69da2bbd BIT,
@CreateAPIPath_69da2bbd NVARCHAR(MAX),
@CreateMethod_69da2bbd NVARCHAR(20),
@CreateBodyShape_69da2bbd NVARCHAR(50),
@CreateBodyKey_69da2bbd NVARCHAR(100),
@CreateIDLocation_69da2bbd NVARCHAR(20),
@UpdateAPIPath_69da2bbd NVARCHAR(MAX),
@UpdateMethod_69da2bbd NVARCHAR(20),
@UpdateBodyShape_69da2bbd NVARCHAR(50),
@UpdateBodyKey_69da2bbd NVARCHAR(100),
@UpdateIDLocation_69da2bbd NVARCHAR(20),
@DeleteAPIPath_69da2bbd NVARCHAR(MAX),
@DeleteIDLocation_69da2bbd NVARCHAR(20),
@IncrementalWatermarkField_69da2bbd NVARCHAR(255),
@MetadataSource_69da2bbd NVARCHAR(20),
@SupportsCreate_69da2bbd BIT,
@SupportsUpdate_69da2bbd BIT,
@SupportsDelete_69da2bbd BIT,
@SyncStrategy_69da2bbd NVARCHAR(50),
@ContentHashApplicable_69da2bbd BIT,
@StableOrderingKey_69da2bbd NVARCHAR(255)
SET
  @ID_69da2bbd = '37FA01C7-C3EC-4651-9BCF-C91B8B196993'
SET
  @IntegrationID_69da2bbd = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_69da2bbd = N'PermissionSet'
SET
  @DisplayName_69da2bbd = N'Permission Set'
SET
  @Description_69da2bbd = N'Permission sets defined for access control in Adaptive Planning.'
SET
  @Category_69da2bbd = N'Security'
SET
  @APIPath_69da2bbd = N'/api/v40#exportPermissionSets'
SET
  @DefaultPageSize_69da2bbd = 100
SET
  @SupportsPagination_69da2bbd = 0
SET
  @PaginationType_69da2bbd = N'None'
SET
  @SupportsIncrementalSync_69da2bbd = 0
SET
  @SupportsWrite_69da2bbd = 0
SET
  @Sequence_69da2bbd = 18
SET
  @Status_69da2bbd = N'Active'
SET
  @WriteMethod_69da2bbd = N'POST'
SET
  @DeleteMethod_69da2bbd = N'DELETE'
SET
  @IsCustom_69da2bbd = 0
SET
  @MetadataSource_69da2bbd = N'Declared'
SET
  @SupportsCreate_69da2bbd = 0
SET
  @SupportsUpdate_69da2bbd = 0
SET
  @SupportsDelete_69da2bbd = 0
SET
  @ContentHashApplicable_69da2bbd = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_69da2bbd,
  @IntegrationID = @IntegrationID_69da2bbd,
  @Name = @Name_69da2bbd,
  @DisplayName = @DisplayName_69da2bbd,
  @Description = @Description_69da2bbd,
  @Category = @Category_69da2bbd,
  @APIPath = @APIPath_69da2bbd,
  @ResponseDataKey = @ResponseDataKey_69da2bbd,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_69da2bbd,
  @SupportsPagination = @SupportsPagination_69da2bbd,
  @PaginationType = @PaginationType_69da2bbd,
  @SupportsIncrementalSync = @SupportsIncrementalSync_69da2bbd,
  @SupportsWrite = @SupportsWrite_69da2bbd,
  @DefaultQueryParams = @DefaultQueryParams_69da2bbd,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_69da2bbd,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_69da2bbd,
  @Status = @Status_69da2bbd,
  @WriteAPIPath = @WriteAPIPath_69da2bbd,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_69da2bbd,
  @DeleteMethod = @DeleteMethod_69da2bbd,
  @IsCustom = @IsCustom_69da2bbd,
  @CreateAPIPath = @CreateAPIPath_69da2bbd,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_69da2bbd,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_69da2bbd,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_69da2bbd,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_69da2bbd,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_69da2bbd,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_69da2bbd,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_69da2bbd,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_69da2bbd,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_69da2bbd,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_69da2bbd,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_69da2bbd,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_69da2bbd,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_69da2bbd,
  @SupportsCreate = @SupportsCreate_69da2bbd,
  @SupportsUpdate = @SupportsUpdate_69da2bbd,
  @SupportsDelete = @SupportsDelete_69da2bbd,
  @SyncStrategy = @SyncStrategy_69da2bbd,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_69da2bbd,
  @StableOrderingKey = @StableOrderingKey_69da2bbd,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_555586c3 UNIQUEIDENTIFIER,
@IntegrationID_555586c3 UNIQUEIDENTIFIER,
@Name_555586c3 NVARCHAR(255),
@DisplayName_555586c3 NVARCHAR(255),
@Description_555586c3 NVARCHAR(MAX),
@Category_555586c3 NVARCHAR(100),
@APIPath_555586c3 NVARCHAR(500),
@ResponseDataKey_555586c3 NVARCHAR(255),
@DefaultPageSize_555586c3 INT,
@SupportsPagination_555586c3 BIT,
@PaginationType_555586c3 NVARCHAR(20),
@SupportsIncrementalSync_555586c3 BIT,
@SupportsWrite_555586c3 BIT,
@DefaultQueryParams_555586c3 NVARCHAR(MAX),
@Configuration_555586c3 NVARCHAR(MAX),
@Sequence_555586c3 INT,
@Status_555586c3 NVARCHAR(25),
@WriteAPIPath_555586c3 NVARCHAR(500),
@WriteMethod_555586c3 NVARCHAR(10),
@DeleteMethod_555586c3 NVARCHAR(10),
@IsCustom_555586c3 BIT,
@CreateAPIPath_555586c3 NVARCHAR(MAX),
@CreateMethod_555586c3 NVARCHAR(20),
@CreateBodyShape_555586c3 NVARCHAR(50),
@CreateBodyKey_555586c3 NVARCHAR(100),
@CreateIDLocation_555586c3 NVARCHAR(20),
@UpdateAPIPath_555586c3 NVARCHAR(MAX),
@UpdateMethod_555586c3 NVARCHAR(20),
@UpdateBodyShape_555586c3 NVARCHAR(50),
@UpdateBodyKey_555586c3 NVARCHAR(100),
@UpdateIDLocation_555586c3 NVARCHAR(20),
@DeleteAPIPath_555586c3 NVARCHAR(MAX),
@DeleteIDLocation_555586c3 NVARCHAR(20),
@IncrementalWatermarkField_555586c3 NVARCHAR(255),
@MetadataSource_555586c3 NVARCHAR(20),
@SupportsCreate_555586c3 BIT,
@SupportsUpdate_555586c3 BIT,
@SupportsDelete_555586c3 BIT,
@SyncStrategy_555586c3 NVARCHAR(50),
@ContentHashApplicable_555586c3 BIT,
@StableOrderingKey_555586c3 NVARCHAR(255)
SET
  @ID_555586c3 = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @IntegrationID_555586c3 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_555586c3 = N'User'
SET
  @DisplayName_555586c3 = N'User'
SET
  @Description_555586c3 = N'Adaptive Planning user accounts (requires User Admin permission).'
SET
  @Category_555586c3 = N'Security'
SET
  @APIPath_555586c3 = N'/api/v40#exportUsers'
SET
  @DefaultPageSize_555586c3 = 100
SET
  @SupportsPagination_555586c3 = 0
SET
  @PaginationType_555586c3 = N'None'
SET
  @SupportsIncrementalSync_555586c3 = 0
SET
  @SupportsWrite_555586c3 = 0
SET
  @Sequence_555586c3 = 19
SET
  @Status_555586c3 = N'Active'
SET
  @WriteMethod_555586c3 = N'POST'
SET
  @DeleteMethod_555586c3 = N'DELETE'
SET
  @IsCustom_555586c3 = 0
SET
  @MetadataSource_555586c3 = N'Declared'
SET
  @SupportsCreate_555586c3 = 0
SET
  @SupportsUpdate_555586c3 = 0
SET
  @SupportsDelete_555586c3 = 0
SET
  @ContentHashApplicable_555586c3 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_555586c3,
  @IntegrationID = @IntegrationID_555586c3,
  @Name = @Name_555586c3,
  @DisplayName = @DisplayName_555586c3,
  @Description = @Description_555586c3,
  @Category = @Category_555586c3,
  @APIPath = @APIPath_555586c3,
  @ResponseDataKey = @ResponseDataKey_555586c3,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_555586c3,
  @SupportsPagination = @SupportsPagination_555586c3,
  @PaginationType = @PaginationType_555586c3,
  @SupportsIncrementalSync = @SupportsIncrementalSync_555586c3,
  @SupportsWrite = @SupportsWrite_555586c3,
  @DefaultQueryParams = @DefaultQueryParams_555586c3,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_555586c3,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_555586c3,
  @Status = @Status_555586c3,
  @WriteAPIPath = @WriteAPIPath_555586c3,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_555586c3,
  @DeleteMethod = @DeleteMethod_555586c3,
  @IsCustom = @IsCustom_555586c3,
  @CreateAPIPath = @CreateAPIPath_555586c3,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_555586c3,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_555586c3,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_555586c3,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_555586c3,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_555586c3,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_555586c3,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_555586c3,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_555586c3,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_555586c3,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_555586c3,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_555586c3,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_555586c3,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_555586c3,
  @SupportsCreate = @SupportsCreate_555586c3,
  @SupportsUpdate = @SupportsUpdate_555586c3,
  @SupportsDelete = @SupportsDelete_555586c3,
  @SyncStrategy = @SyncStrategy_555586c3,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_555586c3,
  @StableOrderingKey = @StableOrderingKey_555586c3,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_d7f3e033 UNIQUEIDENTIFIER,
@IntegrationID_d7f3e033 UNIQUEIDENTIFIER,
@Name_d7f3e033 NVARCHAR(255),
@DisplayName_d7f3e033 NVARCHAR(255),
@Description_d7f3e033 NVARCHAR(MAX),
@Category_d7f3e033 NVARCHAR(100),
@APIPath_d7f3e033 NVARCHAR(500),
@ResponseDataKey_d7f3e033 NVARCHAR(255),
@DefaultPageSize_d7f3e033 INT,
@SupportsPagination_d7f3e033 BIT,
@PaginationType_d7f3e033 NVARCHAR(20),
@SupportsIncrementalSync_d7f3e033 BIT,
@SupportsWrite_d7f3e033 BIT,
@DefaultQueryParams_d7f3e033 NVARCHAR(MAX),
@Configuration_d7f3e033 NVARCHAR(MAX),
@Sequence_d7f3e033 INT,
@Status_d7f3e033 NVARCHAR(25),
@WriteAPIPath_d7f3e033 NVARCHAR(500),
@WriteMethod_d7f3e033 NVARCHAR(10),
@DeleteMethod_d7f3e033 NVARCHAR(10),
@IsCustom_d7f3e033 BIT,
@CreateAPIPath_d7f3e033 NVARCHAR(MAX),
@CreateMethod_d7f3e033 NVARCHAR(20),
@CreateBodyShape_d7f3e033 NVARCHAR(50),
@CreateBodyKey_d7f3e033 NVARCHAR(100),
@CreateIDLocation_d7f3e033 NVARCHAR(20),
@UpdateAPIPath_d7f3e033 NVARCHAR(MAX),
@UpdateMethod_d7f3e033 NVARCHAR(20),
@UpdateBodyShape_d7f3e033 NVARCHAR(50),
@UpdateBodyKey_d7f3e033 NVARCHAR(100),
@UpdateIDLocation_d7f3e033 NVARCHAR(20),
@DeleteAPIPath_d7f3e033 NVARCHAR(MAX),
@DeleteIDLocation_d7f3e033 NVARCHAR(20),
@IncrementalWatermarkField_d7f3e033 NVARCHAR(255),
@MetadataSource_d7f3e033 NVARCHAR(20),
@SupportsCreate_d7f3e033 BIT,
@SupportsUpdate_d7f3e033 BIT,
@SupportsDelete_d7f3e033 BIT,
@SyncStrategy_d7f3e033 NVARCHAR(50),
@ContentHashApplicable_d7f3e033 BIT,
@StableOrderingKey_d7f3e033 NVARCHAR(255)
SET
  @ID_d7f3e033 = '6DFCF332-90FD-4BB6-82AD-D315EFC50B28'
SET
  @IntegrationID_d7f3e033 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_d7f3e033 = N'Sheet'
SET
  @DisplayName_d7f3e033 = N'Sheet'
SET
  @Description_d7f3e033 = N'Standard, cube, modeled, and HTML sheets (requires sheet export permission).'
SET
  @Category_d7f3e033 = N'Planning Structure'
SET
  @APIPath_d7f3e033 = N'/api/v40#exportSheets'
SET
  @DefaultPageSize_d7f3e033 = 100
SET
  @SupportsPagination_d7f3e033 = 0
SET
  @PaginationType_d7f3e033 = N'None'
SET
  @SupportsIncrementalSync_d7f3e033 = 0
SET
  @SupportsWrite_d7f3e033 = 0
SET
  @Sequence_d7f3e033 = 20
SET
  @Status_d7f3e033 = N'Active'
SET
  @WriteMethod_d7f3e033 = N'POST'
SET
  @DeleteMethod_d7f3e033 = N'DELETE'
SET
  @IsCustom_d7f3e033 = 0
SET
  @MetadataSource_d7f3e033 = N'Declared'
SET
  @SupportsCreate_d7f3e033 = 0
SET
  @SupportsUpdate_d7f3e033 = 0
SET
  @SupportsDelete_d7f3e033 = 0
SET
  @ContentHashApplicable_d7f3e033 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_d7f3e033,
  @IntegrationID = @IntegrationID_d7f3e033,
  @Name = @Name_d7f3e033,
  @DisplayName = @DisplayName_d7f3e033,
  @Description = @Description_d7f3e033,
  @Category = @Category_d7f3e033,
  @APIPath = @APIPath_d7f3e033,
  @ResponseDataKey = @ResponseDataKey_d7f3e033,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_d7f3e033,
  @SupportsPagination = @SupportsPagination_d7f3e033,
  @PaginationType = @PaginationType_d7f3e033,
  @SupportsIncrementalSync = @SupportsIncrementalSync_d7f3e033,
  @SupportsWrite = @SupportsWrite_d7f3e033,
  @DefaultQueryParams = @DefaultQueryParams_d7f3e033,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_d7f3e033,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_d7f3e033,
  @Status = @Status_d7f3e033,
  @WriteAPIPath = @WriteAPIPath_d7f3e033,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_d7f3e033,
  @DeleteMethod = @DeleteMethod_d7f3e033,
  @IsCustom = @IsCustom_d7f3e033,
  @CreateAPIPath = @CreateAPIPath_d7f3e033,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_d7f3e033,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_d7f3e033,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_d7f3e033,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_d7f3e033,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_d7f3e033,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_d7f3e033,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_d7f3e033,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_d7f3e033,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_d7f3e033,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_d7f3e033,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_d7f3e033,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_d7f3e033,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_d7f3e033,
  @SupportsCreate = @SupportsCreate_d7f3e033,
  @SupportsUpdate = @SupportsUpdate_d7f3e033,
  @SupportsDelete = @SupportsDelete_d7f3e033,
  @SyncStrategy = @SyncStrategy_d7f3e033,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_d7f3e033,
  @StableOrderingKey = @StableOrderingKey_d7f3e033,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_c7c8dc86 UNIQUEIDENTIFIER,
@IntegrationID_c7c8dc86 UNIQUEIDENTIFIER,
@Name_c7c8dc86 NVARCHAR(255),
@DisplayName_c7c8dc86 NVARCHAR(255),
@Description_c7c8dc86 NVARCHAR(MAX),
@Category_c7c8dc86 NVARCHAR(100),
@APIPath_c7c8dc86 NVARCHAR(500),
@ResponseDataKey_c7c8dc86 NVARCHAR(255),
@DefaultPageSize_c7c8dc86 INT,
@SupportsPagination_c7c8dc86 BIT,
@PaginationType_c7c8dc86 NVARCHAR(20),
@SupportsIncrementalSync_c7c8dc86 BIT,
@SupportsWrite_c7c8dc86 BIT,
@DefaultQueryParams_c7c8dc86 NVARCHAR(MAX),
@Configuration_c7c8dc86 NVARCHAR(MAX),
@Sequence_c7c8dc86 INT,
@Status_c7c8dc86 NVARCHAR(25),
@WriteAPIPath_c7c8dc86 NVARCHAR(500),
@WriteMethod_c7c8dc86 NVARCHAR(10),
@DeleteMethod_c7c8dc86 NVARCHAR(10),
@IsCustom_c7c8dc86 BIT,
@CreateAPIPath_c7c8dc86 NVARCHAR(MAX),
@CreateMethod_c7c8dc86 NVARCHAR(20),
@CreateBodyShape_c7c8dc86 NVARCHAR(50),
@CreateBodyKey_c7c8dc86 NVARCHAR(100),
@CreateIDLocation_c7c8dc86 NVARCHAR(20),
@UpdateAPIPath_c7c8dc86 NVARCHAR(MAX),
@UpdateMethod_c7c8dc86 NVARCHAR(20),
@UpdateBodyShape_c7c8dc86 NVARCHAR(50),
@UpdateBodyKey_c7c8dc86 NVARCHAR(100),
@UpdateIDLocation_c7c8dc86 NVARCHAR(20),
@DeleteAPIPath_c7c8dc86 NVARCHAR(MAX),
@DeleteIDLocation_c7c8dc86 NVARCHAR(20),
@IncrementalWatermarkField_c7c8dc86 NVARCHAR(255),
@MetadataSource_c7c8dc86 NVARCHAR(20),
@SupportsCreate_c7c8dc86 BIT,
@SupportsUpdate_c7c8dc86 BIT,
@SupportsDelete_c7c8dc86 BIT,
@SyncStrategy_c7c8dc86 NVARCHAR(50),
@ContentHashApplicable_c7c8dc86 BIT,
@StableOrderingKey_c7c8dc86 NVARCHAR(255)
SET
  @ID_c7c8dc86 = 'FACA78F6-2ECD-404B-8161-9534D4A24676'
SET
  @IntegrationID_c7c8dc86 = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_c7c8dc86 = N'TransactionDefinition'
SET
  @DisplayName_c7c8dc86 = N'Transaction Definition'
SET
  @Description_c7c8dc86 = N'Configured transaction sheet definitions (requires IMP or MANAGE_TX permission).'
SET
  @Category_c7c8dc86 = N'Planning Structure'
SET
  @APIPath_c7c8dc86 = N'/api/v40#exportTransactionDefinition'
SET
  @DefaultPageSize_c7c8dc86 = 100
SET
  @SupportsPagination_c7c8dc86 = 0
SET
  @PaginationType_c7c8dc86 = N'None'
SET
  @SupportsIncrementalSync_c7c8dc86 = 0
SET
  @SupportsWrite_c7c8dc86 = 0
SET
  @Sequence_c7c8dc86 = 21
SET
  @Status_c7c8dc86 = N'Active'
SET
  @WriteMethod_c7c8dc86 = N'POST'
SET
  @DeleteMethod_c7c8dc86 = N'DELETE'
SET
  @IsCustom_c7c8dc86 = 0
SET
  @MetadataSource_c7c8dc86 = N'Declared'
SET
  @SupportsCreate_c7c8dc86 = 0
SET
  @SupportsUpdate_c7c8dc86 = 0
SET
  @SupportsDelete_c7c8dc86 = 0
SET
  @ContentHashApplicable_c7c8dc86 = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_c7c8dc86,
  @IntegrationID = @IntegrationID_c7c8dc86,
  @Name = @Name_c7c8dc86,
  @DisplayName = @DisplayName_c7c8dc86,
  @Description = @Description_c7c8dc86,
  @Category = @Category_c7c8dc86,
  @APIPath = @APIPath_c7c8dc86,
  @ResponseDataKey = @ResponseDataKey_c7c8dc86,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_c7c8dc86,
  @SupportsPagination = @SupportsPagination_c7c8dc86,
  @PaginationType = @PaginationType_c7c8dc86,
  @SupportsIncrementalSync = @SupportsIncrementalSync_c7c8dc86,
  @SupportsWrite = @SupportsWrite_c7c8dc86,
  @DefaultQueryParams = @DefaultQueryParams_c7c8dc86,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_c7c8dc86,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_c7c8dc86,
  @Status = @Status_c7c8dc86,
  @WriteAPIPath = @WriteAPIPath_c7c8dc86,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_c7c8dc86,
  @DeleteMethod = @DeleteMethod_c7c8dc86,
  @IsCustom = @IsCustom_c7c8dc86,
  @CreateAPIPath = @CreateAPIPath_c7c8dc86,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_c7c8dc86,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_c7c8dc86,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_c7c8dc86,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_c7c8dc86,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_c7c8dc86,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_c7c8dc86,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_c7c8dc86,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_c7c8dc86,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_c7c8dc86,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_c7c8dc86,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_c7c8dc86,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_c7c8dc86,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_c7c8dc86,
  @SupportsCreate = @SupportsCreate_c7c8dc86,
  @SupportsUpdate = @SupportsUpdate_c7c8dc86,
  @SupportsDelete = @SupportsDelete_c7c8dc86,
  @SyncStrategy = @SyncStrategy_c7c8dc86,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_c7c8dc86,
  @StableOrderingKey = @StableOrderingKey_c7c8dc86,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Objects (core SP call only)
DECLARE @ID_eda81a3c UNIQUEIDENTIFIER,
@IntegrationID_eda81a3c UNIQUEIDENTIFIER,
@Name_eda81a3c NVARCHAR(255),
@DisplayName_eda81a3c NVARCHAR(255),
@Description_eda81a3c NVARCHAR(MAX),
@Category_eda81a3c NVARCHAR(100),
@APIPath_eda81a3c NVARCHAR(500),
@ResponseDataKey_eda81a3c NVARCHAR(255),
@DefaultPageSize_eda81a3c INT,
@SupportsPagination_eda81a3c BIT,
@PaginationType_eda81a3c NVARCHAR(20),
@SupportsIncrementalSync_eda81a3c BIT,
@SupportsWrite_eda81a3c BIT,
@DefaultQueryParams_eda81a3c NVARCHAR(MAX),
@Configuration_eda81a3c NVARCHAR(MAX),
@Sequence_eda81a3c INT,
@Status_eda81a3c NVARCHAR(25),
@WriteAPIPath_eda81a3c NVARCHAR(500),
@WriteMethod_eda81a3c NVARCHAR(10),
@DeleteMethod_eda81a3c NVARCHAR(10),
@IsCustom_eda81a3c BIT,
@CreateAPIPath_eda81a3c NVARCHAR(MAX),
@CreateMethod_eda81a3c NVARCHAR(20),
@CreateBodyShape_eda81a3c NVARCHAR(50),
@CreateBodyKey_eda81a3c NVARCHAR(100),
@CreateIDLocation_eda81a3c NVARCHAR(20),
@UpdateAPIPath_eda81a3c NVARCHAR(MAX),
@UpdateMethod_eda81a3c NVARCHAR(20),
@UpdateBodyShape_eda81a3c NVARCHAR(50),
@UpdateBodyKey_eda81a3c NVARCHAR(100),
@UpdateIDLocation_eda81a3c NVARCHAR(20),
@DeleteAPIPath_eda81a3c NVARCHAR(MAX),
@DeleteIDLocation_eda81a3c NVARCHAR(20),
@IncrementalWatermarkField_eda81a3c NVARCHAR(255),
@MetadataSource_eda81a3c NVARCHAR(20),
@SupportsCreate_eda81a3c BIT,
@SupportsUpdate_eda81a3c BIT,
@SupportsDelete_eda81a3c BIT,
@SyncStrategy_eda81a3c NVARCHAR(50),
@ContentHashApplicable_eda81a3c BIT,
@StableOrderingKey_eda81a3c NVARCHAR(255)
SET
  @ID_eda81a3c = 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F'
SET
  @IntegrationID_eda81a3c = 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90'
SET
  @Name_eda81a3c = N'AccountData'
SET
  @DisplayName_eda81a3c = N'Account Data'
SET
  @Description_eda81a3c = N'Raw exportData CSV rows across versions (default: all non-virtual versions) with period columns preserved as returned.'
SET
  @Category_eda81a3c = N'Financial Data'
SET
  @APIPath_eda81a3c = N'/api/v40#exportData'
SET
  @DefaultPageSize_eda81a3c = 100
SET
  @SupportsPagination_eda81a3c = 1
SET
  @PaginationType_eda81a3c = N'Cursor'
SET
  @SupportsIncrementalSync_eda81a3c = 0
SET
  @SupportsWrite_eda81a3c = 0
SET
  @Sequence_eda81a3c = 22
SET
  @Status_eda81a3c = N'Active'
SET
  @WriteMethod_eda81a3c = N'POST'
SET
  @DeleteMethod_eda81a3c = N'DELETE'
SET
  @IsCustom_eda81a3c = 0
SET
  @MetadataSource_eda81a3c = N'Declared'
SET
  @SupportsCreate_eda81a3c = 0
SET
  @SupportsUpdate_eda81a3c = 0
SET
  @SupportsDelete_eda81a3c = 0
SET
  @ContentHashApplicable_eda81a3c = 1
EXEC [__mj].spCreateIntegrationObject @ID = @ID_eda81a3c,
  @IntegrationID = @IntegrationID_eda81a3c,
  @Name = @Name_eda81a3c,
  @DisplayName = @DisplayName_eda81a3c,
  @Description = @Description_eda81a3c,
  @Category = @Category_eda81a3c,
  @APIPath = @APIPath_eda81a3c,
  @ResponseDataKey = @ResponseDataKey_eda81a3c,
  @ResponseDataKey_Clear = 1,
  @DefaultPageSize = @DefaultPageSize_eda81a3c,
  @SupportsPagination = @SupportsPagination_eda81a3c,
  @PaginationType = @PaginationType_eda81a3c,
  @SupportsIncrementalSync = @SupportsIncrementalSync_eda81a3c,
  @SupportsWrite = @SupportsWrite_eda81a3c,
  @DefaultQueryParams = @DefaultQueryParams_eda81a3c,
  @DefaultQueryParams_Clear = 1,
  @Configuration = @Configuration_eda81a3c,
  @Configuration_Clear = 1,
  @Sequence = @Sequence_eda81a3c,
  @Status = @Status_eda81a3c,
  @WriteAPIPath = @WriteAPIPath_eda81a3c,
  @WriteAPIPath_Clear = 1,
  @WriteMethod = @WriteMethod_eda81a3c,
  @DeleteMethod = @DeleteMethod_eda81a3c,
  @IsCustom = @IsCustom_eda81a3c,
  @CreateAPIPath = @CreateAPIPath_eda81a3c,
  @CreateAPIPath_Clear = 1,
  @CreateMethod = @CreateMethod_eda81a3c,
  @CreateMethod_Clear = 1,
  @CreateBodyShape = @CreateBodyShape_eda81a3c,
  @CreateBodyShape_Clear = 1,
  @CreateBodyKey = @CreateBodyKey_eda81a3c,
  @CreateBodyKey_Clear = 1,
  @CreateIDLocation = @CreateIDLocation_eda81a3c,
  @CreateIDLocation_Clear = 1,
  @UpdateAPIPath = @UpdateAPIPath_eda81a3c,
  @UpdateAPIPath_Clear = 1,
  @UpdateMethod = @UpdateMethod_eda81a3c,
  @UpdateMethod_Clear = 1,
  @UpdateBodyShape = @UpdateBodyShape_eda81a3c,
  @UpdateBodyShape_Clear = 1,
  @UpdateBodyKey = @UpdateBodyKey_eda81a3c,
  @UpdateBodyKey_Clear = 1,
  @UpdateIDLocation = @UpdateIDLocation_eda81a3c,
  @UpdateIDLocation_Clear = 1,
  @DeleteAPIPath = @DeleteAPIPath_eda81a3c,
  @DeleteAPIPath_Clear = 1,
  @DeleteIDLocation = @DeleteIDLocation_eda81a3c,
  @DeleteIDLocation_Clear = 1,
  @IncrementalWatermarkField = @IncrementalWatermarkField_eda81a3c,
  @IncrementalWatermarkField_Clear = 1,
  @MetadataSource = @MetadataSource_eda81a3c,
  @SupportsCreate = @SupportsCreate_eda81a3c,
  @SupportsUpdate = @SupportsUpdate_eda81a3c,
  @SupportsDelete = @SupportsDelete_eda81a3c,
  @SyncStrategy = @SyncStrategy_eda81a3c,
  @SyncStrategy_Clear = 1,
  @ContentHashApplicable = @ContentHashApplicable_eda81a3c,
  @StableOrderingKey = @StableOrderingKey_eda81a3c,
  @StableOrderingKey_Clear = 1;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_3a2e1afb UNIQUEIDENTIFIER,
@IntegrationObjectID_3a2e1afb UNIQUEIDENTIFIER,
@Name_3a2e1afb NVARCHAR(255),
@DisplayName_3a2e1afb NVARCHAR(255),
@Description_3a2e1afb NVARCHAR(MAX),
@Category_3a2e1afb NVARCHAR(100),
@Type_3a2e1afb NVARCHAR(100),
@Length_3a2e1afb INT,
@Precision_3a2e1afb INT,
@Scale_3a2e1afb INT,
@AllowsNull_3a2e1afb BIT,
@DefaultValue_3a2e1afb NVARCHAR(255),
@IsPrimaryKey_3a2e1afb BIT,
@IsUniqueKey_3a2e1afb BIT,
@IsReadOnly_3a2e1afb BIT,
@IsRequired_3a2e1afb BIT,
@RelatedIntegrationObjectID_3a2e1afb UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_3a2e1afb NVARCHAR(255),
@Sequence_3a2e1afb INT,
@Configuration_3a2e1afb NVARCHAR(MAX),
@Status_3a2e1afb NVARCHAR(25),
@IsCustom_3a2e1afb BIT,
@MetadataSource_3a2e1afb NVARCHAR(20)
SET
  @ID_3a2e1afb = '0CEBA9D8-CF88-4E83-8A50-5E261CF2D3E1'
SET
  @IntegrationObjectID_3a2e1afb = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_3a2e1afb = N'code'
SET
  @DisplayName_3a2e1afb = N'Code'
SET
  @Description_3a2e1afb = N'Unique Adaptive Planning instance code.'
SET
  @Type_3a2e1afb = N'nvarchar'
SET
  @Length_3a2e1afb = 128
SET
  @AllowsNull_3a2e1afb = 0
SET
  @IsPrimaryKey_3a2e1afb = 1
SET
  @IsUniqueKey_3a2e1afb = 1
SET
  @IsReadOnly_3a2e1afb = 1
SET
  @IsRequired_3a2e1afb = 1
SET
  @Sequence_3a2e1afb = 1
SET
  @Status_3a2e1afb = N'Active'
SET
  @IsCustom_3a2e1afb = 0
SET
  @MetadataSource_3a2e1afb = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_3a2e1afb,
  @IntegrationObjectID = @IntegrationObjectID_3a2e1afb,
  @Name = @Name_3a2e1afb,
  @DisplayName = @DisplayName_3a2e1afb,
  @Description = @Description_3a2e1afb,
  @Category = @Category_3a2e1afb,
  @Category_Clear = 1,
  @Type = @Type_3a2e1afb,
  @Length = @Length_3a2e1afb,
  @Precision = @Precision_3a2e1afb,
  @Precision_Clear = 1,
  @Scale = @Scale_3a2e1afb,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_3a2e1afb,
  @DefaultValue = @DefaultValue_3a2e1afb,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_3a2e1afb,
  @IsUniqueKey = @IsUniqueKey_3a2e1afb,
  @IsReadOnly = @IsReadOnly_3a2e1afb,
  @IsRequired = @IsRequired_3a2e1afb,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_3a2e1afb,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_3a2e1afb,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_3a2e1afb,
  @Configuration = @Configuration_3a2e1afb,
  @Configuration_Clear = 1,
  @Status = @Status_3a2e1afb,
  @IsCustom = @IsCustom_3a2e1afb,
  @MetadataSource = @MetadataSource_3a2e1afb;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_20ae038b UNIQUEIDENTIFIER,
@IntegrationObjectID_20ae038b UNIQUEIDENTIFIER,
@Name_20ae038b NVARCHAR(255),
@DisplayName_20ae038b NVARCHAR(255),
@Description_20ae038b NVARCHAR(MAX),
@Category_20ae038b NVARCHAR(100),
@Type_20ae038b NVARCHAR(100),
@Length_20ae038b INT,
@Precision_20ae038b INT,
@Scale_20ae038b INT,
@AllowsNull_20ae038b BIT,
@DefaultValue_20ae038b NVARCHAR(255),
@IsPrimaryKey_20ae038b BIT,
@IsUniqueKey_20ae038b BIT,
@IsReadOnly_20ae038b BIT,
@IsRequired_20ae038b BIT,
@RelatedIntegrationObjectID_20ae038b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_20ae038b NVARCHAR(255),
@Sequence_20ae038b INT,
@Configuration_20ae038b NVARCHAR(MAX),
@Status_20ae038b NVARCHAR(25),
@IsCustom_20ae038b BIT,
@MetadataSource_20ae038b NVARCHAR(20)
SET
  @ID_20ae038b = 'ED1A069E-9834-4031-A699-042D00A20963'
SET
  @IntegrationObjectID_20ae038b = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_20ae038b = N'name'
SET
  @DisplayName_20ae038b = N'Name'
SET
  @Description_20ae038b = N'Display name of the instance.'
SET
  @Type_20ae038b = N'nvarchar'
SET
  @Length_20ae038b = 255
SET
  @AllowsNull_20ae038b = 1
SET
  @IsPrimaryKey_20ae038b = 0
SET
  @IsUniqueKey_20ae038b = 0
SET
  @IsReadOnly_20ae038b = 1
SET
  @IsRequired_20ae038b = 0
SET
  @Sequence_20ae038b = 2
SET
  @Status_20ae038b = N'Active'
SET
  @IsCustom_20ae038b = 0
SET
  @MetadataSource_20ae038b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_20ae038b,
  @IntegrationObjectID = @IntegrationObjectID_20ae038b,
  @Name = @Name_20ae038b,
  @DisplayName = @DisplayName_20ae038b,
  @Description = @Description_20ae038b,
  @Category = @Category_20ae038b,
  @Category_Clear = 1,
  @Type = @Type_20ae038b,
  @Length = @Length_20ae038b,
  @Precision = @Precision_20ae038b,
  @Precision_Clear = 1,
  @Scale = @Scale_20ae038b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_20ae038b,
  @DefaultValue = @DefaultValue_20ae038b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_20ae038b,
  @IsUniqueKey = @IsUniqueKey_20ae038b,
  @IsReadOnly = @IsReadOnly_20ae038b,
  @IsRequired = @IsRequired_20ae038b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_20ae038b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_20ae038b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_20ae038b,
  @Configuration = @Configuration_20ae038b,
  @Configuration_Clear = 1,
  @Status = @Status_20ae038b,
  @IsCustom = @IsCustom_20ae038b,
  @MetadataSource = @MetadataSource_20ae038b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_44060195 UNIQUEIDENTIFIER,
@IntegrationObjectID_44060195 UNIQUEIDENTIFIER,
@Name_44060195 NVARCHAR(255),
@DisplayName_44060195 NVARCHAR(255),
@Description_44060195 NVARCHAR(MAX),
@Category_44060195 NVARCHAR(100),
@Type_44060195 NVARCHAR(100),
@Length_44060195 INT,
@Precision_44060195 INT,
@Scale_44060195 INT,
@AllowsNull_44060195 BIT,
@DefaultValue_44060195 NVARCHAR(255),
@IsPrimaryKey_44060195 BIT,
@IsUniqueKey_44060195 BIT,
@IsReadOnly_44060195 BIT,
@IsRequired_44060195 BIT,
@RelatedIntegrationObjectID_44060195 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_44060195 NVARCHAR(255),
@Sequence_44060195 INT,
@Configuration_44060195 NVARCHAR(MAX),
@Status_44060195 NVARCHAR(25),
@IsCustom_44060195 BIT,
@MetadataSource_44060195 NVARCHAR(20)
SET
  @ID_44060195 = 'BEF8933C-5E54-4C05-9658-4D9D88372896'
SET
  @IntegrationObjectID_44060195 = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_44060195 = N'sessionTimeout'
SET
  @DisplayName_44060195 = N'Session Timeout'
SET
  @Description_44060195 = N'Configured UI session timeout in minutes.'
SET
  @Type_44060195 = N'integer'
SET
  @AllowsNull_44060195 = 1
SET
  @IsPrimaryKey_44060195 = 0
SET
  @IsUniqueKey_44060195 = 0
SET
  @IsReadOnly_44060195 = 1
SET
  @IsRequired_44060195 = 0
SET
  @Sequence_44060195 = 3
SET
  @Status_44060195 = N'Active'
SET
  @IsCustom_44060195 = 0
SET
  @MetadataSource_44060195 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_44060195,
  @IntegrationObjectID = @IntegrationObjectID_44060195,
  @Name = @Name_44060195,
  @DisplayName = @DisplayName_44060195,
  @Description = @Description_44060195,
  @Category = @Category_44060195,
  @Category_Clear = 1,
  @Type = @Type_44060195,
  @Length = @Length_44060195,
  @Length_Clear = 1,
  @Precision = @Precision_44060195,
  @Precision_Clear = 1,
  @Scale = @Scale_44060195,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_44060195,
  @DefaultValue = @DefaultValue_44060195,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_44060195,
  @IsUniqueKey = @IsUniqueKey_44060195,
  @IsReadOnly = @IsReadOnly_44060195,
  @IsRequired = @IsRequired_44060195,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_44060195,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_44060195,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_44060195,
  @Configuration = @Configuration_44060195,
  @Configuration_Clear = 1,
  @Status = @Status_44060195,
  @IsCustom = @IsCustom_44060195,
  @MetadataSource = @MetadataSource_44060195;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1883752e UNIQUEIDENTIFIER,
@IntegrationObjectID_1883752e UNIQUEIDENTIFIER,
@Name_1883752e NVARCHAR(255),
@DisplayName_1883752e NVARCHAR(255),
@Description_1883752e NVARCHAR(MAX),
@Category_1883752e NVARCHAR(100),
@Type_1883752e NVARCHAR(100),
@Length_1883752e INT,
@Precision_1883752e INT,
@Scale_1883752e INT,
@AllowsNull_1883752e BIT,
@DefaultValue_1883752e NVARCHAR(255),
@IsPrimaryKey_1883752e BIT,
@IsUniqueKey_1883752e BIT,
@IsReadOnly_1883752e BIT,
@IsRequired_1883752e BIT,
@RelatedIntegrationObjectID_1883752e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1883752e NVARCHAR(255),
@Sequence_1883752e INT,
@Configuration_1883752e NVARCHAR(MAX),
@Status_1883752e NVARCHAR(25),
@IsCustom_1883752e BIT,
@MetadataSource_1883752e NVARCHAR(20)
SET
  @ID_1883752e = '9A820323-9145-4872-9C05-2B0C647DCD97'
SET
  @IntegrationObjectID_1883752e = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_1883752e = N'systemCurrency'
SET
  @DisplayName_1883752e = N'System Currency'
SET
  @Description_1883752e = N'Base currency code configured on the instance.'
SET
  @Type_1883752e = N'nvarchar'
SET
  @Length_1883752e = 32
SET
  @AllowsNull_1883752e = 1
SET
  @IsPrimaryKey_1883752e = 0
SET
  @IsUniqueKey_1883752e = 0
SET
  @IsReadOnly_1883752e = 1
SET
  @IsRequired_1883752e = 0
SET
  @Sequence_1883752e = 4
SET
  @Status_1883752e = N'Active'
SET
  @IsCustom_1883752e = 0
SET
  @MetadataSource_1883752e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1883752e,
  @IntegrationObjectID = @IntegrationObjectID_1883752e,
  @Name = @Name_1883752e,
  @DisplayName = @DisplayName_1883752e,
  @Description = @Description_1883752e,
  @Category = @Category_1883752e,
  @Category_Clear = 1,
  @Type = @Type_1883752e,
  @Length = @Length_1883752e,
  @Precision = @Precision_1883752e,
  @Precision_Clear = 1,
  @Scale = @Scale_1883752e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1883752e,
  @DefaultValue = @DefaultValue_1883752e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1883752e,
  @IsUniqueKey = @IsUniqueKey_1883752e,
  @IsReadOnly = @IsReadOnly_1883752e,
  @IsRequired = @IsRequired_1883752e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1883752e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1883752e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_1883752e,
  @Configuration = @Configuration_1883752e,
  @Configuration_Clear = 1,
  @Status = @Status_1883752e,
  @IsCustom = @IsCustom_1883752e,
  @MetadataSource = @MetadataSource_1883752e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_2b071718 UNIQUEIDENTIFIER,
@IntegrationObjectID_2b071718 UNIQUEIDENTIFIER,
@Name_2b071718 NVARCHAR(255),
@DisplayName_2b071718 NVARCHAR(255),
@Description_2b071718 NVARCHAR(MAX),
@Category_2b071718 NVARCHAR(100),
@Type_2b071718 NVARCHAR(100),
@Length_2b071718 INT,
@Precision_2b071718 INT,
@Scale_2b071718 INT,
@AllowsNull_2b071718 BIT,
@DefaultValue_2b071718 NVARCHAR(255),
@IsPrimaryKey_2b071718 BIT,
@IsUniqueKey_2b071718 BIT,
@IsReadOnly_2b071718 BIT,
@IsRequired_2b071718 BIT,
@RelatedIntegrationObjectID_2b071718 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_2b071718 NVARCHAR(255),
@Sequence_2b071718 INT,
@Configuration_2b071718 NVARCHAR(MAX),
@Status_2b071718 NVARCHAR(25),
@IsCustom_2b071718 BIT,
@MetadataSource_2b071718 NVARCHAR(20)
SET
  @ID_2b071718 = '6EE1BEB7-2487-47E0-82D3-575E29F092DD'
SET
  @IntegrationObjectID_2b071718 = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_2b071718 = N'products'
SET
  @DisplayName_2b071718 = N'Products'
SET
  @Description_2b071718 = N'Enabled product modules on the instance.'
SET
  @Type_2b071718 = N'nvarchar'
SET
  @Length_2b071718 = 4000
SET
  @AllowsNull_2b071718 = 1
SET
  @IsPrimaryKey_2b071718 = 0
SET
  @IsUniqueKey_2b071718 = 0
SET
  @IsReadOnly_2b071718 = 1
SET
  @IsRequired_2b071718 = 0
SET
  @Sequence_2b071718 = 5
SET
  @Status_2b071718 = N'Active'
SET
  @IsCustom_2b071718 = 0
SET
  @MetadataSource_2b071718 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_2b071718,
  @IntegrationObjectID = @IntegrationObjectID_2b071718,
  @Name = @Name_2b071718,
  @DisplayName = @DisplayName_2b071718,
  @Description = @Description_2b071718,
  @Category = @Category_2b071718,
  @Category_Clear = 1,
  @Type = @Type_2b071718,
  @Length = @Length_2b071718,
  @Precision = @Precision_2b071718,
  @Precision_Clear = 1,
  @Scale = @Scale_2b071718,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_2b071718,
  @DefaultValue = @DefaultValue_2b071718,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_2b071718,
  @IsUniqueKey = @IsUniqueKey_2b071718,
  @IsReadOnly = @IsReadOnly_2b071718,
  @IsRequired = @IsRequired_2b071718,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_2b071718,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_2b071718,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_2b071718,
  @Configuration = @Configuration_2b071718,
  @Configuration_Clear = 1,
  @Status = @Status_2b071718,
  @IsCustom = @IsCustom_2b071718,
  @MetadataSource = @MetadataSource_2b071718;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1947c52f UNIQUEIDENTIFIER,
@IntegrationObjectID_1947c52f UNIQUEIDENTIFIER,
@Name_1947c52f NVARCHAR(255),
@DisplayName_1947c52f NVARCHAR(255),
@Description_1947c52f NVARCHAR(MAX),
@Category_1947c52f NVARCHAR(100),
@Type_1947c52f NVARCHAR(100),
@Length_1947c52f INT,
@Precision_1947c52f INT,
@Scale_1947c52f INT,
@AllowsNull_1947c52f BIT,
@DefaultValue_1947c52f NVARCHAR(255),
@IsPrimaryKey_1947c52f BIT,
@IsUniqueKey_1947c52f BIT,
@IsReadOnly_1947c52f BIT,
@IsRequired_1947c52f BIT,
@RelatedIntegrationObjectID_1947c52f UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1947c52f NVARCHAR(255),
@Sequence_1947c52f INT,
@Configuration_1947c52f NVARCHAR(MAX),
@Status_1947c52f NVARCHAR(25),
@IsCustom_1947c52f BIT,
@MetadataSource_1947c52f NVARCHAR(20)
SET
  @ID_1947c52f = '8FBCB586-F7A2-4885-9E9A-4DDE3FDF3A87'
SET
  @IntegrationObjectID_1947c52f = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_1947c52f = N'options'
SET
  @DisplayName_1947c52f = N'Options'
SET
  @Description_1947c52f = N'Enabled instance configuration options.'
SET
  @Type_1947c52f = N'nvarchar'
SET
  @Length_1947c52f = 4000
SET
  @AllowsNull_1947c52f = 1
SET
  @IsPrimaryKey_1947c52f = 0
SET
  @IsUniqueKey_1947c52f = 0
SET
  @IsReadOnly_1947c52f = 1
SET
  @IsRequired_1947c52f = 0
SET
  @Sequence_1947c52f = 6
SET
  @Status_1947c52f = N'Active'
SET
  @IsCustom_1947c52f = 0
SET
  @MetadataSource_1947c52f = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1947c52f,
  @IntegrationObjectID = @IntegrationObjectID_1947c52f,
  @Name = @Name_1947c52f,
  @DisplayName = @DisplayName_1947c52f,
  @Description = @Description_1947c52f,
  @Category = @Category_1947c52f,
  @Category_Clear = 1,
  @Type = @Type_1947c52f,
  @Length = @Length_1947c52f,
  @Precision = @Precision_1947c52f,
  @Precision_Clear = 1,
  @Scale = @Scale_1947c52f,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1947c52f,
  @DefaultValue = @DefaultValue_1947c52f,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1947c52f,
  @IsUniqueKey = @IsUniqueKey_1947c52f,
  @IsReadOnly = @IsReadOnly_1947c52f,
  @IsRequired = @IsRequired_1947c52f,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1947c52f,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1947c52f,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_1947c52f,
  @Configuration = @Configuration_1947c52f,
  @Configuration_Clear = 1,
  @Status = @Status_1947c52f,
  @IsCustom = @IsCustom_1947c52f,
  @MetadataSource = @MetadataSource_1947c52f;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_b532d475 UNIQUEIDENTIFIER,
@IntegrationObjectID_b532d475 UNIQUEIDENTIFIER,
@Name_b532d475 NVARCHAR(255),
@DisplayName_b532d475 NVARCHAR(255),
@Description_b532d475 NVARCHAR(MAX),
@Category_b532d475 NVARCHAR(100),
@Type_b532d475 NVARCHAR(100),
@Length_b532d475 INT,
@Precision_b532d475 INT,
@Scale_b532d475 INT,
@AllowsNull_b532d475 BIT,
@DefaultValue_b532d475 NVARCHAR(255),
@IsPrimaryKey_b532d475 BIT,
@IsUniqueKey_b532d475 BIT,
@IsReadOnly_b532d475 BIT,
@IsRequired_b532d475 BIT,
@RelatedIntegrationObjectID_b532d475 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_b532d475 NVARCHAR(255),
@Sequence_b532d475 INT,
@Configuration_b532d475 NVARCHAR(MAX),
@Status_b532d475 NVARCHAR(25),
@IsCustom_b532d475 BIT,
@MetadataSource_b532d475 NVARCHAR(20)
SET
  @ID_b532d475 = 'D17A07C8-0D3E-434D-85E8-AD1CB19CECD0'
SET
  @IntegrationObjectID_b532d475 = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_b532d475 = N'features'
SET
  @DisplayName_b532d475 = N'Features'
SET
  @Description_b532d475 = N'Enabled feature flags on the instance.'
SET
  @Type_b532d475 = N'nvarchar'
SET
  @Length_b532d475 = 4000
SET
  @AllowsNull_b532d475 = 1
SET
  @IsPrimaryKey_b532d475 = 0
SET
  @IsUniqueKey_b532d475 = 0
SET
  @IsReadOnly_b532d475 = 1
SET
  @IsRequired_b532d475 = 0
SET
  @Sequence_b532d475 = 7
SET
  @Status_b532d475 = N'Active'
SET
  @IsCustom_b532d475 = 0
SET
  @MetadataSource_b532d475 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_b532d475,
  @IntegrationObjectID = @IntegrationObjectID_b532d475,
  @Name = @Name_b532d475,
  @DisplayName = @DisplayName_b532d475,
  @Description = @Description_b532d475,
  @Category = @Category_b532d475,
  @Category_Clear = 1,
  @Type = @Type_b532d475,
  @Length = @Length_b532d475,
  @Precision = @Precision_b532d475,
  @Precision_Clear = 1,
  @Scale = @Scale_b532d475,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_b532d475,
  @DefaultValue = @DefaultValue_b532d475,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_b532d475,
  @IsUniqueKey = @IsUniqueKey_b532d475,
  @IsReadOnly = @IsReadOnly_b532d475,
  @IsRequired = @IsRequired_b532d475,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_b532d475,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_b532d475,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_b532d475,
  @Configuration = @Configuration_b532d475,
  @Configuration_Clear = 1,
  @Status = @Status_b532d475,
  @IsCustom = @IsCustom_b532d475,
  @MetadataSource = @MetadataSource_b532d475;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_14871329 UNIQUEIDENTIFIER,
@IntegrationObjectID_14871329 UNIQUEIDENTIFIER,
@Name_14871329 NVARCHAR(255),
@DisplayName_14871329 NVARCHAR(255),
@Description_14871329 NVARCHAR(MAX),
@Category_14871329 NVARCHAR(100),
@Type_14871329 NVARCHAR(100),
@Length_14871329 INT,
@Precision_14871329 INT,
@Scale_14871329 INT,
@AllowsNull_14871329 BIT,
@DefaultValue_14871329 NVARCHAR(255),
@IsPrimaryKey_14871329 BIT,
@IsUniqueKey_14871329 BIT,
@IsReadOnly_14871329 BIT,
@IsRequired_14871329 BIT,
@RelatedIntegrationObjectID_14871329 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_14871329 NVARCHAR(255),
@Sequence_14871329 INT,
@Configuration_14871329 NVARCHAR(MAX),
@Status_14871329 NVARCHAR(25),
@IsCustom_14871329 BIT,
@MetadataSource_14871329 NVARCHAR(20)
SET
  @ID_14871329 = '032EF316-9A45-4243-8B99-D26938781FF2'
SET
  @IntegrationObjectID_14871329 = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_14871329 = N'tenantCode'
SET
  @DisplayName_14871329 = N'Tenant Code'
SET
  @Description_14871329 = N'Workday or Adaptive tenant code.'
SET
  @Type_14871329 = N'nvarchar'
SET
  @Length_14871329 = 128
SET
  @AllowsNull_14871329 = 1
SET
  @IsPrimaryKey_14871329 = 0
SET
  @IsUniqueKey_14871329 = 0
SET
  @IsReadOnly_14871329 = 1
SET
  @IsRequired_14871329 = 0
SET
  @Sequence_14871329 = 8
SET
  @Status_14871329 = N'Active'
SET
  @IsCustom_14871329 = 0
SET
  @MetadataSource_14871329 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_14871329,
  @IntegrationObjectID = @IntegrationObjectID_14871329,
  @Name = @Name_14871329,
  @DisplayName = @DisplayName_14871329,
  @Description = @Description_14871329,
  @Category = @Category_14871329,
  @Category_Clear = 1,
  @Type = @Type_14871329,
  @Length = @Length_14871329,
  @Precision = @Precision_14871329,
  @Precision_Clear = 1,
  @Scale = @Scale_14871329,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_14871329,
  @DefaultValue = @DefaultValue_14871329,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_14871329,
  @IsUniqueKey = @IsUniqueKey_14871329,
  @IsReadOnly = @IsReadOnly_14871329,
  @IsRequired = @IsRequired_14871329,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_14871329,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_14871329,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_14871329,
  @Configuration = @Configuration_14871329,
  @Configuration_Clear = 1,
  @Status = @Status_14871329,
  @IsCustom = @IsCustom_14871329,
  @MetadataSource = @MetadataSource_14871329;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_dad291c1 UNIQUEIDENTIFIER,
@IntegrationObjectID_dad291c1 UNIQUEIDENTIFIER,
@Name_dad291c1 NVARCHAR(255),
@DisplayName_dad291c1 NVARCHAR(255),
@Description_dad291c1 NVARCHAR(MAX),
@Category_dad291c1 NVARCHAR(100),
@Type_dad291c1 NVARCHAR(100),
@Length_dad291c1 INT,
@Precision_dad291c1 INT,
@Scale_dad291c1 INT,
@AllowsNull_dad291c1 BIT,
@DefaultValue_dad291c1 NVARCHAR(255),
@IsPrimaryKey_dad291c1 BIT,
@IsUniqueKey_dad291c1 BIT,
@IsReadOnly_dad291c1 BIT,
@IsRequired_dad291c1 BIT,
@RelatedIntegrationObjectID_dad291c1 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_dad291c1 NVARCHAR(255),
@Sequence_dad291c1 INT,
@Configuration_dad291c1 NVARCHAR(MAX),
@Status_dad291c1 NVARCHAR(25),
@IsCustom_dad291c1 BIT,
@MetadataSource_dad291c1 NVARCHAR(20)
SET
  @ID_dad291c1 = '1F358F96-0DF9-4BB2-9338-3B16B0E2D2A7'
SET
  @IntegrationObjectID_dad291c1 = '0B3AA873-1AD2-40CB-B5BF-A636668F5842'
SET
  @Name_dad291c1 = N'tenantEnv'
SET
  @DisplayName_dad291c1 = N'Tenant Environment'
SET
  @Description_dad291c1 = N'Environment classification (for example, prod or sandbox).'
SET
  @Type_dad291c1 = N'nvarchar'
SET
  @Length_dad291c1 = 64
SET
  @AllowsNull_dad291c1 = 1
SET
  @IsPrimaryKey_dad291c1 = 0
SET
  @IsUniqueKey_dad291c1 = 0
SET
  @IsReadOnly_dad291c1 = 1
SET
  @IsRequired_dad291c1 = 0
SET
  @Sequence_dad291c1 = 9
SET
  @Status_dad291c1 = N'Active'
SET
  @IsCustom_dad291c1 = 0
SET
  @MetadataSource_dad291c1 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_dad291c1,
  @IntegrationObjectID = @IntegrationObjectID_dad291c1,
  @Name = @Name_dad291c1,
  @DisplayName = @DisplayName_dad291c1,
  @Description = @Description_dad291c1,
  @Category = @Category_dad291c1,
  @Category_Clear = 1,
  @Type = @Type_dad291c1,
  @Length = @Length_dad291c1,
  @Precision = @Precision_dad291c1,
  @Precision_Clear = 1,
  @Scale = @Scale_dad291c1,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_dad291c1,
  @DefaultValue = @DefaultValue_dad291c1,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_dad291c1,
  @IsUniqueKey = @IsUniqueKey_dad291c1,
  @IsReadOnly = @IsReadOnly_dad291c1,
  @IsRequired = @IsRequired_dad291c1,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_dad291c1,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_dad291c1,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_dad291c1,
  @Configuration = @Configuration_dad291c1,
  @Configuration_Clear = 1,
  @Status = @Status_dad291c1,
  @IsCustom = @IsCustom_dad291c1,
  @MetadataSource = @MetadataSource_dad291c1;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_8a4ac1e2 UNIQUEIDENTIFIER,
@IntegrationObjectID_8a4ac1e2 UNIQUEIDENTIFIER,
@Name_8a4ac1e2 NVARCHAR(255),
@DisplayName_8a4ac1e2 NVARCHAR(255),
@Description_8a4ac1e2 NVARCHAR(MAX),
@Category_8a4ac1e2 NVARCHAR(100),
@Type_8a4ac1e2 NVARCHAR(100),
@Length_8a4ac1e2 INT,
@Precision_8a4ac1e2 INT,
@Scale_8a4ac1e2 INT,
@AllowsNull_8a4ac1e2 BIT,
@DefaultValue_8a4ac1e2 NVARCHAR(255),
@IsPrimaryKey_8a4ac1e2 BIT,
@IsUniqueKey_8a4ac1e2 BIT,
@IsReadOnly_8a4ac1e2 BIT,
@IsRequired_8a4ac1e2 BIT,
@RelatedIntegrationObjectID_8a4ac1e2 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_8a4ac1e2 NVARCHAR(255),
@Sequence_8a4ac1e2 INT,
@Configuration_8a4ac1e2 NVARCHAR(MAX),
@Status_8a4ac1e2 NVARCHAR(25),
@IsCustom_8a4ac1e2 BIT,
@MetadataSource_8a4ac1e2 NVARCHAR(20)
SET
  @ID_8a4ac1e2 = 'E23DA26C-789D-4C9C-87F0-584B17ADC719'
SET
  @IntegrationObjectID_8a4ac1e2 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_8a4ac1e2 = N'id'
SET
  @DisplayName_8a4ac1e2 = N'ID'
SET
  @Description_8a4ac1e2 = N'Internal Adaptive version ID.'
SET
  @Type_8a4ac1e2 = N'nvarchar'
SET
  @Length_8a4ac1e2 = 64
SET
  @AllowsNull_8a4ac1e2 = 0
SET
  @IsPrimaryKey_8a4ac1e2 = 1
SET
  @IsUniqueKey_8a4ac1e2 = 1
SET
  @IsReadOnly_8a4ac1e2 = 1
SET
  @IsRequired_8a4ac1e2 = 1
SET
  @Sequence_8a4ac1e2 = 1
SET
  @Status_8a4ac1e2 = N'Active'
SET
  @IsCustom_8a4ac1e2 = 0
SET
  @MetadataSource_8a4ac1e2 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_8a4ac1e2,
  @IntegrationObjectID = @IntegrationObjectID_8a4ac1e2,
  @Name = @Name_8a4ac1e2,
  @DisplayName = @DisplayName_8a4ac1e2,
  @Description = @Description_8a4ac1e2,
  @Category = @Category_8a4ac1e2,
  @Category_Clear = 1,
  @Type = @Type_8a4ac1e2,
  @Length = @Length_8a4ac1e2,
  @Precision = @Precision_8a4ac1e2,
  @Precision_Clear = 1,
  @Scale = @Scale_8a4ac1e2,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_8a4ac1e2,
  @DefaultValue = @DefaultValue_8a4ac1e2,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_8a4ac1e2,
  @IsUniqueKey = @IsUniqueKey_8a4ac1e2,
  @IsReadOnly = @IsReadOnly_8a4ac1e2,
  @IsRequired = @IsRequired_8a4ac1e2,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_8a4ac1e2,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_8a4ac1e2,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_8a4ac1e2,
  @Configuration = @Configuration_8a4ac1e2,
  @Configuration_Clear = 1,
  @Status = @Status_8a4ac1e2,
  @IsCustom = @IsCustom_8a4ac1e2,
  @MetadataSource = @MetadataSource_8a4ac1e2;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_26eaf4dc UNIQUEIDENTIFIER,
@IntegrationObjectID_26eaf4dc UNIQUEIDENTIFIER,
@Name_26eaf4dc NVARCHAR(255),
@DisplayName_26eaf4dc NVARCHAR(255),
@Description_26eaf4dc NVARCHAR(MAX),
@Category_26eaf4dc NVARCHAR(100),
@Type_26eaf4dc NVARCHAR(100),
@Length_26eaf4dc INT,
@Precision_26eaf4dc INT,
@Scale_26eaf4dc INT,
@AllowsNull_26eaf4dc BIT,
@DefaultValue_26eaf4dc NVARCHAR(255),
@IsPrimaryKey_26eaf4dc BIT,
@IsUniqueKey_26eaf4dc BIT,
@IsReadOnly_26eaf4dc BIT,
@IsRequired_26eaf4dc BIT,
@RelatedIntegrationObjectID_26eaf4dc UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_26eaf4dc NVARCHAR(255),
@Sequence_26eaf4dc INT,
@Configuration_26eaf4dc NVARCHAR(MAX),
@Status_26eaf4dc NVARCHAR(25),
@IsCustom_26eaf4dc BIT,
@MetadataSource_26eaf4dc NVARCHAR(20)
SET
  @ID_26eaf4dc = '8C3A5A61-F5F1-4447-92E8-16F3289D94BD'
SET
  @IntegrationObjectID_26eaf4dc = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_26eaf4dc = N'parentId'
SET
  @DisplayName_26eaf4dc = N'Parent ID'
SET
  @Description_26eaf4dc = N'Parent version ID when nested as a sub-version.'
SET
  @Type_26eaf4dc = N'nvarchar'
SET
  @Length_26eaf4dc = 64
SET
  @AllowsNull_26eaf4dc = 1
SET
  @IsPrimaryKey_26eaf4dc = 0
SET
  @IsUniqueKey_26eaf4dc = 0
SET
  @IsReadOnly_26eaf4dc = 1
SET
  @IsRequired_26eaf4dc = 0
SET
  @Sequence_26eaf4dc = 2
SET
  @Status_26eaf4dc = N'Active'
SET
  @IsCustom_26eaf4dc = 0
SET
  @MetadataSource_26eaf4dc = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_26eaf4dc,
  @IntegrationObjectID = @IntegrationObjectID_26eaf4dc,
  @Name = @Name_26eaf4dc,
  @DisplayName = @DisplayName_26eaf4dc,
  @Description = @Description_26eaf4dc,
  @Category = @Category_26eaf4dc,
  @Category_Clear = 1,
  @Type = @Type_26eaf4dc,
  @Length = @Length_26eaf4dc,
  @Precision = @Precision_26eaf4dc,
  @Precision_Clear = 1,
  @Scale = @Scale_26eaf4dc,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_26eaf4dc,
  @DefaultValue = @DefaultValue_26eaf4dc,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_26eaf4dc,
  @IsUniqueKey = @IsUniqueKey_26eaf4dc,
  @IsReadOnly = @IsReadOnly_26eaf4dc,
  @IsRequired = @IsRequired_26eaf4dc,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_26eaf4dc,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_26eaf4dc,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_26eaf4dc,
  @Configuration = @Configuration_26eaf4dc,
  @Configuration_Clear = 1,
  @Status = @Status_26eaf4dc,
  @IsCustom = @IsCustom_26eaf4dc,
  @MetadataSource = @MetadataSource_26eaf4dc;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_d30cd9bf UNIQUEIDENTIFIER,
@IntegrationObjectID_d30cd9bf UNIQUEIDENTIFIER,
@Name_d30cd9bf NVARCHAR(255),
@DisplayName_d30cd9bf NVARCHAR(255),
@Description_d30cd9bf NVARCHAR(MAX),
@Category_d30cd9bf NVARCHAR(100),
@Type_d30cd9bf NVARCHAR(100),
@Length_d30cd9bf INT,
@Precision_d30cd9bf INT,
@Scale_d30cd9bf INT,
@AllowsNull_d30cd9bf BIT,
@DefaultValue_d30cd9bf NVARCHAR(255),
@IsPrimaryKey_d30cd9bf BIT,
@IsUniqueKey_d30cd9bf BIT,
@IsReadOnly_d30cd9bf BIT,
@IsRequired_d30cd9bf BIT,
@RelatedIntegrationObjectID_d30cd9bf UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_d30cd9bf NVARCHAR(255),
@Sequence_d30cd9bf INT,
@Configuration_d30cd9bf NVARCHAR(MAX),
@Status_d30cd9bf NVARCHAR(25),
@IsCustom_d30cd9bf BIT,
@MetadataSource_d30cd9bf NVARCHAR(20)
SET
  @ID_d30cd9bf = 'FC01681A-80E5-4517-A7D4-4B4802A4A609'
SET
  @IntegrationObjectID_d30cd9bf = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_d30cd9bf = N'name'
SET
  @DisplayName_d30cd9bf = N'Name'
SET
  @Description_d30cd9bf = N'Full version name.'
SET
  @Type_d30cd9bf = N'nvarchar'
SET
  @Length_d30cd9bf = 255
SET
  @AllowsNull_d30cd9bf = 1
SET
  @IsPrimaryKey_d30cd9bf = 0
SET
  @IsUniqueKey_d30cd9bf = 0
SET
  @IsReadOnly_d30cd9bf = 1
SET
  @IsRequired_d30cd9bf = 0
SET
  @Sequence_d30cd9bf = 3
SET
  @Status_d30cd9bf = N'Active'
SET
  @IsCustom_d30cd9bf = 0
SET
  @MetadataSource_d30cd9bf = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_d30cd9bf,
  @IntegrationObjectID = @IntegrationObjectID_d30cd9bf,
  @Name = @Name_d30cd9bf,
  @DisplayName = @DisplayName_d30cd9bf,
  @Description = @Description_d30cd9bf,
  @Category = @Category_d30cd9bf,
  @Category_Clear = 1,
  @Type = @Type_d30cd9bf,
  @Length = @Length_d30cd9bf,
  @Precision = @Precision_d30cd9bf,
  @Precision_Clear = 1,
  @Scale = @Scale_d30cd9bf,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_d30cd9bf,
  @DefaultValue = @DefaultValue_d30cd9bf,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_d30cd9bf,
  @IsUniqueKey = @IsUniqueKey_d30cd9bf,
  @IsReadOnly = @IsReadOnly_d30cd9bf,
  @IsRequired = @IsRequired_d30cd9bf,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_d30cd9bf,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_d30cd9bf,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_d30cd9bf,
  @Configuration = @Configuration_d30cd9bf,
  @Configuration_Clear = 1,
  @Status = @Status_d30cd9bf,
  @IsCustom = @IsCustom_d30cd9bf,
  @MetadataSource = @MetadataSource_d30cd9bf;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_26625c58 UNIQUEIDENTIFIER,
@IntegrationObjectID_26625c58 UNIQUEIDENTIFIER,
@Name_26625c58 NVARCHAR(255),
@DisplayName_26625c58 NVARCHAR(255),
@Description_26625c58 NVARCHAR(MAX),
@Category_26625c58 NVARCHAR(100),
@Type_26625c58 NVARCHAR(100),
@Length_26625c58 INT,
@Precision_26625c58 INT,
@Scale_26625c58 INT,
@AllowsNull_26625c58 BIT,
@DefaultValue_26625c58 NVARCHAR(255),
@IsPrimaryKey_26625c58 BIT,
@IsUniqueKey_26625c58 BIT,
@IsReadOnly_26625c58 BIT,
@IsRequired_26625c58 BIT,
@RelatedIntegrationObjectID_26625c58 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_26625c58 NVARCHAR(255),
@Sequence_26625c58 INT,
@Configuration_26625c58 NVARCHAR(MAX),
@Status_26625c58 NVARCHAR(25),
@IsCustom_26625c58 BIT,
@MetadataSource_26625c58 NVARCHAR(20)
SET
  @ID_26625c58 = '1A1DF488-6688-4C1E-B172-BB8B963D1570'
SET
  @IntegrationObjectID_26625c58 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_26625c58 = N'shortName'
SET
  @DisplayName_26625c58 = N'Short Name'
SET
  @Description_26625c58 = N'Abbreviated version name.'
SET
  @Type_26625c58 = N'nvarchar'
SET
  @Length_26625c58 = 128
SET
  @AllowsNull_26625c58 = 1
SET
  @IsPrimaryKey_26625c58 = 0
SET
  @IsUniqueKey_26625c58 = 0
SET
  @IsReadOnly_26625c58 = 1
SET
  @IsRequired_26625c58 = 0
SET
  @Sequence_26625c58 = 4
SET
  @Status_26625c58 = N'Active'
SET
  @IsCustom_26625c58 = 0
SET
  @MetadataSource_26625c58 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_26625c58,
  @IntegrationObjectID = @IntegrationObjectID_26625c58,
  @Name = @Name_26625c58,
  @DisplayName = @DisplayName_26625c58,
  @Description = @Description_26625c58,
  @Category = @Category_26625c58,
  @Category_Clear = 1,
  @Type = @Type_26625c58,
  @Length = @Length_26625c58,
  @Precision = @Precision_26625c58,
  @Precision_Clear = 1,
  @Scale = @Scale_26625c58,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_26625c58,
  @DefaultValue = @DefaultValue_26625c58,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_26625c58,
  @IsUniqueKey = @IsUniqueKey_26625c58,
  @IsReadOnly = @IsReadOnly_26625c58,
  @IsRequired = @IsRequired_26625c58,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_26625c58,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_26625c58,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_26625c58,
  @Configuration = @Configuration_26625c58,
  @Configuration_Clear = 1,
  @Status = @Status_26625c58,
  @IsCustom = @IsCustom_26625c58,
  @MetadataSource = @MetadataSource_26625c58;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_de52499b UNIQUEIDENTIFIER,
@IntegrationObjectID_de52499b UNIQUEIDENTIFIER,
@Name_de52499b NVARCHAR(255),
@DisplayName_de52499b NVARCHAR(255),
@Description_de52499b NVARCHAR(MAX),
@Category_de52499b NVARCHAR(100),
@Type_de52499b NVARCHAR(100),
@Length_de52499b INT,
@Precision_de52499b INT,
@Scale_de52499b INT,
@AllowsNull_de52499b BIT,
@DefaultValue_de52499b NVARCHAR(255),
@IsPrimaryKey_de52499b BIT,
@IsUniqueKey_de52499b BIT,
@IsReadOnly_de52499b BIT,
@IsRequired_de52499b BIT,
@RelatedIntegrationObjectID_de52499b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_de52499b NVARCHAR(255),
@Sequence_de52499b INT,
@Configuration_de52499b NVARCHAR(MAX),
@Status_de52499b NVARCHAR(25),
@IsCustom_de52499b BIT,
@MetadataSource_de52499b NVARCHAR(20)
SET
  @ID_de52499b = '57036FC0-22D9-4B56-927B-55D58907BAE5'
SET
  @IntegrationObjectID_de52499b = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_de52499b = N'type'
SET
  @DisplayName_de52499b = N'Type'
SET
  @Description_de52499b = N'Version category such as ACTUALS or PLAN.'
SET
  @Type_de52499b = N'nvarchar'
SET
  @Length_de52499b = 64
SET
  @AllowsNull_de52499b = 1
SET
  @IsPrimaryKey_de52499b = 0
SET
  @IsUniqueKey_de52499b = 0
SET
  @IsReadOnly_de52499b = 1
SET
  @IsRequired_de52499b = 0
SET
  @Sequence_de52499b = 5
SET
  @Status_de52499b = N'Active'
SET
  @IsCustom_de52499b = 0
SET
  @MetadataSource_de52499b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_de52499b,
  @IntegrationObjectID = @IntegrationObjectID_de52499b,
  @Name = @Name_de52499b,
  @DisplayName = @DisplayName_de52499b,
  @Description = @Description_de52499b,
  @Category = @Category_de52499b,
  @Category_Clear = 1,
  @Type = @Type_de52499b,
  @Length = @Length_de52499b,
  @Precision = @Precision_de52499b,
  @Precision_Clear = 1,
  @Scale = @Scale_de52499b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_de52499b,
  @DefaultValue = @DefaultValue_de52499b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_de52499b,
  @IsUniqueKey = @IsUniqueKey_de52499b,
  @IsReadOnly = @IsReadOnly_de52499b,
  @IsRequired = @IsRequired_de52499b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_de52499b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_de52499b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_de52499b,
  @Configuration = @Configuration_de52499b,
  @Configuration_Clear = 1,
  @Status = @Status_de52499b,
  @IsCustom = @IsCustom_de52499b,
  @MetadataSource = @MetadataSource_de52499b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_7aaa92c0 UNIQUEIDENTIFIER,
@IntegrationObjectID_7aaa92c0 UNIQUEIDENTIFIER,
@Name_7aaa92c0 NVARCHAR(255),
@DisplayName_7aaa92c0 NVARCHAR(255),
@Description_7aaa92c0 NVARCHAR(MAX),
@Category_7aaa92c0 NVARCHAR(100),
@Type_7aaa92c0 NVARCHAR(100),
@Length_7aaa92c0 INT,
@Precision_7aaa92c0 INT,
@Scale_7aaa92c0 INT,
@AllowsNull_7aaa92c0 BIT,
@DefaultValue_7aaa92c0 NVARCHAR(255),
@IsPrimaryKey_7aaa92c0 BIT,
@IsUniqueKey_7aaa92c0 BIT,
@IsReadOnly_7aaa92c0 BIT,
@IsRequired_7aaa92c0 BIT,
@RelatedIntegrationObjectID_7aaa92c0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_7aaa92c0 NVARCHAR(255),
@Sequence_7aaa92c0 INT,
@Configuration_7aaa92c0 NVARCHAR(MAX),
@Status_7aaa92c0 NVARCHAR(25),
@IsCustom_7aaa92c0 BIT,
@MetadataSource_7aaa92c0 NVARCHAR(20)
SET
  @ID_7aaa92c0 = '6333B162-F08C-43DC-A066-142494207A6C'
SET
  @IntegrationObjectID_7aaa92c0 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_7aaa92c0 = N'isVirtual'
SET
  @DisplayName_7aaa92c0 = N'Is Virtual'
SET
  @Description_7aaa92c0 = N'Whether the version is a virtual calculated version.'
SET
  @Type_7aaa92c0 = N'boolean'
SET
  @AllowsNull_7aaa92c0 = 1
SET
  @IsPrimaryKey_7aaa92c0 = 0
SET
  @IsUniqueKey_7aaa92c0 = 0
SET
  @IsReadOnly_7aaa92c0 = 1
SET
  @IsRequired_7aaa92c0 = 0
SET
  @Sequence_7aaa92c0 = 6
SET
  @Status_7aaa92c0 = N'Active'
SET
  @IsCustom_7aaa92c0 = 0
SET
  @MetadataSource_7aaa92c0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_7aaa92c0,
  @IntegrationObjectID = @IntegrationObjectID_7aaa92c0,
  @Name = @Name_7aaa92c0,
  @DisplayName = @DisplayName_7aaa92c0,
  @Description = @Description_7aaa92c0,
  @Category = @Category_7aaa92c0,
  @Category_Clear = 1,
  @Type = @Type_7aaa92c0,
  @Length = @Length_7aaa92c0,
  @Length_Clear = 1,
  @Precision = @Precision_7aaa92c0,
  @Precision_Clear = 1,
  @Scale = @Scale_7aaa92c0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_7aaa92c0,
  @DefaultValue = @DefaultValue_7aaa92c0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_7aaa92c0,
  @IsUniqueKey = @IsUniqueKey_7aaa92c0,
  @IsReadOnly = @IsReadOnly_7aaa92c0,
  @IsRequired = @IsRequired_7aaa92c0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_7aaa92c0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_7aaa92c0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_7aaa92c0,
  @Configuration = @Configuration_7aaa92c0,
  @Configuration_Clear = 1,
  @Status = @Status_7aaa92c0,
  @IsCustom = @IsCustom_7aaa92c0,
  @MetadataSource = @MetadataSource_7aaa92c0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5b28c1b3 UNIQUEIDENTIFIER,
@IntegrationObjectID_5b28c1b3 UNIQUEIDENTIFIER,
@Name_5b28c1b3 NVARCHAR(255),
@DisplayName_5b28c1b3 NVARCHAR(255),
@Description_5b28c1b3 NVARCHAR(MAX),
@Category_5b28c1b3 NVARCHAR(100),
@Type_5b28c1b3 NVARCHAR(100),
@Length_5b28c1b3 INT,
@Precision_5b28c1b3 INT,
@Scale_5b28c1b3 INT,
@AllowsNull_5b28c1b3 BIT,
@DefaultValue_5b28c1b3 NVARCHAR(255),
@IsPrimaryKey_5b28c1b3 BIT,
@IsUniqueKey_5b28c1b3 BIT,
@IsReadOnly_5b28c1b3 BIT,
@IsRequired_5b28c1b3 BIT,
@RelatedIntegrationObjectID_5b28c1b3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5b28c1b3 NVARCHAR(255),
@Sequence_5b28c1b3 INT,
@Configuration_5b28c1b3 NVARCHAR(MAX),
@Status_5b28c1b3 NVARCHAR(25),
@IsCustom_5b28c1b3 BIT,
@MetadataSource_5b28c1b3 NVARCHAR(20)
SET
  @ID_5b28c1b3 = '346FC7F8-265C-470B-A7E5-4BC8BCFD40FA'
SET
  @IntegrationObjectID_5b28c1b3 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_5b28c1b3 = N'description'
SET
  @DisplayName_5b28c1b3 = N'Description'
SET
  @Description_5b28c1b3 = N'Version description text.'
SET
  @Type_5b28c1b3 = N'nvarchar'
SET
  @Length_5b28c1b3 = 4000
SET
  @AllowsNull_5b28c1b3 = 1
SET
  @IsPrimaryKey_5b28c1b3 = 0
SET
  @IsUniqueKey_5b28c1b3 = 0
SET
  @IsReadOnly_5b28c1b3 = 1
SET
  @IsRequired_5b28c1b3 = 0
SET
  @Sequence_5b28c1b3 = 7
SET
  @Status_5b28c1b3 = N'Active'
SET
  @IsCustom_5b28c1b3 = 0
SET
  @MetadataSource_5b28c1b3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5b28c1b3,
  @IntegrationObjectID = @IntegrationObjectID_5b28c1b3,
  @Name = @Name_5b28c1b3,
  @DisplayName = @DisplayName_5b28c1b3,
  @Description = @Description_5b28c1b3,
  @Category = @Category_5b28c1b3,
  @Category_Clear = 1,
  @Type = @Type_5b28c1b3,
  @Length = @Length_5b28c1b3,
  @Precision = @Precision_5b28c1b3,
  @Precision_Clear = 1,
  @Scale = @Scale_5b28c1b3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5b28c1b3,
  @DefaultValue = @DefaultValue_5b28c1b3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5b28c1b3,
  @IsUniqueKey = @IsUniqueKey_5b28c1b3,
  @IsReadOnly = @IsReadOnly_5b28c1b3,
  @IsRequired = @IsRequired_5b28c1b3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5b28c1b3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5b28c1b3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5b28c1b3,
  @Configuration = @Configuration_5b28c1b3,
  @Configuration_Clear = 1,
  @Status = @Status_5b28c1b3,
  @IsCustom = @IsCustom_5b28c1b3,
  @MetadataSource = @MetadataSource_5b28c1b3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f18c2b7b UNIQUEIDENTIFIER,
@IntegrationObjectID_f18c2b7b UNIQUEIDENTIFIER,
@Name_f18c2b7b NVARCHAR(255),
@DisplayName_f18c2b7b NVARCHAR(255),
@Description_f18c2b7b NVARCHAR(MAX),
@Category_f18c2b7b NVARCHAR(100),
@Type_f18c2b7b NVARCHAR(100),
@Length_f18c2b7b INT,
@Precision_f18c2b7b INT,
@Scale_f18c2b7b INT,
@AllowsNull_f18c2b7b BIT,
@DefaultValue_f18c2b7b NVARCHAR(255),
@IsPrimaryKey_f18c2b7b BIT,
@IsUniqueKey_f18c2b7b BIT,
@IsReadOnly_f18c2b7b BIT,
@IsRequired_f18c2b7b BIT,
@RelatedIntegrationObjectID_f18c2b7b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f18c2b7b NVARCHAR(255),
@Sequence_f18c2b7b INT,
@Configuration_f18c2b7b NVARCHAR(MAX),
@Status_f18c2b7b NVARCHAR(25),
@IsCustom_f18c2b7b BIT,
@MetadataSource_f18c2b7b NVARCHAR(20)
SET
  @ID_f18c2b7b = 'D57F3158-509E-4589-8D48-EB2FE59109E9'
SET
  @IntegrationObjectID_f18c2b7b = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_f18c2b7b = N'isDefaultVersion'
SET
  @DisplayName_f18c2b7b = N'Is Default Version'
SET
  @Description_f18c2b7b = N'Whether this is the default version on the instance.'
SET
  @Type_f18c2b7b = N'boolean'
SET
  @AllowsNull_f18c2b7b = 1
SET
  @IsPrimaryKey_f18c2b7b = 0
SET
  @IsUniqueKey_f18c2b7b = 0
SET
  @IsReadOnly_f18c2b7b = 1
SET
  @IsRequired_f18c2b7b = 0
SET
  @Sequence_f18c2b7b = 8
SET
  @Status_f18c2b7b = N'Active'
SET
  @IsCustom_f18c2b7b = 0
SET
  @MetadataSource_f18c2b7b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f18c2b7b,
  @IntegrationObjectID = @IntegrationObjectID_f18c2b7b,
  @Name = @Name_f18c2b7b,
  @DisplayName = @DisplayName_f18c2b7b,
  @Description = @Description_f18c2b7b,
  @Category = @Category_f18c2b7b,
  @Category_Clear = 1,
  @Type = @Type_f18c2b7b,
  @Length = @Length_f18c2b7b,
  @Length_Clear = 1,
  @Precision = @Precision_f18c2b7b,
  @Precision_Clear = 1,
  @Scale = @Scale_f18c2b7b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f18c2b7b,
  @DefaultValue = @DefaultValue_f18c2b7b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f18c2b7b,
  @IsUniqueKey = @IsUniqueKey_f18c2b7b,
  @IsReadOnly = @IsReadOnly_f18c2b7b,
  @IsRequired = @IsRequired_f18c2b7b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f18c2b7b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f18c2b7b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f18c2b7b,
  @Configuration = @Configuration_f18c2b7b,
  @Configuration_Clear = 1,
  @Status = @Status_f18c2b7b,
  @IsCustom = @IsCustom_f18c2b7b,
  @MetadataSource = @MetadataSource_f18c2b7b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_d9494031 UNIQUEIDENTIFIER,
@IntegrationObjectID_d9494031 UNIQUEIDENTIFIER,
@Name_d9494031 NVARCHAR(255),
@DisplayName_d9494031 NVARCHAR(255),
@Description_d9494031 NVARCHAR(MAX),
@Category_d9494031 NVARCHAR(100),
@Type_d9494031 NVARCHAR(100),
@Length_d9494031 INT,
@Precision_d9494031 INT,
@Scale_d9494031 INT,
@AllowsNull_d9494031 BIT,
@DefaultValue_d9494031 NVARCHAR(255),
@IsPrimaryKey_d9494031 BIT,
@IsUniqueKey_d9494031 BIT,
@IsReadOnly_d9494031 BIT,
@IsRequired_d9494031 BIT,
@RelatedIntegrationObjectID_d9494031 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_d9494031 NVARCHAR(255),
@Sequence_d9494031 INT,
@Configuration_d9494031 NVARCHAR(MAX),
@Status_d9494031 NVARCHAR(25),
@IsCustom_d9494031 BIT,
@MetadataSource_d9494031 NVARCHAR(20)
SET
  @ID_d9494031 = '8525959B-AD56-438F-8E64-6E8D9849D150'
SET
  @IntegrationObjectID_d9494031 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_d9494031 = N'isLocked'
SET
  @DisplayName_d9494031 = N'Is Locked'
SET
  @Description_d9494031 = N'Whether data edits are locked on this version.'
SET
  @Type_d9494031 = N'boolean'
SET
  @AllowsNull_d9494031 = 1
SET
  @IsPrimaryKey_d9494031 = 0
SET
  @IsUniqueKey_d9494031 = 0
SET
  @IsReadOnly_d9494031 = 1
SET
  @IsRequired_d9494031 = 0
SET
  @Sequence_d9494031 = 9
SET
  @Status_d9494031 = N'Active'
SET
  @IsCustom_d9494031 = 0
SET
  @MetadataSource_d9494031 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_d9494031,
  @IntegrationObjectID = @IntegrationObjectID_d9494031,
  @Name = @Name_d9494031,
  @DisplayName = @DisplayName_d9494031,
  @Description = @Description_d9494031,
  @Category = @Category_d9494031,
  @Category_Clear = 1,
  @Type = @Type_d9494031,
  @Length = @Length_d9494031,
  @Length_Clear = 1,
  @Precision = @Precision_d9494031,
  @Precision_Clear = 1,
  @Scale = @Scale_d9494031,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_d9494031,
  @DefaultValue = @DefaultValue_d9494031,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_d9494031,
  @IsUniqueKey = @IsUniqueKey_d9494031,
  @IsReadOnly = @IsReadOnly_d9494031,
  @IsRequired = @IsRequired_d9494031,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_d9494031,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_d9494031,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_d9494031,
  @Configuration = @Configuration_d9494031,
  @Configuration_Clear = 1,
  @Status = @Status_d9494031,
  @IsCustom = @IsCustom_d9494031,
  @MetadataSource = @MetadataSource_d9494031;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_8ea935c4 UNIQUEIDENTIFIER,
@IntegrationObjectID_8ea935c4 UNIQUEIDENTIFIER,
@Name_8ea935c4 NVARCHAR(255),
@DisplayName_8ea935c4 NVARCHAR(255),
@Description_8ea935c4 NVARCHAR(MAX),
@Category_8ea935c4 NVARCHAR(100),
@Type_8ea935c4 NVARCHAR(100),
@Length_8ea935c4 INT,
@Precision_8ea935c4 INT,
@Scale_8ea935c4 INT,
@AllowsNull_8ea935c4 BIT,
@DefaultValue_8ea935c4 NVARCHAR(255),
@IsPrimaryKey_8ea935c4 BIT,
@IsUniqueKey_8ea935c4 BIT,
@IsReadOnly_8ea935c4 BIT,
@IsRequired_8ea935c4 BIT,
@RelatedIntegrationObjectID_8ea935c4 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_8ea935c4 NVARCHAR(255),
@Sequence_8ea935c4 INT,
@Configuration_8ea935c4 NVARCHAR(MAX),
@Status_8ea935c4 NVARCHAR(25),
@IsCustom_8ea935c4 BIT,
@MetadataSource_8ea935c4 NVARCHAR(20)
SET
  @ID_8ea935c4 = 'A0FFFDA2-F722-4861-9794-861C08474567'
SET
  @IntegrationObjectID_8ea935c4 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_8ea935c4 = N'hasAuditTrail'
SET
  @DisplayName_8ea935c4 = N'Has Audit Trail'
SET
  @Description_8ea935c4 = N'Whether cell audit trail logging is enabled.'
SET
  @Type_8ea935c4 = N'boolean'
SET
  @AllowsNull_8ea935c4 = 1
SET
  @IsPrimaryKey_8ea935c4 = 0
SET
  @IsUniqueKey_8ea935c4 = 0
SET
  @IsReadOnly_8ea935c4 = 1
SET
  @IsRequired_8ea935c4 = 0
SET
  @Sequence_8ea935c4 = 10
SET
  @Status_8ea935c4 = N'Active'
SET
  @IsCustom_8ea935c4 = 0
SET
  @MetadataSource_8ea935c4 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_8ea935c4,
  @IntegrationObjectID = @IntegrationObjectID_8ea935c4,
  @Name = @Name_8ea935c4,
  @DisplayName = @DisplayName_8ea935c4,
  @Description = @Description_8ea935c4,
  @Category = @Category_8ea935c4,
  @Category_Clear = 1,
  @Type = @Type_8ea935c4,
  @Length = @Length_8ea935c4,
  @Length_Clear = 1,
  @Precision = @Precision_8ea935c4,
  @Precision_Clear = 1,
  @Scale = @Scale_8ea935c4,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_8ea935c4,
  @DefaultValue = @DefaultValue_8ea935c4,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_8ea935c4,
  @IsUniqueKey = @IsUniqueKey_8ea935c4,
  @IsReadOnly = @IsReadOnly_8ea935c4,
  @IsRequired = @IsRequired_8ea935c4,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_8ea935c4,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_8ea935c4,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_8ea935c4,
  @Configuration = @Configuration_8ea935c4,
  @Configuration_Clear = 1,
  @Status = @Status_8ea935c4,
  @IsCustom = @IsCustom_8ea935c4,
  @MetadataSource = @MetadataSource_8ea935c4;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1e4363c9 UNIQUEIDENTIFIER,
@IntegrationObjectID_1e4363c9 UNIQUEIDENTIFIER,
@Name_1e4363c9 NVARCHAR(255),
@DisplayName_1e4363c9 NVARCHAR(255),
@Description_1e4363c9 NVARCHAR(MAX),
@Category_1e4363c9 NVARCHAR(100),
@Type_1e4363c9 NVARCHAR(100),
@Length_1e4363c9 INT,
@Precision_1e4363c9 INT,
@Scale_1e4363c9 INT,
@AllowsNull_1e4363c9 BIT,
@DefaultValue_1e4363c9 NVARCHAR(255),
@IsPrimaryKey_1e4363c9 BIT,
@IsUniqueKey_1e4363c9 BIT,
@IsReadOnly_1e4363c9 BIT,
@IsRequired_1e4363c9 BIT,
@RelatedIntegrationObjectID_1e4363c9 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1e4363c9 NVARCHAR(255),
@Sequence_1e4363c9 INT,
@Configuration_1e4363c9 NVARCHAR(MAX),
@Status_1e4363c9 NVARCHAR(25),
@IsCustom_1e4363c9 BIT,
@MetadataSource_1e4363c9 NVARCHAR(20)
SET
  @ID_1e4363c9 = '73C8CB32-853C-4625-9F73-686752F8D0A0'
SET
  @IntegrationObjectID_1e4363c9 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_1e4363c9 = N'enabledForWorkflow'
SET
  @DisplayName_1e4363c9 = N'Enabled For Workflow'
SET
  @Description_1e4363c9 = N'Whether planning workflow is enabled on this version.'
SET
  @Type_1e4363c9 = N'boolean'
SET
  @AllowsNull_1e4363c9 = 1
SET
  @IsPrimaryKey_1e4363c9 = 0
SET
  @IsUniqueKey_1e4363c9 = 0
SET
  @IsReadOnly_1e4363c9 = 1
SET
  @IsRequired_1e4363c9 = 0
SET
  @Sequence_1e4363c9 = 11
SET
  @Status_1e4363c9 = N'Active'
SET
  @IsCustom_1e4363c9 = 0
SET
  @MetadataSource_1e4363c9 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1e4363c9,
  @IntegrationObjectID = @IntegrationObjectID_1e4363c9,
  @Name = @Name_1e4363c9,
  @DisplayName = @DisplayName_1e4363c9,
  @Description = @Description_1e4363c9,
  @Category = @Category_1e4363c9,
  @Category_Clear = 1,
  @Type = @Type_1e4363c9,
  @Length = @Length_1e4363c9,
  @Length_Clear = 1,
  @Precision = @Precision_1e4363c9,
  @Precision_Clear = 1,
  @Scale = @Scale_1e4363c9,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1e4363c9,
  @DefaultValue = @DefaultValue_1e4363c9,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1e4363c9,
  @IsUniqueKey = @IsUniqueKey_1e4363c9,
  @IsReadOnly = @IsReadOnly_1e4363c9,
  @IsRequired = @IsRequired_1e4363c9,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1e4363c9,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1e4363c9,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_1e4363c9,
  @Configuration = @Configuration_1e4363c9,
  @Configuration_Clear = 1,
  @Status = @Status_1e4363c9,
  @IsCustom = @IsCustom_1e4363c9,
  @MetadataSource = @MetadataSource_1e4363c9;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_72d4a7a0 UNIQUEIDENTIFIER,
@IntegrationObjectID_72d4a7a0 UNIQUEIDENTIFIER,
@Name_72d4a7a0 NVARCHAR(255),
@DisplayName_72d4a7a0 NVARCHAR(255),
@Description_72d4a7a0 NVARCHAR(MAX),
@Category_72d4a7a0 NVARCHAR(100),
@Type_72d4a7a0 NVARCHAR(100),
@Length_72d4a7a0 INT,
@Precision_72d4a7a0 INT,
@Scale_72d4a7a0 INT,
@AllowsNull_72d4a7a0 BIT,
@DefaultValue_72d4a7a0 NVARCHAR(255),
@IsPrimaryKey_72d4a7a0 BIT,
@IsUniqueKey_72d4a7a0 BIT,
@IsReadOnly_72d4a7a0 BIT,
@IsRequired_72d4a7a0 BIT,
@RelatedIntegrationObjectID_72d4a7a0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_72d4a7a0 NVARCHAR(255),
@Sequence_72d4a7a0 INT,
@Configuration_72d4a7a0 NVARCHAR(MAX),
@Status_72d4a7a0 NVARCHAR(25),
@IsCustom_72d4a7a0 BIT,
@MetadataSource_72d4a7a0 NVARCHAR(20)
SET
  @ID_72d4a7a0 = '95E46CA3-B33B-469F-8F6E-0C8FA71A2CC4'
SET
  @IntegrationObjectID_72d4a7a0 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_72d4a7a0 = N'isImportable'
SET
  @DisplayName_72d4a7a0 = N'Is Importable'
SET
  @Description_72d4a7a0 = N'Whether data imports are allowed into this version.'
SET
  @Type_72d4a7a0 = N'boolean'
SET
  @AllowsNull_72d4a7a0 = 1
SET
  @IsPrimaryKey_72d4a7a0 = 0
SET
  @IsUniqueKey_72d4a7a0 = 0
SET
  @IsReadOnly_72d4a7a0 = 1
SET
  @IsRequired_72d4a7a0 = 0
SET
  @Sequence_72d4a7a0 = 12
SET
  @Status_72d4a7a0 = N'Active'
SET
  @IsCustom_72d4a7a0 = 0
SET
  @MetadataSource_72d4a7a0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_72d4a7a0,
  @IntegrationObjectID = @IntegrationObjectID_72d4a7a0,
  @Name = @Name_72d4a7a0,
  @DisplayName = @DisplayName_72d4a7a0,
  @Description = @Description_72d4a7a0,
  @Category = @Category_72d4a7a0,
  @Category_Clear = 1,
  @Type = @Type_72d4a7a0,
  @Length = @Length_72d4a7a0,
  @Length_Clear = 1,
  @Precision = @Precision_72d4a7a0,
  @Precision_Clear = 1,
  @Scale = @Scale_72d4a7a0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_72d4a7a0,
  @DefaultValue = @DefaultValue_72d4a7a0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_72d4a7a0,
  @IsUniqueKey = @IsUniqueKey_72d4a7a0,
  @IsReadOnly = @IsReadOnly_72d4a7a0,
  @IsRequired = @IsRequired_72d4a7a0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_72d4a7a0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_72d4a7a0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_72d4a7a0,
  @Configuration = @Configuration_72d4a7a0,
  @Configuration_Clear = 1,
  @Status = @Status_72d4a7a0,
  @IsCustom = @IsCustom_72d4a7a0,
  @MetadataSource = @MetadataSource_72d4a7a0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_8879de41 UNIQUEIDENTIFIER,
@IntegrationObjectID_8879de41 UNIQUEIDENTIFIER,
@Name_8879de41 NVARCHAR(255),
@DisplayName_8879de41 NVARCHAR(255),
@Description_8879de41 NVARCHAR(MAX),
@Category_8879de41 NVARCHAR(100),
@Type_8879de41 NVARCHAR(100),
@Length_8879de41 INT,
@Precision_8879de41 INT,
@Scale_8879de41 INT,
@AllowsNull_8879de41 BIT,
@DefaultValue_8879de41 NVARCHAR(255),
@IsPrimaryKey_8879de41 BIT,
@IsUniqueKey_8879de41 BIT,
@IsReadOnly_8879de41 BIT,
@IsRequired_8879de41 BIT,
@RelatedIntegrationObjectID_8879de41 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_8879de41 NVARCHAR(255),
@Sequence_8879de41 INT,
@Configuration_8879de41 NVARCHAR(MAX),
@Status_8879de41 NVARCHAR(25),
@IsCustom_8879de41 BIT,
@MetadataSource_8879de41 NVARCHAR(20)
SET
  @ID_8879de41 = 'C813D034-7AED-4647-9E16-1869EE8CDDC1'
SET
  @IntegrationObjectID_8879de41 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_8879de41 = N'isPredictive'
SET
  @DisplayName_8879de41 = N'Is Predictive'
SET
  @Description_8879de41 = N'Whether predictive forecasting is enabled on this version.'
SET
  @Type_8879de41 = N'boolean'
SET
  @AllowsNull_8879de41 = 1
SET
  @IsPrimaryKey_8879de41 = 0
SET
  @IsUniqueKey_8879de41 = 0
SET
  @IsReadOnly_8879de41 = 1
SET
  @IsRequired_8879de41 = 0
SET
  @Sequence_8879de41 = 13
SET
  @Status_8879de41 = N'Active'
SET
  @IsCustom_8879de41 = 0
SET
  @MetadataSource_8879de41 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_8879de41,
  @IntegrationObjectID = @IntegrationObjectID_8879de41,
  @Name = @Name_8879de41,
  @DisplayName = @DisplayName_8879de41,
  @Description = @Description_8879de41,
  @Category = @Category_8879de41,
  @Category_Clear = 1,
  @Type = @Type_8879de41,
  @Length = @Length_8879de41,
  @Length_Clear = 1,
  @Precision = @Precision_8879de41,
  @Precision_Clear = 1,
  @Scale = @Scale_8879de41,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_8879de41,
  @DefaultValue = @DefaultValue_8879de41,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_8879de41,
  @IsUniqueKey = @IsUniqueKey_8879de41,
  @IsReadOnly = @IsReadOnly_8879de41,
  @IsRequired = @IsRequired_8879de41,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_8879de41,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_8879de41,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_8879de41,
  @Configuration = @Configuration_8879de41,
  @Configuration_Clear = 1,
  @Status = @Status_8879de41,
  @IsCustom = @IsCustom_8879de41,
  @MetadataSource = @MetadataSource_8879de41;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_0984607e UNIQUEIDENTIFIER,
@IntegrationObjectID_0984607e UNIQUEIDENTIFIER,
@Name_0984607e NVARCHAR(255),
@DisplayName_0984607e NVARCHAR(255),
@Description_0984607e NVARCHAR(MAX),
@Category_0984607e NVARCHAR(100),
@Type_0984607e NVARCHAR(100),
@Length_0984607e INT,
@Precision_0984607e INT,
@Scale_0984607e INT,
@AllowsNull_0984607e BIT,
@DefaultValue_0984607e NVARCHAR(255),
@IsPrimaryKey_0984607e BIT,
@IsUniqueKey_0984607e BIT,
@IsReadOnly_0984607e BIT,
@IsRequired_0984607e BIT,
@RelatedIntegrationObjectID_0984607e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_0984607e NVARCHAR(255),
@Sequence_0984607e INT,
@Configuration_0984607e NVARCHAR(MAX),
@Status_0984607e NVARCHAR(25),
@IsCustom_0984607e BIT,
@MetadataSource_0984607e NVARCHAR(20)
SET
  @ID_0984607e = 'A98228BE-D1EA-40DF-B4FC-42F106D68DB0'
SET
  @IntegrationObjectID_0984607e = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_0984607e = N'startVer'
SET
  @DisplayName_0984607e = N'Start Version Period'
SET
  @Description_0984607e = N'Start period or year of the version.'
SET
  @Type_0984607e = N'nvarchar'
SET
  @Length_0984607e = 64
SET
  @AllowsNull_0984607e = 1
SET
  @IsPrimaryKey_0984607e = 0
SET
  @IsUniqueKey_0984607e = 0
SET
  @IsReadOnly_0984607e = 1
SET
  @IsRequired_0984607e = 0
SET
  @Sequence_0984607e = 14
SET
  @Status_0984607e = N'Active'
SET
  @IsCustom_0984607e = 0
SET
  @MetadataSource_0984607e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_0984607e,
  @IntegrationObjectID = @IntegrationObjectID_0984607e,
  @Name = @Name_0984607e,
  @DisplayName = @DisplayName_0984607e,
  @Description = @Description_0984607e,
  @Category = @Category_0984607e,
  @Category_Clear = 1,
  @Type = @Type_0984607e,
  @Length = @Length_0984607e,
  @Precision = @Precision_0984607e,
  @Precision_Clear = 1,
  @Scale = @Scale_0984607e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_0984607e,
  @DefaultValue = @DefaultValue_0984607e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_0984607e,
  @IsUniqueKey = @IsUniqueKey_0984607e,
  @IsReadOnly = @IsReadOnly_0984607e,
  @IsRequired = @IsRequired_0984607e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_0984607e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_0984607e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_0984607e,
  @Configuration = @Configuration_0984607e,
  @Configuration_Clear = 1,
  @Status = @Status_0984607e,
  @IsCustom = @IsCustom_0984607e,
  @MetadataSource = @MetadataSource_0984607e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_fce1c8d5 UNIQUEIDENTIFIER,
@IntegrationObjectID_fce1c8d5 UNIQUEIDENTIFIER,
@Name_fce1c8d5 NVARCHAR(255),
@DisplayName_fce1c8d5 NVARCHAR(255),
@Description_fce1c8d5 NVARCHAR(MAX),
@Category_fce1c8d5 NVARCHAR(100),
@Type_fce1c8d5 NVARCHAR(100),
@Length_fce1c8d5 INT,
@Precision_fce1c8d5 INT,
@Scale_fce1c8d5 INT,
@AllowsNull_fce1c8d5 BIT,
@DefaultValue_fce1c8d5 NVARCHAR(255),
@IsPrimaryKey_fce1c8d5 BIT,
@IsUniqueKey_fce1c8d5 BIT,
@IsReadOnly_fce1c8d5 BIT,
@IsRequired_fce1c8d5 BIT,
@RelatedIntegrationObjectID_fce1c8d5 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_fce1c8d5 NVARCHAR(255),
@Sequence_fce1c8d5 INT,
@Configuration_fce1c8d5 NVARCHAR(MAX),
@Status_fce1c8d5 NVARCHAR(25),
@IsCustom_fce1c8d5 BIT,
@MetadataSource_fce1c8d5 NVARCHAR(20)
SET
  @ID_fce1c8d5 = '68A798B4-3FE5-4925-8709-69BE048732AB'
SET
  @IntegrationObjectID_fce1c8d5 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_fce1c8d5 = N'endVer'
SET
  @DisplayName_fce1c8d5 = N'End Version Period'
SET
  @Description_fce1c8d5 = N'End period or year of the version.'
SET
  @Type_fce1c8d5 = N'nvarchar'
SET
  @Length_fce1c8d5 = 64
SET
  @AllowsNull_fce1c8d5 = 1
SET
  @IsPrimaryKey_fce1c8d5 = 0
SET
  @IsUniqueKey_fce1c8d5 = 0
SET
  @IsReadOnly_fce1c8d5 = 1
SET
  @IsRequired_fce1c8d5 = 0
SET
  @Sequence_fce1c8d5 = 15
SET
  @Status_fce1c8d5 = N'Active'
SET
  @IsCustom_fce1c8d5 = 0
SET
  @MetadataSource_fce1c8d5 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_fce1c8d5,
  @IntegrationObjectID = @IntegrationObjectID_fce1c8d5,
  @Name = @Name_fce1c8d5,
  @DisplayName = @DisplayName_fce1c8d5,
  @Description = @Description_fce1c8d5,
  @Category = @Category_fce1c8d5,
  @Category_Clear = 1,
  @Type = @Type_fce1c8d5,
  @Length = @Length_fce1c8d5,
  @Precision = @Precision_fce1c8d5,
  @Precision_Clear = 1,
  @Scale = @Scale_fce1c8d5,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_fce1c8d5,
  @DefaultValue = @DefaultValue_fce1c8d5,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_fce1c8d5,
  @IsUniqueKey = @IsUniqueKey_fce1c8d5,
  @IsReadOnly = @IsReadOnly_fce1c8d5,
  @IsRequired = @IsRequired_fce1c8d5,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_fce1c8d5,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_fce1c8d5,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_fce1c8d5,
  @Configuration = @Configuration_fce1c8d5,
  @Configuration_Clear = 1,
  @Status = @Status_fce1c8d5,
  @IsCustom = @IsCustom_fce1c8d5,
  @MetadataSource = @MetadataSource_fce1c8d5;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_d758f377 UNIQUEIDENTIFIER,
@IntegrationObjectID_d758f377 UNIQUEIDENTIFIER,
@Name_d758f377 NVARCHAR(255),
@DisplayName_d758f377 NVARCHAR(255),
@Description_d758f377 NVARCHAR(MAX),
@Category_d758f377 NVARCHAR(100),
@Type_d758f377 NVARCHAR(100),
@Length_d758f377 INT,
@Precision_d758f377 INT,
@Scale_d758f377 INT,
@AllowsNull_d758f377 BIT,
@DefaultValue_d758f377 NVARCHAR(255),
@IsPrimaryKey_d758f377 BIT,
@IsUniqueKey_d758f377 BIT,
@IsReadOnly_d758f377 BIT,
@IsRequired_d758f377 BIT,
@RelatedIntegrationObjectID_d758f377 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_d758f377 NVARCHAR(255),
@Sequence_d758f377 INT,
@Configuration_d758f377 NVARCHAR(MAX),
@Status_d758f377 NVARCHAR(25),
@IsCustom_d758f377 BIT,
@MetadataSource_d758f377 NVARCHAR(20)
SET
  @ID_d758f377 = 'A7D467E5-66DB-493B-A235-F42177D81126'
SET
  @IntegrationObjectID_d758f377 = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_d758f377 = N'startPlan'
SET
  @DisplayName_d758f377 = N'Start Plan Period'
SET
  @Description_d758f377 = N'First plan period of a forecast or budget version.'
SET
  @Type_d758f377 = N'nvarchar'
SET
  @Length_d758f377 = 64
SET
  @AllowsNull_d758f377 = 1
SET
  @IsPrimaryKey_d758f377 = 0
SET
  @IsUniqueKey_d758f377 = 0
SET
  @IsReadOnly_d758f377 = 1
SET
  @IsRequired_d758f377 = 0
SET
  @Sequence_d758f377 = 16
SET
  @Status_d758f377 = N'Active'
SET
  @IsCustom_d758f377 = 0
SET
  @MetadataSource_d758f377 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_d758f377,
  @IntegrationObjectID = @IntegrationObjectID_d758f377,
  @Name = @Name_d758f377,
  @DisplayName = @DisplayName_d758f377,
  @Description = @Description_d758f377,
  @Category = @Category_d758f377,
  @Category_Clear = 1,
  @Type = @Type_d758f377,
  @Length = @Length_d758f377,
  @Precision = @Precision_d758f377,
  @Precision_Clear = 1,
  @Scale = @Scale_d758f377,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_d758f377,
  @DefaultValue = @DefaultValue_d758f377,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_d758f377,
  @IsUniqueKey = @IsUniqueKey_d758f377,
  @IsReadOnly = @IsReadOnly_d758f377,
  @IsRequired = @IsRequired_d758f377,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_d758f377,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_d758f377,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_d758f377,
  @Configuration = @Configuration_d758f377,
  @Configuration_Clear = 1,
  @Status = @Status_d758f377,
  @IsCustom = @IsCustom_d758f377,
  @MetadataSource = @MetadataSource_d758f377;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_eed0111b UNIQUEIDENTIFIER,
@IntegrationObjectID_eed0111b UNIQUEIDENTIFIER,
@Name_eed0111b NVARCHAR(255),
@DisplayName_eed0111b NVARCHAR(255),
@Description_eed0111b NVARCHAR(MAX),
@Category_eed0111b NVARCHAR(100),
@Type_eed0111b NVARCHAR(100),
@Length_eed0111b INT,
@Precision_eed0111b INT,
@Scale_eed0111b INT,
@AllowsNull_eed0111b BIT,
@DefaultValue_eed0111b NVARCHAR(255),
@IsPrimaryKey_eed0111b BIT,
@IsUniqueKey_eed0111b BIT,
@IsReadOnly_eed0111b BIT,
@IsRequired_eed0111b BIT,
@RelatedIntegrationObjectID_eed0111b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_eed0111b NVARCHAR(255),
@Sequence_eed0111b INT,
@Configuration_eed0111b NVARCHAR(MAX),
@Status_eed0111b NVARCHAR(25),
@IsCustom_eed0111b BIT,
@MetadataSource_eed0111b NVARCHAR(20)
SET
  @ID_eed0111b = '589BB543-2F0B-41FE-ABBC-52EAEA0D4F4A'
SET
  @IntegrationObjectID_eed0111b = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_eed0111b = N'endPlan'
SET
  @DisplayName_eed0111b = N'End Plan Period'
SET
  @Description_eed0111b = N'Last plan period of a forecast or budget version.'
SET
  @Type_eed0111b = N'nvarchar'
SET
  @Length_eed0111b = 64
SET
  @AllowsNull_eed0111b = 1
SET
  @IsPrimaryKey_eed0111b = 0
SET
  @IsUniqueKey_eed0111b = 0
SET
  @IsReadOnly_eed0111b = 1
SET
  @IsRequired_eed0111b = 0
SET
  @Sequence_eed0111b = 17
SET
  @Status_eed0111b = N'Active'
SET
  @IsCustom_eed0111b = 0
SET
  @MetadataSource_eed0111b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_eed0111b,
  @IntegrationObjectID = @IntegrationObjectID_eed0111b,
  @Name = @Name_eed0111b,
  @DisplayName = @DisplayName_eed0111b,
  @Description = @Description_eed0111b,
  @Category = @Category_eed0111b,
  @Category_Clear = 1,
  @Type = @Type_eed0111b,
  @Length = @Length_eed0111b,
  @Precision = @Precision_eed0111b,
  @Precision_Clear = 1,
  @Scale = @Scale_eed0111b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_eed0111b,
  @DefaultValue = @DefaultValue_eed0111b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_eed0111b,
  @IsUniqueKey = @IsUniqueKey_eed0111b,
  @IsReadOnly = @IsReadOnly_eed0111b,
  @IsRequired = @IsRequired_eed0111b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_eed0111b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_eed0111b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_eed0111b,
  @Configuration = @Configuration_eed0111b,
  @Configuration_Clear = 1,
  @Status = @Status_eed0111b,
  @IsCustom = @IsCustom_eed0111b,
  @MetadataSource = @MetadataSource_eed0111b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f329868e UNIQUEIDENTIFIER,
@IntegrationObjectID_f329868e UNIQUEIDENTIFIER,
@Name_f329868e NVARCHAR(255),
@DisplayName_f329868e NVARCHAR(255),
@Description_f329868e NVARCHAR(MAX),
@Category_f329868e NVARCHAR(100),
@Type_f329868e NVARCHAR(100),
@Length_f329868e INT,
@Precision_f329868e INT,
@Scale_f329868e INT,
@AllowsNull_f329868e BIT,
@DefaultValue_f329868e NVARCHAR(255),
@IsPrimaryKey_f329868e BIT,
@IsUniqueKey_f329868e BIT,
@IsReadOnly_f329868e BIT,
@IsRequired_f329868e BIT,
@RelatedIntegrationObjectID_f329868e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f329868e NVARCHAR(255),
@Sequence_f329868e INT,
@Configuration_f329868e NVARCHAR(MAX),
@Status_f329868e NVARCHAR(25),
@IsCustom_f329868e BIT,
@MetadataSource_f329868e NVARCHAR(20)
SET
  @ID_f329868e = '4CE7140C-C6BB-40BF-A5FA-95885BC66A18'
SET
  @IntegrationObjectID_f329868e = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_f329868e = N'completedValuesThru'
SET
  @DisplayName_f329868e = N'Completed Values Thru'
SET
  @Description_f329868e = N'Last actuals period completed in this version.'
SET
  @Type_f329868e = N'nvarchar'
SET
  @Length_f329868e = 64
SET
  @AllowsNull_f329868e = 1
SET
  @IsPrimaryKey_f329868e = 0
SET
  @IsUniqueKey_f329868e = 0
SET
  @IsReadOnly_f329868e = 1
SET
  @IsRequired_f329868e = 0
SET
  @Sequence_f329868e = 18
SET
  @Status_f329868e = N'Active'
SET
  @IsCustom_f329868e = 0
SET
  @MetadataSource_f329868e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f329868e,
  @IntegrationObjectID = @IntegrationObjectID_f329868e,
  @Name = @Name_f329868e,
  @DisplayName = @DisplayName_f329868e,
  @Description = @Description_f329868e,
  @Category = @Category_f329868e,
  @Category_Clear = 1,
  @Type = @Type_f329868e,
  @Length = @Length_f329868e,
  @Precision = @Precision_f329868e,
  @Precision_Clear = 1,
  @Scale = @Scale_f329868e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f329868e,
  @DefaultValue = @DefaultValue_f329868e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f329868e,
  @IsUniqueKey = @IsUniqueKey_f329868e,
  @IsReadOnly = @IsReadOnly_f329868e,
  @IsRequired = @IsRequired_f329868e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f329868e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f329868e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f329868e,
  @Configuration = @Configuration_f329868e,
  @Configuration_Clear = 1,
  @Status = @Status_f329868e,
  @IsCustom = @IsCustom_f329868e,
  @MetadataSource = @MetadataSource_f329868e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_64bdd4bf UNIQUEIDENTIFIER,
@IntegrationObjectID_64bdd4bf UNIQUEIDENTIFIER,
@Name_64bdd4bf NVARCHAR(255),
@DisplayName_64bdd4bf NVARCHAR(255),
@Description_64bdd4bf NVARCHAR(MAX),
@Category_64bdd4bf NVARCHAR(100),
@Type_64bdd4bf NVARCHAR(100),
@Length_64bdd4bf INT,
@Precision_64bdd4bf INT,
@Scale_64bdd4bf INT,
@AllowsNull_64bdd4bf BIT,
@DefaultValue_64bdd4bf NVARCHAR(255),
@IsPrimaryKey_64bdd4bf BIT,
@IsUniqueKey_64bdd4bf BIT,
@IsReadOnly_64bdd4bf BIT,
@IsRequired_64bdd4bf BIT,
@RelatedIntegrationObjectID_64bdd4bf UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_64bdd4bf NVARCHAR(255),
@Sequence_64bdd4bf INT,
@Configuration_64bdd4bf NVARCHAR(MAX),
@Status_64bdd4bf NVARCHAR(25),
@IsCustom_64bdd4bf BIT,
@MetadataSource_64bdd4bf NVARCHAR(20)
SET
  @ID_64bdd4bf = '81F0CD60-E079-4159-B393-0BF3C01F329D'
SET
  @IntegrationObjectID_64bdd4bf = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_64bdd4bf = N'startScroll'
SET
  @DisplayName_64bdd4bf = N'Start Scroll'
SET
  @Description_64bdd4bf = N'Default initial scroll period in sheets.'
SET
  @Type_64bdd4bf = N'nvarchar'
SET
  @Length_64bdd4bf = 64
SET
  @AllowsNull_64bdd4bf = 1
SET
  @IsPrimaryKey_64bdd4bf = 0
SET
  @IsUniqueKey_64bdd4bf = 0
SET
  @IsReadOnly_64bdd4bf = 1
SET
  @IsRequired_64bdd4bf = 0
SET
  @Sequence_64bdd4bf = 19
SET
  @Status_64bdd4bf = N'Active'
SET
  @IsCustom_64bdd4bf = 0
SET
  @MetadataSource_64bdd4bf = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_64bdd4bf,
  @IntegrationObjectID = @IntegrationObjectID_64bdd4bf,
  @Name = @Name_64bdd4bf,
  @DisplayName = @DisplayName_64bdd4bf,
  @Description = @Description_64bdd4bf,
  @Category = @Category_64bdd4bf,
  @Category_Clear = 1,
  @Type = @Type_64bdd4bf,
  @Length = @Length_64bdd4bf,
  @Precision = @Precision_64bdd4bf,
  @Precision_Clear = 1,
  @Scale = @Scale_64bdd4bf,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_64bdd4bf,
  @DefaultValue = @DefaultValue_64bdd4bf,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_64bdd4bf,
  @IsUniqueKey = @IsUniqueKey_64bdd4bf,
  @IsReadOnly = @IsReadOnly_64bdd4bf,
  @IsRequired = @IsRequired_64bdd4bf,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_64bdd4bf,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_64bdd4bf,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_64bdd4bf,
  @Configuration = @Configuration_64bdd4bf,
  @Configuration_Clear = 1,
  @Status = @Status_64bdd4bf,
  @IsCustom = @IsCustom_64bdd4bf,
  @MetadataSource = @MetadataSource_64bdd4bf;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_bb9798bc UNIQUEIDENTIFIER,
@IntegrationObjectID_bb9798bc UNIQUEIDENTIFIER,
@Name_bb9798bc NVARCHAR(255),
@DisplayName_bb9798bc NVARCHAR(255),
@Description_bb9798bc NVARCHAR(MAX),
@Category_bb9798bc NVARCHAR(100),
@Type_bb9798bc NVARCHAR(100),
@Length_bb9798bc INT,
@Precision_bb9798bc INT,
@Scale_bb9798bc INT,
@AllowsNull_bb9798bc BIT,
@DefaultValue_bb9798bc NVARCHAR(255),
@IsPrimaryKey_bb9798bc BIT,
@IsUniqueKey_bb9798bc BIT,
@IsReadOnly_bb9798bc BIT,
@IsRequired_bb9798bc BIT,
@RelatedIntegrationObjectID_bb9798bc UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_bb9798bc NVARCHAR(255),
@Sequence_bb9798bc INT,
@Configuration_bb9798bc NVARCHAR(MAX),
@Status_bb9798bc NVARCHAR(25),
@IsCustom_bb9798bc BIT,
@MetadataSource_bb9798bc NVARCHAR(20)
SET
  @ID_bb9798bc = '1015797C-4E66-47E3-98E4-38C90CB7C704'
SET
  @IntegrationObjectID_bb9798bc = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_bb9798bc = N'leftScroll'
SET
  @DisplayName_bb9798bc = N'Left Scroll'
SET
  @Description_bb9798bc = N'Leftmost scroll boundary period.'
SET
  @Type_bb9798bc = N'nvarchar'
SET
  @Length_bb9798bc = 64
SET
  @AllowsNull_bb9798bc = 1
SET
  @IsPrimaryKey_bb9798bc = 0
SET
  @IsUniqueKey_bb9798bc = 0
SET
  @IsReadOnly_bb9798bc = 1
SET
  @IsRequired_bb9798bc = 0
SET
  @Sequence_bb9798bc = 20
SET
  @Status_bb9798bc = N'Active'
SET
  @IsCustom_bb9798bc = 0
SET
  @MetadataSource_bb9798bc = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_bb9798bc,
  @IntegrationObjectID = @IntegrationObjectID_bb9798bc,
  @Name = @Name_bb9798bc,
  @DisplayName = @DisplayName_bb9798bc,
  @Description = @Description_bb9798bc,
  @Category = @Category_bb9798bc,
  @Category_Clear = 1,
  @Type = @Type_bb9798bc,
  @Length = @Length_bb9798bc,
  @Precision = @Precision_bb9798bc,
  @Precision_Clear = 1,
  @Scale = @Scale_bb9798bc,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_bb9798bc,
  @DefaultValue = @DefaultValue_bb9798bc,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_bb9798bc,
  @IsUniqueKey = @IsUniqueKey_bb9798bc,
  @IsReadOnly = @IsReadOnly_bb9798bc,
  @IsRequired = @IsRequired_bb9798bc,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_bb9798bc,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_bb9798bc,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_bb9798bc,
  @Configuration = @Configuration_bb9798bc,
  @Configuration_Clear = 1,
  @Status = @Status_bb9798bc,
  @IsCustom = @IsCustom_bb9798bc,
  @MetadataSource = @MetadataSource_bb9798bc;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_cfcd599b UNIQUEIDENTIFIER,
@IntegrationObjectID_cfcd599b UNIQUEIDENTIFIER,
@Name_cfcd599b NVARCHAR(255),
@DisplayName_cfcd599b NVARCHAR(255),
@Description_cfcd599b NVARCHAR(MAX),
@Category_cfcd599b NVARCHAR(100),
@Type_cfcd599b NVARCHAR(100),
@Length_cfcd599b INT,
@Precision_cfcd599b INT,
@Scale_cfcd599b INT,
@AllowsNull_cfcd599b BIT,
@DefaultValue_cfcd599b NVARCHAR(255),
@IsPrimaryKey_cfcd599b BIT,
@IsUniqueKey_cfcd599b BIT,
@IsReadOnly_cfcd599b BIT,
@IsRequired_cfcd599b BIT,
@RelatedIntegrationObjectID_cfcd599b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_cfcd599b NVARCHAR(255),
@Sequence_cfcd599b INT,
@Configuration_cfcd599b NVARCHAR(MAX),
@Status_cfcd599b NVARCHAR(25),
@IsCustom_cfcd599b BIT,
@MetadataSource_cfcd599b NVARCHAR(20)
SET
  @ID_cfcd599b = '9FA9C176-CFBD-4325-8405-D1E759845899'
SET
  @IntegrationObjectID_cfcd599b = '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E'
SET
  @Name_cfcd599b = N'lockLeading'
SET
  @DisplayName_cfcd599b = N'Lock Leading'
SET
  @Description_cfcd599b = N'Leading period lock configuration.'
SET
  @Type_cfcd599b = N'nvarchar'
SET
  @Length_cfcd599b = 64
SET
  @AllowsNull_cfcd599b = 1
SET
  @IsPrimaryKey_cfcd599b = 0
SET
  @IsUniqueKey_cfcd599b = 0
SET
  @IsReadOnly_cfcd599b = 1
SET
  @IsRequired_cfcd599b = 0
SET
  @Sequence_cfcd599b = 21
SET
  @Status_cfcd599b = N'Active'
SET
  @IsCustom_cfcd599b = 0
SET
  @MetadataSource_cfcd599b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_cfcd599b,
  @IntegrationObjectID = @IntegrationObjectID_cfcd599b,
  @Name = @Name_cfcd599b,
  @DisplayName = @DisplayName_cfcd599b,
  @Description = @Description_cfcd599b,
  @Category = @Category_cfcd599b,
  @Category_Clear = 1,
  @Type = @Type_cfcd599b,
  @Length = @Length_cfcd599b,
  @Precision = @Precision_cfcd599b,
  @Precision_Clear = 1,
  @Scale = @Scale_cfcd599b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_cfcd599b,
  @DefaultValue = @DefaultValue_cfcd599b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_cfcd599b,
  @IsUniqueKey = @IsUniqueKey_cfcd599b,
  @IsReadOnly = @IsReadOnly_cfcd599b,
  @IsRequired = @IsRequired_cfcd599b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_cfcd599b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_cfcd599b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_cfcd599b,
  @Configuration = @Configuration_cfcd599b,
  @Configuration_Clear = 1,
  @Status = @Status_cfcd599b,
  @IsCustom = @IsCustom_cfcd599b,
  @MetadataSource = @MetadataSource_cfcd599b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5f1915bd UNIQUEIDENTIFIER,
@IntegrationObjectID_5f1915bd UNIQUEIDENTIFIER,
@Name_5f1915bd NVARCHAR(255),
@DisplayName_5f1915bd NVARCHAR(255),
@Description_5f1915bd NVARCHAR(MAX),
@Category_5f1915bd NVARCHAR(100),
@Type_5f1915bd NVARCHAR(100),
@Length_5f1915bd INT,
@Precision_5f1915bd INT,
@Scale_5f1915bd INT,
@AllowsNull_5f1915bd BIT,
@DefaultValue_5f1915bd NVARCHAR(255),
@IsPrimaryKey_5f1915bd BIT,
@IsUniqueKey_5f1915bd BIT,
@IsReadOnly_5f1915bd BIT,
@IsRequired_5f1915bd BIT,
@RelatedIntegrationObjectID_5f1915bd UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5f1915bd NVARCHAR(255),
@Sequence_5f1915bd INT,
@Configuration_5f1915bd NVARCHAR(MAX),
@Status_5f1915bd NVARCHAR(25),
@IsCustom_5f1915bd BIT,
@MetadataSource_5f1915bd NVARCHAR(20)
SET
  @ID_5f1915bd = '0D250E06-39B1-421B-A122-AD1F9E6A8F02'
SET
  @IntegrationObjectID_5f1915bd = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_5f1915bd = N'id'
SET
  @DisplayName_5f1915bd = N'ID'
SET
  @Description_5f1915bd = N'Internal Adaptive account ID.'
SET
  @Type_5f1915bd = N'nvarchar'
SET
  @Length_5f1915bd = 64
SET
  @AllowsNull_5f1915bd = 0
SET
  @IsPrimaryKey_5f1915bd = 1
SET
  @IsUniqueKey_5f1915bd = 1
SET
  @IsReadOnly_5f1915bd = 1
SET
  @IsRequired_5f1915bd = 1
SET
  @Sequence_5f1915bd = 1
SET
  @Status_5f1915bd = N'Active'
SET
  @IsCustom_5f1915bd = 0
SET
  @MetadataSource_5f1915bd = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5f1915bd,
  @IntegrationObjectID = @IntegrationObjectID_5f1915bd,
  @Name = @Name_5f1915bd,
  @DisplayName = @DisplayName_5f1915bd,
  @Description = @Description_5f1915bd,
  @Category = @Category_5f1915bd,
  @Category_Clear = 1,
  @Type = @Type_5f1915bd,
  @Length = @Length_5f1915bd,
  @Precision = @Precision_5f1915bd,
  @Precision_Clear = 1,
  @Scale = @Scale_5f1915bd,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5f1915bd,
  @DefaultValue = @DefaultValue_5f1915bd,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5f1915bd,
  @IsUniqueKey = @IsUniqueKey_5f1915bd,
  @IsReadOnly = @IsReadOnly_5f1915bd,
  @IsRequired = @IsRequired_5f1915bd,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5f1915bd,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5f1915bd,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5f1915bd,
  @Configuration = @Configuration_5f1915bd,
  @Configuration_Clear = 1,
  @Status = @Status_5f1915bd,
  @IsCustom = @IsCustom_5f1915bd,
  @MetadataSource = @MetadataSource_5f1915bd;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a67ffe77 UNIQUEIDENTIFIER,
@IntegrationObjectID_a67ffe77 UNIQUEIDENTIFIER,
@Name_a67ffe77 NVARCHAR(255),
@DisplayName_a67ffe77 NVARCHAR(255),
@Description_a67ffe77 NVARCHAR(MAX),
@Category_a67ffe77 NVARCHAR(100),
@Type_a67ffe77 NVARCHAR(100),
@Length_a67ffe77 INT,
@Precision_a67ffe77 INT,
@Scale_a67ffe77 INT,
@AllowsNull_a67ffe77 BIT,
@DefaultValue_a67ffe77 NVARCHAR(255),
@IsPrimaryKey_a67ffe77 BIT,
@IsUniqueKey_a67ffe77 BIT,
@IsReadOnly_a67ffe77 BIT,
@IsRequired_a67ffe77 BIT,
@RelatedIntegrationObjectID_a67ffe77 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a67ffe77 NVARCHAR(255),
@Sequence_a67ffe77 INT,
@Configuration_a67ffe77 NVARCHAR(MAX),
@Status_a67ffe77 NVARCHAR(25),
@IsCustom_a67ffe77 BIT,
@MetadataSource_a67ffe77 NVARCHAR(20)
SET
  @ID_a67ffe77 = '83E416D8-8725-4A4A-9A76-C4AEF081C0F7'
SET
  @IntegrationObjectID_a67ffe77 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_a67ffe77 = N'parentId'
SET
  @DisplayName_a67ffe77 = N'Parent ID'
SET
  @Description_a67ffe77 = N'Parent account ID in the account hierarchy.'
SET
  @Type_a67ffe77 = N'nvarchar'
SET
  @Length_a67ffe77 = 64
SET
  @AllowsNull_a67ffe77 = 1
SET
  @IsPrimaryKey_a67ffe77 = 0
SET
  @IsUniqueKey_a67ffe77 = 0
SET
  @IsReadOnly_a67ffe77 = 1
SET
  @IsRequired_a67ffe77 = 0
SET
  @Sequence_a67ffe77 = 2
SET
  @Status_a67ffe77 = N'Active'
SET
  @IsCustom_a67ffe77 = 0
SET
  @MetadataSource_a67ffe77 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a67ffe77,
  @IntegrationObjectID = @IntegrationObjectID_a67ffe77,
  @Name = @Name_a67ffe77,
  @DisplayName = @DisplayName_a67ffe77,
  @Description = @Description_a67ffe77,
  @Category = @Category_a67ffe77,
  @Category_Clear = 1,
  @Type = @Type_a67ffe77,
  @Length = @Length_a67ffe77,
  @Precision = @Precision_a67ffe77,
  @Precision_Clear = 1,
  @Scale = @Scale_a67ffe77,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a67ffe77,
  @DefaultValue = @DefaultValue_a67ffe77,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a67ffe77,
  @IsUniqueKey = @IsUniqueKey_a67ffe77,
  @IsReadOnly = @IsReadOnly_a67ffe77,
  @IsRequired = @IsRequired_a67ffe77,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a67ffe77,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a67ffe77,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a67ffe77,
  @Configuration = @Configuration_a67ffe77,
  @Configuration_Clear = 1,
  @Status = @Status_a67ffe77,
  @IsCustom = @IsCustom_a67ffe77,
  @MetadataSource = @MetadataSource_a67ffe77;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_ec636fb2 UNIQUEIDENTIFIER,
@IntegrationObjectID_ec636fb2 UNIQUEIDENTIFIER,
@Name_ec636fb2 NVARCHAR(255),
@DisplayName_ec636fb2 NVARCHAR(255),
@Description_ec636fb2 NVARCHAR(MAX),
@Category_ec636fb2 NVARCHAR(100),
@Type_ec636fb2 NVARCHAR(100),
@Length_ec636fb2 INT,
@Precision_ec636fb2 INT,
@Scale_ec636fb2 INT,
@AllowsNull_ec636fb2 BIT,
@DefaultValue_ec636fb2 NVARCHAR(255),
@IsPrimaryKey_ec636fb2 BIT,
@IsUniqueKey_ec636fb2 BIT,
@IsReadOnly_ec636fb2 BIT,
@IsRequired_ec636fb2 BIT,
@RelatedIntegrationObjectID_ec636fb2 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_ec636fb2 NVARCHAR(255),
@Sequence_ec636fb2 INT,
@Configuration_ec636fb2 NVARCHAR(MAX),
@Status_ec636fb2 NVARCHAR(25),
@IsCustom_ec636fb2 BIT,
@MetadataSource_ec636fb2 NVARCHAR(20)
SET
  @ID_ec636fb2 = '81E0DD72-8B62-4CD0-96AE-85F695580CAB'
SET
  @IntegrationObjectID_ec636fb2 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_ec636fb2 = N'code'
SET
  @DisplayName_ec636fb2 = N'Code'
SET
  @Description_ec636fb2 = N'Account code identifier.'
SET
  @Type_ec636fb2 = N'nvarchar'
SET
  @Length_ec636fb2 = 128
SET
  @AllowsNull_ec636fb2 = 1
SET
  @IsPrimaryKey_ec636fb2 = 0
SET
  @IsUniqueKey_ec636fb2 = 0
SET
  @IsReadOnly_ec636fb2 = 1
SET
  @IsRequired_ec636fb2 = 0
SET
  @Sequence_ec636fb2 = 3
SET
  @Status_ec636fb2 = N'Active'
SET
  @IsCustom_ec636fb2 = 0
SET
  @MetadataSource_ec636fb2 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_ec636fb2,
  @IntegrationObjectID = @IntegrationObjectID_ec636fb2,
  @Name = @Name_ec636fb2,
  @DisplayName = @DisplayName_ec636fb2,
  @Description = @Description_ec636fb2,
  @Category = @Category_ec636fb2,
  @Category_Clear = 1,
  @Type = @Type_ec636fb2,
  @Length = @Length_ec636fb2,
  @Precision = @Precision_ec636fb2,
  @Precision_Clear = 1,
  @Scale = @Scale_ec636fb2,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_ec636fb2,
  @DefaultValue = @DefaultValue_ec636fb2,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_ec636fb2,
  @IsUniqueKey = @IsUniqueKey_ec636fb2,
  @IsReadOnly = @IsReadOnly_ec636fb2,
  @IsRequired = @IsRequired_ec636fb2,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_ec636fb2,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_ec636fb2,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_ec636fb2,
  @Configuration = @Configuration_ec636fb2,
  @Configuration_Clear = 1,
  @Status = @Status_ec636fb2,
  @IsCustom = @IsCustom_ec636fb2,
  @MetadataSource = @MetadataSource_ec636fb2;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_dd688fdf UNIQUEIDENTIFIER,
@IntegrationObjectID_dd688fdf UNIQUEIDENTIFIER,
@Name_dd688fdf NVARCHAR(255),
@DisplayName_dd688fdf NVARCHAR(255),
@Description_dd688fdf NVARCHAR(MAX),
@Category_dd688fdf NVARCHAR(100),
@Type_dd688fdf NVARCHAR(100),
@Length_dd688fdf INT,
@Precision_dd688fdf INT,
@Scale_dd688fdf INT,
@AllowsNull_dd688fdf BIT,
@DefaultValue_dd688fdf NVARCHAR(255),
@IsPrimaryKey_dd688fdf BIT,
@IsUniqueKey_dd688fdf BIT,
@IsReadOnly_dd688fdf BIT,
@IsRequired_dd688fdf BIT,
@RelatedIntegrationObjectID_dd688fdf UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_dd688fdf NVARCHAR(255),
@Sequence_dd688fdf INT,
@Configuration_dd688fdf NVARCHAR(MAX),
@Status_dd688fdf NVARCHAR(25),
@IsCustom_dd688fdf BIT,
@MetadataSource_dd688fdf NVARCHAR(20)
SET
  @ID_dd688fdf = '13DAAE61-8FEA-4D20-8AB2-32F2BD3C3DB5'
SET
  @IntegrationObjectID_dd688fdf = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_dd688fdf = N'name'
SET
  @DisplayName_dd688fdf = N'Name'
SET
  @Description_dd688fdf = N'Account display name.'
SET
  @Type_dd688fdf = N'nvarchar'
SET
  @Length_dd688fdf = 255
SET
  @AllowsNull_dd688fdf = 1
SET
  @IsPrimaryKey_dd688fdf = 0
SET
  @IsUniqueKey_dd688fdf = 0
SET
  @IsReadOnly_dd688fdf = 1
SET
  @IsRequired_dd688fdf = 0
SET
  @Sequence_dd688fdf = 4
SET
  @Status_dd688fdf = N'Active'
SET
  @IsCustom_dd688fdf = 0
SET
  @MetadataSource_dd688fdf = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_dd688fdf,
  @IntegrationObjectID = @IntegrationObjectID_dd688fdf,
  @Name = @Name_dd688fdf,
  @DisplayName = @DisplayName_dd688fdf,
  @Description = @Description_dd688fdf,
  @Category = @Category_dd688fdf,
  @Category_Clear = 1,
  @Type = @Type_dd688fdf,
  @Length = @Length_dd688fdf,
  @Precision = @Precision_dd688fdf,
  @Precision_Clear = 1,
  @Scale = @Scale_dd688fdf,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_dd688fdf,
  @DefaultValue = @DefaultValue_dd688fdf,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_dd688fdf,
  @IsUniqueKey = @IsUniqueKey_dd688fdf,
  @IsReadOnly = @IsReadOnly_dd688fdf,
  @IsRequired = @IsRequired_dd688fdf,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_dd688fdf,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_dd688fdf,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_dd688fdf,
  @Configuration = @Configuration_dd688fdf,
  @Configuration_Clear = 1,
  @Status = @Status_dd688fdf,
  @IsCustom = @IsCustom_dd688fdf,
  @MetadataSource = @MetadataSource_dd688fdf;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_7aa5fdec UNIQUEIDENTIFIER,
@IntegrationObjectID_7aa5fdec UNIQUEIDENTIFIER,
@Name_7aa5fdec NVARCHAR(255),
@DisplayName_7aa5fdec NVARCHAR(255),
@Description_7aa5fdec NVARCHAR(MAX),
@Category_7aa5fdec NVARCHAR(100),
@Type_7aa5fdec NVARCHAR(100),
@Length_7aa5fdec INT,
@Precision_7aa5fdec INT,
@Scale_7aa5fdec INT,
@AllowsNull_7aa5fdec BIT,
@DefaultValue_7aa5fdec NVARCHAR(255),
@IsPrimaryKey_7aa5fdec BIT,
@IsUniqueKey_7aa5fdec BIT,
@IsReadOnly_7aa5fdec BIT,
@IsRequired_7aa5fdec BIT,
@RelatedIntegrationObjectID_7aa5fdec UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_7aa5fdec NVARCHAR(255),
@Sequence_7aa5fdec INT,
@Configuration_7aa5fdec NVARCHAR(MAX),
@Status_7aa5fdec NVARCHAR(25),
@IsCustom_7aa5fdec BIT,
@MetadataSource_7aa5fdec NVARCHAR(20)
SET
  @ID_7aa5fdec = 'EF4DC241-DE63-437C-A289-1CB90241A158'
SET
  @IntegrationObjectID_7aa5fdec = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_7aa5fdec = N'shortName'
SET
  @DisplayName_7aa5fdec = N'Short Name'
SET
  @Description_7aa5fdec = N'Abbreviated account name.'
SET
  @Type_7aa5fdec = N'nvarchar'
SET
  @Length_7aa5fdec = 128
SET
  @AllowsNull_7aa5fdec = 1
SET
  @IsPrimaryKey_7aa5fdec = 0
SET
  @IsUniqueKey_7aa5fdec = 0
SET
  @IsReadOnly_7aa5fdec = 1
SET
  @IsRequired_7aa5fdec = 0
SET
  @Sequence_7aa5fdec = 5
SET
  @Status_7aa5fdec = N'Active'
SET
  @IsCustom_7aa5fdec = 0
SET
  @MetadataSource_7aa5fdec = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_7aa5fdec,
  @IntegrationObjectID = @IntegrationObjectID_7aa5fdec,
  @Name = @Name_7aa5fdec,
  @DisplayName = @DisplayName_7aa5fdec,
  @Description = @Description_7aa5fdec,
  @Category = @Category_7aa5fdec,
  @Category_Clear = 1,
  @Type = @Type_7aa5fdec,
  @Length = @Length_7aa5fdec,
  @Precision = @Precision_7aa5fdec,
  @Precision_Clear = 1,
  @Scale = @Scale_7aa5fdec,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_7aa5fdec,
  @DefaultValue = @DefaultValue_7aa5fdec,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_7aa5fdec,
  @IsUniqueKey = @IsUniqueKey_7aa5fdec,
  @IsReadOnly = @IsReadOnly_7aa5fdec,
  @IsRequired = @IsRequired_7aa5fdec,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_7aa5fdec,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_7aa5fdec,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_7aa5fdec,
  @Configuration = @Configuration_7aa5fdec,
  @Configuration_Clear = 1,
  @Status = @Status_7aa5fdec,
  @IsCustom = @IsCustom_7aa5fdec,
  @MetadataSource = @MetadataSource_7aa5fdec;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_916c07e9 UNIQUEIDENTIFIER,
@IntegrationObjectID_916c07e9 UNIQUEIDENTIFIER,
@Name_916c07e9 NVARCHAR(255),
@DisplayName_916c07e9 NVARCHAR(255),
@Description_916c07e9 NVARCHAR(MAX),
@Category_916c07e9 NVARCHAR(100),
@Type_916c07e9 NVARCHAR(100),
@Length_916c07e9 INT,
@Precision_916c07e9 INT,
@Scale_916c07e9 INT,
@AllowsNull_916c07e9 BIT,
@DefaultValue_916c07e9 NVARCHAR(255),
@IsPrimaryKey_916c07e9 BIT,
@IsUniqueKey_916c07e9 BIT,
@IsReadOnly_916c07e9 BIT,
@IsRequired_916c07e9 BIT,
@RelatedIntegrationObjectID_916c07e9 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_916c07e9 NVARCHAR(255),
@Sequence_916c07e9 INT,
@Configuration_916c07e9 NVARCHAR(MAX),
@Status_916c07e9 NVARCHAR(25),
@IsCustom_916c07e9 BIT,
@MetadataSource_916c07e9 NVARCHAR(20)
SET
  @ID_916c07e9 = '28E6D3EE-FBE4-4986-85E0-5454F6912A0A'
SET
  @IntegrationObjectID_916c07e9 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_916c07e9 = N'description'
SET
  @DisplayName_916c07e9 = N'Description'
SET
  @Description_916c07e9 = N'Account description text.'
SET
  @Type_916c07e9 = N'nvarchar'
SET
  @Length_916c07e9 = 4000
SET
  @AllowsNull_916c07e9 = 1
SET
  @IsPrimaryKey_916c07e9 = 0
SET
  @IsUniqueKey_916c07e9 = 0
SET
  @IsReadOnly_916c07e9 = 1
SET
  @IsRequired_916c07e9 = 0
SET
  @Sequence_916c07e9 = 6
SET
  @Status_916c07e9 = N'Active'
SET
  @IsCustom_916c07e9 = 0
SET
  @MetadataSource_916c07e9 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_916c07e9,
  @IntegrationObjectID = @IntegrationObjectID_916c07e9,
  @Name = @Name_916c07e9,
  @DisplayName = @DisplayName_916c07e9,
  @Description = @Description_916c07e9,
  @Category = @Category_916c07e9,
  @Category_Clear = 1,
  @Type = @Type_916c07e9,
  @Length = @Length_916c07e9,
  @Precision = @Precision_916c07e9,
  @Precision_Clear = 1,
  @Scale = @Scale_916c07e9,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_916c07e9,
  @DefaultValue = @DefaultValue_916c07e9,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_916c07e9,
  @IsUniqueKey = @IsUniqueKey_916c07e9,
  @IsReadOnly = @IsReadOnly_916c07e9,
  @IsRequired = @IsRequired_916c07e9,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_916c07e9,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_916c07e9,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_916c07e9,
  @Configuration = @Configuration_916c07e9,
  @Configuration_Clear = 1,
  @Status = @Status_916c07e9,
  @IsCustom = @IsCustom_916c07e9,
  @MetadataSource = @MetadataSource_916c07e9;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e3435a67 UNIQUEIDENTIFIER,
@IntegrationObjectID_e3435a67 UNIQUEIDENTIFIER,
@Name_e3435a67 NVARCHAR(255),
@DisplayName_e3435a67 NVARCHAR(255),
@Description_e3435a67 NVARCHAR(MAX),
@Category_e3435a67 NVARCHAR(100),
@Type_e3435a67 NVARCHAR(100),
@Length_e3435a67 INT,
@Precision_e3435a67 INT,
@Scale_e3435a67 INT,
@AllowsNull_e3435a67 BIT,
@DefaultValue_e3435a67 NVARCHAR(255),
@IsPrimaryKey_e3435a67 BIT,
@IsUniqueKey_e3435a67 BIT,
@IsReadOnly_e3435a67 BIT,
@IsRequired_e3435a67 BIT,
@RelatedIntegrationObjectID_e3435a67 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e3435a67 NVARCHAR(255),
@Sequence_e3435a67 INT,
@Configuration_e3435a67 NVARCHAR(MAX),
@Status_e3435a67 NVARCHAR(25),
@IsCustom_e3435a67 BIT,
@MetadataSource_e3435a67 NVARCHAR(20)
SET
  @ID_e3435a67 = '8EC6CE4A-8A2D-46D3-BBC9-0E8D51C007C2'
SET
  @IntegrationObjectID_e3435a67 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_e3435a67 = N'accountTypeCode'
SET
  @DisplayName_e3435a67 = N'Account Type Code'
SET
  @Description_e3435a67 = N'Adaptive account type classification code.'
SET
  @Type_e3435a67 = N'nvarchar'
SET
  @Length_e3435a67 = 64
SET
  @AllowsNull_e3435a67 = 1
SET
  @IsPrimaryKey_e3435a67 = 0
SET
  @IsUniqueKey_e3435a67 = 0
SET
  @IsReadOnly_e3435a67 = 1
SET
  @IsRequired_e3435a67 = 0
SET
  @Sequence_e3435a67 = 7
SET
  @Status_e3435a67 = N'Active'
SET
  @IsCustom_e3435a67 = 0
SET
  @MetadataSource_e3435a67 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e3435a67,
  @IntegrationObjectID = @IntegrationObjectID_e3435a67,
  @Name = @Name_e3435a67,
  @DisplayName = @DisplayName_e3435a67,
  @Description = @Description_e3435a67,
  @Category = @Category_e3435a67,
  @Category_Clear = 1,
  @Type = @Type_e3435a67,
  @Length = @Length_e3435a67,
  @Precision = @Precision_e3435a67,
  @Precision_Clear = 1,
  @Scale = @Scale_e3435a67,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e3435a67,
  @DefaultValue = @DefaultValue_e3435a67,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e3435a67,
  @IsUniqueKey = @IsUniqueKey_e3435a67,
  @IsReadOnly = @IsReadOnly_e3435a67,
  @IsRequired = @IsRequired_e3435a67,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e3435a67,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e3435a67,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e3435a67,
  @Configuration = @Configuration_e3435a67,
  @Configuration_Clear = 1,
  @Status = @Status_e3435a67,
  @IsCustom = @IsCustom_e3435a67,
  @MetadataSource = @MetadataSource_e3435a67;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_920a2b33 UNIQUEIDENTIFIER,
@IntegrationObjectID_920a2b33 UNIQUEIDENTIFIER,
@Name_920a2b33 NVARCHAR(255),
@DisplayName_920a2b33 NVARCHAR(255),
@Description_920a2b33 NVARCHAR(MAX),
@Category_920a2b33 NVARCHAR(100),
@Type_920a2b33 NVARCHAR(100),
@Length_920a2b33 INT,
@Precision_920a2b33 INT,
@Scale_920a2b33 INT,
@AllowsNull_920a2b33 BIT,
@DefaultValue_920a2b33 NVARCHAR(255),
@IsPrimaryKey_920a2b33 BIT,
@IsUniqueKey_920a2b33 BIT,
@IsReadOnly_920a2b33 BIT,
@IsRequired_920a2b33 BIT,
@RelatedIntegrationObjectID_920a2b33 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_920a2b33 NVARCHAR(255),
@Sequence_920a2b33 INT,
@Configuration_920a2b33 NVARCHAR(MAX),
@Status_920a2b33 NVARCHAR(25),
@IsCustom_920a2b33 BIT,
@MetadataSource_920a2b33 NVARCHAR(20)
SET
  @ID_920a2b33 = 'A647980D-48BA-4C4F-A20A-4F86021046BB'
SET
  @IntegrationObjectID_920a2b33 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_920a2b33 = N'subType'
SET
  @DisplayName_920a2b33 = N'Sub Type'
SET
  @Description_920a2b33 = N'Account sub-type classification.'
SET
  @Type_920a2b33 = N'nvarchar'
SET
  @Length_920a2b33 = 64
SET
  @AllowsNull_920a2b33 = 1
SET
  @IsPrimaryKey_920a2b33 = 0
SET
  @IsUniqueKey_920a2b33 = 0
SET
  @IsReadOnly_920a2b33 = 1
SET
  @IsRequired_920a2b33 = 0
SET
  @Sequence_920a2b33 = 8
SET
  @Status_920a2b33 = N'Active'
SET
  @IsCustom_920a2b33 = 0
SET
  @MetadataSource_920a2b33 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_920a2b33,
  @IntegrationObjectID = @IntegrationObjectID_920a2b33,
  @Name = @Name_920a2b33,
  @DisplayName = @DisplayName_920a2b33,
  @Description = @Description_920a2b33,
  @Category = @Category_920a2b33,
  @Category_Clear = 1,
  @Type = @Type_920a2b33,
  @Length = @Length_920a2b33,
  @Precision = @Precision_920a2b33,
  @Precision_Clear = 1,
  @Scale = @Scale_920a2b33,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_920a2b33,
  @DefaultValue = @DefaultValue_920a2b33,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_920a2b33,
  @IsUniqueKey = @IsUniqueKey_920a2b33,
  @IsReadOnly = @IsReadOnly_920a2b33,
  @IsRequired = @IsRequired_920a2b33,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_920a2b33,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_920a2b33,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_920a2b33,
  @Configuration = @Configuration_920a2b33,
  @Configuration_Clear = 1,
  @Status = @Status_920a2b33,
  @IsCustom = @IsCustom_920a2b33,
  @MetadataSource = @MetadataSource_920a2b33;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c4ed3f00 UNIQUEIDENTIFIER,
@IntegrationObjectID_c4ed3f00 UNIQUEIDENTIFIER,
@Name_c4ed3f00 NVARCHAR(255),
@DisplayName_c4ed3f00 NVARCHAR(255),
@Description_c4ed3f00 NVARCHAR(MAX),
@Category_c4ed3f00 NVARCHAR(100),
@Type_c4ed3f00 NVARCHAR(100),
@Length_c4ed3f00 INT,
@Precision_c4ed3f00 INT,
@Scale_c4ed3f00 INT,
@AllowsNull_c4ed3f00 BIT,
@DefaultValue_c4ed3f00 NVARCHAR(255),
@IsPrimaryKey_c4ed3f00 BIT,
@IsUniqueKey_c4ed3f00 BIT,
@IsReadOnly_c4ed3f00 BIT,
@IsRequired_c4ed3f00 BIT,
@RelatedIntegrationObjectID_c4ed3f00 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c4ed3f00 NVARCHAR(255),
@Sequence_c4ed3f00 INT,
@Configuration_c4ed3f00 NVARCHAR(MAX),
@Status_c4ed3f00 NVARCHAR(25),
@IsCustom_c4ed3f00 BIT,
@MetadataSource_c4ed3f00 NVARCHAR(20)
SET
  @ID_c4ed3f00 = '8926A633-BA19-416F-9519-A6DA3C21E9EC'
SET
  @IntegrationObjectID_c4ed3f00 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_c4ed3f00 = N'timeStratum'
SET
  @DisplayName_c4ed3f00 = N'Time Stratum'
SET
  @Description_c4ed3f00 = N'Time granularity stratum configured for the account.'
SET
  @Type_c4ed3f00 = N'nvarchar'
SET
  @Length_c4ed3f00 = 64
SET
  @AllowsNull_c4ed3f00 = 1
SET
  @IsPrimaryKey_c4ed3f00 = 0
SET
  @IsUniqueKey_c4ed3f00 = 0
SET
  @IsReadOnly_c4ed3f00 = 1
SET
  @IsRequired_c4ed3f00 = 0
SET
  @Sequence_c4ed3f00 = 9
SET
  @Status_c4ed3f00 = N'Active'
SET
  @IsCustom_c4ed3f00 = 0
SET
  @MetadataSource_c4ed3f00 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c4ed3f00,
  @IntegrationObjectID = @IntegrationObjectID_c4ed3f00,
  @Name = @Name_c4ed3f00,
  @DisplayName = @DisplayName_c4ed3f00,
  @Description = @Description_c4ed3f00,
  @Category = @Category_c4ed3f00,
  @Category_Clear = 1,
  @Type = @Type_c4ed3f00,
  @Length = @Length_c4ed3f00,
  @Precision = @Precision_c4ed3f00,
  @Precision_Clear = 1,
  @Scale = @Scale_c4ed3f00,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c4ed3f00,
  @DefaultValue = @DefaultValue_c4ed3f00,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c4ed3f00,
  @IsUniqueKey = @IsUniqueKey_c4ed3f00,
  @IsReadOnly = @IsReadOnly_c4ed3f00,
  @IsRequired = @IsRequired_c4ed3f00,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c4ed3f00,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c4ed3f00,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c4ed3f00,
  @Configuration = @Configuration_c4ed3f00,
  @Configuration_Clear = 1,
  @Status = @Status_c4ed3f00,
  @IsCustom = @IsCustom_c4ed3f00,
  @MetadataSource = @MetadataSource_c4ed3f00;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_20fec1d1 UNIQUEIDENTIFIER,
@IntegrationObjectID_20fec1d1 UNIQUEIDENTIFIER,
@Name_20fec1d1 NVARCHAR(255),
@DisplayName_20fec1d1 NVARCHAR(255),
@Description_20fec1d1 NVARCHAR(MAX),
@Category_20fec1d1 NVARCHAR(100),
@Type_20fec1d1 NVARCHAR(100),
@Length_20fec1d1 INT,
@Precision_20fec1d1 INT,
@Scale_20fec1d1 INT,
@AllowsNull_20fec1d1 BIT,
@DefaultValue_20fec1d1 NVARCHAR(255),
@IsPrimaryKey_20fec1d1 BIT,
@IsUniqueKey_20fec1d1 BIT,
@IsReadOnly_20fec1d1 BIT,
@IsRequired_20fec1d1 BIT,
@RelatedIntegrationObjectID_20fec1d1 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_20fec1d1 NVARCHAR(255),
@Sequence_20fec1d1 INT,
@Configuration_20fec1d1 NVARCHAR(MAX),
@Status_20fec1d1 NVARCHAR(25),
@IsCustom_20fec1d1 BIT,
@MetadataSource_20fec1d1 NVARCHAR(20)
SET
  @ID_20fec1d1 = '02CC5C83-D9B7-4DAC-B9EC-CC83FB6ECD69'
SET
  @IntegrationObjectID_20fec1d1 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_20fec1d1 = N'displayAs'
SET
  @DisplayName_20fec1d1 = N'Display As'
SET
  @Description_20fec1d1 = N'Numeric display format setting.'
SET
  @Type_20fec1d1 = N'nvarchar'
SET
  @Length_20fec1d1 = 64
SET
  @AllowsNull_20fec1d1 = 1
SET
  @IsPrimaryKey_20fec1d1 = 0
SET
  @IsUniqueKey_20fec1d1 = 0
SET
  @IsReadOnly_20fec1d1 = 1
SET
  @IsRequired_20fec1d1 = 0
SET
  @Sequence_20fec1d1 = 10
SET
  @Status_20fec1d1 = N'Active'
SET
  @IsCustom_20fec1d1 = 0
SET
  @MetadataSource_20fec1d1 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_20fec1d1,
  @IntegrationObjectID = @IntegrationObjectID_20fec1d1,
  @Name = @Name_20fec1d1,
  @DisplayName = @DisplayName_20fec1d1,
  @Description = @Description_20fec1d1,
  @Category = @Category_20fec1d1,
  @Category_Clear = 1,
  @Type = @Type_20fec1d1,
  @Length = @Length_20fec1d1,
  @Precision = @Precision_20fec1d1,
  @Precision_Clear = 1,
  @Scale = @Scale_20fec1d1,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_20fec1d1,
  @DefaultValue = @DefaultValue_20fec1d1,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_20fec1d1,
  @IsUniqueKey = @IsUniqueKey_20fec1d1,
  @IsReadOnly = @IsReadOnly_20fec1d1,
  @IsRequired = @IsRequired_20fec1d1,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_20fec1d1,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_20fec1d1,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_20fec1d1,
  @Configuration = @Configuration_20fec1d1,
  @Configuration_Clear = 1,
  @Status = @Status_20fec1d1,
  @IsCustom = @IsCustom_20fec1d1,
  @MetadataSource = @MetadataSource_20fec1d1;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_919295d6 UNIQUEIDENTIFIER,
@IntegrationObjectID_919295d6 UNIQUEIDENTIFIER,
@Name_919295d6 NVARCHAR(255),
@DisplayName_919295d6 NVARCHAR(255),
@Description_919295d6 NVARCHAR(MAX),
@Category_919295d6 NVARCHAR(100),
@Type_919295d6 NVARCHAR(100),
@Length_919295d6 INT,
@Precision_919295d6 INT,
@Scale_919295d6 INT,
@AllowsNull_919295d6 BIT,
@DefaultValue_919295d6 NVARCHAR(255),
@IsPrimaryKey_919295d6 BIT,
@IsUniqueKey_919295d6 BIT,
@IsReadOnly_919295d6 BIT,
@IsRequired_919295d6 BIT,
@RelatedIntegrationObjectID_919295d6 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_919295d6 NVARCHAR(255),
@Sequence_919295d6 INT,
@Configuration_919295d6 NVARCHAR(MAX),
@Status_919295d6 NVARCHAR(25),
@IsCustom_919295d6 BIT,
@MetadataSource_919295d6 NVARCHAR(20)
SET
  @ID_919295d6 = '4BE2695A-3A7B-4D07-A105-505E01685D2C'
SET
  @IntegrationObjectID_919295d6 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_919295d6 = N'decimalPrecision'
SET
  @DisplayName_919295d6 = N'Decimal Precision'
SET
  @Description_919295d6 = N'Decimal places displayed for values.'
SET
  @Type_919295d6 = N'integer'
SET
  @AllowsNull_919295d6 = 1
SET
  @IsPrimaryKey_919295d6 = 0
SET
  @IsUniqueKey_919295d6 = 0
SET
  @IsReadOnly_919295d6 = 1
SET
  @IsRequired_919295d6 = 0
SET
  @Sequence_919295d6 = 11
SET
  @Status_919295d6 = N'Active'
SET
  @IsCustom_919295d6 = 0
SET
  @MetadataSource_919295d6 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_919295d6,
  @IntegrationObjectID = @IntegrationObjectID_919295d6,
  @Name = @Name_919295d6,
  @DisplayName = @DisplayName_919295d6,
  @Description = @Description_919295d6,
  @Category = @Category_919295d6,
  @Category_Clear = 1,
  @Type = @Type_919295d6,
  @Length = @Length_919295d6,
  @Length_Clear = 1,
  @Precision = @Precision_919295d6,
  @Precision_Clear = 1,
  @Scale = @Scale_919295d6,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_919295d6,
  @DefaultValue = @DefaultValue_919295d6,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_919295d6,
  @IsUniqueKey = @IsUniqueKey_919295d6,
  @IsReadOnly = @IsReadOnly_919295d6,
  @IsRequired = @IsRequired_919295d6,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_919295d6,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_919295d6,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_919295d6,
  @Configuration = @Configuration_919295d6,
  @Configuration_Clear = 1,
  @Status = @Status_919295d6,
  @IsCustom = @IsCustom_919295d6,
  @MetadataSource = @MetadataSource_919295d6;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_672ab93f UNIQUEIDENTIFIER,
@IntegrationObjectID_672ab93f UNIQUEIDENTIFIER,
@Name_672ab93f NVARCHAR(255),
@DisplayName_672ab93f NVARCHAR(255),
@Description_672ab93f NVARCHAR(MAX),
@Category_672ab93f NVARCHAR(100),
@Type_672ab93f NVARCHAR(100),
@Length_672ab93f INT,
@Precision_672ab93f INT,
@Scale_672ab93f INT,
@AllowsNull_672ab93f BIT,
@DefaultValue_672ab93f NVARCHAR(255),
@IsPrimaryKey_672ab93f BIT,
@IsUniqueKey_672ab93f BIT,
@IsReadOnly_672ab93f BIT,
@IsRequired_672ab93f BIT,
@RelatedIntegrationObjectID_672ab93f UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_672ab93f NVARCHAR(255),
@Sequence_672ab93f INT,
@Configuration_672ab93f NVARCHAR(MAX),
@Status_672ab93f NVARCHAR(25),
@IsCustom_672ab93f BIT,
@MetadataSource_672ab93f NVARCHAR(20)
SET
  @ID_672ab93f = '1F52D5FF-9A71-466B-A9B4-083C68AFA8E8'
SET
  @IntegrationObjectID_672ab93f = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_672ab93f = N'isAssumption'
SET
  @DisplayName_672ab93f = N'Is Assumption'
SET
  @Description_672ab93f = N'Whether this is an assumption account.'
SET
  @Type_672ab93f = N'boolean'
SET
  @AllowsNull_672ab93f = 1
SET
  @IsPrimaryKey_672ab93f = 0
SET
  @IsUniqueKey_672ab93f = 0
SET
  @IsReadOnly_672ab93f = 1
SET
  @IsRequired_672ab93f = 0
SET
  @Sequence_672ab93f = 12
SET
  @Status_672ab93f = N'Active'
SET
  @IsCustom_672ab93f = 0
SET
  @MetadataSource_672ab93f = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_672ab93f,
  @IntegrationObjectID = @IntegrationObjectID_672ab93f,
  @Name = @Name_672ab93f,
  @DisplayName = @DisplayName_672ab93f,
  @Description = @Description_672ab93f,
  @Category = @Category_672ab93f,
  @Category_Clear = 1,
  @Type = @Type_672ab93f,
  @Length = @Length_672ab93f,
  @Length_Clear = 1,
  @Precision = @Precision_672ab93f,
  @Precision_Clear = 1,
  @Scale = @Scale_672ab93f,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_672ab93f,
  @DefaultValue = @DefaultValue_672ab93f,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_672ab93f,
  @IsUniqueKey = @IsUniqueKey_672ab93f,
  @IsReadOnly = @IsReadOnly_672ab93f,
  @IsRequired = @IsRequired_672ab93f,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_672ab93f,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_672ab93f,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_672ab93f,
  @Configuration = @Configuration_672ab93f,
  @Configuration_Clear = 1,
  @Status = @Status_672ab93f,
  @IsCustom = @IsCustom_672ab93f,
  @MetadataSource = @MetadataSource_672ab93f;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_57ddbbd9 UNIQUEIDENTIFIER,
@IntegrationObjectID_57ddbbd9 UNIQUEIDENTIFIER,
@Name_57ddbbd9 NVARCHAR(255),
@DisplayName_57ddbbd9 NVARCHAR(255),
@Description_57ddbbd9 NVARCHAR(MAX),
@Category_57ddbbd9 NVARCHAR(100),
@Type_57ddbbd9 NVARCHAR(100),
@Length_57ddbbd9 INT,
@Precision_57ddbbd9 INT,
@Scale_57ddbbd9 INT,
@AllowsNull_57ddbbd9 BIT,
@DefaultValue_57ddbbd9 NVARCHAR(255),
@IsPrimaryKey_57ddbbd9 BIT,
@IsUniqueKey_57ddbbd9 BIT,
@IsReadOnly_57ddbbd9 BIT,
@IsRequired_57ddbbd9 BIT,
@RelatedIntegrationObjectID_57ddbbd9 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_57ddbbd9 NVARCHAR(255),
@Sequence_57ddbbd9 INT,
@Configuration_57ddbbd9 NVARCHAR(MAX),
@Status_57ddbbd9 NVARCHAR(25),
@IsCustom_57ddbbd9 BIT,
@MetadataSource_57ddbbd9 NVARCHAR(20)
SET
  @ID_57ddbbd9 = '251130E8-27CF-47B7-9AAB-930183F5B9CD'
SET
  @IntegrationObjectID_57ddbbd9 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_57ddbbd9 = N'suppressZeroes'
SET
  @DisplayName_57ddbbd9 = N'Suppress Zeroes'
SET
  @Description_57ddbbd9 = N'Whether zero values are suppressed in reports.'
SET
  @Type_57ddbbd9 = N'boolean'
SET
  @AllowsNull_57ddbbd9 = 1
SET
  @IsPrimaryKey_57ddbbd9 = 0
SET
  @IsUniqueKey_57ddbbd9 = 0
SET
  @IsReadOnly_57ddbbd9 = 1
SET
  @IsRequired_57ddbbd9 = 0
SET
  @Sequence_57ddbbd9 = 13
SET
  @Status_57ddbbd9 = N'Active'
SET
  @IsCustom_57ddbbd9 = 0
SET
  @MetadataSource_57ddbbd9 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_57ddbbd9,
  @IntegrationObjectID = @IntegrationObjectID_57ddbbd9,
  @Name = @Name_57ddbbd9,
  @DisplayName = @DisplayName_57ddbbd9,
  @Description = @Description_57ddbbd9,
  @Category = @Category_57ddbbd9,
  @Category_Clear = 1,
  @Type = @Type_57ddbbd9,
  @Length = @Length_57ddbbd9,
  @Length_Clear = 1,
  @Precision = @Precision_57ddbbd9,
  @Precision_Clear = 1,
  @Scale = @Scale_57ddbbd9,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_57ddbbd9,
  @DefaultValue = @DefaultValue_57ddbbd9,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_57ddbbd9,
  @IsUniqueKey = @IsUniqueKey_57ddbbd9,
  @IsReadOnly = @IsReadOnly_57ddbbd9,
  @IsRequired = @IsRequired_57ddbbd9,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_57ddbbd9,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_57ddbbd9,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_57ddbbd9,
  @Configuration = @Configuration_57ddbbd9,
  @Configuration_Clear = 1,
  @Status = @Status_57ddbbd9,
  @IsCustom = @IsCustom_57ddbbd9,
  @MetadataSource = @MetadataSource_57ddbbd9;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f69e9a14 UNIQUEIDENTIFIER,
@IntegrationObjectID_f69e9a14 UNIQUEIDENTIFIER,
@Name_f69e9a14 NVARCHAR(255),
@DisplayName_f69e9a14 NVARCHAR(255),
@Description_f69e9a14 NVARCHAR(MAX),
@Category_f69e9a14 NVARCHAR(100),
@Type_f69e9a14 NVARCHAR(100),
@Length_f69e9a14 INT,
@Precision_f69e9a14 INT,
@Scale_f69e9a14 INT,
@AllowsNull_f69e9a14 BIT,
@DefaultValue_f69e9a14 NVARCHAR(255),
@IsPrimaryKey_f69e9a14 BIT,
@IsUniqueKey_f69e9a14 BIT,
@IsReadOnly_f69e9a14 BIT,
@IsRequired_f69e9a14 BIT,
@RelatedIntegrationObjectID_f69e9a14 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f69e9a14 NVARCHAR(255),
@Sequence_f69e9a14 INT,
@Configuration_f69e9a14 NVARCHAR(MAX),
@Status_f69e9a14 NVARCHAR(25),
@IsCustom_f69e9a14 BIT,
@MetadataSource_f69e9a14 NVARCHAR(20)
SET
  @ID_f69e9a14 = 'FC2C7F5F-C32A-4A75-A2CC-69F6D7769781'
SET
  @IntegrationObjectID_f69e9a14 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_f69e9a14 = N'isDefaultRoot'
SET
  @DisplayName_f69e9a14 = N'Is Default Root'
SET
  @Description_f69e9a14 = N'Whether this account is a default root node.'
SET
  @Type_f69e9a14 = N'boolean'
SET
  @AllowsNull_f69e9a14 = 1
SET
  @IsPrimaryKey_f69e9a14 = 0
SET
  @IsUniqueKey_f69e9a14 = 0
SET
  @IsReadOnly_f69e9a14 = 1
SET
  @IsRequired_f69e9a14 = 0
SET
  @Sequence_f69e9a14 = 14
SET
  @Status_f69e9a14 = N'Active'
SET
  @IsCustom_f69e9a14 = 0
SET
  @MetadataSource_f69e9a14 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f69e9a14,
  @IntegrationObjectID = @IntegrationObjectID_f69e9a14,
  @Name = @Name_f69e9a14,
  @DisplayName = @DisplayName_f69e9a14,
  @Description = @Description_f69e9a14,
  @Category = @Category_f69e9a14,
  @Category_Clear = 1,
  @Type = @Type_f69e9a14,
  @Length = @Length_f69e9a14,
  @Length_Clear = 1,
  @Precision = @Precision_f69e9a14,
  @Precision_Clear = 1,
  @Scale = @Scale_f69e9a14,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f69e9a14,
  @DefaultValue = @DefaultValue_f69e9a14,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f69e9a14,
  @IsUniqueKey = @IsUniqueKey_f69e9a14,
  @IsReadOnly = @IsReadOnly_f69e9a14,
  @IsRequired = @IsRequired_f69e9a14,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f69e9a14,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f69e9a14,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f69e9a14,
  @Configuration = @Configuration_f69e9a14,
  @Configuration_Clear = 1,
  @Status = @Status_f69e9a14,
  @IsCustom = @IsCustom_f69e9a14,
  @MetadataSource = @MetadataSource_f69e9a14;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e700c48f UNIQUEIDENTIFIER,
@IntegrationObjectID_e700c48f UNIQUEIDENTIFIER,
@Name_e700c48f NVARCHAR(255),
@DisplayName_e700c48f NVARCHAR(255),
@Description_e700c48f NVARCHAR(MAX),
@Category_e700c48f NVARCHAR(100),
@Type_e700c48f NVARCHAR(100),
@Length_e700c48f INT,
@Precision_e700c48f INT,
@Scale_e700c48f INT,
@AllowsNull_e700c48f BIT,
@DefaultValue_e700c48f NVARCHAR(255),
@IsPrimaryKey_e700c48f BIT,
@IsUniqueKey_e700c48f BIT,
@IsReadOnly_e700c48f BIT,
@IsRequired_e700c48f BIT,
@RelatedIntegrationObjectID_e700c48f UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e700c48f NVARCHAR(255),
@Sequence_e700c48f INT,
@Configuration_e700c48f NVARCHAR(MAX),
@Status_e700c48f NVARCHAR(25),
@IsCustom_e700c48f BIT,
@MetadataSource_e700c48f NVARCHAR(20)
SET
  @ID_e700c48f = '332F5ABE-04B9-4B68-9A0E-85CD29185B5D'
SET
  @IntegrationObjectID_e700c48f = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_e700c48f = N'balanceType'
SET
  @DisplayName_e700c48f = N'Balance Type'
SET
  @Description_e700c48f = N'Debit or credit balance classification.'
SET
  @Type_e700c48f = N'nvarchar'
SET
  @Length_e700c48f = 64
SET
  @AllowsNull_e700c48f = 1
SET
  @IsPrimaryKey_e700c48f = 0
SET
  @IsUniqueKey_e700c48f = 0
SET
  @IsReadOnly_e700c48f = 1
SET
  @IsRequired_e700c48f = 0
SET
  @Sequence_e700c48f = 15
SET
  @Status_e700c48f = N'Active'
SET
  @IsCustom_e700c48f = 0
SET
  @MetadataSource_e700c48f = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e700c48f,
  @IntegrationObjectID = @IntegrationObjectID_e700c48f,
  @Name = @Name_e700c48f,
  @DisplayName = @DisplayName_e700c48f,
  @Description = @Description_e700c48f,
  @Category = @Category_e700c48f,
  @Category_Clear = 1,
  @Type = @Type_e700c48f,
  @Length = @Length_e700c48f,
  @Precision = @Precision_e700c48f,
  @Precision_Clear = 1,
  @Scale = @Scale_e700c48f,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e700c48f,
  @DefaultValue = @DefaultValue_e700c48f,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e700c48f,
  @IsUniqueKey = @IsUniqueKey_e700c48f,
  @IsReadOnly = @IsReadOnly_e700c48f,
  @IsRequired = @IsRequired_e700c48f,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e700c48f,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e700c48f,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e700c48f,
  @Configuration = @Configuration_e700c48f,
  @Configuration_Clear = 1,
  @Status = @Status_e700c48f,
  @IsCustom = @IsCustom_e700c48f,
  @MetadataSource = @MetadataSource_e700c48f;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_ced45c35 UNIQUEIDENTIFIER,
@IntegrationObjectID_ced45c35 UNIQUEIDENTIFIER,
@Name_ced45c35 NVARCHAR(255),
@DisplayName_ced45c35 NVARCHAR(255),
@Description_ced45c35 NVARCHAR(MAX),
@Category_ced45c35 NVARCHAR(100),
@Type_ced45c35 NVARCHAR(100),
@Length_ced45c35 INT,
@Precision_ced45c35 INT,
@Scale_ced45c35 INT,
@AllowsNull_ced45c35 BIT,
@DefaultValue_ced45c35 NVARCHAR(255),
@IsPrimaryKey_ced45c35 BIT,
@IsUniqueKey_ced45c35 BIT,
@IsReadOnly_ced45c35 BIT,
@IsRequired_ced45c35 BIT,
@RelatedIntegrationObjectID_ced45c35 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_ced45c35 NVARCHAR(255),
@Sequence_ced45c35 INT,
@Configuration_ced45c35 NVARCHAR(MAX),
@Status_ced45c35 NVARCHAR(25),
@IsCustom_ced45c35 BIT,
@MetadataSource_ced45c35 NVARCHAR(20)
SET
  @ID_ced45c35 = '60969F40-58E0-47AB-BFFB-2CD204EDAE1B'
SET
  @IntegrationObjectID_ced45c35 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_ced45c35 = N'isLinked'
SET
  @DisplayName_ced45c35 = N'Is Linked'
SET
  @Description_ced45c35 = N'Whether the account is linked to another sheet or account.'
SET
  @Type_ced45c35 = N'boolean'
SET
  @AllowsNull_ced45c35 = 1
SET
  @IsPrimaryKey_ced45c35 = 0
SET
  @IsUniqueKey_ced45c35 = 0
SET
  @IsReadOnly_ced45c35 = 1
SET
  @IsRequired_ced45c35 = 0
SET
  @Sequence_ced45c35 = 16
SET
  @Status_ced45c35 = N'Active'
SET
  @IsCustom_ced45c35 = 0
SET
  @MetadataSource_ced45c35 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_ced45c35,
  @IntegrationObjectID = @IntegrationObjectID_ced45c35,
  @Name = @Name_ced45c35,
  @DisplayName = @DisplayName_ced45c35,
  @Description = @Description_ced45c35,
  @Category = @Category_ced45c35,
  @Category_Clear = 1,
  @Type = @Type_ced45c35,
  @Length = @Length_ced45c35,
  @Length_Clear = 1,
  @Precision = @Precision_ced45c35,
  @Precision_Clear = 1,
  @Scale = @Scale_ced45c35,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_ced45c35,
  @DefaultValue = @DefaultValue_ced45c35,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_ced45c35,
  @IsUniqueKey = @IsUniqueKey_ced45c35,
  @IsReadOnly = @IsReadOnly_ced45c35,
  @IsRequired = @IsRequired_ced45c35,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_ced45c35,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_ced45c35,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_ced45c35,
  @Configuration = @Configuration_ced45c35,
  @Configuration_Clear = 1,
  @Status = @Status_ced45c35,
  @IsCustom = @IsCustom_ced45c35,
  @MetadataSource = @MetadataSource_ced45c35;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c5fd21ed UNIQUEIDENTIFIER,
@IntegrationObjectID_c5fd21ed UNIQUEIDENTIFIER,
@Name_c5fd21ed NVARCHAR(255),
@DisplayName_c5fd21ed NVARCHAR(255),
@Description_c5fd21ed NVARCHAR(MAX),
@Category_c5fd21ed NVARCHAR(100),
@Type_c5fd21ed NVARCHAR(100),
@Length_c5fd21ed INT,
@Precision_c5fd21ed INT,
@Scale_c5fd21ed INT,
@AllowsNull_c5fd21ed BIT,
@DefaultValue_c5fd21ed NVARCHAR(255),
@IsPrimaryKey_c5fd21ed BIT,
@IsUniqueKey_c5fd21ed BIT,
@IsReadOnly_c5fd21ed BIT,
@IsRequired_c5fd21ed BIT,
@RelatedIntegrationObjectID_c5fd21ed UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c5fd21ed NVARCHAR(255),
@Sequence_c5fd21ed INT,
@Configuration_c5fd21ed NVARCHAR(MAX),
@Status_c5fd21ed NVARCHAR(25),
@IsCustom_c5fd21ed BIT,
@MetadataSource_c5fd21ed NVARCHAR(20)
SET
  @ID_c5fd21ed = '0439301F-D9CA-43E3-9135-494A885B2268'
SET
  @IntegrationObjectID_c5fd21ed = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_c5fd21ed = N'owningSheetId'
SET
  @DisplayName_c5fd21ed = N'Owning Sheet ID'
SET
  @Description_c5fd21ed = N'Internal ID of the sheet owning this account.'
SET
  @Type_c5fd21ed = N'nvarchar'
SET
  @Length_c5fd21ed = 64
SET
  @AllowsNull_c5fd21ed = 1
SET
  @IsPrimaryKey_c5fd21ed = 0
SET
  @IsUniqueKey_c5fd21ed = 0
SET
  @IsReadOnly_c5fd21ed = 1
SET
  @IsRequired_c5fd21ed = 0
SET
  @Sequence_c5fd21ed = 17
SET
  @Status_c5fd21ed = N'Active'
SET
  @IsCustom_c5fd21ed = 0
SET
  @MetadataSource_c5fd21ed = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c5fd21ed,
  @IntegrationObjectID = @IntegrationObjectID_c5fd21ed,
  @Name = @Name_c5fd21ed,
  @DisplayName = @DisplayName_c5fd21ed,
  @Description = @Description_c5fd21ed,
  @Category = @Category_c5fd21ed,
  @Category_Clear = 1,
  @Type = @Type_c5fd21ed,
  @Length = @Length_c5fd21ed,
  @Precision = @Precision_c5fd21ed,
  @Precision_Clear = 1,
  @Scale = @Scale_c5fd21ed,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c5fd21ed,
  @DefaultValue = @DefaultValue_c5fd21ed,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c5fd21ed,
  @IsUniqueKey = @IsUniqueKey_c5fd21ed,
  @IsReadOnly = @IsReadOnly_c5fd21ed,
  @IsRequired = @IsRequired_c5fd21ed,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c5fd21ed,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c5fd21ed,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c5fd21ed,
  @Configuration = @Configuration_c5fd21ed,
  @Configuration_Clear = 1,
  @Status = @Status_c5fd21ed,
  @IsCustom = @IsCustom_c5fd21ed,
  @MetadataSource = @MetadataSource_c5fd21ed;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_63529684 UNIQUEIDENTIFIER,
@IntegrationObjectID_63529684 UNIQUEIDENTIFIER,
@Name_63529684 NVARCHAR(255),
@DisplayName_63529684 NVARCHAR(255),
@Description_63529684 NVARCHAR(MAX),
@Category_63529684 NVARCHAR(100),
@Type_63529684 NVARCHAR(100),
@Length_63529684 INT,
@Precision_63529684 INT,
@Scale_63529684 INT,
@AllowsNull_63529684 BIT,
@DefaultValue_63529684 NVARCHAR(255),
@IsPrimaryKey_63529684 BIT,
@IsUniqueKey_63529684 BIT,
@IsReadOnly_63529684 BIT,
@IsRequired_63529684 BIT,
@RelatedIntegrationObjectID_63529684 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_63529684 NVARCHAR(255),
@Sequence_63529684 INT,
@Configuration_63529684 NVARCHAR(MAX),
@Status_63529684 NVARCHAR(25),
@IsCustom_63529684 BIT,
@MetadataSource_63529684 NVARCHAR(20)
SET
  @ID_63529684 = 'F3C8610E-DC50-48F1-86DA-EC8473A697E6'
SET
  @IntegrationObjectID_63529684 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_63529684 = N'isSystem'
SET
  @DisplayName_63529684 = N'Is System'
SET
  @Description_63529684 = N'Whether this is a system-managed account.'
SET
  @Type_63529684 = N'boolean'
SET
  @AllowsNull_63529684 = 1
SET
  @IsPrimaryKey_63529684 = 0
SET
  @IsUniqueKey_63529684 = 0
SET
  @IsReadOnly_63529684 = 1
SET
  @IsRequired_63529684 = 0
SET
  @Sequence_63529684 = 18
SET
  @Status_63529684 = N'Active'
SET
  @IsCustom_63529684 = 0
SET
  @MetadataSource_63529684 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_63529684,
  @IntegrationObjectID = @IntegrationObjectID_63529684,
  @Name = @Name_63529684,
  @DisplayName = @DisplayName_63529684,
  @Description = @Description_63529684,
  @Category = @Category_63529684,
  @Category_Clear = 1,
  @Type = @Type_63529684,
  @Length = @Length_63529684,
  @Length_Clear = 1,
  @Precision = @Precision_63529684,
  @Precision_Clear = 1,
  @Scale = @Scale_63529684,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_63529684,
  @DefaultValue = @DefaultValue_63529684,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_63529684,
  @IsUniqueKey = @IsUniqueKey_63529684,
  @IsReadOnly = @IsReadOnly_63529684,
  @IsRequired = @IsRequired_63529684,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_63529684,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_63529684,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_63529684,
  @Configuration = @Configuration_63529684,
  @Configuration_Clear = 1,
  @Status = @Status_63529684,
  @IsCustom = @IsCustom_63529684,
  @MetadataSource = @MetadataSource_63529684;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c67ed088 UNIQUEIDENTIFIER,
@IntegrationObjectID_c67ed088 UNIQUEIDENTIFIER,
@Name_c67ed088 NVARCHAR(255),
@DisplayName_c67ed088 NVARCHAR(255),
@Description_c67ed088 NVARCHAR(MAX),
@Category_c67ed088 NVARCHAR(100),
@Type_c67ed088 NVARCHAR(100),
@Length_c67ed088 INT,
@Precision_c67ed088 INT,
@Scale_c67ed088 INT,
@AllowsNull_c67ed088 BIT,
@DefaultValue_c67ed088 NVARCHAR(255),
@IsPrimaryKey_c67ed088 BIT,
@IsUniqueKey_c67ed088 BIT,
@IsReadOnly_c67ed088 BIT,
@IsRequired_c67ed088 BIT,
@RelatedIntegrationObjectID_c67ed088 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c67ed088 NVARCHAR(255),
@Sequence_c67ed088 INT,
@Configuration_c67ed088 NVARCHAR(MAX),
@Status_c67ed088 NVARCHAR(25),
@IsCustom_c67ed088 BIT,
@MetadataSource_c67ed088 NVARCHAR(20)
SET
  @ID_c67ed088 = 'C8776A46-68D7-4C89-AE61-EDD4EBDEACC6'
SET
  @IntegrationObjectID_c67ed088 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_c67ed088 = N'isIntercompany'
SET
  @DisplayName_c67ed088 = N'Is Intercompany'
SET
  @Description_c67ed088 = N'Whether intercompany eliminations apply.'
SET
  @Type_c67ed088 = N'boolean'
SET
  @AllowsNull_c67ed088 = 1
SET
  @IsPrimaryKey_c67ed088 = 0
SET
  @IsUniqueKey_c67ed088 = 0
SET
  @IsReadOnly_c67ed088 = 1
SET
  @IsRequired_c67ed088 = 0
SET
  @Sequence_c67ed088 = 19
SET
  @Status_c67ed088 = N'Active'
SET
  @IsCustom_c67ed088 = 0
SET
  @MetadataSource_c67ed088 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c67ed088,
  @IntegrationObjectID = @IntegrationObjectID_c67ed088,
  @Name = @Name_c67ed088,
  @DisplayName = @DisplayName_c67ed088,
  @Description = @Description_c67ed088,
  @Category = @Category_c67ed088,
  @Category_Clear = 1,
  @Type = @Type_c67ed088,
  @Length = @Length_c67ed088,
  @Length_Clear = 1,
  @Precision = @Precision_c67ed088,
  @Precision_Clear = 1,
  @Scale = @Scale_c67ed088,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c67ed088,
  @DefaultValue = @DefaultValue_c67ed088,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c67ed088,
  @IsUniqueKey = @IsUniqueKey_c67ed088,
  @IsReadOnly = @IsReadOnly_c67ed088,
  @IsRequired = @IsRequired_c67ed088,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c67ed088,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c67ed088,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c67ed088,
  @Configuration = @Configuration_c67ed088,
  @Configuration_Clear = 1,
  @Status = @Status_c67ed088,
  @IsCustom = @IsCustom_c67ed088,
  @MetadataSource = @MetadataSource_c67ed088;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_d864c6b2 UNIQUEIDENTIFIER,
@IntegrationObjectID_d864c6b2 UNIQUEIDENTIFIER,
@Name_d864c6b2 NVARCHAR(255),
@DisplayName_d864c6b2 NVARCHAR(255),
@Description_d864c6b2 NVARCHAR(MAX),
@Category_d864c6b2 NVARCHAR(100),
@Type_d864c6b2 NVARCHAR(100),
@Length_d864c6b2 INT,
@Precision_d864c6b2 INT,
@Scale_d864c6b2 INT,
@AllowsNull_d864c6b2 BIT,
@DefaultValue_d864c6b2 NVARCHAR(255),
@IsPrimaryKey_d864c6b2 BIT,
@IsUniqueKey_d864c6b2 BIT,
@IsReadOnly_d864c6b2 BIT,
@IsRequired_d864c6b2 BIT,
@RelatedIntegrationObjectID_d864c6b2 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_d864c6b2 NVARCHAR(255),
@Sequence_d864c6b2 INT,
@Configuration_d864c6b2 NVARCHAR(MAX),
@Status_d864c6b2 NVARCHAR(25),
@IsCustom_d864c6b2 BIT,
@MetadataSource_d864c6b2 NVARCHAR(20)
SET
  @ID_d864c6b2 = 'B49C73A6-A8D9-4B4F-A112-566FCFB0AD49'
SET
  @IntegrationObjectID_d864c6b2 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_d864c6b2 = N'dataEntryType'
SET
  @DisplayName_d864c6b2 = N'Data Entry Type'
SET
  @Description_d864c6b2 = N'Data entry mode for this account.'
SET
  @Type_d864c6b2 = N'nvarchar'
SET
  @Length_d864c6b2 = 64
SET
  @AllowsNull_d864c6b2 = 1
SET
  @IsPrimaryKey_d864c6b2 = 0
SET
  @IsUniqueKey_d864c6b2 = 0
SET
  @IsReadOnly_d864c6b2 = 1
SET
  @IsRequired_d864c6b2 = 0
SET
  @Sequence_d864c6b2 = 20
SET
  @Status_d864c6b2 = N'Active'
SET
  @IsCustom_d864c6b2 = 0
SET
  @MetadataSource_d864c6b2 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_d864c6b2,
  @IntegrationObjectID = @IntegrationObjectID_d864c6b2,
  @Name = @Name_d864c6b2,
  @DisplayName = @DisplayName_d864c6b2,
  @Description = @Description_d864c6b2,
  @Category = @Category_d864c6b2,
  @Category_Clear = 1,
  @Type = @Type_d864c6b2,
  @Length = @Length_d864c6b2,
  @Precision = @Precision_d864c6b2,
  @Precision_Clear = 1,
  @Scale = @Scale_d864c6b2,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_d864c6b2,
  @DefaultValue = @DefaultValue_d864c6b2,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_d864c6b2,
  @IsUniqueKey = @IsUniqueKey_d864c6b2,
  @IsReadOnly = @IsReadOnly_d864c6b2,
  @IsRequired = @IsRequired_d864c6b2,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_d864c6b2,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_d864c6b2,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_d864c6b2,
  @Configuration = @Configuration_d864c6b2,
  @Configuration_Clear = 1,
  @Status = @Status_d864c6b2,
  @IsCustom = @IsCustom_d864c6b2,
  @MetadataSource = @MetadataSource_d864c6b2;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5f7ccaa3 UNIQUEIDENTIFIER,
@IntegrationObjectID_5f7ccaa3 UNIQUEIDENTIFIER,
@Name_5f7ccaa3 NVARCHAR(255),
@DisplayName_5f7ccaa3 NVARCHAR(255),
@Description_5f7ccaa3 NVARCHAR(MAX),
@Category_5f7ccaa3 NVARCHAR(100),
@Type_5f7ccaa3 NVARCHAR(100),
@Length_5f7ccaa3 INT,
@Precision_5f7ccaa3 INT,
@Scale_5f7ccaa3 INT,
@AllowsNull_5f7ccaa3 BIT,
@DefaultValue_5f7ccaa3 NVARCHAR(255),
@IsPrimaryKey_5f7ccaa3 BIT,
@IsUniqueKey_5f7ccaa3 BIT,
@IsReadOnly_5f7ccaa3 BIT,
@IsRequired_5f7ccaa3 BIT,
@RelatedIntegrationObjectID_5f7ccaa3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5f7ccaa3 NVARCHAR(255),
@Sequence_5f7ccaa3 INT,
@Configuration_5f7ccaa3 NVARCHAR(MAX),
@Status_5f7ccaa3 NVARCHAR(25),
@IsCustom_5f7ccaa3 BIT,
@MetadataSource_5f7ccaa3 NVARCHAR(20)
SET
  @ID_5f7ccaa3 = '9C353E02-D382-4C43-98F5-74316F1263D8'
SET
  @IntegrationObjectID_5f7ccaa3 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_5f7ccaa3 = N'planBy'
SET
  @DisplayName_5f7ccaa3 = N'Plan By'
SET
  @Description_5f7ccaa3 = N'Granularity used for planning values.'
SET
  @Type_5f7ccaa3 = N'nvarchar'
SET
  @Length_5f7ccaa3 = 64
SET
  @AllowsNull_5f7ccaa3 = 1
SET
  @IsPrimaryKey_5f7ccaa3 = 0
SET
  @IsUniqueKey_5f7ccaa3 = 0
SET
  @IsReadOnly_5f7ccaa3 = 1
SET
  @IsRequired_5f7ccaa3 = 0
SET
  @Sequence_5f7ccaa3 = 21
SET
  @Status_5f7ccaa3 = N'Active'
SET
  @IsCustom_5f7ccaa3 = 0
SET
  @MetadataSource_5f7ccaa3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5f7ccaa3,
  @IntegrationObjectID = @IntegrationObjectID_5f7ccaa3,
  @Name = @Name_5f7ccaa3,
  @DisplayName = @DisplayName_5f7ccaa3,
  @Description = @Description_5f7ccaa3,
  @Category = @Category_5f7ccaa3,
  @Category_Clear = 1,
  @Type = @Type_5f7ccaa3,
  @Length = @Length_5f7ccaa3,
  @Precision = @Precision_5f7ccaa3,
  @Precision_Clear = 1,
  @Scale = @Scale_5f7ccaa3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5f7ccaa3,
  @DefaultValue = @DefaultValue_5f7ccaa3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5f7ccaa3,
  @IsUniqueKey = @IsUniqueKey_5f7ccaa3,
  @IsReadOnly = @IsReadOnly_5f7ccaa3,
  @IsRequired = @IsRequired_5f7ccaa3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5f7ccaa3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5f7ccaa3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5f7ccaa3,
  @Configuration = @Configuration_5f7ccaa3,
  @Configuration_Clear = 1,
  @Status = @Status_5f7ccaa3,
  @IsCustom = @IsCustom_5f7ccaa3,
  @MetadataSource = @MetadataSource_5f7ccaa3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_198f237c UNIQUEIDENTIFIER,
@IntegrationObjectID_198f237c UNIQUEIDENTIFIER,
@Name_198f237c NVARCHAR(255),
@DisplayName_198f237c NVARCHAR(255),
@Description_198f237c NVARCHAR(MAX),
@Category_198f237c NVARCHAR(100),
@Type_198f237c NVARCHAR(100),
@Length_198f237c INT,
@Precision_198f237c INT,
@Scale_198f237c INT,
@AllowsNull_198f237c BIT,
@DefaultValue_198f237c NVARCHAR(255),
@IsPrimaryKey_198f237c BIT,
@IsUniqueKey_198f237c BIT,
@IsReadOnly_198f237c BIT,
@IsRequired_198f237c BIT,
@RelatedIntegrationObjectID_198f237c UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_198f237c NVARCHAR(255),
@Sequence_198f237c INT,
@Configuration_198f237c NVARCHAR(MAX),
@Status_198f237c NVARCHAR(25),
@IsCustom_198f237c BIT,
@MetadataSource_198f237c NVARCHAR(20)
SET
  @ID_198f237c = '99247865-77C9-4EED-BD02-9F98A3DC27A4'
SET
  @IntegrationObjectID_198f237c = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_198f237c = N'actualsBy'
SET
  @DisplayName_198f237c = N'Actuals By'
SET
  @Description_198f237c = N'Granularity used for actuals values.'
SET
  @Type_198f237c = N'nvarchar'
SET
  @Length_198f237c = 64
SET
  @AllowsNull_198f237c = 1
SET
  @IsPrimaryKey_198f237c = 0
SET
  @IsUniqueKey_198f237c = 0
SET
  @IsReadOnly_198f237c = 1
SET
  @IsRequired_198f237c = 0
SET
  @Sequence_198f237c = 22
SET
  @Status_198f237c = N'Active'
SET
  @IsCustom_198f237c = 0
SET
  @MetadataSource_198f237c = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_198f237c,
  @IntegrationObjectID = @IntegrationObjectID_198f237c,
  @Name = @Name_198f237c,
  @DisplayName = @DisplayName_198f237c,
  @Description = @Description_198f237c,
  @Category = @Category_198f237c,
  @Category_Clear = 1,
  @Type = @Type_198f237c,
  @Length = @Length_198f237c,
  @Precision = @Precision_198f237c,
  @Precision_Clear = 1,
  @Scale = @Scale_198f237c,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_198f237c,
  @DefaultValue = @DefaultValue_198f237c,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_198f237c,
  @IsUniqueKey = @IsUniqueKey_198f237c,
  @IsReadOnly = @IsReadOnly_198f237c,
  @IsRequired = @IsRequired_198f237c,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_198f237c,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_198f237c,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_198f237c,
  @Configuration = @Configuration_198f237c,
  @Configuration_Clear = 1,
  @Status = @Status_198f237c,
  @IsCustom = @IsCustom_198f237c,
  @MetadataSource = @MetadataSource_198f237c;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_35a0e7c2 UNIQUEIDENTIFIER,
@IntegrationObjectID_35a0e7c2 UNIQUEIDENTIFIER,
@Name_35a0e7c2 NVARCHAR(255),
@DisplayName_35a0e7c2 NVARCHAR(255),
@Description_35a0e7c2 NVARCHAR(MAX),
@Category_35a0e7c2 NVARCHAR(100),
@Type_35a0e7c2 NVARCHAR(100),
@Length_35a0e7c2 INT,
@Precision_35a0e7c2 INT,
@Scale_35a0e7c2 INT,
@AllowsNull_35a0e7c2 BIT,
@DefaultValue_35a0e7c2 NVARCHAR(255),
@IsPrimaryKey_35a0e7c2 BIT,
@IsUniqueKey_35a0e7c2 BIT,
@IsReadOnly_35a0e7c2 BIT,
@IsRequired_35a0e7c2 BIT,
@RelatedIntegrationObjectID_35a0e7c2 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_35a0e7c2 NVARCHAR(255),
@Sequence_35a0e7c2 INT,
@Configuration_35a0e7c2 NVARCHAR(MAX),
@Status_35a0e7c2 NVARCHAR(25),
@IsCustom_35a0e7c2 BIT,
@MetadataSource_35a0e7c2 NVARCHAR(20)
SET
  @ID_35a0e7c2 = 'D9A933CA-E524-46BC-AB09-D6BF063654D3'
SET
  @IntegrationObjectID_35a0e7c2 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_35a0e7c2 = N'timeRollup'
SET
  @DisplayName_35a0e7c2 = N'Time Rollup'
SET
  @Description_35a0e7c2 = N'Time aggregation rule (for example, SUM or END).'
SET
  @Type_35a0e7c2 = N'nvarchar'
SET
  @Length_35a0e7c2 = 64
SET
  @AllowsNull_35a0e7c2 = 1
SET
  @IsPrimaryKey_35a0e7c2 = 0
SET
  @IsUniqueKey_35a0e7c2 = 0
SET
  @IsReadOnly_35a0e7c2 = 1
SET
  @IsRequired_35a0e7c2 = 0
SET
  @Sequence_35a0e7c2 = 23
SET
  @Status_35a0e7c2 = N'Active'
SET
  @IsCustom_35a0e7c2 = 0
SET
  @MetadataSource_35a0e7c2 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_35a0e7c2,
  @IntegrationObjectID = @IntegrationObjectID_35a0e7c2,
  @Name = @Name_35a0e7c2,
  @DisplayName = @DisplayName_35a0e7c2,
  @Description = @Description_35a0e7c2,
  @Category = @Category_35a0e7c2,
  @Category_Clear = 1,
  @Type = @Type_35a0e7c2,
  @Length = @Length_35a0e7c2,
  @Precision = @Precision_35a0e7c2,
  @Precision_Clear = 1,
  @Scale = @Scale_35a0e7c2,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_35a0e7c2,
  @DefaultValue = @DefaultValue_35a0e7c2,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_35a0e7c2,
  @IsUniqueKey = @IsUniqueKey_35a0e7c2,
  @IsReadOnly = @IsReadOnly_35a0e7c2,
  @IsRequired = @IsRequired_35a0e7c2,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_35a0e7c2,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_35a0e7c2,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_35a0e7c2,
  @Configuration = @Configuration_35a0e7c2,
  @Configuration_Clear = 1,
  @Status = @Status_35a0e7c2,
  @IsCustom = @IsCustom_35a0e7c2,
  @MetadataSource = @MetadataSource_35a0e7c2;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_3bc531e0 UNIQUEIDENTIFIER,
@IntegrationObjectID_3bc531e0 UNIQUEIDENTIFIER,
@Name_3bc531e0 NVARCHAR(255),
@DisplayName_3bc531e0 NVARCHAR(255),
@Description_3bc531e0 NVARCHAR(MAX),
@Category_3bc531e0 NVARCHAR(100),
@Type_3bc531e0 NVARCHAR(100),
@Length_3bc531e0 INT,
@Precision_3bc531e0 INT,
@Scale_3bc531e0 INT,
@AllowsNull_3bc531e0 BIT,
@DefaultValue_3bc531e0 NVARCHAR(255),
@IsPrimaryKey_3bc531e0 BIT,
@IsUniqueKey_3bc531e0 BIT,
@IsReadOnly_3bc531e0 BIT,
@IsRequired_3bc531e0 BIT,
@RelatedIntegrationObjectID_3bc531e0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_3bc531e0 NVARCHAR(255),
@Sequence_3bc531e0 INT,
@Configuration_3bc531e0 NVARCHAR(MAX),
@Status_3bc531e0 NVARCHAR(25),
@IsCustom_3bc531e0 BIT,
@MetadataSource_3bc531e0 NVARCHAR(20)
SET
  @ID_3bc531e0 = '58E10548-F90E-4127-8A5E-A20E6C2EEE38'
SET
  @IntegrationObjectID_3bc531e0 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_3bc531e0 = N'timeWeightAcctId'
SET
  @DisplayName_3bc531e0 = N'Time Weight Account ID'
SET
  @Description_3bc531e0 = N'Weighting account ID for weighted time rollups.'
SET
  @Type_3bc531e0 = N'nvarchar'
SET
  @Length_3bc531e0 = 64
SET
  @AllowsNull_3bc531e0 = 1
SET
  @IsPrimaryKey_3bc531e0 = 0
SET
  @IsUniqueKey_3bc531e0 = 0
SET
  @IsReadOnly_3bc531e0 = 1
SET
  @IsRequired_3bc531e0 = 0
SET
  @Sequence_3bc531e0 = 24
SET
  @Status_3bc531e0 = N'Active'
SET
  @IsCustom_3bc531e0 = 0
SET
  @MetadataSource_3bc531e0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_3bc531e0,
  @IntegrationObjectID = @IntegrationObjectID_3bc531e0,
  @Name = @Name_3bc531e0,
  @DisplayName = @DisplayName_3bc531e0,
  @Description = @Description_3bc531e0,
  @Category = @Category_3bc531e0,
  @Category_Clear = 1,
  @Type = @Type_3bc531e0,
  @Length = @Length_3bc531e0,
  @Precision = @Precision_3bc531e0,
  @Precision_Clear = 1,
  @Scale = @Scale_3bc531e0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_3bc531e0,
  @DefaultValue = @DefaultValue_3bc531e0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_3bc531e0,
  @IsUniqueKey = @IsUniqueKey_3bc531e0,
  @IsReadOnly = @IsReadOnly_3bc531e0,
  @IsRequired = @IsRequired_3bc531e0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_3bc531e0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_3bc531e0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_3bc531e0,
  @Configuration = @Configuration_3bc531e0,
  @Configuration_Clear = 1,
  @Status = @Status_3bc531e0,
  @IsCustom = @IsCustom_3bc531e0,
  @MetadataSource = @MetadataSource_3bc531e0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_04a3a014 UNIQUEIDENTIFIER,
@IntegrationObjectID_04a3a014 UNIQUEIDENTIFIER,
@Name_04a3a014 NVARCHAR(255),
@DisplayName_04a3a014 NVARCHAR(255),
@Description_04a3a014 NVARCHAR(MAX),
@Category_04a3a014 NVARCHAR(100),
@Type_04a3a014 NVARCHAR(100),
@Length_04a3a014 INT,
@Precision_04a3a014 INT,
@Scale_04a3a014 INT,
@AllowsNull_04a3a014 BIT,
@DefaultValue_04a3a014 NVARCHAR(255),
@IsPrimaryKey_04a3a014 BIT,
@IsUniqueKey_04a3a014 BIT,
@IsReadOnly_04a3a014 BIT,
@IsRequired_04a3a014 BIT,
@RelatedIntegrationObjectID_04a3a014 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_04a3a014 NVARCHAR(255),
@Sequence_04a3a014 INT,
@Configuration_04a3a014 NVARCHAR(MAX),
@Status_04a3a014 NVARCHAR(25),
@IsCustom_04a3a014 BIT,
@MetadataSource_04a3a014 NVARCHAR(20)
SET
  @ID_04a3a014 = '1D3D9D8E-51C4-4A38-BB55-9B75E42D9575'
SET
  @IntegrationObjectID_04a3a014 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_04a3a014 = N'levelDimRollup'
SET
  @DisplayName_04a3a014 = N'Level/Dim Rollup'
SET
  @Description_04a3a014 = N'Level and dimension aggregation rule.'
SET
  @Type_04a3a014 = N'nvarchar'
SET
  @Length_04a3a014 = 64
SET
  @AllowsNull_04a3a014 = 1
SET
  @IsPrimaryKey_04a3a014 = 0
SET
  @IsUniqueKey_04a3a014 = 0
SET
  @IsReadOnly_04a3a014 = 1
SET
  @IsRequired_04a3a014 = 0
SET
  @Sequence_04a3a014 = 25
SET
  @Status_04a3a014 = N'Active'
SET
  @IsCustom_04a3a014 = 0
SET
  @MetadataSource_04a3a014 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_04a3a014,
  @IntegrationObjectID = @IntegrationObjectID_04a3a014,
  @Name = @Name_04a3a014,
  @DisplayName = @DisplayName_04a3a014,
  @Description = @Description_04a3a014,
  @Category = @Category_04a3a014,
  @Category_Clear = 1,
  @Type = @Type_04a3a014,
  @Length = @Length_04a3a014,
  @Precision = @Precision_04a3a014,
  @Precision_Clear = 1,
  @Scale = @Scale_04a3a014,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_04a3a014,
  @DefaultValue = @DefaultValue_04a3a014,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_04a3a014,
  @IsUniqueKey = @IsUniqueKey_04a3a014,
  @IsReadOnly = @IsReadOnly_04a3a014,
  @IsRequired = @IsRequired_04a3a014,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_04a3a014,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_04a3a014,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_04a3a014,
  @Configuration = @Configuration_04a3a014,
  @Configuration_Clear = 1,
  @Status = @Status_04a3a014,
  @IsCustom = @IsCustom_04a3a014,
  @MetadataSource = @MetadataSource_04a3a014;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_179625c8 UNIQUEIDENTIFIER,
@IntegrationObjectID_179625c8 UNIQUEIDENTIFIER,
@Name_179625c8 NVARCHAR(255),
@DisplayName_179625c8 NVARCHAR(255),
@Description_179625c8 NVARCHAR(MAX),
@Category_179625c8 NVARCHAR(100),
@Type_179625c8 NVARCHAR(100),
@Length_179625c8 INT,
@Precision_179625c8 INT,
@Scale_179625c8 INT,
@AllowsNull_179625c8 BIT,
@DefaultValue_179625c8 NVARCHAR(255),
@IsPrimaryKey_179625c8 BIT,
@IsUniqueKey_179625c8 BIT,
@IsReadOnly_179625c8 BIT,
@IsRequired_179625c8 BIT,
@RelatedIntegrationObjectID_179625c8 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_179625c8 NVARCHAR(255),
@Sequence_179625c8 INT,
@Configuration_179625c8 NVARCHAR(MAX),
@Status_179625c8 NVARCHAR(25),
@IsCustom_179625c8 BIT,
@MetadataSource_179625c8 NVARCHAR(20)
SET
  @ID_179625c8 = '29470A22-CD28-4ECD-AFAE-1A9D053E4089'
SET
  @IntegrationObjectID_179625c8 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_179625c8 = N'levelDimWeightAcctId'
SET
  @DisplayName_179625c8 = N'Level/Dim Weight Account ID'
SET
  @Description_179625c8 = N'Weighting account ID for level/dimension rollups.'
SET
  @Type_179625c8 = N'nvarchar'
SET
  @Length_179625c8 = 64
SET
  @AllowsNull_179625c8 = 1
SET
  @IsPrimaryKey_179625c8 = 0
SET
  @IsUniqueKey_179625c8 = 0
SET
  @IsReadOnly_179625c8 = 1
SET
  @IsRequired_179625c8 = 0
SET
  @Sequence_179625c8 = 26
SET
  @Status_179625c8 = N'Active'
SET
  @IsCustom_179625c8 = 0
SET
  @MetadataSource_179625c8 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_179625c8,
  @IntegrationObjectID = @IntegrationObjectID_179625c8,
  @Name = @Name_179625c8,
  @DisplayName = @DisplayName_179625c8,
  @Description = @Description_179625c8,
  @Category = @Category_179625c8,
  @Category_Clear = 1,
  @Type = @Type_179625c8,
  @Length = @Length_179625c8,
  @Precision = @Precision_179625c8,
  @Precision_Clear = 1,
  @Scale = @Scale_179625c8,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_179625c8,
  @DefaultValue = @DefaultValue_179625c8,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_179625c8,
  @IsUniqueKey = @IsUniqueKey_179625c8,
  @IsReadOnly = @IsReadOnly_179625c8,
  @IsRequired = @IsRequired_179625c8,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_179625c8,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_179625c8,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_179625c8,
  @Configuration = @Configuration_179625c8,
  @Configuration_Clear = 1,
  @Status = @Status_179625c8,
  @IsCustom = @IsCustom_179625c8,
  @MetadataSource = @MetadataSource_179625c8;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_edc570c0 UNIQUEIDENTIFIER,
@IntegrationObjectID_edc570c0 UNIQUEIDENTIFIER,
@Name_edc570c0 NVARCHAR(255),
@DisplayName_edc570c0 NVARCHAR(255),
@Description_edc570c0 NVARCHAR(MAX),
@Category_edc570c0 NVARCHAR(100),
@Type_edc570c0 NVARCHAR(100),
@Length_edc570c0 INT,
@Precision_edc570c0 INT,
@Scale_edc570c0 INT,
@AllowsNull_edc570c0 BIT,
@DefaultValue_edc570c0 NVARCHAR(255),
@IsPrimaryKey_edc570c0 BIT,
@IsUniqueKey_edc570c0 BIT,
@IsReadOnly_edc570c0 BIT,
@IsRequired_edc570c0 BIT,
@RelatedIntegrationObjectID_edc570c0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_edc570c0 NVARCHAR(255),
@Sequence_edc570c0 INT,
@Configuration_edc570c0 NVARCHAR(MAX),
@Status_edc570c0 NVARCHAR(25),
@IsCustom_edc570c0 BIT,
@MetadataSource_edc570c0 NVARCHAR(20)
SET
  @ID_edc570c0 = 'B0470CDD-BA34-4990-B559-37EAA19F7CC0'
SET
  @IntegrationObjectID_edc570c0 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_edc570c0 = N'rollupText'
SET
  @DisplayName_edc570c0 = N'Rollup Text'
SET
  @Description_edc570c0 = N'Custom rollup formula or label text.'
SET
  @Type_edc570c0 = N'nvarchar'
SET
  @Length_edc570c0 = 1024
SET
  @AllowsNull_edc570c0 = 1
SET
  @IsPrimaryKey_edc570c0 = 0
SET
  @IsUniqueKey_edc570c0 = 0
SET
  @IsReadOnly_edc570c0 = 1
SET
  @IsRequired_edc570c0 = 0
SET
  @Sequence_edc570c0 = 27
SET
  @Status_edc570c0 = N'Active'
SET
  @IsCustom_edc570c0 = 0
SET
  @MetadataSource_edc570c0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_edc570c0,
  @IntegrationObjectID = @IntegrationObjectID_edc570c0,
  @Name = @Name_edc570c0,
  @DisplayName = @DisplayName_edc570c0,
  @Description = @Description_edc570c0,
  @Category = @Category_edc570c0,
  @Category_Clear = 1,
  @Type = @Type_edc570c0,
  @Length = @Length_edc570c0,
  @Precision = @Precision_edc570c0,
  @Precision_Clear = 1,
  @Scale = @Scale_edc570c0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_edc570c0,
  @DefaultValue = @DefaultValue_edc570c0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_edc570c0,
  @IsUniqueKey = @IsUniqueKey_edc570c0,
  @IsReadOnly = @IsReadOnly_edc570c0,
  @IsRequired = @IsRequired_edc570c0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_edc570c0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_edc570c0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_edc570c0,
  @Configuration = @Configuration_edc570c0,
  @Configuration_Clear = 1,
  @Status = @Status_edc570c0,
  @IsCustom = @IsCustom_edc570c0,
  @MetadataSource = @MetadataSource_edc570c0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_2c4bce85 UNIQUEIDENTIFIER,
@IntegrationObjectID_2c4bce85 UNIQUEIDENTIFIER,
@Name_2c4bce85 NVARCHAR(255),
@DisplayName_2c4bce85 NVARCHAR(255),
@Description_2c4bce85 NVARCHAR(MAX),
@Category_2c4bce85 NVARCHAR(100),
@Type_2c4bce85 NVARCHAR(100),
@Length_2c4bce85 INT,
@Precision_2c4bce85 INT,
@Scale_2c4bce85 INT,
@AllowsNull_2c4bce85 BIT,
@DefaultValue_2c4bce85 NVARCHAR(255),
@IsPrimaryKey_2c4bce85 BIT,
@IsUniqueKey_2c4bce85 BIT,
@IsReadOnly_2c4bce85 BIT,
@IsRequired_2c4bce85 BIT,
@RelatedIntegrationObjectID_2c4bce85 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_2c4bce85 NVARCHAR(255),
@Sequence_2c4bce85 INT,
@Configuration_2c4bce85 NVARCHAR(MAX),
@Status_2c4bce85 NVARCHAR(25),
@IsCustom_2c4bce85 BIT,
@MetadataSource_2c4bce85 NVARCHAR(20)
SET
  @ID_2c4bce85 = '002649E3-F6DA-4CF0-B208-6C3409F8ED41'
SET
  @IntegrationObjectID_2c4bce85 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_2c4bce85 = N'startExpanded'
SET
  @DisplayName_2c4bce85 = N'Start Expanded'
SET
  @Description_2c4bce85 = N'Whether child accounts start expanded in sheets.'
SET
  @Type_2c4bce85 = N'boolean'
SET
  @AllowsNull_2c4bce85 = 1
SET
  @IsPrimaryKey_2c4bce85 = 0
SET
  @IsUniqueKey_2c4bce85 = 0
SET
  @IsReadOnly_2c4bce85 = 1
SET
  @IsRequired_2c4bce85 = 0
SET
  @Sequence_2c4bce85 = 28
SET
  @Status_2c4bce85 = N'Active'
SET
  @IsCustom_2c4bce85 = 0
SET
  @MetadataSource_2c4bce85 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_2c4bce85,
  @IntegrationObjectID = @IntegrationObjectID_2c4bce85,
  @Name = @Name_2c4bce85,
  @DisplayName = @DisplayName_2c4bce85,
  @Description = @Description_2c4bce85,
  @Category = @Category_2c4bce85,
  @Category_Clear = 1,
  @Type = @Type_2c4bce85,
  @Length = @Length_2c4bce85,
  @Length_Clear = 1,
  @Precision = @Precision_2c4bce85,
  @Precision_Clear = 1,
  @Scale = @Scale_2c4bce85,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_2c4bce85,
  @DefaultValue = @DefaultValue_2c4bce85,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_2c4bce85,
  @IsUniqueKey = @IsUniqueKey_2c4bce85,
  @IsReadOnly = @IsReadOnly_2c4bce85,
  @IsRequired = @IsRequired_2c4bce85,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_2c4bce85,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_2c4bce85,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_2c4bce85,
  @Configuration = @Configuration_2c4bce85,
  @Configuration_Clear = 1,
  @Status = @Status_2c4bce85,
  @IsCustom = @IsCustom_2c4bce85,
  @MetadataSource = @MetadataSource_2c4bce85;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e52a20d9 UNIQUEIDENTIFIER,
@IntegrationObjectID_e52a20d9 UNIQUEIDENTIFIER,
@Name_e52a20d9 NVARCHAR(255),
@DisplayName_e52a20d9 NVARCHAR(255),
@Description_e52a20d9 NVARCHAR(MAX),
@Category_e52a20d9 NVARCHAR(100),
@Type_e52a20d9 NVARCHAR(100),
@Length_e52a20d9 INT,
@Precision_e52a20d9 INT,
@Scale_e52a20d9 INT,
@AllowsNull_e52a20d9 BIT,
@DefaultValue_e52a20d9 NVARCHAR(255),
@IsPrimaryKey_e52a20d9 BIT,
@IsUniqueKey_e52a20d9 BIT,
@IsReadOnly_e52a20d9 BIT,
@IsRequired_e52a20d9 BIT,
@RelatedIntegrationObjectID_e52a20d9 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e52a20d9 NVARCHAR(255),
@Sequence_e52a20d9 INT,
@Configuration_e52a20d9 NVARCHAR(MAX),
@Status_e52a20d9 NVARCHAR(25),
@IsCustom_e52a20d9 BIT,
@MetadataSource_e52a20d9 NVARCHAR(20)
SET
  @ID_e52a20d9 = 'CA21F95F-A314-4CA5-8330-544AF911F61C'
SET
  @IntegrationObjectID_e52a20d9 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_e52a20d9 = N'hasSalaryDetail'
SET
  @DisplayName_e52a20d9 = N'Has Salary Detail'
SET
  @Description_e52a20d9 = N'Whether personnel salary detail applies.'
SET
  @Type_e52a20d9 = N'boolean'
SET
  @AllowsNull_e52a20d9 = 1
SET
  @IsPrimaryKey_e52a20d9 = 0
SET
  @IsUniqueKey_e52a20d9 = 0
SET
  @IsReadOnly_e52a20d9 = 1
SET
  @IsRequired_e52a20d9 = 0
SET
  @Sequence_e52a20d9 = 29
SET
  @Status_e52a20d9 = N'Active'
SET
  @IsCustom_e52a20d9 = 0
SET
  @MetadataSource_e52a20d9 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e52a20d9,
  @IntegrationObjectID = @IntegrationObjectID_e52a20d9,
  @Name = @Name_e52a20d9,
  @DisplayName = @DisplayName_e52a20d9,
  @Description = @Description_e52a20d9,
  @Category = @Category_e52a20d9,
  @Category_Clear = 1,
  @Type = @Type_e52a20d9,
  @Length = @Length_e52a20d9,
  @Length_Clear = 1,
  @Precision = @Precision_e52a20d9,
  @Precision_Clear = 1,
  @Scale = @Scale_e52a20d9,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e52a20d9,
  @DefaultValue = @DefaultValue_e52a20d9,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e52a20d9,
  @IsUniqueKey = @IsUniqueKey_e52a20d9,
  @IsReadOnly = @IsReadOnly_e52a20d9,
  @IsRequired = @IsRequired_e52a20d9,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e52a20d9,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e52a20d9,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e52a20d9,
  @Configuration = @Configuration_e52a20d9,
  @Configuration_Clear = 1,
  @Status = @Status_e52a20d9,
  @IsCustom = @IsCustom_e52a20d9,
  @MetadataSource = @MetadataSource_e52a20d9;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_2b0a47e2 UNIQUEIDENTIFIER,
@IntegrationObjectID_2b0a47e2 UNIQUEIDENTIFIER,
@Name_2b0a47e2 NVARCHAR(255),
@DisplayName_2b0a47e2 NVARCHAR(255),
@Description_2b0a47e2 NVARCHAR(MAX),
@Category_2b0a47e2 NVARCHAR(100),
@Type_2b0a47e2 NVARCHAR(100),
@Length_2b0a47e2 INT,
@Precision_2b0a47e2 INT,
@Scale_2b0a47e2 INT,
@AllowsNull_2b0a47e2 BIT,
@DefaultValue_2b0a47e2 NVARCHAR(255),
@IsPrimaryKey_2b0a47e2 BIT,
@IsUniqueKey_2b0a47e2 BIT,
@IsReadOnly_2b0a47e2 BIT,
@IsRequired_2b0a47e2 BIT,
@RelatedIntegrationObjectID_2b0a47e2 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_2b0a47e2 NVARCHAR(255),
@Sequence_2b0a47e2 INT,
@Configuration_2b0a47e2 NVARCHAR(MAX),
@Status_2b0a47e2 NVARCHAR(25),
@IsCustom_2b0a47e2 BIT,
@MetadataSource_2b0a47e2 NVARCHAR(20)
SET
  @ID_2b0a47e2 = 'BCB7DAB2-A3FE-4C18-B00D-08B0F0390C50'
SET
  @IntegrationObjectID_2b0a47e2 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_2b0a47e2 = N'dataPrivacy'
SET
  @DisplayName_2b0a47e2 = N'Data Privacy'
SET
  @Description_2b0a47e2 = N'Data privacy classification.'
SET
  @Type_2b0a47e2 = N'nvarchar'
SET
  @Length_2b0a47e2 = 64
SET
  @AllowsNull_2b0a47e2 = 1
SET
  @IsPrimaryKey_2b0a47e2 = 0
SET
  @IsUniqueKey_2b0a47e2 = 0
SET
  @IsReadOnly_2b0a47e2 = 1
SET
  @IsRequired_2b0a47e2 = 0
SET
  @Sequence_2b0a47e2 = 30
SET
  @Status_2b0a47e2 = N'Active'
SET
  @IsCustom_2b0a47e2 = 0
SET
  @MetadataSource_2b0a47e2 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_2b0a47e2,
  @IntegrationObjectID = @IntegrationObjectID_2b0a47e2,
  @Name = @Name_2b0a47e2,
  @DisplayName = @DisplayName_2b0a47e2,
  @Description = @Description_2b0a47e2,
  @Category = @Category_2b0a47e2,
  @Category_Clear = 1,
  @Type = @Type_2b0a47e2,
  @Length = @Length_2b0a47e2,
  @Precision = @Precision_2b0a47e2,
  @Precision_Clear = 1,
  @Scale = @Scale_2b0a47e2,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_2b0a47e2,
  @DefaultValue = @DefaultValue_2b0a47e2,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_2b0a47e2,
  @IsUniqueKey = @IsUniqueKey_2b0a47e2,
  @IsReadOnly = @IsReadOnly_2b0a47e2,
  @IsRequired = @IsRequired_2b0a47e2,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_2b0a47e2,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_2b0a47e2,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_2b0a47e2,
  @Configuration = @Configuration_2b0a47e2,
  @Configuration_Clear = 1,
  @Status = @Status_2b0a47e2,
  @IsCustom = @IsCustom_2b0a47e2,
  @MetadataSource = @MetadataSource_2b0a47e2;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_7ca0a791 UNIQUEIDENTIFIER,
@IntegrationObjectID_7ca0a791 UNIQUEIDENTIFIER,
@Name_7ca0a791 NVARCHAR(255),
@DisplayName_7ca0a791 NVARCHAR(255),
@Description_7ca0a791 NVARCHAR(MAX),
@Category_7ca0a791 NVARCHAR(100),
@Type_7ca0a791 NVARCHAR(100),
@Length_7ca0a791 INT,
@Precision_7ca0a791 INT,
@Scale_7ca0a791 INT,
@AllowsNull_7ca0a791 BIT,
@DefaultValue_7ca0a791 NVARCHAR(255),
@IsPrimaryKey_7ca0a791 BIT,
@IsUniqueKey_7ca0a791 BIT,
@IsReadOnly_7ca0a791 BIT,
@IsRequired_7ca0a791 BIT,
@RelatedIntegrationObjectID_7ca0a791 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_7ca0a791 NVARCHAR(255),
@Sequence_7ca0a791 INT,
@Configuration_7ca0a791 NVARCHAR(MAX),
@Status_7ca0a791 NVARCHAR(25),
@IsCustom_7ca0a791 BIT,
@MetadataSource_7ca0a791 NVARCHAR(20)
SET
  @ID_7ca0a791 = '20AB79C7-E79F-492C-AD53-6339DE967F99'
SET
  @IntegrationObjectID_7ca0a791 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_7ca0a791 = N'isBreakbackEligible'
SET
  @DisplayName_7ca0a791 = N'Is Breakback Eligible'
SET
  @Description_7ca0a791 = N'Whether breakback spreading is enabled.'
SET
  @Type_7ca0a791 = N'boolean'
SET
  @AllowsNull_7ca0a791 = 1
SET
  @IsPrimaryKey_7ca0a791 = 0
SET
  @IsUniqueKey_7ca0a791 = 0
SET
  @IsReadOnly_7ca0a791 = 1
SET
  @IsRequired_7ca0a791 = 0
SET
  @Sequence_7ca0a791 = 31
SET
  @Status_7ca0a791 = N'Active'
SET
  @IsCustom_7ca0a791 = 0
SET
  @MetadataSource_7ca0a791 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_7ca0a791,
  @IntegrationObjectID = @IntegrationObjectID_7ca0a791,
  @Name = @Name_7ca0a791,
  @DisplayName = @DisplayName_7ca0a791,
  @Description = @Description_7ca0a791,
  @Category = @Category_7ca0a791,
  @Category_Clear = 1,
  @Type = @Type_7ca0a791,
  @Length = @Length_7ca0a791,
  @Length_Clear = 1,
  @Precision = @Precision_7ca0a791,
  @Precision_Clear = 1,
  @Scale = @Scale_7ca0a791,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_7ca0a791,
  @DefaultValue = @DefaultValue_7ca0a791,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_7ca0a791,
  @IsUniqueKey = @IsUniqueKey_7ca0a791,
  @IsReadOnly = @IsReadOnly_7ca0a791,
  @IsRequired = @IsRequired_7ca0a791,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_7ca0a791,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_7ca0a791,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_7ca0a791,
  @Configuration = @Configuration_7ca0a791,
  @Configuration_Clear = 1,
  @Status = @Status_7ca0a791,
  @IsCustom = @IsCustom_7ca0a791,
  @MetadataSource = @MetadataSource_7ca0a791;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_4df41bcb UNIQUEIDENTIFIER,
@IntegrationObjectID_4df41bcb UNIQUEIDENTIFIER,
@Name_4df41bcb NVARCHAR(255),
@DisplayName_4df41bcb NVARCHAR(255),
@Description_4df41bcb NVARCHAR(MAX),
@Category_4df41bcb NVARCHAR(100),
@Type_4df41bcb NVARCHAR(100),
@Length_4df41bcb INT,
@Precision_4df41bcb INT,
@Scale_4df41bcb INT,
@AllowsNull_4df41bcb BIT,
@DefaultValue_4df41bcb NVARCHAR(255),
@IsPrimaryKey_4df41bcb BIT,
@IsUniqueKey_4df41bcb BIT,
@IsReadOnly_4df41bcb BIT,
@IsRequired_4df41bcb BIT,
@RelatedIntegrationObjectID_4df41bcb UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_4df41bcb NVARCHAR(255),
@Sequence_4df41bcb INT,
@Configuration_4df41bcb NVARCHAR(MAX),
@Status_4df41bcb NVARCHAR(25),
@IsCustom_4df41bcb BIT,
@MetadataSource_4df41bcb NVARCHAR(20)
SET
  @ID_4df41bcb = '084A40DC-68D6-45B6-9834-D2403D250F95'
SET
  @IntegrationObjectID_4df41bcb = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_4df41bcb = N'enableActuals'
SET
  @DisplayName_4df41bcb = N'Enable Actuals'
SET
  @Description_4df41bcb = N'Whether actuals entry is enabled on this account.'
SET
  @Type_4df41bcb = N'boolean'
SET
  @AllowsNull_4df41bcb = 1
SET
  @IsPrimaryKey_4df41bcb = 0
SET
  @IsUniqueKey_4df41bcb = 0
SET
  @IsReadOnly_4df41bcb = 1
SET
  @IsRequired_4df41bcb = 0
SET
  @Sequence_4df41bcb = 32
SET
  @Status_4df41bcb = N'Active'
SET
  @IsCustom_4df41bcb = 0
SET
  @MetadataSource_4df41bcb = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_4df41bcb,
  @IntegrationObjectID = @IntegrationObjectID_4df41bcb,
  @Name = @Name_4df41bcb,
  @DisplayName = @DisplayName_4df41bcb,
  @Description = @Description_4df41bcb,
  @Category = @Category_4df41bcb,
  @Category_Clear = 1,
  @Type = @Type_4df41bcb,
  @Length = @Length_4df41bcb,
  @Length_Clear = 1,
  @Precision = @Precision_4df41bcb,
  @Precision_Clear = 1,
  @Scale = @Scale_4df41bcb,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_4df41bcb,
  @DefaultValue = @DefaultValue_4df41bcb,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_4df41bcb,
  @IsUniqueKey = @IsUniqueKey_4df41bcb,
  @IsReadOnly = @IsReadOnly_4df41bcb,
  @IsRequired = @IsRequired_4df41bcb,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_4df41bcb,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_4df41bcb,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_4df41bcb,
  @Configuration = @Configuration_4df41bcb,
  @Configuration_Clear = 1,
  @Status = @Status_4df41bcb,
  @IsCustom = @IsCustom_4df41bcb,
  @MetadataSource = @MetadataSource_4df41bcb;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c1e1263e UNIQUEIDENTIFIER,
@IntegrationObjectID_c1e1263e UNIQUEIDENTIFIER,
@Name_c1e1263e NVARCHAR(255),
@DisplayName_c1e1263e NVARCHAR(255),
@Description_c1e1263e NVARCHAR(MAX),
@Category_c1e1263e NVARCHAR(100),
@Type_c1e1263e NVARCHAR(100),
@Length_c1e1263e INT,
@Precision_c1e1263e INT,
@Scale_c1e1263e INT,
@AllowsNull_c1e1263e BIT,
@DefaultValue_c1e1263e NVARCHAR(255),
@IsPrimaryKey_c1e1263e BIT,
@IsUniqueKey_c1e1263e BIT,
@IsReadOnly_c1e1263e BIT,
@IsRequired_c1e1263e BIT,
@RelatedIntegrationObjectID_c1e1263e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c1e1263e NVARCHAR(255),
@Sequence_c1e1263e INT,
@Configuration_c1e1263e NVARCHAR(MAX),
@Status_c1e1263e NVARCHAR(25),
@IsCustom_c1e1263e BIT,
@MetadataSource_c1e1263e NVARCHAR(20)
SET
  @ID_c1e1263e = '743020CD-9005-47B2-86BE-F59C345BECC4'
SET
  @IntegrationObjectID_c1e1263e = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_c1e1263e = N'isGroup'
SET
  @DisplayName_c1e1263e = N'Is Group'
SET
  @Description_c1e1263e = N'Whether this account is a grouping node.'
SET
  @Type_c1e1263e = N'boolean'
SET
  @AllowsNull_c1e1263e = 1
SET
  @IsPrimaryKey_c1e1263e = 0
SET
  @IsUniqueKey_c1e1263e = 0
SET
  @IsReadOnly_c1e1263e = 1
SET
  @IsRequired_c1e1263e = 0
SET
  @Sequence_c1e1263e = 33
SET
  @Status_c1e1263e = N'Active'
SET
  @IsCustom_c1e1263e = 0
SET
  @MetadataSource_c1e1263e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c1e1263e,
  @IntegrationObjectID = @IntegrationObjectID_c1e1263e,
  @Name = @Name_c1e1263e,
  @DisplayName = @DisplayName_c1e1263e,
  @Description = @Description_c1e1263e,
  @Category = @Category_c1e1263e,
  @Category_Clear = 1,
  @Type = @Type_c1e1263e,
  @Length = @Length_c1e1263e,
  @Length_Clear = 1,
  @Precision = @Precision_c1e1263e,
  @Precision_Clear = 1,
  @Scale = @Scale_c1e1263e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c1e1263e,
  @DefaultValue = @DefaultValue_c1e1263e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c1e1263e,
  @IsUniqueKey = @IsUniqueKey_c1e1263e,
  @IsReadOnly = @IsReadOnly_c1e1263e,
  @IsRequired = @IsRequired_c1e1263e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c1e1263e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c1e1263e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c1e1263e,
  @Configuration = @Configuration_c1e1263e,
  @Configuration_Clear = 1,
  @Status = @Status_c1e1263e,
  @IsCustom = @IsCustom_c1e1263e,
  @MetadataSource = @MetadataSource_c1e1263e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_26408d71 UNIQUEIDENTIFIER,
@IntegrationObjectID_26408d71 UNIQUEIDENTIFIER,
@Name_26408d71 NVARCHAR(255),
@DisplayName_26408d71 NVARCHAR(255),
@Description_26408d71 NVARCHAR(MAX),
@Category_26408d71 NVARCHAR(100),
@Type_26408d71 NVARCHAR(100),
@Length_26408d71 INT,
@Precision_26408d71 INT,
@Scale_26408d71 INT,
@AllowsNull_26408d71 BIT,
@DefaultValue_26408d71 NVARCHAR(255),
@IsPrimaryKey_26408d71 BIT,
@IsUniqueKey_26408d71 BIT,
@IsReadOnly_26408d71 BIT,
@IsRequired_26408d71 BIT,
@RelatedIntegrationObjectID_26408d71 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_26408d71 NVARCHAR(255),
@Sequence_26408d71 INT,
@Configuration_26408d71 NVARCHAR(MAX),
@Status_26408d71 NVARCHAR(25),
@IsCustom_26408d71 BIT,
@MetadataSource_26408d71 NVARCHAR(20)
SET
  @ID_26408d71 = '7CEDB132-8051-4DA4-82F7-5377EE637BED'
SET
  @IntegrationObjectID_26408d71 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_26408d71 = N'hasFormula'
SET
  @DisplayName_26408d71 = N'Has Formula'
SET
  @Description_26408d71 = N'Whether the account is calculated by a formula.'
SET
  @Type_26408d71 = N'boolean'
SET
  @AllowsNull_26408d71 = 1
SET
  @IsPrimaryKey_26408d71 = 0
SET
  @IsUniqueKey_26408d71 = 0
SET
  @IsReadOnly_26408d71 = 1
SET
  @IsRequired_26408d71 = 0
SET
  @Sequence_26408d71 = 34
SET
  @Status_26408d71 = N'Active'
SET
  @IsCustom_26408d71 = 0
SET
  @MetadataSource_26408d71 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_26408d71,
  @IntegrationObjectID = @IntegrationObjectID_26408d71,
  @Name = @Name_26408d71,
  @DisplayName = @DisplayName_26408d71,
  @Description = @Description_26408d71,
  @Category = @Category_26408d71,
  @Category_Clear = 1,
  @Type = @Type_26408d71,
  @Length = @Length_26408d71,
  @Length_Clear = 1,
  @Precision = @Precision_26408d71,
  @Precision_Clear = 1,
  @Scale = @Scale_26408d71,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_26408d71,
  @DefaultValue = @DefaultValue_26408d71,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_26408d71,
  @IsUniqueKey = @IsUniqueKey_26408d71,
  @IsReadOnly = @IsReadOnly_26408d71,
  @IsRequired = @IsRequired_26408d71,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_26408d71,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_26408d71,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_26408d71,
  @Configuration = @Configuration_26408d71,
  @Configuration_Clear = 1,
  @Status = @Status_26408d71,
  @IsCustom = @IsCustom_26408d71,
  @MetadataSource = @MetadataSource_26408d71;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_95c72ed0 UNIQUEIDENTIFIER,
@IntegrationObjectID_95c72ed0 UNIQUEIDENTIFIER,
@Name_95c72ed0 NVARCHAR(255),
@DisplayName_95c72ed0 NVARCHAR(255),
@Description_95c72ed0 NVARCHAR(MAX),
@Category_95c72ed0 NVARCHAR(100),
@Type_95c72ed0 NVARCHAR(100),
@Length_95c72ed0 INT,
@Precision_95c72ed0 INT,
@Scale_95c72ed0 INT,
@AllowsNull_95c72ed0 BIT,
@DefaultValue_95c72ed0 NVARCHAR(255),
@IsPrimaryKey_95c72ed0 BIT,
@IsUniqueKey_95c72ed0 BIT,
@IsReadOnly_95c72ed0 BIT,
@IsRequired_95c72ed0 BIT,
@RelatedIntegrationObjectID_95c72ed0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_95c72ed0 NVARCHAR(255),
@Sequence_95c72ed0 INT,
@Configuration_95c72ed0 NVARCHAR(MAX),
@Status_95c72ed0 NVARCHAR(25),
@IsCustom_95c72ed0 BIT,
@MetadataSource_95c72ed0 NVARCHAR(20)
SET
  @ID_95c72ed0 = '6306F796-81B6-468A-B0E8-79EC3E5F17BA'
SET
  @IntegrationObjectID_95c72ed0 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_95c72ed0 = N'isContra'
SET
  @DisplayName_95c72ed0 = N'Is Contra'
SET
  @Description_95c72ed0 = N'Whether this is a contra account.'
SET
  @Type_95c72ed0 = N'boolean'
SET
  @AllowsNull_95c72ed0 = 1
SET
  @IsPrimaryKey_95c72ed0 = 0
SET
  @IsUniqueKey_95c72ed0 = 0
SET
  @IsReadOnly_95c72ed0 = 1
SET
  @IsRequired_95c72ed0 = 0
SET
  @Sequence_95c72ed0 = 35
SET
  @Status_95c72ed0 = N'Active'
SET
  @IsCustom_95c72ed0 = 0
SET
  @MetadataSource_95c72ed0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_95c72ed0,
  @IntegrationObjectID = @IntegrationObjectID_95c72ed0,
  @Name = @Name_95c72ed0,
  @DisplayName = @DisplayName_95c72ed0,
  @Description = @Description_95c72ed0,
  @Category = @Category_95c72ed0,
  @Category_Clear = 1,
  @Type = @Type_95c72ed0,
  @Length = @Length_95c72ed0,
  @Length_Clear = 1,
  @Precision = @Precision_95c72ed0,
  @Precision_Clear = 1,
  @Scale = @Scale_95c72ed0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_95c72ed0,
  @DefaultValue = @DefaultValue_95c72ed0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_95c72ed0,
  @IsUniqueKey = @IsUniqueKey_95c72ed0,
  @IsReadOnly = @IsReadOnly_95c72ed0,
  @IsRequired = @IsRequired_95c72ed0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_95c72ed0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_95c72ed0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_95c72ed0,
  @Configuration = @Configuration_95c72ed0,
  @Configuration_Clear = 1,
  @Status = @Status_95c72ed0,
  @IsCustom = @IsCustom_95c72ed0,
  @MetadataSource = @MetadataSource_95c72ed0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_12696d65 UNIQUEIDENTIFIER,
@IntegrationObjectID_12696d65 UNIQUEIDENTIFIER,
@Name_12696d65 NVARCHAR(255),
@DisplayName_12696d65 NVARCHAR(255),
@Description_12696d65 NVARCHAR(MAX),
@Category_12696d65 NVARCHAR(100),
@Type_12696d65 NVARCHAR(100),
@Length_12696d65 INT,
@Precision_12696d65 INT,
@Scale_12696d65 INT,
@AllowsNull_12696d65 BIT,
@DefaultValue_12696d65 NVARCHAR(255),
@IsPrimaryKey_12696d65 BIT,
@IsUniqueKey_12696d65 BIT,
@IsReadOnly_12696d65 BIT,
@IsRequired_12696d65 BIT,
@RelatedIntegrationObjectID_12696d65 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_12696d65 NVARCHAR(255),
@Sequence_12696d65 INT,
@Configuration_12696d65 NVARCHAR(MAX),
@Status_12696d65 NVARCHAR(25),
@IsCustom_12696d65 BIT,
@MetadataSource_12696d65 NVARCHAR(20)
SET
  @ID_12696d65 = 'DF640BAB-B8B2-4158-996C-C0B394153CE3'
SET
  @IntegrationObjectID_12696d65 = 'AD307A24-71B7-482B-B1BC-1CFF5A02372D'
SET
  @Name_12696d65 = N'exchangeRateType'
SET
  @DisplayName_12696d65 = N'Exchange Rate Type'
SET
  @Description_12696d65 = N'Currency translation exchange rate type.'
SET
  @Type_12696d65 = N'nvarchar'
SET
  @Length_12696d65 = 64
SET
  @AllowsNull_12696d65 = 1
SET
  @IsPrimaryKey_12696d65 = 0
SET
  @IsUniqueKey_12696d65 = 0
SET
  @IsReadOnly_12696d65 = 1
SET
  @IsRequired_12696d65 = 0
SET
  @Sequence_12696d65 = 36
SET
  @Status_12696d65 = N'Active'
SET
  @IsCustom_12696d65 = 0
SET
  @MetadataSource_12696d65 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_12696d65,
  @IntegrationObjectID = @IntegrationObjectID_12696d65,
  @Name = @Name_12696d65,
  @DisplayName = @DisplayName_12696d65,
  @Description = @Description_12696d65,
  @Category = @Category_12696d65,
  @Category_Clear = 1,
  @Type = @Type_12696d65,
  @Length = @Length_12696d65,
  @Precision = @Precision_12696d65,
  @Precision_Clear = 1,
  @Scale = @Scale_12696d65,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_12696d65,
  @DefaultValue = @DefaultValue_12696d65,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_12696d65,
  @IsUniqueKey = @IsUniqueKey_12696d65,
  @IsReadOnly = @IsReadOnly_12696d65,
  @IsRequired = @IsRequired_12696d65,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_12696d65,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_12696d65,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_12696d65,
  @Configuration = @Configuration_12696d65,
  @Configuration_Clear = 1,
  @Status = @Status_12696d65,
  @IsCustom = @IsCustom_12696d65,
  @MetadataSource = @MetadataSource_12696d65;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_8a940a4d UNIQUEIDENTIFIER,
@IntegrationObjectID_8a940a4d UNIQUEIDENTIFIER,
@Name_8a940a4d NVARCHAR(255),
@DisplayName_8a940a4d NVARCHAR(255),
@Description_8a940a4d NVARCHAR(MAX),
@Category_8a940a4d NVARCHAR(100),
@Type_8a940a4d NVARCHAR(100),
@Length_8a940a4d INT,
@Precision_8a940a4d INT,
@Scale_8a940a4d INT,
@AllowsNull_8a940a4d BIT,
@DefaultValue_8a940a4d NVARCHAR(255),
@IsPrimaryKey_8a940a4d BIT,
@IsUniqueKey_8a940a4d BIT,
@IsReadOnly_8a940a4d BIT,
@IsRequired_8a940a4d BIT,
@RelatedIntegrationObjectID_8a940a4d UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_8a940a4d NVARCHAR(255),
@Sequence_8a940a4d INT,
@Configuration_8a940a4d NVARCHAR(MAX),
@Status_8a940a4d NVARCHAR(25),
@IsCustom_8a940a4d BIT,
@MetadataSource_8a940a4d NVARCHAR(20)
SET
  @ID_8a940a4d = '7C7D1E15-CDE6-4E3C-B52D-BDB539597C4E'
SET
  @IntegrationObjectID_8a940a4d = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_8a940a4d = N'id'
SET
  @DisplayName_8a940a4d = N'ID'
SET
  @Description_8a940a4d = N'Internal Adaptive level ID.'
SET
  @Type_8a940a4d = N'nvarchar'
SET
  @Length_8a940a4d = 64
SET
  @AllowsNull_8a940a4d = 0
SET
  @IsPrimaryKey_8a940a4d = 1
SET
  @IsUniqueKey_8a940a4d = 1
SET
  @IsReadOnly_8a940a4d = 1
SET
  @IsRequired_8a940a4d = 1
SET
  @Sequence_8a940a4d = 1
SET
  @Status_8a940a4d = N'Active'
SET
  @IsCustom_8a940a4d = 0
SET
  @MetadataSource_8a940a4d = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_8a940a4d,
  @IntegrationObjectID = @IntegrationObjectID_8a940a4d,
  @Name = @Name_8a940a4d,
  @DisplayName = @DisplayName_8a940a4d,
  @Description = @Description_8a940a4d,
  @Category = @Category_8a940a4d,
  @Category_Clear = 1,
  @Type = @Type_8a940a4d,
  @Length = @Length_8a940a4d,
  @Precision = @Precision_8a940a4d,
  @Precision_Clear = 1,
  @Scale = @Scale_8a940a4d,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_8a940a4d,
  @DefaultValue = @DefaultValue_8a940a4d,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_8a940a4d,
  @IsUniqueKey = @IsUniqueKey_8a940a4d,
  @IsReadOnly = @IsReadOnly_8a940a4d,
  @IsRequired = @IsRequired_8a940a4d,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_8a940a4d,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_8a940a4d,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_8a940a4d,
  @Configuration = @Configuration_8a940a4d,
  @Configuration_Clear = 1,
  @Status = @Status_8a940a4d,
  @IsCustom = @IsCustom_8a940a4d,
  @MetadataSource = @MetadataSource_8a940a4d;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e2abc59b UNIQUEIDENTIFIER,
@IntegrationObjectID_e2abc59b UNIQUEIDENTIFIER,
@Name_e2abc59b NVARCHAR(255),
@DisplayName_e2abc59b NVARCHAR(255),
@Description_e2abc59b NVARCHAR(MAX),
@Category_e2abc59b NVARCHAR(100),
@Type_e2abc59b NVARCHAR(100),
@Length_e2abc59b INT,
@Precision_e2abc59b INT,
@Scale_e2abc59b INT,
@AllowsNull_e2abc59b BIT,
@DefaultValue_e2abc59b NVARCHAR(255),
@IsPrimaryKey_e2abc59b BIT,
@IsUniqueKey_e2abc59b BIT,
@IsReadOnly_e2abc59b BIT,
@IsRequired_e2abc59b BIT,
@RelatedIntegrationObjectID_e2abc59b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e2abc59b NVARCHAR(255),
@Sequence_e2abc59b INT,
@Configuration_e2abc59b NVARCHAR(MAX),
@Status_e2abc59b NVARCHAR(25),
@IsCustom_e2abc59b BIT,
@MetadataSource_e2abc59b NVARCHAR(20)
SET
  @ID_e2abc59b = 'B98C172F-8F7A-4DC3-AA25-FCCC38E68B4A'
SET
  @IntegrationObjectID_e2abc59b = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_e2abc59b = N'parentId'
SET
  @DisplayName_e2abc59b = N'Parent ID'
SET
  @Description_e2abc59b = N'Parent level ID in the organization tree.'
SET
  @Type_e2abc59b = N'nvarchar'
SET
  @Length_e2abc59b = 64
SET
  @AllowsNull_e2abc59b = 1
SET
  @IsPrimaryKey_e2abc59b = 0
SET
  @IsUniqueKey_e2abc59b = 0
SET
  @IsReadOnly_e2abc59b = 1
SET
  @IsRequired_e2abc59b = 0
SET
  @Sequence_e2abc59b = 2
SET
  @Status_e2abc59b = N'Active'
SET
  @IsCustom_e2abc59b = 0
SET
  @MetadataSource_e2abc59b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e2abc59b,
  @IntegrationObjectID = @IntegrationObjectID_e2abc59b,
  @Name = @Name_e2abc59b,
  @DisplayName = @DisplayName_e2abc59b,
  @Description = @Description_e2abc59b,
  @Category = @Category_e2abc59b,
  @Category_Clear = 1,
  @Type = @Type_e2abc59b,
  @Length = @Length_e2abc59b,
  @Precision = @Precision_e2abc59b,
  @Precision_Clear = 1,
  @Scale = @Scale_e2abc59b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e2abc59b,
  @DefaultValue = @DefaultValue_e2abc59b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e2abc59b,
  @IsUniqueKey = @IsUniqueKey_e2abc59b,
  @IsReadOnly = @IsReadOnly_e2abc59b,
  @IsRequired = @IsRequired_e2abc59b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e2abc59b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e2abc59b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e2abc59b,
  @Configuration = @Configuration_e2abc59b,
  @Configuration_Clear = 1,
  @Status = @Status_e2abc59b,
  @IsCustom = @IsCustom_e2abc59b,
  @MetadataSource = @MetadataSource_e2abc59b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_db703a61 UNIQUEIDENTIFIER,
@IntegrationObjectID_db703a61 UNIQUEIDENTIFIER,
@Name_db703a61 NVARCHAR(255),
@DisplayName_db703a61 NVARCHAR(255),
@Description_db703a61 NVARCHAR(MAX),
@Category_db703a61 NVARCHAR(100),
@Type_db703a61 NVARCHAR(100),
@Length_db703a61 INT,
@Precision_db703a61 INT,
@Scale_db703a61 INT,
@AllowsNull_db703a61 BIT,
@DefaultValue_db703a61 NVARCHAR(255),
@IsPrimaryKey_db703a61 BIT,
@IsUniqueKey_db703a61 BIT,
@IsReadOnly_db703a61 BIT,
@IsRequired_db703a61 BIT,
@RelatedIntegrationObjectID_db703a61 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_db703a61 NVARCHAR(255),
@Sequence_db703a61 INT,
@Configuration_db703a61 NVARCHAR(MAX),
@Status_db703a61 NVARCHAR(25),
@IsCustom_db703a61 BIT,
@MetadataSource_db703a61 NVARCHAR(20)
SET
  @ID_db703a61 = 'A503FB0A-368A-44C4-8024-B869F744C6FF'
SET
  @IntegrationObjectID_db703a61 = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_db703a61 = N'name'
SET
  @DisplayName_db703a61 = N'Name'
SET
  @Description_db703a61 = N'Organization level name.'
SET
  @Type_db703a61 = N'nvarchar'
SET
  @Length_db703a61 = 255
SET
  @AllowsNull_db703a61 = 1
SET
  @IsPrimaryKey_db703a61 = 0
SET
  @IsUniqueKey_db703a61 = 0
SET
  @IsReadOnly_db703a61 = 1
SET
  @IsRequired_db703a61 = 0
SET
  @Sequence_db703a61 = 3
SET
  @Status_db703a61 = N'Active'
SET
  @IsCustom_db703a61 = 0
SET
  @MetadataSource_db703a61 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_db703a61,
  @IntegrationObjectID = @IntegrationObjectID_db703a61,
  @Name = @Name_db703a61,
  @DisplayName = @DisplayName_db703a61,
  @Description = @Description_db703a61,
  @Category = @Category_db703a61,
  @Category_Clear = 1,
  @Type = @Type_db703a61,
  @Length = @Length_db703a61,
  @Precision = @Precision_db703a61,
  @Precision_Clear = 1,
  @Scale = @Scale_db703a61,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_db703a61,
  @DefaultValue = @DefaultValue_db703a61,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_db703a61,
  @IsUniqueKey = @IsUniqueKey_db703a61,
  @IsReadOnly = @IsReadOnly_db703a61,
  @IsRequired = @IsRequired_db703a61,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_db703a61,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_db703a61,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_db703a61,
  @Configuration = @Configuration_db703a61,
  @Configuration_Clear = 1,
  @Status = @Status_db703a61,
  @IsCustom = @IsCustom_db703a61,
  @MetadataSource = @MetadataSource_db703a61;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a53b821c UNIQUEIDENTIFIER,
@IntegrationObjectID_a53b821c UNIQUEIDENTIFIER,
@Name_a53b821c NVARCHAR(255),
@DisplayName_a53b821c NVARCHAR(255),
@Description_a53b821c NVARCHAR(MAX),
@Category_a53b821c NVARCHAR(100),
@Type_a53b821c NVARCHAR(100),
@Length_a53b821c INT,
@Precision_a53b821c INT,
@Scale_a53b821c INT,
@AllowsNull_a53b821c BIT,
@DefaultValue_a53b821c NVARCHAR(255),
@IsPrimaryKey_a53b821c BIT,
@IsUniqueKey_a53b821c BIT,
@IsReadOnly_a53b821c BIT,
@IsRequired_a53b821c BIT,
@RelatedIntegrationObjectID_a53b821c UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a53b821c NVARCHAR(255),
@Sequence_a53b821c INT,
@Configuration_a53b821c NVARCHAR(MAX),
@Status_a53b821c NVARCHAR(25),
@IsCustom_a53b821c BIT,
@MetadataSource_a53b821c NVARCHAR(20)
SET
  @ID_a53b821c = '08AB06D7-DC78-49B6-A451-F09254E12DC8'
SET
  @IntegrationObjectID_a53b821c = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_a53b821c = N'shortName'
SET
  @DisplayName_a53b821c = N'Short Name'
SET
  @Description_a53b821c = N'Abbreviated level name.'
SET
  @Type_a53b821c = N'nvarchar'
SET
  @Length_a53b821c = 128
SET
  @AllowsNull_a53b821c = 1
SET
  @IsPrimaryKey_a53b821c = 0
SET
  @IsUniqueKey_a53b821c = 0
SET
  @IsReadOnly_a53b821c = 1
SET
  @IsRequired_a53b821c = 0
SET
  @Sequence_a53b821c = 4
SET
  @Status_a53b821c = N'Active'
SET
  @IsCustom_a53b821c = 0
SET
  @MetadataSource_a53b821c = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a53b821c,
  @IntegrationObjectID = @IntegrationObjectID_a53b821c,
  @Name = @Name_a53b821c,
  @DisplayName = @DisplayName_a53b821c,
  @Description = @Description_a53b821c,
  @Category = @Category_a53b821c,
  @Category_Clear = 1,
  @Type = @Type_a53b821c,
  @Length = @Length_a53b821c,
  @Precision = @Precision_a53b821c,
  @Precision_Clear = 1,
  @Scale = @Scale_a53b821c,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a53b821c,
  @DefaultValue = @DefaultValue_a53b821c,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a53b821c,
  @IsUniqueKey = @IsUniqueKey_a53b821c,
  @IsReadOnly = @IsReadOnly_a53b821c,
  @IsRequired = @IsRequired_a53b821c,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a53b821c,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a53b821c,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a53b821c,
  @Configuration = @Configuration_a53b821c,
  @Configuration_Clear = 1,
  @Status = @Status_a53b821c,
  @IsCustom = @IsCustom_a53b821c,
  @MetadataSource = @MetadataSource_a53b821c;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1f4b559c UNIQUEIDENTIFIER,
@IntegrationObjectID_1f4b559c UNIQUEIDENTIFIER,
@Name_1f4b559c NVARCHAR(255),
@DisplayName_1f4b559c NVARCHAR(255),
@Description_1f4b559c NVARCHAR(MAX),
@Category_1f4b559c NVARCHAR(100),
@Type_1f4b559c NVARCHAR(100),
@Length_1f4b559c INT,
@Precision_1f4b559c INT,
@Scale_1f4b559c INT,
@AllowsNull_1f4b559c BIT,
@DefaultValue_1f4b559c NVARCHAR(255),
@IsPrimaryKey_1f4b559c BIT,
@IsUniqueKey_1f4b559c BIT,
@IsReadOnly_1f4b559c BIT,
@IsRequired_1f4b559c BIT,
@RelatedIntegrationObjectID_1f4b559c UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1f4b559c NVARCHAR(255),
@Sequence_1f4b559c INT,
@Configuration_1f4b559c NVARCHAR(MAX),
@Status_1f4b559c NVARCHAR(25),
@IsCustom_1f4b559c BIT,
@MetadataSource_1f4b559c NVARCHAR(20)
SET
  @ID_1f4b559c = 'C7CEAE9F-E126-4B3F-BD41-654C3FC9BADE'
SET
  @IntegrationObjectID_1f4b559c = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_1f4b559c = N'currency'
SET
  @DisplayName_1f4b559c = N'Currency'
SET
  @Description_1f4b559c = N'Local currency code assigned to the level.'
SET
  @Type_1f4b559c = N'nvarchar'
SET
  @Length_1f4b559c = 32
SET
  @AllowsNull_1f4b559c = 1
SET
  @IsPrimaryKey_1f4b559c = 0
SET
  @IsUniqueKey_1f4b559c = 0
SET
  @IsReadOnly_1f4b559c = 1
SET
  @IsRequired_1f4b559c = 0
SET
  @Sequence_1f4b559c = 5
SET
  @Status_1f4b559c = N'Active'
SET
  @IsCustom_1f4b559c = 0
SET
  @MetadataSource_1f4b559c = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1f4b559c,
  @IntegrationObjectID = @IntegrationObjectID_1f4b559c,
  @Name = @Name_1f4b559c,
  @DisplayName = @DisplayName_1f4b559c,
  @Description = @Description_1f4b559c,
  @Category = @Category_1f4b559c,
  @Category_Clear = 1,
  @Type = @Type_1f4b559c,
  @Length = @Length_1f4b559c,
  @Precision = @Precision_1f4b559c,
  @Precision_Clear = 1,
  @Scale = @Scale_1f4b559c,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1f4b559c,
  @DefaultValue = @DefaultValue_1f4b559c,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1f4b559c,
  @IsUniqueKey = @IsUniqueKey_1f4b559c,
  @IsReadOnly = @IsReadOnly_1f4b559c,
  @IsRequired = @IsRequired_1f4b559c,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1f4b559c,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1f4b559c,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_1f4b559c,
  @Configuration = @Configuration_1f4b559c,
  @Configuration_Clear = 1,
  @Status = @Status_1f4b559c,
  @IsCustom = @IsCustom_1f4b559c,
  @MetadataSource = @MetadataSource_1f4b559c;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_0484d089 UNIQUEIDENTIFIER,
@IntegrationObjectID_0484d089 UNIQUEIDENTIFIER,
@Name_0484d089 NVARCHAR(255),
@DisplayName_0484d089 NVARCHAR(255),
@Description_0484d089 NVARCHAR(MAX),
@Category_0484d089 NVARCHAR(100),
@Type_0484d089 NVARCHAR(100),
@Length_0484d089 INT,
@Precision_0484d089 INT,
@Scale_0484d089 INT,
@AllowsNull_0484d089 BIT,
@DefaultValue_0484d089 NVARCHAR(255),
@IsPrimaryKey_0484d089 BIT,
@IsUniqueKey_0484d089 BIT,
@IsReadOnly_0484d089 BIT,
@IsRequired_0484d089 BIT,
@RelatedIntegrationObjectID_0484d089 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_0484d089 NVARCHAR(255),
@Sequence_0484d089 INT,
@Configuration_0484d089 NVARCHAR(MAX),
@Status_0484d089 NVARCHAR(25),
@IsCustom_0484d089 BIT,
@MetadataSource_0484d089 NVARCHAR(20)
SET
  @ID_0484d089 = 'D981E1C0-7E07-4D99-A0C6-A88971CF7BBF'
SET
  @IntegrationObjectID_0484d089 = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_0484d089 = N'isElimination'
SET
  @DisplayName_0484d089 = N'Is Elimination'
SET
  @Description_0484d089 = N'Whether the level is an elimination entity.'
SET
  @Type_0484d089 = N'boolean'
SET
  @AllowsNull_0484d089 = 1
SET
  @IsPrimaryKey_0484d089 = 0
SET
  @IsUniqueKey_0484d089 = 0
SET
  @IsReadOnly_0484d089 = 1
SET
  @IsRequired_0484d089 = 0
SET
  @Sequence_0484d089 = 6
SET
  @Status_0484d089 = N'Active'
SET
  @IsCustom_0484d089 = 0
SET
  @MetadataSource_0484d089 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_0484d089,
  @IntegrationObjectID = @IntegrationObjectID_0484d089,
  @Name = @Name_0484d089,
  @DisplayName = @DisplayName_0484d089,
  @Description = @Description_0484d089,
  @Category = @Category_0484d089,
  @Category_Clear = 1,
  @Type = @Type_0484d089,
  @Length = @Length_0484d089,
  @Length_Clear = 1,
  @Precision = @Precision_0484d089,
  @Precision_Clear = 1,
  @Scale = @Scale_0484d089,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_0484d089,
  @DefaultValue = @DefaultValue_0484d089,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_0484d089,
  @IsUniqueKey = @IsUniqueKey_0484d089,
  @IsReadOnly = @IsReadOnly_0484d089,
  @IsRequired = @IsRequired_0484d089,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_0484d089,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_0484d089,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_0484d089,
  @Configuration = @Configuration_0484d089,
  @Configuration_Clear = 1,
  @Status = @Status_0484d089,
  @IsCustom = @IsCustom_0484d089,
  @MetadataSource = @MetadataSource_0484d089;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_701217d9 UNIQUEIDENTIFIER,
@IntegrationObjectID_701217d9 UNIQUEIDENTIFIER,
@Name_701217d9 NVARCHAR(255),
@DisplayName_701217d9 NVARCHAR(255),
@Description_701217d9 NVARCHAR(MAX),
@Category_701217d9 NVARCHAR(100),
@Type_701217d9 NVARCHAR(100),
@Length_701217d9 INT,
@Precision_701217d9 INT,
@Scale_701217d9 INT,
@AllowsNull_701217d9 BIT,
@DefaultValue_701217d9 NVARCHAR(255),
@IsPrimaryKey_701217d9 BIT,
@IsUniqueKey_701217d9 BIT,
@IsReadOnly_701217d9 BIT,
@IsRequired_701217d9 BIT,
@RelatedIntegrationObjectID_701217d9 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_701217d9 NVARCHAR(255),
@Sequence_701217d9 INT,
@Configuration_701217d9 NVARCHAR(MAX),
@Status_701217d9 NVARCHAR(25),
@IsCustom_701217d9 BIT,
@MetadataSource_701217d9 NVARCHAR(20)
SET
  @ID_701217d9 = '5469E210-61A3-4AFF-BF66-FC42ED6C1CFB'
SET
  @IntegrationObjectID_701217d9 = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_701217d9 = N'isLinked'
SET
  @DisplayName_701217d9 = N'Is Linked'
SET
  @Description_701217d9 = N'Whether the level is linked across models.'
SET
  @Type_701217d9 = N'boolean'
SET
  @AllowsNull_701217d9 = 1
SET
  @IsPrimaryKey_701217d9 = 0
SET
  @IsUniqueKey_701217d9 = 0
SET
  @IsReadOnly_701217d9 = 1
SET
  @IsRequired_701217d9 = 0
SET
  @Sequence_701217d9 = 7
SET
  @Status_701217d9 = N'Active'
SET
  @IsCustom_701217d9 = 0
SET
  @MetadataSource_701217d9 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_701217d9,
  @IntegrationObjectID = @IntegrationObjectID_701217d9,
  @Name = @Name_701217d9,
  @DisplayName = @DisplayName_701217d9,
  @Description = @Description_701217d9,
  @Category = @Category_701217d9,
  @Category_Clear = 1,
  @Type = @Type_701217d9,
  @Length = @Length_701217d9,
  @Length_Clear = 1,
  @Precision = @Precision_701217d9,
  @Precision_Clear = 1,
  @Scale = @Scale_701217d9,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_701217d9,
  @DefaultValue = @DefaultValue_701217d9,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_701217d9,
  @IsUniqueKey = @IsUniqueKey_701217d9,
  @IsReadOnly = @IsReadOnly_701217d9,
  @IsRequired = @IsRequired_701217d9,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_701217d9,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_701217d9,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_701217d9,
  @Configuration = @Configuration_701217d9,
  @Configuration_Clear = 1,
  @Status = @Status_701217d9,
  @IsCustom = @IsCustom_701217d9,
  @MetadataSource = @MetadataSource_701217d9;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e540c9f7 UNIQUEIDENTIFIER,
@IntegrationObjectID_e540c9f7 UNIQUEIDENTIFIER,
@Name_e540c9f7 NVARCHAR(255),
@DisplayName_e540c9f7 NVARCHAR(255),
@Description_e540c9f7 NVARCHAR(MAX),
@Category_e540c9f7 NVARCHAR(100),
@Type_e540c9f7 NVARCHAR(100),
@Length_e540c9f7 INT,
@Precision_e540c9f7 INT,
@Scale_e540c9f7 INT,
@AllowsNull_e540c9f7 BIT,
@DefaultValue_e540c9f7 NVARCHAR(255),
@IsPrimaryKey_e540c9f7 BIT,
@IsUniqueKey_e540c9f7 BIT,
@IsReadOnly_e540c9f7 BIT,
@IsRequired_e540c9f7 BIT,
@RelatedIntegrationObjectID_e540c9f7 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e540c9f7 NVARCHAR(255),
@Sequence_e540c9f7 INT,
@Configuration_e540c9f7 NVARCHAR(MAX),
@Status_e540c9f7 NVARCHAR(25),
@IsCustom_e540c9f7 BIT,
@MetadataSource_e540c9f7 NVARCHAR(20)
SET
  @ID_e540c9f7 = '17048E5A-CDA2-4739-A862-1B170E3E3319'
SET
  @IntegrationObjectID_e540c9f7 = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @Name_e540c9f7 = N'hasChildren'
SET
  @DisplayName_e540c9f7 = N'Has Children'
SET
  @Description_e540c9f7 = N'Whether the level has child organization nodes.'
SET
  @Type_e540c9f7 = N'boolean'
SET
  @AllowsNull_e540c9f7 = 1
SET
  @IsPrimaryKey_e540c9f7 = 0
SET
  @IsUniqueKey_e540c9f7 = 0
SET
  @IsReadOnly_e540c9f7 = 1
SET
  @IsRequired_e540c9f7 = 0
SET
  @Sequence_e540c9f7 = 8
SET
  @Status_e540c9f7 = N'Active'
SET
  @IsCustom_e540c9f7 = 0
SET
  @MetadataSource_e540c9f7 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e540c9f7,
  @IntegrationObjectID = @IntegrationObjectID_e540c9f7,
  @Name = @Name_e540c9f7,
  @DisplayName = @DisplayName_e540c9f7,
  @Description = @Description_e540c9f7,
  @Category = @Category_e540c9f7,
  @Category_Clear = 1,
  @Type = @Type_e540c9f7,
  @Length = @Length_e540c9f7,
  @Length_Clear = 1,
  @Precision = @Precision_e540c9f7,
  @Precision_Clear = 1,
  @Scale = @Scale_e540c9f7,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e540c9f7,
  @DefaultValue = @DefaultValue_e540c9f7,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e540c9f7,
  @IsUniqueKey = @IsUniqueKey_e540c9f7,
  @IsReadOnly = @IsReadOnly_e540c9f7,
  @IsRequired = @IsRequired_e540c9f7,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e540c9f7,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e540c9f7,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e540c9f7,
  @Configuration = @Configuration_e540c9f7,
  @Configuration_Clear = 1,
  @Status = @Status_e540c9f7,
  @IsCustom = @IsCustom_e540c9f7,
  @MetadataSource = @MetadataSource_e540c9f7;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5f65aca7 UNIQUEIDENTIFIER,
@IntegrationObjectID_5f65aca7 UNIQUEIDENTIFIER,
@Name_5f65aca7 NVARCHAR(255),
@DisplayName_5f65aca7 NVARCHAR(255),
@Description_5f65aca7 NVARCHAR(MAX),
@Category_5f65aca7 NVARCHAR(100),
@Type_5f65aca7 NVARCHAR(100),
@Length_5f65aca7 INT,
@Precision_5f65aca7 INT,
@Scale_5f65aca7 INT,
@AllowsNull_5f65aca7 BIT,
@DefaultValue_5f65aca7 NVARCHAR(255),
@IsPrimaryKey_5f65aca7 BIT,
@IsUniqueKey_5f65aca7 BIT,
@IsReadOnly_5f65aca7 BIT,
@IsRequired_5f65aca7 BIT,
@RelatedIntegrationObjectID_5f65aca7 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5f65aca7 NVARCHAR(255),
@Sequence_5f65aca7 INT,
@Configuration_5f65aca7 NVARCHAR(MAX),
@Status_5f65aca7 NVARCHAR(25),
@IsCustom_5f65aca7 BIT,
@MetadataSource_5f65aca7 NVARCHAR(20)
SET
  @ID_5f65aca7 = '3D249ADE-AFF2-4587-9B97-BACB951FB650'
SET
  @IntegrationObjectID_5f65aca7 = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @Name_5f65aca7 = N'id'
SET
  @DisplayName_5f65aca7 = N'ID'
SET
  @Description_5f65aca7 = N'Composite key levelId|attributeId|valueId.'
SET
  @Type_5f65aca7 = N'nvarchar'
SET
  @Length_5f65aca7 = 255
SET
  @AllowsNull_5f65aca7 = 0
SET
  @IsPrimaryKey_5f65aca7 = 1
SET
  @IsUniqueKey_5f65aca7 = 1
SET
  @IsReadOnly_5f65aca7 = 1
SET
  @IsRequired_5f65aca7 = 1
SET
  @Sequence_5f65aca7 = 1
SET
  @Status_5f65aca7 = N'Active'
SET
  @IsCustom_5f65aca7 = 0
SET
  @MetadataSource_5f65aca7 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5f65aca7,
  @IntegrationObjectID = @IntegrationObjectID_5f65aca7,
  @Name = @Name_5f65aca7,
  @DisplayName = @DisplayName_5f65aca7,
  @Description = @Description_5f65aca7,
  @Category = @Category_5f65aca7,
  @Category_Clear = 1,
  @Type = @Type_5f65aca7,
  @Length = @Length_5f65aca7,
  @Precision = @Precision_5f65aca7,
  @Precision_Clear = 1,
  @Scale = @Scale_5f65aca7,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5f65aca7,
  @DefaultValue = @DefaultValue_5f65aca7,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5f65aca7,
  @IsUniqueKey = @IsUniqueKey_5f65aca7,
  @IsReadOnly = @IsReadOnly_5f65aca7,
  @IsRequired = @IsRequired_5f65aca7,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5f65aca7,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5f65aca7,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5f65aca7,
  @Configuration = @Configuration_5f65aca7,
  @Configuration_Clear = 1,
  @Status = @Status_5f65aca7,
  @IsCustom = @IsCustom_5f65aca7,
  @MetadataSource = @MetadataSource_5f65aca7;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_03ecc093 UNIQUEIDENTIFIER,
@IntegrationObjectID_03ecc093 UNIQUEIDENTIFIER,
@Name_03ecc093 NVARCHAR(255),
@DisplayName_03ecc093 NVARCHAR(255),
@Description_03ecc093 NVARCHAR(MAX),
@Category_03ecc093 NVARCHAR(100),
@Type_03ecc093 NVARCHAR(100),
@Length_03ecc093 INT,
@Precision_03ecc093 INT,
@Scale_03ecc093 INT,
@AllowsNull_03ecc093 BIT,
@DefaultValue_03ecc093 NVARCHAR(255),
@IsPrimaryKey_03ecc093 BIT,
@IsUniqueKey_03ecc093 BIT,
@IsReadOnly_03ecc093 BIT,
@IsRequired_03ecc093 BIT,
@RelatedIntegrationObjectID_03ecc093 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_03ecc093 NVARCHAR(255),
@Sequence_03ecc093 INT,
@Configuration_03ecc093 NVARCHAR(MAX),
@Status_03ecc093 NVARCHAR(25),
@IsCustom_03ecc093 BIT,
@MetadataSource_03ecc093 NVARCHAR(20)
SET
  @ID_03ecc093 = 'FEAA5947-9A19-4671-BF8A-B562CE46FF62'
SET
  @IntegrationObjectID_03ecc093 = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @Name_03ecc093 = N'levelId'
SET
  @DisplayName_03ecc093 = N'Level ID'
SET
  @Description_03ecc093 = N'ID of the organizational level.'
SET
  @Type_03ecc093 = N'nvarchar'
SET
  @Length_03ecc093 = 64
SET
  @AllowsNull_03ecc093 = 1
SET
  @IsPrimaryKey_03ecc093 = 0
SET
  @IsUniqueKey_03ecc093 = 0
SET
  @IsReadOnly_03ecc093 = 1
SET
  @IsRequired_03ecc093 = 0
SET
  @RelatedIntegrationObjectID_03ecc093 = 'D075B186-58C2-4A12-AC64-FCDB0C9307C8'
SET
  @RelatedIntegrationObjectFieldName_03ecc093 = N'id'
SET
  @Sequence_03ecc093 = 2
SET
  @Status_03ecc093 = N'Active'
SET
  @IsCustom_03ecc093 = 0
SET
  @MetadataSource_03ecc093 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_03ecc093,
  @IntegrationObjectID = @IntegrationObjectID_03ecc093,
  @Name = @Name_03ecc093,
  @DisplayName = @DisplayName_03ecc093,
  @Description = @Description_03ecc093,
  @Category = @Category_03ecc093,
  @Category_Clear = 1,
  @Type = @Type_03ecc093,
  @Length = @Length_03ecc093,
  @Precision = @Precision_03ecc093,
  @Precision_Clear = 1,
  @Scale = @Scale_03ecc093,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_03ecc093,
  @DefaultValue = @DefaultValue_03ecc093,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_03ecc093,
  @IsUniqueKey = @IsUniqueKey_03ecc093,
  @IsReadOnly = @IsReadOnly_03ecc093,
  @IsRequired = @IsRequired_03ecc093,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_03ecc093,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_03ecc093,
  @Sequence = @Sequence_03ecc093,
  @Configuration = @Configuration_03ecc093,
  @Configuration_Clear = 1,
  @Status = @Status_03ecc093,
  @IsCustom = @IsCustom_03ecc093,
  @MetadataSource = @MetadataSource_03ecc093;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_0041e990 UNIQUEIDENTIFIER,
@IntegrationObjectID_0041e990 UNIQUEIDENTIFIER,
@Name_0041e990 NVARCHAR(255),
@DisplayName_0041e990 NVARCHAR(255),
@Description_0041e990 NVARCHAR(MAX),
@Category_0041e990 NVARCHAR(100),
@Type_0041e990 NVARCHAR(100),
@Length_0041e990 INT,
@Precision_0041e990 INT,
@Scale_0041e990 INT,
@AllowsNull_0041e990 BIT,
@DefaultValue_0041e990 NVARCHAR(255),
@IsPrimaryKey_0041e990 BIT,
@IsUniqueKey_0041e990 BIT,
@IsReadOnly_0041e990 BIT,
@IsRequired_0041e990 BIT,
@RelatedIntegrationObjectID_0041e990 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_0041e990 NVARCHAR(255),
@Sequence_0041e990 INT,
@Configuration_0041e990 NVARCHAR(MAX),
@Status_0041e990 NVARCHAR(25),
@IsCustom_0041e990 BIT,
@MetadataSource_0041e990 NVARCHAR(20)
SET
  @ID_0041e990 = '40524144-7217-4989-AE9F-1966E5A945AA'
SET
  @IntegrationObjectID_0041e990 = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @Name_0041e990 = N'attributeId'
SET
  @DisplayName_0041e990 = N'Attribute ID'
SET
  @Description_0041e990 = N'ID of the assigned attribute definition.'
SET
  @Type_0041e990 = N'nvarchar'
SET
  @Length_0041e990 = 64
SET
  @AllowsNull_0041e990 = 1
SET
  @IsPrimaryKey_0041e990 = 0
SET
  @IsUniqueKey_0041e990 = 0
SET
  @IsReadOnly_0041e990 = 1
SET
  @IsRequired_0041e990 = 0
SET
  @RelatedIntegrationObjectID_0041e990 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @RelatedIntegrationObjectFieldName_0041e990 = N'id'
SET
  @Sequence_0041e990 = 3
SET
  @Status_0041e990 = N'Active'
SET
  @IsCustom_0041e990 = 0
SET
  @MetadataSource_0041e990 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_0041e990,
  @IntegrationObjectID = @IntegrationObjectID_0041e990,
  @Name = @Name_0041e990,
  @DisplayName = @DisplayName_0041e990,
  @Description = @Description_0041e990,
  @Category = @Category_0041e990,
  @Category_Clear = 1,
  @Type = @Type_0041e990,
  @Length = @Length_0041e990,
  @Precision = @Precision_0041e990,
  @Precision_Clear = 1,
  @Scale = @Scale_0041e990,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_0041e990,
  @DefaultValue = @DefaultValue_0041e990,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_0041e990,
  @IsUniqueKey = @IsUniqueKey_0041e990,
  @IsReadOnly = @IsReadOnly_0041e990,
  @IsRequired = @IsRequired_0041e990,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_0041e990,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_0041e990,
  @Sequence = @Sequence_0041e990,
  @Configuration = @Configuration_0041e990,
  @Configuration_Clear = 1,
  @Status = @Status_0041e990,
  @IsCustom = @IsCustom_0041e990,
  @MetadataSource = @MetadataSource_0041e990;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e633a539 UNIQUEIDENTIFIER,
@IntegrationObjectID_e633a539 UNIQUEIDENTIFIER,
@Name_e633a539 NVARCHAR(255),
@DisplayName_e633a539 NVARCHAR(255),
@Description_e633a539 NVARCHAR(MAX),
@Category_e633a539 NVARCHAR(100),
@Type_e633a539 NVARCHAR(100),
@Length_e633a539 INT,
@Precision_e633a539 INT,
@Scale_e633a539 INT,
@AllowsNull_e633a539 BIT,
@DefaultValue_e633a539 NVARCHAR(255),
@IsPrimaryKey_e633a539 BIT,
@IsUniqueKey_e633a539 BIT,
@IsReadOnly_e633a539 BIT,
@IsRequired_e633a539 BIT,
@RelatedIntegrationObjectID_e633a539 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e633a539 NVARCHAR(255),
@Sequence_e633a539 INT,
@Configuration_e633a539 NVARCHAR(MAX),
@Status_e633a539 NVARCHAR(25),
@IsCustom_e633a539 BIT,
@MetadataSource_e633a539 NVARCHAR(20)
SET
  @ID_e633a539 = '477675ED-50C1-404C-A218-A29F9B996CD1'
SET
  @IntegrationObjectID_e633a539 = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @Name_e633a539 = N'name'
SET
  @DisplayName_e633a539 = N'Attribute Name'
SET
  @Description_e633a539 = N'Display name of the assigned attribute.'
SET
  @Type_e633a539 = N'nvarchar'
SET
  @Length_e633a539 = 255
SET
  @AllowsNull_e633a539 = 1
SET
  @IsPrimaryKey_e633a539 = 0
SET
  @IsUniqueKey_e633a539 = 0
SET
  @IsReadOnly_e633a539 = 1
SET
  @IsRequired_e633a539 = 0
SET
  @Sequence_e633a539 = 4
SET
  @Status_e633a539 = N'Active'
SET
  @IsCustom_e633a539 = 0
SET
  @MetadataSource_e633a539 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e633a539,
  @IntegrationObjectID = @IntegrationObjectID_e633a539,
  @Name = @Name_e633a539,
  @DisplayName = @DisplayName_e633a539,
  @Description = @Description_e633a539,
  @Category = @Category_e633a539,
  @Category_Clear = 1,
  @Type = @Type_e633a539,
  @Length = @Length_e633a539,
  @Precision = @Precision_e633a539,
  @Precision_Clear = 1,
  @Scale = @Scale_e633a539,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e633a539,
  @DefaultValue = @DefaultValue_e633a539,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e633a539,
  @IsUniqueKey = @IsUniqueKey_e633a539,
  @IsReadOnly = @IsReadOnly_e633a539,
  @IsRequired = @IsRequired_e633a539,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e633a539,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e633a539,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e633a539,
  @Configuration = @Configuration_e633a539,
  @Configuration_Clear = 1,
  @Status = @Status_e633a539,
  @IsCustom = @IsCustom_e633a539,
  @MetadataSource = @MetadataSource_e633a539;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_6c49e3f5 UNIQUEIDENTIFIER,
@IntegrationObjectID_6c49e3f5 UNIQUEIDENTIFIER,
@Name_6c49e3f5 NVARCHAR(255),
@DisplayName_6c49e3f5 NVARCHAR(255),
@Description_6c49e3f5 NVARCHAR(MAX),
@Category_6c49e3f5 NVARCHAR(100),
@Type_6c49e3f5 NVARCHAR(100),
@Length_6c49e3f5 INT,
@Precision_6c49e3f5 INT,
@Scale_6c49e3f5 INT,
@AllowsNull_6c49e3f5 BIT,
@DefaultValue_6c49e3f5 NVARCHAR(255),
@IsPrimaryKey_6c49e3f5 BIT,
@IsUniqueKey_6c49e3f5 BIT,
@IsReadOnly_6c49e3f5 BIT,
@IsRequired_6c49e3f5 BIT,
@RelatedIntegrationObjectID_6c49e3f5 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_6c49e3f5 NVARCHAR(255),
@Sequence_6c49e3f5 INT,
@Configuration_6c49e3f5 NVARCHAR(MAX),
@Status_6c49e3f5 NVARCHAR(25),
@IsCustom_6c49e3f5 BIT,
@MetadataSource_6c49e3f5 NVARCHAR(20)
SET
  @ID_6c49e3f5 = '61158EE7-FD7A-4809-90A1-BB54FC7DCF76'
SET
  @IntegrationObjectID_6c49e3f5 = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @Name_6c49e3f5 = N'valueId'
SET
  @DisplayName_6c49e3f5 = N'Value ID'
SET
  @Description_6c49e3f5 = N'ID of the assigned attribute value.'
SET
  @Type_6c49e3f5 = N'nvarchar'
SET
  @Length_6c49e3f5 = 64
SET
  @AllowsNull_6c49e3f5 = 1
SET
  @IsPrimaryKey_6c49e3f5 = 0
SET
  @IsUniqueKey_6c49e3f5 = 0
SET
  @IsReadOnly_6c49e3f5 = 1
SET
  @IsRequired_6c49e3f5 = 0
SET
  @RelatedIntegrationObjectID_6c49e3f5 = 'BDB51AB5-584F-4BEF-8D2F-482B87477986'
SET
  @RelatedIntegrationObjectFieldName_6c49e3f5 = N'id'
SET
  @Sequence_6c49e3f5 = 5
SET
  @Status_6c49e3f5 = N'Active'
SET
  @IsCustom_6c49e3f5 = 0
SET
  @MetadataSource_6c49e3f5 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_6c49e3f5,
  @IntegrationObjectID = @IntegrationObjectID_6c49e3f5,
  @Name = @Name_6c49e3f5,
  @DisplayName = @DisplayName_6c49e3f5,
  @Description = @Description_6c49e3f5,
  @Category = @Category_6c49e3f5,
  @Category_Clear = 1,
  @Type = @Type_6c49e3f5,
  @Length = @Length_6c49e3f5,
  @Precision = @Precision_6c49e3f5,
  @Precision_Clear = 1,
  @Scale = @Scale_6c49e3f5,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_6c49e3f5,
  @DefaultValue = @DefaultValue_6c49e3f5,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_6c49e3f5,
  @IsUniqueKey = @IsUniqueKey_6c49e3f5,
  @IsReadOnly = @IsReadOnly_6c49e3f5,
  @IsRequired = @IsRequired_6c49e3f5,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_6c49e3f5,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_6c49e3f5,
  @Sequence = @Sequence_6c49e3f5,
  @Configuration = @Configuration_6c49e3f5,
  @Configuration_Clear = 1,
  @Status = @Status_6c49e3f5,
  @IsCustom = @IsCustom_6c49e3f5,
  @MetadataSource = @MetadataSource_6c49e3f5;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_4fe37e89 UNIQUEIDENTIFIER,
@IntegrationObjectID_4fe37e89 UNIQUEIDENTIFIER,
@Name_4fe37e89 NVARCHAR(255),
@DisplayName_4fe37e89 NVARCHAR(255),
@Description_4fe37e89 NVARCHAR(MAX),
@Category_4fe37e89 NVARCHAR(100),
@Type_4fe37e89 NVARCHAR(100),
@Length_4fe37e89 INT,
@Precision_4fe37e89 INT,
@Scale_4fe37e89 INT,
@AllowsNull_4fe37e89 BIT,
@DefaultValue_4fe37e89 NVARCHAR(255),
@IsPrimaryKey_4fe37e89 BIT,
@IsUniqueKey_4fe37e89 BIT,
@IsReadOnly_4fe37e89 BIT,
@IsRequired_4fe37e89 BIT,
@RelatedIntegrationObjectID_4fe37e89 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_4fe37e89 NVARCHAR(255),
@Sequence_4fe37e89 INT,
@Configuration_4fe37e89 NVARCHAR(MAX),
@Status_4fe37e89 NVARCHAR(25),
@IsCustom_4fe37e89 BIT,
@MetadataSource_4fe37e89 NVARCHAR(20)
SET
  @ID_4fe37e89 = 'CE9D26F4-3AED-4A30-864E-8D71E290FE0C'
SET
  @IntegrationObjectID_4fe37e89 = '5DB020C1-CA2D-4024-A980-5AB8F469E12F'
SET
  @Name_4fe37e89 = N'value'
SET
  @DisplayName_4fe37e89 = N'Value'
SET
  @Description_4fe37e89 = N'Display value assigned to the level.'
SET
  @Type_4fe37e89 = N'nvarchar'
SET
  @Length_4fe37e89 = 255
SET
  @AllowsNull_4fe37e89 = 1
SET
  @IsPrimaryKey_4fe37e89 = 0
SET
  @IsUniqueKey_4fe37e89 = 0
SET
  @IsReadOnly_4fe37e89 = 1
SET
  @IsRequired_4fe37e89 = 0
SET
  @Sequence_4fe37e89 = 6
SET
  @Status_4fe37e89 = N'Active'
SET
  @IsCustom_4fe37e89 = 0
SET
  @MetadataSource_4fe37e89 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_4fe37e89,
  @IntegrationObjectID = @IntegrationObjectID_4fe37e89,
  @Name = @Name_4fe37e89,
  @DisplayName = @DisplayName_4fe37e89,
  @Description = @Description_4fe37e89,
  @Category = @Category_4fe37e89,
  @Category_Clear = 1,
  @Type = @Type_4fe37e89,
  @Length = @Length_4fe37e89,
  @Precision = @Precision_4fe37e89,
  @Precision_Clear = 1,
  @Scale = @Scale_4fe37e89,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_4fe37e89,
  @DefaultValue = @DefaultValue_4fe37e89,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_4fe37e89,
  @IsUniqueKey = @IsUniqueKey_4fe37e89,
  @IsReadOnly = @IsReadOnly_4fe37e89,
  @IsRequired = @IsRequired_4fe37e89,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_4fe37e89,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_4fe37e89,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_4fe37e89,
  @Configuration = @Configuration_4fe37e89,
  @Configuration_Clear = 1,
  @Status = @Status_4fe37e89,
  @IsCustom = @IsCustom_4fe37e89,
  @MetadataSource = @MetadataSource_4fe37e89;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_15dc5c91 UNIQUEIDENTIFIER,
@IntegrationObjectID_15dc5c91 UNIQUEIDENTIFIER,
@Name_15dc5c91 NVARCHAR(255),
@DisplayName_15dc5c91 NVARCHAR(255),
@Description_15dc5c91 NVARCHAR(MAX),
@Category_15dc5c91 NVARCHAR(100),
@Type_15dc5c91 NVARCHAR(100),
@Length_15dc5c91 INT,
@Precision_15dc5c91 INT,
@Scale_15dc5c91 INT,
@AllowsNull_15dc5c91 BIT,
@DefaultValue_15dc5c91 NVARCHAR(255),
@IsPrimaryKey_15dc5c91 BIT,
@IsUniqueKey_15dc5c91 BIT,
@IsReadOnly_15dc5c91 BIT,
@IsRequired_15dc5c91 BIT,
@RelatedIntegrationObjectID_15dc5c91 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_15dc5c91 NVARCHAR(255),
@Sequence_15dc5c91 INT,
@Configuration_15dc5c91 NVARCHAR(MAX),
@Status_15dc5c91 NVARCHAR(25),
@IsCustom_15dc5c91 BIT,
@MetadataSource_15dc5c91 NVARCHAR(20)
SET
  @ID_15dc5c91 = '4C73105D-FEBE-4F99-853F-D4486CB66309'
SET
  @IntegrationObjectID_15dc5c91 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_15dc5c91 = N'id'
SET
  @DisplayName_15dc5c91 = N'ID'
SET
  @Description_15dc5c91 = N'Internal Adaptive dimension ID.'
SET
  @Type_15dc5c91 = N'nvarchar'
SET
  @Length_15dc5c91 = 64
SET
  @AllowsNull_15dc5c91 = 0
SET
  @IsPrimaryKey_15dc5c91 = 1
SET
  @IsUniqueKey_15dc5c91 = 1
SET
  @IsReadOnly_15dc5c91 = 1
SET
  @IsRequired_15dc5c91 = 1
SET
  @Sequence_15dc5c91 = 1
SET
  @Status_15dc5c91 = N'Active'
SET
  @IsCustom_15dc5c91 = 0
SET
  @MetadataSource_15dc5c91 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_15dc5c91,
  @IntegrationObjectID = @IntegrationObjectID_15dc5c91,
  @Name = @Name_15dc5c91,
  @DisplayName = @DisplayName_15dc5c91,
  @Description = @Description_15dc5c91,
  @Category = @Category_15dc5c91,
  @Category_Clear = 1,
  @Type = @Type_15dc5c91,
  @Length = @Length_15dc5c91,
  @Precision = @Precision_15dc5c91,
  @Precision_Clear = 1,
  @Scale = @Scale_15dc5c91,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_15dc5c91,
  @DefaultValue = @DefaultValue_15dc5c91,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_15dc5c91,
  @IsUniqueKey = @IsUniqueKey_15dc5c91,
  @IsReadOnly = @IsReadOnly_15dc5c91,
  @IsRequired = @IsRequired_15dc5c91,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_15dc5c91,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_15dc5c91,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_15dc5c91,
  @Configuration = @Configuration_15dc5c91,
  @Configuration_Clear = 1,
  @Status = @Status_15dc5c91,
  @IsCustom = @IsCustom_15dc5c91,
  @MetadataSource = @MetadataSource_15dc5c91;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_defeaffd UNIQUEIDENTIFIER,
@IntegrationObjectID_defeaffd UNIQUEIDENTIFIER,
@Name_defeaffd NVARCHAR(255),
@DisplayName_defeaffd NVARCHAR(255),
@Description_defeaffd NVARCHAR(MAX),
@Category_defeaffd NVARCHAR(100),
@Type_defeaffd NVARCHAR(100),
@Length_defeaffd INT,
@Precision_defeaffd INT,
@Scale_defeaffd INT,
@AllowsNull_defeaffd BIT,
@DefaultValue_defeaffd NVARCHAR(255),
@IsPrimaryKey_defeaffd BIT,
@IsUniqueKey_defeaffd BIT,
@IsReadOnly_defeaffd BIT,
@IsRequired_defeaffd BIT,
@RelatedIntegrationObjectID_defeaffd UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_defeaffd NVARCHAR(255),
@Sequence_defeaffd INT,
@Configuration_defeaffd NVARCHAR(MAX),
@Status_defeaffd NVARCHAR(25),
@IsCustom_defeaffd BIT,
@MetadataSource_defeaffd NVARCHAR(20)
SET
  @ID_defeaffd = '90D1B711-1BDB-40FB-A931-4E097660D758'
SET
  @IntegrationObjectID_defeaffd = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_defeaffd = N'code'
SET
  @DisplayName_defeaffd = N'Code'
SET
  @Description_defeaffd = N'Dimension code identifier.'
SET
  @Type_defeaffd = N'nvarchar'
SET
  @Length_defeaffd = 128
SET
  @AllowsNull_defeaffd = 1
SET
  @IsPrimaryKey_defeaffd = 0
SET
  @IsUniqueKey_defeaffd = 0
SET
  @IsReadOnly_defeaffd = 1
SET
  @IsRequired_defeaffd = 0
SET
  @Sequence_defeaffd = 2
SET
  @Status_defeaffd = N'Active'
SET
  @IsCustom_defeaffd = 0
SET
  @MetadataSource_defeaffd = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_defeaffd,
  @IntegrationObjectID = @IntegrationObjectID_defeaffd,
  @Name = @Name_defeaffd,
  @DisplayName = @DisplayName_defeaffd,
  @Description = @Description_defeaffd,
  @Category = @Category_defeaffd,
  @Category_Clear = 1,
  @Type = @Type_defeaffd,
  @Length = @Length_defeaffd,
  @Precision = @Precision_defeaffd,
  @Precision_Clear = 1,
  @Scale = @Scale_defeaffd,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_defeaffd,
  @DefaultValue = @DefaultValue_defeaffd,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_defeaffd,
  @IsUniqueKey = @IsUniqueKey_defeaffd,
  @IsReadOnly = @IsReadOnly_defeaffd,
  @IsRequired = @IsRequired_defeaffd,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_defeaffd,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_defeaffd,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_defeaffd,
  @Configuration = @Configuration_defeaffd,
  @Configuration_Clear = 1,
  @Status = @Status_defeaffd,
  @IsCustom = @IsCustom_defeaffd,
  @MetadataSource = @MetadataSource_defeaffd;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e80e7d62 UNIQUEIDENTIFIER,
@IntegrationObjectID_e80e7d62 UNIQUEIDENTIFIER,
@Name_e80e7d62 NVARCHAR(255),
@DisplayName_e80e7d62 NVARCHAR(255),
@Description_e80e7d62 NVARCHAR(MAX),
@Category_e80e7d62 NVARCHAR(100),
@Type_e80e7d62 NVARCHAR(100),
@Length_e80e7d62 INT,
@Precision_e80e7d62 INT,
@Scale_e80e7d62 INT,
@AllowsNull_e80e7d62 BIT,
@DefaultValue_e80e7d62 NVARCHAR(255),
@IsPrimaryKey_e80e7d62 BIT,
@IsUniqueKey_e80e7d62 BIT,
@IsReadOnly_e80e7d62 BIT,
@IsRequired_e80e7d62 BIT,
@RelatedIntegrationObjectID_e80e7d62 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e80e7d62 NVARCHAR(255),
@Sequence_e80e7d62 INT,
@Configuration_e80e7d62 NVARCHAR(MAX),
@Status_e80e7d62 NVARCHAR(25),
@IsCustom_e80e7d62 BIT,
@MetadataSource_e80e7d62 NVARCHAR(20)
SET
  @ID_e80e7d62 = 'DA1ECF72-144A-411B-9AC8-B6FBF6692649'
SET
  @IntegrationObjectID_e80e7d62 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_e80e7d62 = N'name'
SET
  @DisplayName_e80e7d62 = N'Name'
SET
  @Description_e80e7d62 = N'Dimension display name.'
SET
  @Type_e80e7d62 = N'nvarchar'
SET
  @Length_e80e7d62 = 255
SET
  @AllowsNull_e80e7d62 = 1
SET
  @IsPrimaryKey_e80e7d62 = 0
SET
  @IsUniqueKey_e80e7d62 = 0
SET
  @IsReadOnly_e80e7d62 = 1
SET
  @IsRequired_e80e7d62 = 0
SET
  @Sequence_e80e7d62 = 3
SET
  @Status_e80e7d62 = N'Active'
SET
  @IsCustom_e80e7d62 = 0
SET
  @MetadataSource_e80e7d62 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e80e7d62,
  @IntegrationObjectID = @IntegrationObjectID_e80e7d62,
  @Name = @Name_e80e7d62,
  @DisplayName = @DisplayName_e80e7d62,
  @Description = @Description_e80e7d62,
  @Category = @Category_e80e7d62,
  @Category_Clear = 1,
  @Type = @Type_e80e7d62,
  @Length = @Length_e80e7d62,
  @Precision = @Precision_e80e7d62,
  @Precision_Clear = 1,
  @Scale = @Scale_e80e7d62,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e80e7d62,
  @DefaultValue = @DefaultValue_e80e7d62,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e80e7d62,
  @IsUniqueKey = @IsUniqueKey_e80e7d62,
  @IsReadOnly = @IsReadOnly_e80e7d62,
  @IsRequired = @IsRequired_e80e7d62,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e80e7d62,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e80e7d62,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e80e7d62,
  @Configuration = @Configuration_e80e7d62,
  @Configuration_Clear = 1,
  @Status = @Status_e80e7d62,
  @IsCustom = @IsCustom_e80e7d62,
  @MetadataSource = @MetadataSource_e80e7d62;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_b9a7723e UNIQUEIDENTIFIER,
@IntegrationObjectID_b9a7723e UNIQUEIDENTIFIER,
@Name_b9a7723e NVARCHAR(255),
@DisplayName_b9a7723e NVARCHAR(255),
@Description_b9a7723e NVARCHAR(MAX),
@Category_b9a7723e NVARCHAR(100),
@Type_b9a7723e NVARCHAR(100),
@Length_b9a7723e INT,
@Precision_b9a7723e INT,
@Scale_b9a7723e INT,
@AllowsNull_b9a7723e BIT,
@DefaultValue_b9a7723e NVARCHAR(255),
@IsPrimaryKey_b9a7723e BIT,
@IsUniqueKey_b9a7723e BIT,
@IsReadOnly_b9a7723e BIT,
@IsRequired_b9a7723e BIT,
@RelatedIntegrationObjectID_b9a7723e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_b9a7723e NVARCHAR(255),
@Sequence_b9a7723e INT,
@Configuration_b9a7723e NVARCHAR(MAX),
@Status_b9a7723e NVARCHAR(25),
@IsCustom_b9a7723e BIT,
@MetadataSource_b9a7723e NVARCHAR(20)
SET
  @ID_b9a7723e = 'A61691FC-E0B7-4D86-B061-21C45969BF28'
SET
  @IntegrationObjectID_b9a7723e = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_b9a7723e = N'shortName'
SET
  @DisplayName_b9a7723e = N'Short Name'
SET
  @Description_b9a7723e = N'Abbreviated dimension name.'
SET
  @Type_b9a7723e = N'nvarchar'
SET
  @Length_b9a7723e = 128
SET
  @AllowsNull_b9a7723e = 1
SET
  @IsPrimaryKey_b9a7723e = 0
SET
  @IsUniqueKey_b9a7723e = 0
SET
  @IsReadOnly_b9a7723e = 1
SET
  @IsRequired_b9a7723e = 0
SET
  @Sequence_b9a7723e = 4
SET
  @Status_b9a7723e = N'Active'
SET
  @IsCustom_b9a7723e = 0
SET
  @MetadataSource_b9a7723e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_b9a7723e,
  @IntegrationObjectID = @IntegrationObjectID_b9a7723e,
  @Name = @Name_b9a7723e,
  @DisplayName = @DisplayName_b9a7723e,
  @Description = @Description_b9a7723e,
  @Category = @Category_b9a7723e,
  @Category_Clear = 1,
  @Type = @Type_b9a7723e,
  @Length = @Length_b9a7723e,
  @Precision = @Precision_b9a7723e,
  @Precision_Clear = 1,
  @Scale = @Scale_b9a7723e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_b9a7723e,
  @DefaultValue = @DefaultValue_b9a7723e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_b9a7723e,
  @IsUniqueKey = @IsUniqueKey_b9a7723e,
  @IsReadOnly = @IsReadOnly_b9a7723e,
  @IsRequired = @IsRequired_b9a7723e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_b9a7723e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_b9a7723e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_b9a7723e,
  @Configuration = @Configuration_b9a7723e,
  @Configuration_Clear = 1,
  @Status = @Status_b9a7723e,
  @IsCustom = @IsCustom_b9a7723e,
  @MetadataSource = @MetadataSource_b9a7723e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_dc80f281 UNIQUEIDENTIFIER,
@IntegrationObjectID_dc80f281 UNIQUEIDENTIFIER,
@Name_dc80f281 NVARCHAR(255),
@DisplayName_dc80f281 NVARCHAR(255),
@Description_dc80f281 NVARCHAR(MAX),
@Category_dc80f281 NVARCHAR(100),
@Type_dc80f281 NVARCHAR(100),
@Length_dc80f281 INT,
@Precision_dc80f281 INT,
@Scale_dc80f281 INT,
@AllowsNull_dc80f281 BIT,
@DefaultValue_dc80f281 NVARCHAR(255),
@IsPrimaryKey_dc80f281 BIT,
@IsUniqueKey_dc80f281 BIT,
@IsReadOnly_dc80f281 BIT,
@IsRequired_dc80f281 BIT,
@RelatedIntegrationObjectID_dc80f281 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_dc80f281 NVARCHAR(255),
@Sequence_dc80f281 INT,
@Configuration_dc80f281 NVARCHAR(MAX),
@Status_dc80f281 NVARCHAR(25),
@IsCustom_dc80f281 BIT,
@MetadataSource_dc80f281 NVARCHAR(20)
SET
  @ID_dc80f281 = '0EDD3A3A-07CD-4907-A485-BDE612FA341F'
SET
  @IntegrationObjectID_dc80f281 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_dc80f281 = N'autoCreate'
SET
  @DisplayName_dc80f281 = N'Auto Create'
SET
  @Description_dc80f281 = N'Whether missing dimension values are auto-created on import.'
SET
  @Type_dc80f281 = N'boolean'
SET
  @AllowsNull_dc80f281 = 1
SET
  @IsPrimaryKey_dc80f281 = 0
SET
  @IsUniqueKey_dc80f281 = 0
SET
  @IsReadOnly_dc80f281 = 1
SET
  @IsRequired_dc80f281 = 0
SET
  @Sequence_dc80f281 = 5
SET
  @Status_dc80f281 = N'Active'
SET
  @IsCustom_dc80f281 = 0
SET
  @MetadataSource_dc80f281 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_dc80f281,
  @IntegrationObjectID = @IntegrationObjectID_dc80f281,
  @Name = @Name_dc80f281,
  @DisplayName = @DisplayName_dc80f281,
  @Description = @Description_dc80f281,
  @Category = @Category_dc80f281,
  @Category_Clear = 1,
  @Type = @Type_dc80f281,
  @Length = @Length_dc80f281,
  @Length_Clear = 1,
  @Precision = @Precision_dc80f281,
  @Precision_Clear = 1,
  @Scale = @Scale_dc80f281,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_dc80f281,
  @DefaultValue = @DefaultValue_dc80f281,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_dc80f281,
  @IsUniqueKey = @IsUniqueKey_dc80f281,
  @IsReadOnly = @IsReadOnly_dc80f281,
  @IsRequired = @IsRequired_dc80f281,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_dc80f281,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_dc80f281,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_dc80f281,
  @Configuration = @Configuration_dc80f281,
  @Configuration_Clear = 1,
  @Status = @Status_dc80f281,
  @IsCustom = @IsCustom_dc80f281,
  @MetadataSource = @MetadataSource_dc80f281;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_af89cc74 UNIQUEIDENTIFIER,
@IntegrationObjectID_af89cc74 UNIQUEIDENTIFIER,
@Name_af89cc74 NVARCHAR(255),
@DisplayName_af89cc74 NVARCHAR(255),
@Description_af89cc74 NVARCHAR(MAX),
@Category_af89cc74 NVARCHAR(100),
@Type_af89cc74 NVARCHAR(100),
@Length_af89cc74 INT,
@Precision_af89cc74 INT,
@Scale_af89cc74 INT,
@AllowsNull_af89cc74 BIT,
@DefaultValue_af89cc74 NVARCHAR(255),
@IsPrimaryKey_af89cc74 BIT,
@IsUniqueKey_af89cc74 BIT,
@IsReadOnly_af89cc74 BIT,
@IsRequired_af89cc74 BIT,
@RelatedIntegrationObjectID_af89cc74 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_af89cc74 NVARCHAR(255),
@Sequence_af89cc74 INT,
@Configuration_af89cc74 NVARCHAR(MAX),
@Status_af89cc74 NVARCHAR(25),
@IsCustom_af89cc74 BIT,
@MetadataSource_af89cc74 NVARCHAR(20)
SET
  @ID_af89cc74 = 'EC7FD795-F2D7-47FC-A321-96069B8CA119'
SET
  @IntegrationObjectID_af89cc74 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_af89cc74 = N'listDimension'
SET
  @DisplayName_af89cc74 = N'List Dimension'
SET
  @Description_af89cc74 = N'Whether this dimension behaves as a flat list.'
SET
  @Type_af89cc74 = N'boolean'
SET
  @AllowsNull_af89cc74 = 1
SET
  @IsPrimaryKey_af89cc74 = 0
SET
  @IsUniqueKey_af89cc74 = 0
SET
  @IsReadOnly_af89cc74 = 1
SET
  @IsRequired_af89cc74 = 0
SET
  @Sequence_af89cc74 = 6
SET
  @Status_af89cc74 = N'Active'
SET
  @IsCustom_af89cc74 = 0
SET
  @MetadataSource_af89cc74 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_af89cc74,
  @IntegrationObjectID = @IntegrationObjectID_af89cc74,
  @Name = @Name_af89cc74,
  @DisplayName = @DisplayName_af89cc74,
  @Description = @Description_af89cc74,
  @Category = @Category_af89cc74,
  @Category_Clear = 1,
  @Type = @Type_af89cc74,
  @Length = @Length_af89cc74,
  @Length_Clear = 1,
  @Precision = @Precision_af89cc74,
  @Precision_Clear = 1,
  @Scale = @Scale_af89cc74,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_af89cc74,
  @DefaultValue = @DefaultValue_af89cc74,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_af89cc74,
  @IsUniqueKey = @IsUniqueKey_af89cc74,
  @IsReadOnly = @IsReadOnly_af89cc74,
  @IsRequired = @IsRequired_af89cc74,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_af89cc74,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_af89cc74,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_af89cc74,
  @Configuration = @Configuration_af89cc74,
  @Configuration_Clear = 1,
  @Status = @Status_af89cc74,
  @IsCustom = @IsCustom_af89cc74,
  @MetadataSource = @MetadataSource_af89cc74;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c439fbf6 UNIQUEIDENTIFIER,
@IntegrationObjectID_c439fbf6 UNIQUEIDENTIFIER,
@Name_c439fbf6 NVARCHAR(255),
@DisplayName_c439fbf6 NVARCHAR(255),
@Description_c439fbf6 NVARCHAR(MAX),
@Category_c439fbf6 NVARCHAR(100),
@Type_c439fbf6 NVARCHAR(100),
@Length_c439fbf6 INT,
@Precision_c439fbf6 INT,
@Scale_c439fbf6 INT,
@AllowsNull_c439fbf6 BIT,
@DefaultValue_c439fbf6 NVARCHAR(255),
@IsPrimaryKey_c439fbf6 BIT,
@IsUniqueKey_c439fbf6 BIT,
@IsReadOnly_c439fbf6 BIT,
@IsRequired_c439fbf6 BIT,
@RelatedIntegrationObjectID_c439fbf6 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c439fbf6 NVARCHAR(255),
@Sequence_c439fbf6 INT,
@Configuration_c439fbf6 NVARCHAR(MAX),
@Status_c439fbf6 NVARCHAR(25),
@IsCustom_c439fbf6 BIT,
@MetadataSource_c439fbf6 NVARCHAR(20)
SET
  @ID_c439fbf6 = '43F1968A-DF5A-4A8C-812C-867EC7FF2967'
SET
  @IntegrationObjectID_c439fbf6 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_c439fbf6 = N'keepSorted'
SET
  @DisplayName_c439fbf6 = N'Keep Sorted'
SET
  @Description_c439fbf6 = N'Whether values are kept alphabetically sorted.'
SET
  @Type_c439fbf6 = N'boolean'
SET
  @AllowsNull_c439fbf6 = 1
SET
  @IsPrimaryKey_c439fbf6 = 0
SET
  @IsUniqueKey_c439fbf6 = 0
SET
  @IsReadOnly_c439fbf6 = 1
SET
  @IsRequired_c439fbf6 = 0
SET
  @Sequence_c439fbf6 = 7
SET
  @Status_c439fbf6 = N'Active'
SET
  @IsCustom_c439fbf6 = 0
SET
  @MetadataSource_c439fbf6 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c439fbf6,
  @IntegrationObjectID = @IntegrationObjectID_c439fbf6,
  @Name = @Name_c439fbf6,
  @DisplayName = @DisplayName_c439fbf6,
  @Description = @Description_c439fbf6,
  @Category = @Category_c439fbf6,
  @Category_Clear = 1,
  @Type = @Type_c439fbf6,
  @Length = @Length_c439fbf6,
  @Length_Clear = 1,
  @Precision = @Precision_c439fbf6,
  @Precision_Clear = 1,
  @Scale = @Scale_c439fbf6,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c439fbf6,
  @DefaultValue = @DefaultValue_c439fbf6,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c439fbf6,
  @IsUniqueKey = @IsUniqueKey_c439fbf6,
  @IsReadOnly = @IsReadOnly_c439fbf6,
  @IsRequired = @IsRequired_c439fbf6,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c439fbf6,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c439fbf6,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c439fbf6,
  @Configuration = @Configuration_c439fbf6,
  @Configuration_Clear = 1,
  @Status = @Status_c439fbf6,
  @IsCustom = @IsCustom_c439fbf6,
  @MetadataSource = @MetadataSource_c439fbf6;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5d1e5ea6 UNIQUEIDENTIFIER,
@IntegrationObjectID_5d1e5ea6 UNIQUEIDENTIFIER,
@Name_5d1e5ea6 NVARCHAR(255),
@DisplayName_5d1e5ea6 NVARCHAR(255),
@Description_5d1e5ea6 NVARCHAR(MAX),
@Category_5d1e5ea6 NVARCHAR(100),
@Type_5d1e5ea6 NVARCHAR(100),
@Length_5d1e5ea6 INT,
@Precision_5d1e5ea6 INT,
@Scale_5d1e5ea6 INT,
@AllowsNull_5d1e5ea6 BIT,
@DefaultValue_5d1e5ea6 NVARCHAR(255),
@IsPrimaryKey_5d1e5ea6 BIT,
@IsUniqueKey_5d1e5ea6 BIT,
@IsReadOnly_5d1e5ea6 BIT,
@IsRequired_5d1e5ea6 BIT,
@RelatedIntegrationObjectID_5d1e5ea6 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5d1e5ea6 NVARCHAR(255),
@Sequence_5d1e5ea6 INT,
@Configuration_5d1e5ea6 NVARCHAR(MAX),
@Status_5d1e5ea6 NVARCHAR(25),
@IsCustom_5d1e5ea6 BIT,
@MetadataSource_5d1e5ea6 NVARCHAR(20)
SET
  @ID_5d1e5ea6 = 'E891ECA4-66A6-45AD-B8BF-01BD7B9C1136'
SET
  @IntegrationObjectID_5d1e5ea6 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_5d1e5ea6 = N'useOnLevels'
SET
  @DisplayName_5d1e5ea6 = N'Use On Levels'
SET
  @Description_5d1e5ea6 = N'Whether this dimension is enabled on organization levels.'
SET
  @Type_5d1e5ea6 = N'boolean'
SET
  @AllowsNull_5d1e5ea6 = 1
SET
  @IsPrimaryKey_5d1e5ea6 = 0
SET
  @IsUniqueKey_5d1e5ea6 = 0
SET
  @IsReadOnly_5d1e5ea6 = 1
SET
  @IsRequired_5d1e5ea6 = 0
SET
  @Sequence_5d1e5ea6 = 8
SET
  @Status_5d1e5ea6 = N'Active'
SET
  @IsCustom_5d1e5ea6 = 0
SET
  @MetadataSource_5d1e5ea6 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5d1e5ea6,
  @IntegrationObjectID = @IntegrationObjectID_5d1e5ea6,
  @Name = @Name_5d1e5ea6,
  @DisplayName = @DisplayName_5d1e5ea6,
  @Description = @Description_5d1e5ea6,
  @Category = @Category_5d1e5ea6,
  @Category_Clear = 1,
  @Type = @Type_5d1e5ea6,
  @Length = @Length_5d1e5ea6,
  @Length_Clear = 1,
  @Precision = @Precision_5d1e5ea6,
  @Precision_Clear = 1,
  @Scale = @Scale_5d1e5ea6,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5d1e5ea6,
  @DefaultValue = @DefaultValue_5d1e5ea6,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5d1e5ea6,
  @IsUniqueKey = @IsUniqueKey_5d1e5ea6,
  @IsReadOnly = @IsReadOnly_5d1e5ea6,
  @IsRequired = @IsRequired_5d1e5ea6,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5d1e5ea6,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5d1e5ea6,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5d1e5ea6,
  @Configuration = @Configuration_5d1e5ea6,
  @Configuration_Clear = 1,
  @Status = @Status_5d1e5ea6,
  @IsCustom = @IsCustom_5d1e5ea6,
  @MetadataSource = @MetadataSource_5d1e5ea6;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_31a763e3 UNIQUEIDENTIFIER,
@IntegrationObjectID_31a763e3 UNIQUEIDENTIFIER,
@Name_31a763e3 NVARCHAR(255),
@DisplayName_31a763e3 NVARCHAR(255),
@Description_31a763e3 NVARCHAR(MAX),
@Category_31a763e3 NVARCHAR(100),
@Type_31a763e3 NVARCHAR(100),
@Length_31a763e3 INT,
@Precision_31a763e3 INT,
@Scale_31a763e3 INT,
@AllowsNull_31a763e3 BIT,
@DefaultValue_31a763e3 NVARCHAR(255),
@IsPrimaryKey_31a763e3 BIT,
@IsUniqueKey_31a763e3 BIT,
@IsReadOnly_31a763e3 BIT,
@IsRequired_31a763e3 BIT,
@RelatedIntegrationObjectID_31a763e3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_31a763e3 NVARCHAR(255),
@Sequence_31a763e3 INT,
@Configuration_31a763e3 NVARCHAR(MAX),
@Status_31a763e3 NVARCHAR(25),
@IsCustom_31a763e3 BIT,
@MetadataSource_31a763e3 NVARCHAR(20)
SET
  @ID_31a763e3 = '17A52B92-0D5D-45B3-834B-CED31C25C6DD'
SET
  @IntegrationObjectID_31a763e3 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @Name_31a763e3 = N'seqNo'
SET
  @DisplayName_31a763e3 = N'Sequence Number'
SET
  @Description_31a763e3 = N'Dimension display sequence number.'
SET
  @Type_31a763e3 = N'nvarchar'
SET
  @Length_31a763e3 = 64
SET
  @AllowsNull_31a763e3 = 1
SET
  @IsPrimaryKey_31a763e3 = 0
SET
  @IsUniqueKey_31a763e3 = 0
SET
  @IsReadOnly_31a763e3 = 1
SET
  @IsRequired_31a763e3 = 0
SET
  @Sequence_31a763e3 = 9
SET
  @Status_31a763e3 = N'Active'
SET
  @IsCustom_31a763e3 = 0
SET
  @MetadataSource_31a763e3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_31a763e3,
  @IntegrationObjectID = @IntegrationObjectID_31a763e3,
  @Name = @Name_31a763e3,
  @DisplayName = @DisplayName_31a763e3,
  @Description = @Description_31a763e3,
  @Category = @Category_31a763e3,
  @Category_Clear = 1,
  @Type = @Type_31a763e3,
  @Length = @Length_31a763e3,
  @Precision = @Precision_31a763e3,
  @Precision_Clear = 1,
  @Scale = @Scale_31a763e3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_31a763e3,
  @DefaultValue = @DefaultValue_31a763e3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_31a763e3,
  @IsUniqueKey = @IsUniqueKey_31a763e3,
  @IsReadOnly = @IsReadOnly_31a763e3,
  @IsRequired = @IsRequired_31a763e3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_31a763e3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_31a763e3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_31a763e3,
  @Configuration = @Configuration_31a763e3,
  @Configuration_Clear = 1,
  @Status = @Status_31a763e3,
  @IsCustom = @IsCustom_31a763e3,
  @MetadataSource = @MetadataSource_31a763e3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_bfd3ac2a UNIQUEIDENTIFIER,
@IntegrationObjectID_bfd3ac2a UNIQUEIDENTIFIER,
@Name_bfd3ac2a NVARCHAR(255),
@DisplayName_bfd3ac2a NVARCHAR(255),
@Description_bfd3ac2a NVARCHAR(MAX),
@Category_bfd3ac2a NVARCHAR(100),
@Type_bfd3ac2a NVARCHAR(100),
@Length_bfd3ac2a INT,
@Precision_bfd3ac2a INT,
@Scale_bfd3ac2a INT,
@AllowsNull_bfd3ac2a BIT,
@DefaultValue_bfd3ac2a NVARCHAR(255),
@IsPrimaryKey_bfd3ac2a BIT,
@IsUniqueKey_bfd3ac2a BIT,
@IsReadOnly_bfd3ac2a BIT,
@IsRequired_bfd3ac2a BIT,
@RelatedIntegrationObjectID_bfd3ac2a UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_bfd3ac2a NVARCHAR(255),
@Sequence_bfd3ac2a INT,
@Configuration_bfd3ac2a NVARCHAR(MAX),
@Status_bfd3ac2a NVARCHAR(25),
@IsCustom_bfd3ac2a BIT,
@MetadataSource_bfd3ac2a NVARCHAR(20)
SET
  @ID_bfd3ac2a = '250D541C-B557-4B9F-A663-645D0FA4608B'
SET
  @IntegrationObjectID_bfd3ac2a = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @Name_bfd3ac2a = N'id'
SET
  @DisplayName_bfd3ac2a = N'ID'
SET
  @Description_bfd3ac2a = N'Internal Adaptive dimension value ID.'
SET
  @Type_bfd3ac2a = N'nvarchar'
SET
  @Length_bfd3ac2a = 64
SET
  @AllowsNull_bfd3ac2a = 0
SET
  @IsPrimaryKey_bfd3ac2a = 1
SET
  @IsUniqueKey_bfd3ac2a = 1
SET
  @IsReadOnly_bfd3ac2a = 1
SET
  @IsRequired_bfd3ac2a = 1
SET
  @Sequence_bfd3ac2a = 1
SET
  @Status_bfd3ac2a = N'Active'
SET
  @IsCustom_bfd3ac2a = 0
SET
  @MetadataSource_bfd3ac2a = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_bfd3ac2a,
  @IntegrationObjectID = @IntegrationObjectID_bfd3ac2a,
  @Name = @Name_bfd3ac2a,
  @DisplayName = @DisplayName_bfd3ac2a,
  @Description = @Description_bfd3ac2a,
  @Category = @Category_bfd3ac2a,
  @Category_Clear = 1,
  @Type = @Type_bfd3ac2a,
  @Length = @Length_bfd3ac2a,
  @Precision = @Precision_bfd3ac2a,
  @Precision_Clear = 1,
  @Scale = @Scale_bfd3ac2a,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_bfd3ac2a,
  @DefaultValue = @DefaultValue_bfd3ac2a,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_bfd3ac2a,
  @IsUniqueKey = @IsUniqueKey_bfd3ac2a,
  @IsReadOnly = @IsReadOnly_bfd3ac2a,
  @IsRequired = @IsRequired_bfd3ac2a,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_bfd3ac2a,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_bfd3ac2a,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_bfd3ac2a,
  @Configuration = @Configuration_bfd3ac2a,
  @Configuration_Clear = 1,
  @Status = @Status_bfd3ac2a,
  @IsCustom = @IsCustom_bfd3ac2a,
  @MetadataSource = @MetadataSource_bfd3ac2a;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_25c6c9d8 UNIQUEIDENTIFIER,
@IntegrationObjectID_25c6c9d8 UNIQUEIDENTIFIER,
@Name_25c6c9d8 NVARCHAR(255),
@DisplayName_25c6c9d8 NVARCHAR(255),
@Description_25c6c9d8 NVARCHAR(MAX),
@Category_25c6c9d8 NVARCHAR(100),
@Type_25c6c9d8 NVARCHAR(100),
@Length_25c6c9d8 INT,
@Precision_25c6c9d8 INT,
@Scale_25c6c9d8 INT,
@AllowsNull_25c6c9d8 BIT,
@DefaultValue_25c6c9d8 NVARCHAR(255),
@IsPrimaryKey_25c6c9d8 BIT,
@IsUniqueKey_25c6c9d8 BIT,
@IsReadOnly_25c6c9d8 BIT,
@IsRequired_25c6c9d8 BIT,
@RelatedIntegrationObjectID_25c6c9d8 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_25c6c9d8 NVARCHAR(255),
@Sequence_25c6c9d8 INT,
@Configuration_25c6c9d8 NVARCHAR(MAX),
@Status_25c6c9d8 NVARCHAR(25),
@IsCustom_25c6c9d8 BIT,
@MetadataSource_25c6c9d8 NVARCHAR(20)
SET
  @ID_25c6c9d8 = 'E602BDF0-E281-4CA9-B891-C01FE4BA6912'
SET
  @IntegrationObjectID_25c6c9d8 = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @Name_25c6c9d8 = N'dimensionId'
SET
  @DisplayName_25c6c9d8 = N'Dimension ID'
SET
  @Description_25c6c9d8 = N'Parent dimension definition ID.'
SET
  @Type_25c6c9d8 = N'nvarchar'
SET
  @Length_25c6c9d8 = 64
SET
  @AllowsNull_25c6c9d8 = 1
SET
  @IsPrimaryKey_25c6c9d8 = 0
SET
  @IsUniqueKey_25c6c9d8 = 0
SET
  @IsReadOnly_25c6c9d8 = 1
SET
  @IsRequired_25c6c9d8 = 0
SET
  @RelatedIntegrationObjectID_25c6c9d8 = 'CF038753-A8D6-4597-92BE-232711DF50AD'
SET
  @RelatedIntegrationObjectFieldName_25c6c9d8 = N'id'
SET
  @Sequence_25c6c9d8 = 2
SET
  @Status_25c6c9d8 = N'Active'
SET
  @IsCustom_25c6c9d8 = 0
SET
  @MetadataSource_25c6c9d8 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_25c6c9d8,
  @IntegrationObjectID = @IntegrationObjectID_25c6c9d8,
  @Name = @Name_25c6c9d8,
  @DisplayName = @DisplayName_25c6c9d8,
  @Description = @Description_25c6c9d8,
  @Category = @Category_25c6c9d8,
  @Category_Clear = 1,
  @Type = @Type_25c6c9d8,
  @Length = @Length_25c6c9d8,
  @Precision = @Precision_25c6c9d8,
  @Precision_Clear = 1,
  @Scale = @Scale_25c6c9d8,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_25c6c9d8,
  @DefaultValue = @DefaultValue_25c6c9d8,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_25c6c9d8,
  @IsUniqueKey = @IsUniqueKey_25c6c9d8,
  @IsReadOnly = @IsReadOnly_25c6c9d8,
  @IsRequired = @IsRequired_25c6c9d8,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_25c6c9d8,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_25c6c9d8,
  @Sequence = @Sequence_25c6c9d8,
  @Configuration = @Configuration_25c6c9d8,
  @Configuration_Clear = 1,
  @Status = @Status_25c6c9d8,
  @IsCustom = @IsCustom_25c6c9d8,
  @MetadataSource = @MetadataSource_25c6c9d8;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_4c614e8d UNIQUEIDENTIFIER,
@IntegrationObjectID_4c614e8d UNIQUEIDENTIFIER,
@Name_4c614e8d NVARCHAR(255),
@DisplayName_4c614e8d NVARCHAR(255),
@Description_4c614e8d NVARCHAR(MAX),
@Category_4c614e8d NVARCHAR(100),
@Type_4c614e8d NVARCHAR(100),
@Length_4c614e8d INT,
@Precision_4c614e8d INT,
@Scale_4c614e8d INT,
@AllowsNull_4c614e8d BIT,
@DefaultValue_4c614e8d NVARCHAR(255),
@IsPrimaryKey_4c614e8d BIT,
@IsUniqueKey_4c614e8d BIT,
@IsReadOnly_4c614e8d BIT,
@IsRequired_4c614e8d BIT,
@RelatedIntegrationObjectID_4c614e8d UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_4c614e8d NVARCHAR(255),
@Sequence_4c614e8d INT,
@Configuration_4c614e8d NVARCHAR(MAX),
@Status_4c614e8d NVARCHAR(25),
@IsCustom_4c614e8d BIT,
@MetadataSource_4c614e8d NVARCHAR(20)
SET
  @ID_4c614e8d = 'BF97772D-74B7-4494-8324-8436443BAE58'
SET
  @IntegrationObjectID_4c614e8d = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @Name_4c614e8d = N'parentId'
SET
  @DisplayName_4c614e8d = N'Parent ID'
SET
  @Description_4c614e8d = N'Parent dimension value ID when nested.'
SET
  @Type_4c614e8d = N'nvarchar'
SET
  @Length_4c614e8d = 64
SET
  @AllowsNull_4c614e8d = 1
SET
  @IsPrimaryKey_4c614e8d = 0
SET
  @IsUniqueKey_4c614e8d = 0
SET
  @IsReadOnly_4c614e8d = 1
SET
  @IsRequired_4c614e8d = 0
SET
  @Sequence_4c614e8d = 3
SET
  @Status_4c614e8d = N'Active'
SET
  @IsCustom_4c614e8d = 0
SET
  @MetadataSource_4c614e8d = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_4c614e8d,
  @IntegrationObjectID = @IntegrationObjectID_4c614e8d,
  @Name = @Name_4c614e8d,
  @DisplayName = @DisplayName_4c614e8d,
  @Description = @Description_4c614e8d,
  @Category = @Category_4c614e8d,
  @Category_Clear = 1,
  @Type = @Type_4c614e8d,
  @Length = @Length_4c614e8d,
  @Precision = @Precision_4c614e8d,
  @Precision_Clear = 1,
  @Scale = @Scale_4c614e8d,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_4c614e8d,
  @DefaultValue = @DefaultValue_4c614e8d,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_4c614e8d,
  @IsUniqueKey = @IsUniqueKey_4c614e8d,
  @IsReadOnly = @IsReadOnly_4c614e8d,
  @IsRequired = @IsRequired_4c614e8d,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_4c614e8d,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_4c614e8d,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_4c614e8d,
  @Configuration = @Configuration_4c614e8d,
  @Configuration_Clear = 1,
  @Status = @Status_4c614e8d,
  @IsCustom = @IsCustom_4c614e8d,
  @MetadataSource = @MetadataSource_4c614e8d;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5fc3307b UNIQUEIDENTIFIER,
@IntegrationObjectID_5fc3307b UNIQUEIDENTIFIER,
@Name_5fc3307b NVARCHAR(255),
@DisplayName_5fc3307b NVARCHAR(255),
@Description_5fc3307b NVARCHAR(MAX),
@Category_5fc3307b NVARCHAR(100),
@Type_5fc3307b NVARCHAR(100),
@Length_5fc3307b INT,
@Precision_5fc3307b INT,
@Scale_5fc3307b INT,
@AllowsNull_5fc3307b BIT,
@DefaultValue_5fc3307b NVARCHAR(255),
@IsPrimaryKey_5fc3307b BIT,
@IsUniqueKey_5fc3307b BIT,
@IsReadOnly_5fc3307b BIT,
@IsRequired_5fc3307b BIT,
@RelatedIntegrationObjectID_5fc3307b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5fc3307b NVARCHAR(255),
@Sequence_5fc3307b INT,
@Configuration_5fc3307b NVARCHAR(MAX),
@Status_5fc3307b NVARCHAR(25),
@IsCustom_5fc3307b BIT,
@MetadataSource_5fc3307b NVARCHAR(20)
SET
  @ID_5fc3307b = '3DD3A915-0E22-472E-9382-8C83AD65F0A2'
SET
  @IntegrationObjectID_5fc3307b = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @Name_5fc3307b = N'name'
SET
  @DisplayName_5fc3307b = N'Name'
SET
  @Description_5fc3307b = N'Dimension value name.'
SET
  @Type_5fc3307b = N'nvarchar'
SET
  @Length_5fc3307b = 255
SET
  @AllowsNull_5fc3307b = 1
SET
  @IsPrimaryKey_5fc3307b = 0
SET
  @IsUniqueKey_5fc3307b = 0
SET
  @IsReadOnly_5fc3307b = 1
SET
  @IsRequired_5fc3307b = 0
SET
  @Sequence_5fc3307b = 4
SET
  @Status_5fc3307b = N'Active'
SET
  @IsCustom_5fc3307b = 0
SET
  @MetadataSource_5fc3307b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5fc3307b,
  @IntegrationObjectID = @IntegrationObjectID_5fc3307b,
  @Name = @Name_5fc3307b,
  @DisplayName = @DisplayName_5fc3307b,
  @Description = @Description_5fc3307b,
  @Category = @Category_5fc3307b,
  @Category_Clear = 1,
  @Type = @Type_5fc3307b,
  @Length = @Length_5fc3307b,
  @Precision = @Precision_5fc3307b,
  @Precision_Clear = 1,
  @Scale = @Scale_5fc3307b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5fc3307b,
  @DefaultValue = @DefaultValue_5fc3307b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5fc3307b,
  @IsUniqueKey = @IsUniqueKey_5fc3307b,
  @IsReadOnly = @IsReadOnly_5fc3307b,
  @IsRequired = @IsRequired_5fc3307b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5fc3307b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5fc3307b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5fc3307b,
  @Configuration = @Configuration_5fc3307b,
  @Configuration_Clear = 1,
  @Status = @Status_5fc3307b,
  @IsCustom = @IsCustom_5fc3307b,
  @MetadataSource = @MetadataSource_5fc3307b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c7cf5e9d UNIQUEIDENTIFIER,
@IntegrationObjectID_c7cf5e9d UNIQUEIDENTIFIER,
@Name_c7cf5e9d NVARCHAR(255),
@DisplayName_c7cf5e9d NVARCHAR(255),
@Description_c7cf5e9d NVARCHAR(MAX),
@Category_c7cf5e9d NVARCHAR(100),
@Type_c7cf5e9d NVARCHAR(100),
@Length_c7cf5e9d INT,
@Precision_c7cf5e9d INT,
@Scale_c7cf5e9d INT,
@AllowsNull_c7cf5e9d BIT,
@DefaultValue_c7cf5e9d NVARCHAR(255),
@IsPrimaryKey_c7cf5e9d BIT,
@IsUniqueKey_c7cf5e9d BIT,
@IsReadOnly_c7cf5e9d BIT,
@IsRequired_c7cf5e9d BIT,
@RelatedIntegrationObjectID_c7cf5e9d UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c7cf5e9d NVARCHAR(255),
@Sequence_c7cf5e9d INT,
@Configuration_c7cf5e9d NVARCHAR(MAX),
@Status_c7cf5e9d NVARCHAR(25),
@IsCustom_c7cf5e9d BIT,
@MetadataSource_c7cf5e9d NVARCHAR(20)
SET
  @ID_c7cf5e9d = '502F83B3-7D3C-4FD8-957E-14AA3D925BB8'
SET
  @IntegrationObjectID_c7cf5e9d = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @Name_c7cf5e9d = N'shortName'
SET
  @DisplayName_c7cf5e9d = N'Short Name'
SET
  @Description_c7cf5e9d = N'Abbreviated dimension value name.'
SET
  @Type_c7cf5e9d = N'nvarchar'
SET
  @Length_c7cf5e9d = 128
SET
  @AllowsNull_c7cf5e9d = 1
SET
  @IsPrimaryKey_c7cf5e9d = 0
SET
  @IsUniqueKey_c7cf5e9d = 0
SET
  @IsReadOnly_c7cf5e9d = 1
SET
  @IsRequired_c7cf5e9d = 0
SET
  @Sequence_c7cf5e9d = 5
SET
  @Status_c7cf5e9d = N'Active'
SET
  @IsCustom_c7cf5e9d = 0
SET
  @MetadataSource_c7cf5e9d = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c7cf5e9d,
  @IntegrationObjectID = @IntegrationObjectID_c7cf5e9d,
  @Name = @Name_c7cf5e9d,
  @DisplayName = @DisplayName_c7cf5e9d,
  @Description = @Description_c7cf5e9d,
  @Category = @Category_c7cf5e9d,
  @Category_Clear = 1,
  @Type = @Type_c7cf5e9d,
  @Length = @Length_c7cf5e9d,
  @Precision = @Precision_c7cf5e9d,
  @Precision_Clear = 1,
  @Scale = @Scale_c7cf5e9d,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c7cf5e9d,
  @DefaultValue = @DefaultValue_c7cf5e9d,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c7cf5e9d,
  @IsUniqueKey = @IsUniqueKey_c7cf5e9d,
  @IsReadOnly = @IsReadOnly_c7cf5e9d,
  @IsRequired = @IsRequired_c7cf5e9d,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c7cf5e9d,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c7cf5e9d,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c7cf5e9d,
  @Configuration = @Configuration_c7cf5e9d,
  @Configuration_Clear = 1,
  @Status = @Status_c7cf5e9d,
  @IsCustom = @IsCustom_c7cf5e9d,
  @MetadataSource = @MetadataSource_c7cf5e9d;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_24b59ca8 UNIQUEIDENTIFIER,
@IntegrationObjectID_24b59ca8 UNIQUEIDENTIFIER,
@Name_24b59ca8 NVARCHAR(255),
@DisplayName_24b59ca8 NVARCHAR(255),
@Description_24b59ca8 NVARCHAR(MAX),
@Category_24b59ca8 NVARCHAR(100),
@Type_24b59ca8 NVARCHAR(100),
@Length_24b59ca8 INT,
@Precision_24b59ca8 INT,
@Scale_24b59ca8 INT,
@AllowsNull_24b59ca8 BIT,
@DefaultValue_24b59ca8 NVARCHAR(255),
@IsPrimaryKey_24b59ca8 BIT,
@IsUniqueKey_24b59ca8 BIT,
@IsReadOnly_24b59ca8 BIT,
@IsRequired_24b59ca8 BIT,
@RelatedIntegrationObjectID_24b59ca8 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_24b59ca8 NVARCHAR(255),
@Sequence_24b59ca8 INT,
@Configuration_24b59ca8 NVARCHAR(MAX),
@Status_24b59ca8 NVARCHAR(25),
@IsCustom_24b59ca8 BIT,
@MetadataSource_24b59ca8 NVARCHAR(20)
SET
  @ID_24b59ca8 = '79E9288B-6CE5-4833-B905-4E33CB0B4FBF'
SET
  @IntegrationObjectID_24b59ca8 = '1E5C3003-5CD4-4E2F-B700-D850B82850AE'
SET
  @Name_24b59ca8 = N'description'
SET
  @DisplayName_24b59ca8 = N'Description'
SET
  @Description_24b59ca8 = N'Dimension value description text.'
SET
  @Type_24b59ca8 = N'nvarchar'
SET
  @Length_24b59ca8 = 4000
SET
  @AllowsNull_24b59ca8 = 1
SET
  @IsPrimaryKey_24b59ca8 = 0
SET
  @IsUniqueKey_24b59ca8 = 0
SET
  @IsReadOnly_24b59ca8 = 1
SET
  @IsRequired_24b59ca8 = 0
SET
  @Sequence_24b59ca8 = 6
SET
  @Status_24b59ca8 = N'Active'
SET
  @IsCustom_24b59ca8 = 0
SET
  @MetadataSource_24b59ca8 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_24b59ca8,
  @IntegrationObjectID = @IntegrationObjectID_24b59ca8,
  @Name = @Name_24b59ca8,
  @DisplayName = @DisplayName_24b59ca8,
  @Description = @Description_24b59ca8,
  @Category = @Category_24b59ca8,
  @Category_Clear = 1,
  @Type = @Type_24b59ca8,
  @Length = @Length_24b59ca8,
  @Precision = @Precision_24b59ca8,
  @Precision_Clear = 1,
  @Scale = @Scale_24b59ca8,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_24b59ca8,
  @DefaultValue = @DefaultValue_24b59ca8,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_24b59ca8,
  @IsUniqueKey = @IsUniqueKey_24b59ca8,
  @IsReadOnly = @IsReadOnly_24b59ca8,
  @IsRequired = @IsRequired_24b59ca8,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_24b59ca8,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_24b59ca8,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_24b59ca8,
  @Configuration = @Configuration_24b59ca8,
  @Configuration_Clear = 1,
  @Status = @Status_24b59ca8,
  @IsCustom = @IsCustom_24b59ca8,
  @MetadataSource = @MetadataSource_24b59ca8;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e2bfb6a6 UNIQUEIDENTIFIER,
@IntegrationObjectID_e2bfb6a6 UNIQUEIDENTIFIER,
@Name_e2bfb6a6 NVARCHAR(255),
@DisplayName_e2bfb6a6 NVARCHAR(255),
@Description_e2bfb6a6 NVARCHAR(MAX),
@Category_e2bfb6a6 NVARCHAR(100),
@Type_e2bfb6a6 NVARCHAR(100),
@Length_e2bfb6a6 INT,
@Precision_e2bfb6a6 INT,
@Scale_e2bfb6a6 INT,
@AllowsNull_e2bfb6a6 BIT,
@DefaultValue_e2bfb6a6 NVARCHAR(255),
@IsPrimaryKey_e2bfb6a6 BIT,
@IsUniqueKey_e2bfb6a6 BIT,
@IsReadOnly_e2bfb6a6 BIT,
@IsRequired_e2bfb6a6 BIT,
@RelatedIntegrationObjectID_e2bfb6a6 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e2bfb6a6 NVARCHAR(255),
@Sequence_e2bfb6a6 INT,
@Configuration_e2bfb6a6 NVARCHAR(MAX),
@Status_e2bfb6a6 NVARCHAR(25),
@IsCustom_e2bfb6a6 BIT,
@MetadataSource_e2bfb6a6 NVARCHAR(20)
SET
  @ID_e2bfb6a6 = '1582CA58-D3BA-4EA3-AEFE-93335B01F784'
SET
  @IntegrationObjectID_e2bfb6a6 = 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B'
SET
  @Name_e2bfb6a6 = N'id'
SET
  @DisplayName_e2bfb6a6 = N'ID'
SET
  @Description_e2bfb6a6 = N'Internal dimension family ID.'
SET
  @Type_e2bfb6a6 = N'nvarchar'
SET
  @Length_e2bfb6a6 = 64
SET
  @AllowsNull_e2bfb6a6 = 0
SET
  @IsPrimaryKey_e2bfb6a6 = 1
SET
  @IsUniqueKey_e2bfb6a6 = 1
SET
  @IsReadOnly_e2bfb6a6 = 1
SET
  @IsRequired_e2bfb6a6 = 1
SET
  @Sequence_e2bfb6a6 = 1
SET
  @Status_e2bfb6a6 = N'Active'
SET
  @IsCustom_e2bfb6a6 = 0
SET
  @MetadataSource_e2bfb6a6 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e2bfb6a6,
  @IntegrationObjectID = @IntegrationObjectID_e2bfb6a6,
  @Name = @Name_e2bfb6a6,
  @DisplayName = @DisplayName_e2bfb6a6,
  @Description = @Description_e2bfb6a6,
  @Category = @Category_e2bfb6a6,
  @Category_Clear = 1,
  @Type = @Type_e2bfb6a6,
  @Length = @Length_e2bfb6a6,
  @Precision = @Precision_e2bfb6a6,
  @Precision_Clear = 1,
  @Scale = @Scale_e2bfb6a6,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e2bfb6a6,
  @DefaultValue = @DefaultValue_e2bfb6a6,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e2bfb6a6,
  @IsUniqueKey = @IsUniqueKey_e2bfb6a6,
  @IsReadOnly = @IsReadOnly_e2bfb6a6,
  @IsRequired = @IsRequired_e2bfb6a6,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e2bfb6a6,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e2bfb6a6,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e2bfb6a6,
  @Configuration = @Configuration_e2bfb6a6,
  @Configuration_Clear = 1,
  @Status = @Status_e2bfb6a6,
  @IsCustom = @IsCustom_e2bfb6a6,
  @MetadataSource = @MetadataSource_e2bfb6a6;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_9f735fcd UNIQUEIDENTIFIER,
@IntegrationObjectID_9f735fcd UNIQUEIDENTIFIER,
@Name_9f735fcd NVARCHAR(255),
@DisplayName_9f735fcd NVARCHAR(255),
@Description_9f735fcd NVARCHAR(MAX),
@Category_9f735fcd NVARCHAR(100),
@Type_9f735fcd NVARCHAR(100),
@Length_9f735fcd INT,
@Precision_9f735fcd INT,
@Scale_9f735fcd INT,
@AllowsNull_9f735fcd BIT,
@DefaultValue_9f735fcd NVARCHAR(255),
@IsPrimaryKey_9f735fcd BIT,
@IsUniqueKey_9f735fcd BIT,
@IsReadOnly_9f735fcd BIT,
@IsRequired_9f735fcd BIT,
@RelatedIntegrationObjectID_9f735fcd UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_9f735fcd NVARCHAR(255),
@Sequence_9f735fcd INT,
@Configuration_9f735fcd NVARCHAR(MAX),
@Status_9f735fcd NVARCHAR(25),
@IsCustom_9f735fcd BIT,
@MetadataSource_9f735fcd NVARCHAR(20)
SET
  @ID_9f735fcd = '271DBE78-D6AC-47FC-9B3C-E6D7B8DFD7C0'
SET
  @IntegrationObjectID_9f735fcd = 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B'
SET
  @Name_9f735fcd = N'name'
SET
  @DisplayName_9f735fcd = N'Name'
SET
  @Description_9f735fcd = N'Dimension family name.'
SET
  @Type_9f735fcd = N'nvarchar'
SET
  @Length_9f735fcd = 255
SET
  @AllowsNull_9f735fcd = 1
SET
  @IsPrimaryKey_9f735fcd = 0
SET
  @IsUniqueKey_9f735fcd = 0
SET
  @IsReadOnly_9f735fcd = 1
SET
  @IsRequired_9f735fcd = 0
SET
  @Sequence_9f735fcd = 2
SET
  @Status_9f735fcd = N'Active'
SET
  @IsCustom_9f735fcd = 0
SET
  @MetadataSource_9f735fcd = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_9f735fcd,
  @IntegrationObjectID = @IntegrationObjectID_9f735fcd,
  @Name = @Name_9f735fcd,
  @DisplayName = @DisplayName_9f735fcd,
  @Description = @Description_9f735fcd,
  @Category = @Category_9f735fcd,
  @Category_Clear = 1,
  @Type = @Type_9f735fcd,
  @Length = @Length_9f735fcd,
  @Precision = @Precision_9f735fcd,
  @Precision_Clear = 1,
  @Scale = @Scale_9f735fcd,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_9f735fcd,
  @DefaultValue = @DefaultValue_9f735fcd,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_9f735fcd,
  @IsUniqueKey = @IsUniqueKey_9f735fcd,
  @IsReadOnly = @IsReadOnly_9f735fcd,
  @IsRequired = @IsRequired_9f735fcd,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_9f735fcd,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_9f735fcd,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_9f735fcd,
  @Configuration = @Configuration_9f735fcd,
  @Configuration_Clear = 1,
  @Status = @Status_9f735fcd,
  @IsCustom = @IsCustom_9f735fcd,
  @MetadataSource = @MetadataSource_9f735fcd;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f6cad6d6 UNIQUEIDENTIFIER,
@IntegrationObjectID_f6cad6d6 UNIQUEIDENTIFIER,
@Name_f6cad6d6 NVARCHAR(255),
@DisplayName_f6cad6d6 NVARCHAR(255),
@Description_f6cad6d6 NVARCHAR(MAX),
@Category_f6cad6d6 NVARCHAR(100),
@Type_f6cad6d6 NVARCHAR(100),
@Length_f6cad6d6 INT,
@Precision_f6cad6d6 INT,
@Scale_f6cad6d6 INT,
@AllowsNull_f6cad6d6 BIT,
@DefaultValue_f6cad6d6 NVARCHAR(255),
@IsPrimaryKey_f6cad6d6 BIT,
@IsUniqueKey_f6cad6d6 BIT,
@IsReadOnly_f6cad6d6 BIT,
@IsRequired_f6cad6d6 BIT,
@RelatedIntegrationObjectID_f6cad6d6 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f6cad6d6 NVARCHAR(255),
@Sequence_f6cad6d6 INT,
@Configuration_f6cad6d6 NVARCHAR(MAX),
@Status_f6cad6d6 NVARCHAR(25),
@IsCustom_f6cad6d6 BIT,
@MetadataSource_f6cad6d6 NVARCHAR(20)
SET
  @ID_f6cad6d6 = '8FAFF328-2323-493E-82EC-D497B3FADFB4'
SET
  @IntegrationObjectID_f6cad6d6 = 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B'
SET
  @Name_f6cad6d6 = N'accounts'
SET
  @DisplayName_f6cad6d6 = N'Accounts'
SET
  @Description_f6cad6d6 = N'Account IDs or codes assigned to this family.'
SET
  @Type_f6cad6d6 = N'nvarchar'
SET
  @Length_f6cad6d6 = 4000
SET
  @AllowsNull_f6cad6d6 = 1
SET
  @IsPrimaryKey_f6cad6d6 = 0
SET
  @IsUniqueKey_f6cad6d6 = 0
SET
  @IsReadOnly_f6cad6d6 = 1
SET
  @IsRequired_f6cad6d6 = 0
SET
  @Sequence_f6cad6d6 = 3
SET
  @Status_f6cad6d6 = N'Active'
SET
  @IsCustom_f6cad6d6 = 0
SET
  @MetadataSource_f6cad6d6 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f6cad6d6,
  @IntegrationObjectID = @IntegrationObjectID_f6cad6d6,
  @Name = @Name_f6cad6d6,
  @DisplayName = @DisplayName_f6cad6d6,
  @Description = @Description_f6cad6d6,
  @Category = @Category_f6cad6d6,
  @Category_Clear = 1,
  @Type = @Type_f6cad6d6,
  @Length = @Length_f6cad6d6,
  @Precision = @Precision_f6cad6d6,
  @Precision_Clear = 1,
  @Scale = @Scale_f6cad6d6,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f6cad6d6,
  @DefaultValue = @DefaultValue_f6cad6d6,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f6cad6d6,
  @IsUniqueKey = @IsUniqueKey_f6cad6d6,
  @IsReadOnly = @IsReadOnly_f6cad6d6,
  @IsRequired = @IsRequired_f6cad6d6,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f6cad6d6,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f6cad6d6,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f6cad6d6,
  @Configuration = @Configuration_f6cad6d6,
  @Configuration_Clear = 1,
  @Status = @Status_f6cad6d6,
  @IsCustom = @IsCustom_f6cad6d6,
  @MetadataSource = @MetadataSource_f6cad6d6;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_ca2f94bb UNIQUEIDENTIFIER,
@IntegrationObjectID_ca2f94bb UNIQUEIDENTIFIER,
@Name_ca2f94bb NVARCHAR(255),
@DisplayName_ca2f94bb NVARCHAR(255),
@Description_ca2f94bb NVARCHAR(MAX),
@Category_ca2f94bb NVARCHAR(100),
@Type_ca2f94bb NVARCHAR(100),
@Length_ca2f94bb INT,
@Precision_ca2f94bb INT,
@Scale_ca2f94bb INT,
@AllowsNull_ca2f94bb BIT,
@DefaultValue_ca2f94bb NVARCHAR(255),
@IsPrimaryKey_ca2f94bb BIT,
@IsUniqueKey_ca2f94bb BIT,
@IsReadOnly_ca2f94bb BIT,
@IsRequired_ca2f94bb BIT,
@RelatedIntegrationObjectID_ca2f94bb UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_ca2f94bb NVARCHAR(255),
@Sequence_ca2f94bb INT,
@Configuration_ca2f94bb NVARCHAR(MAX),
@Status_ca2f94bb NVARCHAR(25),
@IsCustom_ca2f94bb BIT,
@MetadataSource_ca2f94bb NVARCHAR(20)
SET
  @ID_ca2f94bb = '3640B0D4-4A16-4391-AC36-8303ADDAC5CF'
SET
  @IntegrationObjectID_ca2f94bb = 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B'
SET
  @Name_ca2f94bb = N'dimensions'
SET
  @DisplayName_ca2f94bb = N'Dimensions'
SET
  @Description_ca2f94bb = N'Dimension IDs or codes assigned to this family.'
SET
  @Type_ca2f94bb = N'nvarchar'
SET
  @Length_ca2f94bb = 4000
SET
  @AllowsNull_ca2f94bb = 1
SET
  @IsPrimaryKey_ca2f94bb = 0
SET
  @IsUniqueKey_ca2f94bb = 0
SET
  @IsReadOnly_ca2f94bb = 1
SET
  @IsRequired_ca2f94bb = 0
SET
  @Sequence_ca2f94bb = 4
SET
  @Status_ca2f94bb = N'Active'
SET
  @IsCustom_ca2f94bb = 0
SET
  @MetadataSource_ca2f94bb = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_ca2f94bb,
  @IntegrationObjectID = @IntegrationObjectID_ca2f94bb,
  @Name = @Name_ca2f94bb,
  @DisplayName = @DisplayName_ca2f94bb,
  @Description = @Description_ca2f94bb,
  @Category = @Category_ca2f94bb,
  @Category_Clear = 1,
  @Type = @Type_ca2f94bb,
  @Length = @Length_ca2f94bb,
  @Precision = @Precision_ca2f94bb,
  @Precision_Clear = 1,
  @Scale = @Scale_ca2f94bb,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_ca2f94bb,
  @DefaultValue = @DefaultValue_ca2f94bb,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_ca2f94bb,
  @IsUniqueKey = @IsUniqueKey_ca2f94bb,
  @IsReadOnly = @IsReadOnly_ca2f94bb,
  @IsRequired = @IsRequired_ca2f94bb,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_ca2f94bb,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_ca2f94bb,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_ca2f94bb,
  @Configuration = @Configuration_ca2f94bb,
  @Configuration_Clear = 1,
  @Status = @Status_ca2f94bb,
  @IsCustom = @IsCustom_ca2f94bb,
  @MetadataSource = @MetadataSource_ca2f94bb;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_51406b90 UNIQUEIDENTIFIER,
@IntegrationObjectID_51406b90 UNIQUEIDENTIFIER,
@Name_51406b90 NVARCHAR(255),
@DisplayName_51406b90 NVARCHAR(255),
@Description_51406b90 NVARCHAR(MAX),
@Category_51406b90 NVARCHAR(100),
@Type_51406b90 NVARCHAR(100),
@Length_51406b90 INT,
@Precision_51406b90 INT,
@Scale_51406b90 INT,
@AllowsNull_51406b90 BIT,
@DefaultValue_51406b90 NVARCHAR(255),
@IsPrimaryKey_51406b90 BIT,
@IsUniqueKey_51406b90 BIT,
@IsReadOnly_51406b90 BIT,
@IsRequired_51406b90 BIT,
@RelatedIntegrationObjectID_51406b90 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_51406b90 NVARCHAR(255),
@Sequence_51406b90 INT,
@Configuration_51406b90 NVARCHAR(MAX),
@Status_51406b90 NVARCHAR(25),
@IsCustom_51406b90 BIT,
@MetadataSource_51406b90 NVARCHAR(20)
SET
  @ID_51406b90 = '80B83D09-AFCE-41FB-96C1-F0427BD74E43'
SET
  @IntegrationObjectID_51406b90 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_51406b90 = N'id'
SET
  @DisplayName_51406b90 = N'ID'
SET
  @Description_51406b90 = N'Internal Adaptive attribute ID.'
SET
  @Type_51406b90 = N'nvarchar'
SET
  @Length_51406b90 = 64
SET
  @AllowsNull_51406b90 = 0
SET
  @IsPrimaryKey_51406b90 = 1
SET
  @IsUniqueKey_51406b90 = 1
SET
  @IsReadOnly_51406b90 = 1
SET
  @IsRequired_51406b90 = 1
SET
  @Sequence_51406b90 = 1
SET
  @Status_51406b90 = N'Active'
SET
  @IsCustom_51406b90 = 0
SET
  @MetadataSource_51406b90 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_51406b90,
  @IntegrationObjectID = @IntegrationObjectID_51406b90,
  @Name = @Name_51406b90,
  @DisplayName = @DisplayName_51406b90,
  @Description = @Description_51406b90,
  @Category = @Category_51406b90,
  @Category_Clear = 1,
  @Type = @Type_51406b90,
  @Length = @Length_51406b90,
  @Precision = @Precision_51406b90,
  @Precision_Clear = 1,
  @Scale = @Scale_51406b90,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_51406b90,
  @DefaultValue = @DefaultValue_51406b90,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_51406b90,
  @IsUniqueKey = @IsUniqueKey_51406b90,
  @IsReadOnly = @IsReadOnly_51406b90,
  @IsRequired = @IsRequired_51406b90,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_51406b90,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_51406b90,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_51406b90,
  @Configuration = @Configuration_51406b90,
  @Configuration_Clear = 1,
  @Status = @Status_51406b90,
  @IsCustom = @IsCustom_51406b90,
  @MetadataSource = @MetadataSource_51406b90;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_310c9634 UNIQUEIDENTIFIER,
@IntegrationObjectID_310c9634 UNIQUEIDENTIFIER,
@Name_310c9634 NVARCHAR(255),
@DisplayName_310c9634 NVARCHAR(255),
@Description_310c9634 NVARCHAR(MAX),
@Category_310c9634 NVARCHAR(100),
@Type_310c9634 NVARCHAR(100),
@Length_310c9634 INT,
@Precision_310c9634 INT,
@Scale_310c9634 INT,
@AllowsNull_310c9634 BIT,
@DefaultValue_310c9634 NVARCHAR(255),
@IsPrimaryKey_310c9634 BIT,
@IsUniqueKey_310c9634 BIT,
@IsReadOnly_310c9634 BIT,
@IsRequired_310c9634 BIT,
@RelatedIntegrationObjectID_310c9634 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_310c9634 NVARCHAR(255),
@Sequence_310c9634 INT,
@Configuration_310c9634 NVARCHAR(MAX),
@Status_310c9634 NVARCHAR(25),
@IsCustom_310c9634 BIT,
@MetadataSource_310c9634 NVARCHAR(20)
SET
  @ID_310c9634 = '242A1A74-CAC6-4196-8FB4-6F41966A668D'
SET
  @IntegrationObjectID_310c9634 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_310c9634 = N'code'
SET
  @DisplayName_310c9634 = N'Code'
SET
  @Description_310c9634 = N'Attribute code identifier.'
SET
  @Type_310c9634 = N'nvarchar'
SET
  @Length_310c9634 = 128
SET
  @AllowsNull_310c9634 = 1
SET
  @IsPrimaryKey_310c9634 = 0
SET
  @IsUniqueKey_310c9634 = 0
SET
  @IsReadOnly_310c9634 = 1
SET
  @IsRequired_310c9634 = 0
SET
  @Sequence_310c9634 = 2
SET
  @Status_310c9634 = N'Active'
SET
  @IsCustom_310c9634 = 0
SET
  @MetadataSource_310c9634 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_310c9634,
  @IntegrationObjectID = @IntegrationObjectID_310c9634,
  @Name = @Name_310c9634,
  @DisplayName = @DisplayName_310c9634,
  @Description = @Description_310c9634,
  @Category = @Category_310c9634,
  @Category_Clear = 1,
  @Type = @Type_310c9634,
  @Length = @Length_310c9634,
  @Precision = @Precision_310c9634,
  @Precision_Clear = 1,
  @Scale = @Scale_310c9634,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_310c9634,
  @DefaultValue = @DefaultValue_310c9634,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_310c9634,
  @IsUniqueKey = @IsUniqueKey_310c9634,
  @IsReadOnly = @IsReadOnly_310c9634,
  @IsRequired = @IsRequired_310c9634,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_310c9634,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_310c9634,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_310c9634,
  @Configuration = @Configuration_310c9634,
  @Configuration_Clear = 1,
  @Status = @Status_310c9634,
  @IsCustom = @IsCustom_310c9634,
  @MetadataSource = @MetadataSource_310c9634;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_c324425a UNIQUEIDENTIFIER,
@IntegrationObjectID_c324425a UNIQUEIDENTIFIER,
@Name_c324425a NVARCHAR(255),
@DisplayName_c324425a NVARCHAR(255),
@Description_c324425a NVARCHAR(MAX),
@Category_c324425a NVARCHAR(100),
@Type_c324425a NVARCHAR(100),
@Length_c324425a INT,
@Precision_c324425a INT,
@Scale_c324425a INT,
@AllowsNull_c324425a BIT,
@DefaultValue_c324425a NVARCHAR(255),
@IsPrimaryKey_c324425a BIT,
@IsUniqueKey_c324425a BIT,
@IsReadOnly_c324425a BIT,
@IsRequired_c324425a BIT,
@RelatedIntegrationObjectID_c324425a UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c324425a NVARCHAR(255),
@Sequence_c324425a INT,
@Configuration_c324425a NVARCHAR(MAX),
@Status_c324425a NVARCHAR(25),
@IsCustom_c324425a BIT,
@MetadataSource_c324425a NVARCHAR(20)
SET
  @ID_c324425a = '0955D5D2-5B00-4AA5-9A26-97AEFE2E32E6'
SET
  @IntegrationObjectID_c324425a = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_c324425a = N'name'
SET
  @DisplayName_c324425a = N'Name'
SET
  @Description_c324425a = N'Attribute display name.'
SET
  @Type_c324425a = N'nvarchar'
SET
  @Length_c324425a = 255
SET
  @AllowsNull_c324425a = 1
SET
  @IsPrimaryKey_c324425a = 0
SET
  @IsUniqueKey_c324425a = 0
SET
  @IsReadOnly_c324425a = 1
SET
  @IsRequired_c324425a = 0
SET
  @Sequence_c324425a = 3
SET
  @Status_c324425a = N'Active'
SET
  @IsCustom_c324425a = 0
SET
  @MetadataSource_c324425a = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c324425a,
  @IntegrationObjectID = @IntegrationObjectID_c324425a,
  @Name = @Name_c324425a,
  @DisplayName = @DisplayName_c324425a,
  @Description = @Description_c324425a,
  @Category = @Category_c324425a,
  @Category_Clear = 1,
  @Type = @Type_c324425a,
  @Length = @Length_c324425a,
  @Precision = @Precision_c324425a,
  @Precision_Clear = 1,
  @Scale = @Scale_c324425a,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c324425a,
  @DefaultValue = @DefaultValue_c324425a,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c324425a,
  @IsUniqueKey = @IsUniqueKey_c324425a,
  @IsReadOnly = @IsReadOnly_c324425a,
  @IsRequired = @IsRequired_c324425a,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c324425a,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c324425a,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c324425a,
  @Configuration = @Configuration_c324425a,
  @Configuration_Clear = 1,
  @Status = @Status_c324425a,
  @IsCustom = @IsCustom_c324425a,
  @MetadataSource = @MetadataSource_c324425a;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_2c7949a7 UNIQUEIDENTIFIER,
@IntegrationObjectID_2c7949a7 UNIQUEIDENTIFIER,
@Name_2c7949a7 NVARCHAR(255),
@DisplayName_2c7949a7 NVARCHAR(255),
@Description_2c7949a7 NVARCHAR(MAX),
@Category_2c7949a7 NVARCHAR(100),
@Type_2c7949a7 NVARCHAR(100),
@Length_2c7949a7 INT,
@Precision_2c7949a7 INT,
@Scale_2c7949a7 INT,
@AllowsNull_2c7949a7 BIT,
@DefaultValue_2c7949a7 NVARCHAR(255),
@IsPrimaryKey_2c7949a7 BIT,
@IsUniqueKey_2c7949a7 BIT,
@IsReadOnly_2c7949a7 BIT,
@IsRequired_2c7949a7 BIT,
@RelatedIntegrationObjectID_2c7949a7 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_2c7949a7 NVARCHAR(255),
@Sequence_2c7949a7 INT,
@Configuration_2c7949a7 NVARCHAR(MAX),
@Status_2c7949a7 NVARCHAR(25),
@IsCustom_2c7949a7 BIT,
@MetadataSource_2c7949a7 NVARCHAR(20)
SET
  @ID_2c7949a7 = '2F7CDD63-9333-449D-AB94-F79EA8800AD4'
SET
  @IntegrationObjectID_2c7949a7 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_2c7949a7 = N'type'
SET
  @DisplayName_2c7949a7 = N'Type'
SET
  @Description_2c7949a7 = N'Target object type for this attribute (for example, LEVEL or ACCOUNT).'
SET
  @Type_2c7949a7 = N'nvarchar'
SET
  @Length_2c7949a7 = 64
SET
  @AllowsNull_2c7949a7 = 1
SET
  @IsPrimaryKey_2c7949a7 = 0
SET
  @IsUniqueKey_2c7949a7 = 0
SET
  @IsReadOnly_2c7949a7 = 1
SET
  @IsRequired_2c7949a7 = 0
SET
  @Sequence_2c7949a7 = 4
SET
  @Status_2c7949a7 = N'Active'
SET
  @IsCustom_2c7949a7 = 0
SET
  @MetadataSource_2c7949a7 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_2c7949a7,
  @IntegrationObjectID = @IntegrationObjectID_2c7949a7,
  @Name = @Name_2c7949a7,
  @DisplayName = @DisplayName_2c7949a7,
  @Description = @Description_2c7949a7,
  @Category = @Category_2c7949a7,
  @Category_Clear = 1,
  @Type = @Type_2c7949a7,
  @Length = @Length_2c7949a7,
  @Precision = @Precision_2c7949a7,
  @Precision_Clear = 1,
  @Scale = @Scale_2c7949a7,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_2c7949a7,
  @DefaultValue = @DefaultValue_2c7949a7,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_2c7949a7,
  @IsUniqueKey = @IsUniqueKey_2c7949a7,
  @IsReadOnly = @IsReadOnly_2c7949a7,
  @IsRequired = @IsRequired_2c7949a7,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_2c7949a7,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_2c7949a7,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_2c7949a7,
  @Configuration = @Configuration_2c7949a7,
  @Configuration_Clear = 1,
  @Status = @Status_2c7949a7,
  @IsCustom = @IsCustom_2c7949a7,
  @MetadataSource = @MetadataSource_2c7949a7;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_3f3c55e6 UNIQUEIDENTIFIER,
@IntegrationObjectID_3f3c55e6 UNIQUEIDENTIFIER,
@Name_3f3c55e6 NVARCHAR(255),
@DisplayName_3f3c55e6 NVARCHAR(255),
@Description_3f3c55e6 NVARCHAR(MAX),
@Category_3f3c55e6 NVARCHAR(100),
@Type_3f3c55e6 NVARCHAR(100),
@Length_3f3c55e6 INT,
@Precision_3f3c55e6 INT,
@Scale_3f3c55e6 INT,
@AllowsNull_3f3c55e6 BIT,
@DefaultValue_3f3c55e6 NVARCHAR(255),
@IsPrimaryKey_3f3c55e6 BIT,
@IsUniqueKey_3f3c55e6 BIT,
@IsReadOnly_3f3c55e6 BIT,
@IsRequired_3f3c55e6 BIT,
@RelatedIntegrationObjectID_3f3c55e6 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_3f3c55e6 NVARCHAR(255),
@Sequence_3f3c55e6 INT,
@Configuration_3f3c55e6 NVARCHAR(MAX),
@Status_3f3c55e6 NVARCHAR(25),
@IsCustom_3f3c55e6 BIT,
@MetadataSource_3f3c55e6 NVARCHAR(20)
SET
  @ID_3f3c55e6 = '6823CC3E-A7F4-4B34-80EB-C1F9E747EBFB'
SET
  @IntegrationObjectID_3f3c55e6 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_3f3c55e6 = N'autoCreate'
SET
  @DisplayName_3f3c55e6 = N'Auto Create'
SET
  @Description_3f3c55e6 = N'Whether missing values are auto-created on import.'
SET
  @Type_3f3c55e6 = N'boolean'
SET
  @AllowsNull_3f3c55e6 = 1
SET
  @IsPrimaryKey_3f3c55e6 = 0
SET
  @IsUniqueKey_3f3c55e6 = 0
SET
  @IsReadOnly_3f3c55e6 = 1
SET
  @IsRequired_3f3c55e6 = 0
SET
  @Sequence_3f3c55e6 = 5
SET
  @Status_3f3c55e6 = N'Active'
SET
  @IsCustom_3f3c55e6 = 0
SET
  @MetadataSource_3f3c55e6 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_3f3c55e6,
  @IntegrationObjectID = @IntegrationObjectID_3f3c55e6,
  @Name = @Name_3f3c55e6,
  @DisplayName = @DisplayName_3f3c55e6,
  @Description = @Description_3f3c55e6,
  @Category = @Category_3f3c55e6,
  @Category_Clear = 1,
  @Type = @Type_3f3c55e6,
  @Length = @Length_3f3c55e6,
  @Length_Clear = 1,
  @Precision = @Precision_3f3c55e6,
  @Precision_Clear = 1,
  @Scale = @Scale_3f3c55e6,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_3f3c55e6,
  @DefaultValue = @DefaultValue_3f3c55e6,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_3f3c55e6,
  @IsUniqueKey = @IsUniqueKey_3f3c55e6,
  @IsReadOnly = @IsReadOnly_3f3c55e6,
  @IsRequired = @IsRequired_3f3c55e6,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_3f3c55e6,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_3f3c55e6,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_3f3c55e6,
  @Configuration = @Configuration_3f3c55e6,
  @Configuration_Clear = 1,
  @Status = @Status_3f3c55e6,
  @IsCustom = @IsCustom_3f3c55e6,
  @MetadataSource = @MetadataSource_3f3c55e6;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_05ab6926 UNIQUEIDENTIFIER,
@IntegrationObjectID_05ab6926 UNIQUEIDENTIFIER,
@Name_05ab6926 NVARCHAR(255),
@DisplayName_05ab6926 NVARCHAR(255),
@Description_05ab6926 NVARCHAR(MAX),
@Category_05ab6926 NVARCHAR(100),
@Type_05ab6926 NVARCHAR(100),
@Length_05ab6926 INT,
@Precision_05ab6926 INT,
@Scale_05ab6926 INT,
@AllowsNull_05ab6926 BIT,
@DefaultValue_05ab6926 NVARCHAR(255),
@IsPrimaryKey_05ab6926 BIT,
@IsUniqueKey_05ab6926 BIT,
@IsReadOnly_05ab6926 BIT,
@IsRequired_05ab6926 BIT,
@RelatedIntegrationObjectID_05ab6926 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_05ab6926 NVARCHAR(255),
@Sequence_05ab6926 INT,
@Configuration_05ab6926 NVARCHAR(MAX),
@Status_05ab6926 NVARCHAR(25),
@IsCustom_05ab6926 BIT,
@MetadataSource_05ab6926 NVARCHAR(20)
SET
  @ID_05ab6926 = '48F953D1-25F7-417A-9032-9662AF0B0822'
SET
  @IntegrationObjectID_05ab6926 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_05ab6926 = N'keepSorted'
SET
  @DisplayName_05ab6926 = N'Keep Sorted'
SET
  @Description_05ab6926 = N'Whether attribute values are kept sorted.'
SET
  @Type_05ab6926 = N'boolean'
SET
  @AllowsNull_05ab6926 = 1
SET
  @IsPrimaryKey_05ab6926 = 0
SET
  @IsUniqueKey_05ab6926 = 0
SET
  @IsReadOnly_05ab6926 = 1
SET
  @IsRequired_05ab6926 = 0
SET
  @Sequence_05ab6926 = 6
SET
  @Status_05ab6926 = N'Active'
SET
  @IsCustom_05ab6926 = 0
SET
  @MetadataSource_05ab6926 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_05ab6926,
  @IntegrationObjectID = @IntegrationObjectID_05ab6926,
  @Name = @Name_05ab6926,
  @DisplayName = @DisplayName_05ab6926,
  @Description = @Description_05ab6926,
  @Category = @Category_05ab6926,
  @Category_Clear = 1,
  @Type = @Type_05ab6926,
  @Length = @Length_05ab6926,
  @Length_Clear = 1,
  @Precision = @Precision_05ab6926,
  @Precision_Clear = 1,
  @Scale = @Scale_05ab6926,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_05ab6926,
  @DefaultValue = @DefaultValue_05ab6926,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_05ab6926,
  @IsUniqueKey = @IsUniqueKey_05ab6926,
  @IsReadOnly = @IsReadOnly_05ab6926,
  @IsRequired = @IsRequired_05ab6926,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_05ab6926,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_05ab6926,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_05ab6926,
  @Configuration = @Configuration_05ab6926,
  @Configuration_Clear = 1,
  @Status = @Status_05ab6926,
  @IsCustom = @IsCustom_05ab6926,
  @MetadataSource = @MetadataSource_05ab6926;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_49e71501 UNIQUEIDENTIFIER,
@IntegrationObjectID_49e71501 UNIQUEIDENTIFIER,
@Name_49e71501 NVARCHAR(255),
@DisplayName_49e71501 NVARCHAR(255),
@Description_49e71501 NVARCHAR(MAX),
@Category_49e71501 NVARCHAR(100),
@Type_49e71501 NVARCHAR(100),
@Length_49e71501 INT,
@Precision_49e71501 INT,
@Scale_49e71501 INT,
@AllowsNull_49e71501 BIT,
@DefaultValue_49e71501 NVARCHAR(255),
@IsPrimaryKey_49e71501 BIT,
@IsUniqueKey_49e71501 BIT,
@IsReadOnly_49e71501 BIT,
@IsRequired_49e71501 BIT,
@RelatedIntegrationObjectID_49e71501 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_49e71501 NVARCHAR(255),
@Sequence_49e71501 INT,
@Configuration_49e71501 NVARCHAR(MAX),
@Status_49e71501 NVARCHAR(25),
@IsCustom_49e71501 BIT,
@MetadataSource_49e71501 NVARCHAR(20)
SET
  @ID_49e71501 = '0CEEB896-EFA3-45D9-80E3-56F6BAB6D3CC'
SET
  @IntegrationObjectID_49e71501 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @Name_49e71501 = N'seqNo'
SET
  @DisplayName_49e71501 = N'Sequence Number'
SET
  @Description_49e71501 = N'Attribute display sequence number.'
SET
  @Type_49e71501 = N'nvarchar'
SET
  @Length_49e71501 = 64
SET
  @AllowsNull_49e71501 = 1
SET
  @IsPrimaryKey_49e71501 = 0
SET
  @IsUniqueKey_49e71501 = 0
SET
  @IsReadOnly_49e71501 = 1
SET
  @IsRequired_49e71501 = 0
SET
  @Sequence_49e71501 = 7
SET
  @Status_49e71501 = N'Active'
SET
  @IsCustom_49e71501 = 0
SET
  @MetadataSource_49e71501 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_49e71501,
  @IntegrationObjectID = @IntegrationObjectID_49e71501,
  @Name = @Name_49e71501,
  @DisplayName = @DisplayName_49e71501,
  @Description = @Description_49e71501,
  @Category = @Category_49e71501,
  @Category_Clear = 1,
  @Type = @Type_49e71501,
  @Length = @Length_49e71501,
  @Precision = @Precision_49e71501,
  @Precision_Clear = 1,
  @Scale = @Scale_49e71501,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_49e71501,
  @DefaultValue = @DefaultValue_49e71501,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_49e71501,
  @IsUniqueKey = @IsUniqueKey_49e71501,
  @IsReadOnly = @IsReadOnly_49e71501,
  @IsRequired = @IsRequired_49e71501,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_49e71501,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_49e71501,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_49e71501,
  @Configuration = @Configuration_49e71501,
  @Configuration_Clear = 1,
  @Status = @Status_49e71501,
  @IsCustom = @IsCustom_49e71501,
  @MetadataSource = @MetadataSource_49e71501;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_49f90d66 UNIQUEIDENTIFIER,
@IntegrationObjectID_49f90d66 UNIQUEIDENTIFIER,
@Name_49f90d66 NVARCHAR(255),
@DisplayName_49f90d66 NVARCHAR(255),
@Description_49f90d66 NVARCHAR(MAX),
@Category_49f90d66 NVARCHAR(100),
@Type_49f90d66 NVARCHAR(100),
@Length_49f90d66 INT,
@Precision_49f90d66 INT,
@Scale_49f90d66 INT,
@AllowsNull_49f90d66 BIT,
@DefaultValue_49f90d66 NVARCHAR(255),
@IsPrimaryKey_49f90d66 BIT,
@IsUniqueKey_49f90d66 BIT,
@IsReadOnly_49f90d66 BIT,
@IsRequired_49f90d66 BIT,
@RelatedIntegrationObjectID_49f90d66 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_49f90d66 NVARCHAR(255),
@Sequence_49f90d66 INT,
@Configuration_49f90d66 NVARCHAR(MAX),
@Status_49f90d66 NVARCHAR(25),
@IsCustom_49f90d66 BIT,
@MetadataSource_49f90d66 NVARCHAR(20)
SET
  @ID_49f90d66 = '3977474C-D007-43D2-B8C2-894D1F2D7762'
SET
  @IntegrationObjectID_49f90d66 = 'BDB51AB5-584F-4BEF-8D2F-482B87477986'
SET
  @Name_49f90d66 = N'id'
SET
  @DisplayName_49f90d66 = N'ID'
SET
  @Description_49f90d66 = N'Internal Adaptive attribute value ID.'
SET
  @Type_49f90d66 = N'nvarchar'
SET
  @Length_49f90d66 = 64
SET
  @AllowsNull_49f90d66 = 0
SET
  @IsPrimaryKey_49f90d66 = 1
SET
  @IsUniqueKey_49f90d66 = 1
SET
  @IsReadOnly_49f90d66 = 1
SET
  @IsRequired_49f90d66 = 1
SET
  @Sequence_49f90d66 = 1
SET
  @Status_49f90d66 = N'Active'
SET
  @IsCustom_49f90d66 = 0
SET
  @MetadataSource_49f90d66 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_49f90d66,
  @IntegrationObjectID = @IntegrationObjectID_49f90d66,
  @Name = @Name_49f90d66,
  @DisplayName = @DisplayName_49f90d66,
  @Description = @Description_49f90d66,
  @Category = @Category_49f90d66,
  @Category_Clear = 1,
  @Type = @Type_49f90d66,
  @Length = @Length_49f90d66,
  @Precision = @Precision_49f90d66,
  @Precision_Clear = 1,
  @Scale = @Scale_49f90d66,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_49f90d66,
  @DefaultValue = @DefaultValue_49f90d66,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_49f90d66,
  @IsUniqueKey = @IsUniqueKey_49f90d66,
  @IsReadOnly = @IsReadOnly_49f90d66,
  @IsRequired = @IsRequired_49f90d66,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_49f90d66,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_49f90d66,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_49f90d66,
  @Configuration = @Configuration_49f90d66,
  @Configuration_Clear = 1,
  @Status = @Status_49f90d66,
  @IsCustom = @IsCustom_49f90d66,
  @MetadataSource = @MetadataSource_49f90d66;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5f5fd503 UNIQUEIDENTIFIER,
@IntegrationObjectID_5f5fd503 UNIQUEIDENTIFIER,
@Name_5f5fd503 NVARCHAR(255),
@DisplayName_5f5fd503 NVARCHAR(255),
@Description_5f5fd503 NVARCHAR(MAX),
@Category_5f5fd503 NVARCHAR(100),
@Type_5f5fd503 NVARCHAR(100),
@Length_5f5fd503 INT,
@Precision_5f5fd503 INT,
@Scale_5f5fd503 INT,
@AllowsNull_5f5fd503 BIT,
@DefaultValue_5f5fd503 NVARCHAR(255),
@IsPrimaryKey_5f5fd503 BIT,
@IsUniqueKey_5f5fd503 BIT,
@IsReadOnly_5f5fd503 BIT,
@IsRequired_5f5fd503 BIT,
@RelatedIntegrationObjectID_5f5fd503 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5f5fd503 NVARCHAR(255),
@Sequence_5f5fd503 INT,
@Configuration_5f5fd503 NVARCHAR(MAX),
@Status_5f5fd503 NVARCHAR(25),
@IsCustom_5f5fd503 BIT,
@MetadataSource_5f5fd503 NVARCHAR(20)
SET
  @ID_5f5fd503 = '59512D97-05C9-464E-BB6F-5E22A2E339E3'
SET
  @IntegrationObjectID_5f5fd503 = 'BDB51AB5-584F-4BEF-8D2F-482B87477986'
SET
  @Name_5f5fd503 = N'attributeId'
SET
  @DisplayName_5f5fd503 = N'Attribute ID'
SET
  @Description_5f5fd503 = N'Parent attribute definition ID.'
SET
  @Type_5f5fd503 = N'nvarchar'
SET
  @Length_5f5fd503 = 64
SET
  @AllowsNull_5f5fd503 = 1
SET
  @IsPrimaryKey_5f5fd503 = 0
SET
  @IsUniqueKey_5f5fd503 = 0
SET
  @IsReadOnly_5f5fd503 = 1
SET
  @IsRequired_5f5fd503 = 0
SET
  @RelatedIntegrationObjectID_5f5fd503 = '28B0851D-C8F8-4AB0-AA5E-314D8217E903'
SET
  @RelatedIntegrationObjectFieldName_5f5fd503 = N'id'
SET
  @Sequence_5f5fd503 = 2
SET
  @Status_5f5fd503 = N'Active'
SET
  @IsCustom_5f5fd503 = 0
SET
  @MetadataSource_5f5fd503 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5f5fd503,
  @IntegrationObjectID = @IntegrationObjectID_5f5fd503,
  @Name = @Name_5f5fd503,
  @DisplayName = @DisplayName_5f5fd503,
  @Description = @Description_5f5fd503,
  @Category = @Category_5f5fd503,
  @Category_Clear = 1,
  @Type = @Type_5f5fd503,
  @Length = @Length_5f5fd503,
  @Precision = @Precision_5f5fd503,
  @Precision_Clear = 1,
  @Scale = @Scale_5f5fd503,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5f5fd503,
  @DefaultValue = @DefaultValue_5f5fd503,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5f5fd503,
  @IsUniqueKey = @IsUniqueKey_5f5fd503,
  @IsReadOnly = @IsReadOnly_5f5fd503,
  @IsRequired = @IsRequired_5f5fd503,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5f5fd503,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5f5fd503,
  @Sequence = @Sequence_5f5fd503,
  @Configuration = @Configuration_5f5fd503,
  @Configuration_Clear = 1,
  @Status = @Status_5f5fd503,
  @IsCustom = @IsCustom_5f5fd503,
  @MetadataSource = @MetadataSource_5f5fd503;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a773bb57 UNIQUEIDENTIFIER,
@IntegrationObjectID_a773bb57 UNIQUEIDENTIFIER,
@Name_a773bb57 NVARCHAR(255),
@DisplayName_a773bb57 NVARCHAR(255),
@Description_a773bb57 NVARCHAR(MAX),
@Category_a773bb57 NVARCHAR(100),
@Type_a773bb57 NVARCHAR(100),
@Length_a773bb57 INT,
@Precision_a773bb57 INT,
@Scale_a773bb57 INT,
@AllowsNull_a773bb57 BIT,
@DefaultValue_a773bb57 NVARCHAR(255),
@IsPrimaryKey_a773bb57 BIT,
@IsUniqueKey_a773bb57 BIT,
@IsReadOnly_a773bb57 BIT,
@IsRequired_a773bb57 BIT,
@RelatedIntegrationObjectID_a773bb57 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a773bb57 NVARCHAR(255),
@Sequence_a773bb57 INT,
@Configuration_a773bb57 NVARCHAR(MAX),
@Status_a773bb57 NVARCHAR(25),
@IsCustom_a773bb57 BIT,
@MetadataSource_a773bb57 NVARCHAR(20)
SET
  @ID_a773bb57 = '44BA21AA-19DA-4612-A020-2BFDF107D3E1'
SET
  @IntegrationObjectID_a773bb57 = 'BDB51AB5-584F-4BEF-8D2F-482B87477986'
SET
  @Name_a773bb57 = N'parentId'
SET
  @DisplayName_a773bb57 = N'Parent ID'
SET
  @Description_a773bb57 = N'Parent attribute value ID when nested.'
SET
  @Type_a773bb57 = N'nvarchar'
SET
  @Length_a773bb57 = 64
SET
  @AllowsNull_a773bb57 = 1
SET
  @IsPrimaryKey_a773bb57 = 0
SET
  @IsUniqueKey_a773bb57 = 0
SET
  @IsReadOnly_a773bb57 = 1
SET
  @IsRequired_a773bb57 = 0
SET
  @Sequence_a773bb57 = 3
SET
  @Status_a773bb57 = N'Active'
SET
  @IsCustom_a773bb57 = 0
SET
  @MetadataSource_a773bb57 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a773bb57,
  @IntegrationObjectID = @IntegrationObjectID_a773bb57,
  @Name = @Name_a773bb57,
  @DisplayName = @DisplayName_a773bb57,
  @Description = @Description_a773bb57,
  @Category = @Category_a773bb57,
  @Category_Clear = 1,
  @Type = @Type_a773bb57,
  @Length = @Length_a773bb57,
  @Precision = @Precision_a773bb57,
  @Precision_Clear = 1,
  @Scale = @Scale_a773bb57,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a773bb57,
  @DefaultValue = @DefaultValue_a773bb57,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a773bb57,
  @IsUniqueKey = @IsUniqueKey_a773bb57,
  @IsReadOnly = @IsReadOnly_a773bb57,
  @IsRequired = @IsRequired_a773bb57,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a773bb57,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a773bb57,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a773bb57,
  @Configuration = @Configuration_a773bb57,
  @Configuration_Clear = 1,
  @Status = @Status_a773bb57,
  @IsCustom = @IsCustom_a773bb57,
  @MetadataSource = @MetadataSource_a773bb57;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_60507f14 UNIQUEIDENTIFIER,
@IntegrationObjectID_60507f14 UNIQUEIDENTIFIER,
@Name_60507f14 NVARCHAR(255),
@DisplayName_60507f14 NVARCHAR(255),
@Description_60507f14 NVARCHAR(MAX),
@Category_60507f14 NVARCHAR(100),
@Type_60507f14 NVARCHAR(100),
@Length_60507f14 INT,
@Precision_60507f14 INT,
@Scale_60507f14 INT,
@AllowsNull_60507f14 BIT,
@DefaultValue_60507f14 NVARCHAR(255),
@IsPrimaryKey_60507f14 BIT,
@IsUniqueKey_60507f14 BIT,
@IsReadOnly_60507f14 BIT,
@IsRequired_60507f14 BIT,
@RelatedIntegrationObjectID_60507f14 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_60507f14 NVARCHAR(255),
@Sequence_60507f14 INT,
@Configuration_60507f14 NVARCHAR(MAX),
@Status_60507f14 NVARCHAR(25),
@IsCustom_60507f14 BIT,
@MetadataSource_60507f14 NVARCHAR(20)
SET
  @ID_60507f14 = '18525936-694F-4E43-AEA6-18213CB9B477'
SET
  @IntegrationObjectID_60507f14 = 'BDB51AB5-584F-4BEF-8D2F-482B87477986'
SET
  @Name_60507f14 = N'name'
SET
  @DisplayName_60507f14 = N'Name'
SET
  @Description_60507f14 = N'Attribute value name.'
SET
  @Type_60507f14 = N'nvarchar'
SET
  @Length_60507f14 = 255
SET
  @AllowsNull_60507f14 = 1
SET
  @IsPrimaryKey_60507f14 = 0
SET
  @IsUniqueKey_60507f14 = 0
SET
  @IsReadOnly_60507f14 = 1
SET
  @IsRequired_60507f14 = 0
SET
  @Sequence_60507f14 = 4
SET
  @Status_60507f14 = N'Active'
SET
  @IsCustom_60507f14 = 0
SET
  @MetadataSource_60507f14 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_60507f14,
  @IntegrationObjectID = @IntegrationObjectID_60507f14,
  @Name = @Name_60507f14,
  @DisplayName = @DisplayName_60507f14,
  @Description = @Description_60507f14,
  @Category = @Category_60507f14,
  @Category_Clear = 1,
  @Type = @Type_60507f14,
  @Length = @Length_60507f14,
  @Precision = @Precision_60507f14,
  @Precision_Clear = 1,
  @Scale = @Scale_60507f14,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_60507f14,
  @DefaultValue = @DefaultValue_60507f14,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_60507f14,
  @IsUniqueKey = @IsUniqueKey_60507f14,
  @IsReadOnly = @IsReadOnly_60507f14,
  @IsRequired = @IsRequired_60507f14,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_60507f14,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_60507f14,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_60507f14,
  @Configuration = @Configuration_60507f14,
  @Configuration_Clear = 1,
  @Status = @Status_60507f14,
  @IsCustom = @IsCustom_60507f14,
  @MetadataSource = @MetadataSource_60507f14;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_6cf87068 UNIQUEIDENTIFIER,
@IntegrationObjectID_6cf87068 UNIQUEIDENTIFIER,
@Name_6cf87068 NVARCHAR(255),
@DisplayName_6cf87068 NVARCHAR(255),
@Description_6cf87068 NVARCHAR(MAX),
@Category_6cf87068 NVARCHAR(100),
@Type_6cf87068 NVARCHAR(100),
@Length_6cf87068 INT,
@Precision_6cf87068 INT,
@Scale_6cf87068 INT,
@AllowsNull_6cf87068 BIT,
@DefaultValue_6cf87068 NVARCHAR(255),
@IsPrimaryKey_6cf87068 BIT,
@IsUniqueKey_6cf87068 BIT,
@IsReadOnly_6cf87068 BIT,
@IsRequired_6cf87068 BIT,
@RelatedIntegrationObjectID_6cf87068 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_6cf87068 NVARCHAR(255),
@Sequence_6cf87068 INT,
@Configuration_6cf87068 NVARCHAR(MAX),
@Status_6cf87068 NVARCHAR(25),
@IsCustom_6cf87068 BIT,
@MetadataSource_6cf87068 NVARCHAR(20)
SET
  @ID_6cf87068 = 'DE077BC4-6150-4185-9AB6-37326A721D26'
SET
  @IntegrationObjectID_6cf87068 = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_6cf87068 = N'id'
SET
  @DisplayName_6cf87068 = N'ID'
SET
  @Description_6cf87068 = N'Internal Adaptive currency ID.'
SET
  @Type_6cf87068 = N'nvarchar'
SET
  @Length_6cf87068 = 64
SET
  @AllowsNull_6cf87068 = 0
SET
  @IsPrimaryKey_6cf87068 = 1
SET
  @IsUniqueKey_6cf87068 = 1
SET
  @IsReadOnly_6cf87068 = 1
SET
  @IsRequired_6cf87068 = 1
SET
  @Sequence_6cf87068 = 1
SET
  @Status_6cf87068 = N'Active'
SET
  @IsCustom_6cf87068 = 0
SET
  @MetadataSource_6cf87068 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_6cf87068,
  @IntegrationObjectID = @IntegrationObjectID_6cf87068,
  @Name = @Name_6cf87068,
  @DisplayName = @DisplayName_6cf87068,
  @Description = @Description_6cf87068,
  @Category = @Category_6cf87068,
  @Category_Clear = 1,
  @Type = @Type_6cf87068,
  @Length = @Length_6cf87068,
  @Precision = @Precision_6cf87068,
  @Precision_Clear = 1,
  @Scale = @Scale_6cf87068,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_6cf87068,
  @DefaultValue = @DefaultValue_6cf87068,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_6cf87068,
  @IsUniqueKey = @IsUniqueKey_6cf87068,
  @IsReadOnly = @IsReadOnly_6cf87068,
  @IsRequired = @IsRequired_6cf87068,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_6cf87068,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_6cf87068,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_6cf87068,
  @Configuration = @Configuration_6cf87068,
  @Configuration_Clear = 1,
  @Status = @Status_6cf87068,
  @IsCustom = @IsCustom_6cf87068,
  @MetadataSource = @MetadataSource_6cf87068;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_0502d950 UNIQUEIDENTIFIER,
@IntegrationObjectID_0502d950 UNIQUEIDENTIFIER,
@Name_0502d950 NVARCHAR(255),
@DisplayName_0502d950 NVARCHAR(255),
@Description_0502d950 NVARCHAR(MAX),
@Category_0502d950 NVARCHAR(100),
@Type_0502d950 NVARCHAR(100),
@Length_0502d950 INT,
@Precision_0502d950 INT,
@Scale_0502d950 INT,
@AllowsNull_0502d950 BIT,
@DefaultValue_0502d950 NVARCHAR(255),
@IsPrimaryKey_0502d950 BIT,
@IsUniqueKey_0502d950 BIT,
@IsReadOnly_0502d950 BIT,
@IsRequired_0502d950 BIT,
@RelatedIntegrationObjectID_0502d950 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_0502d950 NVARCHAR(255),
@Sequence_0502d950 INT,
@Configuration_0502d950 NVARCHAR(MAX),
@Status_0502d950 NVARCHAR(25),
@IsCustom_0502d950 BIT,
@MetadataSource_0502d950 NVARCHAR(20)
SET
  @ID_0502d950 = '4F8B1A6A-FBF0-4C05-AD3E-226B044483A4'
SET
  @IntegrationObjectID_0502d950 = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_0502d950 = N'code'
SET
  @DisplayName_0502d950 = N'Code'
SET
  @Description_0502d950 = N'ISO currency code (for example, USD).'
SET
  @Type_0502d950 = N'nvarchar'
SET
  @Length_0502d950 = 32
SET
  @AllowsNull_0502d950 = 1
SET
  @IsPrimaryKey_0502d950 = 0
SET
  @IsUniqueKey_0502d950 = 0
SET
  @IsReadOnly_0502d950 = 1
SET
  @IsRequired_0502d950 = 0
SET
  @Sequence_0502d950 = 2
SET
  @Status_0502d950 = N'Active'
SET
  @IsCustom_0502d950 = 0
SET
  @MetadataSource_0502d950 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_0502d950,
  @IntegrationObjectID = @IntegrationObjectID_0502d950,
  @Name = @Name_0502d950,
  @DisplayName = @DisplayName_0502d950,
  @Description = @Description_0502d950,
  @Category = @Category_0502d950,
  @Category_Clear = 1,
  @Type = @Type_0502d950,
  @Length = @Length_0502d950,
  @Precision = @Precision_0502d950,
  @Precision_Clear = 1,
  @Scale = @Scale_0502d950,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_0502d950,
  @DefaultValue = @DefaultValue_0502d950,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_0502d950,
  @IsUniqueKey = @IsUniqueKey_0502d950,
  @IsReadOnly = @IsReadOnly_0502d950,
  @IsRequired = @IsRequired_0502d950,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_0502d950,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_0502d950,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_0502d950,
  @Configuration = @Configuration_0502d950,
  @Configuration_Clear = 1,
  @Status = @Status_0502d950,
  @IsCustom = @IsCustom_0502d950,
  @MetadataSource = @MetadataSource_0502d950;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_907716b4 UNIQUEIDENTIFIER,
@IntegrationObjectID_907716b4 UNIQUEIDENTIFIER,
@Name_907716b4 NVARCHAR(255),
@DisplayName_907716b4 NVARCHAR(255),
@Description_907716b4 NVARCHAR(MAX),
@Category_907716b4 NVARCHAR(100),
@Type_907716b4 NVARCHAR(100),
@Length_907716b4 INT,
@Precision_907716b4 INT,
@Scale_907716b4 INT,
@AllowsNull_907716b4 BIT,
@DefaultValue_907716b4 NVARCHAR(255),
@IsPrimaryKey_907716b4 BIT,
@IsUniqueKey_907716b4 BIT,
@IsReadOnly_907716b4 BIT,
@IsRequired_907716b4 BIT,
@RelatedIntegrationObjectID_907716b4 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_907716b4 NVARCHAR(255),
@Sequence_907716b4 INT,
@Configuration_907716b4 NVARCHAR(MAX),
@Status_907716b4 NVARCHAR(25),
@IsCustom_907716b4 BIT,
@MetadataSource_907716b4 NVARCHAR(20)
SET
  @ID_907716b4 = 'A493C2F6-6B18-495A-A373-DAD4454497C9'
SET
  @IntegrationObjectID_907716b4 = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_907716b4 = N'precision'
SET
  @DisplayName_907716b4 = N'Precision'
SET
  @Description_907716b4 = N'Decimal precision configured for this currency.'
SET
  @Type_907716b4 = N'integer'
SET
  @AllowsNull_907716b4 = 1
SET
  @IsPrimaryKey_907716b4 = 0
SET
  @IsUniqueKey_907716b4 = 0
SET
  @IsReadOnly_907716b4 = 1
SET
  @IsRequired_907716b4 = 0
SET
  @Sequence_907716b4 = 3
SET
  @Status_907716b4 = N'Active'
SET
  @IsCustom_907716b4 = 0
SET
  @MetadataSource_907716b4 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_907716b4,
  @IntegrationObjectID = @IntegrationObjectID_907716b4,
  @Name = @Name_907716b4,
  @DisplayName = @DisplayName_907716b4,
  @Description = @Description_907716b4,
  @Category = @Category_907716b4,
  @Category_Clear = 1,
  @Type = @Type_907716b4,
  @Length = @Length_907716b4,
  @Length_Clear = 1,
  @Precision = @Precision_907716b4,
  @Precision_Clear = 1,
  @Scale = @Scale_907716b4,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_907716b4,
  @DefaultValue = @DefaultValue_907716b4,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_907716b4,
  @IsUniqueKey = @IsUniqueKey_907716b4,
  @IsReadOnly = @IsReadOnly_907716b4,
  @IsRequired = @IsRequired_907716b4,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_907716b4,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_907716b4,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_907716b4,
  @Configuration = @Configuration_907716b4,
  @Configuration_Clear = 1,
  @Status = @Status_907716b4,
  @IsCustom = @IsCustom_907716b4,
  @MetadataSource = @MetadataSource_907716b4;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_82f15699 UNIQUEIDENTIFIER,
@IntegrationObjectID_82f15699 UNIQUEIDENTIFIER,
@Name_82f15699 NVARCHAR(255),
@DisplayName_82f15699 NVARCHAR(255),
@Description_82f15699 NVARCHAR(MAX),
@Category_82f15699 NVARCHAR(100),
@Type_82f15699 NVARCHAR(100),
@Length_82f15699 INT,
@Precision_82f15699 INT,
@Scale_82f15699 INT,
@AllowsNull_82f15699 BIT,
@DefaultValue_82f15699 NVARCHAR(255),
@IsPrimaryKey_82f15699 BIT,
@IsUniqueKey_82f15699 BIT,
@IsReadOnly_82f15699 BIT,
@IsRequired_82f15699 BIT,
@RelatedIntegrationObjectID_82f15699 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_82f15699 NVARCHAR(255),
@Sequence_82f15699 INT,
@Configuration_82f15699 NVARCHAR(MAX),
@Status_82f15699 NVARCHAR(25),
@IsCustom_82f15699 BIT,
@MetadataSource_82f15699 NVARCHAR(20)
SET
  @ID_82f15699 = 'D11D8517-621A-42B1-9F54-AB3154267A20'
SET
  @IntegrationObjectID_82f15699 = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_82f15699 = N'isReportingCurrency'
SET
  @DisplayName_82f15699 = N'Is Reporting Currency'
SET
  @Description_82f15699 = N'Whether enabled as a reporting currency.'
SET
  @Type_82f15699 = N'boolean'
SET
  @AllowsNull_82f15699 = 1
SET
  @IsPrimaryKey_82f15699 = 0
SET
  @IsUniqueKey_82f15699 = 0
SET
  @IsReadOnly_82f15699 = 1
SET
  @IsRequired_82f15699 = 0
SET
  @Sequence_82f15699 = 4
SET
  @Status_82f15699 = N'Active'
SET
  @IsCustom_82f15699 = 0
SET
  @MetadataSource_82f15699 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_82f15699,
  @IntegrationObjectID = @IntegrationObjectID_82f15699,
  @Name = @Name_82f15699,
  @DisplayName = @DisplayName_82f15699,
  @Description = @Description_82f15699,
  @Category = @Category_82f15699,
  @Category_Clear = 1,
  @Type = @Type_82f15699,
  @Length = @Length_82f15699,
  @Length_Clear = 1,
  @Precision = @Precision_82f15699,
  @Precision_Clear = 1,
  @Scale = @Scale_82f15699,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_82f15699,
  @DefaultValue = @DefaultValue_82f15699,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_82f15699,
  @IsUniqueKey = @IsUniqueKey_82f15699,
  @IsReadOnly = @IsReadOnly_82f15699,
  @IsRequired = @IsRequired_82f15699,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_82f15699,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_82f15699,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_82f15699,
  @Configuration = @Configuration_82f15699,
  @Configuration_Clear = 1,
  @Status = @Status_82f15699,
  @IsCustom = @IsCustom_82f15699,
  @MetadataSource = @MetadataSource_82f15699;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_638ae6ed UNIQUEIDENTIFIER,
@IntegrationObjectID_638ae6ed UNIQUEIDENTIFIER,
@Name_638ae6ed NVARCHAR(255),
@DisplayName_638ae6ed NVARCHAR(255),
@Description_638ae6ed NVARCHAR(MAX),
@Category_638ae6ed NVARCHAR(100),
@Type_638ae6ed NVARCHAR(100),
@Length_638ae6ed INT,
@Precision_638ae6ed INT,
@Scale_638ae6ed INT,
@AllowsNull_638ae6ed BIT,
@DefaultValue_638ae6ed NVARCHAR(255),
@IsPrimaryKey_638ae6ed BIT,
@IsUniqueKey_638ae6ed BIT,
@IsReadOnly_638ae6ed BIT,
@IsRequired_638ae6ed BIT,
@RelatedIntegrationObjectID_638ae6ed UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_638ae6ed NVARCHAR(255),
@Sequence_638ae6ed INT,
@Configuration_638ae6ed NVARCHAR(MAX),
@Status_638ae6ed NVARCHAR(25),
@IsCustom_638ae6ed BIT,
@MetadataSource_638ae6ed NVARCHAR(20)
SET
  @ID_638ae6ed = '9ECEDC64-C357-4DE3-9C84-AD2041906FD7'
SET
  @IntegrationObjectID_638ae6ed = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_638ae6ed = N'isCorporateCurrency'
SET
  @DisplayName_638ae6ed = N'Is Corporate Currency'
SET
  @Description_638ae6ed = N'Whether this is the corporate base currency.'
SET
  @Type_638ae6ed = N'boolean'
SET
  @AllowsNull_638ae6ed = 1
SET
  @IsPrimaryKey_638ae6ed = 0
SET
  @IsUniqueKey_638ae6ed = 0
SET
  @IsReadOnly_638ae6ed = 1
SET
  @IsRequired_638ae6ed = 0
SET
  @Sequence_638ae6ed = 5
SET
  @Status_638ae6ed = N'Active'
SET
  @IsCustom_638ae6ed = 0
SET
  @MetadataSource_638ae6ed = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_638ae6ed,
  @IntegrationObjectID = @IntegrationObjectID_638ae6ed,
  @Name = @Name_638ae6ed,
  @DisplayName = @DisplayName_638ae6ed,
  @Description = @Description_638ae6ed,
  @Category = @Category_638ae6ed,
  @Category_Clear = 1,
  @Type = @Type_638ae6ed,
  @Length = @Length_638ae6ed,
  @Length_Clear = 1,
  @Precision = @Precision_638ae6ed,
  @Precision_Clear = 1,
  @Scale = @Scale_638ae6ed,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_638ae6ed,
  @DefaultValue = @DefaultValue_638ae6ed,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_638ae6ed,
  @IsUniqueKey = @IsUniqueKey_638ae6ed,
  @IsReadOnly = @IsReadOnly_638ae6ed,
  @IsRequired = @IsRequired_638ae6ed,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_638ae6ed,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_638ae6ed,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_638ae6ed,
  @Configuration = @Configuration_638ae6ed,
  @Configuration_Clear = 1,
  @Status = @Status_638ae6ed,
  @IsCustom = @IsCustom_638ae6ed,
  @MetadataSource = @MetadataSource_638ae6ed;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_72f4c362 UNIQUEIDENTIFIER,
@IntegrationObjectID_72f4c362 UNIQUEIDENTIFIER,
@Name_72f4c362 NVARCHAR(255),
@DisplayName_72f4c362 NVARCHAR(255),
@Description_72f4c362 NVARCHAR(MAX),
@Category_72f4c362 NVARCHAR(100),
@Type_72f4c362 NVARCHAR(100),
@Length_72f4c362 INT,
@Precision_72f4c362 INT,
@Scale_72f4c362 INT,
@AllowsNull_72f4c362 BIT,
@DefaultValue_72f4c362 NVARCHAR(255),
@IsPrimaryKey_72f4c362 BIT,
@IsUniqueKey_72f4c362 BIT,
@IsReadOnly_72f4c362 BIT,
@IsRequired_72f4c362 BIT,
@RelatedIntegrationObjectID_72f4c362 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_72f4c362 NVARCHAR(255),
@Sequence_72f4c362 INT,
@Configuration_72f4c362 NVARCHAR(MAX),
@Status_72f4c362 NVARCHAR(25),
@IsCustom_72f4c362 BIT,
@MetadataSource_72f4c362 NVARCHAR(20)
SET
  @ID_72f4c362 = '1653F904-D64A-4315-895D-AAB048E106F3'
SET
  @IntegrationObjectID_72f4c362 = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_72f4c362 = N'userDefined'
SET
  @DisplayName_72f4c362 = N'User Defined'
SET
  @Description_72f4c362 = N'Whether the currency is custom-defined.'
SET
  @Type_72f4c362 = N'boolean'
SET
  @AllowsNull_72f4c362 = 1
SET
  @IsPrimaryKey_72f4c362 = 0
SET
  @IsUniqueKey_72f4c362 = 0
SET
  @IsReadOnly_72f4c362 = 1
SET
  @IsRequired_72f4c362 = 0
SET
  @Sequence_72f4c362 = 6
SET
  @Status_72f4c362 = N'Active'
SET
  @IsCustom_72f4c362 = 0
SET
  @MetadataSource_72f4c362 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_72f4c362,
  @IntegrationObjectID = @IntegrationObjectID_72f4c362,
  @Name = @Name_72f4c362,
  @DisplayName = @DisplayName_72f4c362,
  @Description = @Description_72f4c362,
  @Category = @Category_72f4c362,
  @Category_Clear = 1,
  @Type = @Type_72f4c362,
  @Length = @Length_72f4c362,
  @Length_Clear = 1,
  @Precision = @Precision_72f4c362,
  @Precision_Clear = 1,
  @Scale = @Scale_72f4c362,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_72f4c362,
  @DefaultValue = @DefaultValue_72f4c362,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_72f4c362,
  @IsUniqueKey = @IsUniqueKey_72f4c362,
  @IsReadOnly = @IsReadOnly_72f4c362,
  @IsRequired = @IsRequired_72f4c362,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_72f4c362,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_72f4c362,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_72f4c362,
  @Configuration = @Configuration_72f4c362,
  @Configuration_Clear = 1,
  @Status = @Status_72f4c362,
  @IsCustom = @IsCustom_72f4c362,
  @MetadataSource = @MetadataSource_72f4c362;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_44ddab2f UNIQUEIDENTIFIER,
@IntegrationObjectID_44ddab2f UNIQUEIDENTIFIER,
@Name_44ddab2f NVARCHAR(255),
@DisplayName_44ddab2f NVARCHAR(255),
@Description_44ddab2f NVARCHAR(MAX),
@Category_44ddab2f NVARCHAR(100),
@Type_44ddab2f NVARCHAR(100),
@Length_44ddab2f INT,
@Precision_44ddab2f INT,
@Scale_44ddab2f INT,
@AllowsNull_44ddab2f BIT,
@DefaultValue_44ddab2f NVARCHAR(255),
@IsPrimaryKey_44ddab2f BIT,
@IsUniqueKey_44ddab2f BIT,
@IsReadOnly_44ddab2f BIT,
@IsRequired_44ddab2f BIT,
@RelatedIntegrationObjectID_44ddab2f UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_44ddab2f NVARCHAR(255),
@Sequence_44ddab2f INT,
@Configuration_44ddab2f NVARCHAR(MAX),
@Status_44ddab2f NVARCHAR(25),
@IsCustom_44ddab2f BIT,
@MetadataSource_44ddab2f NVARCHAR(20)
SET
  @ID_44ddab2f = 'FBD2CB75-B017-467C-A9D9-7D9877A94C40'
SET
  @IntegrationObjectID_44ddab2f = 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6'
SET
  @Name_44ddab2f = N'description'
SET
  @DisplayName_44ddab2f = N'Description'
SET
  @Description_44ddab2f = N'Currency description text.'
SET
  @Type_44ddab2f = N'nvarchar'
SET
  @Length_44ddab2f = 4000
SET
  @AllowsNull_44ddab2f = 1
SET
  @IsPrimaryKey_44ddab2f = 0
SET
  @IsUniqueKey_44ddab2f = 0
SET
  @IsReadOnly_44ddab2f = 1
SET
  @IsRequired_44ddab2f = 0
SET
  @Sequence_44ddab2f = 7
SET
  @Status_44ddab2f = N'Active'
SET
  @IsCustom_44ddab2f = 0
SET
  @MetadataSource_44ddab2f = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_44ddab2f,
  @IntegrationObjectID = @IntegrationObjectID_44ddab2f,
  @Name = @Name_44ddab2f,
  @DisplayName = @DisplayName_44ddab2f,
  @Description = @Description_44ddab2f,
  @Category = @Category_44ddab2f,
  @Category_Clear = 1,
  @Type = @Type_44ddab2f,
  @Length = @Length_44ddab2f,
  @Precision = @Precision_44ddab2f,
  @Precision_Clear = 1,
  @Scale = @Scale_44ddab2f,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_44ddab2f,
  @DefaultValue = @DefaultValue_44ddab2f,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_44ddab2f,
  @IsUniqueKey = @IsUniqueKey_44ddab2f,
  @IsReadOnly = @IsReadOnly_44ddab2f,
  @IsRequired = @IsRequired_44ddab2f,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_44ddab2f,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_44ddab2f,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_44ddab2f,
  @Configuration = @Configuration_44ddab2f,
  @Configuration_Clear = 1,
  @Status = @Status_44ddab2f,
  @IsCustom = @IsCustom_44ddab2f,
  @MetadataSource = @MetadataSource_44ddab2f;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5b9b9cca UNIQUEIDENTIFIER,
@IntegrationObjectID_5b9b9cca UNIQUEIDENTIFIER,
@Name_5b9b9cca NVARCHAR(255),
@DisplayName_5b9b9cca NVARCHAR(255),
@Description_5b9b9cca NVARCHAR(MAX),
@Category_5b9b9cca NVARCHAR(100),
@Type_5b9b9cca NVARCHAR(100),
@Length_5b9b9cca INT,
@Precision_5b9b9cca INT,
@Scale_5b9b9cca INT,
@AllowsNull_5b9b9cca BIT,
@DefaultValue_5b9b9cca NVARCHAR(255),
@IsPrimaryKey_5b9b9cca BIT,
@IsUniqueKey_5b9b9cca BIT,
@IsReadOnly_5b9b9cca BIT,
@IsRequired_5b9b9cca BIT,
@RelatedIntegrationObjectID_5b9b9cca UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5b9b9cca NVARCHAR(255),
@Sequence_5b9b9cca INT,
@Configuration_5b9b9cca NVARCHAR(MAX),
@Status_5b9b9cca NVARCHAR(25),
@IsCustom_5b9b9cca BIT,
@MetadataSource_5b9b9cca NVARCHAR(20)
SET
  @ID_5b9b9cca = '0AF73931-AD1E-4F3C-BD66-C7CCC13713DD'
SET
  @IntegrationObjectID_5b9b9cca = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @Name_5b9b9cca = N'id'
SET
  @DisplayName_5b9b9cca = N'ID'
SET
  @Description_5b9b9cca = N'Internal Adaptive calendar ID.'
SET
  @Type_5b9b9cca = N'nvarchar'
SET
  @Length_5b9b9cca = 64
SET
  @AllowsNull_5b9b9cca = 0
SET
  @IsPrimaryKey_5b9b9cca = 1
SET
  @IsUniqueKey_5b9b9cca = 1
SET
  @IsReadOnly_5b9b9cca = 1
SET
  @IsRequired_5b9b9cca = 1
SET
  @Sequence_5b9b9cca = 1
SET
  @Status_5b9b9cca = N'Active'
SET
  @IsCustom_5b9b9cca = 0
SET
  @MetadataSource_5b9b9cca = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5b9b9cca,
  @IntegrationObjectID = @IntegrationObjectID_5b9b9cca,
  @Name = @Name_5b9b9cca,
  @DisplayName = @DisplayName_5b9b9cca,
  @Description = @Description_5b9b9cca,
  @Category = @Category_5b9b9cca,
  @Category_Clear = 1,
  @Type = @Type_5b9b9cca,
  @Length = @Length_5b9b9cca,
  @Precision = @Precision_5b9b9cca,
  @Precision_Clear = 1,
  @Scale = @Scale_5b9b9cca,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5b9b9cca,
  @DefaultValue = @DefaultValue_5b9b9cca,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5b9b9cca,
  @IsUniqueKey = @IsUniqueKey_5b9b9cca,
  @IsReadOnly = @IsReadOnly_5b9b9cca,
  @IsRequired = @IsRequired_5b9b9cca,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5b9b9cca,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5b9b9cca,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5b9b9cca,
  @Configuration = @Configuration_5b9b9cca,
  @Configuration_Clear = 1,
  @Status = @Status_5b9b9cca,
  @IsCustom = @IsCustom_5b9b9cca,
  @MetadataSource = @MetadataSource_5b9b9cca;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_57c5ebb7 UNIQUEIDENTIFIER,
@IntegrationObjectID_57c5ebb7 UNIQUEIDENTIFIER,
@Name_57c5ebb7 NVARCHAR(255),
@DisplayName_57c5ebb7 NVARCHAR(255),
@Description_57c5ebb7 NVARCHAR(MAX),
@Category_57c5ebb7 NVARCHAR(100),
@Type_57c5ebb7 NVARCHAR(100),
@Length_57c5ebb7 INT,
@Precision_57c5ebb7 INT,
@Scale_57c5ebb7 INT,
@AllowsNull_57c5ebb7 BIT,
@DefaultValue_57c5ebb7 NVARCHAR(255),
@IsPrimaryKey_57c5ebb7 BIT,
@IsUniqueKey_57c5ebb7 BIT,
@IsReadOnly_57c5ebb7 BIT,
@IsRequired_57c5ebb7 BIT,
@RelatedIntegrationObjectID_57c5ebb7 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_57c5ebb7 NVARCHAR(255),
@Sequence_57c5ebb7 INT,
@Configuration_57c5ebb7 NVARCHAR(MAX),
@Status_57c5ebb7 NVARCHAR(25),
@IsCustom_57c5ebb7 BIT,
@MetadataSource_57c5ebb7 NVARCHAR(20)
SET
  @ID_57c5ebb7 = 'EE65DCE7-4849-4BDD-BC95-A5BFBB4EDC65'
SET
  @IntegrationObjectID_57c5ebb7 = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @Name_57c5ebb7 = N'code'
SET
  @DisplayName_57c5ebb7 = N'Code'
SET
  @Description_57c5ebb7 = N'Calendar code identifier.'
SET
  @Type_57c5ebb7 = N'nvarchar'
SET
  @Length_57c5ebb7 = 128
SET
  @AllowsNull_57c5ebb7 = 1
SET
  @IsPrimaryKey_57c5ebb7 = 0
SET
  @IsUniqueKey_57c5ebb7 = 0
SET
  @IsReadOnly_57c5ebb7 = 1
SET
  @IsRequired_57c5ebb7 = 0
SET
  @Sequence_57c5ebb7 = 2
SET
  @Status_57c5ebb7 = N'Active'
SET
  @IsCustom_57c5ebb7 = 0
SET
  @MetadataSource_57c5ebb7 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_57c5ebb7,
  @IntegrationObjectID = @IntegrationObjectID_57c5ebb7,
  @Name = @Name_57c5ebb7,
  @DisplayName = @DisplayName_57c5ebb7,
  @Description = @Description_57c5ebb7,
  @Category = @Category_57c5ebb7,
  @Category_Clear = 1,
  @Type = @Type_57c5ebb7,
  @Length = @Length_57c5ebb7,
  @Precision = @Precision_57c5ebb7,
  @Precision_Clear = 1,
  @Scale = @Scale_57c5ebb7,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_57c5ebb7,
  @DefaultValue = @DefaultValue_57c5ebb7,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_57c5ebb7,
  @IsUniqueKey = @IsUniqueKey_57c5ebb7,
  @IsReadOnly = @IsReadOnly_57c5ebb7,
  @IsRequired = @IsRequired_57c5ebb7,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_57c5ebb7,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_57c5ebb7,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_57c5ebb7,
  @Configuration = @Configuration_57c5ebb7,
  @Configuration_Clear = 1,
  @Status = @Status_57c5ebb7,
  @IsCustom = @IsCustom_57c5ebb7,
  @MetadataSource = @MetadataSource_57c5ebb7;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_be43cb62 UNIQUEIDENTIFIER,
@IntegrationObjectID_be43cb62 UNIQUEIDENTIFIER,
@Name_be43cb62 NVARCHAR(255),
@DisplayName_be43cb62 NVARCHAR(255),
@Description_be43cb62 NVARCHAR(MAX),
@Category_be43cb62 NVARCHAR(100),
@Type_be43cb62 NVARCHAR(100),
@Length_be43cb62 INT,
@Precision_be43cb62 INT,
@Scale_be43cb62 INT,
@AllowsNull_be43cb62 BIT,
@DefaultValue_be43cb62 NVARCHAR(255),
@IsPrimaryKey_be43cb62 BIT,
@IsUniqueKey_be43cb62 BIT,
@IsReadOnly_be43cb62 BIT,
@IsRequired_be43cb62 BIT,
@RelatedIntegrationObjectID_be43cb62 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_be43cb62 NVARCHAR(255),
@Sequence_be43cb62 INT,
@Configuration_be43cb62 NVARCHAR(MAX),
@Status_be43cb62 NVARCHAR(25),
@IsCustom_be43cb62 BIT,
@MetadataSource_be43cb62 NVARCHAR(20)
SET
  @ID_be43cb62 = '2E870F50-C4B3-4D90-8EA7-5F8550522FFF'
SET
  @IntegrationObjectID_be43cb62 = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @Name_be43cb62 = N'name'
SET
  @DisplayName_be43cb62 = N'Name'
SET
  @Description_be43cb62 = N'Calendar display name.'
SET
  @Type_be43cb62 = N'nvarchar'
SET
  @Length_be43cb62 = 255
SET
  @AllowsNull_be43cb62 = 1
SET
  @IsPrimaryKey_be43cb62 = 0
SET
  @IsUniqueKey_be43cb62 = 0
SET
  @IsReadOnly_be43cb62 = 1
SET
  @IsRequired_be43cb62 = 0
SET
  @Sequence_be43cb62 = 3
SET
  @Status_be43cb62 = N'Active'
SET
  @IsCustom_be43cb62 = 0
SET
  @MetadataSource_be43cb62 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_be43cb62,
  @IntegrationObjectID = @IntegrationObjectID_be43cb62,
  @Name = @Name_be43cb62,
  @DisplayName = @DisplayName_be43cb62,
  @Description = @Description_be43cb62,
  @Category = @Category_be43cb62,
  @Category_Clear = 1,
  @Type = @Type_be43cb62,
  @Length = @Length_be43cb62,
  @Precision = @Precision_be43cb62,
  @Precision_Clear = 1,
  @Scale = @Scale_be43cb62,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_be43cb62,
  @DefaultValue = @DefaultValue_be43cb62,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_be43cb62,
  @IsUniqueKey = @IsUniqueKey_be43cb62,
  @IsReadOnly = @IsReadOnly_be43cb62,
  @IsRequired = @IsRequired_be43cb62,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_be43cb62,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_be43cb62,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_be43cb62,
  @Configuration = @Configuration_be43cb62,
  @Configuration_Clear = 1,
  @Status = @Status_be43cb62,
  @IsCustom = @IsCustom_be43cb62,
  @MetadataSource = @MetadataSource_be43cb62;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_b6ae2df5 UNIQUEIDENTIFIER,
@IntegrationObjectID_b6ae2df5 UNIQUEIDENTIFIER,
@Name_b6ae2df5 NVARCHAR(255),
@DisplayName_b6ae2df5 NVARCHAR(255),
@Description_b6ae2df5 NVARCHAR(MAX),
@Category_b6ae2df5 NVARCHAR(100),
@Type_b6ae2df5 NVARCHAR(100),
@Length_b6ae2df5 INT,
@Precision_b6ae2df5 INT,
@Scale_b6ae2df5 INT,
@AllowsNull_b6ae2df5 BIT,
@DefaultValue_b6ae2df5 NVARCHAR(255),
@IsPrimaryKey_b6ae2df5 BIT,
@IsUniqueKey_b6ae2df5 BIT,
@IsReadOnly_b6ae2df5 BIT,
@IsRequired_b6ae2df5 BIT,
@RelatedIntegrationObjectID_b6ae2df5 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_b6ae2df5 NVARCHAR(255),
@Sequence_b6ae2df5 INT,
@Configuration_b6ae2df5 NVARCHAR(MAX),
@Status_b6ae2df5 NVARCHAR(25),
@IsCustom_b6ae2df5 BIT,
@MetadataSource_b6ae2df5 NVARCHAR(20)
SET
  @ID_b6ae2df5 = '9B69A6BF-6972-4194-BECF-923D2C33976B'
SET
  @IntegrationObjectID_b6ae2df5 = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @Name_b6ae2df5 = N'isDefault'
SET
  @DisplayName_b6ae2df5 = N'Is Default'
SET
  @Description_b6ae2df5 = N'Whether this is the default fiscal calendar.'
SET
  @Type_b6ae2df5 = N'boolean'
SET
  @AllowsNull_b6ae2df5 = 1
SET
  @IsPrimaryKey_b6ae2df5 = 0
SET
  @IsUniqueKey_b6ae2df5 = 0
SET
  @IsReadOnly_b6ae2df5 = 1
SET
  @IsRequired_b6ae2df5 = 0
SET
  @Sequence_b6ae2df5 = 4
SET
  @Status_b6ae2df5 = N'Active'
SET
  @IsCustom_b6ae2df5 = 0
SET
  @MetadataSource_b6ae2df5 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_b6ae2df5,
  @IntegrationObjectID = @IntegrationObjectID_b6ae2df5,
  @Name = @Name_b6ae2df5,
  @DisplayName = @DisplayName_b6ae2df5,
  @Description = @Description_b6ae2df5,
  @Category = @Category_b6ae2df5,
  @Category_Clear = 1,
  @Type = @Type_b6ae2df5,
  @Length = @Length_b6ae2df5,
  @Length_Clear = 1,
  @Precision = @Precision_b6ae2df5,
  @Precision_Clear = 1,
  @Scale = @Scale_b6ae2df5,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_b6ae2df5,
  @DefaultValue = @DefaultValue_b6ae2df5,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_b6ae2df5,
  @IsUniqueKey = @IsUniqueKey_b6ae2df5,
  @IsReadOnly = @IsReadOnly_b6ae2df5,
  @IsRequired = @IsRequired_b6ae2df5,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_b6ae2df5,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_b6ae2df5,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_b6ae2df5,
  @Configuration = @Configuration_b6ae2df5,
  @Configuration_Clear = 1,
  @Status = @Status_b6ae2df5,
  @IsCustom = @IsCustom_b6ae2df5,
  @MetadataSource = @MetadataSource_b6ae2df5;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_93af0e3d UNIQUEIDENTIFIER,
@IntegrationObjectID_93af0e3d UNIQUEIDENTIFIER,
@Name_93af0e3d NVARCHAR(255),
@DisplayName_93af0e3d NVARCHAR(255),
@Description_93af0e3d NVARCHAR(MAX),
@Category_93af0e3d NVARCHAR(100),
@Type_93af0e3d NVARCHAR(100),
@Length_93af0e3d INT,
@Precision_93af0e3d INT,
@Scale_93af0e3d INT,
@AllowsNull_93af0e3d BIT,
@DefaultValue_93af0e3d NVARCHAR(255),
@IsPrimaryKey_93af0e3d BIT,
@IsUniqueKey_93af0e3d BIT,
@IsReadOnly_93af0e3d BIT,
@IsRequired_93af0e3d BIT,
@RelatedIntegrationObjectID_93af0e3d UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_93af0e3d NVARCHAR(255),
@Sequence_93af0e3d INT,
@Configuration_93af0e3d NVARCHAR(MAX),
@Status_93af0e3d NVARCHAR(25),
@IsCustom_93af0e3d BIT,
@MetadataSource_93af0e3d NVARCHAR(20)
SET
  @ID_93af0e3d = '0ECBA1A9-9441-4421-974E-3D279F4AE075'
SET
  @IntegrationObjectID_93af0e3d = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_93af0e3d = N'id'
SET
  @DisplayName_93af0e3d = N'ID'
SET
  @Description_93af0e3d = N'Internal Adaptive time stratum ID.'
SET
  @Type_93af0e3d = N'nvarchar'
SET
  @Length_93af0e3d = 64
SET
  @AllowsNull_93af0e3d = 0
SET
  @IsPrimaryKey_93af0e3d = 1
SET
  @IsUniqueKey_93af0e3d = 1
SET
  @IsReadOnly_93af0e3d = 1
SET
  @IsRequired_93af0e3d = 1
SET
  @Sequence_93af0e3d = 1
SET
  @Status_93af0e3d = N'Active'
SET
  @IsCustom_93af0e3d = 0
SET
  @MetadataSource_93af0e3d = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_93af0e3d,
  @IntegrationObjectID = @IntegrationObjectID_93af0e3d,
  @Name = @Name_93af0e3d,
  @DisplayName = @DisplayName_93af0e3d,
  @Description = @Description_93af0e3d,
  @Category = @Category_93af0e3d,
  @Category_Clear = 1,
  @Type = @Type_93af0e3d,
  @Length = @Length_93af0e3d,
  @Precision = @Precision_93af0e3d,
  @Precision_Clear = 1,
  @Scale = @Scale_93af0e3d,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_93af0e3d,
  @DefaultValue = @DefaultValue_93af0e3d,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_93af0e3d,
  @IsUniqueKey = @IsUniqueKey_93af0e3d,
  @IsReadOnly = @IsReadOnly_93af0e3d,
  @IsRequired = @IsRequired_93af0e3d,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_93af0e3d,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_93af0e3d,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_93af0e3d,
  @Configuration = @Configuration_93af0e3d,
  @Configuration_Clear = 1,
  @Status = @Status_93af0e3d,
  @IsCustom = @IsCustom_93af0e3d,
  @MetadataSource = @MetadataSource_93af0e3d;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1f51d3a5 UNIQUEIDENTIFIER,
@IntegrationObjectID_1f51d3a5 UNIQUEIDENTIFIER,
@Name_1f51d3a5 NVARCHAR(255),
@DisplayName_1f51d3a5 NVARCHAR(255),
@Description_1f51d3a5 NVARCHAR(MAX),
@Category_1f51d3a5 NVARCHAR(100),
@Type_1f51d3a5 NVARCHAR(100),
@Length_1f51d3a5 INT,
@Precision_1f51d3a5 INT,
@Scale_1f51d3a5 INT,
@AllowsNull_1f51d3a5 BIT,
@DefaultValue_1f51d3a5 NVARCHAR(255),
@IsPrimaryKey_1f51d3a5 BIT,
@IsUniqueKey_1f51d3a5 BIT,
@IsReadOnly_1f51d3a5 BIT,
@IsRequired_1f51d3a5 BIT,
@RelatedIntegrationObjectID_1f51d3a5 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1f51d3a5 NVARCHAR(255),
@Sequence_1f51d3a5 INT,
@Configuration_1f51d3a5 NVARCHAR(MAX),
@Status_1f51d3a5 NVARCHAR(25),
@IsCustom_1f51d3a5 BIT,
@MetadataSource_1f51d3a5 NVARCHAR(20)
SET
  @ID_1f51d3a5 = '20C89DD3-8F5F-4FB5-9F86-E37266A3E1C7'
SET
  @IntegrationObjectID_1f51d3a5 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_1f51d3a5 = N'calendarId'
SET
  @DisplayName_1f51d3a5 = N'Calendar ID'
SET
  @Description_1f51d3a5 = N'Owning fiscal calendar ID.'
SET
  @Type_1f51d3a5 = N'nvarchar'
SET
  @Length_1f51d3a5 = 64
SET
  @AllowsNull_1f51d3a5 = 1
SET
  @IsPrimaryKey_1f51d3a5 = 0
SET
  @IsUniqueKey_1f51d3a5 = 0
SET
  @IsReadOnly_1f51d3a5 = 1
SET
  @IsRequired_1f51d3a5 = 0
SET
  @RelatedIntegrationObjectID_1f51d3a5 = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @RelatedIntegrationObjectFieldName_1f51d3a5 = N'id'
SET
  @Sequence_1f51d3a5 = 2
SET
  @Status_1f51d3a5 = N'Active'
SET
  @IsCustom_1f51d3a5 = 0
SET
  @MetadataSource_1f51d3a5 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1f51d3a5,
  @IntegrationObjectID = @IntegrationObjectID_1f51d3a5,
  @Name = @Name_1f51d3a5,
  @DisplayName = @DisplayName_1f51d3a5,
  @Description = @Description_1f51d3a5,
  @Category = @Category_1f51d3a5,
  @Category_Clear = 1,
  @Type = @Type_1f51d3a5,
  @Length = @Length_1f51d3a5,
  @Precision = @Precision_1f51d3a5,
  @Precision_Clear = 1,
  @Scale = @Scale_1f51d3a5,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1f51d3a5,
  @DefaultValue = @DefaultValue_1f51d3a5,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1f51d3a5,
  @IsUniqueKey = @IsUniqueKey_1f51d3a5,
  @IsReadOnly = @IsReadOnly_1f51d3a5,
  @IsRequired = @IsRequired_1f51d3a5,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1f51d3a5,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1f51d3a5,
  @Sequence = @Sequence_1f51d3a5,
  @Configuration = @Configuration_1f51d3a5,
  @Configuration_Clear = 1,
  @Status = @Status_1f51d3a5,
  @IsCustom = @IsCustom_1f51d3a5,
  @MetadataSource = @MetadataSource_1f51d3a5;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_45cd4f11 UNIQUEIDENTIFIER,
@IntegrationObjectID_45cd4f11 UNIQUEIDENTIFIER,
@Name_45cd4f11 NVARCHAR(255),
@DisplayName_45cd4f11 NVARCHAR(255),
@Description_45cd4f11 NVARCHAR(MAX),
@Category_45cd4f11 NVARCHAR(100),
@Type_45cd4f11 NVARCHAR(100),
@Length_45cd4f11 INT,
@Precision_45cd4f11 INT,
@Scale_45cd4f11 INT,
@AllowsNull_45cd4f11 BIT,
@DefaultValue_45cd4f11 NVARCHAR(255),
@IsPrimaryKey_45cd4f11 BIT,
@IsUniqueKey_45cd4f11 BIT,
@IsReadOnly_45cd4f11 BIT,
@IsRequired_45cd4f11 BIT,
@RelatedIntegrationObjectID_45cd4f11 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_45cd4f11 NVARCHAR(255),
@Sequence_45cd4f11 INT,
@Configuration_45cd4f11 NVARCHAR(MAX),
@Status_45cd4f11 NVARCHAR(25),
@IsCustom_45cd4f11 BIT,
@MetadataSource_45cd4f11 NVARCHAR(20)
SET
  @ID_45cd4f11 = '7B6E9560-295F-415B-992F-7EA63B92161A'
SET
  @IntegrationObjectID_45cd4f11 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_45cd4f11 = N'parentId'
SET
  @DisplayName_45cd4f11 = N'Parent ID'
SET
  @Description_45cd4f11 = N'Parent time stratum ID when nested.'
SET
  @Type_45cd4f11 = N'nvarchar'
SET
  @Length_45cd4f11 = 64
SET
  @AllowsNull_45cd4f11 = 1
SET
  @IsPrimaryKey_45cd4f11 = 0
SET
  @IsUniqueKey_45cd4f11 = 0
SET
  @IsReadOnly_45cd4f11 = 1
SET
  @IsRequired_45cd4f11 = 0
SET
  @Sequence_45cd4f11 = 3
SET
  @Status_45cd4f11 = N'Active'
SET
  @IsCustom_45cd4f11 = 0
SET
  @MetadataSource_45cd4f11 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_45cd4f11,
  @IntegrationObjectID = @IntegrationObjectID_45cd4f11,
  @Name = @Name_45cd4f11,
  @DisplayName = @DisplayName_45cd4f11,
  @Description = @Description_45cd4f11,
  @Category = @Category_45cd4f11,
  @Category_Clear = 1,
  @Type = @Type_45cd4f11,
  @Length = @Length_45cd4f11,
  @Precision = @Precision_45cd4f11,
  @Precision_Clear = 1,
  @Scale = @Scale_45cd4f11,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_45cd4f11,
  @DefaultValue = @DefaultValue_45cd4f11,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_45cd4f11,
  @IsUniqueKey = @IsUniqueKey_45cd4f11,
  @IsReadOnly = @IsReadOnly_45cd4f11,
  @IsRequired = @IsRequired_45cd4f11,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_45cd4f11,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_45cd4f11,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_45cd4f11,
  @Configuration = @Configuration_45cd4f11,
  @Configuration_Clear = 1,
  @Status = @Status_45cd4f11,
  @IsCustom = @IsCustom_45cd4f11,
  @MetadataSource = @MetadataSource_45cd4f11;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_4ae296d7 UNIQUEIDENTIFIER,
@IntegrationObjectID_4ae296d7 UNIQUEIDENTIFIER,
@Name_4ae296d7 NVARCHAR(255),
@DisplayName_4ae296d7 NVARCHAR(255),
@Description_4ae296d7 NVARCHAR(MAX),
@Category_4ae296d7 NVARCHAR(100),
@Type_4ae296d7 NVARCHAR(100),
@Length_4ae296d7 INT,
@Precision_4ae296d7 INT,
@Scale_4ae296d7 INT,
@AllowsNull_4ae296d7 BIT,
@DefaultValue_4ae296d7 NVARCHAR(255),
@IsPrimaryKey_4ae296d7 BIT,
@IsUniqueKey_4ae296d7 BIT,
@IsReadOnly_4ae296d7 BIT,
@IsRequired_4ae296d7 BIT,
@RelatedIntegrationObjectID_4ae296d7 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_4ae296d7 NVARCHAR(255),
@Sequence_4ae296d7 INT,
@Configuration_4ae296d7 NVARCHAR(MAX),
@Status_4ae296d7 NVARCHAR(25),
@IsCustom_4ae296d7 BIT,
@MetadataSource_4ae296d7 NVARCHAR(20)
SET
  @ID_4ae296d7 = '1F160BB0-A677-45B4-A14E-124E1D248962'
SET
  @IntegrationObjectID_4ae296d7 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_4ae296d7 = N'code'
SET
  @DisplayName_4ae296d7 = N'Code'
SET
  @Description_4ae296d7 = N'Stratum code (for example, year, qtr, month).'
SET
  @Type_4ae296d7 = N'nvarchar'
SET
  @Length_4ae296d7 = 64
SET
  @AllowsNull_4ae296d7 = 1
SET
  @IsPrimaryKey_4ae296d7 = 0
SET
  @IsUniqueKey_4ae296d7 = 0
SET
  @IsReadOnly_4ae296d7 = 1
SET
  @IsRequired_4ae296d7 = 0
SET
  @Sequence_4ae296d7 = 4
SET
  @Status_4ae296d7 = N'Active'
SET
  @IsCustom_4ae296d7 = 0
SET
  @MetadataSource_4ae296d7 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_4ae296d7,
  @IntegrationObjectID = @IntegrationObjectID_4ae296d7,
  @Name = @Name_4ae296d7,
  @DisplayName = @DisplayName_4ae296d7,
  @Description = @Description_4ae296d7,
  @Category = @Category_4ae296d7,
  @Category_Clear = 1,
  @Type = @Type_4ae296d7,
  @Length = @Length_4ae296d7,
  @Precision = @Precision_4ae296d7,
  @Precision_Clear = 1,
  @Scale = @Scale_4ae296d7,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_4ae296d7,
  @DefaultValue = @DefaultValue_4ae296d7,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_4ae296d7,
  @IsUniqueKey = @IsUniqueKey_4ae296d7,
  @IsReadOnly = @IsReadOnly_4ae296d7,
  @IsRequired = @IsRequired_4ae296d7,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_4ae296d7,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_4ae296d7,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_4ae296d7,
  @Configuration = @Configuration_4ae296d7,
  @Configuration_Clear = 1,
  @Status = @Status_4ae296d7,
  @IsCustom = @IsCustom_4ae296d7,
  @MetadataSource = @MetadataSource_4ae296d7;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e7152546 UNIQUEIDENTIFIER,
@IntegrationObjectID_e7152546 UNIQUEIDENTIFIER,
@Name_e7152546 NVARCHAR(255),
@DisplayName_e7152546 NVARCHAR(255),
@Description_e7152546 NVARCHAR(MAX),
@Category_e7152546 NVARCHAR(100),
@Type_e7152546 NVARCHAR(100),
@Length_e7152546 INT,
@Precision_e7152546 INT,
@Scale_e7152546 INT,
@AllowsNull_e7152546 BIT,
@DefaultValue_e7152546 NVARCHAR(255),
@IsPrimaryKey_e7152546 BIT,
@IsUniqueKey_e7152546 BIT,
@IsReadOnly_e7152546 BIT,
@IsRequired_e7152546 BIT,
@RelatedIntegrationObjectID_e7152546 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e7152546 NVARCHAR(255),
@Sequence_e7152546 INT,
@Configuration_e7152546 NVARCHAR(MAX),
@Status_e7152546 NVARCHAR(25),
@IsCustom_e7152546 BIT,
@MetadataSource_e7152546 NVARCHAR(20)
SET
  @ID_e7152546 = 'C60C6451-A393-4780-A4F0-A767305F60BB'
SET
  @IntegrationObjectID_e7152546 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_e7152546 = N'label'
SET
  @DisplayName_e7152546 = N'Label'
SET
  @Description_e7152546 = N'Display label for the stratum.'
SET
  @Type_e7152546 = N'nvarchar'
SET
  @Length_e7152546 = 128
SET
  @AllowsNull_e7152546 = 1
SET
  @IsPrimaryKey_e7152546 = 0
SET
  @IsUniqueKey_e7152546 = 0
SET
  @IsReadOnly_e7152546 = 1
SET
  @IsRequired_e7152546 = 0
SET
  @Sequence_e7152546 = 5
SET
  @Status_e7152546 = N'Active'
SET
  @IsCustom_e7152546 = 0
SET
  @MetadataSource_e7152546 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e7152546,
  @IntegrationObjectID = @IntegrationObjectID_e7152546,
  @Name = @Name_e7152546,
  @DisplayName = @DisplayName_e7152546,
  @Description = @Description_e7152546,
  @Category = @Category_e7152546,
  @Category_Clear = 1,
  @Type = @Type_e7152546,
  @Length = @Length_e7152546,
  @Precision = @Precision_e7152546,
  @Precision_Clear = 1,
  @Scale = @Scale_e7152546,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e7152546,
  @DefaultValue = @DefaultValue_e7152546,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e7152546,
  @IsUniqueKey = @IsUniqueKey_e7152546,
  @IsReadOnly = @IsReadOnly_e7152546,
  @IsRequired = @IsRequired_e7152546,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e7152546,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e7152546,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e7152546,
  @Configuration = @Configuration_e7152546,
  @Configuration_Clear = 1,
  @Status = @Status_e7152546,
  @IsCustom = @IsCustom_e7152546,
  @MetadataSource = @MetadataSource_e7152546;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_d32a0d4d UNIQUEIDENTIFIER,
@IntegrationObjectID_d32a0d4d UNIQUEIDENTIFIER,
@Name_d32a0d4d NVARCHAR(255),
@DisplayName_d32a0d4d NVARCHAR(255),
@Description_d32a0d4d NVARCHAR(MAX),
@Category_d32a0d4d NVARCHAR(100),
@Type_d32a0d4d NVARCHAR(100),
@Length_d32a0d4d INT,
@Precision_d32a0d4d INT,
@Scale_d32a0d4d INT,
@AllowsNull_d32a0d4d BIT,
@DefaultValue_d32a0d4d NVARCHAR(255),
@IsPrimaryKey_d32a0d4d BIT,
@IsUniqueKey_d32a0d4d BIT,
@IsReadOnly_d32a0d4d BIT,
@IsRequired_d32a0d4d BIT,
@RelatedIntegrationObjectID_d32a0d4d UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_d32a0d4d NVARCHAR(255),
@Sequence_d32a0d4d INT,
@Configuration_d32a0d4d NVARCHAR(MAX),
@Status_d32a0d4d NVARCHAR(25),
@IsCustom_d32a0d4d BIT,
@MetadataSource_d32a0d4d NVARCHAR(20)
SET
  @ID_d32a0d4d = 'C331C62F-9300-4D4F-BA9B-12E588816B17'
SET
  @IntegrationObjectID_d32a0d4d = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_d32a0d4d = N'shortName'
SET
  @DisplayName_d32a0d4d = N'Short Name'
SET
  @Description_d32a0d4d = N'Abbreviated stratum name.'
SET
  @Type_d32a0d4d = N'nvarchar'
SET
  @Length_d32a0d4d = 64
SET
  @AllowsNull_d32a0d4d = 1
SET
  @IsPrimaryKey_d32a0d4d = 0
SET
  @IsUniqueKey_d32a0d4d = 0
SET
  @IsReadOnly_d32a0d4d = 1
SET
  @IsRequired_d32a0d4d = 0
SET
  @Sequence_d32a0d4d = 6
SET
  @Status_d32a0d4d = N'Active'
SET
  @IsCustom_d32a0d4d = 0
SET
  @MetadataSource_d32a0d4d = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_d32a0d4d,
  @IntegrationObjectID = @IntegrationObjectID_d32a0d4d,
  @Name = @Name_d32a0d4d,
  @DisplayName = @DisplayName_d32a0d4d,
  @Description = @Description_d32a0d4d,
  @Category = @Category_d32a0d4d,
  @Category_Clear = 1,
  @Type = @Type_d32a0d4d,
  @Length = @Length_d32a0d4d,
  @Precision = @Precision_d32a0d4d,
  @Precision_Clear = 1,
  @Scale = @Scale_d32a0d4d,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_d32a0d4d,
  @DefaultValue = @DefaultValue_d32a0d4d,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_d32a0d4d,
  @IsUniqueKey = @IsUniqueKey_d32a0d4d,
  @IsReadOnly = @IsReadOnly_d32a0d4d,
  @IsRequired = @IsRequired_d32a0d4d,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_d32a0d4d,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_d32a0d4d,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_d32a0d4d,
  @Configuration = @Configuration_d32a0d4d,
  @Configuration_Clear = 1,
  @Status = @Status_d32a0d4d,
  @IsCustom = @IsCustom_d32a0d4d,
  @MetadataSource = @MetadataSource_d32a0d4d;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a49d5cb0 UNIQUEIDENTIFIER,
@IntegrationObjectID_a49d5cb0 UNIQUEIDENTIFIER,
@Name_a49d5cb0 NVARCHAR(255),
@DisplayName_a49d5cb0 NVARCHAR(255),
@Description_a49d5cb0 NVARCHAR(MAX),
@Category_a49d5cb0 NVARCHAR(100),
@Type_a49d5cb0 NVARCHAR(100),
@Length_a49d5cb0 INT,
@Precision_a49d5cb0 INT,
@Scale_a49d5cb0 INT,
@AllowsNull_a49d5cb0 BIT,
@DefaultValue_a49d5cb0 NVARCHAR(255),
@IsPrimaryKey_a49d5cb0 BIT,
@IsUniqueKey_a49d5cb0 BIT,
@IsReadOnly_a49d5cb0 BIT,
@IsRequired_a49d5cb0 BIT,
@RelatedIntegrationObjectID_a49d5cb0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a49d5cb0 NVARCHAR(255),
@Sequence_a49d5cb0 INT,
@Configuration_a49d5cb0 NVARCHAR(MAX),
@Status_a49d5cb0 NVARCHAR(25),
@IsCustom_a49d5cb0 BIT,
@MetadataSource_a49d5cb0 NVARCHAR(20)
SET
  @ID_a49d5cb0 = 'A687A8BE-2296-45CC-94D9-64E299D82884'
SET
  @IntegrationObjectID_a49d5cb0 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_a49d5cb0 = N'isDefault'
SET
  @DisplayName_a49d5cb0 = N'Is Default'
SET
  @Description_a49d5cb0 = N'Whether this is the default planning stratum.'
SET
  @Type_a49d5cb0 = N'boolean'
SET
  @AllowsNull_a49d5cb0 = 1
SET
  @IsPrimaryKey_a49d5cb0 = 0
SET
  @IsUniqueKey_a49d5cb0 = 0
SET
  @IsReadOnly_a49d5cb0 = 1
SET
  @IsRequired_a49d5cb0 = 0
SET
  @Sequence_a49d5cb0 = 7
SET
  @Status_a49d5cb0 = N'Active'
SET
  @IsCustom_a49d5cb0 = 0
SET
  @MetadataSource_a49d5cb0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a49d5cb0,
  @IntegrationObjectID = @IntegrationObjectID_a49d5cb0,
  @Name = @Name_a49d5cb0,
  @DisplayName = @DisplayName_a49d5cb0,
  @Description = @Description_a49d5cb0,
  @Category = @Category_a49d5cb0,
  @Category_Clear = 1,
  @Type = @Type_a49d5cb0,
  @Length = @Length_a49d5cb0,
  @Length_Clear = 1,
  @Precision = @Precision_a49d5cb0,
  @Precision_Clear = 1,
  @Scale = @Scale_a49d5cb0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a49d5cb0,
  @DefaultValue = @DefaultValue_a49d5cb0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a49d5cb0,
  @IsUniqueKey = @IsUniqueKey_a49d5cb0,
  @IsReadOnly = @IsReadOnly_a49d5cb0,
  @IsRequired = @IsRequired_a49d5cb0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a49d5cb0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a49d5cb0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a49d5cb0,
  @Configuration = @Configuration_a49d5cb0,
  @Configuration_Clear = 1,
  @Status = @Status_a49d5cb0,
  @IsCustom = @IsCustom_a49d5cb0,
  @MetadataSource = @MetadataSource_a49d5cb0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f213efaa UNIQUEIDENTIFIER,
@IntegrationObjectID_f213efaa UNIQUEIDENTIFIER,
@Name_f213efaa NVARCHAR(255),
@DisplayName_f213efaa NVARCHAR(255),
@Description_f213efaa NVARCHAR(MAX),
@Category_f213efaa NVARCHAR(100),
@Type_f213efaa NVARCHAR(100),
@Length_f213efaa INT,
@Precision_f213efaa INT,
@Scale_f213efaa INT,
@AllowsNull_f213efaa BIT,
@DefaultValue_f213efaa NVARCHAR(255),
@IsPrimaryKey_f213efaa BIT,
@IsUniqueKey_f213efaa BIT,
@IsReadOnly_f213efaa BIT,
@IsRequired_f213efaa BIT,
@RelatedIntegrationObjectID_f213efaa UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f213efaa NVARCHAR(255),
@Sequence_f213efaa INT,
@Configuration_f213efaa NVARCHAR(MAX),
@Status_f213efaa NVARCHAR(25),
@IsCustom_f213efaa BIT,
@MetadataSource_f213efaa NVARCHAR(20)
SET
  @ID_f213efaa = '49848A44-DAF1-4F80-8ED4-4CB0B06EBAE0'
SET
  @IntegrationObjectID_f213efaa = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @Name_f213efaa = N'inUse'
SET
  @DisplayName_f213efaa = N'In Use'
SET
  @Description_f213efaa = N'Whether this stratum is actively used.'
SET
  @Type_f213efaa = N'boolean'
SET
  @AllowsNull_f213efaa = 1
SET
  @IsPrimaryKey_f213efaa = 0
SET
  @IsUniqueKey_f213efaa = 0
SET
  @IsReadOnly_f213efaa = 1
SET
  @IsRequired_f213efaa = 0
SET
  @Sequence_f213efaa = 8
SET
  @Status_f213efaa = N'Active'
SET
  @IsCustom_f213efaa = 0
SET
  @MetadataSource_f213efaa = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f213efaa,
  @IntegrationObjectID = @IntegrationObjectID_f213efaa,
  @Name = @Name_f213efaa,
  @DisplayName = @DisplayName_f213efaa,
  @Description = @Description_f213efaa,
  @Category = @Category_f213efaa,
  @Category_Clear = 1,
  @Type = @Type_f213efaa,
  @Length = @Length_f213efaa,
  @Length_Clear = 1,
  @Precision = @Precision_f213efaa,
  @Precision_Clear = 1,
  @Scale = @Scale_f213efaa,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f213efaa,
  @DefaultValue = @DefaultValue_f213efaa,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f213efaa,
  @IsUniqueKey = @IsUniqueKey_f213efaa,
  @IsReadOnly = @IsReadOnly_f213efaa,
  @IsRequired = @IsRequired_f213efaa,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f213efaa,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f213efaa,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f213efaa,
  @Configuration = @Configuration_f213efaa,
  @Configuration_Clear = 1,
  @Status = @Status_f213efaa,
  @IsCustom = @IsCustom_f213efaa,
  @MetadataSource = @MetadataSource_f213efaa;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_5cb0ffb3 UNIQUEIDENTIFIER,
@IntegrationObjectID_5cb0ffb3 UNIQUEIDENTIFIER,
@Name_5cb0ffb3 NVARCHAR(255),
@DisplayName_5cb0ffb3 NVARCHAR(255),
@Description_5cb0ffb3 NVARCHAR(MAX),
@Category_5cb0ffb3 NVARCHAR(100),
@Type_5cb0ffb3 NVARCHAR(100),
@Length_5cb0ffb3 INT,
@Precision_5cb0ffb3 INT,
@Scale_5cb0ffb3 INT,
@AllowsNull_5cb0ffb3 BIT,
@DefaultValue_5cb0ffb3 NVARCHAR(255),
@IsPrimaryKey_5cb0ffb3 BIT,
@IsUniqueKey_5cb0ffb3 BIT,
@IsReadOnly_5cb0ffb3 BIT,
@IsRequired_5cb0ffb3 BIT,
@RelatedIntegrationObjectID_5cb0ffb3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_5cb0ffb3 NVARCHAR(255),
@Sequence_5cb0ffb3 INT,
@Configuration_5cb0ffb3 NVARCHAR(MAX),
@Status_5cb0ffb3 NVARCHAR(25),
@IsCustom_5cb0ffb3 BIT,
@MetadataSource_5cb0ffb3 NVARCHAR(20)
SET
  @ID_5cb0ffb3 = '7D07546F-0E7B-4543-A760-1A3603D3A833'
SET
  @IntegrationObjectID_5cb0ffb3 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_5cb0ffb3 = N'id'
SET
  @DisplayName_5cb0ffb3 = N'ID'
SET
  @Description_5cb0ffb3 = N'Internal Adaptive time period ID.'
SET
  @Type_5cb0ffb3 = N'nvarchar'
SET
  @Length_5cb0ffb3 = 64
SET
  @AllowsNull_5cb0ffb3 = 0
SET
  @IsPrimaryKey_5cb0ffb3 = 1
SET
  @IsUniqueKey_5cb0ffb3 = 1
SET
  @IsReadOnly_5cb0ffb3 = 1
SET
  @IsRequired_5cb0ffb3 = 1
SET
  @Sequence_5cb0ffb3 = 1
SET
  @Status_5cb0ffb3 = N'Active'
SET
  @IsCustom_5cb0ffb3 = 0
SET
  @MetadataSource_5cb0ffb3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_5cb0ffb3,
  @IntegrationObjectID = @IntegrationObjectID_5cb0ffb3,
  @Name = @Name_5cb0ffb3,
  @DisplayName = @DisplayName_5cb0ffb3,
  @Description = @Description_5cb0ffb3,
  @Category = @Category_5cb0ffb3,
  @Category_Clear = 1,
  @Type = @Type_5cb0ffb3,
  @Length = @Length_5cb0ffb3,
  @Precision = @Precision_5cb0ffb3,
  @Precision_Clear = 1,
  @Scale = @Scale_5cb0ffb3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_5cb0ffb3,
  @DefaultValue = @DefaultValue_5cb0ffb3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_5cb0ffb3,
  @IsUniqueKey = @IsUniqueKey_5cb0ffb3,
  @IsReadOnly = @IsReadOnly_5cb0ffb3,
  @IsRequired = @IsRequired_5cb0ffb3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_5cb0ffb3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_5cb0ffb3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_5cb0ffb3,
  @Configuration = @Configuration_5cb0ffb3,
  @Configuration_Clear = 1,
  @Status = @Status_5cb0ffb3,
  @IsCustom = @IsCustom_5cb0ffb3,
  @MetadataSource = @MetadataSource_5cb0ffb3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_90933f4f UNIQUEIDENTIFIER,
@IntegrationObjectID_90933f4f UNIQUEIDENTIFIER,
@Name_90933f4f NVARCHAR(255),
@DisplayName_90933f4f NVARCHAR(255),
@Description_90933f4f NVARCHAR(MAX),
@Category_90933f4f NVARCHAR(100),
@Type_90933f4f NVARCHAR(100),
@Length_90933f4f INT,
@Precision_90933f4f INT,
@Scale_90933f4f INT,
@AllowsNull_90933f4f BIT,
@DefaultValue_90933f4f NVARCHAR(255),
@IsPrimaryKey_90933f4f BIT,
@IsUniqueKey_90933f4f BIT,
@IsReadOnly_90933f4f BIT,
@IsRequired_90933f4f BIT,
@RelatedIntegrationObjectID_90933f4f UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_90933f4f NVARCHAR(255),
@Sequence_90933f4f INT,
@Configuration_90933f4f NVARCHAR(MAX),
@Status_90933f4f NVARCHAR(25),
@IsCustom_90933f4f BIT,
@MetadataSource_90933f4f NVARCHAR(20)
SET
  @ID_90933f4f = 'E752942C-86CE-4657-A51B-85DF574D010F'
SET
  @IntegrationObjectID_90933f4f = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_90933f4f = N'calendarId'
SET
  @DisplayName_90933f4f = N'Calendar ID'
SET
  @Description_90933f4f = N'Owning fiscal calendar ID.'
SET
  @Type_90933f4f = N'nvarchar'
SET
  @Length_90933f4f = 64
SET
  @AllowsNull_90933f4f = 1
SET
  @IsPrimaryKey_90933f4f = 0
SET
  @IsUniqueKey_90933f4f = 0
SET
  @IsReadOnly_90933f4f = 1
SET
  @IsRequired_90933f4f = 0
SET
  @RelatedIntegrationObjectID_90933f4f = 'BC570068-8708-497B-A4A6-380B7F26BE1F'
SET
  @RelatedIntegrationObjectFieldName_90933f4f = N'id'
SET
  @Sequence_90933f4f = 2
SET
  @Status_90933f4f = N'Active'
SET
  @IsCustom_90933f4f = 0
SET
  @MetadataSource_90933f4f = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_90933f4f,
  @IntegrationObjectID = @IntegrationObjectID_90933f4f,
  @Name = @Name_90933f4f,
  @DisplayName = @DisplayName_90933f4f,
  @Description = @Description_90933f4f,
  @Category = @Category_90933f4f,
  @Category_Clear = 1,
  @Type = @Type_90933f4f,
  @Length = @Length_90933f4f,
  @Precision = @Precision_90933f4f,
  @Precision_Clear = 1,
  @Scale = @Scale_90933f4f,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_90933f4f,
  @DefaultValue = @DefaultValue_90933f4f,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_90933f4f,
  @IsUniqueKey = @IsUniqueKey_90933f4f,
  @IsReadOnly = @IsReadOnly_90933f4f,
  @IsRequired = @IsRequired_90933f4f,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_90933f4f,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_90933f4f,
  @Sequence = @Sequence_90933f4f,
  @Configuration = @Configuration_90933f4f,
  @Configuration_Clear = 1,
  @Status = @Status_90933f4f,
  @IsCustom = @IsCustom_90933f4f,
  @MetadataSource = @MetadataSource_90933f4f;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_6f274d77 UNIQUEIDENTIFIER,
@IntegrationObjectID_6f274d77 UNIQUEIDENTIFIER,
@Name_6f274d77 NVARCHAR(255),
@DisplayName_6f274d77 NVARCHAR(255),
@Description_6f274d77 NVARCHAR(MAX),
@Category_6f274d77 NVARCHAR(100),
@Type_6f274d77 NVARCHAR(100),
@Length_6f274d77 INT,
@Precision_6f274d77 INT,
@Scale_6f274d77 INT,
@AllowsNull_6f274d77 BIT,
@DefaultValue_6f274d77 NVARCHAR(255),
@IsPrimaryKey_6f274d77 BIT,
@IsUniqueKey_6f274d77 BIT,
@IsReadOnly_6f274d77 BIT,
@IsRequired_6f274d77 BIT,
@RelatedIntegrationObjectID_6f274d77 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_6f274d77 NVARCHAR(255),
@Sequence_6f274d77 INT,
@Configuration_6f274d77 NVARCHAR(MAX),
@Status_6f274d77 NVARCHAR(25),
@IsCustom_6f274d77 BIT,
@MetadataSource_6f274d77 NVARCHAR(20)
SET
  @ID_6f274d77 = 'D9368B16-EAA3-433A-842F-CB4E13F92FD0'
SET
  @IntegrationObjectID_6f274d77 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_6f274d77 = N'stratumId'
SET
  @DisplayName_6f274d77 = N'Stratum ID'
SET
  @Description_6f274d77 = N'Time stratum ID (Year, Quarter, Month).'
SET
  @Type_6f274d77 = N'nvarchar'
SET
  @Length_6f274d77 = 64
SET
  @AllowsNull_6f274d77 = 1
SET
  @IsPrimaryKey_6f274d77 = 0
SET
  @IsUniqueKey_6f274d77 = 0
SET
  @IsReadOnly_6f274d77 = 1
SET
  @IsRequired_6f274d77 = 0
SET
  @RelatedIntegrationObjectID_6f274d77 = '12E4C549-C9B6-468F-9357-630C04B18A59'
SET
  @RelatedIntegrationObjectFieldName_6f274d77 = N'id'
SET
  @Sequence_6f274d77 = 3
SET
  @Status_6f274d77 = N'Active'
SET
  @IsCustom_6f274d77 = 0
SET
  @MetadataSource_6f274d77 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_6f274d77,
  @IntegrationObjectID = @IntegrationObjectID_6f274d77,
  @Name = @Name_6f274d77,
  @DisplayName = @DisplayName_6f274d77,
  @Description = @Description_6f274d77,
  @Category = @Category_6f274d77,
  @Category_Clear = 1,
  @Type = @Type_6f274d77,
  @Length = @Length_6f274d77,
  @Precision = @Precision_6f274d77,
  @Precision_Clear = 1,
  @Scale = @Scale_6f274d77,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_6f274d77,
  @DefaultValue = @DefaultValue_6f274d77,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_6f274d77,
  @IsUniqueKey = @IsUniqueKey_6f274d77,
  @IsReadOnly = @IsReadOnly_6f274d77,
  @IsRequired = @IsRequired_6f274d77,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_6f274d77,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_6f274d77,
  @Sequence = @Sequence_6f274d77,
  @Configuration = @Configuration_6f274d77,
  @Configuration_Clear = 1,
  @Status = @Status_6f274d77,
  @IsCustom = @IsCustom_6f274d77,
  @MetadataSource = @MetadataSource_6f274d77;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_83bc441d UNIQUEIDENTIFIER,
@IntegrationObjectID_83bc441d UNIQUEIDENTIFIER,
@Name_83bc441d NVARCHAR(255),
@DisplayName_83bc441d NVARCHAR(255),
@Description_83bc441d NVARCHAR(MAX),
@Category_83bc441d NVARCHAR(100),
@Type_83bc441d NVARCHAR(100),
@Length_83bc441d INT,
@Precision_83bc441d INT,
@Scale_83bc441d INT,
@AllowsNull_83bc441d BIT,
@DefaultValue_83bc441d NVARCHAR(255),
@IsPrimaryKey_83bc441d BIT,
@IsUniqueKey_83bc441d BIT,
@IsReadOnly_83bc441d BIT,
@IsRequired_83bc441d BIT,
@RelatedIntegrationObjectID_83bc441d UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_83bc441d NVARCHAR(255),
@Sequence_83bc441d INT,
@Configuration_83bc441d NVARCHAR(MAX),
@Status_83bc441d NVARCHAR(25),
@IsCustom_83bc441d BIT,
@MetadataSource_83bc441d NVARCHAR(20)
SET
  @ID_83bc441d = '38C34E90-8B79-462F-A3EC-B7C451E76970'
SET
  @IntegrationObjectID_83bc441d = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_83bc441d = N'parentId'
SET
  @DisplayName_83bc441d = N'Parent ID'
SET
  @Description_83bc441d = N'Parent period ID (for example, quarter or year).'
SET
  @Type_83bc441d = N'nvarchar'
SET
  @Length_83bc441d = 64
SET
  @AllowsNull_83bc441d = 1
SET
  @IsPrimaryKey_83bc441d = 0
SET
  @IsUniqueKey_83bc441d = 0
SET
  @IsReadOnly_83bc441d = 1
SET
  @IsRequired_83bc441d = 0
SET
  @Sequence_83bc441d = 4
SET
  @Status_83bc441d = N'Active'
SET
  @IsCustom_83bc441d = 0
SET
  @MetadataSource_83bc441d = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_83bc441d,
  @IntegrationObjectID = @IntegrationObjectID_83bc441d,
  @Name = @Name_83bc441d,
  @DisplayName = @DisplayName_83bc441d,
  @Description = @Description_83bc441d,
  @Category = @Category_83bc441d,
  @Category_Clear = 1,
  @Type = @Type_83bc441d,
  @Length = @Length_83bc441d,
  @Precision = @Precision_83bc441d,
  @Precision_Clear = 1,
  @Scale = @Scale_83bc441d,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_83bc441d,
  @DefaultValue = @DefaultValue_83bc441d,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_83bc441d,
  @IsUniqueKey = @IsUniqueKey_83bc441d,
  @IsReadOnly = @IsReadOnly_83bc441d,
  @IsRequired = @IsRequired_83bc441d,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_83bc441d,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_83bc441d,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_83bc441d,
  @Configuration = @Configuration_83bc441d,
  @Configuration_Clear = 1,
  @Status = @Status_83bc441d,
  @IsCustom = @IsCustom_83bc441d,
  @MetadataSource = @MetadataSource_83bc441d;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_b29c5f09 UNIQUEIDENTIFIER,
@IntegrationObjectID_b29c5f09 UNIQUEIDENTIFIER,
@Name_b29c5f09 NVARCHAR(255),
@DisplayName_b29c5f09 NVARCHAR(255),
@Description_b29c5f09 NVARCHAR(MAX),
@Category_b29c5f09 NVARCHAR(100),
@Type_b29c5f09 NVARCHAR(100),
@Length_b29c5f09 INT,
@Precision_b29c5f09 INT,
@Scale_b29c5f09 INT,
@AllowsNull_b29c5f09 BIT,
@DefaultValue_b29c5f09 NVARCHAR(255),
@IsPrimaryKey_b29c5f09 BIT,
@IsUniqueKey_b29c5f09 BIT,
@IsReadOnly_b29c5f09 BIT,
@IsRequired_b29c5f09 BIT,
@RelatedIntegrationObjectID_b29c5f09 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_b29c5f09 NVARCHAR(255),
@Sequence_b29c5f09 INT,
@Configuration_b29c5f09 NVARCHAR(MAX),
@Status_b29c5f09 NVARCHAR(25),
@IsCustom_b29c5f09 BIT,
@MetadataSource_b29c5f09 NVARCHAR(20)
SET
  @ID_b29c5f09 = '89175E34-1921-4CB0-9214-9CF7CCF3AF12'
SET
  @IntegrationObjectID_b29c5f09 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_b29c5f09 = N'code'
SET
  @DisplayName_b29c5f09 = N'Code'
SET
  @Description_b29c5f09 = N'Period code (for example, 04/2021).'
SET
  @Type_b29c5f09 = N'nvarchar'
SET
  @Length_b29c5f09 = 64
SET
  @AllowsNull_b29c5f09 = 1
SET
  @IsPrimaryKey_b29c5f09 = 0
SET
  @IsUniqueKey_b29c5f09 = 0
SET
  @IsReadOnly_b29c5f09 = 1
SET
  @IsRequired_b29c5f09 = 0
SET
  @Sequence_b29c5f09 = 5
SET
  @Status_b29c5f09 = N'Active'
SET
  @IsCustom_b29c5f09 = 0
SET
  @MetadataSource_b29c5f09 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_b29c5f09,
  @IntegrationObjectID = @IntegrationObjectID_b29c5f09,
  @Name = @Name_b29c5f09,
  @DisplayName = @DisplayName_b29c5f09,
  @Description = @Description_b29c5f09,
  @Category = @Category_b29c5f09,
  @Category_Clear = 1,
  @Type = @Type_b29c5f09,
  @Length = @Length_b29c5f09,
  @Precision = @Precision_b29c5f09,
  @Precision_Clear = 1,
  @Scale = @Scale_b29c5f09,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_b29c5f09,
  @DefaultValue = @DefaultValue_b29c5f09,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_b29c5f09,
  @IsUniqueKey = @IsUniqueKey_b29c5f09,
  @IsReadOnly = @IsReadOnly_b29c5f09,
  @IsRequired = @IsRequired_b29c5f09,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_b29c5f09,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_b29c5f09,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_b29c5f09,
  @Configuration = @Configuration_b29c5f09,
  @Configuration_Clear = 1,
  @Status = @Status_b29c5f09,
  @IsCustom = @IsCustom_b29c5f09,
  @MetadataSource = @MetadataSource_b29c5f09;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f74c5c69 UNIQUEIDENTIFIER,
@IntegrationObjectID_f74c5c69 UNIQUEIDENTIFIER,
@Name_f74c5c69 NVARCHAR(255),
@DisplayName_f74c5c69 NVARCHAR(255),
@Description_f74c5c69 NVARCHAR(MAX),
@Category_f74c5c69 NVARCHAR(100),
@Type_f74c5c69 NVARCHAR(100),
@Length_f74c5c69 INT,
@Precision_f74c5c69 INT,
@Scale_f74c5c69 INT,
@AllowsNull_f74c5c69 BIT,
@DefaultValue_f74c5c69 NVARCHAR(255),
@IsPrimaryKey_f74c5c69 BIT,
@IsUniqueKey_f74c5c69 BIT,
@IsReadOnly_f74c5c69 BIT,
@IsRequired_f74c5c69 BIT,
@RelatedIntegrationObjectID_f74c5c69 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f74c5c69 NVARCHAR(255),
@Sequence_f74c5c69 INT,
@Configuration_f74c5c69 NVARCHAR(MAX),
@Status_f74c5c69 NVARCHAR(25),
@IsCustom_f74c5c69 BIT,
@MetadataSource_f74c5c69 NVARCHAR(20)
SET
  @ID_f74c5c69 = 'F624B2A4-3B35-4FD0-A18C-22C5A8F6D06A'
SET
  @IntegrationObjectID_f74c5c69 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_f74c5c69 = N'label'
SET
  @DisplayName_f74c5c69 = N'Label'
SET
  @Description_f74c5c69 = N'Display label for the period.'
SET
  @Type_f74c5c69 = N'nvarchar'
SET
  @Length_f74c5c69 = 128
SET
  @AllowsNull_f74c5c69 = 1
SET
  @IsPrimaryKey_f74c5c69 = 0
SET
  @IsUniqueKey_f74c5c69 = 0
SET
  @IsReadOnly_f74c5c69 = 1
SET
  @IsRequired_f74c5c69 = 0
SET
  @Sequence_f74c5c69 = 6
SET
  @Status_f74c5c69 = N'Active'
SET
  @IsCustom_f74c5c69 = 0
SET
  @MetadataSource_f74c5c69 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f74c5c69,
  @IntegrationObjectID = @IntegrationObjectID_f74c5c69,
  @Name = @Name_f74c5c69,
  @DisplayName = @DisplayName_f74c5c69,
  @Description = @Description_f74c5c69,
  @Category = @Category_f74c5c69,
  @Category_Clear = 1,
  @Type = @Type_f74c5c69,
  @Length = @Length_f74c5c69,
  @Precision = @Precision_f74c5c69,
  @Precision_Clear = 1,
  @Scale = @Scale_f74c5c69,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f74c5c69,
  @DefaultValue = @DefaultValue_f74c5c69,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f74c5c69,
  @IsUniqueKey = @IsUniqueKey_f74c5c69,
  @IsReadOnly = @IsReadOnly_f74c5c69,
  @IsRequired = @IsRequired_f74c5c69,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f74c5c69,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f74c5c69,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f74c5c69,
  @Configuration = @Configuration_f74c5c69,
  @Configuration_Clear = 1,
  @Status = @Status_f74c5c69,
  @IsCustom = @IsCustom_f74c5c69,
  @MetadataSource = @MetadataSource_f74c5c69;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_037e5ea3 UNIQUEIDENTIFIER,
@IntegrationObjectID_037e5ea3 UNIQUEIDENTIFIER,
@Name_037e5ea3 NVARCHAR(255),
@DisplayName_037e5ea3 NVARCHAR(255),
@Description_037e5ea3 NVARCHAR(MAX),
@Category_037e5ea3 NVARCHAR(100),
@Type_037e5ea3 NVARCHAR(100),
@Length_037e5ea3 INT,
@Precision_037e5ea3 INT,
@Scale_037e5ea3 INT,
@AllowsNull_037e5ea3 BIT,
@DefaultValue_037e5ea3 NVARCHAR(255),
@IsPrimaryKey_037e5ea3 BIT,
@IsUniqueKey_037e5ea3 BIT,
@IsReadOnly_037e5ea3 BIT,
@IsRequired_037e5ea3 BIT,
@RelatedIntegrationObjectID_037e5ea3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_037e5ea3 NVARCHAR(255),
@Sequence_037e5ea3 INT,
@Configuration_037e5ea3 NVARCHAR(MAX),
@Status_037e5ea3 NVARCHAR(25),
@IsCustom_037e5ea3 BIT,
@MetadataSource_037e5ea3 NVARCHAR(20)
SET
  @ID_037e5ea3 = '03CC9942-B3CE-4865-B545-70A2912B299B'
SET
  @IntegrationObjectID_037e5ea3 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_037e5ea3 = N'shortName'
SET
  @DisplayName_037e5ea3 = N'Short Name'
SET
  @Description_037e5ea3 = N'Abbreviated period label.'
SET
  @Type_037e5ea3 = N'nvarchar'
SET
  @Length_037e5ea3 = 64
SET
  @AllowsNull_037e5ea3 = 1
SET
  @IsPrimaryKey_037e5ea3 = 0
SET
  @IsUniqueKey_037e5ea3 = 0
SET
  @IsReadOnly_037e5ea3 = 1
SET
  @IsRequired_037e5ea3 = 0
SET
  @Sequence_037e5ea3 = 7
SET
  @Status_037e5ea3 = N'Active'
SET
  @IsCustom_037e5ea3 = 0
SET
  @MetadataSource_037e5ea3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_037e5ea3,
  @IntegrationObjectID = @IntegrationObjectID_037e5ea3,
  @Name = @Name_037e5ea3,
  @DisplayName = @DisplayName_037e5ea3,
  @Description = @Description_037e5ea3,
  @Category = @Category_037e5ea3,
  @Category_Clear = 1,
  @Type = @Type_037e5ea3,
  @Length = @Length_037e5ea3,
  @Precision = @Precision_037e5ea3,
  @Precision_Clear = 1,
  @Scale = @Scale_037e5ea3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_037e5ea3,
  @DefaultValue = @DefaultValue_037e5ea3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_037e5ea3,
  @IsUniqueKey = @IsUniqueKey_037e5ea3,
  @IsReadOnly = @IsReadOnly_037e5ea3,
  @IsRequired = @IsRequired_037e5ea3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_037e5ea3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_037e5ea3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_037e5ea3,
  @Configuration = @Configuration_037e5ea3,
  @Configuration_Clear = 1,
  @Status = @Status_037e5ea3,
  @IsCustom = @IsCustom_037e5ea3,
  @MetadataSource = @MetadataSource_037e5ea3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_4fe64d08 UNIQUEIDENTIFIER,
@IntegrationObjectID_4fe64d08 UNIQUEIDENTIFIER,
@Name_4fe64d08 NVARCHAR(255),
@DisplayName_4fe64d08 NVARCHAR(255),
@Description_4fe64d08 NVARCHAR(MAX),
@Category_4fe64d08 NVARCHAR(100),
@Type_4fe64d08 NVARCHAR(100),
@Length_4fe64d08 INT,
@Precision_4fe64d08 INT,
@Scale_4fe64d08 INT,
@AllowsNull_4fe64d08 BIT,
@DefaultValue_4fe64d08 NVARCHAR(255),
@IsPrimaryKey_4fe64d08 BIT,
@IsUniqueKey_4fe64d08 BIT,
@IsReadOnly_4fe64d08 BIT,
@IsRequired_4fe64d08 BIT,
@RelatedIntegrationObjectID_4fe64d08 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_4fe64d08 NVARCHAR(255),
@Sequence_4fe64d08 INT,
@Configuration_4fe64d08 NVARCHAR(MAX),
@Status_4fe64d08 NVARCHAR(25),
@IsCustom_4fe64d08 BIT,
@MetadataSource_4fe64d08 NVARCHAR(20)
SET
  @ID_4fe64d08 = '57003ADA-CF52-4FBF-8749-536D1B2F0909'
SET
  @IntegrationObjectID_4fe64d08 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_4fe64d08 = N'timeslot'
SET
  @DisplayName_4fe64d08 = N'Timeslot'
SET
  @Description_4fe64d08 = N'Internal numeric timeslot index.'
SET
  @Type_4fe64d08 = N'nvarchar'
SET
  @Length_4fe64d08 = 64
SET
  @AllowsNull_4fe64d08 = 1
SET
  @IsPrimaryKey_4fe64d08 = 0
SET
  @IsUniqueKey_4fe64d08 = 0
SET
  @IsReadOnly_4fe64d08 = 1
SET
  @IsRequired_4fe64d08 = 0
SET
  @Sequence_4fe64d08 = 8
SET
  @Status_4fe64d08 = N'Active'
SET
  @IsCustom_4fe64d08 = 0
SET
  @MetadataSource_4fe64d08 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_4fe64d08,
  @IntegrationObjectID = @IntegrationObjectID_4fe64d08,
  @Name = @Name_4fe64d08,
  @DisplayName = @DisplayName_4fe64d08,
  @Description = @Description_4fe64d08,
  @Category = @Category_4fe64d08,
  @Category_Clear = 1,
  @Type = @Type_4fe64d08,
  @Length = @Length_4fe64d08,
  @Precision = @Precision_4fe64d08,
  @Precision_Clear = 1,
  @Scale = @Scale_4fe64d08,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_4fe64d08,
  @DefaultValue = @DefaultValue_4fe64d08,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_4fe64d08,
  @IsUniqueKey = @IsUniqueKey_4fe64d08,
  @IsReadOnly = @IsReadOnly_4fe64d08,
  @IsRequired = @IsRequired_4fe64d08,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_4fe64d08,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_4fe64d08,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_4fe64d08,
  @Configuration = @Configuration_4fe64d08,
  @Configuration_Clear = 1,
  @Status = @Status_4fe64d08,
  @IsCustom = @IsCustom_4fe64d08,
  @MetadataSource = @MetadataSource_4fe64d08;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a5cfa536 UNIQUEIDENTIFIER,
@IntegrationObjectID_a5cfa536 UNIQUEIDENTIFIER,
@Name_a5cfa536 NVARCHAR(255),
@DisplayName_a5cfa536 NVARCHAR(255),
@Description_a5cfa536 NVARCHAR(MAX),
@Category_a5cfa536 NVARCHAR(100),
@Type_a5cfa536 NVARCHAR(100),
@Length_a5cfa536 INT,
@Precision_a5cfa536 INT,
@Scale_a5cfa536 INT,
@AllowsNull_a5cfa536 BIT,
@DefaultValue_a5cfa536 NVARCHAR(255),
@IsPrimaryKey_a5cfa536 BIT,
@IsUniqueKey_a5cfa536 BIT,
@IsReadOnly_a5cfa536 BIT,
@IsRequired_a5cfa536 BIT,
@RelatedIntegrationObjectID_a5cfa536 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a5cfa536 NVARCHAR(255),
@Sequence_a5cfa536 INT,
@Configuration_a5cfa536 NVARCHAR(MAX),
@Status_a5cfa536 NVARCHAR(25),
@IsCustom_a5cfa536 BIT,
@MetadataSource_a5cfa536 NVARCHAR(20)
SET
  @ID_a5cfa536 = '1DAF0474-EFF8-4120-946D-346F068B0DE3'
SET
  @IntegrationObjectID_a5cfa536 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_a5cfa536 = N'encodedTimePeriod'
SET
  @DisplayName_a5cfa536 = N'Encoded Time Period'
SET
  @Description_a5cfa536 = N'Adaptive encoded period token.'
SET
  @Type_a5cfa536 = N'nvarchar'
SET
  @Length_a5cfa536 = 64
SET
  @AllowsNull_a5cfa536 = 1
SET
  @IsPrimaryKey_a5cfa536 = 0
SET
  @IsUniqueKey_a5cfa536 = 0
SET
  @IsReadOnly_a5cfa536 = 1
SET
  @IsRequired_a5cfa536 = 0
SET
  @Sequence_a5cfa536 = 9
SET
  @Status_a5cfa536 = N'Active'
SET
  @IsCustom_a5cfa536 = 0
SET
  @MetadataSource_a5cfa536 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a5cfa536,
  @IntegrationObjectID = @IntegrationObjectID_a5cfa536,
  @Name = @Name_a5cfa536,
  @DisplayName = @DisplayName_a5cfa536,
  @Description = @Description_a5cfa536,
  @Category = @Category_a5cfa536,
  @Category_Clear = 1,
  @Type = @Type_a5cfa536,
  @Length = @Length_a5cfa536,
  @Precision = @Precision_a5cfa536,
  @Precision_Clear = 1,
  @Scale = @Scale_a5cfa536,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a5cfa536,
  @DefaultValue = @DefaultValue_a5cfa536,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a5cfa536,
  @IsUniqueKey = @IsUniqueKey_a5cfa536,
  @IsReadOnly = @IsReadOnly_a5cfa536,
  @IsRequired = @IsRequired_a5cfa536,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a5cfa536,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a5cfa536,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a5cfa536,
  @Configuration = @Configuration_a5cfa536,
  @Configuration_Clear = 1,
  @Status = @Status_a5cfa536,
  @IsCustom = @IsCustom_a5cfa536,
  @MetadataSource = @MetadataSource_a5cfa536;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_2024ff8b UNIQUEIDENTIFIER,
@IntegrationObjectID_2024ff8b UNIQUEIDENTIFIER,
@Name_2024ff8b NVARCHAR(255),
@DisplayName_2024ff8b NVARCHAR(255),
@Description_2024ff8b NVARCHAR(MAX),
@Category_2024ff8b NVARCHAR(100),
@Type_2024ff8b NVARCHAR(100),
@Length_2024ff8b INT,
@Precision_2024ff8b INT,
@Scale_2024ff8b INT,
@AllowsNull_2024ff8b BIT,
@DefaultValue_2024ff8b NVARCHAR(255),
@IsPrimaryKey_2024ff8b BIT,
@IsUniqueKey_2024ff8b BIT,
@IsReadOnly_2024ff8b BIT,
@IsRequired_2024ff8b BIT,
@RelatedIntegrationObjectID_2024ff8b UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_2024ff8b NVARCHAR(255),
@Sequence_2024ff8b INT,
@Configuration_2024ff8b NVARCHAR(MAX),
@Status_2024ff8b NVARCHAR(25),
@IsCustom_2024ff8b BIT,
@MetadataSource_2024ff8b NVARCHAR(20)
SET
  @ID_2024ff8b = '4B2FDC5C-5577-4231-956F-A38BDFD0DEE4'
SET
  @IntegrationObjectID_2024ff8b = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_2024ff8b = N'start'
SET
  @DisplayName_2024ff8b = N'Start Date'
SET
  @Description_2024ff8b = N'Inclusive period start date (YYYY-MM-DD).'
SET
  @Type_2024ff8b = N'nvarchar'
SET
  @Length_2024ff8b = 32
SET
  @AllowsNull_2024ff8b = 1
SET
  @IsPrimaryKey_2024ff8b = 0
SET
  @IsUniqueKey_2024ff8b = 0
SET
  @IsReadOnly_2024ff8b = 1
SET
  @IsRequired_2024ff8b = 0
SET
  @Sequence_2024ff8b = 10
SET
  @Status_2024ff8b = N'Active'
SET
  @IsCustom_2024ff8b = 0
SET
  @MetadataSource_2024ff8b = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_2024ff8b,
  @IntegrationObjectID = @IntegrationObjectID_2024ff8b,
  @Name = @Name_2024ff8b,
  @DisplayName = @DisplayName_2024ff8b,
  @Description = @Description_2024ff8b,
  @Category = @Category_2024ff8b,
  @Category_Clear = 1,
  @Type = @Type_2024ff8b,
  @Length = @Length_2024ff8b,
  @Precision = @Precision_2024ff8b,
  @Precision_Clear = 1,
  @Scale = @Scale_2024ff8b,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_2024ff8b,
  @DefaultValue = @DefaultValue_2024ff8b,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_2024ff8b,
  @IsUniqueKey = @IsUniqueKey_2024ff8b,
  @IsReadOnly = @IsReadOnly_2024ff8b,
  @IsRequired = @IsRequired_2024ff8b,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_2024ff8b,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_2024ff8b,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_2024ff8b,
  @Configuration = @Configuration_2024ff8b,
  @Configuration_Clear = 1,
  @Status = @Status_2024ff8b,
  @IsCustom = @IsCustom_2024ff8b,
  @MetadataSource = @MetadataSource_2024ff8b;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_d1105e26 UNIQUEIDENTIFIER,
@IntegrationObjectID_d1105e26 UNIQUEIDENTIFIER,
@Name_d1105e26 NVARCHAR(255),
@DisplayName_d1105e26 NVARCHAR(255),
@Description_d1105e26 NVARCHAR(MAX),
@Category_d1105e26 NVARCHAR(100),
@Type_d1105e26 NVARCHAR(100),
@Length_d1105e26 INT,
@Precision_d1105e26 INT,
@Scale_d1105e26 INT,
@AllowsNull_d1105e26 BIT,
@DefaultValue_d1105e26 NVARCHAR(255),
@IsPrimaryKey_d1105e26 BIT,
@IsUniqueKey_d1105e26 BIT,
@IsReadOnly_d1105e26 BIT,
@IsRequired_d1105e26 BIT,
@RelatedIntegrationObjectID_d1105e26 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_d1105e26 NVARCHAR(255),
@Sequence_d1105e26 INT,
@Configuration_d1105e26 NVARCHAR(MAX),
@Status_d1105e26 NVARCHAR(25),
@IsCustom_d1105e26 BIT,
@MetadataSource_d1105e26 NVARCHAR(20)
SET
  @ID_d1105e26 = 'C95EED43-94AB-4ECC-8F0A-7EA3C12082FD'
SET
  @IntegrationObjectID_d1105e26 = 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7'
SET
  @Name_d1105e26 = N'end'
SET
  @DisplayName_d1105e26 = N'End Date'
SET
  @Description_d1105e26 = N'Inclusive period end date (YYYY-MM-DD).'
SET
  @Type_d1105e26 = N'nvarchar'
SET
  @Length_d1105e26 = 32
SET
  @AllowsNull_d1105e26 = 1
SET
  @IsPrimaryKey_d1105e26 = 0
SET
  @IsUniqueKey_d1105e26 = 0
SET
  @IsReadOnly_d1105e26 = 1
SET
  @IsRequired_d1105e26 = 0
SET
  @Sequence_d1105e26 = 11
SET
  @Status_d1105e26 = N'Active'
SET
  @IsCustom_d1105e26 = 0
SET
  @MetadataSource_d1105e26 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_d1105e26,
  @IntegrationObjectID = @IntegrationObjectID_d1105e26,
  @Name = @Name_d1105e26,
  @DisplayName = @DisplayName_d1105e26,
  @Description = @Description_d1105e26,
  @Category = @Category_d1105e26,
  @Category_Clear = 1,
  @Type = @Type_d1105e26,
  @Length = @Length_d1105e26,
  @Precision = @Precision_d1105e26,
  @Precision_Clear = 1,
  @Scale = @Scale_d1105e26,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_d1105e26,
  @DefaultValue = @DefaultValue_d1105e26,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_d1105e26,
  @IsUniqueKey = @IsUniqueKey_d1105e26,
  @IsReadOnly = @IsReadOnly_d1105e26,
  @IsRequired = @IsRequired_d1105e26,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_d1105e26,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_d1105e26,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_d1105e26,
  @Configuration = @Configuration_d1105e26,
  @Configuration_Clear = 1,
  @Status = @Status_d1105e26,
  @IsCustom = @IsCustom_d1105e26,
  @MetadataSource = @MetadataSource_d1105e26;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_99350e6e UNIQUEIDENTIFIER,
@IntegrationObjectID_99350e6e UNIQUEIDENTIFIER,
@Name_99350e6e NVARCHAR(255),
@DisplayName_99350e6e NVARCHAR(255),
@Description_99350e6e NVARCHAR(MAX),
@Category_99350e6e NVARCHAR(100),
@Type_99350e6e NVARCHAR(100),
@Length_99350e6e INT,
@Precision_99350e6e INT,
@Scale_99350e6e INT,
@AllowsNull_99350e6e BIT,
@DefaultValue_99350e6e NVARCHAR(255),
@IsPrimaryKey_99350e6e BIT,
@IsUniqueKey_99350e6e BIT,
@IsReadOnly_99350e6e BIT,
@IsRequired_99350e6e BIT,
@RelatedIntegrationObjectID_99350e6e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_99350e6e NVARCHAR(255),
@Sequence_99350e6e INT,
@Configuration_99350e6e NVARCHAR(MAX),
@Status_99350e6e NVARCHAR(25),
@IsCustom_99350e6e BIT,
@MetadataSource_99350e6e NVARCHAR(20)
SET
  @ID_99350e6e = '97A9D5BC-6AA1-4D7D-822D-7712147F11C5'
SET
  @IntegrationObjectID_99350e6e = '64AD0B9F-086C-48E4-BADE-A17B8D947CFC'
SET
  @Name_99350e6e = N'code'
SET
  @DisplayName_99350e6e = N'Code'
SET
  @Description_99350e6e = N'Locale identifier code (for example, en_US).'
SET
  @Type_99350e6e = N'nvarchar'
SET
  @Length_99350e6e = 64
SET
  @AllowsNull_99350e6e = 0
SET
  @IsPrimaryKey_99350e6e = 1
SET
  @IsUniqueKey_99350e6e = 1
SET
  @IsReadOnly_99350e6e = 1
SET
  @IsRequired_99350e6e = 1
SET
  @Sequence_99350e6e = 1
SET
  @Status_99350e6e = N'Active'
SET
  @IsCustom_99350e6e = 0
SET
  @MetadataSource_99350e6e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_99350e6e,
  @IntegrationObjectID = @IntegrationObjectID_99350e6e,
  @Name = @Name_99350e6e,
  @DisplayName = @DisplayName_99350e6e,
  @Description = @Description_99350e6e,
  @Category = @Category_99350e6e,
  @Category_Clear = 1,
  @Type = @Type_99350e6e,
  @Length = @Length_99350e6e,
  @Precision = @Precision_99350e6e,
  @Precision_Clear = 1,
  @Scale = @Scale_99350e6e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_99350e6e,
  @DefaultValue = @DefaultValue_99350e6e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_99350e6e,
  @IsUniqueKey = @IsUniqueKey_99350e6e,
  @IsReadOnly = @IsReadOnly_99350e6e,
  @IsRequired = @IsRequired_99350e6e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_99350e6e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_99350e6e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_99350e6e,
  @Configuration = @Configuration_99350e6e,
  @Configuration_Clear = 1,
  @Status = @Status_99350e6e,
  @IsCustom = @IsCustom_99350e6e,
  @MetadataSource = @MetadataSource_99350e6e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a65431b0 UNIQUEIDENTIFIER,
@IntegrationObjectID_a65431b0 UNIQUEIDENTIFIER,
@Name_a65431b0 NVARCHAR(255),
@DisplayName_a65431b0 NVARCHAR(255),
@Description_a65431b0 NVARCHAR(MAX),
@Category_a65431b0 NVARCHAR(100),
@Type_a65431b0 NVARCHAR(100),
@Length_a65431b0 INT,
@Precision_a65431b0 INT,
@Scale_a65431b0 INT,
@AllowsNull_a65431b0 BIT,
@DefaultValue_a65431b0 NVARCHAR(255),
@IsPrimaryKey_a65431b0 BIT,
@IsUniqueKey_a65431b0 BIT,
@IsReadOnly_a65431b0 BIT,
@IsRequired_a65431b0 BIT,
@RelatedIntegrationObjectID_a65431b0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a65431b0 NVARCHAR(255),
@Sequence_a65431b0 INT,
@Configuration_a65431b0 NVARCHAR(MAX),
@Status_a65431b0 NVARCHAR(25),
@IsCustom_a65431b0 BIT,
@MetadataSource_a65431b0 NVARCHAR(20)
SET
  @ID_a65431b0 = 'A347C4DE-0582-4C39-A22F-987C6CA47CC3'
SET
  @IntegrationObjectID_a65431b0 = '64AD0B9F-086C-48E4-BADE-A17B8D947CFC'
SET
  @Name_a65431b0 = N'name'
SET
  @DisplayName_a65431b0 = N'Name'
SET
  @Description_a65431b0 = N'Display name of the locale.'
SET
  @Type_a65431b0 = N'nvarchar'
SET
  @Length_a65431b0 = 255
SET
  @AllowsNull_a65431b0 = 1
SET
  @IsPrimaryKey_a65431b0 = 0
SET
  @IsUniqueKey_a65431b0 = 0
SET
  @IsReadOnly_a65431b0 = 1
SET
  @IsRequired_a65431b0 = 0
SET
  @Sequence_a65431b0 = 2
SET
  @Status_a65431b0 = N'Active'
SET
  @IsCustom_a65431b0 = 0
SET
  @MetadataSource_a65431b0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a65431b0,
  @IntegrationObjectID = @IntegrationObjectID_a65431b0,
  @Name = @Name_a65431b0,
  @DisplayName = @DisplayName_a65431b0,
  @Description = @Description_a65431b0,
  @Category = @Category_a65431b0,
  @Category_Clear = 1,
  @Type = @Type_a65431b0,
  @Length = @Length_a65431b0,
  @Precision = @Precision_a65431b0,
  @Precision_Clear = 1,
  @Scale = @Scale_a65431b0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a65431b0,
  @DefaultValue = @DefaultValue_a65431b0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a65431b0,
  @IsUniqueKey = @IsUniqueKey_a65431b0,
  @IsReadOnly = @IsReadOnly_a65431b0,
  @IsRequired = @IsRequired_a65431b0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a65431b0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a65431b0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a65431b0,
  @Configuration = @Configuration_a65431b0,
  @Configuration_Clear = 1,
  @Status = @Status_a65431b0,
  @IsCustom = @IsCustom_a65431b0,
  @MetadataSource = @MetadataSource_a65431b0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_6d59d52e UNIQUEIDENTIFIER,
@IntegrationObjectID_6d59d52e UNIQUEIDENTIFIER,
@Name_6d59d52e NVARCHAR(255),
@DisplayName_6d59d52e NVARCHAR(255),
@Description_6d59d52e NVARCHAR(MAX),
@Category_6d59d52e NVARCHAR(100),
@Type_6d59d52e NVARCHAR(100),
@Length_6d59d52e INT,
@Precision_6d59d52e INT,
@Scale_6d59d52e INT,
@AllowsNull_6d59d52e BIT,
@DefaultValue_6d59d52e NVARCHAR(255),
@IsPrimaryKey_6d59d52e BIT,
@IsUniqueKey_6d59d52e BIT,
@IsReadOnly_6d59d52e BIT,
@IsRequired_6d59d52e BIT,
@RelatedIntegrationObjectID_6d59d52e UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_6d59d52e NVARCHAR(255),
@Sequence_6d59d52e INT,
@Configuration_6d59d52e NVARCHAR(MAX),
@Status_6d59d52e NVARCHAR(25),
@IsCustom_6d59d52e BIT,
@MetadataSource_6d59d52e NVARCHAR(20)
SET
  @ID_6d59d52e = '8443F66F-9C86-47F7-AAD7-9EED75C1A342'
SET
  @IntegrationObjectID_6d59d52e = '64AD0B9F-086C-48E4-BADE-A17B8D947CFC'
SET
  @Name_6d59d52e = N'isDefault'
SET
  @DisplayName_6d59d52e = N'Is Default'
SET
  @Description_6d59d52e = N'Whether this is the default instance locale.'
SET
  @Type_6d59d52e = N'boolean'
SET
  @AllowsNull_6d59d52e = 1
SET
  @IsPrimaryKey_6d59d52e = 0
SET
  @IsUniqueKey_6d59d52e = 0
SET
  @IsReadOnly_6d59d52e = 1
SET
  @IsRequired_6d59d52e = 0
SET
  @Sequence_6d59d52e = 3
SET
  @Status_6d59d52e = N'Active'
SET
  @IsCustom_6d59d52e = 0
SET
  @MetadataSource_6d59d52e = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_6d59d52e,
  @IntegrationObjectID = @IntegrationObjectID_6d59d52e,
  @Name = @Name_6d59d52e,
  @DisplayName = @DisplayName_6d59d52e,
  @Description = @Description_6d59d52e,
  @Category = @Category_6d59d52e,
  @Category_Clear = 1,
  @Type = @Type_6d59d52e,
  @Length = @Length_6d59d52e,
  @Length_Clear = 1,
  @Precision = @Precision_6d59d52e,
  @Precision_Clear = 1,
  @Scale = @Scale_6d59d52e,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_6d59d52e,
  @DefaultValue = @DefaultValue_6d59d52e,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_6d59d52e,
  @IsUniqueKey = @IsUniqueKey_6d59d52e,
  @IsReadOnly = @IsReadOnly_6d59d52e,
  @IsRequired = @IsRequired_6d59d52e,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_6d59d52e,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_6d59d52e,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_6d59d52e,
  @Configuration = @Configuration_6d59d52e,
  @Configuration_Clear = 1,
  @Status = @Status_6d59d52e,
  @IsCustom = @IsCustom_6d59d52e,
  @MetadataSource = @MetadataSource_6d59d52e;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_a3b15fa8 UNIQUEIDENTIFIER,
@IntegrationObjectID_a3b15fa8 UNIQUEIDENTIFIER,
@Name_a3b15fa8 NVARCHAR(255),
@DisplayName_a3b15fa8 NVARCHAR(255),
@Description_a3b15fa8 NVARCHAR(MAX),
@Category_a3b15fa8 NVARCHAR(100),
@Type_a3b15fa8 NVARCHAR(100),
@Length_a3b15fa8 INT,
@Precision_a3b15fa8 INT,
@Scale_a3b15fa8 INT,
@AllowsNull_a3b15fa8 BIT,
@DefaultValue_a3b15fa8 NVARCHAR(255),
@IsPrimaryKey_a3b15fa8 BIT,
@IsUniqueKey_a3b15fa8 BIT,
@IsReadOnly_a3b15fa8 BIT,
@IsRequired_a3b15fa8 BIT,
@RelatedIntegrationObjectID_a3b15fa8 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_a3b15fa8 NVARCHAR(255),
@Sequence_a3b15fa8 INT,
@Configuration_a3b15fa8 NVARCHAR(MAX),
@Status_a3b15fa8 NVARCHAR(25),
@IsCustom_a3b15fa8 BIT,
@MetadataSource_a3b15fa8 NVARCHAR(20)
SET
  @ID_a3b15fa8 = 'BB0DECC2-391F-4AA7-AFC8-19AC9D4959BC'
SET
  @IntegrationObjectID_a3b15fa8 = '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF'
SET
  @Name_a3b15fa8 = N'id'
SET
  @DisplayName_a3b15fa8 = N'ID'
SET
  @Description_a3b15fa8 = N'Internal Adaptive role ID.'
SET
  @Type_a3b15fa8 = N'nvarchar'
SET
  @Length_a3b15fa8 = 64
SET
  @AllowsNull_a3b15fa8 = 0
SET
  @IsPrimaryKey_a3b15fa8 = 1
SET
  @IsUniqueKey_a3b15fa8 = 1
SET
  @IsReadOnly_a3b15fa8 = 1
SET
  @IsRequired_a3b15fa8 = 1
SET
  @Sequence_a3b15fa8 = 1
SET
  @Status_a3b15fa8 = N'Active'
SET
  @IsCustom_a3b15fa8 = 0
SET
  @MetadataSource_a3b15fa8 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_a3b15fa8,
  @IntegrationObjectID = @IntegrationObjectID_a3b15fa8,
  @Name = @Name_a3b15fa8,
  @DisplayName = @DisplayName_a3b15fa8,
  @Description = @Description_a3b15fa8,
  @Category = @Category_a3b15fa8,
  @Category_Clear = 1,
  @Type = @Type_a3b15fa8,
  @Length = @Length_a3b15fa8,
  @Precision = @Precision_a3b15fa8,
  @Precision_Clear = 1,
  @Scale = @Scale_a3b15fa8,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_a3b15fa8,
  @DefaultValue = @DefaultValue_a3b15fa8,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_a3b15fa8,
  @IsUniqueKey = @IsUniqueKey_a3b15fa8,
  @IsReadOnly = @IsReadOnly_a3b15fa8,
  @IsRequired = @IsRequired_a3b15fa8,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_a3b15fa8,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_a3b15fa8,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_a3b15fa8,
  @Configuration = @Configuration_a3b15fa8,
  @Configuration_Clear = 1,
  @Status = @Status_a3b15fa8,
  @IsCustom = @IsCustom_a3b15fa8,
  @MetadataSource = @MetadataSource_a3b15fa8;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e23c60cd UNIQUEIDENTIFIER,
@IntegrationObjectID_e23c60cd UNIQUEIDENTIFIER,
@Name_e23c60cd NVARCHAR(255),
@DisplayName_e23c60cd NVARCHAR(255),
@Description_e23c60cd NVARCHAR(MAX),
@Category_e23c60cd NVARCHAR(100),
@Type_e23c60cd NVARCHAR(100),
@Length_e23c60cd INT,
@Precision_e23c60cd INT,
@Scale_e23c60cd INT,
@AllowsNull_e23c60cd BIT,
@DefaultValue_e23c60cd NVARCHAR(255),
@IsPrimaryKey_e23c60cd BIT,
@IsUniqueKey_e23c60cd BIT,
@IsReadOnly_e23c60cd BIT,
@IsRequired_e23c60cd BIT,
@RelatedIntegrationObjectID_e23c60cd UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e23c60cd NVARCHAR(255),
@Sequence_e23c60cd INT,
@Configuration_e23c60cd NVARCHAR(MAX),
@Status_e23c60cd NVARCHAR(25),
@IsCustom_e23c60cd BIT,
@MetadataSource_e23c60cd NVARCHAR(20)
SET
  @ID_e23c60cd = 'F9FC5488-34F3-4F61-A18B-6B507FFAB340'
SET
  @IntegrationObjectID_e23c60cd = '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF'
SET
  @Name_e23c60cd = N'name'
SET
  @DisplayName_e23c60cd = N'Name'
SET
  @Description_e23c60cd = N'Security role display name.'
SET
  @Type_e23c60cd = N'nvarchar'
SET
  @Length_e23c60cd = 255
SET
  @AllowsNull_e23c60cd = 1
SET
  @IsPrimaryKey_e23c60cd = 0
SET
  @IsUniqueKey_e23c60cd = 0
SET
  @IsReadOnly_e23c60cd = 1
SET
  @IsRequired_e23c60cd = 0
SET
  @Sequence_e23c60cd = 2
SET
  @Status_e23c60cd = N'Active'
SET
  @IsCustom_e23c60cd = 0
SET
  @MetadataSource_e23c60cd = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e23c60cd,
  @IntegrationObjectID = @IntegrationObjectID_e23c60cd,
  @Name = @Name_e23c60cd,
  @DisplayName = @DisplayName_e23c60cd,
  @Description = @Description_e23c60cd,
  @Category = @Category_e23c60cd,
  @Category_Clear = 1,
  @Type = @Type_e23c60cd,
  @Length = @Length_e23c60cd,
  @Precision = @Precision_e23c60cd,
  @Precision_Clear = 1,
  @Scale = @Scale_e23c60cd,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e23c60cd,
  @DefaultValue = @DefaultValue_e23c60cd,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e23c60cd,
  @IsUniqueKey = @IsUniqueKey_e23c60cd,
  @IsReadOnly = @IsReadOnly_e23c60cd,
  @IsRequired = @IsRequired_e23c60cd,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e23c60cd,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e23c60cd,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e23c60cd,
  @Configuration = @Configuration_e23c60cd,
  @Configuration_Clear = 1,
  @Status = @Status_e23c60cd,
  @IsCustom = @IsCustom_e23c60cd,
  @MetadataSource = @MetadataSource_e23c60cd;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e6df8ca7 UNIQUEIDENTIFIER,
@IntegrationObjectID_e6df8ca7 UNIQUEIDENTIFIER,
@Name_e6df8ca7 NVARCHAR(255),
@DisplayName_e6df8ca7 NVARCHAR(255),
@Description_e6df8ca7 NVARCHAR(MAX),
@Category_e6df8ca7 NVARCHAR(100),
@Type_e6df8ca7 NVARCHAR(100),
@Length_e6df8ca7 INT,
@Precision_e6df8ca7 INT,
@Scale_e6df8ca7 INT,
@AllowsNull_e6df8ca7 BIT,
@DefaultValue_e6df8ca7 NVARCHAR(255),
@IsPrimaryKey_e6df8ca7 BIT,
@IsUniqueKey_e6df8ca7 BIT,
@IsReadOnly_e6df8ca7 BIT,
@IsRequired_e6df8ca7 BIT,
@RelatedIntegrationObjectID_e6df8ca7 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e6df8ca7 NVARCHAR(255),
@Sequence_e6df8ca7 INT,
@Configuration_e6df8ca7 NVARCHAR(MAX),
@Status_e6df8ca7 NVARCHAR(25),
@IsCustom_e6df8ca7 BIT,
@MetadataSource_e6df8ca7 NVARCHAR(20)
SET
  @ID_e6df8ca7 = 'C00E8E7D-A119-4C62-8D49-C6978E345602'
SET
  @IntegrationObjectID_e6df8ca7 = '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF'
SET
  @Name_e6df8ca7 = N'permissions'
SET
  @DisplayName_e6df8ca7 = N'Permissions'
SET
  @Description_e6df8ca7 = N'Comma-separated permission codes granted to the role.'
SET
  @Type_e6df8ca7 = N'nvarchar'
SET
  @Length_e6df8ca7 = 4000
SET
  @AllowsNull_e6df8ca7 = 1
SET
  @IsPrimaryKey_e6df8ca7 = 0
SET
  @IsUniqueKey_e6df8ca7 = 0
SET
  @IsReadOnly_e6df8ca7 = 1
SET
  @IsRequired_e6df8ca7 = 0
SET
  @Sequence_e6df8ca7 = 3
SET
  @Status_e6df8ca7 = N'Active'
SET
  @IsCustom_e6df8ca7 = 0
SET
  @MetadataSource_e6df8ca7 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e6df8ca7,
  @IntegrationObjectID = @IntegrationObjectID_e6df8ca7,
  @Name = @Name_e6df8ca7,
  @DisplayName = @DisplayName_e6df8ca7,
  @Description = @Description_e6df8ca7,
  @Category = @Category_e6df8ca7,
  @Category_Clear = 1,
  @Type = @Type_e6df8ca7,
  @Length = @Length_e6df8ca7,
  @Precision = @Precision_e6df8ca7,
  @Precision_Clear = 1,
  @Scale = @Scale_e6df8ca7,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e6df8ca7,
  @DefaultValue = @DefaultValue_e6df8ca7,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e6df8ca7,
  @IsUniqueKey = @IsUniqueKey_e6df8ca7,
  @IsReadOnly = @IsReadOnly_e6df8ca7,
  @IsRequired = @IsRequired_e6df8ca7,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e6df8ca7,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e6df8ca7,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e6df8ca7,
  @Configuration = @Configuration_e6df8ca7,
  @Configuration_Clear = 1,
  @Status = @Status_e6df8ca7,
  @IsCustom = @IsCustom_e6df8ca7,
  @MetadataSource = @MetadataSource_e6df8ca7;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1c106183 UNIQUEIDENTIFIER,
@IntegrationObjectID_1c106183 UNIQUEIDENTIFIER,
@Name_1c106183 NVARCHAR(255),
@DisplayName_1c106183 NVARCHAR(255),
@Description_1c106183 NVARCHAR(MAX),
@Category_1c106183 NVARCHAR(100),
@Type_1c106183 NVARCHAR(100),
@Length_1c106183 INT,
@Precision_1c106183 INT,
@Scale_1c106183 INT,
@AllowsNull_1c106183 BIT,
@DefaultValue_1c106183 NVARCHAR(255),
@IsPrimaryKey_1c106183 BIT,
@IsUniqueKey_1c106183 BIT,
@IsReadOnly_1c106183 BIT,
@IsRequired_1c106183 BIT,
@RelatedIntegrationObjectID_1c106183 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1c106183 NVARCHAR(255),
@Sequence_1c106183 INT,
@Configuration_1c106183 NVARCHAR(MAX),
@Status_1c106183 NVARCHAR(25),
@IsCustom_1c106183 BIT,
@MetadataSource_1c106183 NVARCHAR(20)
SET
  @ID_1c106183 = 'E9EBA7BE-9DBC-400B-A00A-7CA915308D55'
SET
  @IntegrationObjectID_1c106183 = '926A420A-9DB5-46C1-9375-BC27876DF88E'
SET
  @Name_1c106183 = N'id'
SET
  @DisplayName_1c106183 = N'ID'
SET
  @Description_1c106183 = N'Internal Adaptive group ID.'
SET
  @Type_1c106183 = N'nvarchar'
SET
  @Length_1c106183 = 64
SET
  @AllowsNull_1c106183 = 0
SET
  @IsPrimaryKey_1c106183 = 1
SET
  @IsUniqueKey_1c106183 = 1
SET
  @IsReadOnly_1c106183 = 1
SET
  @IsRequired_1c106183 = 1
SET
  @Sequence_1c106183 = 1
SET
  @Status_1c106183 = N'Active'
SET
  @IsCustom_1c106183 = 0
SET
  @MetadataSource_1c106183 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1c106183,
  @IntegrationObjectID = @IntegrationObjectID_1c106183,
  @Name = @Name_1c106183,
  @DisplayName = @DisplayName_1c106183,
  @Description = @Description_1c106183,
  @Category = @Category_1c106183,
  @Category_Clear = 1,
  @Type = @Type_1c106183,
  @Length = @Length_1c106183,
  @Precision = @Precision_1c106183,
  @Precision_Clear = 1,
  @Scale = @Scale_1c106183,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1c106183,
  @DefaultValue = @DefaultValue_1c106183,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1c106183,
  @IsUniqueKey = @IsUniqueKey_1c106183,
  @IsReadOnly = @IsReadOnly_1c106183,
  @IsRequired = @IsRequired_1c106183,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1c106183,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1c106183,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_1c106183,
  @Configuration = @Configuration_1c106183,
  @Configuration_Clear = 1,
  @Status = @Status_1c106183,
  @IsCustom = @IsCustom_1c106183,
  @MetadataSource = @MetadataSource_1c106183;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_23c8accb UNIQUEIDENTIFIER,
@IntegrationObjectID_23c8accb UNIQUEIDENTIFIER,
@Name_23c8accb NVARCHAR(255),
@DisplayName_23c8accb NVARCHAR(255),
@Description_23c8accb NVARCHAR(MAX),
@Category_23c8accb NVARCHAR(100),
@Type_23c8accb NVARCHAR(100),
@Length_23c8accb INT,
@Precision_23c8accb INT,
@Scale_23c8accb INT,
@AllowsNull_23c8accb BIT,
@DefaultValue_23c8accb NVARCHAR(255),
@IsPrimaryKey_23c8accb BIT,
@IsUniqueKey_23c8accb BIT,
@IsReadOnly_23c8accb BIT,
@IsRequired_23c8accb BIT,
@RelatedIntegrationObjectID_23c8accb UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_23c8accb NVARCHAR(255),
@Sequence_23c8accb INT,
@Configuration_23c8accb NVARCHAR(MAX),
@Status_23c8accb NVARCHAR(25),
@IsCustom_23c8accb BIT,
@MetadataSource_23c8accb NVARCHAR(20)
SET
  @ID_23c8accb = 'AD8FD7CB-3F49-40B4-B01C-D0C1BBDD401F'
SET
  @IntegrationObjectID_23c8accb = '926A420A-9DB5-46C1-9375-BC27876DF88E'
SET
  @Name_23c8accb = N'name'
SET
  @DisplayName_23c8accb = N'Name'
SET
  @Description_23c8accb = N'User group name.'
SET
  @Type_23c8accb = N'nvarchar'
SET
  @Length_23c8accb = 255
SET
  @AllowsNull_23c8accb = 1
SET
  @IsPrimaryKey_23c8accb = 0
SET
  @IsUniqueKey_23c8accb = 0
SET
  @IsReadOnly_23c8accb = 1
SET
  @IsRequired_23c8accb = 0
SET
  @Sequence_23c8accb = 2
SET
  @Status_23c8accb = N'Active'
SET
  @IsCustom_23c8accb = 0
SET
  @MetadataSource_23c8accb = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_23c8accb,
  @IntegrationObjectID = @IntegrationObjectID_23c8accb,
  @Name = @Name_23c8accb,
  @DisplayName = @DisplayName_23c8accb,
  @Description = @Description_23c8accb,
  @Category = @Category_23c8accb,
  @Category_Clear = 1,
  @Type = @Type_23c8accb,
  @Length = @Length_23c8accb,
  @Precision = @Precision_23c8accb,
  @Precision_Clear = 1,
  @Scale = @Scale_23c8accb,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_23c8accb,
  @DefaultValue = @DefaultValue_23c8accb,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_23c8accb,
  @IsUniqueKey = @IsUniqueKey_23c8accb,
  @IsReadOnly = @IsReadOnly_23c8accb,
  @IsRequired = @IsRequired_23c8accb,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_23c8accb,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_23c8accb,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_23c8accb,
  @Configuration = @Configuration_23c8accb,
  @Configuration_Clear = 1,
  @Status = @Status_23c8accb,
  @IsCustom = @IsCustom_23c8accb,
  @MetadataSource = @MetadataSource_23c8accb;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_7bd48d69 UNIQUEIDENTIFIER,
@IntegrationObjectID_7bd48d69 UNIQUEIDENTIFIER,
@Name_7bd48d69 NVARCHAR(255),
@DisplayName_7bd48d69 NVARCHAR(255),
@Description_7bd48d69 NVARCHAR(MAX),
@Category_7bd48d69 NVARCHAR(100),
@Type_7bd48d69 NVARCHAR(100),
@Length_7bd48d69 INT,
@Precision_7bd48d69 INT,
@Scale_7bd48d69 INT,
@AllowsNull_7bd48d69 BIT,
@DefaultValue_7bd48d69 NVARCHAR(255),
@IsPrimaryKey_7bd48d69 BIT,
@IsUniqueKey_7bd48d69 BIT,
@IsReadOnly_7bd48d69 BIT,
@IsRequired_7bd48d69 BIT,
@RelatedIntegrationObjectID_7bd48d69 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_7bd48d69 NVARCHAR(255),
@Sequence_7bd48d69 INT,
@Configuration_7bd48d69 NVARCHAR(MAX),
@Status_7bd48d69 NVARCHAR(25),
@IsCustom_7bd48d69 BIT,
@MetadataSource_7bd48d69 NVARCHAR(20)
SET
  @ID_7bd48d69 = '1FFEF14B-0626-4967-A95C-21687B5E0E03'
SET
  @IntegrationObjectID_7bd48d69 = '926A420A-9DB5-46C1-9375-BC27876DF88E'
SET
  @Name_7bd48d69 = N'isGlobal'
SET
  @DisplayName_7bd48d69 = N'Is Global'
SET
  @Description_7bd48d69 = N'Whether the group applies globally across instances.'
SET
  @Type_7bd48d69 = N'boolean'
SET
  @AllowsNull_7bd48d69 = 1
SET
  @IsPrimaryKey_7bd48d69 = 0
SET
  @IsUniqueKey_7bd48d69 = 0
SET
  @IsReadOnly_7bd48d69 = 1
SET
  @IsRequired_7bd48d69 = 0
SET
  @Sequence_7bd48d69 = 3
SET
  @Status_7bd48d69 = N'Active'
SET
  @IsCustom_7bd48d69 = 0
SET
  @MetadataSource_7bd48d69 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_7bd48d69,
  @IntegrationObjectID = @IntegrationObjectID_7bd48d69,
  @Name = @Name_7bd48d69,
  @DisplayName = @DisplayName_7bd48d69,
  @Description = @Description_7bd48d69,
  @Category = @Category_7bd48d69,
  @Category_Clear = 1,
  @Type = @Type_7bd48d69,
  @Length = @Length_7bd48d69,
  @Length_Clear = 1,
  @Precision = @Precision_7bd48d69,
  @Precision_Clear = 1,
  @Scale = @Scale_7bd48d69,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_7bd48d69,
  @DefaultValue = @DefaultValue_7bd48d69,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_7bd48d69,
  @IsUniqueKey = @IsUniqueKey_7bd48d69,
  @IsReadOnly = @IsReadOnly_7bd48d69,
  @IsRequired = @IsRequired_7bd48d69,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_7bd48d69,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_7bd48d69,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_7bd48d69,
  @Configuration = @Configuration_7bd48d69,
  @Configuration_Clear = 1,
  @Status = @Status_7bd48d69,
  @IsCustom = @IsCustom_7bd48d69,
  @MetadataSource = @MetadataSource_7bd48d69;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_890fc461 UNIQUEIDENTIFIER,
@IntegrationObjectID_890fc461 UNIQUEIDENTIFIER,
@Name_890fc461 NVARCHAR(255),
@DisplayName_890fc461 NVARCHAR(255),
@Description_890fc461 NVARCHAR(MAX),
@Category_890fc461 NVARCHAR(100),
@Type_890fc461 NVARCHAR(100),
@Length_890fc461 INT,
@Precision_890fc461 INT,
@Scale_890fc461 INT,
@AllowsNull_890fc461 BIT,
@DefaultValue_890fc461 NVARCHAR(255),
@IsPrimaryKey_890fc461 BIT,
@IsUniqueKey_890fc461 BIT,
@IsReadOnly_890fc461 BIT,
@IsRequired_890fc461 BIT,
@RelatedIntegrationObjectID_890fc461 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_890fc461 NVARCHAR(255),
@Sequence_890fc461 INT,
@Configuration_890fc461 NVARCHAR(MAX),
@Status_890fc461 NVARCHAR(25),
@IsCustom_890fc461 BIT,
@MetadataSource_890fc461 NVARCHAR(20)
SET
  @ID_890fc461 = 'ED64944D-45B4-46E9-90F8-489DE69A2FFA'
SET
  @IntegrationObjectID_890fc461 = '37FA01C7-C3EC-4651-9BCF-C91B8B196993'
SET
  @Name_890fc461 = N'id'
SET
  @DisplayName_890fc461 = N'ID'
SET
  @Description_890fc461 = N'Internal Adaptive permission set ID.'
SET
  @Type_890fc461 = N'nvarchar'
SET
  @Length_890fc461 = 64
SET
  @AllowsNull_890fc461 = 0
SET
  @IsPrimaryKey_890fc461 = 1
SET
  @IsUniqueKey_890fc461 = 1
SET
  @IsReadOnly_890fc461 = 1
SET
  @IsRequired_890fc461 = 1
SET
  @Sequence_890fc461 = 1
SET
  @Status_890fc461 = N'Active'
SET
  @IsCustom_890fc461 = 0
SET
  @MetadataSource_890fc461 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_890fc461,
  @IntegrationObjectID = @IntegrationObjectID_890fc461,
  @Name = @Name_890fc461,
  @DisplayName = @DisplayName_890fc461,
  @Description = @Description_890fc461,
  @Category = @Category_890fc461,
  @Category_Clear = 1,
  @Type = @Type_890fc461,
  @Length = @Length_890fc461,
  @Precision = @Precision_890fc461,
  @Precision_Clear = 1,
  @Scale = @Scale_890fc461,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_890fc461,
  @DefaultValue = @DefaultValue_890fc461,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_890fc461,
  @IsUniqueKey = @IsUniqueKey_890fc461,
  @IsReadOnly = @IsReadOnly_890fc461,
  @IsRequired = @IsRequired_890fc461,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_890fc461,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_890fc461,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_890fc461,
  @Configuration = @Configuration_890fc461,
  @Configuration_Clear = 1,
  @Status = @Status_890fc461,
  @IsCustom = @IsCustom_890fc461,
  @MetadataSource = @MetadataSource_890fc461;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_fb96ed95 UNIQUEIDENTIFIER,
@IntegrationObjectID_fb96ed95 UNIQUEIDENTIFIER,
@Name_fb96ed95 NVARCHAR(255),
@DisplayName_fb96ed95 NVARCHAR(255),
@Description_fb96ed95 NVARCHAR(MAX),
@Category_fb96ed95 NVARCHAR(100),
@Type_fb96ed95 NVARCHAR(100),
@Length_fb96ed95 INT,
@Precision_fb96ed95 INT,
@Scale_fb96ed95 INT,
@AllowsNull_fb96ed95 BIT,
@DefaultValue_fb96ed95 NVARCHAR(255),
@IsPrimaryKey_fb96ed95 BIT,
@IsUniqueKey_fb96ed95 BIT,
@IsReadOnly_fb96ed95 BIT,
@IsRequired_fb96ed95 BIT,
@RelatedIntegrationObjectID_fb96ed95 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_fb96ed95 NVARCHAR(255),
@Sequence_fb96ed95 INT,
@Configuration_fb96ed95 NVARCHAR(MAX),
@Status_fb96ed95 NVARCHAR(25),
@IsCustom_fb96ed95 BIT,
@MetadataSource_fb96ed95 NVARCHAR(20)
SET
  @ID_fb96ed95 = 'C5C50CAD-7F89-4BC9-91EE-E859405BD94D'
SET
  @IntegrationObjectID_fb96ed95 = '37FA01C7-C3EC-4651-9BCF-C91B8B196993'
SET
  @Name_fb96ed95 = N'name'
SET
  @DisplayName_fb96ed95 = N'Name'
SET
  @Description_fb96ed95 = N'Permission set display name.'
SET
  @Type_fb96ed95 = N'nvarchar'
SET
  @Length_fb96ed95 = 255
SET
  @AllowsNull_fb96ed95 = 1
SET
  @IsPrimaryKey_fb96ed95 = 0
SET
  @IsUniqueKey_fb96ed95 = 0
SET
  @IsReadOnly_fb96ed95 = 1
SET
  @IsRequired_fb96ed95 = 0
SET
  @Sequence_fb96ed95 = 2
SET
  @Status_fb96ed95 = N'Active'
SET
  @IsCustom_fb96ed95 = 0
SET
  @MetadataSource_fb96ed95 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_fb96ed95,
  @IntegrationObjectID = @IntegrationObjectID_fb96ed95,
  @Name = @Name_fb96ed95,
  @DisplayName = @DisplayName_fb96ed95,
  @Description = @Description_fb96ed95,
  @Category = @Category_fb96ed95,
  @Category_Clear = 1,
  @Type = @Type_fb96ed95,
  @Length = @Length_fb96ed95,
  @Precision = @Precision_fb96ed95,
  @Precision_Clear = 1,
  @Scale = @Scale_fb96ed95,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_fb96ed95,
  @DefaultValue = @DefaultValue_fb96ed95,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_fb96ed95,
  @IsUniqueKey = @IsUniqueKey_fb96ed95,
  @IsReadOnly = @IsReadOnly_fb96ed95,
  @IsRequired = @IsRequired_fb96ed95,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_fb96ed95,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_fb96ed95,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_fb96ed95,
  @Configuration = @Configuration_fb96ed95,
  @Configuration_Clear = 1,
  @Status = @Status_fb96ed95,
  @IsCustom = @IsCustom_fb96ed95,
  @MetadataSource = @MetadataSource_fb96ed95;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_eab4fe51 UNIQUEIDENTIFIER,
@IntegrationObjectID_eab4fe51 UNIQUEIDENTIFIER,
@Name_eab4fe51 NVARCHAR(255),
@DisplayName_eab4fe51 NVARCHAR(255),
@Description_eab4fe51 NVARCHAR(MAX),
@Category_eab4fe51 NVARCHAR(100),
@Type_eab4fe51 NVARCHAR(100),
@Length_eab4fe51 INT,
@Precision_eab4fe51 INT,
@Scale_eab4fe51 INT,
@AllowsNull_eab4fe51 BIT,
@DefaultValue_eab4fe51 NVARCHAR(255),
@IsPrimaryKey_eab4fe51 BIT,
@IsUniqueKey_eab4fe51 BIT,
@IsReadOnly_eab4fe51 BIT,
@IsRequired_eab4fe51 BIT,
@RelatedIntegrationObjectID_eab4fe51 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_eab4fe51 NVARCHAR(255),
@Sequence_eab4fe51 INT,
@Configuration_eab4fe51 NVARCHAR(MAX),
@Status_eab4fe51 NVARCHAR(25),
@IsCustom_eab4fe51 BIT,
@MetadataSource_eab4fe51 NVARCHAR(20)
SET
  @ID_eab4fe51 = '83E3C98B-8FB3-4343-8589-19269E120BE3'
SET
  @IntegrationObjectID_eab4fe51 = '37FA01C7-C3EC-4651-9BCF-C91B8B196993'
SET
  @Name_eab4fe51 = N'permissions'
SET
  @DisplayName_eab4fe51 = N'Permissions'
SET
  @Description_eab4fe51 = N'Comma-separated permission codes in the permission set.'
SET
  @Type_eab4fe51 = N'nvarchar'
SET
  @Length_eab4fe51 = 4000
SET
  @AllowsNull_eab4fe51 = 1
SET
  @IsPrimaryKey_eab4fe51 = 0
SET
  @IsUniqueKey_eab4fe51 = 0
SET
  @IsReadOnly_eab4fe51 = 1
SET
  @IsRequired_eab4fe51 = 0
SET
  @Sequence_eab4fe51 = 3
SET
  @Status_eab4fe51 = N'Active'
SET
  @IsCustom_eab4fe51 = 0
SET
  @MetadataSource_eab4fe51 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_eab4fe51,
  @IntegrationObjectID = @IntegrationObjectID_eab4fe51,
  @Name = @Name_eab4fe51,
  @DisplayName = @DisplayName_eab4fe51,
  @Description = @Description_eab4fe51,
  @Category = @Category_eab4fe51,
  @Category_Clear = 1,
  @Type = @Type_eab4fe51,
  @Length = @Length_eab4fe51,
  @Precision = @Precision_eab4fe51,
  @Precision_Clear = 1,
  @Scale = @Scale_eab4fe51,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_eab4fe51,
  @DefaultValue = @DefaultValue_eab4fe51,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_eab4fe51,
  @IsUniqueKey = @IsUniqueKey_eab4fe51,
  @IsReadOnly = @IsReadOnly_eab4fe51,
  @IsRequired = @IsRequired_eab4fe51,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_eab4fe51,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_eab4fe51,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_eab4fe51,
  @Configuration = @Configuration_eab4fe51,
  @Configuration_Clear = 1,
  @Status = @Status_eab4fe51,
  @IsCustom = @IsCustom_eab4fe51,
  @MetadataSource = @MetadataSource_eab4fe51;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_155a34ae UNIQUEIDENTIFIER,
@IntegrationObjectID_155a34ae UNIQUEIDENTIFIER,
@Name_155a34ae NVARCHAR(255),
@DisplayName_155a34ae NVARCHAR(255),
@Description_155a34ae NVARCHAR(MAX),
@Category_155a34ae NVARCHAR(100),
@Type_155a34ae NVARCHAR(100),
@Length_155a34ae INT,
@Precision_155a34ae INT,
@Scale_155a34ae INT,
@AllowsNull_155a34ae BIT,
@DefaultValue_155a34ae NVARCHAR(255),
@IsPrimaryKey_155a34ae BIT,
@IsUniqueKey_155a34ae BIT,
@IsReadOnly_155a34ae BIT,
@IsRequired_155a34ae BIT,
@RelatedIntegrationObjectID_155a34ae UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_155a34ae NVARCHAR(255),
@Sequence_155a34ae INT,
@Configuration_155a34ae NVARCHAR(MAX),
@Status_155a34ae NVARCHAR(25),
@IsCustom_155a34ae BIT,
@MetadataSource_155a34ae NVARCHAR(20)
SET
  @ID_155a34ae = 'D25C5363-A182-41F0-BB5F-24BBA4D566FF'
SET
  @IntegrationObjectID_155a34ae = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_155a34ae = N'id'
SET
  @DisplayName_155a34ae = N'ID'
SET
  @Description_155a34ae = N'Internal Adaptive user ID.'
SET
  @Type_155a34ae = N'nvarchar'
SET
  @Length_155a34ae = 64
SET
  @AllowsNull_155a34ae = 0
SET
  @IsPrimaryKey_155a34ae = 1
SET
  @IsUniqueKey_155a34ae = 1
SET
  @IsReadOnly_155a34ae = 1
SET
  @IsRequired_155a34ae = 1
SET
  @Sequence_155a34ae = 1
SET
  @Status_155a34ae = N'Active'
SET
  @IsCustom_155a34ae = 0
SET
  @MetadataSource_155a34ae = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_155a34ae,
  @IntegrationObjectID = @IntegrationObjectID_155a34ae,
  @Name = @Name_155a34ae,
  @DisplayName = @DisplayName_155a34ae,
  @Description = @Description_155a34ae,
  @Category = @Category_155a34ae,
  @Category_Clear = 1,
  @Type = @Type_155a34ae,
  @Length = @Length_155a34ae,
  @Precision = @Precision_155a34ae,
  @Precision_Clear = 1,
  @Scale = @Scale_155a34ae,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_155a34ae,
  @DefaultValue = @DefaultValue_155a34ae,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_155a34ae,
  @IsUniqueKey = @IsUniqueKey_155a34ae,
  @IsReadOnly = @IsReadOnly_155a34ae,
  @IsRequired = @IsRequired_155a34ae,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_155a34ae,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_155a34ae,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_155a34ae,
  @Configuration = @Configuration_155a34ae,
  @Configuration_Clear = 1,
  @Status = @Status_155a34ae,
  @IsCustom = @IsCustom_155a34ae,
  @MetadataSource = @MetadataSource_155a34ae;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_27321a26 UNIQUEIDENTIFIER,
@IntegrationObjectID_27321a26 UNIQUEIDENTIFIER,
@Name_27321a26 NVARCHAR(255),
@DisplayName_27321a26 NVARCHAR(255),
@Description_27321a26 NVARCHAR(MAX),
@Category_27321a26 NVARCHAR(100),
@Type_27321a26 NVARCHAR(100),
@Length_27321a26 INT,
@Precision_27321a26 INT,
@Scale_27321a26 INT,
@AllowsNull_27321a26 BIT,
@DefaultValue_27321a26 NVARCHAR(255),
@IsPrimaryKey_27321a26 BIT,
@IsUniqueKey_27321a26 BIT,
@IsReadOnly_27321a26 BIT,
@IsRequired_27321a26 BIT,
@RelatedIntegrationObjectID_27321a26 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_27321a26 NVARCHAR(255),
@Sequence_27321a26 INT,
@Configuration_27321a26 NVARCHAR(MAX),
@Status_27321a26 NVARCHAR(25),
@IsCustom_27321a26 BIT,
@MetadataSource_27321a26 NVARCHAR(20)
SET
  @ID_27321a26 = '700B483D-EDDA-4AF5-8C7E-F90B73A490B4'
SET
  @IntegrationObjectID_27321a26 = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_27321a26 = N'guid'
SET
  @DisplayName_27321a26 = N'GUID'
SET
  @Description_27321a26 = N'Unique user GUID.'
SET
  @Type_27321a26 = N'nvarchar'
SET
  @Length_27321a26 = 128
SET
  @AllowsNull_27321a26 = 1
SET
  @IsPrimaryKey_27321a26 = 0
SET
  @IsUniqueKey_27321a26 = 0
SET
  @IsReadOnly_27321a26 = 1
SET
  @IsRequired_27321a26 = 0
SET
  @Sequence_27321a26 = 2
SET
  @Status_27321a26 = N'Active'
SET
  @IsCustom_27321a26 = 0
SET
  @MetadataSource_27321a26 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_27321a26,
  @IntegrationObjectID = @IntegrationObjectID_27321a26,
  @Name = @Name_27321a26,
  @DisplayName = @DisplayName_27321a26,
  @Description = @Description_27321a26,
  @Category = @Category_27321a26,
  @Category_Clear = 1,
  @Type = @Type_27321a26,
  @Length = @Length_27321a26,
  @Precision = @Precision_27321a26,
  @Precision_Clear = 1,
  @Scale = @Scale_27321a26,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_27321a26,
  @DefaultValue = @DefaultValue_27321a26,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_27321a26,
  @IsUniqueKey = @IsUniqueKey_27321a26,
  @IsReadOnly = @IsReadOnly_27321a26,
  @IsRequired = @IsRequired_27321a26,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_27321a26,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_27321a26,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_27321a26,
  @Configuration = @Configuration_27321a26,
  @Configuration_Clear = 1,
  @Status = @Status_27321a26,
  @IsCustom = @IsCustom_27321a26,
  @MetadataSource = @MetadataSource_27321a26;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_767b9121 UNIQUEIDENTIFIER,
@IntegrationObjectID_767b9121 UNIQUEIDENTIFIER,
@Name_767b9121 NVARCHAR(255),
@DisplayName_767b9121 NVARCHAR(255),
@Description_767b9121 NVARCHAR(MAX),
@Category_767b9121 NVARCHAR(100),
@Type_767b9121 NVARCHAR(100),
@Length_767b9121 INT,
@Precision_767b9121 INT,
@Scale_767b9121 INT,
@AllowsNull_767b9121 BIT,
@DefaultValue_767b9121 NVARCHAR(255),
@IsPrimaryKey_767b9121 BIT,
@IsUniqueKey_767b9121 BIT,
@IsReadOnly_767b9121 BIT,
@IsRequired_767b9121 BIT,
@RelatedIntegrationObjectID_767b9121 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_767b9121 NVARCHAR(255),
@Sequence_767b9121 INT,
@Configuration_767b9121 NVARCHAR(MAX),
@Status_767b9121 NVARCHAR(25),
@IsCustom_767b9121 BIT,
@MetadataSource_767b9121 NVARCHAR(20)
SET
  @ID_767b9121 = '1A932B90-3FAF-4314-BCC8-F0928EEB06A9'
SET
  @IntegrationObjectID_767b9121 = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_767b9121 = N'login'
SET
  @DisplayName_767b9121 = N'Login'
SET
  @Description_767b9121 = N'User login email or username.'
SET
  @Type_767b9121 = N'nvarchar'
SET
  @Length_767b9121 = 320
SET
  @AllowsNull_767b9121 = 1
SET
  @IsPrimaryKey_767b9121 = 0
SET
  @IsUniqueKey_767b9121 = 0
SET
  @IsReadOnly_767b9121 = 1
SET
  @IsRequired_767b9121 = 0
SET
  @Sequence_767b9121 = 3
SET
  @Status_767b9121 = N'Active'
SET
  @IsCustom_767b9121 = 0
SET
  @MetadataSource_767b9121 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_767b9121,
  @IntegrationObjectID = @IntegrationObjectID_767b9121,
  @Name = @Name_767b9121,
  @DisplayName = @DisplayName_767b9121,
  @Description = @Description_767b9121,
  @Category = @Category_767b9121,
  @Category_Clear = 1,
  @Type = @Type_767b9121,
  @Length = @Length_767b9121,
  @Precision = @Precision_767b9121,
  @Precision_Clear = 1,
  @Scale = @Scale_767b9121,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_767b9121,
  @DefaultValue = @DefaultValue_767b9121,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_767b9121,
  @IsUniqueKey = @IsUniqueKey_767b9121,
  @IsReadOnly = @IsReadOnly_767b9121,
  @IsRequired = @IsRequired_767b9121,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_767b9121,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_767b9121,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_767b9121,
  @Configuration = @Configuration_767b9121,
  @Configuration_Clear = 1,
  @Status = @Status_767b9121,
  @IsCustom = @IsCustom_767b9121,
  @MetadataSource = @MetadataSource_767b9121;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_1b77bf75 UNIQUEIDENTIFIER,
@IntegrationObjectID_1b77bf75 UNIQUEIDENTIFIER,
@Name_1b77bf75 NVARCHAR(255),
@DisplayName_1b77bf75 NVARCHAR(255),
@Description_1b77bf75 NVARCHAR(MAX),
@Category_1b77bf75 NVARCHAR(100),
@Type_1b77bf75 NVARCHAR(100),
@Length_1b77bf75 INT,
@Precision_1b77bf75 INT,
@Scale_1b77bf75 INT,
@AllowsNull_1b77bf75 BIT,
@DefaultValue_1b77bf75 NVARCHAR(255),
@IsPrimaryKey_1b77bf75 BIT,
@IsUniqueKey_1b77bf75 BIT,
@IsReadOnly_1b77bf75 BIT,
@IsRequired_1b77bf75 BIT,
@RelatedIntegrationObjectID_1b77bf75 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_1b77bf75 NVARCHAR(255),
@Sequence_1b77bf75 INT,
@Configuration_1b77bf75 NVARCHAR(MAX),
@Status_1b77bf75 NVARCHAR(25),
@IsCustom_1b77bf75 BIT,
@MetadataSource_1b77bf75 NVARCHAR(20)
SET
  @ID_1b77bf75 = '3F6A0AC0-A118-46D7-96FC-75B43CFE5726'
SET
  @IntegrationObjectID_1b77bf75 = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_1b77bf75 = N'name'
SET
  @DisplayName_1b77bf75 = N'Name'
SET
  @Description_1b77bf75 = N'User full display name.'
SET
  @Type_1b77bf75 = N'nvarchar'
SET
  @Length_1b77bf75 = 255
SET
  @AllowsNull_1b77bf75 = 1
SET
  @IsPrimaryKey_1b77bf75 = 0
SET
  @IsUniqueKey_1b77bf75 = 0
SET
  @IsReadOnly_1b77bf75 = 1
SET
  @IsRequired_1b77bf75 = 0
SET
  @Sequence_1b77bf75 = 4
SET
  @Status_1b77bf75 = N'Active'
SET
  @IsCustom_1b77bf75 = 0
SET
  @MetadataSource_1b77bf75 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_1b77bf75,
  @IntegrationObjectID = @IntegrationObjectID_1b77bf75,
  @Name = @Name_1b77bf75,
  @DisplayName = @DisplayName_1b77bf75,
  @Description = @Description_1b77bf75,
  @Category = @Category_1b77bf75,
  @Category_Clear = 1,
  @Type = @Type_1b77bf75,
  @Length = @Length_1b77bf75,
  @Precision = @Precision_1b77bf75,
  @Precision_Clear = 1,
  @Scale = @Scale_1b77bf75,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_1b77bf75,
  @DefaultValue = @DefaultValue_1b77bf75,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_1b77bf75,
  @IsUniqueKey = @IsUniqueKey_1b77bf75,
  @IsReadOnly = @IsReadOnly_1b77bf75,
  @IsRequired = @IsRequired_1b77bf75,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_1b77bf75,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_1b77bf75,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_1b77bf75,
  @Configuration = @Configuration_1b77bf75,
  @Configuration_Clear = 1,
  @Status = @Status_1b77bf75,
  @IsCustom = @IsCustom_1b77bf75,
  @MetadataSource = @MetadataSource_1b77bf75;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_bdde5d30 UNIQUEIDENTIFIER,
@IntegrationObjectID_bdde5d30 UNIQUEIDENTIFIER,
@Name_bdde5d30 NVARCHAR(255),
@DisplayName_bdde5d30 NVARCHAR(255),
@Description_bdde5d30 NVARCHAR(MAX),
@Category_bdde5d30 NVARCHAR(100),
@Type_bdde5d30 NVARCHAR(100),
@Length_bdde5d30 INT,
@Precision_bdde5d30 INT,
@Scale_bdde5d30 INT,
@AllowsNull_bdde5d30 BIT,
@DefaultValue_bdde5d30 NVARCHAR(255),
@IsPrimaryKey_bdde5d30 BIT,
@IsUniqueKey_bdde5d30 BIT,
@IsReadOnly_bdde5d30 BIT,
@IsRequired_bdde5d30 BIT,
@RelatedIntegrationObjectID_bdde5d30 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_bdde5d30 NVARCHAR(255),
@Sequence_bdde5d30 INT,
@Configuration_bdde5d30 NVARCHAR(MAX),
@Status_bdde5d30 NVARCHAR(25),
@IsCustom_bdde5d30 BIT,
@MetadataSource_bdde5d30 NVARCHAR(20)
SET
  @ID_bdde5d30 = 'E5E08986-0536-4EC1-9F5D-FBC0BF5E3A30'
SET
  @IntegrationObjectID_bdde5d30 = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_bdde5d30 = N'email'
SET
  @DisplayName_bdde5d30 = N'Email'
SET
  @Description_bdde5d30 = N'User email address.'
SET
  @Type_bdde5d30 = N'nvarchar'
SET
  @Length_bdde5d30 = 320
SET
  @AllowsNull_bdde5d30 = 1
SET
  @IsPrimaryKey_bdde5d30 = 0
SET
  @IsUniqueKey_bdde5d30 = 0
SET
  @IsReadOnly_bdde5d30 = 1
SET
  @IsRequired_bdde5d30 = 0
SET
  @Sequence_bdde5d30 = 5
SET
  @Status_bdde5d30 = N'Active'
SET
  @IsCustom_bdde5d30 = 0
SET
  @MetadataSource_bdde5d30 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_bdde5d30,
  @IntegrationObjectID = @IntegrationObjectID_bdde5d30,
  @Name = @Name_bdde5d30,
  @DisplayName = @DisplayName_bdde5d30,
  @Description = @Description_bdde5d30,
  @Category = @Category_bdde5d30,
  @Category_Clear = 1,
  @Type = @Type_bdde5d30,
  @Length = @Length_bdde5d30,
  @Precision = @Precision_bdde5d30,
  @Precision_Clear = 1,
  @Scale = @Scale_bdde5d30,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_bdde5d30,
  @DefaultValue = @DefaultValue_bdde5d30,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_bdde5d30,
  @IsUniqueKey = @IsUniqueKey_bdde5d30,
  @IsReadOnly = @IsReadOnly_bdde5d30,
  @IsRequired = @IsRequired_bdde5d30,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_bdde5d30,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_bdde5d30,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_bdde5d30,
  @Configuration = @Configuration_bdde5d30,
  @Configuration_Clear = 1,
  @Status = @Status_bdde5d30,
  @IsCustom = @IsCustom_bdde5d30,
  @MetadataSource = @MetadataSource_bdde5d30;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_61eeee32 UNIQUEIDENTIFIER,
@IntegrationObjectID_61eeee32 UNIQUEIDENTIFIER,
@Name_61eeee32 NVARCHAR(255),
@DisplayName_61eeee32 NVARCHAR(255),
@Description_61eeee32 NVARCHAR(MAX),
@Category_61eeee32 NVARCHAR(100),
@Type_61eeee32 NVARCHAR(100),
@Length_61eeee32 INT,
@Precision_61eeee32 INT,
@Scale_61eeee32 INT,
@AllowsNull_61eeee32 BIT,
@DefaultValue_61eeee32 NVARCHAR(255),
@IsPrimaryKey_61eeee32 BIT,
@IsUniqueKey_61eeee32 BIT,
@IsReadOnly_61eeee32 BIT,
@IsRequired_61eeee32 BIT,
@RelatedIntegrationObjectID_61eeee32 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_61eeee32 NVARCHAR(255),
@Sequence_61eeee32 INT,
@Configuration_61eeee32 NVARCHAR(MAX),
@Status_61eeee32 NVARCHAR(25),
@IsCustom_61eeee32 BIT,
@MetadataSource_61eeee32 NVARCHAR(20)
SET
  @ID_61eeee32 = '19318FAA-7BBF-4CBC-800F-235E6E25CC4C'
SET
  @IntegrationObjectID_61eeee32 = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_61eeee32 = N'roleId'
SET
  @DisplayName_61eeee32 = N'Role ID'
SET
  @Description_61eeee32 = N'Assigned security role ID.'
SET
  @Type_61eeee32 = N'nvarchar'
SET
  @Length_61eeee32 = 64
SET
  @AllowsNull_61eeee32 = 1
SET
  @IsPrimaryKey_61eeee32 = 0
SET
  @IsUniqueKey_61eeee32 = 0
SET
  @IsReadOnly_61eeee32 = 1
SET
  @IsRequired_61eeee32 = 0
SET
  @RelatedIntegrationObjectID_61eeee32 = '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF'
SET
  @RelatedIntegrationObjectFieldName_61eeee32 = N'id'
SET
  @Sequence_61eeee32 = 6
SET
  @Status_61eeee32 = N'Active'
SET
  @IsCustom_61eeee32 = 0
SET
  @MetadataSource_61eeee32 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_61eeee32,
  @IntegrationObjectID = @IntegrationObjectID_61eeee32,
  @Name = @Name_61eeee32,
  @DisplayName = @DisplayName_61eeee32,
  @Description = @Description_61eeee32,
  @Category = @Category_61eeee32,
  @Category_Clear = 1,
  @Type = @Type_61eeee32,
  @Length = @Length_61eeee32,
  @Precision = @Precision_61eeee32,
  @Precision_Clear = 1,
  @Scale = @Scale_61eeee32,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_61eeee32,
  @DefaultValue = @DefaultValue_61eeee32,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_61eeee32,
  @IsUniqueKey = @IsUniqueKey_61eeee32,
  @IsReadOnly = @IsReadOnly_61eeee32,
  @IsRequired = @IsRequired_61eeee32,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_61eeee32,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_61eeee32,
  @Sequence = @Sequence_61eeee32,
  @Configuration = @Configuration_61eeee32,
  @Configuration_Clear = 1,
  @Status = @Status_61eeee32,
  @IsCustom = @IsCustom_61eeee32,
  @MetadataSource = @MetadataSource_61eeee32;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_59e97cdf UNIQUEIDENTIFIER,
@IntegrationObjectID_59e97cdf UNIQUEIDENTIFIER,
@Name_59e97cdf NVARCHAR(255),
@DisplayName_59e97cdf NVARCHAR(255),
@Description_59e97cdf NVARCHAR(MAX),
@Category_59e97cdf NVARCHAR(100),
@Type_59e97cdf NVARCHAR(100),
@Length_59e97cdf INT,
@Precision_59e97cdf INT,
@Scale_59e97cdf INT,
@AllowsNull_59e97cdf BIT,
@DefaultValue_59e97cdf NVARCHAR(255),
@IsPrimaryKey_59e97cdf BIT,
@IsUniqueKey_59e97cdf BIT,
@IsReadOnly_59e97cdf BIT,
@IsRequired_59e97cdf BIT,
@RelatedIntegrationObjectID_59e97cdf UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_59e97cdf NVARCHAR(255),
@Sequence_59e97cdf INT,
@Configuration_59e97cdf NVARCHAR(MAX),
@Status_59e97cdf NVARCHAR(25),
@IsCustom_59e97cdf BIT,
@MetadataSource_59e97cdf NVARCHAR(20)
SET
  @ID_59e97cdf = 'A5E73B14-D60C-49DD-ADD7-461E4E7FD569'
SET
  @IntegrationObjectID_59e97cdf = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_59e97cdf = N'groupIds'
SET
  @DisplayName_59e97cdf = N'Group IDs'
SET
  @Description_59e97cdf = N'Comma-separated assigned user group IDs.'
SET
  @Type_59e97cdf = N'nvarchar'
SET
  @Length_59e97cdf = 1024
SET
  @AllowsNull_59e97cdf = 1
SET
  @IsPrimaryKey_59e97cdf = 0
SET
  @IsUniqueKey_59e97cdf = 0
SET
  @IsReadOnly_59e97cdf = 1
SET
  @IsRequired_59e97cdf = 0
SET
  @Sequence_59e97cdf = 7
SET
  @Status_59e97cdf = N'Active'
SET
  @IsCustom_59e97cdf = 0
SET
  @MetadataSource_59e97cdf = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_59e97cdf,
  @IntegrationObjectID = @IntegrationObjectID_59e97cdf,
  @Name = @Name_59e97cdf,
  @DisplayName = @DisplayName_59e97cdf,
  @Description = @Description_59e97cdf,
  @Category = @Category_59e97cdf,
  @Category_Clear = 1,
  @Type = @Type_59e97cdf,
  @Length = @Length_59e97cdf,
  @Precision = @Precision_59e97cdf,
  @Precision_Clear = 1,
  @Scale = @Scale_59e97cdf,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_59e97cdf,
  @DefaultValue = @DefaultValue_59e97cdf,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_59e97cdf,
  @IsUniqueKey = @IsUniqueKey_59e97cdf,
  @IsReadOnly = @IsReadOnly_59e97cdf,
  @IsRequired = @IsRequired_59e97cdf,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_59e97cdf,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_59e97cdf,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_59e97cdf,
  @Configuration = @Configuration_59e97cdf,
  @Configuration_Clear = 1,
  @Status = @Status_59e97cdf,
  @IsCustom = @IsCustom_59e97cdf,
  @MetadataSource = @MetadataSource_59e97cdf;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_0af8e0ac UNIQUEIDENTIFIER,
@IntegrationObjectID_0af8e0ac UNIQUEIDENTIFIER,
@Name_0af8e0ac NVARCHAR(255),
@DisplayName_0af8e0ac NVARCHAR(255),
@Description_0af8e0ac NVARCHAR(MAX),
@Category_0af8e0ac NVARCHAR(100),
@Type_0af8e0ac NVARCHAR(100),
@Length_0af8e0ac INT,
@Precision_0af8e0ac INT,
@Scale_0af8e0ac INT,
@AllowsNull_0af8e0ac BIT,
@DefaultValue_0af8e0ac NVARCHAR(255),
@IsPrimaryKey_0af8e0ac BIT,
@IsUniqueKey_0af8e0ac BIT,
@IsReadOnly_0af8e0ac BIT,
@IsRequired_0af8e0ac BIT,
@RelatedIntegrationObjectID_0af8e0ac UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_0af8e0ac NVARCHAR(255),
@Sequence_0af8e0ac INT,
@Configuration_0af8e0ac NVARCHAR(MAX),
@Status_0af8e0ac NVARCHAR(25),
@IsCustom_0af8e0ac BIT,
@MetadataSource_0af8e0ac NVARCHAR(20)
SET
  @ID_0af8e0ac = '2717B05C-A379-4E1E-820D-3A9210328B18'
SET
  @IntegrationObjectID_0af8e0ac = '2CD00694-C136-4402-B780-7E7796F15538'
SET
  @Name_0af8e0ac = N'enabled'
SET
  @DisplayName_0af8e0ac = N'Enabled'
SET
  @Description_0af8e0ac = N'Whether the user account is active.'
SET
  @Type_0af8e0ac = N'boolean'
SET
  @AllowsNull_0af8e0ac = 1
SET
  @IsPrimaryKey_0af8e0ac = 0
SET
  @IsUniqueKey_0af8e0ac = 0
SET
  @IsReadOnly_0af8e0ac = 1
SET
  @IsRequired_0af8e0ac = 0
SET
  @Sequence_0af8e0ac = 8
SET
  @Status_0af8e0ac = N'Active'
SET
  @IsCustom_0af8e0ac = 0
SET
  @MetadataSource_0af8e0ac = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_0af8e0ac,
  @IntegrationObjectID = @IntegrationObjectID_0af8e0ac,
  @Name = @Name_0af8e0ac,
  @DisplayName = @DisplayName_0af8e0ac,
  @Description = @Description_0af8e0ac,
  @Category = @Category_0af8e0ac,
  @Category_Clear = 1,
  @Type = @Type_0af8e0ac,
  @Length = @Length_0af8e0ac,
  @Length_Clear = 1,
  @Precision = @Precision_0af8e0ac,
  @Precision_Clear = 1,
  @Scale = @Scale_0af8e0ac,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_0af8e0ac,
  @DefaultValue = @DefaultValue_0af8e0ac,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_0af8e0ac,
  @IsUniqueKey = @IsUniqueKey_0af8e0ac,
  @IsReadOnly = @IsReadOnly_0af8e0ac,
  @IsRequired = @IsRequired_0af8e0ac,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_0af8e0ac,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_0af8e0ac,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_0af8e0ac,
  @Configuration = @Configuration_0af8e0ac,
  @Configuration_Clear = 1,
  @Status = @Status_0af8e0ac,
  @IsCustom = @IsCustom_0af8e0ac,
  @MetadataSource = @MetadataSource_0af8e0ac;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_3ec1fd1a UNIQUEIDENTIFIER,
@IntegrationObjectID_3ec1fd1a UNIQUEIDENTIFIER,
@Name_3ec1fd1a NVARCHAR(255),
@DisplayName_3ec1fd1a NVARCHAR(255),
@Description_3ec1fd1a NVARCHAR(MAX),
@Category_3ec1fd1a NVARCHAR(100),
@Type_3ec1fd1a NVARCHAR(100),
@Length_3ec1fd1a INT,
@Precision_3ec1fd1a INT,
@Scale_3ec1fd1a INT,
@AllowsNull_3ec1fd1a BIT,
@DefaultValue_3ec1fd1a NVARCHAR(255),
@IsPrimaryKey_3ec1fd1a BIT,
@IsUniqueKey_3ec1fd1a BIT,
@IsReadOnly_3ec1fd1a BIT,
@IsRequired_3ec1fd1a BIT,
@RelatedIntegrationObjectID_3ec1fd1a UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_3ec1fd1a NVARCHAR(255),
@Sequence_3ec1fd1a INT,
@Configuration_3ec1fd1a NVARCHAR(MAX),
@Status_3ec1fd1a NVARCHAR(25),
@IsCustom_3ec1fd1a BIT,
@MetadataSource_3ec1fd1a NVARCHAR(20)
SET
  @ID_3ec1fd1a = '061A7797-A1CD-4EC6-A533-B43060FE029D'
SET
  @IntegrationObjectID_3ec1fd1a = '6DFCF332-90FD-4BB6-82AD-D315EFC50B28'
SET
  @Name_3ec1fd1a = N'id'
SET
  @DisplayName_3ec1fd1a = N'ID'
SET
  @Description_3ec1fd1a = N'Internal Adaptive sheet ID.'
SET
  @Type_3ec1fd1a = N'nvarchar'
SET
  @Length_3ec1fd1a = 64
SET
  @AllowsNull_3ec1fd1a = 0
SET
  @IsPrimaryKey_3ec1fd1a = 1
SET
  @IsUniqueKey_3ec1fd1a = 1
SET
  @IsReadOnly_3ec1fd1a = 1
SET
  @IsRequired_3ec1fd1a = 1
SET
  @Sequence_3ec1fd1a = 1
SET
  @Status_3ec1fd1a = N'Active'
SET
  @IsCustom_3ec1fd1a = 0
SET
  @MetadataSource_3ec1fd1a = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_3ec1fd1a,
  @IntegrationObjectID = @IntegrationObjectID_3ec1fd1a,
  @Name = @Name_3ec1fd1a,
  @DisplayName = @DisplayName_3ec1fd1a,
  @Description = @Description_3ec1fd1a,
  @Category = @Category_3ec1fd1a,
  @Category_Clear = 1,
  @Type = @Type_3ec1fd1a,
  @Length = @Length_3ec1fd1a,
  @Precision = @Precision_3ec1fd1a,
  @Precision_Clear = 1,
  @Scale = @Scale_3ec1fd1a,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_3ec1fd1a,
  @DefaultValue = @DefaultValue_3ec1fd1a,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_3ec1fd1a,
  @IsUniqueKey = @IsUniqueKey_3ec1fd1a,
  @IsReadOnly = @IsReadOnly_3ec1fd1a,
  @IsRequired = @IsRequired_3ec1fd1a,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_3ec1fd1a,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_3ec1fd1a,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_3ec1fd1a,
  @Configuration = @Configuration_3ec1fd1a,
  @Configuration_Clear = 1,
  @Status = @Status_3ec1fd1a,
  @IsCustom = @IsCustom_3ec1fd1a,
  @MetadataSource = @MetadataSource_3ec1fd1a;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_ce2c7329 UNIQUEIDENTIFIER,
@IntegrationObjectID_ce2c7329 UNIQUEIDENTIFIER,
@Name_ce2c7329 NVARCHAR(255),
@DisplayName_ce2c7329 NVARCHAR(255),
@Description_ce2c7329 NVARCHAR(MAX),
@Category_ce2c7329 NVARCHAR(100),
@Type_ce2c7329 NVARCHAR(100),
@Length_ce2c7329 INT,
@Precision_ce2c7329 INT,
@Scale_ce2c7329 INT,
@AllowsNull_ce2c7329 BIT,
@DefaultValue_ce2c7329 NVARCHAR(255),
@IsPrimaryKey_ce2c7329 BIT,
@IsUniqueKey_ce2c7329 BIT,
@IsReadOnly_ce2c7329 BIT,
@IsRequired_ce2c7329 BIT,
@RelatedIntegrationObjectID_ce2c7329 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_ce2c7329 NVARCHAR(255),
@Sequence_ce2c7329 INT,
@Configuration_ce2c7329 NVARCHAR(MAX),
@Status_ce2c7329 NVARCHAR(25),
@IsCustom_ce2c7329 BIT,
@MetadataSource_ce2c7329 NVARCHAR(20)
SET
  @ID_ce2c7329 = 'C1BA05F3-ED71-4295-BA65-EE8B6B52524F'
SET
  @IntegrationObjectID_ce2c7329 = '6DFCF332-90FD-4BB6-82AD-D315EFC50B28'
SET
  @Name_ce2c7329 = N'name'
SET
  @DisplayName_ce2c7329 = N'Name'
SET
  @Description_ce2c7329 = N'Sheet display name.'
SET
  @Type_ce2c7329 = N'nvarchar'
SET
  @Length_ce2c7329 = 255
SET
  @AllowsNull_ce2c7329 = 1
SET
  @IsPrimaryKey_ce2c7329 = 0
SET
  @IsUniqueKey_ce2c7329 = 0
SET
  @IsReadOnly_ce2c7329 = 1
SET
  @IsRequired_ce2c7329 = 0
SET
  @Sequence_ce2c7329 = 2
SET
  @Status_ce2c7329 = N'Active'
SET
  @IsCustom_ce2c7329 = 0
SET
  @MetadataSource_ce2c7329 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_ce2c7329,
  @IntegrationObjectID = @IntegrationObjectID_ce2c7329,
  @Name = @Name_ce2c7329,
  @DisplayName = @DisplayName_ce2c7329,
  @Description = @Description_ce2c7329,
  @Category = @Category_ce2c7329,
  @Category_Clear = 1,
  @Type = @Type_ce2c7329,
  @Length = @Length_ce2c7329,
  @Precision = @Precision_ce2c7329,
  @Precision_Clear = 1,
  @Scale = @Scale_ce2c7329,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_ce2c7329,
  @DefaultValue = @DefaultValue_ce2c7329,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_ce2c7329,
  @IsUniqueKey = @IsUniqueKey_ce2c7329,
  @IsReadOnly = @IsReadOnly_ce2c7329,
  @IsRequired = @IsRequired_ce2c7329,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_ce2c7329,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_ce2c7329,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_ce2c7329,
  @Configuration = @Configuration_ce2c7329,
  @Configuration_Clear = 1,
  @Status = @Status_ce2c7329,
  @IsCustom = @IsCustom_ce2c7329,
  @MetadataSource = @MetadataSource_ce2c7329;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_dc127650 UNIQUEIDENTIFIER,
@IntegrationObjectID_dc127650 UNIQUEIDENTIFIER,
@Name_dc127650 NVARCHAR(255),
@DisplayName_dc127650 NVARCHAR(255),
@Description_dc127650 NVARCHAR(MAX),
@Category_dc127650 NVARCHAR(100),
@Type_dc127650 NVARCHAR(100),
@Length_dc127650 INT,
@Precision_dc127650 INT,
@Scale_dc127650 INT,
@AllowsNull_dc127650 BIT,
@DefaultValue_dc127650 NVARCHAR(255),
@IsPrimaryKey_dc127650 BIT,
@IsUniqueKey_dc127650 BIT,
@IsReadOnly_dc127650 BIT,
@IsRequired_dc127650 BIT,
@RelatedIntegrationObjectID_dc127650 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_dc127650 NVARCHAR(255),
@Sequence_dc127650 INT,
@Configuration_dc127650 NVARCHAR(MAX),
@Status_dc127650 NVARCHAR(25),
@IsCustom_dc127650 BIT,
@MetadataSource_dc127650 NVARCHAR(20)
SET
  @ID_dc127650 = 'EB775FE9-3223-40D2-A6C3-B569DE71DC19'
SET
  @IntegrationObjectID_dc127650 = '6DFCF332-90FD-4BB6-82AD-D315EFC50B28'
SET
  @Name_dc127650 = N'type'
SET
  @DisplayName_dc127650 = N'Type'
SET
  @Description_dc127650 = N'Sheet type (STANDARD, CUBE, MODELED, or HTML).'
SET
  @Type_dc127650 = N'nvarchar'
SET
  @Length_dc127650 = 64
SET
  @AllowsNull_dc127650 = 1
SET
  @IsPrimaryKey_dc127650 = 0
SET
  @IsUniqueKey_dc127650 = 0
SET
  @IsReadOnly_dc127650 = 1
SET
  @IsRequired_dc127650 = 0
SET
  @Sequence_dc127650 = 3
SET
  @Status_dc127650 = N'Active'
SET
  @IsCustom_dc127650 = 0
SET
  @MetadataSource_dc127650 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_dc127650,
  @IntegrationObjectID = @IntegrationObjectID_dc127650,
  @Name = @Name_dc127650,
  @DisplayName = @DisplayName_dc127650,
  @Description = @Description_dc127650,
  @Category = @Category_dc127650,
  @Category_Clear = 1,
  @Type = @Type_dc127650,
  @Length = @Length_dc127650,
  @Precision = @Precision_dc127650,
  @Precision_Clear = 1,
  @Scale = @Scale_dc127650,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_dc127650,
  @DefaultValue = @DefaultValue_dc127650,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_dc127650,
  @IsUniqueKey = @IsUniqueKey_dc127650,
  @IsReadOnly = @IsReadOnly_dc127650,
  @IsRequired = @IsRequired_dc127650,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_dc127650,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_dc127650,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_dc127650,
  @Configuration = @Configuration_dc127650,
  @Configuration_Clear = 1,
  @Status = @Status_dc127650,
  @IsCustom = @IsCustom_dc127650,
  @MetadataSource = @MetadataSource_dc127650;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_e4dd3f50 UNIQUEIDENTIFIER,
@IntegrationObjectID_e4dd3f50 UNIQUEIDENTIFIER,
@Name_e4dd3f50 NVARCHAR(255),
@DisplayName_e4dd3f50 NVARCHAR(255),
@Description_e4dd3f50 NVARCHAR(MAX),
@Category_e4dd3f50 NVARCHAR(100),
@Type_e4dd3f50 NVARCHAR(100),
@Length_e4dd3f50 INT,
@Precision_e4dd3f50 INT,
@Scale_e4dd3f50 INT,
@AllowsNull_e4dd3f50 BIT,
@DefaultValue_e4dd3f50 NVARCHAR(255),
@IsPrimaryKey_e4dd3f50 BIT,
@IsUniqueKey_e4dd3f50 BIT,
@IsReadOnly_e4dd3f50 BIT,
@IsRequired_e4dd3f50 BIT,
@RelatedIntegrationObjectID_e4dd3f50 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_e4dd3f50 NVARCHAR(255),
@Sequence_e4dd3f50 INT,
@Configuration_e4dd3f50 NVARCHAR(MAX),
@Status_e4dd3f50 NVARCHAR(25),
@IsCustom_e4dd3f50 BIT,
@MetadataSource_e4dd3f50 NVARCHAR(20)
SET
  @ID_e4dd3f50 = '7F7A4126-10C0-4203-B379-FDB6668F2287'
SET
  @IntegrationObjectID_e4dd3f50 = '6DFCF332-90FD-4BB6-82AD-D315EFC50B28'
SET
  @Name_e4dd3f50 = N'description'
SET
  @DisplayName_e4dd3f50 = N'Description'
SET
  @Description_e4dd3f50 = N'Sheet description text.'
SET
  @Type_e4dd3f50 = N'nvarchar'
SET
  @Length_e4dd3f50 = 4000
SET
  @AllowsNull_e4dd3f50 = 1
SET
  @IsPrimaryKey_e4dd3f50 = 0
SET
  @IsUniqueKey_e4dd3f50 = 0
SET
  @IsReadOnly_e4dd3f50 = 1
SET
  @IsRequired_e4dd3f50 = 0
SET
  @Sequence_e4dd3f50 = 4
SET
  @Status_e4dd3f50 = N'Active'
SET
  @IsCustom_e4dd3f50 = 0
SET
  @MetadataSource_e4dd3f50 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_e4dd3f50,
  @IntegrationObjectID = @IntegrationObjectID_e4dd3f50,
  @Name = @Name_e4dd3f50,
  @DisplayName = @DisplayName_e4dd3f50,
  @Description = @Description_e4dd3f50,
  @Category = @Category_e4dd3f50,
  @Category_Clear = 1,
  @Type = @Type_e4dd3f50,
  @Length = @Length_e4dd3f50,
  @Precision = @Precision_e4dd3f50,
  @Precision_Clear = 1,
  @Scale = @Scale_e4dd3f50,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_e4dd3f50,
  @DefaultValue = @DefaultValue_e4dd3f50,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_e4dd3f50,
  @IsUniqueKey = @IsUniqueKey_e4dd3f50,
  @IsReadOnly = @IsReadOnly_e4dd3f50,
  @IsRequired = @IsRequired_e4dd3f50,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_e4dd3f50,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_e4dd3f50,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_e4dd3f50,
  @Configuration = @Configuration_e4dd3f50,
  @Configuration_Clear = 1,
  @Status = @Status_e4dd3f50,
  @IsCustom = @IsCustom_e4dd3f50,
  @MetadataSource = @MetadataSource_e4dd3f50;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_0725d20a UNIQUEIDENTIFIER,
@IntegrationObjectID_0725d20a UNIQUEIDENTIFIER,
@Name_0725d20a NVARCHAR(255),
@DisplayName_0725d20a NVARCHAR(255),
@Description_0725d20a NVARCHAR(MAX),
@Category_0725d20a NVARCHAR(100),
@Type_0725d20a NVARCHAR(100),
@Length_0725d20a INT,
@Precision_0725d20a INT,
@Scale_0725d20a INT,
@AllowsNull_0725d20a BIT,
@DefaultValue_0725d20a NVARCHAR(255),
@IsPrimaryKey_0725d20a BIT,
@IsUniqueKey_0725d20a BIT,
@IsReadOnly_0725d20a BIT,
@IsRequired_0725d20a BIT,
@RelatedIntegrationObjectID_0725d20a UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_0725d20a NVARCHAR(255),
@Sequence_0725d20a INT,
@Configuration_0725d20a NVARCHAR(MAX),
@Status_0725d20a NVARCHAR(25),
@IsCustom_0725d20a BIT,
@MetadataSource_0725d20a NVARCHAR(20)
SET
  @ID_0725d20a = '97F79A05-A1FF-47C4-A519-B7C70E503B65'
SET
  @IntegrationObjectID_0725d20a = 'FACA78F6-2ECD-404B-8161-9534D4A24676'
SET
  @Name_0725d20a = N'id'
SET
  @DisplayName_0725d20a = N'ID'
SET
  @Description_0725d20a = N'Internal transaction definition ID or name.'
SET
  @Type_0725d20a = N'nvarchar'
SET
  @Length_0725d20a = 128
SET
  @AllowsNull_0725d20a = 0
SET
  @IsPrimaryKey_0725d20a = 1
SET
  @IsUniqueKey_0725d20a = 1
SET
  @IsReadOnly_0725d20a = 1
SET
  @IsRequired_0725d20a = 1
SET
  @Sequence_0725d20a = 1
SET
  @Status_0725d20a = N'Active'
SET
  @IsCustom_0725d20a = 0
SET
  @MetadataSource_0725d20a = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_0725d20a,
  @IntegrationObjectID = @IntegrationObjectID_0725d20a,
  @Name = @Name_0725d20a,
  @DisplayName = @DisplayName_0725d20a,
  @Description = @Description_0725d20a,
  @Category = @Category_0725d20a,
  @Category_Clear = 1,
  @Type = @Type_0725d20a,
  @Length = @Length_0725d20a,
  @Precision = @Precision_0725d20a,
  @Precision_Clear = 1,
  @Scale = @Scale_0725d20a,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_0725d20a,
  @DefaultValue = @DefaultValue_0725d20a,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_0725d20a,
  @IsUniqueKey = @IsUniqueKey_0725d20a,
  @IsReadOnly = @IsReadOnly_0725d20a,
  @IsRequired = @IsRequired_0725d20a,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_0725d20a,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_0725d20a,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_0725d20a,
  @Configuration = @Configuration_0725d20a,
  @Configuration_Clear = 1,
  @Status = @Status_0725d20a,
  @IsCustom = @IsCustom_0725d20a,
  @MetadataSource = @MetadataSource_0725d20a;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_67e20d05 UNIQUEIDENTIFIER,
@IntegrationObjectID_67e20d05 UNIQUEIDENTIFIER,
@Name_67e20d05 NVARCHAR(255),
@DisplayName_67e20d05 NVARCHAR(255),
@Description_67e20d05 NVARCHAR(MAX),
@Category_67e20d05 NVARCHAR(100),
@Type_67e20d05 NVARCHAR(100),
@Length_67e20d05 INT,
@Precision_67e20d05 INT,
@Scale_67e20d05 INT,
@AllowsNull_67e20d05 BIT,
@DefaultValue_67e20d05 NVARCHAR(255),
@IsPrimaryKey_67e20d05 BIT,
@IsUniqueKey_67e20d05 BIT,
@IsReadOnly_67e20d05 BIT,
@IsRequired_67e20d05 BIT,
@RelatedIntegrationObjectID_67e20d05 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_67e20d05 NVARCHAR(255),
@Sequence_67e20d05 INT,
@Configuration_67e20d05 NVARCHAR(MAX),
@Status_67e20d05 NVARCHAR(25),
@IsCustom_67e20d05 BIT,
@MetadataSource_67e20d05 NVARCHAR(20)
SET
  @ID_67e20d05 = 'DBD73075-CC44-4E7D-B924-EA2A1987D8F3'
SET
  @IntegrationObjectID_67e20d05 = 'FACA78F6-2ECD-404B-8161-9534D4A24676'
SET
  @Name_67e20d05 = N'name'
SET
  @DisplayName_67e20d05 = N'Name'
SET
  @Description_67e20d05 = N'Transaction definition name.'
SET
  @Type_67e20d05 = N'nvarchar'
SET
  @Length_67e20d05 = 255
SET
  @AllowsNull_67e20d05 = 1
SET
  @IsPrimaryKey_67e20d05 = 0
SET
  @IsUniqueKey_67e20d05 = 0
SET
  @IsReadOnly_67e20d05 = 1
SET
  @IsRequired_67e20d05 = 0
SET
  @Sequence_67e20d05 = 2
SET
  @Status_67e20d05 = N'Active'
SET
  @IsCustom_67e20d05 = 0
SET
  @MetadataSource_67e20d05 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_67e20d05,
  @IntegrationObjectID = @IntegrationObjectID_67e20d05,
  @Name = @Name_67e20d05,
  @DisplayName = @DisplayName_67e20d05,
  @Description = @Description_67e20d05,
  @Category = @Category_67e20d05,
  @Category_Clear = 1,
  @Type = @Type_67e20d05,
  @Length = @Length_67e20d05,
  @Precision = @Precision_67e20d05,
  @Precision_Clear = 1,
  @Scale = @Scale_67e20d05,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_67e20d05,
  @DefaultValue = @DefaultValue_67e20d05,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_67e20d05,
  @IsUniqueKey = @IsUniqueKey_67e20d05,
  @IsReadOnly = @IsReadOnly_67e20d05,
  @IsRequired = @IsRequired_67e20d05,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_67e20d05,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_67e20d05,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_67e20d05,
  @Configuration = @Configuration_67e20d05,
  @Configuration_Clear = 1,
  @Status = @Status_67e20d05,
  @IsCustom = @IsCustom_67e20d05,
  @MetadataSource = @MetadataSource_67e20d05;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_f1f5dfdd UNIQUEIDENTIFIER,
@IntegrationObjectID_f1f5dfdd UNIQUEIDENTIFIER,
@Name_f1f5dfdd NVARCHAR(255),
@DisplayName_f1f5dfdd NVARCHAR(255),
@Description_f1f5dfdd NVARCHAR(MAX),
@Category_f1f5dfdd NVARCHAR(100),
@Type_f1f5dfdd NVARCHAR(100),
@Length_f1f5dfdd INT,
@Precision_f1f5dfdd INT,
@Scale_f1f5dfdd INT,
@AllowsNull_f1f5dfdd BIT,
@DefaultValue_f1f5dfdd NVARCHAR(255),
@IsPrimaryKey_f1f5dfdd BIT,
@IsUniqueKey_f1f5dfdd BIT,
@IsReadOnly_f1f5dfdd BIT,
@IsRequired_f1f5dfdd BIT,
@RelatedIntegrationObjectID_f1f5dfdd UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_f1f5dfdd NVARCHAR(255),
@Sequence_f1f5dfdd INT,
@Configuration_f1f5dfdd NVARCHAR(MAX),
@Status_f1f5dfdd NVARCHAR(25),
@IsCustom_f1f5dfdd BIT,
@MetadataSource_f1f5dfdd NVARCHAR(20)
SET
  @ID_f1f5dfdd = 'DF4CF648-0EDB-4734-B139-85098F9976CE'
SET
  @IntegrationObjectID_f1f5dfdd = 'FACA78F6-2ECD-404B-8161-9534D4A24676'
SET
  @Name_f1f5dfdd = N'code'
SET
  @DisplayName_f1f5dfdd = N'Code'
SET
  @Description_f1f5dfdd = N'Transaction definition code.'
SET
  @Type_f1f5dfdd = N'nvarchar'
SET
  @Length_f1f5dfdd = 128
SET
  @AllowsNull_f1f5dfdd = 1
SET
  @IsPrimaryKey_f1f5dfdd = 0
SET
  @IsUniqueKey_f1f5dfdd = 0
SET
  @IsReadOnly_f1f5dfdd = 1
SET
  @IsRequired_f1f5dfdd = 0
SET
  @Sequence_f1f5dfdd = 3
SET
  @Status_f1f5dfdd = N'Active'
SET
  @IsCustom_f1f5dfdd = 0
SET
  @MetadataSource_f1f5dfdd = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_f1f5dfdd,
  @IntegrationObjectID = @IntegrationObjectID_f1f5dfdd,
  @Name = @Name_f1f5dfdd,
  @DisplayName = @DisplayName_f1f5dfdd,
  @Description = @Description_f1f5dfdd,
  @Category = @Category_f1f5dfdd,
  @Category_Clear = 1,
  @Type = @Type_f1f5dfdd,
  @Length = @Length_f1f5dfdd,
  @Precision = @Precision_f1f5dfdd,
  @Precision_Clear = 1,
  @Scale = @Scale_f1f5dfdd,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_f1f5dfdd,
  @DefaultValue = @DefaultValue_f1f5dfdd,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_f1f5dfdd,
  @IsUniqueKey = @IsUniqueKey_f1f5dfdd,
  @IsReadOnly = @IsReadOnly_f1f5dfdd,
  @IsRequired = @IsRequired_f1f5dfdd,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_f1f5dfdd,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_f1f5dfdd,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_f1f5dfdd,
  @Configuration = @Configuration_f1f5dfdd,
  @Configuration_Clear = 1,
  @Status = @Status_f1f5dfdd,
  @IsCustom = @IsCustom_f1f5dfdd,
  @MetadataSource = @MetadataSource_f1f5dfdd;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_215046b3 UNIQUEIDENTIFIER,
@IntegrationObjectID_215046b3 UNIQUEIDENTIFIER,
@Name_215046b3 NVARCHAR(255),
@DisplayName_215046b3 NVARCHAR(255),
@Description_215046b3 NVARCHAR(MAX),
@Category_215046b3 NVARCHAR(100),
@Type_215046b3 NVARCHAR(100),
@Length_215046b3 INT,
@Precision_215046b3 INT,
@Scale_215046b3 INT,
@AllowsNull_215046b3 BIT,
@DefaultValue_215046b3 NVARCHAR(255),
@IsPrimaryKey_215046b3 BIT,
@IsUniqueKey_215046b3 BIT,
@IsReadOnly_215046b3 BIT,
@IsRequired_215046b3 BIT,
@RelatedIntegrationObjectID_215046b3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_215046b3 NVARCHAR(255),
@Sequence_215046b3 INT,
@Configuration_215046b3 NVARCHAR(MAX),
@Status_215046b3 NVARCHAR(25),
@IsCustom_215046b3 BIT,
@MetadataSource_215046b3 NVARCHAR(20)
SET
  @ID_215046b3 = '7D8FBA15-BAEC-47FD-BAAD-FBB77A53CF02'
SET
  @IntegrationObjectID_215046b3 = 'FACA78F6-2ECD-404B-8161-9534D4A24676'
SET
  @Name_215046b3 = N'description'
SET
  @DisplayName_215046b3 = N'Description'
SET
  @Description_215046b3 = N'Transaction definition description.'
SET
  @Type_215046b3 = N'nvarchar'
SET
  @Length_215046b3 = 4000
SET
  @AllowsNull_215046b3 = 1
SET
  @IsPrimaryKey_215046b3 = 0
SET
  @IsUniqueKey_215046b3 = 0
SET
  @IsReadOnly_215046b3 = 1
SET
  @IsRequired_215046b3 = 0
SET
  @Sequence_215046b3 = 4
SET
  @Status_215046b3 = N'Active'
SET
  @IsCustom_215046b3 = 0
SET
  @MetadataSource_215046b3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_215046b3,
  @IntegrationObjectID = @IntegrationObjectID_215046b3,
  @Name = @Name_215046b3,
  @DisplayName = @DisplayName_215046b3,
  @Description = @Description_215046b3,
  @Category = @Category_215046b3,
  @Category_Clear = 1,
  @Type = @Type_215046b3,
  @Length = @Length_215046b3,
  @Precision = @Precision_215046b3,
  @Precision_Clear = 1,
  @Scale = @Scale_215046b3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_215046b3,
  @DefaultValue = @DefaultValue_215046b3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_215046b3,
  @IsUniqueKey = @IsUniqueKey_215046b3,
  @IsReadOnly = @IsReadOnly_215046b3,
  @IsRequired = @IsRequired_215046b3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_215046b3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_215046b3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_215046b3,
  @Configuration = @Configuration_215046b3,
  @Configuration_Clear = 1,
  @Status = @Status_215046b3,
  @IsCustom = @IsCustom_215046b3,
  @MetadataSource = @MetadataSource_215046b3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_ee682ebc UNIQUEIDENTIFIER,
@IntegrationObjectID_ee682ebc UNIQUEIDENTIFIER,
@Name_ee682ebc NVARCHAR(255),
@DisplayName_ee682ebc NVARCHAR(255),
@Description_ee682ebc NVARCHAR(MAX),
@Category_ee682ebc NVARCHAR(100),
@Type_ee682ebc NVARCHAR(100),
@Length_ee682ebc INT,
@Precision_ee682ebc INT,
@Scale_ee682ebc INT,
@AllowsNull_ee682ebc BIT,
@DefaultValue_ee682ebc NVARCHAR(255),
@IsPrimaryKey_ee682ebc BIT,
@IsUniqueKey_ee682ebc BIT,
@IsReadOnly_ee682ebc BIT,
@IsRequired_ee682ebc BIT,
@RelatedIntegrationObjectID_ee682ebc UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_ee682ebc NVARCHAR(255),
@Sequence_ee682ebc INT,
@Configuration_ee682ebc NVARCHAR(MAX),
@Status_ee682ebc NVARCHAR(25),
@IsCustom_ee682ebc BIT,
@MetadataSource_ee682ebc NVARCHAR(20)
SET
  @ID_ee682ebc = 'DF8345A2-BE0A-43E2-99A5-C244F5FBF9D9'
SET
  @IntegrationObjectID_ee682ebc = 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F'
SET
  @Name_ee682ebc = N'RowKey'
SET
  @DisplayName_ee682ebc = N'Row Key'
SET
  @Description_ee682ebc = N'Deterministic composite key (Version|Account Code|Level Name|dimensions).'
SET
  @Type_ee682ebc = N'nvarchar'
SET
  @Length_ee682ebc = 700
SET
  @AllowsNull_ee682ebc = 0
SET
  @IsPrimaryKey_ee682ebc = 1
SET
  @IsUniqueKey_ee682ebc = 1
SET
  @IsReadOnly_ee682ebc = 1
SET
  @IsRequired_ee682ebc = 1
SET
  @Sequence_ee682ebc = 1
SET
  @Status_ee682ebc = N'Active'
SET
  @IsCustom_ee682ebc = 0
SET
  @MetadataSource_ee682ebc = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_ee682ebc,
  @IntegrationObjectID = @IntegrationObjectID_ee682ebc,
  @Name = @Name_ee682ebc,
  @DisplayName = @DisplayName_ee682ebc,
  @Description = @Description_ee682ebc,
  @Category = @Category_ee682ebc,
  @Category_Clear = 1,
  @Type = @Type_ee682ebc,
  @Length = @Length_ee682ebc,
  @Precision = @Precision_ee682ebc,
  @Precision_Clear = 1,
  @Scale = @Scale_ee682ebc,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_ee682ebc,
  @DefaultValue = @DefaultValue_ee682ebc,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_ee682ebc,
  @IsUniqueKey = @IsUniqueKey_ee682ebc,
  @IsReadOnly = @IsReadOnly_ee682ebc,
  @IsRequired = @IsRequired_ee682ebc,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_ee682ebc,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_ee682ebc,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_ee682ebc,
  @Configuration = @Configuration_ee682ebc,
  @Configuration_Clear = 1,
  @Status = @Status_ee682ebc,
  @IsCustom = @IsCustom_ee682ebc,
  @MetadataSource = @MetadataSource_ee682ebc;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_4f306ca3 UNIQUEIDENTIFIER,
@IntegrationObjectID_4f306ca3 UNIQUEIDENTIFIER,
@Name_4f306ca3 NVARCHAR(255),
@DisplayName_4f306ca3 NVARCHAR(255),
@Description_4f306ca3 NVARCHAR(MAX),
@Category_4f306ca3 NVARCHAR(100),
@Type_4f306ca3 NVARCHAR(100),
@Length_4f306ca3 INT,
@Precision_4f306ca3 INT,
@Scale_4f306ca3 INT,
@AllowsNull_4f306ca3 BIT,
@DefaultValue_4f306ca3 NVARCHAR(255),
@IsPrimaryKey_4f306ca3 BIT,
@IsUniqueKey_4f306ca3 BIT,
@IsReadOnly_4f306ca3 BIT,
@IsRequired_4f306ca3 BIT,
@RelatedIntegrationObjectID_4f306ca3 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_4f306ca3 NVARCHAR(255),
@Sequence_4f306ca3 INT,
@Configuration_4f306ca3 NVARCHAR(MAX),
@Status_4f306ca3 NVARCHAR(25),
@IsCustom_4f306ca3 BIT,
@MetadataSource_4f306ca3 NVARCHAR(20)
SET
  @ID_4f306ca3 = 'E5243E37-3840-4029-82F8-602BF69598D6'
SET
  @IntegrationObjectID_4f306ca3 = 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F'
SET
  @Name_4f306ca3 = N'Version'
SET
  @DisplayName_4f306ca3 = N'Version'
SET
  @Description_4f306ca3 = N'Adaptive version name exported for this row.'
SET
  @Type_4f306ca3 = N'nvarchar'
SET
  @Length_4f306ca3 = 255
SET
  @AllowsNull_4f306ca3 = 1
SET
  @IsPrimaryKey_4f306ca3 = 0
SET
  @IsUniqueKey_4f306ca3 = 0
SET
  @IsReadOnly_4f306ca3 = 1
SET
  @IsRequired_4f306ca3 = 0
SET
  @Sequence_4f306ca3 = 2
SET
  @Status_4f306ca3 = N'Active'
SET
  @IsCustom_4f306ca3 = 0
SET
  @MetadataSource_4f306ca3 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_4f306ca3,
  @IntegrationObjectID = @IntegrationObjectID_4f306ca3,
  @Name = @Name_4f306ca3,
  @DisplayName = @DisplayName_4f306ca3,
  @Description = @Description_4f306ca3,
  @Category = @Category_4f306ca3,
  @Category_Clear = 1,
  @Type = @Type_4f306ca3,
  @Length = @Length_4f306ca3,
  @Precision = @Precision_4f306ca3,
  @Precision_Clear = 1,
  @Scale = @Scale_4f306ca3,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_4f306ca3,
  @DefaultValue = @DefaultValue_4f306ca3,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_4f306ca3,
  @IsUniqueKey = @IsUniqueKey_4f306ca3,
  @IsReadOnly = @IsReadOnly_4f306ca3,
  @IsRequired = @IsRequired_4f306ca3,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_4f306ca3,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_4f306ca3,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_4f306ca3,
  @Configuration = @Configuration_4f306ca3,
  @Configuration_Clear = 1,
  @Status = @Status_4f306ca3,
  @IsCustom = @IsCustom_4f306ca3,
  @MetadataSource = @MetadataSource_4f306ca3;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_acd6a2f0 UNIQUEIDENTIFIER,
@IntegrationObjectID_acd6a2f0 UNIQUEIDENTIFIER,
@Name_acd6a2f0 NVARCHAR(255),
@DisplayName_acd6a2f0 NVARCHAR(255),
@Description_acd6a2f0 NVARCHAR(MAX),
@Category_acd6a2f0 NVARCHAR(100),
@Type_acd6a2f0 NVARCHAR(100),
@Length_acd6a2f0 INT,
@Precision_acd6a2f0 INT,
@Scale_acd6a2f0 INT,
@AllowsNull_acd6a2f0 BIT,
@DefaultValue_acd6a2f0 NVARCHAR(255),
@IsPrimaryKey_acd6a2f0 BIT,
@IsUniqueKey_acd6a2f0 BIT,
@IsReadOnly_acd6a2f0 BIT,
@IsRequired_acd6a2f0 BIT,
@RelatedIntegrationObjectID_acd6a2f0 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_acd6a2f0 NVARCHAR(255),
@Sequence_acd6a2f0 INT,
@Configuration_acd6a2f0 NVARCHAR(MAX),
@Status_acd6a2f0 NVARCHAR(25),
@IsCustom_acd6a2f0 BIT,
@MetadataSource_acd6a2f0 NVARCHAR(20)
SET
  @ID_acd6a2f0 = 'FDBA3B2F-E325-47F8-926F-1D67283C269B'
SET
  @IntegrationObjectID_acd6a2f0 = 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F'
SET
  @Name_acd6a2f0 = N'Account Name'
SET
  @DisplayName_acd6a2f0 = N'Account Name'
SET
  @Description_acd6a2f0 = N'Account display name from exportData CSV.'
SET
  @Type_acd6a2f0 = N'nvarchar'
SET
  @Length_acd6a2f0 = 255
SET
  @AllowsNull_acd6a2f0 = 1
SET
  @IsPrimaryKey_acd6a2f0 = 0
SET
  @IsUniqueKey_acd6a2f0 = 0
SET
  @IsReadOnly_acd6a2f0 = 1
SET
  @IsRequired_acd6a2f0 = 0
SET
  @Sequence_acd6a2f0 = 3
SET
  @Status_acd6a2f0 = N'Active'
SET
  @IsCustom_acd6a2f0 = 0
SET
  @MetadataSource_acd6a2f0 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_acd6a2f0,
  @IntegrationObjectID = @IntegrationObjectID_acd6a2f0,
  @Name = @Name_acd6a2f0,
  @DisplayName = @DisplayName_acd6a2f0,
  @Description = @Description_acd6a2f0,
  @Category = @Category_acd6a2f0,
  @Category_Clear = 1,
  @Type = @Type_acd6a2f0,
  @Length = @Length_acd6a2f0,
  @Precision = @Precision_acd6a2f0,
  @Precision_Clear = 1,
  @Scale = @Scale_acd6a2f0,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_acd6a2f0,
  @DefaultValue = @DefaultValue_acd6a2f0,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_acd6a2f0,
  @IsUniqueKey = @IsUniqueKey_acd6a2f0,
  @IsReadOnly = @IsReadOnly_acd6a2f0,
  @IsRequired = @IsRequired_acd6a2f0,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_acd6a2f0,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_acd6a2f0,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_acd6a2f0,
  @Configuration = @Configuration_acd6a2f0,
  @Configuration_Clear = 1,
  @Status = @Status_acd6a2f0,
  @IsCustom = @IsCustom_acd6a2f0,
  @MetadataSource = @MetadataSource_acd6a2f0;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_cdff5944 UNIQUEIDENTIFIER,
@IntegrationObjectID_cdff5944 UNIQUEIDENTIFIER,
@Name_cdff5944 NVARCHAR(255),
@DisplayName_cdff5944 NVARCHAR(255),
@Description_cdff5944 NVARCHAR(MAX),
@Category_cdff5944 NVARCHAR(100),
@Type_cdff5944 NVARCHAR(100),
@Length_cdff5944 INT,
@Precision_cdff5944 INT,
@Scale_cdff5944 INT,
@AllowsNull_cdff5944 BIT,
@DefaultValue_cdff5944 NVARCHAR(255),
@IsPrimaryKey_cdff5944 BIT,
@IsUniqueKey_cdff5944 BIT,
@IsReadOnly_cdff5944 BIT,
@IsRequired_cdff5944 BIT,
@RelatedIntegrationObjectID_cdff5944 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_cdff5944 NVARCHAR(255),
@Sequence_cdff5944 INT,
@Configuration_cdff5944 NVARCHAR(MAX),
@Status_cdff5944 NVARCHAR(25),
@IsCustom_cdff5944 BIT,
@MetadataSource_cdff5944 NVARCHAR(20)
SET
  @ID_cdff5944 = 'F33120D4-B046-4785-B9B5-F25A27BC25D4'
SET
  @IntegrationObjectID_cdff5944 = 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F'
SET
  @Name_cdff5944 = N'Account Code'
SET
  @DisplayName_cdff5944 = N'Account Code'
SET
  @Description_cdff5944 = N'Account code from exportData CSV.'
SET
  @Type_cdff5944 = N'nvarchar'
SET
  @Length_cdff5944 = 128
SET
  @AllowsNull_cdff5944 = 1
SET
  @IsPrimaryKey_cdff5944 = 0
SET
  @IsUniqueKey_cdff5944 = 0
SET
  @IsReadOnly_cdff5944 = 1
SET
  @IsRequired_cdff5944 = 0
SET
  @Sequence_cdff5944 = 4
SET
  @Status_cdff5944 = N'Active'
SET
  @IsCustom_cdff5944 = 0
SET
  @MetadataSource_cdff5944 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_cdff5944,
  @IntegrationObjectID = @IntegrationObjectID_cdff5944,
  @Name = @Name_cdff5944,
  @DisplayName = @DisplayName_cdff5944,
  @Description = @Description_cdff5944,
  @Category = @Category_cdff5944,
  @Category_Clear = 1,
  @Type = @Type_cdff5944,
  @Length = @Length_cdff5944,
  @Precision = @Precision_cdff5944,
  @Precision_Clear = 1,
  @Scale = @Scale_cdff5944,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_cdff5944,
  @DefaultValue = @DefaultValue_cdff5944,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_cdff5944,
  @IsUniqueKey = @IsUniqueKey_cdff5944,
  @IsReadOnly = @IsReadOnly_cdff5944,
  @IsRequired = @IsRequired_cdff5944,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_cdff5944,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_cdff5944,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_cdff5944,
  @Configuration = @Configuration_cdff5944,
  @Configuration_Clear = 1,
  @Status = @Status_cdff5944,
  @IsCustom = @IsCustom_cdff5944,
  @MetadataSource = @MetadataSource_cdff5944;

GO

-- Save MJ: Integration Object Fields (core SP call only)
DECLARE @ID_54b141f2 UNIQUEIDENTIFIER,
@IntegrationObjectID_54b141f2 UNIQUEIDENTIFIER,
@Name_54b141f2 NVARCHAR(255),
@DisplayName_54b141f2 NVARCHAR(255),
@Description_54b141f2 NVARCHAR(MAX),
@Category_54b141f2 NVARCHAR(100),
@Type_54b141f2 NVARCHAR(100),
@Length_54b141f2 INT,
@Precision_54b141f2 INT,
@Scale_54b141f2 INT,
@AllowsNull_54b141f2 BIT,
@DefaultValue_54b141f2 NVARCHAR(255),
@IsPrimaryKey_54b141f2 BIT,
@IsUniqueKey_54b141f2 BIT,
@IsReadOnly_54b141f2 BIT,
@IsRequired_54b141f2 BIT,
@RelatedIntegrationObjectID_54b141f2 UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_54b141f2 NVARCHAR(255),
@Sequence_54b141f2 INT,
@Configuration_54b141f2 NVARCHAR(MAX),
@Status_54b141f2 NVARCHAR(25),
@IsCustom_54b141f2 BIT,
@MetadataSource_54b141f2 NVARCHAR(20)
SET
  @ID_54b141f2 = 'BA3B19E5-D325-47A9-A3C1-6496519AEFF1'
SET
  @IntegrationObjectID_54b141f2 = 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F'
SET
  @Name_54b141f2 = N'Level Name'
SET
  @DisplayName_54b141f2 = N'Level Name'
SET
  @Description_54b141f2 = N'Organization level name from exportData CSV.'
SET
  @Type_54b141f2 = N'nvarchar'
SET
  @Length_54b141f2 = 255
SET
  @AllowsNull_54b141f2 = 1
SET
  @IsPrimaryKey_54b141f2 = 0
SET
  @IsUniqueKey_54b141f2 = 0
SET
  @IsReadOnly_54b141f2 = 1
SET
  @IsRequired_54b141f2 = 0
SET
  @Sequence_54b141f2 = 5
SET
  @Status_54b141f2 = N'Active'
SET
  @IsCustom_54b141f2 = 0
SET
  @MetadataSource_54b141f2 = N'Declared'
EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_54b141f2,
  @IntegrationObjectID = @IntegrationObjectID_54b141f2,
  @Name = @Name_54b141f2,
  @DisplayName = @DisplayName_54b141f2,
  @Description = @Description_54b141f2,
  @Category = @Category_54b141f2,
  @Category_Clear = 1,
  @Type = @Type_54b141f2,
  @Length = @Length_54b141f2,
  @Precision = @Precision_54b141f2,
  @Precision_Clear = 1,
  @Scale = @Scale_54b141f2,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_54b141f2,
  @DefaultValue = @DefaultValue_54b141f2,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_54b141f2,
  @IsUniqueKey = @IsUniqueKey_54b141f2,
  @IsReadOnly = @IsReadOnly_54b141f2,
  @IsRequired = @IsRequired_54b141f2,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_54b141f2,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_54b141f2,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_54b141f2,
  @Configuration = @Configuration_54b141f2,
  @Configuration_Clear = 1,
  @Status = @Status_54b141f2,
  @IsCustom = @IsCustom_54b141f2,
  @MetadataSource = @MetadataSource_54b141f2;

GO
