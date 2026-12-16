-- ============================================================================
-- MemberJunction PostgreSQL Migration
-- Converted from SQL Server using TypeScript conversion pipeline
-- ============================================================================

-- Extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Schema
--
-- The schema name is emitted UNQUOTED, so PostgreSQL folds it to lowercase. That is deliberate and
-- self-consistent: everything downstream in a converted migration refers to it unquoted too, so
-- both definition and lookup land on the same folded name.
--
-- DOWNSTREAM NOTE for the build engineer: a PostgreSQL database that was populated by an EARLIER
-- converter — one that emitted a quoted, case-preserved name — already holds that mixed-case
-- schema: for a target named MySchema_Name, the quoted "MySchema_Name". Re-converting against
-- that database creates a SECOND, empty schema myschema_name rather than reusing the existing
-- one, because IF NOT EXISTS compares the folded name and finds no match. The repo's own committed
-- migrations-pg files are unaffected (the only quoted CREATE SCHEMAs there are the four pg_dump
-- baselines, which this path does not produce), so this is an open-app / downstream concern, not
-- one for this repo's Flyway history.
CREATE SCHEMA IF NOT EXISTS __mj;
SET search_path TO __mj, public;

-- Ensure backslashes in string literals are treated literally (not as escape sequences)
SET standard_conforming_strings = on;

-- NOTE: Earlier converter versions made INTEGER to BOOLEAN cast implicit by
-- modifying the system catalog so SS-style INSERT INTO bool_col VALUES (1)
-- would work. That modification required pg_catalog write privileges, which
-- managed PG (RDS, Aurora, Cloud SQL, Azure) does not grant. As of v5.30 all
-- bulk INSERTs are emitted with native TRUE/FALSE values directly, so the
-- cast modification is no longer needed. Removed to support managed-PG
-- installs out of the box.


-- ===================== Data (INSERT/UPDATE/DELETE) =====================

-- Adaptive Connector — connector metadata seed
-- Seeds the core __mj integration catalog (CredentialType / Integration / IntegrationObject / IntegrationObjectField).
-- Generated from Finance/Adaptive/metadata and AdaptiveCatalog.ts.

-- Save MJ: Credential Types (core SP call only)
DO $mj$
DECLARE
  p_ID_ad350bc1 UUID;
  p_Name_ad350bc1 VARCHAR(100);
  p_Description_ad350bc1 TEXT;
  p_Category_ad350bc1 VARCHAR(50);
  p_FieldSchema_ad350bc1 TEXT;
  p_IconClass_ad350bc1 VARCHAR(100);
  p_ValidationEndpoint_ad350bc1 VARCHAR(500);
BEGIN
  p_ID_ad350bc1 := '4A91B62E-8C43-4F7D-A219-5E7B8C3D1F40';
  p_Name_ad350bc1 := 'Adaptive';
  p_Description_ad350bc1 := 'Workday Adaptive Planning XML Web Services API credentials supporting both Native login/password and Workday OAuth 2.0 JWT Bearer Grant authentication.';
  p_Category_ad350bc1 := 'Integration';
  p_FieldSchema_ad350bc1 := '{"$schema":"http://json-schema.org/draft-07/schema#","type":"object","title":"Workday Adaptive Planning","description":"Workday Adaptive Planning XML Web Services API credentials. Supports both Native Adaptive credentials (Login + Password) and Workday OAuth 2.0 JWT Bearer Grant (WorkdayTokenUrl + WorkdayPlanningApiUrl + ClientId + Username + PrivateKeyPem).","properties":{"AuthMode":{"type":"string","title":"Authentication Mode","description":"Use ''Native'' for standalone Adaptive Planning login/password accounts or ''WorkdayJWT'' for Workday-unified OAuth 2.0 JWT Bearer tenants.","enum":["Native","WorkdayJWT"],"default":"Native","isSecret":false,"order":0},"ApiEndpoint":{"type":"string","title":"XML API Endpoint","description":"Regional Workday Adaptive Planning XML Web Services endpoint (US default: https://api.adaptiveplanning.com/api/v40; EU: https://api.adaptiveplanning.eu/api/v40; SG: https://sgapi.adaptiveplanning.com/api/v40).","default":"https://api.adaptiveplanning.com/api/v40","isSecret":false,"order":1},"InstanceCode":{"type":"string","title":"Instance Code (Optional)","description":"Target instance code from Administration > General Setup > Code. Leave blank to use the user''s default instance.","isSecret":false,"order":2},"Login":{"type":"string","title":"Login (Native Mode)","description":"Dedicated Adaptive Planning integration user email/login (required when AuthMode is Native).","isSecret":false,"order":3},"Password":{"type":"string","title":"Password (Native Mode)","description":"Password for the Adaptive Planning integration user (required when AuthMode is Native).","isSecret":true,"order":4},"WorkdayTokenUrl":{"type":"string","title":"Workday OAuth Token URL (WorkdayJWT Mode)","description":"Workday OAuth 2.0 token endpoint (e.g., https://{host}/ccx/oauth2/{tenant}/token).","isSecret":false,"order":5},"WorkdayPlanningApiUrl":{"type":"string","title":"Workday Adaptive Token URL (WorkdayJWT Mode)","description":"Workday planning API token endpoint (e.g., https://{host}/ccx/api/planning/v1/{tenant}/adaptiveAPIAccessToken).","isSecret":false,"order":6},"ClientId":{"type":"string","title":"API Client ID (WorkdayJWT Mode)","description":"Client ID of the Workday API Client configured with JWT Bearer Grant and Adaptive Planning scope.","isSecret":false,"order":7},"Username":{"type":"string","title":"Integration System User (WorkdayJWT Mode)","description":"Workday ISU username placed in the JWT ''sub'' claim.","isSecret":false,"order":8},"PrivateKeyPem":{"type":"string","title":"X.509 Private Key PEM (WorkdayJWT Mode)","description":"PEM-encoded RSA private key matching the X.509 certificate uploaded to the Workday API Client.","isSecret":true,"format":"password","order":9},"Locale":{"type":"string","title":"Locale (Optional)","description":"Optional Adaptive API locale code (e.g., en_US).","isSecret":false,"order":10}},"anyOf":[{"required":["Login","Password"]},{"required":["WorkdayTokenUrl","WorkdayPlanningApiUrl","ClientId","Username","PrivateKeyPem"]}]}';
  p_IconClass_ad350bc1 := 'fa-solid fa-chart-line';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateCredentialType' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateCredentialType"(p_data := jsonb_build_object(
    'ID', p_ID_ad350bc1,
    'Name', p_Name_ad350bc1,
    'Description', p_Description_ad350bc1,
    'Category', p_Category_ad350bc1,
    'FieldSchema', p_FieldSchema_ad350bc1,
    'IconClass', p_IconClass_ad350bc1,
    'ValidationEndpoint', p_ValidationEndpoint_ad350bc1
  ));
  ELSE
    PERFORM __mj."spCreateCredentialType"(p_ID := p_ID_ad350bc1, p_Name := p_Name_ad350bc1, p_Description := p_Description_ad350bc1, p_Category := p_Category_ad350bc1, p_FieldSchema := p_FieldSchema_ad350bc1, p_IconClass := p_IconClass_ad350bc1, p_ValidationEndpoint := p_ValidationEndpoint_ad350bc1, p_ValidationEndpoint_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integrations (core SP call only)
DO $mj$
DECLARE
  p_Name_65e279f6 VARCHAR(100);
  p_Description_65e279f6 VARCHAR(255);
  p_NavigationBaseURL_65e279f6 VARCHAR(500);
  p_ClassName_65e279f6 VARCHAR(100);
  p_ImportPath_65e279f6 VARCHAR(100);
  p_BatchMaxRequestCount_65e279f6 INTEGER;
  p_BatchRequestWaitTime_65e279f6 INTEGER;
  p_ID_65e279f6 UUID;
  p_CredentialTypeID_65e279f6 UUID;
  p_Icon_65e279f6 TEXT;
  p_Configuration_65e279f6 TEXT;
BEGIN
  p_Name_65e279f6 := 'Adaptive';
  p_Description_65e279f6 := 'Workday Adaptive Planning FP&A connector (XML Web Services API v40). Read-only sync of versions, accounts, levels, level attributes, dimensions, attributes, currencies, calendars, time periods, security roles, raw AccountData, and modeled sheets.';
  p_NavigationBaseURL_65e279f6 := 'https://login.adaptiveplanning.com';
  p_ClassName_65e279f6 := '@memberjunction/connector-adaptive';
  p_ImportPath_65e279f6 := '@memberjunction/connector-adaptive';
  p_BatchMaxRequestCount_65e279f6 := -1;
  p_BatchRequestWaitTime_65e279f6 := -1;
  p_ID_65e279f6 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_CredentialTypeID_65e279f6 := '4A91B62E-8C43-4F7D-A219-5E7B8C3D1F40';
  p_Icon_65e279f6 := 'fa-solid fa-chart-line';
  p_Configuration_65e279f6 := '{"DeclaredAgainst":{"sourceUrl":"https://doc.workday.com/en-us/adaptive-planning.html","apiVersion":"v40","accessedAt":"2026-12-15","liveProbedAt":"2026-12-15","note":"Catalog attributes and exportData CSV shape verified live against https://api.adaptiveplanning.com/api/v40 on 2026-12-15."},"AuthFlow":"native-xml-or-workday-jwt","DefaultSyncDirection":"Pull","WriteCapability":{"supported":false},"DiscoveryIsAuthoritative":false}';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegration' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegration"(p_data := jsonb_build_object(
    'Name', p_Name_65e279f6,
    'Description', p_Description_65e279f6,
    'NavigationBaseURL', p_NavigationBaseURL_65e279f6,
    'ClassName', p_ClassName_65e279f6,
    'ImportPath', p_ImportPath_65e279f6,
    'BatchMaxRequestCount', p_BatchMaxRequestCount_65e279f6,
    'BatchRequestWaitTime', p_BatchRequestWaitTime_65e279f6,
    'ID', p_ID_65e279f6,
    'CredentialTypeID', p_CredentialTypeID_65e279f6,
    'Icon', p_Icon_65e279f6,
    'Configuration', p_Configuration_65e279f6
  ));
  ELSE
    PERFORM __mj."spCreateIntegration"(p_Name := p_Name_65e279f6, p_Description := p_Description_65e279f6, p_NavigationBaseURL := p_NavigationBaseURL_65e279f6, p_ClassName := p_ClassName_65e279f6, p_ImportPath := p_ImportPath_65e279f6, p_BatchMaxRequestCount := p_BatchMaxRequestCount_65e279f6, p_BatchRequestWaitTime := p_BatchRequestWaitTime_65e279f6, p_ID := p_ID_65e279f6, p_CredentialTypeID := p_CredentialTypeID_65e279f6, p_Icon := p_Icon_65e279f6, p_Configuration := p_Configuration_65e279f6);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_3c86e829 UUID;
  p_IntegrationID_3c86e829 UUID;
  p_Name_3c86e829 VARCHAR(255);
  p_DisplayName_3c86e829 VARCHAR(255);
  p_Description_3c86e829 TEXT;
  p_Category_3c86e829 VARCHAR(100);
  p_APIPath_3c86e829 VARCHAR(500);
  p_ResponseDataKey_3c86e829 VARCHAR(255);
  p_DefaultPageSize_3c86e829 INTEGER;
  p_SupportsPagination_3c86e829 BOOLEAN;
  p_PaginationType_3c86e829 VARCHAR(20);
  p_SupportsIncrementalSync_3c86e829 BOOLEAN;
  p_SupportsWrite_3c86e829 BOOLEAN;
  p_DefaultQueryParams_3c86e829 TEXT;
  p_Configuration_3c86e829 TEXT;
  p_Sequence_3c86e829 INTEGER;
  p_Status_3c86e829 VARCHAR(25);
  p_WriteAPIPath_3c86e829 VARCHAR(500);
  p_WriteMethod_3c86e829 VARCHAR(10);
  p_DeleteMethod_3c86e829 VARCHAR(10);
  p_IsCustom_3c86e829 BOOLEAN;
  p_CreateAPIPath_3c86e829 TEXT;
  p_CreateMethod_3c86e829 VARCHAR(20);
  p_CreateBodyShape_3c86e829 VARCHAR(50);
  p_CreateBodyKey_3c86e829 VARCHAR(100);
  p_CreateIDLocation_3c86e829 VARCHAR(20);
  p_UpdateAPIPath_3c86e829 TEXT;
  p_UpdateMethod_3c86e829 VARCHAR(20);
  p_UpdateBodyShape_3c86e829 VARCHAR(50);
  p_UpdateBodyKey_3c86e829 VARCHAR(100);
  p_UpdateIDLocation_3c86e829 VARCHAR(20);
  p_DeleteAPIPath_3c86e829 TEXT;
  p_DeleteIDLocation_3c86e829 VARCHAR(20);
  p_IncrementalWatermarkField_3c86e829 VARCHAR(255);
  p_MetadataSource_3c86e829 VARCHAR(20);
  p_SupportsCreate_3c86e829 BOOLEAN;
  p_SupportsUpdate_3c86e829 BOOLEAN;
  p_SupportsDelete_3c86e829 BOOLEAN;
  p_SyncStrategy_3c86e829 VARCHAR(50);
  p_ContentHashApplicable_3c86e829 BOOLEAN;
  p_StableOrderingKey_3c86e829 VARCHAR(255);
BEGIN
  p_ID_3c86e829 := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_IntegrationID_3c86e829 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_3c86e829 := 'Instance';
  p_DisplayName_3c86e829 := 'Instance';
  p_Description_3c86e829 := 'Workday Adaptive Planning instances accessible to the API credential.';
  p_Category_3c86e829 := 'System';
  p_APIPath_3c86e829 := '/api/v40#exportInstances';
  p_DefaultPageSize_3c86e829 := 100;
  p_SupportsPagination_3c86e829 := FALSE;
  p_PaginationType_3c86e829 := 'None';
  p_SupportsIncrementalSync_3c86e829 := FALSE;
  p_SupportsWrite_3c86e829 := FALSE;
  p_Sequence_3c86e829 := 1;
  p_Status_3c86e829 := 'Active';
  p_WriteMethod_3c86e829 := 'POST';
  p_DeleteMethod_3c86e829 := 'DELETE';
  p_IsCustom_3c86e829 := FALSE;
  p_MetadataSource_3c86e829 := 'Declared';
  p_SupportsCreate_3c86e829 := FALSE;
  p_SupportsUpdate_3c86e829 := FALSE;
  p_SupportsDelete_3c86e829 := FALSE;
  p_ContentHashApplicable_3c86e829 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_3c86e829,
    'IntegrationID', p_IntegrationID_3c86e829,
    'Name', p_Name_3c86e829,
    'DisplayName', p_DisplayName_3c86e829,
    'Description', p_Description_3c86e829,
    'Category', p_Category_3c86e829,
    'APIPath', p_APIPath_3c86e829,
    'ResponseDataKey', p_ResponseDataKey_3c86e829,
    'DefaultPageSize', p_DefaultPageSize_3c86e829,
    'SupportsPagination', p_SupportsPagination_3c86e829,
    'PaginationType', p_PaginationType_3c86e829,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_3c86e829,
    'SupportsWrite', p_SupportsWrite_3c86e829,
    'DefaultQueryParams', p_DefaultQueryParams_3c86e829,
    'Configuration', p_Configuration_3c86e829,
    'Sequence', p_Sequence_3c86e829,
    'Status', p_Status_3c86e829,
    'WriteAPIPath', p_WriteAPIPath_3c86e829,
    'WriteMethod', p_WriteMethod_3c86e829,
    'DeleteMethod', p_DeleteMethod_3c86e829,
    'IsCustom', p_IsCustom_3c86e829,
    'CreateAPIPath', p_CreateAPIPath_3c86e829,
    'CreateMethod', p_CreateMethod_3c86e829,
    'CreateBodyShape', p_CreateBodyShape_3c86e829,
    'CreateBodyKey', p_CreateBodyKey_3c86e829,
    'CreateIDLocation', p_CreateIDLocation_3c86e829,
    'UpdateAPIPath', p_UpdateAPIPath_3c86e829,
    'UpdateMethod', p_UpdateMethod_3c86e829,
    'UpdateBodyShape', p_UpdateBodyShape_3c86e829,
    'UpdateBodyKey', p_UpdateBodyKey_3c86e829,
    'UpdateIDLocation', p_UpdateIDLocation_3c86e829,
    'DeleteAPIPath', p_DeleteAPIPath_3c86e829,
    'DeleteIDLocation', p_DeleteIDLocation_3c86e829,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_3c86e829,
    'MetadataSource', p_MetadataSource_3c86e829,
    'SupportsCreate', p_SupportsCreate_3c86e829,
    'SupportsUpdate', p_SupportsUpdate_3c86e829,
    'SupportsDelete', p_SupportsDelete_3c86e829,
    'SyncStrategy', p_SyncStrategy_3c86e829,
    'ContentHashApplicable', p_ContentHashApplicable_3c86e829,
    'StableOrderingKey', p_StableOrderingKey_3c86e829
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_3c86e829, p_IntegrationID := p_IntegrationID_3c86e829, p_Name := p_Name_3c86e829, p_DisplayName := p_DisplayName_3c86e829, p_Description := p_Description_3c86e829, p_Category := p_Category_3c86e829, p_APIPath := p_APIPath_3c86e829, p_ResponseDataKey := p_ResponseDataKey_3c86e829, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_3c86e829, p_SupportsPagination := p_SupportsPagination_3c86e829, p_PaginationType := p_PaginationType_3c86e829, p_SupportsIncrementalSync := p_SupportsIncrementalSync_3c86e829, p_SupportsWrite := p_SupportsWrite_3c86e829, p_DefaultQueryParams := p_DefaultQueryParams_3c86e829, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_3c86e829, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_3c86e829, p_Status := p_Status_3c86e829, p_WriteAPIPath := p_WriteAPIPath_3c86e829, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_3c86e829, p_DeleteMethod := p_DeleteMethod_3c86e829, p_IsCustom := p_IsCustom_3c86e829, p_CreateAPIPath := p_CreateAPIPath_3c86e829, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_3c86e829, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_3c86e829, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_3c86e829, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_3c86e829, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_3c86e829, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_3c86e829, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_3c86e829, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_3c86e829, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_3c86e829, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_3c86e829, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_3c86e829, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_3c86e829, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_3c86e829, p_SupportsCreate := p_SupportsCreate_3c86e829, p_SupportsUpdate := p_SupportsUpdate_3c86e829, p_SupportsDelete := p_SupportsDelete_3c86e829, p_SyncStrategy := p_SyncStrategy_3c86e829, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_3c86e829, p_StableOrderingKey := p_StableOrderingKey_3c86e829, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_8e590956 UUID;
  p_IntegrationID_8e590956 UUID;
  p_Name_8e590956 VARCHAR(255);
  p_DisplayName_8e590956 VARCHAR(255);
  p_Description_8e590956 TEXT;
  p_Category_8e590956 VARCHAR(100);
  p_APIPath_8e590956 VARCHAR(500);
  p_ResponseDataKey_8e590956 VARCHAR(255);
  p_DefaultPageSize_8e590956 INTEGER;
  p_SupportsPagination_8e590956 BOOLEAN;
  p_PaginationType_8e590956 VARCHAR(20);
  p_SupportsIncrementalSync_8e590956 BOOLEAN;
  p_SupportsWrite_8e590956 BOOLEAN;
  p_DefaultQueryParams_8e590956 TEXT;
  p_Configuration_8e590956 TEXT;
  p_Sequence_8e590956 INTEGER;
  p_Status_8e590956 VARCHAR(25);
  p_WriteAPIPath_8e590956 VARCHAR(500);
  p_WriteMethod_8e590956 VARCHAR(10);
  p_DeleteMethod_8e590956 VARCHAR(10);
  p_IsCustom_8e590956 BOOLEAN;
  p_CreateAPIPath_8e590956 TEXT;
  p_CreateMethod_8e590956 VARCHAR(20);
  p_CreateBodyShape_8e590956 VARCHAR(50);
  p_CreateBodyKey_8e590956 VARCHAR(100);
  p_CreateIDLocation_8e590956 VARCHAR(20);
  p_UpdateAPIPath_8e590956 TEXT;
  p_UpdateMethod_8e590956 VARCHAR(20);
  p_UpdateBodyShape_8e590956 VARCHAR(50);
  p_UpdateBodyKey_8e590956 VARCHAR(100);
  p_UpdateIDLocation_8e590956 VARCHAR(20);
  p_DeleteAPIPath_8e590956 TEXT;
  p_DeleteIDLocation_8e590956 VARCHAR(20);
  p_IncrementalWatermarkField_8e590956 VARCHAR(255);
  p_MetadataSource_8e590956 VARCHAR(20);
  p_SupportsCreate_8e590956 BOOLEAN;
  p_SupportsUpdate_8e590956 BOOLEAN;
  p_SupportsDelete_8e590956 BOOLEAN;
  p_SyncStrategy_8e590956 VARCHAR(50);
  p_ContentHashApplicable_8e590956 BOOLEAN;
  p_StableOrderingKey_8e590956 VARCHAR(255);
BEGIN
  p_ID_8e590956 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_IntegrationID_8e590956 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_8e590956 := 'Version';
  p_DisplayName_8e590956 := 'Version';
  p_Description_8e590956 := 'Actuals, budgets, forecasts, and sub-versions defined in Adaptive Planning.';
  p_Category_8e590956 := 'Planning Structure';
  p_APIPath_8e590956 := '/api/v40#exportVersions';
  p_DefaultPageSize_8e590956 := 100;
  p_SupportsPagination_8e590956 := FALSE;
  p_PaginationType_8e590956 := 'None';
  p_SupportsIncrementalSync_8e590956 := FALSE;
  p_SupportsWrite_8e590956 := FALSE;
  p_Sequence_8e590956 := 2;
  p_Status_8e590956 := 'Active';
  p_WriteMethod_8e590956 := 'POST';
  p_DeleteMethod_8e590956 := 'DELETE';
  p_IsCustom_8e590956 := FALSE;
  p_MetadataSource_8e590956 := 'Declared';
  p_SupportsCreate_8e590956 := FALSE;
  p_SupportsUpdate_8e590956 := FALSE;
  p_SupportsDelete_8e590956 := FALSE;
  p_ContentHashApplicable_8e590956 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_8e590956,
    'IntegrationID', p_IntegrationID_8e590956,
    'Name', p_Name_8e590956,
    'DisplayName', p_DisplayName_8e590956,
    'Description', p_Description_8e590956,
    'Category', p_Category_8e590956,
    'APIPath', p_APIPath_8e590956,
    'ResponseDataKey', p_ResponseDataKey_8e590956,
    'DefaultPageSize', p_DefaultPageSize_8e590956,
    'SupportsPagination', p_SupportsPagination_8e590956,
    'PaginationType', p_PaginationType_8e590956,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_8e590956,
    'SupportsWrite', p_SupportsWrite_8e590956,
    'DefaultQueryParams', p_DefaultQueryParams_8e590956,
    'Configuration', p_Configuration_8e590956,
    'Sequence', p_Sequence_8e590956,
    'Status', p_Status_8e590956,
    'WriteAPIPath', p_WriteAPIPath_8e590956,
    'WriteMethod', p_WriteMethod_8e590956,
    'DeleteMethod', p_DeleteMethod_8e590956,
    'IsCustom', p_IsCustom_8e590956,
    'CreateAPIPath', p_CreateAPIPath_8e590956,
    'CreateMethod', p_CreateMethod_8e590956,
    'CreateBodyShape', p_CreateBodyShape_8e590956,
    'CreateBodyKey', p_CreateBodyKey_8e590956,
    'CreateIDLocation', p_CreateIDLocation_8e590956,
    'UpdateAPIPath', p_UpdateAPIPath_8e590956,
    'UpdateMethod', p_UpdateMethod_8e590956,
    'UpdateBodyShape', p_UpdateBodyShape_8e590956,
    'UpdateBodyKey', p_UpdateBodyKey_8e590956,
    'UpdateIDLocation', p_UpdateIDLocation_8e590956,
    'DeleteAPIPath', p_DeleteAPIPath_8e590956,
    'DeleteIDLocation', p_DeleteIDLocation_8e590956,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_8e590956,
    'MetadataSource', p_MetadataSource_8e590956,
    'SupportsCreate', p_SupportsCreate_8e590956,
    'SupportsUpdate', p_SupportsUpdate_8e590956,
    'SupportsDelete', p_SupportsDelete_8e590956,
    'SyncStrategy', p_SyncStrategy_8e590956,
    'ContentHashApplicable', p_ContentHashApplicable_8e590956,
    'StableOrderingKey', p_StableOrderingKey_8e590956
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_8e590956, p_IntegrationID := p_IntegrationID_8e590956, p_Name := p_Name_8e590956, p_DisplayName := p_DisplayName_8e590956, p_Description := p_Description_8e590956, p_Category := p_Category_8e590956, p_APIPath := p_APIPath_8e590956, p_ResponseDataKey := p_ResponseDataKey_8e590956, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_8e590956, p_SupportsPagination := p_SupportsPagination_8e590956, p_PaginationType := p_PaginationType_8e590956, p_SupportsIncrementalSync := p_SupportsIncrementalSync_8e590956, p_SupportsWrite := p_SupportsWrite_8e590956, p_DefaultQueryParams := p_DefaultQueryParams_8e590956, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_8e590956, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_8e590956, p_Status := p_Status_8e590956, p_WriteAPIPath := p_WriteAPIPath_8e590956, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_8e590956, p_DeleteMethod := p_DeleteMethod_8e590956, p_IsCustom := p_IsCustom_8e590956, p_CreateAPIPath := p_CreateAPIPath_8e590956, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_8e590956, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_8e590956, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_8e590956, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_8e590956, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_8e590956, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_8e590956, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_8e590956, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_8e590956, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_8e590956, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_8e590956, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_8e590956, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_8e590956, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_8e590956, p_SupportsCreate := p_SupportsCreate_8e590956, p_SupportsUpdate := p_SupportsUpdate_8e590956, p_SupportsDelete := p_SupportsDelete_8e590956, p_SyncStrategy := p_SyncStrategy_8e590956, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_8e590956, p_StableOrderingKey := p_StableOrderingKey_8e590956, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_99ccfc0c UUID;
  p_IntegrationID_99ccfc0c UUID;
  p_Name_99ccfc0c VARCHAR(255);
  p_DisplayName_99ccfc0c VARCHAR(255);
  p_Description_99ccfc0c TEXT;
  p_Category_99ccfc0c VARCHAR(100);
  p_APIPath_99ccfc0c VARCHAR(500);
  p_ResponseDataKey_99ccfc0c VARCHAR(255);
  p_DefaultPageSize_99ccfc0c INTEGER;
  p_SupportsPagination_99ccfc0c BOOLEAN;
  p_PaginationType_99ccfc0c VARCHAR(20);
  p_SupportsIncrementalSync_99ccfc0c BOOLEAN;
  p_SupportsWrite_99ccfc0c BOOLEAN;
  p_DefaultQueryParams_99ccfc0c TEXT;
  p_Configuration_99ccfc0c TEXT;
  p_Sequence_99ccfc0c INTEGER;
  p_Status_99ccfc0c VARCHAR(25);
  p_WriteAPIPath_99ccfc0c VARCHAR(500);
  p_WriteMethod_99ccfc0c VARCHAR(10);
  p_DeleteMethod_99ccfc0c VARCHAR(10);
  p_IsCustom_99ccfc0c BOOLEAN;
  p_CreateAPIPath_99ccfc0c TEXT;
  p_CreateMethod_99ccfc0c VARCHAR(20);
  p_CreateBodyShape_99ccfc0c VARCHAR(50);
  p_CreateBodyKey_99ccfc0c VARCHAR(100);
  p_CreateIDLocation_99ccfc0c VARCHAR(20);
  p_UpdateAPIPath_99ccfc0c TEXT;
  p_UpdateMethod_99ccfc0c VARCHAR(20);
  p_UpdateBodyShape_99ccfc0c VARCHAR(50);
  p_UpdateBodyKey_99ccfc0c VARCHAR(100);
  p_UpdateIDLocation_99ccfc0c VARCHAR(20);
  p_DeleteAPIPath_99ccfc0c TEXT;
  p_DeleteIDLocation_99ccfc0c VARCHAR(20);
  p_IncrementalWatermarkField_99ccfc0c VARCHAR(255);
  p_MetadataSource_99ccfc0c VARCHAR(20);
  p_SupportsCreate_99ccfc0c BOOLEAN;
  p_SupportsUpdate_99ccfc0c BOOLEAN;
  p_SupportsDelete_99ccfc0c BOOLEAN;
  p_SyncStrategy_99ccfc0c VARCHAR(50);
  p_ContentHashApplicable_99ccfc0c BOOLEAN;
  p_StableOrderingKey_99ccfc0c VARCHAR(255);
BEGIN
  p_ID_99ccfc0c := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_IntegrationID_99ccfc0c := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_99ccfc0c := 'Account';
  p_DisplayName_99ccfc0c := 'Account';
  p_Description_99ccfc0c := 'Chart of accounts hierarchy (GL, custom, cube, modeled, metric, and assumption accounts).';
  p_Category_99ccfc0c := 'Planning Structure';
  p_APIPath_99ccfc0c := '/api/v40#exportAccounts';
  p_DefaultPageSize_99ccfc0c := 100;
  p_SupportsPagination_99ccfc0c := FALSE;
  p_PaginationType_99ccfc0c := 'None';
  p_SupportsIncrementalSync_99ccfc0c := FALSE;
  p_SupportsWrite_99ccfc0c := FALSE;
  p_Sequence_99ccfc0c := 3;
  p_Status_99ccfc0c := 'Active';
  p_WriteMethod_99ccfc0c := 'POST';
  p_DeleteMethod_99ccfc0c := 'DELETE';
  p_IsCustom_99ccfc0c := FALSE;
  p_MetadataSource_99ccfc0c := 'Declared';
  p_SupportsCreate_99ccfc0c := FALSE;
  p_SupportsUpdate_99ccfc0c := FALSE;
  p_SupportsDelete_99ccfc0c := FALSE;
  p_ContentHashApplicable_99ccfc0c := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_99ccfc0c,
    'IntegrationID', p_IntegrationID_99ccfc0c,
    'Name', p_Name_99ccfc0c,
    'DisplayName', p_DisplayName_99ccfc0c,
    'Description', p_Description_99ccfc0c,
    'Category', p_Category_99ccfc0c,
    'APIPath', p_APIPath_99ccfc0c,
    'ResponseDataKey', p_ResponseDataKey_99ccfc0c,
    'DefaultPageSize', p_DefaultPageSize_99ccfc0c,
    'SupportsPagination', p_SupportsPagination_99ccfc0c,
    'PaginationType', p_PaginationType_99ccfc0c,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_99ccfc0c,
    'SupportsWrite', p_SupportsWrite_99ccfc0c,
    'DefaultQueryParams', p_DefaultQueryParams_99ccfc0c,
    'Configuration', p_Configuration_99ccfc0c,
    'Sequence', p_Sequence_99ccfc0c,
    'Status', p_Status_99ccfc0c,
    'WriteAPIPath', p_WriteAPIPath_99ccfc0c,
    'WriteMethod', p_WriteMethod_99ccfc0c,
    'DeleteMethod', p_DeleteMethod_99ccfc0c,
    'IsCustom', p_IsCustom_99ccfc0c,
    'CreateAPIPath', p_CreateAPIPath_99ccfc0c,
    'CreateMethod', p_CreateMethod_99ccfc0c,
    'CreateBodyShape', p_CreateBodyShape_99ccfc0c,
    'CreateBodyKey', p_CreateBodyKey_99ccfc0c,
    'CreateIDLocation', p_CreateIDLocation_99ccfc0c,
    'UpdateAPIPath', p_UpdateAPIPath_99ccfc0c,
    'UpdateMethod', p_UpdateMethod_99ccfc0c,
    'UpdateBodyShape', p_UpdateBodyShape_99ccfc0c,
    'UpdateBodyKey', p_UpdateBodyKey_99ccfc0c,
    'UpdateIDLocation', p_UpdateIDLocation_99ccfc0c,
    'DeleteAPIPath', p_DeleteAPIPath_99ccfc0c,
    'DeleteIDLocation', p_DeleteIDLocation_99ccfc0c,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_99ccfc0c,
    'MetadataSource', p_MetadataSource_99ccfc0c,
    'SupportsCreate', p_SupportsCreate_99ccfc0c,
    'SupportsUpdate', p_SupportsUpdate_99ccfc0c,
    'SupportsDelete', p_SupportsDelete_99ccfc0c,
    'SyncStrategy', p_SyncStrategy_99ccfc0c,
    'ContentHashApplicable', p_ContentHashApplicable_99ccfc0c,
    'StableOrderingKey', p_StableOrderingKey_99ccfc0c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_99ccfc0c, p_IntegrationID := p_IntegrationID_99ccfc0c, p_Name := p_Name_99ccfc0c, p_DisplayName := p_DisplayName_99ccfc0c, p_Description := p_Description_99ccfc0c, p_Category := p_Category_99ccfc0c, p_APIPath := p_APIPath_99ccfc0c, p_ResponseDataKey := p_ResponseDataKey_99ccfc0c, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_99ccfc0c, p_SupportsPagination := p_SupportsPagination_99ccfc0c, p_PaginationType := p_PaginationType_99ccfc0c, p_SupportsIncrementalSync := p_SupportsIncrementalSync_99ccfc0c, p_SupportsWrite := p_SupportsWrite_99ccfc0c, p_DefaultQueryParams := p_DefaultQueryParams_99ccfc0c, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_99ccfc0c, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_99ccfc0c, p_Status := p_Status_99ccfc0c, p_WriteAPIPath := p_WriteAPIPath_99ccfc0c, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_99ccfc0c, p_DeleteMethod := p_DeleteMethod_99ccfc0c, p_IsCustom := p_IsCustom_99ccfc0c, p_CreateAPIPath := p_CreateAPIPath_99ccfc0c, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_99ccfc0c, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_99ccfc0c, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_99ccfc0c, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_99ccfc0c, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_99ccfc0c, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_99ccfc0c, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_99ccfc0c, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_99ccfc0c, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_99ccfc0c, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_99ccfc0c, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_99ccfc0c, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_99ccfc0c, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_99ccfc0c, p_SupportsCreate := p_SupportsCreate_99ccfc0c, p_SupportsUpdate := p_SupportsUpdate_99ccfc0c, p_SupportsDelete := p_SupportsDelete_99ccfc0c, p_SyncStrategy := p_SyncStrategy_99ccfc0c, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_99ccfc0c, p_StableOrderingKey := p_StableOrderingKey_99ccfc0c, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_f03893ce UUID;
  p_IntegrationID_f03893ce UUID;
  p_Name_f03893ce VARCHAR(255);
  p_DisplayName_f03893ce VARCHAR(255);
  p_Description_f03893ce TEXT;
  p_Category_f03893ce VARCHAR(100);
  p_APIPath_f03893ce VARCHAR(500);
  p_ResponseDataKey_f03893ce VARCHAR(255);
  p_DefaultPageSize_f03893ce INTEGER;
  p_SupportsPagination_f03893ce BOOLEAN;
  p_PaginationType_f03893ce VARCHAR(20);
  p_SupportsIncrementalSync_f03893ce BOOLEAN;
  p_SupportsWrite_f03893ce BOOLEAN;
  p_DefaultQueryParams_f03893ce TEXT;
  p_Configuration_f03893ce TEXT;
  p_Sequence_f03893ce INTEGER;
  p_Status_f03893ce VARCHAR(25);
  p_WriteAPIPath_f03893ce VARCHAR(500);
  p_WriteMethod_f03893ce VARCHAR(10);
  p_DeleteMethod_f03893ce VARCHAR(10);
  p_IsCustom_f03893ce BOOLEAN;
  p_CreateAPIPath_f03893ce TEXT;
  p_CreateMethod_f03893ce VARCHAR(20);
  p_CreateBodyShape_f03893ce VARCHAR(50);
  p_CreateBodyKey_f03893ce VARCHAR(100);
  p_CreateIDLocation_f03893ce VARCHAR(20);
  p_UpdateAPIPath_f03893ce TEXT;
  p_UpdateMethod_f03893ce VARCHAR(20);
  p_UpdateBodyShape_f03893ce VARCHAR(50);
  p_UpdateBodyKey_f03893ce VARCHAR(100);
  p_UpdateIDLocation_f03893ce VARCHAR(20);
  p_DeleteAPIPath_f03893ce TEXT;
  p_DeleteIDLocation_f03893ce VARCHAR(20);
  p_IncrementalWatermarkField_f03893ce VARCHAR(255);
  p_MetadataSource_f03893ce VARCHAR(20);
  p_SupportsCreate_f03893ce BOOLEAN;
  p_SupportsUpdate_f03893ce BOOLEAN;
  p_SupportsDelete_f03893ce BOOLEAN;
  p_SyncStrategy_f03893ce VARCHAR(50);
  p_ContentHashApplicable_f03893ce BOOLEAN;
  p_StableOrderingKey_f03893ce VARCHAR(255);
BEGIN
  p_ID_f03893ce := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_IntegrationID_f03893ce := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_f03893ce := 'Level';
  p_DisplayName_f03893ce := 'Level';
  p_Description_f03893ce := 'Organizational hierarchy nodes (companies, business units, departments, cost centers).';
  p_Category_f03893ce := 'Planning Structure';
  p_APIPath_f03893ce := '/api/v40#exportLevels';
  p_DefaultPageSize_f03893ce := 100;
  p_SupportsPagination_f03893ce := FALSE;
  p_PaginationType_f03893ce := 'None';
  p_SupportsIncrementalSync_f03893ce := FALSE;
  p_SupportsWrite_f03893ce := FALSE;
  p_Sequence_f03893ce := 4;
  p_Status_f03893ce := 'Active';
  p_WriteMethod_f03893ce := 'POST';
  p_DeleteMethod_f03893ce := 'DELETE';
  p_IsCustom_f03893ce := FALSE;
  p_MetadataSource_f03893ce := 'Declared';
  p_SupportsCreate_f03893ce := FALSE;
  p_SupportsUpdate_f03893ce := FALSE;
  p_SupportsDelete_f03893ce := FALSE;
  p_ContentHashApplicable_f03893ce := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_f03893ce,
    'IntegrationID', p_IntegrationID_f03893ce,
    'Name', p_Name_f03893ce,
    'DisplayName', p_DisplayName_f03893ce,
    'Description', p_Description_f03893ce,
    'Category', p_Category_f03893ce,
    'APIPath', p_APIPath_f03893ce,
    'ResponseDataKey', p_ResponseDataKey_f03893ce,
    'DefaultPageSize', p_DefaultPageSize_f03893ce,
    'SupportsPagination', p_SupportsPagination_f03893ce,
    'PaginationType', p_PaginationType_f03893ce,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_f03893ce,
    'SupportsWrite', p_SupportsWrite_f03893ce,
    'DefaultQueryParams', p_DefaultQueryParams_f03893ce,
    'Configuration', p_Configuration_f03893ce,
    'Sequence', p_Sequence_f03893ce,
    'Status', p_Status_f03893ce,
    'WriteAPIPath', p_WriteAPIPath_f03893ce,
    'WriteMethod', p_WriteMethod_f03893ce,
    'DeleteMethod', p_DeleteMethod_f03893ce,
    'IsCustom', p_IsCustom_f03893ce,
    'CreateAPIPath', p_CreateAPIPath_f03893ce,
    'CreateMethod', p_CreateMethod_f03893ce,
    'CreateBodyShape', p_CreateBodyShape_f03893ce,
    'CreateBodyKey', p_CreateBodyKey_f03893ce,
    'CreateIDLocation', p_CreateIDLocation_f03893ce,
    'UpdateAPIPath', p_UpdateAPIPath_f03893ce,
    'UpdateMethod', p_UpdateMethod_f03893ce,
    'UpdateBodyShape', p_UpdateBodyShape_f03893ce,
    'UpdateBodyKey', p_UpdateBodyKey_f03893ce,
    'UpdateIDLocation', p_UpdateIDLocation_f03893ce,
    'DeleteAPIPath', p_DeleteAPIPath_f03893ce,
    'DeleteIDLocation', p_DeleteIDLocation_f03893ce,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_f03893ce,
    'MetadataSource', p_MetadataSource_f03893ce,
    'SupportsCreate', p_SupportsCreate_f03893ce,
    'SupportsUpdate', p_SupportsUpdate_f03893ce,
    'SupportsDelete', p_SupportsDelete_f03893ce,
    'SyncStrategy', p_SyncStrategy_f03893ce,
    'ContentHashApplicable', p_ContentHashApplicable_f03893ce,
    'StableOrderingKey', p_StableOrderingKey_f03893ce
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_f03893ce, p_IntegrationID := p_IntegrationID_f03893ce, p_Name := p_Name_f03893ce, p_DisplayName := p_DisplayName_f03893ce, p_Description := p_Description_f03893ce, p_Category := p_Category_f03893ce, p_APIPath := p_APIPath_f03893ce, p_ResponseDataKey := p_ResponseDataKey_f03893ce, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_f03893ce, p_SupportsPagination := p_SupportsPagination_f03893ce, p_PaginationType := p_PaginationType_f03893ce, p_SupportsIncrementalSync := p_SupportsIncrementalSync_f03893ce, p_SupportsWrite := p_SupportsWrite_f03893ce, p_DefaultQueryParams := p_DefaultQueryParams_f03893ce, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_f03893ce, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_f03893ce, p_Status := p_Status_f03893ce, p_WriteAPIPath := p_WriteAPIPath_f03893ce, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_f03893ce, p_DeleteMethod := p_DeleteMethod_f03893ce, p_IsCustom := p_IsCustom_f03893ce, p_CreateAPIPath := p_CreateAPIPath_f03893ce, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_f03893ce, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_f03893ce, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_f03893ce, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_f03893ce, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_f03893ce, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_f03893ce, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_f03893ce, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_f03893ce, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_f03893ce, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_f03893ce, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_f03893ce, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_f03893ce, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_f03893ce, p_SupportsCreate := p_SupportsCreate_f03893ce, p_SupportsUpdate := p_SupportsUpdate_f03893ce, p_SupportsDelete := p_SupportsDelete_f03893ce, p_SyncStrategy := p_SyncStrategy_f03893ce, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_f03893ce, p_StableOrderingKey := p_StableOrderingKey_f03893ce, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_1929fe7d UUID;
  p_IntegrationID_1929fe7d UUID;
  p_Name_1929fe7d VARCHAR(255);
  p_DisplayName_1929fe7d VARCHAR(255);
  p_Description_1929fe7d TEXT;
  p_Category_1929fe7d VARCHAR(100);
  p_APIPath_1929fe7d VARCHAR(500);
  p_ResponseDataKey_1929fe7d VARCHAR(255);
  p_DefaultPageSize_1929fe7d INTEGER;
  p_SupportsPagination_1929fe7d BOOLEAN;
  p_PaginationType_1929fe7d VARCHAR(20);
  p_SupportsIncrementalSync_1929fe7d BOOLEAN;
  p_SupportsWrite_1929fe7d BOOLEAN;
  p_DefaultQueryParams_1929fe7d TEXT;
  p_Configuration_1929fe7d TEXT;
  p_Sequence_1929fe7d INTEGER;
  p_Status_1929fe7d VARCHAR(25);
  p_WriteAPIPath_1929fe7d VARCHAR(500);
  p_WriteMethod_1929fe7d VARCHAR(10);
  p_DeleteMethod_1929fe7d VARCHAR(10);
  p_IsCustom_1929fe7d BOOLEAN;
  p_CreateAPIPath_1929fe7d TEXT;
  p_CreateMethod_1929fe7d VARCHAR(20);
  p_CreateBodyShape_1929fe7d VARCHAR(50);
  p_CreateBodyKey_1929fe7d VARCHAR(100);
  p_CreateIDLocation_1929fe7d VARCHAR(20);
  p_UpdateAPIPath_1929fe7d TEXT;
  p_UpdateMethod_1929fe7d VARCHAR(20);
  p_UpdateBodyShape_1929fe7d VARCHAR(50);
  p_UpdateBodyKey_1929fe7d VARCHAR(100);
  p_UpdateIDLocation_1929fe7d VARCHAR(20);
  p_DeleteAPIPath_1929fe7d TEXT;
  p_DeleteIDLocation_1929fe7d VARCHAR(20);
  p_IncrementalWatermarkField_1929fe7d VARCHAR(255);
  p_MetadataSource_1929fe7d VARCHAR(20);
  p_SupportsCreate_1929fe7d BOOLEAN;
  p_SupportsUpdate_1929fe7d BOOLEAN;
  p_SupportsDelete_1929fe7d BOOLEAN;
  p_SyncStrategy_1929fe7d VARCHAR(50);
  p_ContentHashApplicable_1929fe7d BOOLEAN;
  p_StableOrderingKey_1929fe7d VARCHAR(255);
BEGIN
  p_ID_1929fe7d := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_IntegrationID_1929fe7d := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_1929fe7d := 'LevelAttribute';
  p_DisplayName_1929fe7d := 'Level Attribute';
  p_Description_1929fe7d := 'Attribute value assignments attached to organizational levels from exportLevels.';
  p_Category_1929fe7d := 'Planning Structure';
  p_APIPath_1929fe7d := '/api/v40#exportLevels/LevelAttribute';
  p_DefaultPageSize_1929fe7d := 100;
  p_SupportsPagination_1929fe7d := FALSE;
  p_PaginationType_1929fe7d := 'None';
  p_SupportsIncrementalSync_1929fe7d := FALSE;
  p_SupportsWrite_1929fe7d := FALSE;
  p_Sequence_1929fe7d := 5;
  p_Status_1929fe7d := 'Active';
  p_WriteMethod_1929fe7d := 'POST';
  p_DeleteMethod_1929fe7d := 'DELETE';
  p_IsCustom_1929fe7d := FALSE;
  p_MetadataSource_1929fe7d := 'Declared';
  p_SupportsCreate_1929fe7d := FALSE;
  p_SupportsUpdate_1929fe7d := FALSE;
  p_SupportsDelete_1929fe7d := FALSE;
  p_ContentHashApplicable_1929fe7d := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_1929fe7d,
    'IntegrationID', p_IntegrationID_1929fe7d,
    'Name', p_Name_1929fe7d,
    'DisplayName', p_DisplayName_1929fe7d,
    'Description', p_Description_1929fe7d,
    'Category', p_Category_1929fe7d,
    'APIPath', p_APIPath_1929fe7d,
    'ResponseDataKey', p_ResponseDataKey_1929fe7d,
    'DefaultPageSize', p_DefaultPageSize_1929fe7d,
    'SupportsPagination', p_SupportsPagination_1929fe7d,
    'PaginationType', p_PaginationType_1929fe7d,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_1929fe7d,
    'SupportsWrite', p_SupportsWrite_1929fe7d,
    'DefaultQueryParams', p_DefaultQueryParams_1929fe7d,
    'Configuration', p_Configuration_1929fe7d,
    'Sequence', p_Sequence_1929fe7d,
    'Status', p_Status_1929fe7d,
    'WriteAPIPath', p_WriteAPIPath_1929fe7d,
    'WriteMethod', p_WriteMethod_1929fe7d,
    'DeleteMethod', p_DeleteMethod_1929fe7d,
    'IsCustom', p_IsCustom_1929fe7d,
    'CreateAPIPath', p_CreateAPIPath_1929fe7d,
    'CreateMethod', p_CreateMethod_1929fe7d,
    'CreateBodyShape', p_CreateBodyShape_1929fe7d,
    'CreateBodyKey', p_CreateBodyKey_1929fe7d,
    'CreateIDLocation', p_CreateIDLocation_1929fe7d,
    'UpdateAPIPath', p_UpdateAPIPath_1929fe7d,
    'UpdateMethod', p_UpdateMethod_1929fe7d,
    'UpdateBodyShape', p_UpdateBodyShape_1929fe7d,
    'UpdateBodyKey', p_UpdateBodyKey_1929fe7d,
    'UpdateIDLocation', p_UpdateIDLocation_1929fe7d,
    'DeleteAPIPath', p_DeleteAPIPath_1929fe7d,
    'DeleteIDLocation', p_DeleteIDLocation_1929fe7d,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_1929fe7d,
    'MetadataSource', p_MetadataSource_1929fe7d,
    'SupportsCreate', p_SupportsCreate_1929fe7d,
    'SupportsUpdate', p_SupportsUpdate_1929fe7d,
    'SupportsDelete', p_SupportsDelete_1929fe7d,
    'SyncStrategy', p_SyncStrategy_1929fe7d,
    'ContentHashApplicable', p_ContentHashApplicable_1929fe7d,
    'StableOrderingKey', p_StableOrderingKey_1929fe7d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_1929fe7d, p_IntegrationID := p_IntegrationID_1929fe7d, p_Name := p_Name_1929fe7d, p_DisplayName := p_DisplayName_1929fe7d, p_Description := p_Description_1929fe7d, p_Category := p_Category_1929fe7d, p_APIPath := p_APIPath_1929fe7d, p_ResponseDataKey := p_ResponseDataKey_1929fe7d, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_1929fe7d, p_SupportsPagination := p_SupportsPagination_1929fe7d, p_PaginationType := p_PaginationType_1929fe7d, p_SupportsIncrementalSync := p_SupportsIncrementalSync_1929fe7d, p_SupportsWrite := p_SupportsWrite_1929fe7d, p_DefaultQueryParams := p_DefaultQueryParams_1929fe7d, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_1929fe7d, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_1929fe7d, p_Status := p_Status_1929fe7d, p_WriteAPIPath := p_WriteAPIPath_1929fe7d, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_1929fe7d, p_DeleteMethod := p_DeleteMethod_1929fe7d, p_IsCustom := p_IsCustom_1929fe7d, p_CreateAPIPath := p_CreateAPIPath_1929fe7d, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_1929fe7d, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_1929fe7d, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_1929fe7d, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_1929fe7d, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_1929fe7d, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_1929fe7d, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_1929fe7d, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_1929fe7d, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_1929fe7d, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_1929fe7d, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_1929fe7d, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_1929fe7d, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_1929fe7d, p_SupportsCreate := p_SupportsCreate_1929fe7d, p_SupportsUpdate := p_SupportsUpdate_1929fe7d, p_SupportsDelete := p_SupportsDelete_1929fe7d, p_SyncStrategy := p_SyncStrategy_1929fe7d, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_1929fe7d, p_StableOrderingKey := p_StableOrderingKey_1929fe7d, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_bc159ce7 UUID;
  p_IntegrationID_bc159ce7 UUID;
  p_Name_bc159ce7 VARCHAR(255);
  p_DisplayName_bc159ce7 VARCHAR(255);
  p_Description_bc159ce7 TEXT;
  p_Category_bc159ce7 VARCHAR(100);
  p_APIPath_bc159ce7 VARCHAR(500);
  p_ResponseDataKey_bc159ce7 VARCHAR(255);
  p_DefaultPageSize_bc159ce7 INTEGER;
  p_SupportsPagination_bc159ce7 BOOLEAN;
  p_PaginationType_bc159ce7 VARCHAR(20);
  p_SupportsIncrementalSync_bc159ce7 BOOLEAN;
  p_SupportsWrite_bc159ce7 BOOLEAN;
  p_DefaultQueryParams_bc159ce7 TEXT;
  p_Configuration_bc159ce7 TEXT;
  p_Sequence_bc159ce7 INTEGER;
  p_Status_bc159ce7 VARCHAR(25);
  p_WriteAPIPath_bc159ce7 VARCHAR(500);
  p_WriteMethod_bc159ce7 VARCHAR(10);
  p_DeleteMethod_bc159ce7 VARCHAR(10);
  p_IsCustom_bc159ce7 BOOLEAN;
  p_CreateAPIPath_bc159ce7 TEXT;
  p_CreateMethod_bc159ce7 VARCHAR(20);
  p_CreateBodyShape_bc159ce7 VARCHAR(50);
  p_CreateBodyKey_bc159ce7 VARCHAR(100);
  p_CreateIDLocation_bc159ce7 VARCHAR(20);
  p_UpdateAPIPath_bc159ce7 TEXT;
  p_UpdateMethod_bc159ce7 VARCHAR(20);
  p_UpdateBodyShape_bc159ce7 VARCHAR(50);
  p_UpdateBodyKey_bc159ce7 VARCHAR(100);
  p_UpdateIDLocation_bc159ce7 VARCHAR(20);
  p_DeleteAPIPath_bc159ce7 TEXT;
  p_DeleteIDLocation_bc159ce7 VARCHAR(20);
  p_IncrementalWatermarkField_bc159ce7 VARCHAR(255);
  p_MetadataSource_bc159ce7 VARCHAR(20);
  p_SupportsCreate_bc159ce7 BOOLEAN;
  p_SupportsUpdate_bc159ce7 BOOLEAN;
  p_SupportsDelete_bc159ce7 BOOLEAN;
  p_SyncStrategy_bc159ce7 VARCHAR(50);
  p_ContentHashApplicable_bc159ce7 BOOLEAN;
  p_StableOrderingKey_bc159ce7 VARCHAR(255);
BEGIN
  p_ID_bc159ce7 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_IntegrationID_bc159ce7 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_bc159ce7 := 'Dimension';
  p_DisplayName_bc159ce7 := 'Dimension';
  p_Description_bc159ce7 := 'Custom analytical dimensions (such as Product, Customer, Project, or Region).';
  p_Category_bc159ce7 := 'Planning Structure';
  p_APIPath_bc159ce7 := '/api/v40#exportDimensions';
  p_DefaultPageSize_bc159ce7 := 100;
  p_SupportsPagination_bc159ce7 := FALSE;
  p_PaginationType_bc159ce7 := 'None';
  p_SupportsIncrementalSync_bc159ce7 := FALSE;
  p_SupportsWrite_bc159ce7 := FALSE;
  p_Sequence_bc159ce7 := 6;
  p_Status_bc159ce7 := 'Active';
  p_WriteMethod_bc159ce7 := 'POST';
  p_DeleteMethod_bc159ce7 := 'DELETE';
  p_IsCustom_bc159ce7 := FALSE;
  p_MetadataSource_bc159ce7 := 'Declared';
  p_SupportsCreate_bc159ce7 := FALSE;
  p_SupportsUpdate_bc159ce7 := FALSE;
  p_SupportsDelete_bc159ce7 := FALSE;
  p_ContentHashApplicable_bc159ce7 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_bc159ce7,
    'IntegrationID', p_IntegrationID_bc159ce7,
    'Name', p_Name_bc159ce7,
    'DisplayName', p_DisplayName_bc159ce7,
    'Description', p_Description_bc159ce7,
    'Category', p_Category_bc159ce7,
    'APIPath', p_APIPath_bc159ce7,
    'ResponseDataKey', p_ResponseDataKey_bc159ce7,
    'DefaultPageSize', p_DefaultPageSize_bc159ce7,
    'SupportsPagination', p_SupportsPagination_bc159ce7,
    'PaginationType', p_PaginationType_bc159ce7,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_bc159ce7,
    'SupportsWrite', p_SupportsWrite_bc159ce7,
    'DefaultQueryParams', p_DefaultQueryParams_bc159ce7,
    'Configuration', p_Configuration_bc159ce7,
    'Sequence', p_Sequence_bc159ce7,
    'Status', p_Status_bc159ce7,
    'WriteAPIPath', p_WriteAPIPath_bc159ce7,
    'WriteMethod', p_WriteMethod_bc159ce7,
    'DeleteMethod', p_DeleteMethod_bc159ce7,
    'IsCustom', p_IsCustom_bc159ce7,
    'CreateAPIPath', p_CreateAPIPath_bc159ce7,
    'CreateMethod', p_CreateMethod_bc159ce7,
    'CreateBodyShape', p_CreateBodyShape_bc159ce7,
    'CreateBodyKey', p_CreateBodyKey_bc159ce7,
    'CreateIDLocation', p_CreateIDLocation_bc159ce7,
    'UpdateAPIPath', p_UpdateAPIPath_bc159ce7,
    'UpdateMethod', p_UpdateMethod_bc159ce7,
    'UpdateBodyShape', p_UpdateBodyShape_bc159ce7,
    'UpdateBodyKey', p_UpdateBodyKey_bc159ce7,
    'UpdateIDLocation', p_UpdateIDLocation_bc159ce7,
    'DeleteAPIPath', p_DeleteAPIPath_bc159ce7,
    'DeleteIDLocation', p_DeleteIDLocation_bc159ce7,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_bc159ce7,
    'MetadataSource', p_MetadataSource_bc159ce7,
    'SupportsCreate', p_SupportsCreate_bc159ce7,
    'SupportsUpdate', p_SupportsUpdate_bc159ce7,
    'SupportsDelete', p_SupportsDelete_bc159ce7,
    'SyncStrategy', p_SyncStrategy_bc159ce7,
    'ContentHashApplicable', p_ContentHashApplicable_bc159ce7,
    'StableOrderingKey', p_StableOrderingKey_bc159ce7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_bc159ce7, p_IntegrationID := p_IntegrationID_bc159ce7, p_Name := p_Name_bc159ce7, p_DisplayName := p_DisplayName_bc159ce7, p_Description := p_Description_bc159ce7, p_Category := p_Category_bc159ce7, p_APIPath := p_APIPath_bc159ce7, p_ResponseDataKey := p_ResponseDataKey_bc159ce7, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_bc159ce7, p_SupportsPagination := p_SupportsPagination_bc159ce7, p_PaginationType := p_PaginationType_bc159ce7, p_SupportsIncrementalSync := p_SupportsIncrementalSync_bc159ce7, p_SupportsWrite := p_SupportsWrite_bc159ce7, p_DefaultQueryParams := p_DefaultQueryParams_bc159ce7, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_bc159ce7, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_bc159ce7, p_Status := p_Status_bc159ce7, p_WriteAPIPath := p_WriteAPIPath_bc159ce7, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_bc159ce7, p_DeleteMethod := p_DeleteMethod_bc159ce7, p_IsCustom := p_IsCustom_bc159ce7, p_CreateAPIPath := p_CreateAPIPath_bc159ce7, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_bc159ce7, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_bc159ce7, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_bc159ce7, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_bc159ce7, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_bc159ce7, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_bc159ce7, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_bc159ce7, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_bc159ce7, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_bc159ce7, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_bc159ce7, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_bc159ce7, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_bc159ce7, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_bc159ce7, p_SupportsCreate := p_SupportsCreate_bc159ce7, p_SupportsUpdate := p_SupportsUpdate_bc159ce7, p_SupportsDelete := p_SupportsDelete_bc159ce7, p_SyncStrategy := p_SyncStrategy_bc159ce7, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_bc159ce7, p_StableOrderingKey := p_StableOrderingKey_bc159ce7, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_1285b14c UUID;
  p_IntegrationID_1285b14c UUID;
  p_Name_1285b14c VARCHAR(255);
  p_DisplayName_1285b14c VARCHAR(255);
  p_Description_1285b14c TEXT;
  p_Category_1285b14c VARCHAR(100);
  p_APIPath_1285b14c VARCHAR(500);
  p_ResponseDataKey_1285b14c VARCHAR(255);
  p_DefaultPageSize_1285b14c INTEGER;
  p_SupportsPagination_1285b14c BOOLEAN;
  p_PaginationType_1285b14c VARCHAR(20);
  p_SupportsIncrementalSync_1285b14c BOOLEAN;
  p_SupportsWrite_1285b14c BOOLEAN;
  p_DefaultQueryParams_1285b14c TEXT;
  p_Configuration_1285b14c TEXT;
  p_Sequence_1285b14c INTEGER;
  p_Status_1285b14c VARCHAR(25);
  p_WriteAPIPath_1285b14c VARCHAR(500);
  p_WriteMethod_1285b14c VARCHAR(10);
  p_DeleteMethod_1285b14c VARCHAR(10);
  p_IsCustom_1285b14c BOOLEAN;
  p_CreateAPIPath_1285b14c TEXT;
  p_CreateMethod_1285b14c VARCHAR(20);
  p_CreateBodyShape_1285b14c VARCHAR(50);
  p_CreateBodyKey_1285b14c VARCHAR(100);
  p_CreateIDLocation_1285b14c VARCHAR(20);
  p_UpdateAPIPath_1285b14c TEXT;
  p_UpdateMethod_1285b14c VARCHAR(20);
  p_UpdateBodyShape_1285b14c VARCHAR(50);
  p_UpdateBodyKey_1285b14c VARCHAR(100);
  p_UpdateIDLocation_1285b14c VARCHAR(20);
  p_DeleteAPIPath_1285b14c TEXT;
  p_DeleteIDLocation_1285b14c VARCHAR(20);
  p_IncrementalWatermarkField_1285b14c VARCHAR(255);
  p_MetadataSource_1285b14c VARCHAR(20);
  p_SupportsCreate_1285b14c BOOLEAN;
  p_SupportsUpdate_1285b14c BOOLEAN;
  p_SupportsDelete_1285b14c BOOLEAN;
  p_SyncStrategy_1285b14c VARCHAR(50);
  p_ContentHashApplicable_1285b14c BOOLEAN;
  p_StableOrderingKey_1285b14c VARCHAR(255);
BEGIN
  p_ID_1285b14c := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_IntegrationID_1285b14c := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_1285b14c := 'DimensionValue';
  p_DisplayName_1285b14c := 'Dimension Value';
  p_Description_1285b14c := 'Hierarchical member values belonging to each custom dimension.';
  p_Category_1285b14c := 'Planning Structure';
  p_APIPath_1285b14c := '/api/v40#exportDimensions/DimensionValue';
  p_DefaultPageSize_1285b14c := 100;
  p_SupportsPagination_1285b14c := FALSE;
  p_PaginationType_1285b14c := 'None';
  p_SupportsIncrementalSync_1285b14c := FALSE;
  p_SupportsWrite_1285b14c := FALSE;
  p_Sequence_1285b14c := 7;
  p_Status_1285b14c := 'Active';
  p_WriteMethod_1285b14c := 'POST';
  p_DeleteMethod_1285b14c := 'DELETE';
  p_IsCustom_1285b14c := FALSE;
  p_MetadataSource_1285b14c := 'Declared';
  p_SupportsCreate_1285b14c := FALSE;
  p_SupportsUpdate_1285b14c := FALSE;
  p_SupportsDelete_1285b14c := FALSE;
  p_ContentHashApplicable_1285b14c := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_1285b14c,
    'IntegrationID', p_IntegrationID_1285b14c,
    'Name', p_Name_1285b14c,
    'DisplayName', p_DisplayName_1285b14c,
    'Description', p_Description_1285b14c,
    'Category', p_Category_1285b14c,
    'APIPath', p_APIPath_1285b14c,
    'ResponseDataKey', p_ResponseDataKey_1285b14c,
    'DefaultPageSize', p_DefaultPageSize_1285b14c,
    'SupportsPagination', p_SupportsPagination_1285b14c,
    'PaginationType', p_PaginationType_1285b14c,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_1285b14c,
    'SupportsWrite', p_SupportsWrite_1285b14c,
    'DefaultQueryParams', p_DefaultQueryParams_1285b14c,
    'Configuration', p_Configuration_1285b14c,
    'Sequence', p_Sequence_1285b14c,
    'Status', p_Status_1285b14c,
    'WriteAPIPath', p_WriteAPIPath_1285b14c,
    'WriteMethod', p_WriteMethod_1285b14c,
    'DeleteMethod', p_DeleteMethod_1285b14c,
    'IsCustom', p_IsCustom_1285b14c,
    'CreateAPIPath', p_CreateAPIPath_1285b14c,
    'CreateMethod', p_CreateMethod_1285b14c,
    'CreateBodyShape', p_CreateBodyShape_1285b14c,
    'CreateBodyKey', p_CreateBodyKey_1285b14c,
    'CreateIDLocation', p_CreateIDLocation_1285b14c,
    'UpdateAPIPath', p_UpdateAPIPath_1285b14c,
    'UpdateMethod', p_UpdateMethod_1285b14c,
    'UpdateBodyShape', p_UpdateBodyShape_1285b14c,
    'UpdateBodyKey', p_UpdateBodyKey_1285b14c,
    'UpdateIDLocation', p_UpdateIDLocation_1285b14c,
    'DeleteAPIPath', p_DeleteAPIPath_1285b14c,
    'DeleteIDLocation', p_DeleteIDLocation_1285b14c,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_1285b14c,
    'MetadataSource', p_MetadataSource_1285b14c,
    'SupportsCreate', p_SupportsCreate_1285b14c,
    'SupportsUpdate', p_SupportsUpdate_1285b14c,
    'SupportsDelete', p_SupportsDelete_1285b14c,
    'SyncStrategy', p_SyncStrategy_1285b14c,
    'ContentHashApplicable', p_ContentHashApplicable_1285b14c,
    'StableOrderingKey', p_StableOrderingKey_1285b14c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_1285b14c, p_IntegrationID := p_IntegrationID_1285b14c, p_Name := p_Name_1285b14c, p_DisplayName := p_DisplayName_1285b14c, p_Description := p_Description_1285b14c, p_Category := p_Category_1285b14c, p_APIPath := p_APIPath_1285b14c, p_ResponseDataKey := p_ResponseDataKey_1285b14c, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_1285b14c, p_SupportsPagination := p_SupportsPagination_1285b14c, p_PaginationType := p_PaginationType_1285b14c, p_SupportsIncrementalSync := p_SupportsIncrementalSync_1285b14c, p_SupportsWrite := p_SupportsWrite_1285b14c, p_DefaultQueryParams := p_DefaultQueryParams_1285b14c, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_1285b14c, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_1285b14c, p_Status := p_Status_1285b14c, p_WriteAPIPath := p_WriteAPIPath_1285b14c, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_1285b14c, p_DeleteMethod := p_DeleteMethod_1285b14c, p_IsCustom := p_IsCustom_1285b14c, p_CreateAPIPath := p_CreateAPIPath_1285b14c, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_1285b14c, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_1285b14c, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_1285b14c, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_1285b14c, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_1285b14c, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_1285b14c, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_1285b14c, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_1285b14c, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_1285b14c, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_1285b14c, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_1285b14c, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_1285b14c, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_1285b14c, p_SupportsCreate := p_SupportsCreate_1285b14c, p_SupportsUpdate := p_SupportsUpdate_1285b14c, p_SupportsDelete := p_SupportsDelete_1285b14c, p_SyncStrategy := p_SyncStrategy_1285b14c, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_1285b14c, p_StableOrderingKey := p_StableOrderingKey_1285b14c, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_0f16e8bd UUID;
  p_IntegrationID_0f16e8bd UUID;
  p_Name_0f16e8bd VARCHAR(255);
  p_DisplayName_0f16e8bd VARCHAR(255);
  p_Description_0f16e8bd TEXT;
  p_Category_0f16e8bd VARCHAR(100);
  p_APIPath_0f16e8bd VARCHAR(500);
  p_ResponseDataKey_0f16e8bd VARCHAR(255);
  p_DefaultPageSize_0f16e8bd INTEGER;
  p_SupportsPagination_0f16e8bd BOOLEAN;
  p_PaginationType_0f16e8bd VARCHAR(20);
  p_SupportsIncrementalSync_0f16e8bd BOOLEAN;
  p_SupportsWrite_0f16e8bd BOOLEAN;
  p_DefaultQueryParams_0f16e8bd TEXT;
  p_Configuration_0f16e8bd TEXT;
  p_Sequence_0f16e8bd INTEGER;
  p_Status_0f16e8bd VARCHAR(25);
  p_WriteAPIPath_0f16e8bd VARCHAR(500);
  p_WriteMethod_0f16e8bd VARCHAR(10);
  p_DeleteMethod_0f16e8bd VARCHAR(10);
  p_IsCustom_0f16e8bd BOOLEAN;
  p_CreateAPIPath_0f16e8bd TEXT;
  p_CreateMethod_0f16e8bd VARCHAR(20);
  p_CreateBodyShape_0f16e8bd VARCHAR(50);
  p_CreateBodyKey_0f16e8bd VARCHAR(100);
  p_CreateIDLocation_0f16e8bd VARCHAR(20);
  p_UpdateAPIPath_0f16e8bd TEXT;
  p_UpdateMethod_0f16e8bd VARCHAR(20);
  p_UpdateBodyShape_0f16e8bd VARCHAR(50);
  p_UpdateBodyKey_0f16e8bd VARCHAR(100);
  p_UpdateIDLocation_0f16e8bd VARCHAR(20);
  p_DeleteAPIPath_0f16e8bd TEXT;
  p_DeleteIDLocation_0f16e8bd VARCHAR(20);
  p_IncrementalWatermarkField_0f16e8bd VARCHAR(255);
  p_MetadataSource_0f16e8bd VARCHAR(20);
  p_SupportsCreate_0f16e8bd BOOLEAN;
  p_SupportsUpdate_0f16e8bd BOOLEAN;
  p_SupportsDelete_0f16e8bd BOOLEAN;
  p_SyncStrategy_0f16e8bd VARCHAR(50);
  p_ContentHashApplicable_0f16e8bd BOOLEAN;
  p_StableOrderingKey_0f16e8bd VARCHAR(255);
BEGIN
  p_ID_0f16e8bd := 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B';
  p_IntegrationID_0f16e8bd := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_0f16e8bd := 'DimensionFamily';
  p_DisplayName_0f16e8bd := 'Dimension Family';
  p_Description_0f16e8bd := 'Mappings relating groups of accounts to their applicable dimensions.';
  p_Category_0f16e8bd := 'Planning Structure';
  p_APIPath_0f16e8bd := '/api/v40#exportDimensionFamilies';
  p_DefaultPageSize_0f16e8bd := 100;
  p_SupportsPagination_0f16e8bd := FALSE;
  p_PaginationType_0f16e8bd := 'None';
  p_SupportsIncrementalSync_0f16e8bd := FALSE;
  p_SupportsWrite_0f16e8bd := FALSE;
  p_Sequence_0f16e8bd := 8;
  p_Status_0f16e8bd := 'Active';
  p_WriteMethod_0f16e8bd := 'POST';
  p_DeleteMethod_0f16e8bd := 'DELETE';
  p_IsCustom_0f16e8bd := FALSE;
  p_MetadataSource_0f16e8bd := 'Declared';
  p_SupportsCreate_0f16e8bd := FALSE;
  p_SupportsUpdate_0f16e8bd := FALSE;
  p_SupportsDelete_0f16e8bd := FALSE;
  p_ContentHashApplicable_0f16e8bd := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_0f16e8bd,
    'IntegrationID', p_IntegrationID_0f16e8bd,
    'Name', p_Name_0f16e8bd,
    'DisplayName', p_DisplayName_0f16e8bd,
    'Description', p_Description_0f16e8bd,
    'Category', p_Category_0f16e8bd,
    'APIPath', p_APIPath_0f16e8bd,
    'ResponseDataKey', p_ResponseDataKey_0f16e8bd,
    'DefaultPageSize', p_DefaultPageSize_0f16e8bd,
    'SupportsPagination', p_SupportsPagination_0f16e8bd,
    'PaginationType', p_PaginationType_0f16e8bd,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_0f16e8bd,
    'SupportsWrite', p_SupportsWrite_0f16e8bd,
    'DefaultQueryParams', p_DefaultQueryParams_0f16e8bd,
    'Configuration', p_Configuration_0f16e8bd,
    'Sequence', p_Sequence_0f16e8bd,
    'Status', p_Status_0f16e8bd,
    'WriteAPIPath', p_WriteAPIPath_0f16e8bd,
    'WriteMethod', p_WriteMethod_0f16e8bd,
    'DeleteMethod', p_DeleteMethod_0f16e8bd,
    'IsCustom', p_IsCustom_0f16e8bd,
    'CreateAPIPath', p_CreateAPIPath_0f16e8bd,
    'CreateMethod', p_CreateMethod_0f16e8bd,
    'CreateBodyShape', p_CreateBodyShape_0f16e8bd,
    'CreateBodyKey', p_CreateBodyKey_0f16e8bd,
    'CreateIDLocation', p_CreateIDLocation_0f16e8bd,
    'UpdateAPIPath', p_UpdateAPIPath_0f16e8bd,
    'UpdateMethod', p_UpdateMethod_0f16e8bd,
    'UpdateBodyShape', p_UpdateBodyShape_0f16e8bd,
    'UpdateBodyKey', p_UpdateBodyKey_0f16e8bd,
    'UpdateIDLocation', p_UpdateIDLocation_0f16e8bd,
    'DeleteAPIPath', p_DeleteAPIPath_0f16e8bd,
    'DeleteIDLocation', p_DeleteIDLocation_0f16e8bd,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_0f16e8bd,
    'MetadataSource', p_MetadataSource_0f16e8bd,
    'SupportsCreate', p_SupportsCreate_0f16e8bd,
    'SupportsUpdate', p_SupportsUpdate_0f16e8bd,
    'SupportsDelete', p_SupportsDelete_0f16e8bd,
    'SyncStrategy', p_SyncStrategy_0f16e8bd,
    'ContentHashApplicable', p_ContentHashApplicable_0f16e8bd,
    'StableOrderingKey', p_StableOrderingKey_0f16e8bd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_0f16e8bd, p_IntegrationID := p_IntegrationID_0f16e8bd, p_Name := p_Name_0f16e8bd, p_DisplayName := p_DisplayName_0f16e8bd, p_Description := p_Description_0f16e8bd, p_Category := p_Category_0f16e8bd, p_APIPath := p_APIPath_0f16e8bd, p_ResponseDataKey := p_ResponseDataKey_0f16e8bd, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_0f16e8bd, p_SupportsPagination := p_SupportsPagination_0f16e8bd, p_PaginationType := p_PaginationType_0f16e8bd, p_SupportsIncrementalSync := p_SupportsIncrementalSync_0f16e8bd, p_SupportsWrite := p_SupportsWrite_0f16e8bd, p_DefaultQueryParams := p_DefaultQueryParams_0f16e8bd, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_0f16e8bd, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_0f16e8bd, p_Status := p_Status_0f16e8bd, p_WriteAPIPath := p_WriteAPIPath_0f16e8bd, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_0f16e8bd, p_DeleteMethod := p_DeleteMethod_0f16e8bd, p_IsCustom := p_IsCustom_0f16e8bd, p_CreateAPIPath := p_CreateAPIPath_0f16e8bd, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_0f16e8bd, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_0f16e8bd, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_0f16e8bd, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_0f16e8bd, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_0f16e8bd, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_0f16e8bd, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_0f16e8bd, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_0f16e8bd, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_0f16e8bd, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_0f16e8bd, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_0f16e8bd, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_0f16e8bd, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_0f16e8bd, p_SupportsCreate := p_SupportsCreate_0f16e8bd, p_SupportsUpdate := p_SupportsUpdate_0f16e8bd, p_SupportsDelete := p_SupportsDelete_0f16e8bd, p_SyncStrategy := p_SyncStrategy_0f16e8bd, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_0f16e8bd, p_StableOrderingKey := p_StableOrderingKey_0f16e8bd, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_af119c9c UUID;
  p_IntegrationID_af119c9c UUID;
  p_Name_af119c9c VARCHAR(255);
  p_DisplayName_af119c9c VARCHAR(255);
  p_Description_af119c9c TEXT;
  p_Category_af119c9c VARCHAR(100);
  p_APIPath_af119c9c VARCHAR(500);
  p_ResponseDataKey_af119c9c VARCHAR(255);
  p_DefaultPageSize_af119c9c INTEGER;
  p_SupportsPagination_af119c9c BOOLEAN;
  p_PaginationType_af119c9c VARCHAR(20);
  p_SupportsIncrementalSync_af119c9c BOOLEAN;
  p_SupportsWrite_af119c9c BOOLEAN;
  p_DefaultQueryParams_af119c9c TEXT;
  p_Configuration_af119c9c TEXT;
  p_Sequence_af119c9c INTEGER;
  p_Status_af119c9c VARCHAR(25);
  p_WriteAPIPath_af119c9c VARCHAR(500);
  p_WriteMethod_af119c9c VARCHAR(10);
  p_DeleteMethod_af119c9c VARCHAR(10);
  p_IsCustom_af119c9c BOOLEAN;
  p_CreateAPIPath_af119c9c TEXT;
  p_CreateMethod_af119c9c VARCHAR(20);
  p_CreateBodyShape_af119c9c VARCHAR(50);
  p_CreateBodyKey_af119c9c VARCHAR(100);
  p_CreateIDLocation_af119c9c VARCHAR(20);
  p_UpdateAPIPath_af119c9c TEXT;
  p_UpdateMethod_af119c9c VARCHAR(20);
  p_UpdateBodyShape_af119c9c VARCHAR(50);
  p_UpdateBodyKey_af119c9c VARCHAR(100);
  p_UpdateIDLocation_af119c9c VARCHAR(20);
  p_DeleteAPIPath_af119c9c TEXT;
  p_DeleteIDLocation_af119c9c VARCHAR(20);
  p_IncrementalWatermarkField_af119c9c VARCHAR(255);
  p_MetadataSource_af119c9c VARCHAR(20);
  p_SupportsCreate_af119c9c BOOLEAN;
  p_SupportsUpdate_af119c9c BOOLEAN;
  p_SupportsDelete_af119c9c BOOLEAN;
  p_SyncStrategy_af119c9c VARCHAR(50);
  p_ContentHashApplicable_af119c9c BOOLEAN;
  p_StableOrderingKey_af119c9c VARCHAR(255);
BEGIN
  p_ID_af119c9c := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_IntegrationID_af119c9c := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_af119c9c := 'Attribute';
  p_DisplayName_af119c9c := 'Attribute';
  p_Description_af119c9c := 'Custom attribute definitions attached to levels, accounts, or dimensions.';
  p_Category_af119c9c := 'Planning Structure';
  p_APIPath_af119c9c := '/api/v40#exportAttributes';
  p_DefaultPageSize_af119c9c := 100;
  p_SupportsPagination_af119c9c := FALSE;
  p_PaginationType_af119c9c := 'None';
  p_SupportsIncrementalSync_af119c9c := FALSE;
  p_SupportsWrite_af119c9c := FALSE;
  p_Sequence_af119c9c := 9;
  p_Status_af119c9c := 'Active';
  p_WriteMethod_af119c9c := 'POST';
  p_DeleteMethod_af119c9c := 'DELETE';
  p_IsCustom_af119c9c := FALSE;
  p_MetadataSource_af119c9c := 'Declared';
  p_SupportsCreate_af119c9c := FALSE;
  p_SupportsUpdate_af119c9c := FALSE;
  p_SupportsDelete_af119c9c := FALSE;
  p_ContentHashApplicable_af119c9c := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_af119c9c,
    'IntegrationID', p_IntegrationID_af119c9c,
    'Name', p_Name_af119c9c,
    'DisplayName', p_DisplayName_af119c9c,
    'Description', p_Description_af119c9c,
    'Category', p_Category_af119c9c,
    'APIPath', p_APIPath_af119c9c,
    'ResponseDataKey', p_ResponseDataKey_af119c9c,
    'DefaultPageSize', p_DefaultPageSize_af119c9c,
    'SupportsPagination', p_SupportsPagination_af119c9c,
    'PaginationType', p_PaginationType_af119c9c,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_af119c9c,
    'SupportsWrite', p_SupportsWrite_af119c9c,
    'DefaultQueryParams', p_DefaultQueryParams_af119c9c,
    'Configuration', p_Configuration_af119c9c,
    'Sequence', p_Sequence_af119c9c,
    'Status', p_Status_af119c9c,
    'WriteAPIPath', p_WriteAPIPath_af119c9c,
    'WriteMethod', p_WriteMethod_af119c9c,
    'DeleteMethod', p_DeleteMethod_af119c9c,
    'IsCustom', p_IsCustom_af119c9c,
    'CreateAPIPath', p_CreateAPIPath_af119c9c,
    'CreateMethod', p_CreateMethod_af119c9c,
    'CreateBodyShape', p_CreateBodyShape_af119c9c,
    'CreateBodyKey', p_CreateBodyKey_af119c9c,
    'CreateIDLocation', p_CreateIDLocation_af119c9c,
    'UpdateAPIPath', p_UpdateAPIPath_af119c9c,
    'UpdateMethod', p_UpdateMethod_af119c9c,
    'UpdateBodyShape', p_UpdateBodyShape_af119c9c,
    'UpdateBodyKey', p_UpdateBodyKey_af119c9c,
    'UpdateIDLocation', p_UpdateIDLocation_af119c9c,
    'DeleteAPIPath', p_DeleteAPIPath_af119c9c,
    'DeleteIDLocation', p_DeleteIDLocation_af119c9c,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_af119c9c,
    'MetadataSource', p_MetadataSource_af119c9c,
    'SupportsCreate', p_SupportsCreate_af119c9c,
    'SupportsUpdate', p_SupportsUpdate_af119c9c,
    'SupportsDelete', p_SupportsDelete_af119c9c,
    'SyncStrategy', p_SyncStrategy_af119c9c,
    'ContentHashApplicable', p_ContentHashApplicable_af119c9c,
    'StableOrderingKey', p_StableOrderingKey_af119c9c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_af119c9c, p_IntegrationID := p_IntegrationID_af119c9c, p_Name := p_Name_af119c9c, p_DisplayName := p_DisplayName_af119c9c, p_Description := p_Description_af119c9c, p_Category := p_Category_af119c9c, p_APIPath := p_APIPath_af119c9c, p_ResponseDataKey := p_ResponseDataKey_af119c9c, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_af119c9c, p_SupportsPagination := p_SupportsPagination_af119c9c, p_PaginationType := p_PaginationType_af119c9c, p_SupportsIncrementalSync := p_SupportsIncrementalSync_af119c9c, p_SupportsWrite := p_SupportsWrite_af119c9c, p_DefaultQueryParams := p_DefaultQueryParams_af119c9c, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_af119c9c, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_af119c9c, p_Status := p_Status_af119c9c, p_WriteAPIPath := p_WriteAPIPath_af119c9c, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_af119c9c, p_DeleteMethod := p_DeleteMethod_af119c9c, p_IsCustom := p_IsCustom_af119c9c, p_CreateAPIPath := p_CreateAPIPath_af119c9c, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_af119c9c, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_af119c9c, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_af119c9c, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_af119c9c, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_af119c9c, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_af119c9c, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_af119c9c, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_af119c9c, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_af119c9c, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_af119c9c, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_af119c9c, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_af119c9c, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_af119c9c, p_SupportsCreate := p_SupportsCreate_af119c9c, p_SupportsUpdate := p_SupportsUpdate_af119c9c, p_SupportsDelete := p_SupportsDelete_af119c9c, p_SyncStrategy := p_SyncStrategy_af119c9c, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_af119c9c, p_StableOrderingKey := p_StableOrderingKey_af119c9c, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_593982bd UUID;
  p_IntegrationID_593982bd UUID;
  p_Name_593982bd VARCHAR(255);
  p_DisplayName_593982bd VARCHAR(255);
  p_Description_593982bd TEXT;
  p_Category_593982bd VARCHAR(100);
  p_APIPath_593982bd VARCHAR(500);
  p_ResponseDataKey_593982bd VARCHAR(255);
  p_DefaultPageSize_593982bd INTEGER;
  p_SupportsPagination_593982bd BOOLEAN;
  p_PaginationType_593982bd VARCHAR(20);
  p_SupportsIncrementalSync_593982bd BOOLEAN;
  p_SupportsWrite_593982bd BOOLEAN;
  p_DefaultQueryParams_593982bd TEXT;
  p_Configuration_593982bd TEXT;
  p_Sequence_593982bd INTEGER;
  p_Status_593982bd VARCHAR(25);
  p_WriteAPIPath_593982bd VARCHAR(500);
  p_WriteMethod_593982bd VARCHAR(10);
  p_DeleteMethod_593982bd VARCHAR(10);
  p_IsCustom_593982bd BOOLEAN;
  p_CreateAPIPath_593982bd TEXT;
  p_CreateMethod_593982bd VARCHAR(20);
  p_CreateBodyShape_593982bd VARCHAR(50);
  p_CreateBodyKey_593982bd VARCHAR(100);
  p_CreateIDLocation_593982bd VARCHAR(20);
  p_UpdateAPIPath_593982bd TEXT;
  p_UpdateMethod_593982bd VARCHAR(20);
  p_UpdateBodyShape_593982bd VARCHAR(50);
  p_UpdateBodyKey_593982bd VARCHAR(100);
  p_UpdateIDLocation_593982bd VARCHAR(20);
  p_DeleteAPIPath_593982bd TEXT;
  p_DeleteIDLocation_593982bd VARCHAR(20);
  p_IncrementalWatermarkField_593982bd VARCHAR(255);
  p_MetadataSource_593982bd VARCHAR(20);
  p_SupportsCreate_593982bd BOOLEAN;
  p_SupportsUpdate_593982bd BOOLEAN;
  p_SupportsDelete_593982bd BOOLEAN;
  p_SyncStrategy_593982bd VARCHAR(50);
  p_ContentHashApplicable_593982bd BOOLEAN;
  p_StableOrderingKey_593982bd VARCHAR(255);
BEGIN
  p_ID_593982bd := 'BDB51AB5-584F-4BEF-8D2F-482B87477986';
  p_IntegrationID_593982bd := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_593982bd := 'AttributeValue';
  p_DisplayName_593982bd := 'Attribute Value';
  p_Description_593982bd := 'Hierarchical member values belonging to each custom attribute.';
  p_Category_593982bd := 'Planning Structure';
  p_APIPath_593982bd := '/api/v40#exportAttributes/AttributeValue';
  p_DefaultPageSize_593982bd := 100;
  p_SupportsPagination_593982bd := FALSE;
  p_PaginationType_593982bd := 'None';
  p_SupportsIncrementalSync_593982bd := FALSE;
  p_SupportsWrite_593982bd := FALSE;
  p_Sequence_593982bd := 10;
  p_Status_593982bd := 'Active';
  p_WriteMethod_593982bd := 'POST';
  p_DeleteMethod_593982bd := 'DELETE';
  p_IsCustom_593982bd := FALSE;
  p_MetadataSource_593982bd := 'Declared';
  p_SupportsCreate_593982bd := FALSE;
  p_SupportsUpdate_593982bd := FALSE;
  p_SupportsDelete_593982bd := FALSE;
  p_ContentHashApplicable_593982bd := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_593982bd,
    'IntegrationID', p_IntegrationID_593982bd,
    'Name', p_Name_593982bd,
    'DisplayName', p_DisplayName_593982bd,
    'Description', p_Description_593982bd,
    'Category', p_Category_593982bd,
    'APIPath', p_APIPath_593982bd,
    'ResponseDataKey', p_ResponseDataKey_593982bd,
    'DefaultPageSize', p_DefaultPageSize_593982bd,
    'SupportsPagination', p_SupportsPagination_593982bd,
    'PaginationType', p_PaginationType_593982bd,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_593982bd,
    'SupportsWrite', p_SupportsWrite_593982bd,
    'DefaultQueryParams', p_DefaultQueryParams_593982bd,
    'Configuration', p_Configuration_593982bd,
    'Sequence', p_Sequence_593982bd,
    'Status', p_Status_593982bd,
    'WriteAPIPath', p_WriteAPIPath_593982bd,
    'WriteMethod', p_WriteMethod_593982bd,
    'DeleteMethod', p_DeleteMethod_593982bd,
    'IsCustom', p_IsCustom_593982bd,
    'CreateAPIPath', p_CreateAPIPath_593982bd,
    'CreateMethod', p_CreateMethod_593982bd,
    'CreateBodyShape', p_CreateBodyShape_593982bd,
    'CreateBodyKey', p_CreateBodyKey_593982bd,
    'CreateIDLocation', p_CreateIDLocation_593982bd,
    'UpdateAPIPath', p_UpdateAPIPath_593982bd,
    'UpdateMethod', p_UpdateMethod_593982bd,
    'UpdateBodyShape', p_UpdateBodyShape_593982bd,
    'UpdateBodyKey', p_UpdateBodyKey_593982bd,
    'UpdateIDLocation', p_UpdateIDLocation_593982bd,
    'DeleteAPIPath', p_DeleteAPIPath_593982bd,
    'DeleteIDLocation', p_DeleteIDLocation_593982bd,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_593982bd,
    'MetadataSource', p_MetadataSource_593982bd,
    'SupportsCreate', p_SupportsCreate_593982bd,
    'SupportsUpdate', p_SupportsUpdate_593982bd,
    'SupportsDelete', p_SupportsDelete_593982bd,
    'SyncStrategy', p_SyncStrategy_593982bd,
    'ContentHashApplicable', p_ContentHashApplicable_593982bd,
    'StableOrderingKey', p_StableOrderingKey_593982bd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_593982bd, p_IntegrationID := p_IntegrationID_593982bd, p_Name := p_Name_593982bd, p_DisplayName := p_DisplayName_593982bd, p_Description := p_Description_593982bd, p_Category := p_Category_593982bd, p_APIPath := p_APIPath_593982bd, p_ResponseDataKey := p_ResponseDataKey_593982bd, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_593982bd, p_SupportsPagination := p_SupportsPagination_593982bd, p_PaginationType := p_PaginationType_593982bd, p_SupportsIncrementalSync := p_SupportsIncrementalSync_593982bd, p_SupportsWrite := p_SupportsWrite_593982bd, p_DefaultQueryParams := p_DefaultQueryParams_593982bd, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_593982bd, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_593982bd, p_Status := p_Status_593982bd, p_WriteAPIPath := p_WriteAPIPath_593982bd, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_593982bd, p_DeleteMethod := p_DeleteMethod_593982bd, p_IsCustom := p_IsCustom_593982bd, p_CreateAPIPath := p_CreateAPIPath_593982bd, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_593982bd, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_593982bd, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_593982bd, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_593982bd, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_593982bd, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_593982bd, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_593982bd, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_593982bd, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_593982bd, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_593982bd, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_593982bd, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_593982bd, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_593982bd, p_SupportsCreate := p_SupportsCreate_593982bd, p_SupportsUpdate := p_SupportsUpdate_593982bd, p_SupportsDelete := p_SupportsDelete_593982bd, p_SyncStrategy := p_SyncStrategy_593982bd, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_593982bd, p_StableOrderingKey := p_StableOrderingKey_593982bd, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_7e2a04b6 UUID;
  p_IntegrationID_7e2a04b6 UUID;
  p_Name_7e2a04b6 VARCHAR(255);
  p_DisplayName_7e2a04b6 VARCHAR(255);
  p_Description_7e2a04b6 TEXT;
  p_Category_7e2a04b6 VARCHAR(100);
  p_APIPath_7e2a04b6 VARCHAR(500);
  p_ResponseDataKey_7e2a04b6 VARCHAR(255);
  p_DefaultPageSize_7e2a04b6 INTEGER;
  p_SupportsPagination_7e2a04b6 BOOLEAN;
  p_PaginationType_7e2a04b6 VARCHAR(20);
  p_SupportsIncrementalSync_7e2a04b6 BOOLEAN;
  p_SupportsWrite_7e2a04b6 BOOLEAN;
  p_DefaultQueryParams_7e2a04b6 TEXT;
  p_Configuration_7e2a04b6 TEXT;
  p_Sequence_7e2a04b6 INTEGER;
  p_Status_7e2a04b6 VARCHAR(25);
  p_WriteAPIPath_7e2a04b6 VARCHAR(500);
  p_WriteMethod_7e2a04b6 VARCHAR(10);
  p_DeleteMethod_7e2a04b6 VARCHAR(10);
  p_IsCustom_7e2a04b6 BOOLEAN;
  p_CreateAPIPath_7e2a04b6 TEXT;
  p_CreateMethod_7e2a04b6 VARCHAR(20);
  p_CreateBodyShape_7e2a04b6 VARCHAR(50);
  p_CreateBodyKey_7e2a04b6 VARCHAR(100);
  p_CreateIDLocation_7e2a04b6 VARCHAR(20);
  p_UpdateAPIPath_7e2a04b6 TEXT;
  p_UpdateMethod_7e2a04b6 VARCHAR(20);
  p_UpdateBodyShape_7e2a04b6 VARCHAR(50);
  p_UpdateBodyKey_7e2a04b6 VARCHAR(100);
  p_UpdateIDLocation_7e2a04b6 VARCHAR(20);
  p_DeleteAPIPath_7e2a04b6 TEXT;
  p_DeleteIDLocation_7e2a04b6 VARCHAR(20);
  p_IncrementalWatermarkField_7e2a04b6 VARCHAR(255);
  p_MetadataSource_7e2a04b6 VARCHAR(20);
  p_SupportsCreate_7e2a04b6 BOOLEAN;
  p_SupportsUpdate_7e2a04b6 BOOLEAN;
  p_SupportsDelete_7e2a04b6 BOOLEAN;
  p_SyncStrategy_7e2a04b6 VARCHAR(50);
  p_ContentHashApplicable_7e2a04b6 BOOLEAN;
  p_StableOrderingKey_7e2a04b6 VARCHAR(255);
BEGIN
  p_ID_7e2a04b6 := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_IntegrationID_7e2a04b6 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_7e2a04b6 := 'Currency';
  p_DisplayName_7e2a04b6 := 'Currency';
  p_Description_7e2a04b6 := 'Active local and reporting currencies configured on the instance.';
  p_Category_7e2a04b6 := 'Reference';
  p_APIPath_7e2a04b6 := '/api/v40#exportActiveCurrencies';
  p_DefaultPageSize_7e2a04b6 := 100;
  p_SupportsPagination_7e2a04b6 := FALSE;
  p_PaginationType_7e2a04b6 := 'None';
  p_SupportsIncrementalSync_7e2a04b6 := FALSE;
  p_SupportsWrite_7e2a04b6 := FALSE;
  p_Sequence_7e2a04b6 := 11;
  p_Status_7e2a04b6 := 'Active';
  p_WriteMethod_7e2a04b6 := 'POST';
  p_DeleteMethod_7e2a04b6 := 'DELETE';
  p_IsCustom_7e2a04b6 := FALSE;
  p_MetadataSource_7e2a04b6 := 'Declared';
  p_SupportsCreate_7e2a04b6 := FALSE;
  p_SupportsUpdate_7e2a04b6 := FALSE;
  p_SupportsDelete_7e2a04b6 := FALSE;
  p_ContentHashApplicable_7e2a04b6 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_7e2a04b6,
    'IntegrationID', p_IntegrationID_7e2a04b6,
    'Name', p_Name_7e2a04b6,
    'DisplayName', p_DisplayName_7e2a04b6,
    'Description', p_Description_7e2a04b6,
    'Category', p_Category_7e2a04b6,
    'APIPath', p_APIPath_7e2a04b6,
    'ResponseDataKey', p_ResponseDataKey_7e2a04b6,
    'DefaultPageSize', p_DefaultPageSize_7e2a04b6,
    'SupportsPagination', p_SupportsPagination_7e2a04b6,
    'PaginationType', p_PaginationType_7e2a04b6,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_7e2a04b6,
    'SupportsWrite', p_SupportsWrite_7e2a04b6,
    'DefaultQueryParams', p_DefaultQueryParams_7e2a04b6,
    'Configuration', p_Configuration_7e2a04b6,
    'Sequence', p_Sequence_7e2a04b6,
    'Status', p_Status_7e2a04b6,
    'WriteAPIPath', p_WriteAPIPath_7e2a04b6,
    'WriteMethod', p_WriteMethod_7e2a04b6,
    'DeleteMethod', p_DeleteMethod_7e2a04b6,
    'IsCustom', p_IsCustom_7e2a04b6,
    'CreateAPIPath', p_CreateAPIPath_7e2a04b6,
    'CreateMethod', p_CreateMethod_7e2a04b6,
    'CreateBodyShape', p_CreateBodyShape_7e2a04b6,
    'CreateBodyKey', p_CreateBodyKey_7e2a04b6,
    'CreateIDLocation', p_CreateIDLocation_7e2a04b6,
    'UpdateAPIPath', p_UpdateAPIPath_7e2a04b6,
    'UpdateMethod', p_UpdateMethod_7e2a04b6,
    'UpdateBodyShape', p_UpdateBodyShape_7e2a04b6,
    'UpdateBodyKey', p_UpdateBodyKey_7e2a04b6,
    'UpdateIDLocation', p_UpdateIDLocation_7e2a04b6,
    'DeleteAPIPath', p_DeleteAPIPath_7e2a04b6,
    'DeleteIDLocation', p_DeleteIDLocation_7e2a04b6,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_7e2a04b6,
    'MetadataSource', p_MetadataSource_7e2a04b6,
    'SupportsCreate', p_SupportsCreate_7e2a04b6,
    'SupportsUpdate', p_SupportsUpdate_7e2a04b6,
    'SupportsDelete', p_SupportsDelete_7e2a04b6,
    'SyncStrategy', p_SyncStrategy_7e2a04b6,
    'ContentHashApplicable', p_ContentHashApplicable_7e2a04b6,
    'StableOrderingKey', p_StableOrderingKey_7e2a04b6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_7e2a04b6, p_IntegrationID := p_IntegrationID_7e2a04b6, p_Name := p_Name_7e2a04b6, p_DisplayName := p_DisplayName_7e2a04b6, p_Description := p_Description_7e2a04b6, p_Category := p_Category_7e2a04b6, p_APIPath := p_APIPath_7e2a04b6, p_ResponseDataKey := p_ResponseDataKey_7e2a04b6, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_7e2a04b6, p_SupportsPagination := p_SupportsPagination_7e2a04b6, p_PaginationType := p_PaginationType_7e2a04b6, p_SupportsIncrementalSync := p_SupportsIncrementalSync_7e2a04b6, p_SupportsWrite := p_SupportsWrite_7e2a04b6, p_DefaultQueryParams := p_DefaultQueryParams_7e2a04b6, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_7e2a04b6, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_7e2a04b6, p_Status := p_Status_7e2a04b6, p_WriteAPIPath := p_WriteAPIPath_7e2a04b6, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_7e2a04b6, p_DeleteMethod := p_DeleteMethod_7e2a04b6, p_IsCustom := p_IsCustom_7e2a04b6, p_CreateAPIPath := p_CreateAPIPath_7e2a04b6, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_7e2a04b6, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_7e2a04b6, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_7e2a04b6, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_7e2a04b6, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_7e2a04b6, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_7e2a04b6, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_7e2a04b6, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_7e2a04b6, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_7e2a04b6, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_7e2a04b6, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_7e2a04b6, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_7e2a04b6, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_7e2a04b6, p_SupportsCreate := p_SupportsCreate_7e2a04b6, p_SupportsUpdate := p_SupportsUpdate_7e2a04b6, p_SupportsDelete := p_SupportsDelete_7e2a04b6, p_SyncStrategy := p_SyncStrategy_7e2a04b6, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_7e2a04b6, p_StableOrderingKey := p_StableOrderingKey_7e2a04b6, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_c8553eb7 UUID;
  p_IntegrationID_c8553eb7 UUID;
  p_Name_c8553eb7 VARCHAR(255);
  p_DisplayName_c8553eb7 VARCHAR(255);
  p_Description_c8553eb7 TEXT;
  p_Category_c8553eb7 VARCHAR(100);
  p_APIPath_c8553eb7 VARCHAR(500);
  p_ResponseDataKey_c8553eb7 VARCHAR(255);
  p_DefaultPageSize_c8553eb7 INTEGER;
  p_SupportsPagination_c8553eb7 BOOLEAN;
  p_PaginationType_c8553eb7 VARCHAR(20);
  p_SupportsIncrementalSync_c8553eb7 BOOLEAN;
  p_SupportsWrite_c8553eb7 BOOLEAN;
  p_DefaultQueryParams_c8553eb7 TEXT;
  p_Configuration_c8553eb7 TEXT;
  p_Sequence_c8553eb7 INTEGER;
  p_Status_c8553eb7 VARCHAR(25);
  p_WriteAPIPath_c8553eb7 VARCHAR(500);
  p_WriteMethod_c8553eb7 VARCHAR(10);
  p_DeleteMethod_c8553eb7 VARCHAR(10);
  p_IsCustom_c8553eb7 BOOLEAN;
  p_CreateAPIPath_c8553eb7 TEXT;
  p_CreateMethod_c8553eb7 VARCHAR(20);
  p_CreateBodyShape_c8553eb7 VARCHAR(50);
  p_CreateBodyKey_c8553eb7 VARCHAR(100);
  p_CreateIDLocation_c8553eb7 VARCHAR(20);
  p_UpdateAPIPath_c8553eb7 TEXT;
  p_UpdateMethod_c8553eb7 VARCHAR(20);
  p_UpdateBodyShape_c8553eb7 VARCHAR(50);
  p_UpdateBodyKey_c8553eb7 VARCHAR(100);
  p_UpdateIDLocation_c8553eb7 VARCHAR(20);
  p_DeleteAPIPath_c8553eb7 TEXT;
  p_DeleteIDLocation_c8553eb7 VARCHAR(20);
  p_IncrementalWatermarkField_c8553eb7 VARCHAR(255);
  p_MetadataSource_c8553eb7 VARCHAR(20);
  p_SupportsCreate_c8553eb7 BOOLEAN;
  p_SupportsUpdate_c8553eb7 BOOLEAN;
  p_SupportsDelete_c8553eb7 BOOLEAN;
  p_SyncStrategy_c8553eb7 VARCHAR(50);
  p_ContentHashApplicable_c8553eb7 BOOLEAN;
  p_StableOrderingKey_c8553eb7 VARCHAR(255);
BEGIN
  p_ID_c8553eb7 := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_IntegrationID_c8553eb7 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_c8553eb7 := 'Calendar';
  p_DisplayName_c8553eb7 := 'Calendar';
  p_Description_c8553eb7 := 'Fiscal calendars configured in Adaptive Planning.';
  p_Category_c8553eb7 := 'Time';
  p_APIPath_c8553eb7 := '/api/v40#exportCalendar';
  p_DefaultPageSize_c8553eb7 := 100;
  p_SupportsPagination_c8553eb7 := FALSE;
  p_PaginationType_c8553eb7 := 'None';
  p_SupportsIncrementalSync_c8553eb7 := FALSE;
  p_SupportsWrite_c8553eb7 := FALSE;
  p_Sequence_c8553eb7 := 12;
  p_Status_c8553eb7 := 'Active';
  p_WriteMethod_c8553eb7 := 'POST';
  p_DeleteMethod_c8553eb7 := 'DELETE';
  p_IsCustom_c8553eb7 := FALSE;
  p_MetadataSource_c8553eb7 := 'Declared';
  p_SupportsCreate_c8553eb7 := FALSE;
  p_SupportsUpdate_c8553eb7 := FALSE;
  p_SupportsDelete_c8553eb7 := FALSE;
  p_ContentHashApplicable_c8553eb7 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_c8553eb7,
    'IntegrationID', p_IntegrationID_c8553eb7,
    'Name', p_Name_c8553eb7,
    'DisplayName', p_DisplayName_c8553eb7,
    'Description', p_Description_c8553eb7,
    'Category', p_Category_c8553eb7,
    'APIPath', p_APIPath_c8553eb7,
    'ResponseDataKey', p_ResponseDataKey_c8553eb7,
    'DefaultPageSize', p_DefaultPageSize_c8553eb7,
    'SupportsPagination', p_SupportsPagination_c8553eb7,
    'PaginationType', p_PaginationType_c8553eb7,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_c8553eb7,
    'SupportsWrite', p_SupportsWrite_c8553eb7,
    'DefaultQueryParams', p_DefaultQueryParams_c8553eb7,
    'Configuration', p_Configuration_c8553eb7,
    'Sequence', p_Sequence_c8553eb7,
    'Status', p_Status_c8553eb7,
    'WriteAPIPath', p_WriteAPIPath_c8553eb7,
    'WriteMethod', p_WriteMethod_c8553eb7,
    'DeleteMethod', p_DeleteMethod_c8553eb7,
    'IsCustom', p_IsCustom_c8553eb7,
    'CreateAPIPath', p_CreateAPIPath_c8553eb7,
    'CreateMethod', p_CreateMethod_c8553eb7,
    'CreateBodyShape', p_CreateBodyShape_c8553eb7,
    'CreateBodyKey', p_CreateBodyKey_c8553eb7,
    'CreateIDLocation', p_CreateIDLocation_c8553eb7,
    'UpdateAPIPath', p_UpdateAPIPath_c8553eb7,
    'UpdateMethod', p_UpdateMethod_c8553eb7,
    'UpdateBodyShape', p_UpdateBodyShape_c8553eb7,
    'UpdateBodyKey', p_UpdateBodyKey_c8553eb7,
    'UpdateIDLocation', p_UpdateIDLocation_c8553eb7,
    'DeleteAPIPath', p_DeleteAPIPath_c8553eb7,
    'DeleteIDLocation', p_DeleteIDLocation_c8553eb7,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_c8553eb7,
    'MetadataSource', p_MetadataSource_c8553eb7,
    'SupportsCreate', p_SupportsCreate_c8553eb7,
    'SupportsUpdate', p_SupportsUpdate_c8553eb7,
    'SupportsDelete', p_SupportsDelete_c8553eb7,
    'SyncStrategy', p_SyncStrategy_c8553eb7,
    'ContentHashApplicable', p_ContentHashApplicable_c8553eb7,
    'StableOrderingKey', p_StableOrderingKey_c8553eb7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_c8553eb7, p_IntegrationID := p_IntegrationID_c8553eb7, p_Name := p_Name_c8553eb7, p_DisplayName := p_DisplayName_c8553eb7, p_Description := p_Description_c8553eb7, p_Category := p_Category_c8553eb7, p_APIPath := p_APIPath_c8553eb7, p_ResponseDataKey := p_ResponseDataKey_c8553eb7, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_c8553eb7, p_SupportsPagination := p_SupportsPagination_c8553eb7, p_PaginationType := p_PaginationType_c8553eb7, p_SupportsIncrementalSync := p_SupportsIncrementalSync_c8553eb7, p_SupportsWrite := p_SupportsWrite_c8553eb7, p_DefaultQueryParams := p_DefaultQueryParams_c8553eb7, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_c8553eb7, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_c8553eb7, p_Status := p_Status_c8553eb7, p_WriteAPIPath := p_WriteAPIPath_c8553eb7, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_c8553eb7, p_DeleteMethod := p_DeleteMethod_c8553eb7, p_IsCustom := p_IsCustom_c8553eb7, p_CreateAPIPath := p_CreateAPIPath_c8553eb7, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_c8553eb7, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_c8553eb7, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_c8553eb7, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_c8553eb7, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_c8553eb7, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_c8553eb7, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_c8553eb7, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_c8553eb7, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_c8553eb7, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_c8553eb7, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_c8553eb7, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_c8553eb7, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_c8553eb7, p_SupportsCreate := p_SupportsCreate_c8553eb7, p_SupportsUpdate := p_SupportsUpdate_c8553eb7, p_SupportsDelete := p_SupportsDelete_c8553eb7, p_SyncStrategy := p_SyncStrategy_c8553eb7, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_c8553eb7, p_StableOrderingKey := p_StableOrderingKey_c8553eb7, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_4e440c36 UUID;
  p_IntegrationID_4e440c36 UUID;
  p_Name_4e440c36 VARCHAR(255);
  p_DisplayName_4e440c36 VARCHAR(255);
  p_Description_4e440c36 TEXT;
  p_Category_4e440c36 VARCHAR(100);
  p_APIPath_4e440c36 VARCHAR(500);
  p_ResponseDataKey_4e440c36 VARCHAR(255);
  p_DefaultPageSize_4e440c36 INTEGER;
  p_SupportsPagination_4e440c36 BOOLEAN;
  p_PaginationType_4e440c36 VARCHAR(20);
  p_SupportsIncrementalSync_4e440c36 BOOLEAN;
  p_SupportsWrite_4e440c36 BOOLEAN;
  p_DefaultQueryParams_4e440c36 TEXT;
  p_Configuration_4e440c36 TEXT;
  p_Sequence_4e440c36 INTEGER;
  p_Status_4e440c36 VARCHAR(25);
  p_WriteAPIPath_4e440c36 VARCHAR(500);
  p_WriteMethod_4e440c36 VARCHAR(10);
  p_DeleteMethod_4e440c36 VARCHAR(10);
  p_IsCustom_4e440c36 BOOLEAN;
  p_CreateAPIPath_4e440c36 TEXT;
  p_CreateMethod_4e440c36 VARCHAR(20);
  p_CreateBodyShape_4e440c36 VARCHAR(50);
  p_CreateBodyKey_4e440c36 VARCHAR(100);
  p_CreateIDLocation_4e440c36 VARCHAR(20);
  p_UpdateAPIPath_4e440c36 TEXT;
  p_UpdateMethod_4e440c36 VARCHAR(20);
  p_UpdateBodyShape_4e440c36 VARCHAR(50);
  p_UpdateBodyKey_4e440c36 VARCHAR(100);
  p_UpdateIDLocation_4e440c36 VARCHAR(20);
  p_DeleteAPIPath_4e440c36 TEXT;
  p_DeleteIDLocation_4e440c36 VARCHAR(20);
  p_IncrementalWatermarkField_4e440c36 VARCHAR(255);
  p_MetadataSource_4e440c36 VARCHAR(20);
  p_SupportsCreate_4e440c36 BOOLEAN;
  p_SupportsUpdate_4e440c36 BOOLEAN;
  p_SupportsDelete_4e440c36 BOOLEAN;
  p_SyncStrategy_4e440c36 VARCHAR(50);
  p_ContentHashApplicable_4e440c36 BOOLEAN;
  p_StableOrderingKey_4e440c36 VARCHAR(255);
BEGIN
  p_ID_4e440c36 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_IntegrationID_4e440c36 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_4e440c36 := 'TimeStratum';
  p_DisplayName_4e440c36 := 'Time Stratum';
  p_Description_4e440c36 := 'Time hierarchy levels (such as Year, Quarter, and Month) from exportTime.';
  p_Category_4e440c36 := 'Time';
  p_APIPath_4e440c36 := '/api/v40#exportTime/TimeStratum';
  p_DefaultPageSize_4e440c36 := 100;
  p_SupportsPagination_4e440c36 := FALSE;
  p_PaginationType_4e440c36 := 'None';
  p_SupportsIncrementalSync_4e440c36 := FALSE;
  p_SupportsWrite_4e440c36 := FALSE;
  p_Sequence_4e440c36 := 13;
  p_Status_4e440c36 := 'Active';
  p_WriteMethod_4e440c36 := 'POST';
  p_DeleteMethod_4e440c36 := 'DELETE';
  p_IsCustom_4e440c36 := FALSE;
  p_MetadataSource_4e440c36 := 'Declared';
  p_SupportsCreate_4e440c36 := FALSE;
  p_SupportsUpdate_4e440c36 := FALSE;
  p_SupportsDelete_4e440c36 := FALSE;
  p_ContentHashApplicable_4e440c36 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_4e440c36,
    'IntegrationID', p_IntegrationID_4e440c36,
    'Name', p_Name_4e440c36,
    'DisplayName', p_DisplayName_4e440c36,
    'Description', p_Description_4e440c36,
    'Category', p_Category_4e440c36,
    'APIPath', p_APIPath_4e440c36,
    'ResponseDataKey', p_ResponseDataKey_4e440c36,
    'DefaultPageSize', p_DefaultPageSize_4e440c36,
    'SupportsPagination', p_SupportsPagination_4e440c36,
    'PaginationType', p_PaginationType_4e440c36,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_4e440c36,
    'SupportsWrite', p_SupportsWrite_4e440c36,
    'DefaultQueryParams', p_DefaultQueryParams_4e440c36,
    'Configuration', p_Configuration_4e440c36,
    'Sequence', p_Sequence_4e440c36,
    'Status', p_Status_4e440c36,
    'WriteAPIPath', p_WriteAPIPath_4e440c36,
    'WriteMethod', p_WriteMethod_4e440c36,
    'DeleteMethod', p_DeleteMethod_4e440c36,
    'IsCustom', p_IsCustom_4e440c36,
    'CreateAPIPath', p_CreateAPIPath_4e440c36,
    'CreateMethod', p_CreateMethod_4e440c36,
    'CreateBodyShape', p_CreateBodyShape_4e440c36,
    'CreateBodyKey', p_CreateBodyKey_4e440c36,
    'CreateIDLocation', p_CreateIDLocation_4e440c36,
    'UpdateAPIPath', p_UpdateAPIPath_4e440c36,
    'UpdateMethod', p_UpdateMethod_4e440c36,
    'UpdateBodyShape', p_UpdateBodyShape_4e440c36,
    'UpdateBodyKey', p_UpdateBodyKey_4e440c36,
    'UpdateIDLocation', p_UpdateIDLocation_4e440c36,
    'DeleteAPIPath', p_DeleteAPIPath_4e440c36,
    'DeleteIDLocation', p_DeleteIDLocation_4e440c36,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_4e440c36,
    'MetadataSource', p_MetadataSource_4e440c36,
    'SupportsCreate', p_SupportsCreate_4e440c36,
    'SupportsUpdate', p_SupportsUpdate_4e440c36,
    'SupportsDelete', p_SupportsDelete_4e440c36,
    'SyncStrategy', p_SyncStrategy_4e440c36,
    'ContentHashApplicable', p_ContentHashApplicable_4e440c36,
    'StableOrderingKey', p_StableOrderingKey_4e440c36
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_4e440c36, p_IntegrationID := p_IntegrationID_4e440c36, p_Name := p_Name_4e440c36, p_DisplayName := p_DisplayName_4e440c36, p_Description := p_Description_4e440c36, p_Category := p_Category_4e440c36, p_APIPath := p_APIPath_4e440c36, p_ResponseDataKey := p_ResponseDataKey_4e440c36, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_4e440c36, p_SupportsPagination := p_SupportsPagination_4e440c36, p_PaginationType := p_PaginationType_4e440c36, p_SupportsIncrementalSync := p_SupportsIncrementalSync_4e440c36, p_SupportsWrite := p_SupportsWrite_4e440c36, p_DefaultQueryParams := p_DefaultQueryParams_4e440c36, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_4e440c36, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_4e440c36, p_Status := p_Status_4e440c36, p_WriteAPIPath := p_WriteAPIPath_4e440c36, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_4e440c36, p_DeleteMethod := p_DeleteMethod_4e440c36, p_IsCustom := p_IsCustom_4e440c36, p_CreateAPIPath := p_CreateAPIPath_4e440c36, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_4e440c36, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_4e440c36, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_4e440c36, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_4e440c36, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_4e440c36, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_4e440c36, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_4e440c36, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_4e440c36, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_4e440c36, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_4e440c36, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_4e440c36, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_4e440c36, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_4e440c36, p_SupportsCreate := p_SupportsCreate_4e440c36, p_SupportsUpdate := p_SupportsUpdate_4e440c36, p_SupportsDelete := p_SupportsDelete_4e440c36, p_SyncStrategy := p_SyncStrategy_4e440c36, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_4e440c36, p_StableOrderingKey := p_StableOrderingKey_4e440c36, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_dd7427cb UUID;
  p_IntegrationID_dd7427cb UUID;
  p_Name_dd7427cb VARCHAR(255);
  p_DisplayName_dd7427cb VARCHAR(255);
  p_Description_dd7427cb TEXT;
  p_Category_dd7427cb VARCHAR(100);
  p_APIPath_dd7427cb VARCHAR(500);
  p_ResponseDataKey_dd7427cb VARCHAR(255);
  p_DefaultPageSize_dd7427cb INTEGER;
  p_SupportsPagination_dd7427cb BOOLEAN;
  p_PaginationType_dd7427cb VARCHAR(20);
  p_SupportsIncrementalSync_dd7427cb BOOLEAN;
  p_SupportsWrite_dd7427cb BOOLEAN;
  p_DefaultQueryParams_dd7427cb TEXT;
  p_Configuration_dd7427cb TEXT;
  p_Sequence_dd7427cb INTEGER;
  p_Status_dd7427cb VARCHAR(25);
  p_WriteAPIPath_dd7427cb VARCHAR(500);
  p_WriteMethod_dd7427cb VARCHAR(10);
  p_DeleteMethod_dd7427cb VARCHAR(10);
  p_IsCustom_dd7427cb BOOLEAN;
  p_CreateAPIPath_dd7427cb TEXT;
  p_CreateMethod_dd7427cb VARCHAR(20);
  p_CreateBodyShape_dd7427cb VARCHAR(50);
  p_CreateBodyKey_dd7427cb VARCHAR(100);
  p_CreateIDLocation_dd7427cb VARCHAR(20);
  p_UpdateAPIPath_dd7427cb TEXT;
  p_UpdateMethod_dd7427cb VARCHAR(20);
  p_UpdateBodyShape_dd7427cb VARCHAR(50);
  p_UpdateBodyKey_dd7427cb VARCHAR(100);
  p_UpdateIDLocation_dd7427cb VARCHAR(20);
  p_DeleteAPIPath_dd7427cb TEXT;
  p_DeleteIDLocation_dd7427cb VARCHAR(20);
  p_IncrementalWatermarkField_dd7427cb VARCHAR(255);
  p_MetadataSource_dd7427cb VARCHAR(20);
  p_SupportsCreate_dd7427cb BOOLEAN;
  p_SupportsUpdate_dd7427cb BOOLEAN;
  p_SupportsDelete_dd7427cb BOOLEAN;
  p_SyncStrategy_dd7427cb VARCHAR(50);
  p_ContentHashApplicable_dd7427cb BOOLEAN;
  p_StableOrderingKey_dd7427cb VARCHAR(255);
BEGIN
  p_ID_dd7427cb := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_IntegrationID_dd7427cb := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_dd7427cb := 'TimePeriod';
  p_DisplayName_dd7427cb := 'Time Period';
  p_Description_dd7427cb := 'Fiscal time periods and date boundaries from exportTime.';
  p_Category_dd7427cb := 'Time';
  p_APIPath_dd7427cb := '/api/v40#exportTime/TimePeriod';
  p_DefaultPageSize_dd7427cb := 100;
  p_SupportsPagination_dd7427cb := FALSE;
  p_PaginationType_dd7427cb := 'None';
  p_SupportsIncrementalSync_dd7427cb := FALSE;
  p_SupportsWrite_dd7427cb := FALSE;
  p_Sequence_dd7427cb := 14;
  p_Status_dd7427cb := 'Active';
  p_WriteMethod_dd7427cb := 'POST';
  p_DeleteMethod_dd7427cb := 'DELETE';
  p_IsCustom_dd7427cb := FALSE;
  p_MetadataSource_dd7427cb := 'Declared';
  p_SupportsCreate_dd7427cb := FALSE;
  p_SupportsUpdate_dd7427cb := FALSE;
  p_SupportsDelete_dd7427cb := FALSE;
  p_ContentHashApplicable_dd7427cb := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_dd7427cb,
    'IntegrationID', p_IntegrationID_dd7427cb,
    'Name', p_Name_dd7427cb,
    'DisplayName', p_DisplayName_dd7427cb,
    'Description', p_Description_dd7427cb,
    'Category', p_Category_dd7427cb,
    'APIPath', p_APIPath_dd7427cb,
    'ResponseDataKey', p_ResponseDataKey_dd7427cb,
    'DefaultPageSize', p_DefaultPageSize_dd7427cb,
    'SupportsPagination', p_SupportsPagination_dd7427cb,
    'PaginationType', p_PaginationType_dd7427cb,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_dd7427cb,
    'SupportsWrite', p_SupportsWrite_dd7427cb,
    'DefaultQueryParams', p_DefaultQueryParams_dd7427cb,
    'Configuration', p_Configuration_dd7427cb,
    'Sequence', p_Sequence_dd7427cb,
    'Status', p_Status_dd7427cb,
    'WriteAPIPath', p_WriteAPIPath_dd7427cb,
    'WriteMethod', p_WriteMethod_dd7427cb,
    'DeleteMethod', p_DeleteMethod_dd7427cb,
    'IsCustom', p_IsCustom_dd7427cb,
    'CreateAPIPath', p_CreateAPIPath_dd7427cb,
    'CreateMethod', p_CreateMethod_dd7427cb,
    'CreateBodyShape', p_CreateBodyShape_dd7427cb,
    'CreateBodyKey', p_CreateBodyKey_dd7427cb,
    'CreateIDLocation', p_CreateIDLocation_dd7427cb,
    'UpdateAPIPath', p_UpdateAPIPath_dd7427cb,
    'UpdateMethod', p_UpdateMethod_dd7427cb,
    'UpdateBodyShape', p_UpdateBodyShape_dd7427cb,
    'UpdateBodyKey', p_UpdateBodyKey_dd7427cb,
    'UpdateIDLocation', p_UpdateIDLocation_dd7427cb,
    'DeleteAPIPath', p_DeleteAPIPath_dd7427cb,
    'DeleteIDLocation', p_DeleteIDLocation_dd7427cb,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_dd7427cb,
    'MetadataSource', p_MetadataSource_dd7427cb,
    'SupportsCreate', p_SupportsCreate_dd7427cb,
    'SupportsUpdate', p_SupportsUpdate_dd7427cb,
    'SupportsDelete', p_SupportsDelete_dd7427cb,
    'SyncStrategy', p_SyncStrategy_dd7427cb,
    'ContentHashApplicable', p_ContentHashApplicable_dd7427cb,
    'StableOrderingKey', p_StableOrderingKey_dd7427cb
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_dd7427cb, p_IntegrationID := p_IntegrationID_dd7427cb, p_Name := p_Name_dd7427cb, p_DisplayName := p_DisplayName_dd7427cb, p_Description := p_Description_dd7427cb, p_Category := p_Category_dd7427cb, p_APIPath := p_APIPath_dd7427cb, p_ResponseDataKey := p_ResponseDataKey_dd7427cb, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_dd7427cb, p_SupportsPagination := p_SupportsPagination_dd7427cb, p_PaginationType := p_PaginationType_dd7427cb, p_SupportsIncrementalSync := p_SupportsIncrementalSync_dd7427cb, p_SupportsWrite := p_SupportsWrite_dd7427cb, p_DefaultQueryParams := p_DefaultQueryParams_dd7427cb, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_dd7427cb, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_dd7427cb, p_Status := p_Status_dd7427cb, p_WriteAPIPath := p_WriteAPIPath_dd7427cb, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_dd7427cb, p_DeleteMethod := p_DeleteMethod_dd7427cb, p_IsCustom := p_IsCustom_dd7427cb, p_CreateAPIPath := p_CreateAPIPath_dd7427cb, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_dd7427cb, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_dd7427cb, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_dd7427cb, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_dd7427cb, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_dd7427cb, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_dd7427cb, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_dd7427cb, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_dd7427cb, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_dd7427cb, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_dd7427cb, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_dd7427cb, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_dd7427cb, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_dd7427cb, p_SupportsCreate := p_SupportsCreate_dd7427cb, p_SupportsUpdate := p_SupportsUpdate_dd7427cb, p_SupportsDelete := p_SupportsDelete_dd7427cb, p_SyncStrategy := p_SyncStrategy_dd7427cb, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_dd7427cb, p_StableOrderingKey := p_StableOrderingKey_dd7427cb, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_e98f8e9d UUID;
  p_IntegrationID_e98f8e9d UUID;
  p_Name_e98f8e9d VARCHAR(255);
  p_DisplayName_e98f8e9d VARCHAR(255);
  p_Description_e98f8e9d TEXT;
  p_Category_e98f8e9d VARCHAR(100);
  p_APIPath_e98f8e9d VARCHAR(500);
  p_ResponseDataKey_e98f8e9d VARCHAR(255);
  p_DefaultPageSize_e98f8e9d INTEGER;
  p_SupportsPagination_e98f8e9d BOOLEAN;
  p_PaginationType_e98f8e9d VARCHAR(20);
  p_SupportsIncrementalSync_e98f8e9d BOOLEAN;
  p_SupportsWrite_e98f8e9d BOOLEAN;
  p_DefaultQueryParams_e98f8e9d TEXT;
  p_Configuration_e98f8e9d TEXT;
  p_Sequence_e98f8e9d INTEGER;
  p_Status_e98f8e9d VARCHAR(25);
  p_WriteAPIPath_e98f8e9d VARCHAR(500);
  p_WriteMethod_e98f8e9d VARCHAR(10);
  p_DeleteMethod_e98f8e9d VARCHAR(10);
  p_IsCustom_e98f8e9d BOOLEAN;
  p_CreateAPIPath_e98f8e9d TEXT;
  p_CreateMethod_e98f8e9d VARCHAR(20);
  p_CreateBodyShape_e98f8e9d VARCHAR(50);
  p_CreateBodyKey_e98f8e9d VARCHAR(100);
  p_CreateIDLocation_e98f8e9d VARCHAR(20);
  p_UpdateAPIPath_e98f8e9d TEXT;
  p_UpdateMethod_e98f8e9d VARCHAR(20);
  p_UpdateBodyShape_e98f8e9d VARCHAR(50);
  p_UpdateBodyKey_e98f8e9d VARCHAR(100);
  p_UpdateIDLocation_e98f8e9d VARCHAR(20);
  p_DeleteAPIPath_e98f8e9d TEXT;
  p_DeleteIDLocation_e98f8e9d VARCHAR(20);
  p_IncrementalWatermarkField_e98f8e9d VARCHAR(255);
  p_MetadataSource_e98f8e9d VARCHAR(20);
  p_SupportsCreate_e98f8e9d BOOLEAN;
  p_SupportsUpdate_e98f8e9d BOOLEAN;
  p_SupportsDelete_e98f8e9d BOOLEAN;
  p_SyncStrategy_e98f8e9d VARCHAR(50);
  p_ContentHashApplicable_e98f8e9d BOOLEAN;
  p_StableOrderingKey_e98f8e9d VARCHAR(255);
BEGIN
  p_ID_e98f8e9d := '64AD0B9F-086C-48E4-BADE-A17B8D947CFC';
  p_IntegrationID_e98f8e9d := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_e98f8e9d := 'Locale';
  p_DisplayName_e98f8e9d := 'Locale';
  p_Description_e98f8e9d := 'Formatting locales enabled on the Adaptive Planning instance.';
  p_Category_e98f8e9d := 'Reference';
  p_APIPath_e98f8e9d := '/api/v40#exportLocales';
  p_DefaultPageSize_e98f8e9d := 100;
  p_SupportsPagination_e98f8e9d := FALSE;
  p_PaginationType_e98f8e9d := 'None';
  p_SupportsIncrementalSync_e98f8e9d := FALSE;
  p_SupportsWrite_e98f8e9d := FALSE;
  p_Sequence_e98f8e9d := 15;
  p_Status_e98f8e9d := 'Active';
  p_WriteMethod_e98f8e9d := 'POST';
  p_DeleteMethod_e98f8e9d := 'DELETE';
  p_IsCustom_e98f8e9d := FALSE;
  p_MetadataSource_e98f8e9d := 'Declared';
  p_SupportsCreate_e98f8e9d := FALSE;
  p_SupportsUpdate_e98f8e9d := FALSE;
  p_SupportsDelete_e98f8e9d := FALSE;
  p_ContentHashApplicable_e98f8e9d := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_e98f8e9d,
    'IntegrationID', p_IntegrationID_e98f8e9d,
    'Name', p_Name_e98f8e9d,
    'DisplayName', p_DisplayName_e98f8e9d,
    'Description', p_Description_e98f8e9d,
    'Category', p_Category_e98f8e9d,
    'APIPath', p_APIPath_e98f8e9d,
    'ResponseDataKey', p_ResponseDataKey_e98f8e9d,
    'DefaultPageSize', p_DefaultPageSize_e98f8e9d,
    'SupportsPagination', p_SupportsPagination_e98f8e9d,
    'PaginationType', p_PaginationType_e98f8e9d,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_e98f8e9d,
    'SupportsWrite', p_SupportsWrite_e98f8e9d,
    'DefaultQueryParams', p_DefaultQueryParams_e98f8e9d,
    'Configuration', p_Configuration_e98f8e9d,
    'Sequence', p_Sequence_e98f8e9d,
    'Status', p_Status_e98f8e9d,
    'WriteAPIPath', p_WriteAPIPath_e98f8e9d,
    'WriteMethod', p_WriteMethod_e98f8e9d,
    'DeleteMethod', p_DeleteMethod_e98f8e9d,
    'IsCustom', p_IsCustom_e98f8e9d,
    'CreateAPIPath', p_CreateAPIPath_e98f8e9d,
    'CreateMethod', p_CreateMethod_e98f8e9d,
    'CreateBodyShape', p_CreateBodyShape_e98f8e9d,
    'CreateBodyKey', p_CreateBodyKey_e98f8e9d,
    'CreateIDLocation', p_CreateIDLocation_e98f8e9d,
    'UpdateAPIPath', p_UpdateAPIPath_e98f8e9d,
    'UpdateMethod', p_UpdateMethod_e98f8e9d,
    'UpdateBodyShape', p_UpdateBodyShape_e98f8e9d,
    'UpdateBodyKey', p_UpdateBodyKey_e98f8e9d,
    'UpdateIDLocation', p_UpdateIDLocation_e98f8e9d,
    'DeleteAPIPath', p_DeleteAPIPath_e98f8e9d,
    'DeleteIDLocation', p_DeleteIDLocation_e98f8e9d,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_e98f8e9d,
    'MetadataSource', p_MetadataSource_e98f8e9d,
    'SupportsCreate', p_SupportsCreate_e98f8e9d,
    'SupportsUpdate', p_SupportsUpdate_e98f8e9d,
    'SupportsDelete', p_SupportsDelete_e98f8e9d,
    'SyncStrategy', p_SyncStrategy_e98f8e9d,
    'ContentHashApplicable', p_ContentHashApplicable_e98f8e9d,
    'StableOrderingKey', p_StableOrderingKey_e98f8e9d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_e98f8e9d, p_IntegrationID := p_IntegrationID_e98f8e9d, p_Name := p_Name_e98f8e9d, p_DisplayName := p_DisplayName_e98f8e9d, p_Description := p_Description_e98f8e9d, p_Category := p_Category_e98f8e9d, p_APIPath := p_APIPath_e98f8e9d, p_ResponseDataKey := p_ResponseDataKey_e98f8e9d, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_e98f8e9d, p_SupportsPagination := p_SupportsPagination_e98f8e9d, p_PaginationType := p_PaginationType_e98f8e9d, p_SupportsIncrementalSync := p_SupportsIncrementalSync_e98f8e9d, p_SupportsWrite := p_SupportsWrite_e98f8e9d, p_DefaultQueryParams := p_DefaultQueryParams_e98f8e9d, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_e98f8e9d, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_e98f8e9d, p_Status := p_Status_e98f8e9d, p_WriteAPIPath := p_WriteAPIPath_e98f8e9d, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_e98f8e9d, p_DeleteMethod := p_DeleteMethod_e98f8e9d, p_IsCustom := p_IsCustom_e98f8e9d, p_CreateAPIPath := p_CreateAPIPath_e98f8e9d, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_e98f8e9d, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_e98f8e9d, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_e98f8e9d, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_e98f8e9d, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_e98f8e9d, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_e98f8e9d, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_e98f8e9d, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_e98f8e9d, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_e98f8e9d, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_e98f8e9d, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_e98f8e9d, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_e98f8e9d, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_e98f8e9d, p_SupportsCreate := p_SupportsCreate_e98f8e9d, p_SupportsUpdate := p_SupportsUpdate_e98f8e9d, p_SupportsDelete := p_SupportsDelete_e98f8e9d, p_SyncStrategy := p_SyncStrategy_e98f8e9d, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_e98f8e9d, p_StableOrderingKey := p_StableOrderingKey_e98f8e9d, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_c8b50a52 UUID;
  p_IntegrationID_c8b50a52 UUID;
  p_Name_c8b50a52 VARCHAR(255);
  p_DisplayName_c8b50a52 VARCHAR(255);
  p_Description_c8b50a52 TEXT;
  p_Category_c8b50a52 VARCHAR(100);
  p_APIPath_c8b50a52 VARCHAR(500);
  p_ResponseDataKey_c8b50a52 VARCHAR(255);
  p_DefaultPageSize_c8b50a52 INTEGER;
  p_SupportsPagination_c8b50a52 BOOLEAN;
  p_PaginationType_c8b50a52 VARCHAR(20);
  p_SupportsIncrementalSync_c8b50a52 BOOLEAN;
  p_SupportsWrite_c8b50a52 BOOLEAN;
  p_DefaultQueryParams_c8b50a52 TEXT;
  p_Configuration_c8b50a52 TEXT;
  p_Sequence_c8b50a52 INTEGER;
  p_Status_c8b50a52 VARCHAR(25);
  p_WriteAPIPath_c8b50a52 VARCHAR(500);
  p_WriteMethod_c8b50a52 VARCHAR(10);
  p_DeleteMethod_c8b50a52 VARCHAR(10);
  p_IsCustom_c8b50a52 BOOLEAN;
  p_CreateAPIPath_c8b50a52 TEXT;
  p_CreateMethod_c8b50a52 VARCHAR(20);
  p_CreateBodyShape_c8b50a52 VARCHAR(50);
  p_CreateBodyKey_c8b50a52 VARCHAR(100);
  p_CreateIDLocation_c8b50a52 VARCHAR(20);
  p_UpdateAPIPath_c8b50a52 TEXT;
  p_UpdateMethod_c8b50a52 VARCHAR(20);
  p_UpdateBodyShape_c8b50a52 VARCHAR(50);
  p_UpdateBodyKey_c8b50a52 VARCHAR(100);
  p_UpdateIDLocation_c8b50a52 VARCHAR(20);
  p_DeleteAPIPath_c8b50a52 TEXT;
  p_DeleteIDLocation_c8b50a52 VARCHAR(20);
  p_IncrementalWatermarkField_c8b50a52 VARCHAR(255);
  p_MetadataSource_c8b50a52 VARCHAR(20);
  p_SupportsCreate_c8b50a52 BOOLEAN;
  p_SupportsUpdate_c8b50a52 BOOLEAN;
  p_SupportsDelete_c8b50a52 BOOLEAN;
  p_SyncStrategy_c8b50a52 VARCHAR(50);
  p_ContentHashApplicable_c8b50a52 BOOLEAN;
  p_StableOrderingKey_c8b50a52 VARCHAR(255);
BEGIN
  p_ID_c8b50a52 := '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF';
  p_IntegrationID_c8b50a52 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_c8b50a52 := 'Role';
  p_DisplayName_c8b50a52 := 'Role';
  p_Description_c8b50a52 := 'Security roles and assigned permissions configured in Adaptive Planning.';
  p_Category_c8b50a52 := 'Security';
  p_APIPath_c8b50a52 := '/api/v40#exportRoles';
  p_DefaultPageSize_c8b50a52 := 100;
  p_SupportsPagination_c8b50a52 := FALSE;
  p_PaginationType_c8b50a52 := 'None';
  p_SupportsIncrementalSync_c8b50a52 := FALSE;
  p_SupportsWrite_c8b50a52 := FALSE;
  p_Sequence_c8b50a52 := 16;
  p_Status_c8b50a52 := 'Active';
  p_WriteMethod_c8b50a52 := 'POST';
  p_DeleteMethod_c8b50a52 := 'DELETE';
  p_IsCustom_c8b50a52 := FALSE;
  p_MetadataSource_c8b50a52 := 'Declared';
  p_SupportsCreate_c8b50a52 := FALSE;
  p_SupportsUpdate_c8b50a52 := FALSE;
  p_SupportsDelete_c8b50a52 := FALSE;
  p_ContentHashApplicable_c8b50a52 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_c8b50a52,
    'IntegrationID', p_IntegrationID_c8b50a52,
    'Name', p_Name_c8b50a52,
    'DisplayName', p_DisplayName_c8b50a52,
    'Description', p_Description_c8b50a52,
    'Category', p_Category_c8b50a52,
    'APIPath', p_APIPath_c8b50a52,
    'ResponseDataKey', p_ResponseDataKey_c8b50a52,
    'DefaultPageSize', p_DefaultPageSize_c8b50a52,
    'SupportsPagination', p_SupportsPagination_c8b50a52,
    'PaginationType', p_PaginationType_c8b50a52,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_c8b50a52,
    'SupportsWrite', p_SupportsWrite_c8b50a52,
    'DefaultQueryParams', p_DefaultQueryParams_c8b50a52,
    'Configuration', p_Configuration_c8b50a52,
    'Sequence', p_Sequence_c8b50a52,
    'Status', p_Status_c8b50a52,
    'WriteAPIPath', p_WriteAPIPath_c8b50a52,
    'WriteMethod', p_WriteMethod_c8b50a52,
    'DeleteMethod', p_DeleteMethod_c8b50a52,
    'IsCustom', p_IsCustom_c8b50a52,
    'CreateAPIPath', p_CreateAPIPath_c8b50a52,
    'CreateMethod', p_CreateMethod_c8b50a52,
    'CreateBodyShape', p_CreateBodyShape_c8b50a52,
    'CreateBodyKey', p_CreateBodyKey_c8b50a52,
    'CreateIDLocation', p_CreateIDLocation_c8b50a52,
    'UpdateAPIPath', p_UpdateAPIPath_c8b50a52,
    'UpdateMethod', p_UpdateMethod_c8b50a52,
    'UpdateBodyShape', p_UpdateBodyShape_c8b50a52,
    'UpdateBodyKey', p_UpdateBodyKey_c8b50a52,
    'UpdateIDLocation', p_UpdateIDLocation_c8b50a52,
    'DeleteAPIPath', p_DeleteAPIPath_c8b50a52,
    'DeleteIDLocation', p_DeleteIDLocation_c8b50a52,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_c8b50a52,
    'MetadataSource', p_MetadataSource_c8b50a52,
    'SupportsCreate', p_SupportsCreate_c8b50a52,
    'SupportsUpdate', p_SupportsUpdate_c8b50a52,
    'SupportsDelete', p_SupportsDelete_c8b50a52,
    'SyncStrategy', p_SyncStrategy_c8b50a52,
    'ContentHashApplicable', p_ContentHashApplicable_c8b50a52,
    'StableOrderingKey', p_StableOrderingKey_c8b50a52
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_c8b50a52, p_IntegrationID := p_IntegrationID_c8b50a52, p_Name := p_Name_c8b50a52, p_DisplayName := p_DisplayName_c8b50a52, p_Description := p_Description_c8b50a52, p_Category := p_Category_c8b50a52, p_APIPath := p_APIPath_c8b50a52, p_ResponseDataKey := p_ResponseDataKey_c8b50a52, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_c8b50a52, p_SupportsPagination := p_SupportsPagination_c8b50a52, p_PaginationType := p_PaginationType_c8b50a52, p_SupportsIncrementalSync := p_SupportsIncrementalSync_c8b50a52, p_SupportsWrite := p_SupportsWrite_c8b50a52, p_DefaultQueryParams := p_DefaultQueryParams_c8b50a52, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_c8b50a52, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_c8b50a52, p_Status := p_Status_c8b50a52, p_WriteAPIPath := p_WriteAPIPath_c8b50a52, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_c8b50a52, p_DeleteMethod := p_DeleteMethod_c8b50a52, p_IsCustom := p_IsCustom_c8b50a52, p_CreateAPIPath := p_CreateAPIPath_c8b50a52, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_c8b50a52, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_c8b50a52, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_c8b50a52, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_c8b50a52, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_c8b50a52, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_c8b50a52, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_c8b50a52, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_c8b50a52, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_c8b50a52, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_c8b50a52, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_c8b50a52, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_c8b50a52, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_c8b50a52, p_SupportsCreate := p_SupportsCreate_c8b50a52, p_SupportsUpdate := p_SupportsUpdate_c8b50a52, p_SupportsDelete := p_SupportsDelete_c8b50a52, p_SyncStrategy := p_SyncStrategy_c8b50a52, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_c8b50a52, p_StableOrderingKey := p_StableOrderingKey_c8b50a52, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_6599ea3b UUID;
  p_IntegrationID_6599ea3b UUID;
  p_Name_6599ea3b VARCHAR(255);
  p_DisplayName_6599ea3b VARCHAR(255);
  p_Description_6599ea3b TEXT;
  p_Category_6599ea3b VARCHAR(100);
  p_APIPath_6599ea3b VARCHAR(500);
  p_ResponseDataKey_6599ea3b VARCHAR(255);
  p_DefaultPageSize_6599ea3b INTEGER;
  p_SupportsPagination_6599ea3b BOOLEAN;
  p_PaginationType_6599ea3b VARCHAR(20);
  p_SupportsIncrementalSync_6599ea3b BOOLEAN;
  p_SupportsWrite_6599ea3b BOOLEAN;
  p_DefaultQueryParams_6599ea3b TEXT;
  p_Configuration_6599ea3b TEXT;
  p_Sequence_6599ea3b INTEGER;
  p_Status_6599ea3b VARCHAR(25);
  p_WriteAPIPath_6599ea3b VARCHAR(500);
  p_WriteMethod_6599ea3b VARCHAR(10);
  p_DeleteMethod_6599ea3b VARCHAR(10);
  p_IsCustom_6599ea3b BOOLEAN;
  p_CreateAPIPath_6599ea3b TEXT;
  p_CreateMethod_6599ea3b VARCHAR(20);
  p_CreateBodyShape_6599ea3b VARCHAR(50);
  p_CreateBodyKey_6599ea3b VARCHAR(100);
  p_CreateIDLocation_6599ea3b VARCHAR(20);
  p_UpdateAPIPath_6599ea3b TEXT;
  p_UpdateMethod_6599ea3b VARCHAR(20);
  p_UpdateBodyShape_6599ea3b VARCHAR(50);
  p_UpdateBodyKey_6599ea3b VARCHAR(100);
  p_UpdateIDLocation_6599ea3b VARCHAR(20);
  p_DeleteAPIPath_6599ea3b TEXT;
  p_DeleteIDLocation_6599ea3b VARCHAR(20);
  p_IncrementalWatermarkField_6599ea3b VARCHAR(255);
  p_MetadataSource_6599ea3b VARCHAR(20);
  p_SupportsCreate_6599ea3b BOOLEAN;
  p_SupportsUpdate_6599ea3b BOOLEAN;
  p_SupportsDelete_6599ea3b BOOLEAN;
  p_SyncStrategy_6599ea3b VARCHAR(50);
  p_ContentHashApplicable_6599ea3b BOOLEAN;
  p_StableOrderingKey_6599ea3b VARCHAR(255);
BEGIN
  p_ID_6599ea3b := '926A420A-9DB5-46C1-9375-BC27876DF88E';
  p_IntegrationID_6599ea3b := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_6599ea3b := 'Group';
  p_DisplayName_6599ea3b := 'Group';
  p_Description_6599ea3b := 'User security groups configured in Adaptive Planning.';
  p_Category_6599ea3b := 'Security';
  p_APIPath_6599ea3b := '/api/v40#exportGroups';
  p_DefaultPageSize_6599ea3b := 100;
  p_SupportsPagination_6599ea3b := FALSE;
  p_PaginationType_6599ea3b := 'None';
  p_SupportsIncrementalSync_6599ea3b := FALSE;
  p_SupportsWrite_6599ea3b := FALSE;
  p_Sequence_6599ea3b := 17;
  p_Status_6599ea3b := 'Active';
  p_WriteMethod_6599ea3b := 'POST';
  p_DeleteMethod_6599ea3b := 'DELETE';
  p_IsCustom_6599ea3b := FALSE;
  p_MetadataSource_6599ea3b := 'Declared';
  p_SupportsCreate_6599ea3b := FALSE;
  p_SupportsUpdate_6599ea3b := FALSE;
  p_SupportsDelete_6599ea3b := FALSE;
  p_ContentHashApplicable_6599ea3b := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_6599ea3b,
    'IntegrationID', p_IntegrationID_6599ea3b,
    'Name', p_Name_6599ea3b,
    'DisplayName', p_DisplayName_6599ea3b,
    'Description', p_Description_6599ea3b,
    'Category', p_Category_6599ea3b,
    'APIPath', p_APIPath_6599ea3b,
    'ResponseDataKey', p_ResponseDataKey_6599ea3b,
    'DefaultPageSize', p_DefaultPageSize_6599ea3b,
    'SupportsPagination', p_SupportsPagination_6599ea3b,
    'PaginationType', p_PaginationType_6599ea3b,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_6599ea3b,
    'SupportsWrite', p_SupportsWrite_6599ea3b,
    'DefaultQueryParams', p_DefaultQueryParams_6599ea3b,
    'Configuration', p_Configuration_6599ea3b,
    'Sequence', p_Sequence_6599ea3b,
    'Status', p_Status_6599ea3b,
    'WriteAPIPath', p_WriteAPIPath_6599ea3b,
    'WriteMethod', p_WriteMethod_6599ea3b,
    'DeleteMethod', p_DeleteMethod_6599ea3b,
    'IsCustom', p_IsCustom_6599ea3b,
    'CreateAPIPath', p_CreateAPIPath_6599ea3b,
    'CreateMethod', p_CreateMethod_6599ea3b,
    'CreateBodyShape', p_CreateBodyShape_6599ea3b,
    'CreateBodyKey', p_CreateBodyKey_6599ea3b,
    'CreateIDLocation', p_CreateIDLocation_6599ea3b,
    'UpdateAPIPath', p_UpdateAPIPath_6599ea3b,
    'UpdateMethod', p_UpdateMethod_6599ea3b,
    'UpdateBodyShape', p_UpdateBodyShape_6599ea3b,
    'UpdateBodyKey', p_UpdateBodyKey_6599ea3b,
    'UpdateIDLocation', p_UpdateIDLocation_6599ea3b,
    'DeleteAPIPath', p_DeleteAPIPath_6599ea3b,
    'DeleteIDLocation', p_DeleteIDLocation_6599ea3b,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_6599ea3b,
    'MetadataSource', p_MetadataSource_6599ea3b,
    'SupportsCreate', p_SupportsCreate_6599ea3b,
    'SupportsUpdate', p_SupportsUpdate_6599ea3b,
    'SupportsDelete', p_SupportsDelete_6599ea3b,
    'SyncStrategy', p_SyncStrategy_6599ea3b,
    'ContentHashApplicable', p_ContentHashApplicable_6599ea3b,
    'StableOrderingKey', p_StableOrderingKey_6599ea3b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_6599ea3b, p_IntegrationID := p_IntegrationID_6599ea3b, p_Name := p_Name_6599ea3b, p_DisplayName := p_DisplayName_6599ea3b, p_Description := p_Description_6599ea3b, p_Category := p_Category_6599ea3b, p_APIPath := p_APIPath_6599ea3b, p_ResponseDataKey := p_ResponseDataKey_6599ea3b, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_6599ea3b, p_SupportsPagination := p_SupportsPagination_6599ea3b, p_PaginationType := p_PaginationType_6599ea3b, p_SupportsIncrementalSync := p_SupportsIncrementalSync_6599ea3b, p_SupportsWrite := p_SupportsWrite_6599ea3b, p_DefaultQueryParams := p_DefaultQueryParams_6599ea3b, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_6599ea3b, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_6599ea3b, p_Status := p_Status_6599ea3b, p_WriteAPIPath := p_WriteAPIPath_6599ea3b, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_6599ea3b, p_DeleteMethod := p_DeleteMethod_6599ea3b, p_IsCustom := p_IsCustom_6599ea3b, p_CreateAPIPath := p_CreateAPIPath_6599ea3b, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_6599ea3b, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_6599ea3b, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_6599ea3b, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_6599ea3b, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_6599ea3b, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_6599ea3b, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_6599ea3b, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_6599ea3b, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_6599ea3b, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_6599ea3b, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_6599ea3b, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_6599ea3b, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_6599ea3b, p_SupportsCreate := p_SupportsCreate_6599ea3b, p_SupportsUpdate := p_SupportsUpdate_6599ea3b, p_SupportsDelete := p_SupportsDelete_6599ea3b, p_SyncStrategy := p_SyncStrategy_6599ea3b, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_6599ea3b, p_StableOrderingKey := p_StableOrderingKey_6599ea3b, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_69da2bbd UUID;
  p_IntegrationID_69da2bbd UUID;
  p_Name_69da2bbd VARCHAR(255);
  p_DisplayName_69da2bbd VARCHAR(255);
  p_Description_69da2bbd TEXT;
  p_Category_69da2bbd VARCHAR(100);
  p_APIPath_69da2bbd VARCHAR(500);
  p_ResponseDataKey_69da2bbd VARCHAR(255);
  p_DefaultPageSize_69da2bbd INTEGER;
  p_SupportsPagination_69da2bbd BOOLEAN;
  p_PaginationType_69da2bbd VARCHAR(20);
  p_SupportsIncrementalSync_69da2bbd BOOLEAN;
  p_SupportsWrite_69da2bbd BOOLEAN;
  p_DefaultQueryParams_69da2bbd TEXT;
  p_Configuration_69da2bbd TEXT;
  p_Sequence_69da2bbd INTEGER;
  p_Status_69da2bbd VARCHAR(25);
  p_WriteAPIPath_69da2bbd VARCHAR(500);
  p_WriteMethod_69da2bbd VARCHAR(10);
  p_DeleteMethod_69da2bbd VARCHAR(10);
  p_IsCustom_69da2bbd BOOLEAN;
  p_CreateAPIPath_69da2bbd TEXT;
  p_CreateMethod_69da2bbd VARCHAR(20);
  p_CreateBodyShape_69da2bbd VARCHAR(50);
  p_CreateBodyKey_69da2bbd VARCHAR(100);
  p_CreateIDLocation_69da2bbd VARCHAR(20);
  p_UpdateAPIPath_69da2bbd TEXT;
  p_UpdateMethod_69da2bbd VARCHAR(20);
  p_UpdateBodyShape_69da2bbd VARCHAR(50);
  p_UpdateBodyKey_69da2bbd VARCHAR(100);
  p_UpdateIDLocation_69da2bbd VARCHAR(20);
  p_DeleteAPIPath_69da2bbd TEXT;
  p_DeleteIDLocation_69da2bbd VARCHAR(20);
  p_IncrementalWatermarkField_69da2bbd VARCHAR(255);
  p_MetadataSource_69da2bbd VARCHAR(20);
  p_SupportsCreate_69da2bbd BOOLEAN;
  p_SupportsUpdate_69da2bbd BOOLEAN;
  p_SupportsDelete_69da2bbd BOOLEAN;
  p_SyncStrategy_69da2bbd VARCHAR(50);
  p_ContentHashApplicable_69da2bbd BOOLEAN;
  p_StableOrderingKey_69da2bbd VARCHAR(255);
BEGIN
  p_ID_69da2bbd := '37FA01C7-C3EC-4651-9BCF-C91B8B196993';
  p_IntegrationID_69da2bbd := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_69da2bbd := 'PermissionSet';
  p_DisplayName_69da2bbd := 'Permission Set';
  p_Description_69da2bbd := 'Permission sets defined for access control in Adaptive Planning.';
  p_Category_69da2bbd := 'Security';
  p_APIPath_69da2bbd := '/api/v40#exportPermissionSets';
  p_DefaultPageSize_69da2bbd := 100;
  p_SupportsPagination_69da2bbd := FALSE;
  p_PaginationType_69da2bbd := 'None';
  p_SupportsIncrementalSync_69da2bbd := FALSE;
  p_SupportsWrite_69da2bbd := FALSE;
  p_Sequence_69da2bbd := 18;
  p_Status_69da2bbd := 'Active';
  p_WriteMethod_69da2bbd := 'POST';
  p_DeleteMethod_69da2bbd := 'DELETE';
  p_IsCustom_69da2bbd := FALSE;
  p_MetadataSource_69da2bbd := 'Declared';
  p_SupportsCreate_69da2bbd := FALSE;
  p_SupportsUpdate_69da2bbd := FALSE;
  p_SupportsDelete_69da2bbd := FALSE;
  p_ContentHashApplicable_69da2bbd := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_69da2bbd,
    'IntegrationID', p_IntegrationID_69da2bbd,
    'Name', p_Name_69da2bbd,
    'DisplayName', p_DisplayName_69da2bbd,
    'Description', p_Description_69da2bbd,
    'Category', p_Category_69da2bbd,
    'APIPath', p_APIPath_69da2bbd,
    'ResponseDataKey', p_ResponseDataKey_69da2bbd,
    'DefaultPageSize', p_DefaultPageSize_69da2bbd,
    'SupportsPagination', p_SupportsPagination_69da2bbd,
    'PaginationType', p_PaginationType_69da2bbd,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_69da2bbd,
    'SupportsWrite', p_SupportsWrite_69da2bbd,
    'DefaultQueryParams', p_DefaultQueryParams_69da2bbd,
    'Configuration', p_Configuration_69da2bbd,
    'Sequence', p_Sequence_69da2bbd,
    'Status', p_Status_69da2bbd,
    'WriteAPIPath', p_WriteAPIPath_69da2bbd,
    'WriteMethod', p_WriteMethod_69da2bbd,
    'DeleteMethod', p_DeleteMethod_69da2bbd,
    'IsCustom', p_IsCustom_69da2bbd,
    'CreateAPIPath', p_CreateAPIPath_69da2bbd,
    'CreateMethod', p_CreateMethod_69da2bbd,
    'CreateBodyShape', p_CreateBodyShape_69da2bbd,
    'CreateBodyKey', p_CreateBodyKey_69da2bbd,
    'CreateIDLocation', p_CreateIDLocation_69da2bbd,
    'UpdateAPIPath', p_UpdateAPIPath_69da2bbd,
    'UpdateMethod', p_UpdateMethod_69da2bbd,
    'UpdateBodyShape', p_UpdateBodyShape_69da2bbd,
    'UpdateBodyKey', p_UpdateBodyKey_69da2bbd,
    'UpdateIDLocation', p_UpdateIDLocation_69da2bbd,
    'DeleteAPIPath', p_DeleteAPIPath_69da2bbd,
    'DeleteIDLocation', p_DeleteIDLocation_69da2bbd,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_69da2bbd,
    'MetadataSource', p_MetadataSource_69da2bbd,
    'SupportsCreate', p_SupportsCreate_69da2bbd,
    'SupportsUpdate', p_SupportsUpdate_69da2bbd,
    'SupportsDelete', p_SupportsDelete_69da2bbd,
    'SyncStrategy', p_SyncStrategy_69da2bbd,
    'ContentHashApplicable', p_ContentHashApplicable_69da2bbd,
    'StableOrderingKey', p_StableOrderingKey_69da2bbd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_69da2bbd, p_IntegrationID := p_IntegrationID_69da2bbd, p_Name := p_Name_69da2bbd, p_DisplayName := p_DisplayName_69da2bbd, p_Description := p_Description_69da2bbd, p_Category := p_Category_69da2bbd, p_APIPath := p_APIPath_69da2bbd, p_ResponseDataKey := p_ResponseDataKey_69da2bbd, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_69da2bbd, p_SupportsPagination := p_SupportsPagination_69da2bbd, p_PaginationType := p_PaginationType_69da2bbd, p_SupportsIncrementalSync := p_SupportsIncrementalSync_69da2bbd, p_SupportsWrite := p_SupportsWrite_69da2bbd, p_DefaultQueryParams := p_DefaultQueryParams_69da2bbd, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_69da2bbd, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_69da2bbd, p_Status := p_Status_69da2bbd, p_WriteAPIPath := p_WriteAPIPath_69da2bbd, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_69da2bbd, p_DeleteMethod := p_DeleteMethod_69da2bbd, p_IsCustom := p_IsCustom_69da2bbd, p_CreateAPIPath := p_CreateAPIPath_69da2bbd, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_69da2bbd, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_69da2bbd, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_69da2bbd, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_69da2bbd, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_69da2bbd, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_69da2bbd, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_69da2bbd, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_69da2bbd, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_69da2bbd, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_69da2bbd, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_69da2bbd, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_69da2bbd, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_69da2bbd, p_SupportsCreate := p_SupportsCreate_69da2bbd, p_SupportsUpdate := p_SupportsUpdate_69da2bbd, p_SupportsDelete := p_SupportsDelete_69da2bbd, p_SyncStrategy := p_SyncStrategy_69da2bbd, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_69da2bbd, p_StableOrderingKey := p_StableOrderingKey_69da2bbd, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_555586c3 UUID;
  p_IntegrationID_555586c3 UUID;
  p_Name_555586c3 VARCHAR(255);
  p_DisplayName_555586c3 VARCHAR(255);
  p_Description_555586c3 TEXT;
  p_Category_555586c3 VARCHAR(100);
  p_APIPath_555586c3 VARCHAR(500);
  p_ResponseDataKey_555586c3 VARCHAR(255);
  p_DefaultPageSize_555586c3 INTEGER;
  p_SupportsPagination_555586c3 BOOLEAN;
  p_PaginationType_555586c3 VARCHAR(20);
  p_SupportsIncrementalSync_555586c3 BOOLEAN;
  p_SupportsWrite_555586c3 BOOLEAN;
  p_DefaultQueryParams_555586c3 TEXT;
  p_Configuration_555586c3 TEXT;
  p_Sequence_555586c3 INTEGER;
  p_Status_555586c3 VARCHAR(25);
  p_WriteAPIPath_555586c3 VARCHAR(500);
  p_WriteMethod_555586c3 VARCHAR(10);
  p_DeleteMethod_555586c3 VARCHAR(10);
  p_IsCustom_555586c3 BOOLEAN;
  p_CreateAPIPath_555586c3 TEXT;
  p_CreateMethod_555586c3 VARCHAR(20);
  p_CreateBodyShape_555586c3 VARCHAR(50);
  p_CreateBodyKey_555586c3 VARCHAR(100);
  p_CreateIDLocation_555586c3 VARCHAR(20);
  p_UpdateAPIPath_555586c3 TEXT;
  p_UpdateMethod_555586c3 VARCHAR(20);
  p_UpdateBodyShape_555586c3 VARCHAR(50);
  p_UpdateBodyKey_555586c3 VARCHAR(100);
  p_UpdateIDLocation_555586c3 VARCHAR(20);
  p_DeleteAPIPath_555586c3 TEXT;
  p_DeleteIDLocation_555586c3 VARCHAR(20);
  p_IncrementalWatermarkField_555586c3 VARCHAR(255);
  p_MetadataSource_555586c3 VARCHAR(20);
  p_SupportsCreate_555586c3 BOOLEAN;
  p_SupportsUpdate_555586c3 BOOLEAN;
  p_SupportsDelete_555586c3 BOOLEAN;
  p_SyncStrategy_555586c3 VARCHAR(50);
  p_ContentHashApplicable_555586c3 BOOLEAN;
  p_StableOrderingKey_555586c3 VARCHAR(255);
BEGIN
  p_ID_555586c3 := '2CD00694-C136-4402-B780-7E7796F15538';
  p_IntegrationID_555586c3 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_555586c3 := 'User';
  p_DisplayName_555586c3 := 'User';
  p_Description_555586c3 := 'Adaptive Planning user accounts (requires User Admin permission).';
  p_Category_555586c3 := 'Security';
  p_APIPath_555586c3 := '/api/v40#exportUsers';
  p_DefaultPageSize_555586c3 := 100;
  p_SupportsPagination_555586c3 := FALSE;
  p_PaginationType_555586c3 := 'None';
  p_SupportsIncrementalSync_555586c3 := FALSE;
  p_SupportsWrite_555586c3 := FALSE;
  p_Sequence_555586c3 := 19;
  p_Status_555586c3 := 'Active';
  p_WriteMethod_555586c3 := 'POST';
  p_DeleteMethod_555586c3 := 'DELETE';
  p_IsCustom_555586c3 := FALSE;
  p_MetadataSource_555586c3 := 'Declared';
  p_SupportsCreate_555586c3 := FALSE;
  p_SupportsUpdate_555586c3 := FALSE;
  p_SupportsDelete_555586c3 := FALSE;
  p_ContentHashApplicable_555586c3 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_555586c3,
    'IntegrationID', p_IntegrationID_555586c3,
    'Name', p_Name_555586c3,
    'DisplayName', p_DisplayName_555586c3,
    'Description', p_Description_555586c3,
    'Category', p_Category_555586c3,
    'APIPath', p_APIPath_555586c3,
    'ResponseDataKey', p_ResponseDataKey_555586c3,
    'DefaultPageSize', p_DefaultPageSize_555586c3,
    'SupportsPagination', p_SupportsPagination_555586c3,
    'PaginationType', p_PaginationType_555586c3,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_555586c3,
    'SupportsWrite', p_SupportsWrite_555586c3,
    'DefaultQueryParams', p_DefaultQueryParams_555586c3,
    'Configuration', p_Configuration_555586c3,
    'Sequence', p_Sequence_555586c3,
    'Status', p_Status_555586c3,
    'WriteAPIPath', p_WriteAPIPath_555586c3,
    'WriteMethod', p_WriteMethod_555586c3,
    'DeleteMethod', p_DeleteMethod_555586c3,
    'IsCustom', p_IsCustom_555586c3,
    'CreateAPIPath', p_CreateAPIPath_555586c3,
    'CreateMethod', p_CreateMethod_555586c3,
    'CreateBodyShape', p_CreateBodyShape_555586c3,
    'CreateBodyKey', p_CreateBodyKey_555586c3,
    'CreateIDLocation', p_CreateIDLocation_555586c3,
    'UpdateAPIPath', p_UpdateAPIPath_555586c3,
    'UpdateMethod', p_UpdateMethod_555586c3,
    'UpdateBodyShape', p_UpdateBodyShape_555586c3,
    'UpdateBodyKey', p_UpdateBodyKey_555586c3,
    'UpdateIDLocation', p_UpdateIDLocation_555586c3,
    'DeleteAPIPath', p_DeleteAPIPath_555586c3,
    'DeleteIDLocation', p_DeleteIDLocation_555586c3,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_555586c3,
    'MetadataSource', p_MetadataSource_555586c3,
    'SupportsCreate', p_SupportsCreate_555586c3,
    'SupportsUpdate', p_SupportsUpdate_555586c3,
    'SupportsDelete', p_SupportsDelete_555586c3,
    'SyncStrategy', p_SyncStrategy_555586c3,
    'ContentHashApplicable', p_ContentHashApplicable_555586c3,
    'StableOrderingKey', p_StableOrderingKey_555586c3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_555586c3, p_IntegrationID := p_IntegrationID_555586c3, p_Name := p_Name_555586c3, p_DisplayName := p_DisplayName_555586c3, p_Description := p_Description_555586c3, p_Category := p_Category_555586c3, p_APIPath := p_APIPath_555586c3, p_ResponseDataKey := p_ResponseDataKey_555586c3, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_555586c3, p_SupportsPagination := p_SupportsPagination_555586c3, p_PaginationType := p_PaginationType_555586c3, p_SupportsIncrementalSync := p_SupportsIncrementalSync_555586c3, p_SupportsWrite := p_SupportsWrite_555586c3, p_DefaultQueryParams := p_DefaultQueryParams_555586c3, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_555586c3, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_555586c3, p_Status := p_Status_555586c3, p_WriteAPIPath := p_WriteAPIPath_555586c3, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_555586c3, p_DeleteMethod := p_DeleteMethod_555586c3, p_IsCustom := p_IsCustom_555586c3, p_CreateAPIPath := p_CreateAPIPath_555586c3, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_555586c3, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_555586c3, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_555586c3, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_555586c3, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_555586c3, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_555586c3, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_555586c3, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_555586c3, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_555586c3, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_555586c3, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_555586c3, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_555586c3, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_555586c3, p_SupportsCreate := p_SupportsCreate_555586c3, p_SupportsUpdate := p_SupportsUpdate_555586c3, p_SupportsDelete := p_SupportsDelete_555586c3, p_SyncStrategy := p_SyncStrategy_555586c3, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_555586c3, p_StableOrderingKey := p_StableOrderingKey_555586c3, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_d7f3e033 UUID;
  p_IntegrationID_d7f3e033 UUID;
  p_Name_d7f3e033 VARCHAR(255);
  p_DisplayName_d7f3e033 VARCHAR(255);
  p_Description_d7f3e033 TEXT;
  p_Category_d7f3e033 VARCHAR(100);
  p_APIPath_d7f3e033 VARCHAR(500);
  p_ResponseDataKey_d7f3e033 VARCHAR(255);
  p_DefaultPageSize_d7f3e033 INTEGER;
  p_SupportsPagination_d7f3e033 BOOLEAN;
  p_PaginationType_d7f3e033 VARCHAR(20);
  p_SupportsIncrementalSync_d7f3e033 BOOLEAN;
  p_SupportsWrite_d7f3e033 BOOLEAN;
  p_DefaultQueryParams_d7f3e033 TEXT;
  p_Configuration_d7f3e033 TEXT;
  p_Sequence_d7f3e033 INTEGER;
  p_Status_d7f3e033 VARCHAR(25);
  p_WriteAPIPath_d7f3e033 VARCHAR(500);
  p_WriteMethod_d7f3e033 VARCHAR(10);
  p_DeleteMethod_d7f3e033 VARCHAR(10);
  p_IsCustom_d7f3e033 BOOLEAN;
  p_CreateAPIPath_d7f3e033 TEXT;
  p_CreateMethod_d7f3e033 VARCHAR(20);
  p_CreateBodyShape_d7f3e033 VARCHAR(50);
  p_CreateBodyKey_d7f3e033 VARCHAR(100);
  p_CreateIDLocation_d7f3e033 VARCHAR(20);
  p_UpdateAPIPath_d7f3e033 TEXT;
  p_UpdateMethod_d7f3e033 VARCHAR(20);
  p_UpdateBodyShape_d7f3e033 VARCHAR(50);
  p_UpdateBodyKey_d7f3e033 VARCHAR(100);
  p_UpdateIDLocation_d7f3e033 VARCHAR(20);
  p_DeleteAPIPath_d7f3e033 TEXT;
  p_DeleteIDLocation_d7f3e033 VARCHAR(20);
  p_IncrementalWatermarkField_d7f3e033 VARCHAR(255);
  p_MetadataSource_d7f3e033 VARCHAR(20);
  p_SupportsCreate_d7f3e033 BOOLEAN;
  p_SupportsUpdate_d7f3e033 BOOLEAN;
  p_SupportsDelete_d7f3e033 BOOLEAN;
  p_SyncStrategy_d7f3e033 VARCHAR(50);
  p_ContentHashApplicable_d7f3e033 BOOLEAN;
  p_StableOrderingKey_d7f3e033 VARCHAR(255);
BEGIN
  p_ID_d7f3e033 := '6DFCF332-90FD-4BB6-82AD-D315EFC50B28';
  p_IntegrationID_d7f3e033 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_d7f3e033 := 'Sheet';
  p_DisplayName_d7f3e033 := 'Sheet';
  p_Description_d7f3e033 := 'Standard, cube, modeled, and HTML sheets (requires sheet export permission).';
  p_Category_d7f3e033 := 'Planning Structure';
  p_APIPath_d7f3e033 := '/api/v40#exportSheets';
  p_DefaultPageSize_d7f3e033 := 100;
  p_SupportsPagination_d7f3e033 := FALSE;
  p_PaginationType_d7f3e033 := 'None';
  p_SupportsIncrementalSync_d7f3e033 := FALSE;
  p_SupportsWrite_d7f3e033 := FALSE;
  p_Sequence_d7f3e033 := 20;
  p_Status_d7f3e033 := 'Active';
  p_WriteMethod_d7f3e033 := 'POST';
  p_DeleteMethod_d7f3e033 := 'DELETE';
  p_IsCustom_d7f3e033 := FALSE;
  p_MetadataSource_d7f3e033 := 'Declared';
  p_SupportsCreate_d7f3e033 := FALSE;
  p_SupportsUpdate_d7f3e033 := FALSE;
  p_SupportsDelete_d7f3e033 := FALSE;
  p_ContentHashApplicable_d7f3e033 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_d7f3e033,
    'IntegrationID', p_IntegrationID_d7f3e033,
    'Name', p_Name_d7f3e033,
    'DisplayName', p_DisplayName_d7f3e033,
    'Description', p_Description_d7f3e033,
    'Category', p_Category_d7f3e033,
    'APIPath', p_APIPath_d7f3e033,
    'ResponseDataKey', p_ResponseDataKey_d7f3e033,
    'DefaultPageSize', p_DefaultPageSize_d7f3e033,
    'SupportsPagination', p_SupportsPagination_d7f3e033,
    'PaginationType', p_PaginationType_d7f3e033,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_d7f3e033,
    'SupportsWrite', p_SupportsWrite_d7f3e033,
    'DefaultQueryParams', p_DefaultQueryParams_d7f3e033,
    'Configuration', p_Configuration_d7f3e033,
    'Sequence', p_Sequence_d7f3e033,
    'Status', p_Status_d7f3e033,
    'WriteAPIPath', p_WriteAPIPath_d7f3e033,
    'WriteMethod', p_WriteMethod_d7f3e033,
    'DeleteMethod', p_DeleteMethod_d7f3e033,
    'IsCustom', p_IsCustom_d7f3e033,
    'CreateAPIPath', p_CreateAPIPath_d7f3e033,
    'CreateMethod', p_CreateMethod_d7f3e033,
    'CreateBodyShape', p_CreateBodyShape_d7f3e033,
    'CreateBodyKey', p_CreateBodyKey_d7f3e033,
    'CreateIDLocation', p_CreateIDLocation_d7f3e033,
    'UpdateAPIPath', p_UpdateAPIPath_d7f3e033,
    'UpdateMethod', p_UpdateMethod_d7f3e033,
    'UpdateBodyShape', p_UpdateBodyShape_d7f3e033,
    'UpdateBodyKey', p_UpdateBodyKey_d7f3e033,
    'UpdateIDLocation', p_UpdateIDLocation_d7f3e033,
    'DeleteAPIPath', p_DeleteAPIPath_d7f3e033,
    'DeleteIDLocation', p_DeleteIDLocation_d7f3e033,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_d7f3e033,
    'MetadataSource', p_MetadataSource_d7f3e033,
    'SupportsCreate', p_SupportsCreate_d7f3e033,
    'SupportsUpdate', p_SupportsUpdate_d7f3e033,
    'SupportsDelete', p_SupportsDelete_d7f3e033,
    'SyncStrategy', p_SyncStrategy_d7f3e033,
    'ContentHashApplicable', p_ContentHashApplicable_d7f3e033,
    'StableOrderingKey', p_StableOrderingKey_d7f3e033
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_d7f3e033, p_IntegrationID := p_IntegrationID_d7f3e033, p_Name := p_Name_d7f3e033, p_DisplayName := p_DisplayName_d7f3e033, p_Description := p_Description_d7f3e033, p_Category := p_Category_d7f3e033, p_APIPath := p_APIPath_d7f3e033, p_ResponseDataKey := p_ResponseDataKey_d7f3e033, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_d7f3e033, p_SupportsPagination := p_SupportsPagination_d7f3e033, p_PaginationType := p_PaginationType_d7f3e033, p_SupportsIncrementalSync := p_SupportsIncrementalSync_d7f3e033, p_SupportsWrite := p_SupportsWrite_d7f3e033, p_DefaultQueryParams := p_DefaultQueryParams_d7f3e033, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_d7f3e033, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_d7f3e033, p_Status := p_Status_d7f3e033, p_WriteAPIPath := p_WriteAPIPath_d7f3e033, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_d7f3e033, p_DeleteMethod := p_DeleteMethod_d7f3e033, p_IsCustom := p_IsCustom_d7f3e033, p_CreateAPIPath := p_CreateAPIPath_d7f3e033, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_d7f3e033, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_d7f3e033, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_d7f3e033, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_d7f3e033, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_d7f3e033, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_d7f3e033, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_d7f3e033, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_d7f3e033, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_d7f3e033, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_d7f3e033, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_d7f3e033, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_d7f3e033, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_d7f3e033, p_SupportsCreate := p_SupportsCreate_d7f3e033, p_SupportsUpdate := p_SupportsUpdate_d7f3e033, p_SupportsDelete := p_SupportsDelete_d7f3e033, p_SyncStrategy := p_SyncStrategy_d7f3e033, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_d7f3e033, p_StableOrderingKey := p_StableOrderingKey_d7f3e033, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_c7c8dc86 UUID;
  p_IntegrationID_c7c8dc86 UUID;
  p_Name_c7c8dc86 VARCHAR(255);
  p_DisplayName_c7c8dc86 VARCHAR(255);
  p_Description_c7c8dc86 TEXT;
  p_Category_c7c8dc86 VARCHAR(100);
  p_APIPath_c7c8dc86 VARCHAR(500);
  p_ResponseDataKey_c7c8dc86 VARCHAR(255);
  p_DefaultPageSize_c7c8dc86 INTEGER;
  p_SupportsPagination_c7c8dc86 BOOLEAN;
  p_PaginationType_c7c8dc86 VARCHAR(20);
  p_SupportsIncrementalSync_c7c8dc86 BOOLEAN;
  p_SupportsWrite_c7c8dc86 BOOLEAN;
  p_DefaultQueryParams_c7c8dc86 TEXT;
  p_Configuration_c7c8dc86 TEXT;
  p_Sequence_c7c8dc86 INTEGER;
  p_Status_c7c8dc86 VARCHAR(25);
  p_WriteAPIPath_c7c8dc86 VARCHAR(500);
  p_WriteMethod_c7c8dc86 VARCHAR(10);
  p_DeleteMethod_c7c8dc86 VARCHAR(10);
  p_IsCustom_c7c8dc86 BOOLEAN;
  p_CreateAPIPath_c7c8dc86 TEXT;
  p_CreateMethod_c7c8dc86 VARCHAR(20);
  p_CreateBodyShape_c7c8dc86 VARCHAR(50);
  p_CreateBodyKey_c7c8dc86 VARCHAR(100);
  p_CreateIDLocation_c7c8dc86 VARCHAR(20);
  p_UpdateAPIPath_c7c8dc86 TEXT;
  p_UpdateMethod_c7c8dc86 VARCHAR(20);
  p_UpdateBodyShape_c7c8dc86 VARCHAR(50);
  p_UpdateBodyKey_c7c8dc86 VARCHAR(100);
  p_UpdateIDLocation_c7c8dc86 VARCHAR(20);
  p_DeleteAPIPath_c7c8dc86 TEXT;
  p_DeleteIDLocation_c7c8dc86 VARCHAR(20);
  p_IncrementalWatermarkField_c7c8dc86 VARCHAR(255);
  p_MetadataSource_c7c8dc86 VARCHAR(20);
  p_SupportsCreate_c7c8dc86 BOOLEAN;
  p_SupportsUpdate_c7c8dc86 BOOLEAN;
  p_SupportsDelete_c7c8dc86 BOOLEAN;
  p_SyncStrategy_c7c8dc86 VARCHAR(50);
  p_ContentHashApplicable_c7c8dc86 BOOLEAN;
  p_StableOrderingKey_c7c8dc86 VARCHAR(255);
BEGIN
  p_ID_c7c8dc86 := 'FACA78F6-2ECD-404B-8161-9534D4A24676';
  p_IntegrationID_c7c8dc86 := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_c7c8dc86 := 'TransactionDefinition';
  p_DisplayName_c7c8dc86 := 'Transaction Definition';
  p_Description_c7c8dc86 := 'Configured transaction sheet definitions (requires IMP or MANAGE_TX permission).';
  p_Category_c7c8dc86 := 'Planning Structure';
  p_APIPath_c7c8dc86 := '/api/v40#exportTransactionDefinition';
  p_DefaultPageSize_c7c8dc86 := 100;
  p_SupportsPagination_c7c8dc86 := FALSE;
  p_PaginationType_c7c8dc86 := 'None';
  p_SupportsIncrementalSync_c7c8dc86 := FALSE;
  p_SupportsWrite_c7c8dc86 := FALSE;
  p_Sequence_c7c8dc86 := 21;
  p_Status_c7c8dc86 := 'Active';
  p_WriteMethod_c7c8dc86 := 'POST';
  p_DeleteMethod_c7c8dc86 := 'DELETE';
  p_IsCustom_c7c8dc86 := FALSE;
  p_MetadataSource_c7c8dc86 := 'Declared';
  p_SupportsCreate_c7c8dc86 := FALSE;
  p_SupportsUpdate_c7c8dc86 := FALSE;
  p_SupportsDelete_c7c8dc86 := FALSE;
  p_ContentHashApplicable_c7c8dc86 := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_c7c8dc86,
    'IntegrationID', p_IntegrationID_c7c8dc86,
    'Name', p_Name_c7c8dc86,
    'DisplayName', p_DisplayName_c7c8dc86,
    'Description', p_Description_c7c8dc86,
    'Category', p_Category_c7c8dc86,
    'APIPath', p_APIPath_c7c8dc86,
    'ResponseDataKey', p_ResponseDataKey_c7c8dc86,
    'DefaultPageSize', p_DefaultPageSize_c7c8dc86,
    'SupportsPagination', p_SupportsPagination_c7c8dc86,
    'PaginationType', p_PaginationType_c7c8dc86,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_c7c8dc86,
    'SupportsWrite', p_SupportsWrite_c7c8dc86,
    'DefaultQueryParams', p_DefaultQueryParams_c7c8dc86,
    'Configuration', p_Configuration_c7c8dc86,
    'Sequence', p_Sequence_c7c8dc86,
    'Status', p_Status_c7c8dc86,
    'WriteAPIPath', p_WriteAPIPath_c7c8dc86,
    'WriteMethod', p_WriteMethod_c7c8dc86,
    'DeleteMethod', p_DeleteMethod_c7c8dc86,
    'IsCustom', p_IsCustom_c7c8dc86,
    'CreateAPIPath', p_CreateAPIPath_c7c8dc86,
    'CreateMethod', p_CreateMethod_c7c8dc86,
    'CreateBodyShape', p_CreateBodyShape_c7c8dc86,
    'CreateBodyKey', p_CreateBodyKey_c7c8dc86,
    'CreateIDLocation', p_CreateIDLocation_c7c8dc86,
    'UpdateAPIPath', p_UpdateAPIPath_c7c8dc86,
    'UpdateMethod', p_UpdateMethod_c7c8dc86,
    'UpdateBodyShape', p_UpdateBodyShape_c7c8dc86,
    'UpdateBodyKey', p_UpdateBodyKey_c7c8dc86,
    'UpdateIDLocation', p_UpdateIDLocation_c7c8dc86,
    'DeleteAPIPath', p_DeleteAPIPath_c7c8dc86,
    'DeleteIDLocation', p_DeleteIDLocation_c7c8dc86,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_c7c8dc86,
    'MetadataSource', p_MetadataSource_c7c8dc86,
    'SupportsCreate', p_SupportsCreate_c7c8dc86,
    'SupportsUpdate', p_SupportsUpdate_c7c8dc86,
    'SupportsDelete', p_SupportsDelete_c7c8dc86,
    'SyncStrategy', p_SyncStrategy_c7c8dc86,
    'ContentHashApplicable', p_ContentHashApplicable_c7c8dc86,
    'StableOrderingKey', p_StableOrderingKey_c7c8dc86
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_c7c8dc86, p_IntegrationID := p_IntegrationID_c7c8dc86, p_Name := p_Name_c7c8dc86, p_DisplayName := p_DisplayName_c7c8dc86, p_Description := p_Description_c7c8dc86, p_Category := p_Category_c7c8dc86, p_APIPath := p_APIPath_c7c8dc86, p_ResponseDataKey := p_ResponseDataKey_c7c8dc86, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_c7c8dc86, p_SupportsPagination := p_SupportsPagination_c7c8dc86, p_PaginationType := p_PaginationType_c7c8dc86, p_SupportsIncrementalSync := p_SupportsIncrementalSync_c7c8dc86, p_SupportsWrite := p_SupportsWrite_c7c8dc86, p_DefaultQueryParams := p_DefaultQueryParams_c7c8dc86, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_c7c8dc86, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_c7c8dc86, p_Status := p_Status_c7c8dc86, p_WriteAPIPath := p_WriteAPIPath_c7c8dc86, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_c7c8dc86, p_DeleteMethod := p_DeleteMethod_c7c8dc86, p_IsCustom := p_IsCustom_c7c8dc86, p_CreateAPIPath := p_CreateAPIPath_c7c8dc86, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_c7c8dc86, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_c7c8dc86, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_c7c8dc86, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_c7c8dc86, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_c7c8dc86, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_c7c8dc86, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_c7c8dc86, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_c7c8dc86, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_c7c8dc86, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_c7c8dc86, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_c7c8dc86, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_c7c8dc86, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_c7c8dc86, p_SupportsCreate := p_SupportsCreate_c7c8dc86, p_SupportsUpdate := p_SupportsUpdate_c7c8dc86, p_SupportsDelete := p_SupportsDelete_c7c8dc86, p_SyncStrategy := p_SyncStrategy_c7c8dc86, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_c7c8dc86, p_StableOrderingKey := p_StableOrderingKey_c7c8dc86, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Objects (core SP call only)
DO $mj$
DECLARE
  p_ID_eda81a3c UUID;
  p_IntegrationID_eda81a3c UUID;
  p_Name_eda81a3c VARCHAR(255);
  p_DisplayName_eda81a3c VARCHAR(255);
  p_Description_eda81a3c TEXT;
  p_Category_eda81a3c VARCHAR(100);
  p_APIPath_eda81a3c VARCHAR(500);
  p_ResponseDataKey_eda81a3c VARCHAR(255);
  p_DefaultPageSize_eda81a3c INTEGER;
  p_SupportsPagination_eda81a3c BOOLEAN;
  p_PaginationType_eda81a3c VARCHAR(20);
  p_SupportsIncrementalSync_eda81a3c BOOLEAN;
  p_SupportsWrite_eda81a3c BOOLEAN;
  p_DefaultQueryParams_eda81a3c TEXT;
  p_Configuration_eda81a3c TEXT;
  p_Sequence_eda81a3c INTEGER;
  p_Status_eda81a3c VARCHAR(25);
  p_WriteAPIPath_eda81a3c VARCHAR(500);
  p_WriteMethod_eda81a3c VARCHAR(10);
  p_DeleteMethod_eda81a3c VARCHAR(10);
  p_IsCustom_eda81a3c BOOLEAN;
  p_CreateAPIPath_eda81a3c TEXT;
  p_CreateMethod_eda81a3c VARCHAR(20);
  p_CreateBodyShape_eda81a3c VARCHAR(50);
  p_CreateBodyKey_eda81a3c VARCHAR(100);
  p_CreateIDLocation_eda81a3c VARCHAR(20);
  p_UpdateAPIPath_eda81a3c TEXT;
  p_UpdateMethod_eda81a3c VARCHAR(20);
  p_UpdateBodyShape_eda81a3c VARCHAR(50);
  p_UpdateBodyKey_eda81a3c VARCHAR(100);
  p_UpdateIDLocation_eda81a3c VARCHAR(20);
  p_DeleteAPIPath_eda81a3c TEXT;
  p_DeleteIDLocation_eda81a3c VARCHAR(20);
  p_IncrementalWatermarkField_eda81a3c VARCHAR(255);
  p_MetadataSource_eda81a3c VARCHAR(20);
  p_SupportsCreate_eda81a3c BOOLEAN;
  p_SupportsUpdate_eda81a3c BOOLEAN;
  p_SupportsDelete_eda81a3c BOOLEAN;
  p_SyncStrategy_eda81a3c VARCHAR(50);
  p_ContentHashApplicable_eda81a3c BOOLEAN;
  p_StableOrderingKey_eda81a3c VARCHAR(255);
BEGIN
  p_ID_eda81a3c := 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F';
  p_IntegrationID_eda81a3c := 'B7C3E41F-6D82-4A95-9E14-2F8A6C5D3B90';
  p_Name_eda81a3c := 'AccountData';
  p_DisplayName_eda81a3c := 'Account Data';
  p_Description_eda81a3c := 'Raw exportData CSV rows across versions (default: all non-virtual versions) with period columns preserved as returned.';
  p_Category_eda81a3c := 'Financial Data';
  p_APIPath_eda81a3c := '/api/v40#exportData';
  p_DefaultPageSize_eda81a3c := 100;
  p_SupportsPagination_eda81a3c := TRUE;
  p_PaginationType_eda81a3c := 'Cursor';
  p_SupportsIncrementalSync_eda81a3c := FALSE;
  p_SupportsWrite_eda81a3c := FALSE;
  p_Sequence_eda81a3c := 22;
  p_Status_eda81a3c := 'Active';
  p_WriteMethod_eda81a3c := 'POST';
  p_DeleteMethod_eda81a3c := 'DELETE';
  p_IsCustom_eda81a3c := FALSE;
  p_MetadataSource_eda81a3c := 'Declared';
  p_SupportsCreate_eda81a3c := FALSE;
  p_SupportsUpdate_eda81a3c := FALSE;
  p_SupportsDelete_eda81a3c := FALSE;
  p_ContentHashApplicable_eda81a3c := TRUE;
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObject' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObject"(p_data := jsonb_build_object(
    'ID', p_ID_eda81a3c,
    'IntegrationID', p_IntegrationID_eda81a3c,
    'Name', p_Name_eda81a3c,
    'DisplayName', p_DisplayName_eda81a3c,
    'Description', p_Description_eda81a3c,
    'Category', p_Category_eda81a3c,
    'APIPath', p_APIPath_eda81a3c,
    'ResponseDataKey', p_ResponseDataKey_eda81a3c,
    'DefaultPageSize', p_DefaultPageSize_eda81a3c,
    'SupportsPagination', p_SupportsPagination_eda81a3c,
    'PaginationType', p_PaginationType_eda81a3c,
    'SupportsIncrementalSync', p_SupportsIncrementalSync_eda81a3c,
    'SupportsWrite', p_SupportsWrite_eda81a3c,
    'DefaultQueryParams', p_DefaultQueryParams_eda81a3c,
    'Configuration', p_Configuration_eda81a3c,
    'Sequence', p_Sequence_eda81a3c,
    'Status', p_Status_eda81a3c,
    'WriteAPIPath', p_WriteAPIPath_eda81a3c,
    'WriteMethod', p_WriteMethod_eda81a3c,
    'DeleteMethod', p_DeleteMethod_eda81a3c,
    'IsCustom', p_IsCustom_eda81a3c,
    'CreateAPIPath', p_CreateAPIPath_eda81a3c,
    'CreateMethod', p_CreateMethod_eda81a3c,
    'CreateBodyShape', p_CreateBodyShape_eda81a3c,
    'CreateBodyKey', p_CreateBodyKey_eda81a3c,
    'CreateIDLocation', p_CreateIDLocation_eda81a3c,
    'UpdateAPIPath', p_UpdateAPIPath_eda81a3c,
    'UpdateMethod', p_UpdateMethod_eda81a3c,
    'UpdateBodyShape', p_UpdateBodyShape_eda81a3c,
    'UpdateBodyKey', p_UpdateBodyKey_eda81a3c,
    'UpdateIDLocation', p_UpdateIDLocation_eda81a3c,
    'DeleteAPIPath', p_DeleteAPIPath_eda81a3c,
    'DeleteIDLocation', p_DeleteIDLocation_eda81a3c,
    'IncrementalWatermarkField', p_IncrementalWatermarkField_eda81a3c,
    'MetadataSource', p_MetadataSource_eda81a3c,
    'SupportsCreate', p_SupportsCreate_eda81a3c,
    'SupportsUpdate', p_SupportsUpdate_eda81a3c,
    'SupportsDelete', p_SupportsDelete_eda81a3c,
    'SyncStrategy', p_SyncStrategy_eda81a3c,
    'ContentHashApplicable', p_ContentHashApplicable_eda81a3c,
    'StableOrderingKey', p_StableOrderingKey_eda81a3c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObject"(p_ID := p_ID_eda81a3c, p_IntegrationID := p_IntegrationID_eda81a3c, p_Name := p_Name_eda81a3c, p_DisplayName := p_DisplayName_eda81a3c, p_Description := p_Description_eda81a3c, p_Category := p_Category_eda81a3c, p_APIPath := p_APIPath_eda81a3c, p_ResponseDataKey := p_ResponseDataKey_eda81a3c, p_ResponseDataKey_Clear := TRUE, p_DefaultPageSize := p_DefaultPageSize_eda81a3c, p_SupportsPagination := p_SupportsPagination_eda81a3c, p_PaginationType := p_PaginationType_eda81a3c, p_SupportsIncrementalSync := p_SupportsIncrementalSync_eda81a3c, p_SupportsWrite := p_SupportsWrite_eda81a3c, p_DefaultQueryParams := p_DefaultQueryParams_eda81a3c, p_DefaultQueryParams_Clear := TRUE, p_Configuration := p_Configuration_eda81a3c, p_Configuration_Clear := TRUE, p_Sequence := p_Sequence_eda81a3c, p_Status := p_Status_eda81a3c, p_WriteAPIPath := p_WriteAPIPath_eda81a3c, p_WriteAPIPath_Clear := TRUE, p_WriteMethod := p_WriteMethod_eda81a3c, p_DeleteMethod := p_DeleteMethod_eda81a3c, p_IsCustom := p_IsCustom_eda81a3c, p_CreateAPIPath := p_CreateAPIPath_eda81a3c, p_CreateAPIPath_Clear := TRUE, p_CreateMethod := p_CreateMethod_eda81a3c, p_CreateMethod_Clear := TRUE, p_CreateBodyShape := p_CreateBodyShape_eda81a3c, p_CreateBodyShape_Clear := TRUE, p_CreateBodyKey := p_CreateBodyKey_eda81a3c, p_CreateBodyKey_Clear := TRUE, p_CreateIDLocation := p_CreateIDLocation_eda81a3c, p_CreateIDLocation_Clear := TRUE, p_UpdateAPIPath := p_UpdateAPIPath_eda81a3c, p_UpdateAPIPath_Clear := TRUE, p_UpdateMethod := p_UpdateMethod_eda81a3c, p_UpdateMethod_Clear := TRUE, p_UpdateBodyShape := p_UpdateBodyShape_eda81a3c, p_UpdateBodyShape_Clear := TRUE, p_UpdateBodyKey := p_UpdateBodyKey_eda81a3c, p_UpdateBodyKey_Clear := TRUE, p_UpdateIDLocation := p_UpdateIDLocation_eda81a3c, p_UpdateIDLocation_Clear := TRUE, p_DeleteAPIPath := p_DeleteAPIPath_eda81a3c, p_DeleteAPIPath_Clear := TRUE, p_DeleteIDLocation := p_DeleteIDLocation_eda81a3c, p_DeleteIDLocation_Clear := TRUE, p_IncrementalWatermarkField := p_IncrementalWatermarkField_eda81a3c, p_IncrementalWatermarkField_Clear := TRUE, p_MetadataSource := p_MetadataSource_eda81a3c, p_SupportsCreate := p_SupportsCreate_eda81a3c, p_SupportsUpdate := p_SupportsUpdate_eda81a3c, p_SupportsDelete := p_SupportsDelete_eda81a3c, p_SyncStrategy := p_SyncStrategy_eda81a3c, p_SyncStrategy_Clear := TRUE, p_ContentHashApplicable := p_ContentHashApplicable_eda81a3c, p_StableOrderingKey := p_StableOrderingKey_eda81a3c, p_StableOrderingKey_Clear := TRUE);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_3a2e1afb UUID;
  p_IntegrationObjectID_3a2e1afb UUID;
  p_Name_3a2e1afb VARCHAR(255);
  p_DisplayName_3a2e1afb VARCHAR(255);
  p_Description_3a2e1afb TEXT;
  p_Category_3a2e1afb VARCHAR(100);
  p_Type_3a2e1afb VARCHAR(100);
  p_Length_3a2e1afb INTEGER;
  p_Precision_3a2e1afb INTEGER;
  p_Scale_3a2e1afb INTEGER;
  p_AllowsNull_3a2e1afb BOOLEAN;
  p_DefaultValue_3a2e1afb VARCHAR(255);
  p_IsPrimaryKey_3a2e1afb BOOLEAN;
  p_IsUniqueKey_3a2e1afb BOOLEAN;
  p_IsReadOnly_3a2e1afb BOOLEAN;
  p_IsRequired_3a2e1afb BOOLEAN;
  p_RelatedIntegrationObjectID_3a2e1afb UUID;
  p_RelatedIntegrationObjectFieldName_3a2e1afb VARCHAR(255);
  p_Sequence_3a2e1afb INTEGER;
  p_Configuration_3a2e1afb TEXT;
  p_Status_3a2e1afb VARCHAR(25);
  p_IsCustom_3a2e1afb BOOLEAN;
  p_MetadataSource_3a2e1afb VARCHAR(20);
BEGIN
  p_ID_3a2e1afb := '0CEBA9D8-CF88-4E83-8A50-5E261CF2D3E1';
  p_IntegrationObjectID_3a2e1afb := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_3a2e1afb := 'code';
  p_DisplayName_3a2e1afb := 'Code';
  p_Description_3a2e1afb := 'Unique Adaptive Planning instance code.';
  p_Type_3a2e1afb := 'TEXT';
  p_Length_3a2e1afb := 128;
  p_AllowsNull_3a2e1afb := FALSE;
  p_IsPrimaryKey_3a2e1afb := TRUE;
  p_IsUniqueKey_3a2e1afb := TRUE;
  p_IsReadOnly_3a2e1afb := TRUE;
  p_IsRequired_3a2e1afb := TRUE;
  p_Sequence_3a2e1afb := 1;
  p_Status_3a2e1afb := 'Active';
  p_IsCustom_3a2e1afb := FALSE;
  p_MetadataSource_3a2e1afb := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_3a2e1afb,
    'IntegrationObjectID', p_IntegrationObjectID_3a2e1afb,
    'Name', p_Name_3a2e1afb,
    'DisplayName', p_DisplayName_3a2e1afb,
    'Description', p_Description_3a2e1afb,
    'Category', p_Category_3a2e1afb,
    'Type', p_Type_3a2e1afb,
    'Length', p_Length_3a2e1afb,
    'Precision', p_Precision_3a2e1afb,
    'Scale', p_Scale_3a2e1afb,
    'AllowsNull', p_AllowsNull_3a2e1afb,
    'DefaultValue', p_DefaultValue_3a2e1afb,
    'IsPrimaryKey', p_IsPrimaryKey_3a2e1afb,
    'IsUniqueKey', p_IsUniqueKey_3a2e1afb,
    'IsReadOnly', p_IsReadOnly_3a2e1afb,
    'IsRequired', p_IsRequired_3a2e1afb,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_3a2e1afb,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_3a2e1afb,
    'Sequence', p_Sequence_3a2e1afb,
    'Configuration', p_Configuration_3a2e1afb,
    'Status', p_Status_3a2e1afb,
    'IsCustom', p_IsCustom_3a2e1afb,
    'MetadataSource', p_MetadataSource_3a2e1afb
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_3a2e1afb, p_IntegrationObjectID := p_IntegrationObjectID_3a2e1afb, p_Name := p_Name_3a2e1afb, p_DisplayName := p_DisplayName_3a2e1afb, p_Description := p_Description_3a2e1afb, p_Category := p_Category_3a2e1afb, p_Category_Clear := TRUE, p_Type := p_Type_3a2e1afb, p_Length := p_Length_3a2e1afb, p_Precision := p_Precision_3a2e1afb, p_Precision_Clear := TRUE, p_Scale := p_Scale_3a2e1afb, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_3a2e1afb, p_DefaultValue := p_DefaultValue_3a2e1afb, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_3a2e1afb, p_IsUniqueKey := p_IsUniqueKey_3a2e1afb, p_IsReadOnly := p_IsReadOnly_3a2e1afb, p_IsRequired := p_IsRequired_3a2e1afb, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_3a2e1afb, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_3a2e1afb, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_3a2e1afb, p_Configuration := p_Configuration_3a2e1afb, p_Configuration_Clear := TRUE, p_Status := p_Status_3a2e1afb, p_IsCustom := p_IsCustom_3a2e1afb, p_MetadataSource := p_MetadataSource_3a2e1afb);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_20ae038b UUID;
  p_IntegrationObjectID_20ae038b UUID;
  p_Name_20ae038b VARCHAR(255);
  p_DisplayName_20ae038b VARCHAR(255);
  p_Description_20ae038b TEXT;
  p_Category_20ae038b VARCHAR(100);
  p_Type_20ae038b VARCHAR(100);
  p_Length_20ae038b INTEGER;
  p_Precision_20ae038b INTEGER;
  p_Scale_20ae038b INTEGER;
  p_AllowsNull_20ae038b BOOLEAN;
  p_DefaultValue_20ae038b VARCHAR(255);
  p_IsPrimaryKey_20ae038b BOOLEAN;
  p_IsUniqueKey_20ae038b BOOLEAN;
  p_IsReadOnly_20ae038b BOOLEAN;
  p_IsRequired_20ae038b BOOLEAN;
  p_RelatedIntegrationObjectID_20ae038b UUID;
  p_RelatedIntegrationObjectFieldName_20ae038b VARCHAR(255);
  p_Sequence_20ae038b INTEGER;
  p_Configuration_20ae038b TEXT;
  p_Status_20ae038b VARCHAR(25);
  p_IsCustom_20ae038b BOOLEAN;
  p_MetadataSource_20ae038b VARCHAR(20);
BEGIN
  p_ID_20ae038b := 'ED1A069E-9834-4031-A699-042D00A20963';
  p_IntegrationObjectID_20ae038b := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_20ae038b := 'name';
  p_DisplayName_20ae038b := 'Name';
  p_Description_20ae038b := 'Display name of the instance.';
  p_Type_20ae038b := 'TEXT';
  p_Length_20ae038b := 255;
  p_AllowsNull_20ae038b := TRUE;
  p_IsPrimaryKey_20ae038b := FALSE;
  p_IsUniqueKey_20ae038b := FALSE;
  p_IsReadOnly_20ae038b := TRUE;
  p_IsRequired_20ae038b := FALSE;
  p_Sequence_20ae038b := 2;
  p_Status_20ae038b := 'Active';
  p_IsCustom_20ae038b := FALSE;
  p_MetadataSource_20ae038b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_20ae038b,
    'IntegrationObjectID', p_IntegrationObjectID_20ae038b,
    'Name', p_Name_20ae038b,
    'DisplayName', p_DisplayName_20ae038b,
    'Description', p_Description_20ae038b,
    'Category', p_Category_20ae038b,
    'Type', p_Type_20ae038b,
    'Length', p_Length_20ae038b,
    'Precision', p_Precision_20ae038b,
    'Scale', p_Scale_20ae038b,
    'AllowsNull', p_AllowsNull_20ae038b,
    'DefaultValue', p_DefaultValue_20ae038b,
    'IsPrimaryKey', p_IsPrimaryKey_20ae038b,
    'IsUniqueKey', p_IsUniqueKey_20ae038b,
    'IsReadOnly', p_IsReadOnly_20ae038b,
    'IsRequired', p_IsRequired_20ae038b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_20ae038b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_20ae038b,
    'Sequence', p_Sequence_20ae038b,
    'Configuration', p_Configuration_20ae038b,
    'Status', p_Status_20ae038b,
    'IsCustom', p_IsCustom_20ae038b,
    'MetadataSource', p_MetadataSource_20ae038b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_20ae038b, p_IntegrationObjectID := p_IntegrationObjectID_20ae038b, p_Name := p_Name_20ae038b, p_DisplayName := p_DisplayName_20ae038b, p_Description := p_Description_20ae038b, p_Category := p_Category_20ae038b, p_Category_Clear := TRUE, p_Type := p_Type_20ae038b, p_Length := p_Length_20ae038b, p_Precision := p_Precision_20ae038b, p_Precision_Clear := TRUE, p_Scale := p_Scale_20ae038b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_20ae038b, p_DefaultValue := p_DefaultValue_20ae038b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_20ae038b, p_IsUniqueKey := p_IsUniqueKey_20ae038b, p_IsReadOnly := p_IsReadOnly_20ae038b, p_IsRequired := p_IsRequired_20ae038b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_20ae038b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_20ae038b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_20ae038b, p_Configuration := p_Configuration_20ae038b, p_Configuration_Clear := TRUE, p_Status := p_Status_20ae038b, p_IsCustom := p_IsCustom_20ae038b, p_MetadataSource := p_MetadataSource_20ae038b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_44060195 UUID;
  p_IntegrationObjectID_44060195 UUID;
  p_Name_44060195 VARCHAR(255);
  p_DisplayName_44060195 VARCHAR(255);
  p_Description_44060195 TEXT;
  p_Category_44060195 VARCHAR(100);
  p_Type_44060195 VARCHAR(100);
  p_Length_44060195 INTEGER;
  p_Precision_44060195 INTEGER;
  p_Scale_44060195 INTEGER;
  p_AllowsNull_44060195 BOOLEAN;
  p_DefaultValue_44060195 VARCHAR(255);
  p_IsPrimaryKey_44060195 BOOLEAN;
  p_IsUniqueKey_44060195 BOOLEAN;
  p_IsReadOnly_44060195 BOOLEAN;
  p_IsRequired_44060195 BOOLEAN;
  p_RelatedIntegrationObjectID_44060195 UUID;
  p_RelatedIntegrationObjectFieldName_44060195 VARCHAR(255);
  p_Sequence_44060195 INTEGER;
  p_Configuration_44060195 TEXT;
  p_Status_44060195 VARCHAR(25);
  p_IsCustom_44060195 BOOLEAN;
  p_MetadataSource_44060195 VARCHAR(20);
BEGIN
  p_ID_44060195 := 'BEF8933C-5E54-4C05-9658-4D9D88372896';
  p_IntegrationObjectID_44060195 := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_44060195 := 'sessionTimeout';
  p_DisplayName_44060195 := 'Session Timeout';
  p_Description_44060195 := 'Configured UI session timeout in minutes.';
  p_Type_44060195 := 'integer';
  p_AllowsNull_44060195 := TRUE;
  p_IsPrimaryKey_44060195 := FALSE;
  p_IsUniqueKey_44060195 := FALSE;
  p_IsReadOnly_44060195 := TRUE;
  p_IsRequired_44060195 := FALSE;
  p_Sequence_44060195 := 3;
  p_Status_44060195 := 'Active';
  p_IsCustom_44060195 := FALSE;
  p_MetadataSource_44060195 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_44060195,
    'IntegrationObjectID', p_IntegrationObjectID_44060195,
    'Name', p_Name_44060195,
    'DisplayName', p_DisplayName_44060195,
    'Description', p_Description_44060195,
    'Category', p_Category_44060195,
    'Type', p_Type_44060195,
    'Length', p_Length_44060195,
    'Precision', p_Precision_44060195,
    'Scale', p_Scale_44060195,
    'AllowsNull', p_AllowsNull_44060195,
    'DefaultValue', p_DefaultValue_44060195,
    'IsPrimaryKey', p_IsPrimaryKey_44060195,
    'IsUniqueKey', p_IsUniqueKey_44060195,
    'IsReadOnly', p_IsReadOnly_44060195,
    'IsRequired', p_IsRequired_44060195,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_44060195,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_44060195,
    'Sequence', p_Sequence_44060195,
    'Configuration', p_Configuration_44060195,
    'Status', p_Status_44060195,
    'IsCustom', p_IsCustom_44060195,
    'MetadataSource', p_MetadataSource_44060195
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_44060195, p_IntegrationObjectID := p_IntegrationObjectID_44060195, p_Name := p_Name_44060195, p_DisplayName := p_DisplayName_44060195, p_Description := p_Description_44060195, p_Category := p_Category_44060195, p_Category_Clear := TRUE, p_Type := p_Type_44060195, p_Length := p_Length_44060195, p_Length_Clear := TRUE, p_Precision := p_Precision_44060195, p_Precision_Clear := TRUE, p_Scale := p_Scale_44060195, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_44060195, p_DefaultValue := p_DefaultValue_44060195, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_44060195, p_IsUniqueKey := p_IsUniqueKey_44060195, p_IsReadOnly := p_IsReadOnly_44060195, p_IsRequired := p_IsRequired_44060195, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_44060195, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_44060195, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_44060195, p_Configuration := p_Configuration_44060195, p_Configuration_Clear := TRUE, p_Status := p_Status_44060195, p_IsCustom := p_IsCustom_44060195, p_MetadataSource := p_MetadataSource_44060195);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1883752e UUID;
  p_IntegrationObjectID_1883752e UUID;
  p_Name_1883752e VARCHAR(255);
  p_DisplayName_1883752e VARCHAR(255);
  p_Description_1883752e TEXT;
  p_Category_1883752e VARCHAR(100);
  p_Type_1883752e VARCHAR(100);
  p_Length_1883752e INTEGER;
  p_Precision_1883752e INTEGER;
  p_Scale_1883752e INTEGER;
  p_AllowsNull_1883752e BOOLEAN;
  p_DefaultValue_1883752e VARCHAR(255);
  p_IsPrimaryKey_1883752e BOOLEAN;
  p_IsUniqueKey_1883752e BOOLEAN;
  p_IsReadOnly_1883752e BOOLEAN;
  p_IsRequired_1883752e BOOLEAN;
  p_RelatedIntegrationObjectID_1883752e UUID;
  p_RelatedIntegrationObjectFieldName_1883752e VARCHAR(255);
  p_Sequence_1883752e INTEGER;
  p_Configuration_1883752e TEXT;
  p_Status_1883752e VARCHAR(25);
  p_IsCustom_1883752e BOOLEAN;
  p_MetadataSource_1883752e VARCHAR(20);
BEGIN
  p_ID_1883752e := '9A820323-9145-4872-9C05-2B0C647DCD97';
  p_IntegrationObjectID_1883752e := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_1883752e := 'systemCurrency';
  p_DisplayName_1883752e := 'System Currency';
  p_Description_1883752e := 'Base currency code configured on the instance.';
  p_Type_1883752e := 'TEXT';
  p_Length_1883752e := 32;
  p_AllowsNull_1883752e := TRUE;
  p_IsPrimaryKey_1883752e := FALSE;
  p_IsUniqueKey_1883752e := FALSE;
  p_IsReadOnly_1883752e := TRUE;
  p_IsRequired_1883752e := FALSE;
  p_Sequence_1883752e := 4;
  p_Status_1883752e := 'Active';
  p_IsCustom_1883752e := FALSE;
  p_MetadataSource_1883752e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1883752e,
    'IntegrationObjectID', p_IntegrationObjectID_1883752e,
    'Name', p_Name_1883752e,
    'DisplayName', p_DisplayName_1883752e,
    'Description', p_Description_1883752e,
    'Category', p_Category_1883752e,
    'Type', p_Type_1883752e,
    'Length', p_Length_1883752e,
    'Precision', p_Precision_1883752e,
    'Scale', p_Scale_1883752e,
    'AllowsNull', p_AllowsNull_1883752e,
    'DefaultValue', p_DefaultValue_1883752e,
    'IsPrimaryKey', p_IsPrimaryKey_1883752e,
    'IsUniqueKey', p_IsUniqueKey_1883752e,
    'IsReadOnly', p_IsReadOnly_1883752e,
    'IsRequired', p_IsRequired_1883752e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1883752e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1883752e,
    'Sequence', p_Sequence_1883752e,
    'Configuration', p_Configuration_1883752e,
    'Status', p_Status_1883752e,
    'IsCustom', p_IsCustom_1883752e,
    'MetadataSource', p_MetadataSource_1883752e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1883752e, p_IntegrationObjectID := p_IntegrationObjectID_1883752e, p_Name := p_Name_1883752e, p_DisplayName := p_DisplayName_1883752e, p_Description := p_Description_1883752e, p_Category := p_Category_1883752e, p_Category_Clear := TRUE, p_Type := p_Type_1883752e, p_Length := p_Length_1883752e, p_Precision := p_Precision_1883752e, p_Precision_Clear := TRUE, p_Scale := p_Scale_1883752e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1883752e, p_DefaultValue := p_DefaultValue_1883752e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1883752e, p_IsUniqueKey := p_IsUniqueKey_1883752e, p_IsReadOnly := p_IsReadOnly_1883752e, p_IsRequired := p_IsRequired_1883752e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1883752e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1883752e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_1883752e, p_Configuration := p_Configuration_1883752e, p_Configuration_Clear := TRUE, p_Status := p_Status_1883752e, p_IsCustom := p_IsCustom_1883752e, p_MetadataSource := p_MetadataSource_1883752e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_2b071718 UUID;
  p_IntegrationObjectID_2b071718 UUID;
  p_Name_2b071718 VARCHAR(255);
  p_DisplayName_2b071718 VARCHAR(255);
  p_Description_2b071718 TEXT;
  p_Category_2b071718 VARCHAR(100);
  p_Type_2b071718 VARCHAR(100);
  p_Length_2b071718 INTEGER;
  p_Precision_2b071718 INTEGER;
  p_Scale_2b071718 INTEGER;
  p_AllowsNull_2b071718 BOOLEAN;
  p_DefaultValue_2b071718 VARCHAR(255);
  p_IsPrimaryKey_2b071718 BOOLEAN;
  p_IsUniqueKey_2b071718 BOOLEAN;
  p_IsReadOnly_2b071718 BOOLEAN;
  p_IsRequired_2b071718 BOOLEAN;
  p_RelatedIntegrationObjectID_2b071718 UUID;
  p_RelatedIntegrationObjectFieldName_2b071718 VARCHAR(255);
  p_Sequence_2b071718 INTEGER;
  p_Configuration_2b071718 TEXT;
  p_Status_2b071718 VARCHAR(25);
  p_IsCustom_2b071718 BOOLEAN;
  p_MetadataSource_2b071718 VARCHAR(20);
BEGIN
  p_ID_2b071718 := '6EE1BEB7-2487-47E0-82D3-575E29F092DD';
  p_IntegrationObjectID_2b071718 := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_2b071718 := 'products';
  p_DisplayName_2b071718 := 'Products';
  p_Description_2b071718 := 'Enabled product modules on the instance.';
  p_Type_2b071718 := 'TEXT';
  p_Length_2b071718 := 4000;
  p_AllowsNull_2b071718 := TRUE;
  p_IsPrimaryKey_2b071718 := FALSE;
  p_IsUniqueKey_2b071718 := FALSE;
  p_IsReadOnly_2b071718 := TRUE;
  p_IsRequired_2b071718 := FALSE;
  p_Sequence_2b071718 := 5;
  p_Status_2b071718 := 'Active';
  p_IsCustom_2b071718 := FALSE;
  p_MetadataSource_2b071718 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_2b071718,
    'IntegrationObjectID', p_IntegrationObjectID_2b071718,
    'Name', p_Name_2b071718,
    'DisplayName', p_DisplayName_2b071718,
    'Description', p_Description_2b071718,
    'Category', p_Category_2b071718,
    'Type', p_Type_2b071718,
    'Length', p_Length_2b071718,
    'Precision', p_Precision_2b071718,
    'Scale', p_Scale_2b071718,
    'AllowsNull', p_AllowsNull_2b071718,
    'DefaultValue', p_DefaultValue_2b071718,
    'IsPrimaryKey', p_IsPrimaryKey_2b071718,
    'IsUniqueKey', p_IsUniqueKey_2b071718,
    'IsReadOnly', p_IsReadOnly_2b071718,
    'IsRequired', p_IsRequired_2b071718,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_2b071718,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_2b071718,
    'Sequence', p_Sequence_2b071718,
    'Configuration', p_Configuration_2b071718,
    'Status', p_Status_2b071718,
    'IsCustom', p_IsCustom_2b071718,
    'MetadataSource', p_MetadataSource_2b071718
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_2b071718, p_IntegrationObjectID := p_IntegrationObjectID_2b071718, p_Name := p_Name_2b071718, p_DisplayName := p_DisplayName_2b071718, p_Description := p_Description_2b071718, p_Category := p_Category_2b071718, p_Category_Clear := TRUE, p_Type := p_Type_2b071718, p_Length := p_Length_2b071718, p_Precision := p_Precision_2b071718, p_Precision_Clear := TRUE, p_Scale := p_Scale_2b071718, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_2b071718, p_DefaultValue := p_DefaultValue_2b071718, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_2b071718, p_IsUniqueKey := p_IsUniqueKey_2b071718, p_IsReadOnly := p_IsReadOnly_2b071718, p_IsRequired := p_IsRequired_2b071718, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_2b071718, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_2b071718, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_2b071718, p_Configuration := p_Configuration_2b071718, p_Configuration_Clear := TRUE, p_Status := p_Status_2b071718, p_IsCustom := p_IsCustom_2b071718, p_MetadataSource := p_MetadataSource_2b071718);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1947c52f UUID;
  p_IntegrationObjectID_1947c52f UUID;
  p_Name_1947c52f VARCHAR(255);
  p_DisplayName_1947c52f VARCHAR(255);
  p_Description_1947c52f TEXT;
  p_Category_1947c52f VARCHAR(100);
  p_Type_1947c52f VARCHAR(100);
  p_Length_1947c52f INTEGER;
  p_Precision_1947c52f INTEGER;
  p_Scale_1947c52f INTEGER;
  p_AllowsNull_1947c52f BOOLEAN;
  p_DefaultValue_1947c52f VARCHAR(255);
  p_IsPrimaryKey_1947c52f BOOLEAN;
  p_IsUniqueKey_1947c52f BOOLEAN;
  p_IsReadOnly_1947c52f BOOLEAN;
  p_IsRequired_1947c52f BOOLEAN;
  p_RelatedIntegrationObjectID_1947c52f UUID;
  p_RelatedIntegrationObjectFieldName_1947c52f VARCHAR(255);
  p_Sequence_1947c52f INTEGER;
  p_Configuration_1947c52f TEXT;
  p_Status_1947c52f VARCHAR(25);
  p_IsCustom_1947c52f BOOLEAN;
  p_MetadataSource_1947c52f VARCHAR(20);
BEGIN
  p_ID_1947c52f := '8FBCB586-F7A2-4885-9E9A-4DDE3FDF3A87';
  p_IntegrationObjectID_1947c52f := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_1947c52f := 'options';
  p_DisplayName_1947c52f := 'Options';
  p_Description_1947c52f := 'Enabled instance configuration options.';
  p_Type_1947c52f := 'TEXT';
  p_Length_1947c52f := 4000;
  p_AllowsNull_1947c52f := TRUE;
  p_IsPrimaryKey_1947c52f := FALSE;
  p_IsUniqueKey_1947c52f := FALSE;
  p_IsReadOnly_1947c52f := TRUE;
  p_IsRequired_1947c52f := FALSE;
  p_Sequence_1947c52f := 6;
  p_Status_1947c52f := 'Active';
  p_IsCustom_1947c52f := FALSE;
  p_MetadataSource_1947c52f := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1947c52f,
    'IntegrationObjectID', p_IntegrationObjectID_1947c52f,
    'Name', p_Name_1947c52f,
    'DisplayName', p_DisplayName_1947c52f,
    'Description', p_Description_1947c52f,
    'Category', p_Category_1947c52f,
    'Type', p_Type_1947c52f,
    'Length', p_Length_1947c52f,
    'Precision', p_Precision_1947c52f,
    'Scale', p_Scale_1947c52f,
    'AllowsNull', p_AllowsNull_1947c52f,
    'DefaultValue', p_DefaultValue_1947c52f,
    'IsPrimaryKey', p_IsPrimaryKey_1947c52f,
    'IsUniqueKey', p_IsUniqueKey_1947c52f,
    'IsReadOnly', p_IsReadOnly_1947c52f,
    'IsRequired', p_IsRequired_1947c52f,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1947c52f,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1947c52f,
    'Sequence', p_Sequence_1947c52f,
    'Configuration', p_Configuration_1947c52f,
    'Status', p_Status_1947c52f,
    'IsCustom', p_IsCustom_1947c52f,
    'MetadataSource', p_MetadataSource_1947c52f
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1947c52f, p_IntegrationObjectID := p_IntegrationObjectID_1947c52f, p_Name := p_Name_1947c52f, p_DisplayName := p_DisplayName_1947c52f, p_Description := p_Description_1947c52f, p_Category := p_Category_1947c52f, p_Category_Clear := TRUE, p_Type := p_Type_1947c52f, p_Length := p_Length_1947c52f, p_Precision := p_Precision_1947c52f, p_Precision_Clear := TRUE, p_Scale := p_Scale_1947c52f, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1947c52f, p_DefaultValue := p_DefaultValue_1947c52f, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1947c52f, p_IsUniqueKey := p_IsUniqueKey_1947c52f, p_IsReadOnly := p_IsReadOnly_1947c52f, p_IsRequired := p_IsRequired_1947c52f, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1947c52f, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1947c52f, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_1947c52f, p_Configuration := p_Configuration_1947c52f, p_Configuration_Clear := TRUE, p_Status := p_Status_1947c52f, p_IsCustom := p_IsCustom_1947c52f, p_MetadataSource := p_MetadataSource_1947c52f);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_b532d475 UUID;
  p_IntegrationObjectID_b532d475 UUID;
  p_Name_b532d475 VARCHAR(255);
  p_DisplayName_b532d475 VARCHAR(255);
  p_Description_b532d475 TEXT;
  p_Category_b532d475 VARCHAR(100);
  p_Type_b532d475 VARCHAR(100);
  p_Length_b532d475 INTEGER;
  p_Precision_b532d475 INTEGER;
  p_Scale_b532d475 INTEGER;
  p_AllowsNull_b532d475 BOOLEAN;
  p_DefaultValue_b532d475 VARCHAR(255);
  p_IsPrimaryKey_b532d475 BOOLEAN;
  p_IsUniqueKey_b532d475 BOOLEAN;
  p_IsReadOnly_b532d475 BOOLEAN;
  p_IsRequired_b532d475 BOOLEAN;
  p_RelatedIntegrationObjectID_b532d475 UUID;
  p_RelatedIntegrationObjectFieldName_b532d475 VARCHAR(255);
  p_Sequence_b532d475 INTEGER;
  p_Configuration_b532d475 TEXT;
  p_Status_b532d475 VARCHAR(25);
  p_IsCustom_b532d475 BOOLEAN;
  p_MetadataSource_b532d475 VARCHAR(20);
BEGIN
  p_ID_b532d475 := 'D17A07C8-0D3E-434D-85E8-AD1CB19CECD0';
  p_IntegrationObjectID_b532d475 := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_b532d475 := 'features';
  p_DisplayName_b532d475 := 'Features';
  p_Description_b532d475 := 'Enabled feature flags on the instance.';
  p_Type_b532d475 := 'TEXT';
  p_Length_b532d475 := 4000;
  p_AllowsNull_b532d475 := TRUE;
  p_IsPrimaryKey_b532d475 := FALSE;
  p_IsUniqueKey_b532d475 := FALSE;
  p_IsReadOnly_b532d475 := TRUE;
  p_IsRequired_b532d475 := FALSE;
  p_Sequence_b532d475 := 7;
  p_Status_b532d475 := 'Active';
  p_IsCustom_b532d475 := FALSE;
  p_MetadataSource_b532d475 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_b532d475,
    'IntegrationObjectID', p_IntegrationObjectID_b532d475,
    'Name', p_Name_b532d475,
    'DisplayName', p_DisplayName_b532d475,
    'Description', p_Description_b532d475,
    'Category', p_Category_b532d475,
    'Type', p_Type_b532d475,
    'Length', p_Length_b532d475,
    'Precision', p_Precision_b532d475,
    'Scale', p_Scale_b532d475,
    'AllowsNull', p_AllowsNull_b532d475,
    'DefaultValue', p_DefaultValue_b532d475,
    'IsPrimaryKey', p_IsPrimaryKey_b532d475,
    'IsUniqueKey', p_IsUniqueKey_b532d475,
    'IsReadOnly', p_IsReadOnly_b532d475,
    'IsRequired', p_IsRequired_b532d475,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_b532d475,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_b532d475,
    'Sequence', p_Sequence_b532d475,
    'Configuration', p_Configuration_b532d475,
    'Status', p_Status_b532d475,
    'IsCustom', p_IsCustom_b532d475,
    'MetadataSource', p_MetadataSource_b532d475
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_b532d475, p_IntegrationObjectID := p_IntegrationObjectID_b532d475, p_Name := p_Name_b532d475, p_DisplayName := p_DisplayName_b532d475, p_Description := p_Description_b532d475, p_Category := p_Category_b532d475, p_Category_Clear := TRUE, p_Type := p_Type_b532d475, p_Length := p_Length_b532d475, p_Precision := p_Precision_b532d475, p_Precision_Clear := TRUE, p_Scale := p_Scale_b532d475, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_b532d475, p_DefaultValue := p_DefaultValue_b532d475, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_b532d475, p_IsUniqueKey := p_IsUniqueKey_b532d475, p_IsReadOnly := p_IsReadOnly_b532d475, p_IsRequired := p_IsRequired_b532d475, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_b532d475, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_b532d475, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_b532d475, p_Configuration := p_Configuration_b532d475, p_Configuration_Clear := TRUE, p_Status := p_Status_b532d475, p_IsCustom := p_IsCustom_b532d475, p_MetadataSource := p_MetadataSource_b532d475);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_14871329 UUID;
  p_IntegrationObjectID_14871329 UUID;
  p_Name_14871329 VARCHAR(255);
  p_DisplayName_14871329 VARCHAR(255);
  p_Description_14871329 TEXT;
  p_Category_14871329 VARCHAR(100);
  p_Type_14871329 VARCHAR(100);
  p_Length_14871329 INTEGER;
  p_Precision_14871329 INTEGER;
  p_Scale_14871329 INTEGER;
  p_AllowsNull_14871329 BOOLEAN;
  p_DefaultValue_14871329 VARCHAR(255);
  p_IsPrimaryKey_14871329 BOOLEAN;
  p_IsUniqueKey_14871329 BOOLEAN;
  p_IsReadOnly_14871329 BOOLEAN;
  p_IsRequired_14871329 BOOLEAN;
  p_RelatedIntegrationObjectID_14871329 UUID;
  p_RelatedIntegrationObjectFieldName_14871329 VARCHAR(255);
  p_Sequence_14871329 INTEGER;
  p_Configuration_14871329 TEXT;
  p_Status_14871329 VARCHAR(25);
  p_IsCustom_14871329 BOOLEAN;
  p_MetadataSource_14871329 VARCHAR(20);
BEGIN
  p_ID_14871329 := '032EF316-9A45-4243-8B99-D26938781FF2';
  p_IntegrationObjectID_14871329 := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_14871329 := 'tenantCode';
  p_DisplayName_14871329 := 'Tenant Code';
  p_Description_14871329 := 'Workday or Adaptive tenant code.';
  p_Type_14871329 := 'TEXT';
  p_Length_14871329 := 128;
  p_AllowsNull_14871329 := TRUE;
  p_IsPrimaryKey_14871329 := FALSE;
  p_IsUniqueKey_14871329 := FALSE;
  p_IsReadOnly_14871329 := TRUE;
  p_IsRequired_14871329 := FALSE;
  p_Sequence_14871329 := 8;
  p_Status_14871329 := 'Active';
  p_IsCustom_14871329 := FALSE;
  p_MetadataSource_14871329 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_14871329,
    'IntegrationObjectID', p_IntegrationObjectID_14871329,
    'Name', p_Name_14871329,
    'DisplayName', p_DisplayName_14871329,
    'Description', p_Description_14871329,
    'Category', p_Category_14871329,
    'Type', p_Type_14871329,
    'Length', p_Length_14871329,
    'Precision', p_Precision_14871329,
    'Scale', p_Scale_14871329,
    'AllowsNull', p_AllowsNull_14871329,
    'DefaultValue', p_DefaultValue_14871329,
    'IsPrimaryKey', p_IsPrimaryKey_14871329,
    'IsUniqueKey', p_IsUniqueKey_14871329,
    'IsReadOnly', p_IsReadOnly_14871329,
    'IsRequired', p_IsRequired_14871329,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_14871329,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_14871329,
    'Sequence', p_Sequence_14871329,
    'Configuration', p_Configuration_14871329,
    'Status', p_Status_14871329,
    'IsCustom', p_IsCustom_14871329,
    'MetadataSource', p_MetadataSource_14871329
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_14871329, p_IntegrationObjectID := p_IntegrationObjectID_14871329, p_Name := p_Name_14871329, p_DisplayName := p_DisplayName_14871329, p_Description := p_Description_14871329, p_Category := p_Category_14871329, p_Category_Clear := TRUE, p_Type := p_Type_14871329, p_Length := p_Length_14871329, p_Precision := p_Precision_14871329, p_Precision_Clear := TRUE, p_Scale := p_Scale_14871329, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_14871329, p_DefaultValue := p_DefaultValue_14871329, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_14871329, p_IsUniqueKey := p_IsUniqueKey_14871329, p_IsReadOnly := p_IsReadOnly_14871329, p_IsRequired := p_IsRequired_14871329, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_14871329, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_14871329, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_14871329, p_Configuration := p_Configuration_14871329, p_Configuration_Clear := TRUE, p_Status := p_Status_14871329, p_IsCustom := p_IsCustom_14871329, p_MetadataSource := p_MetadataSource_14871329);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_dad291c1 UUID;
  p_IntegrationObjectID_dad291c1 UUID;
  p_Name_dad291c1 VARCHAR(255);
  p_DisplayName_dad291c1 VARCHAR(255);
  p_Description_dad291c1 TEXT;
  p_Category_dad291c1 VARCHAR(100);
  p_Type_dad291c1 VARCHAR(100);
  p_Length_dad291c1 INTEGER;
  p_Precision_dad291c1 INTEGER;
  p_Scale_dad291c1 INTEGER;
  p_AllowsNull_dad291c1 BOOLEAN;
  p_DefaultValue_dad291c1 VARCHAR(255);
  p_IsPrimaryKey_dad291c1 BOOLEAN;
  p_IsUniqueKey_dad291c1 BOOLEAN;
  p_IsReadOnly_dad291c1 BOOLEAN;
  p_IsRequired_dad291c1 BOOLEAN;
  p_RelatedIntegrationObjectID_dad291c1 UUID;
  p_RelatedIntegrationObjectFieldName_dad291c1 VARCHAR(255);
  p_Sequence_dad291c1 INTEGER;
  p_Configuration_dad291c1 TEXT;
  p_Status_dad291c1 VARCHAR(25);
  p_IsCustom_dad291c1 BOOLEAN;
  p_MetadataSource_dad291c1 VARCHAR(20);
BEGIN
  p_ID_dad291c1 := '1F358F96-0DF9-4BB2-9338-3B16B0E2D2A7';
  p_IntegrationObjectID_dad291c1 := '0B3AA873-1AD2-40CB-B5BF-A636668F5842';
  p_Name_dad291c1 := 'tenantEnv';
  p_DisplayName_dad291c1 := 'Tenant Environment';
  p_Description_dad291c1 := 'Environment classification (for example, prod or sandbox).';
  p_Type_dad291c1 := 'TEXT';
  p_Length_dad291c1 := 64;
  p_AllowsNull_dad291c1 := TRUE;
  p_IsPrimaryKey_dad291c1 := FALSE;
  p_IsUniqueKey_dad291c1 := FALSE;
  p_IsReadOnly_dad291c1 := TRUE;
  p_IsRequired_dad291c1 := FALSE;
  p_Sequence_dad291c1 := 9;
  p_Status_dad291c1 := 'Active';
  p_IsCustom_dad291c1 := FALSE;
  p_MetadataSource_dad291c1 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_dad291c1,
    'IntegrationObjectID', p_IntegrationObjectID_dad291c1,
    'Name', p_Name_dad291c1,
    'DisplayName', p_DisplayName_dad291c1,
    'Description', p_Description_dad291c1,
    'Category', p_Category_dad291c1,
    'Type', p_Type_dad291c1,
    'Length', p_Length_dad291c1,
    'Precision', p_Precision_dad291c1,
    'Scale', p_Scale_dad291c1,
    'AllowsNull', p_AllowsNull_dad291c1,
    'DefaultValue', p_DefaultValue_dad291c1,
    'IsPrimaryKey', p_IsPrimaryKey_dad291c1,
    'IsUniqueKey', p_IsUniqueKey_dad291c1,
    'IsReadOnly', p_IsReadOnly_dad291c1,
    'IsRequired', p_IsRequired_dad291c1,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_dad291c1,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_dad291c1,
    'Sequence', p_Sequence_dad291c1,
    'Configuration', p_Configuration_dad291c1,
    'Status', p_Status_dad291c1,
    'IsCustom', p_IsCustom_dad291c1,
    'MetadataSource', p_MetadataSource_dad291c1
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_dad291c1, p_IntegrationObjectID := p_IntegrationObjectID_dad291c1, p_Name := p_Name_dad291c1, p_DisplayName := p_DisplayName_dad291c1, p_Description := p_Description_dad291c1, p_Category := p_Category_dad291c1, p_Category_Clear := TRUE, p_Type := p_Type_dad291c1, p_Length := p_Length_dad291c1, p_Precision := p_Precision_dad291c1, p_Precision_Clear := TRUE, p_Scale := p_Scale_dad291c1, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_dad291c1, p_DefaultValue := p_DefaultValue_dad291c1, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_dad291c1, p_IsUniqueKey := p_IsUniqueKey_dad291c1, p_IsReadOnly := p_IsReadOnly_dad291c1, p_IsRequired := p_IsRequired_dad291c1, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_dad291c1, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_dad291c1, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_dad291c1, p_Configuration := p_Configuration_dad291c1, p_Configuration_Clear := TRUE, p_Status := p_Status_dad291c1, p_IsCustom := p_IsCustom_dad291c1, p_MetadataSource := p_MetadataSource_dad291c1);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_8a4ac1e2 UUID;
  p_IntegrationObjectID_8a4ac1e2 UUID;
  p_Name_8a4ac1e2 VARCHAR(255);
  p_DisplayName_8a4ac1e2 VARCHAR(255);
  p_Description_8a4ac1e2 TEXT;
  p_Category_8a4ac1e2 VARCHAR(100);
  p_Type_8a4ac1e2 VARCHAR(100);
  p_Length_8a4ac1e2 INTEGER;
  p_Precision_8a4ac1e2 INTEGER;
  p_Scale_8a4ac1e2 INTEGER;
  p_AllowsNull_8a4ac1e2 BOOLEAN;
  p_DefaultValue_8a4ac1e2 VARCHAR(255);
  p_IsPrimaryKey_8a4ac1e2 BOOLEAN;
  p_IsUniqueKey_8a4ac1e2 BOOLEAN;
  p_IsReadOnly_8a4ac1e2 BOOLEAN;
  p_IsRequired_8a4ac1e2 BOOLEAN;
  p_RelatedIntegrationObjectID_8a4ac1e2 UUID;
  p_RelatedIntegrationObjectFieldName_8a4ac1e2 VARCHAR(255);
  p_Sequence_8a4ac1e2 INTEGER;
  p_Configuration_8a4ac1e2 TEXT;
  p_Status_8a4ac1e2 VARCHAR(25);
  p_IsCustom_8a4ac1e2 BOOLEAN;
  p_MetadataSource_8a4ac1e2 VARCHAR(20);
BEGIN
  p_ID_8a4ac1e2 := 'E23DA26C-789D-4C9C-87F0-584B17ADC719';
  p_IntegrationObjectID_8a4ac1e2 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_8a4ac1e2 := 'id';
  p_DisplayName_8a4ac1e2 := 'ID';
  p_Description_8a4ac1e2 := 'Internal Adaptive version ID.';
  p_Type_8a4ac1e2 := 'TEXT';
  p_Length_8a4ac1e2 := 64;
  p_AllowsNull_8a4ac1e2 := FALSE;
  p_IsPrimaryKey_8a4ac1e2 := TRUE;
  p_IsUniqueKey_8a4ac1e2 := TRUE;
  p_IsReadOnly_8a4ac1e2 := TRUE;
  p_IsRequired_8a4ac1e2 := TRUE;
  p_Sequence_8a4ac1e2 := 1;
  p_Status_8a4ac1e2 := 'Active';
  p_IsCustom_8a4ac1e2 := FALSE;
  p_MetadataSource_8a4ac1e2 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_8a4ac1e2,
    'IntegrationObjectID', p_IntegrationObjectID_8a4ac1e2,
    'Name', p_Name_8a4ac1e2,
    'DisplayName', p_DisplayName_8a4ac1e2,
    'Description', p_Description_8a4ac1e2,
    'Category', p_Category_8a4ac1e2,
    'Type', p_Type_8a4ac1e2,
    'Length', p_Length_8a4ac1e2,
    'Precision', p_Precision_8a4ac1e2,
    'Scale', p_Scale_8a4ac1e2,
    'AllowsNull', p_AllowsNull_8a4ac1e2,
    'DefaultValue', p_DefaultValue_8a4ac1e2,
    'IsPrimaryKey', p_IsPrimaryKey_8a4ac1e2,
    'IsUniqueKey', p_IsUniqueKey_8a4ac1e2,
    'IsReadOnly', p_IsReadOnly_8a4ac1e2,
    'IsRequired', p_IsRequired_8a4ac1e2,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_8a4ac1e2,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_8a4ac1e2,
    'Sequence', p_Sequence_8a4ac1e2,
    'Configuration', p_Configuration_8a4ac1e2,
    'Status', p_Status_8a4ac1e2,
    'IsCustom', p_IsCustom_8a4ac1e2,
    'MetadataSource', p_MetadataSource_8a4ac1e2
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_8a4ac1e2, p_IntegrationObjectID := p_IntegrationObjectID_8a4ac1e2, p_Name := p_Name_8a4ac1e2, p_DisplayName := p_DisplayName_8a4ac1e2, p_Description := p_Description_8a4ac1e2, p_Category := p_Category_8a4ac1e2, p_Category_Clear := TRUE, p_Type := p_Type_8a4ac1e2, p_Length := p_Length_8a4ac1e2, p_Precision := p_Precision_8a4ac1e2, p_Precision_Clear := TRUE, p_Scale := p_Scale_8a4ac1e2, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_8a4ac1e2, p_DefaultValue := p_DefaultValue_8a4ac1e2, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_8a4ac1e2, p_IsUniqueKey := p_IsUniqueKey_8a4ac1e2, p_IsReadOnly := p_IsReadOnly_8a4ac1e2, p_IsRequired := p_IsRequired_8a4ac1e2, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_8a4ac1e2, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_8a4ac1e2, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_8a4ac1e2, p_Configuration := p_Configuration_8a4ac1e2, p_Configuration_Clear := TRUE, p_Status := p_Status_8a4ac1e2, p_IsCustom := p_IsCustom_8a4ac1e2, p_MetadataSource := p_MetadataSource_8a4ac1e2);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_26eaf4dc UUID;
  p_IntegrationObjectID_26eaf4dc UUID;
  p_Name_26eaf4dc VARCHAR(255);
  p_DisplayName_26eaf4dc VARCHAR(255);
  p_Description_26eaf4dc TEXT;
  p_Category_26eaf4dc VARCHAR(100);
  p_Type_26eaf4dc VARCHAR(100);
  p_Length_26eaf4dc INTEGER;
  p_Precision_26eaf4dc INTEGER;
  p_Scale_26eaf4dc INTEGER;
  p_AllowsNull_26eaf4dc BOOLEAN;
  p_DefaultValue_26eaf4dc VARCHAR(255);
  p_IsPrimaryKey_26eaf4dc BOOLEAN;
  p_IsUniqueKey_26eaf4dc BOOLEAN;
  p_IsReadOnly_26eaf4dc BOOLEAN;
  p_IsRequired_26eaf4dc BOOLEAN;
  p_RelatedIntegrationObjectID_26eaf4dc UUID;
  p_RelatedIntegrationObjectFieldName_26eaf4dc VARCHAR(255);
  p_Sequence_26eaf4dc INTEGER;
  p_Configuration_26eaf4dc TEXT;
  p_Status_26eaf4dc VARCHAR(25);
  p_IsCustom_26eaf4dc BOOLEAN;
  p_MetadataSource_26eaf4dc VARCHAR(20);
BEGIN
  p_ID_26eaf4dc := '8C3A5A61-F5F1-4447-92E8-16F3289D94BD';
  p_IntegrationObjectID_26eaf4dc := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_26eaf4dc := 'parentId';
  p_DisplayName_26eaf4dc := 'Parent ID';
  p_Description_26eaf4dc := 'Parent version ID when nested as a sub-version.';
  p_Type_26eaf4dc := 'TEXT';
  p_Length_26eaf4dc := 64;
  p_AllowsNull_26eaf4dc := TRUE;
  p_IsPrimaryKey_26eaf4dc := FALSE;
  p_IsUniqueKey_26eaf4dc := FALSE;
  p_IsReadOnly_26eaf4dc := TRUE;
  p_IsRequired_26eaf4dc := FALSE;
  p_Sequence_26eaf4dc := 2;
  p_Status_26eaf4dc := 'Active';
  p_IsCustom_26eaf4dc := FALSE;
  p_MetadataSource_26eaf4dc := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_26eaf4dc,
    'IntegrationObjectID', p_IntegrationObjectID_26eaf4dc,
    'Name', p_Name_26eaf4dc,
    'DisplayName', p_DisplayName_26eaf4dc,
    'Description', p_Description_26eaf4dc,
    'Category', p_Category_26eaf4dc,
    'Type', p_Type_26eaf4dc,
    'Length', p_Length_26eaf4dc,
    'Precision', p_Precision_26eaf4dc,
    'Scale', p_Scale_26eaf4dc,
    'AllowsNull', p_AllowsNull_26eaf4dc,
    'DefaultValue', p_DefaultValue_26eaf4dc,
    'IsPrimaryKey', p_IsPrimaryKey_26eaf4dc,
    'IsUniqueKey', p_IsUniqueKey_26eaf4dc,
    'IsReadOnly', p_IsReadOnly_26eaf4dc,
    'IsRequired', p_IsRequired_26eaf4dc,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_26eaf4dc,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_26eaf4dc,
    'Sequence', p_Sequence_26eaf4dc,
    'Configuration', p_Configuration_26eaf4dc,
    'Status', p_Status_26eaf4dc,
    'IsCustom', p_IsCustom_26eaf4dc,
    'MetadataSource', p_MetadataSource_26eaf4dc
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_26eaf4dc, p_IntegrationObjectID := p_IntegrationObjectID_26eaf4dc, p_Name := p_Name_26eaf4dc, p_DisplayName := p_DisplayName_26eaf4dc, p_Description := p_Description_26eaf4dc, p_Category := p_Category_26eaf4dc, p_Category_Clear := TRUE, p_Type := p_Type_26eaf4dc, p_Length := p_Length_26eaf4dc, p_Precision := p_Precision_26eaf4dc, p_Precision_Clear := TRUE, p_Scale := p_Scale_26eaf4dc, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_26eaf4dc, p_DefaultValue := p_DefaultValue_26eaf4dc, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_26eaf4dc, p_IsUniqueKey := p_IsUniqueKey_26eaf4dc, p_IsReadOnly := p_IsReadOnly_26eaf4dc, p_IsRequired := p_IsRequired_26eaf4dc, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_26eaf4dc, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_26eaf4dc, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_26eaf4dc, p_Configuration := p_Configuration_26eaf4dc, p_Configuration_Clear := TRUE, p_Status := p_Status_26eaf4dc, p_IsCustom := p_IsCustom_26eaf4dc, p_MetadataSource := p_MetadataSource_26eaf4dc);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_d30cd9bf UUID;
  p_IntegrationObjectID_d30cd9bf UUID;
  p_Name_d30cd9bf VARCHAR(255);
  p_DisplayName_d30cd9bf VARCHAR(255);
  p_Description_d30cd9bf TEXT;
  p_Category_d30cd9bf VARCHAR(100);
  p_Type_d30cd9bf VARCHAR(100);
  p_Length_d30cd9bf INTEGER;
  p_Precision_d30cd9bf INTEGER;
  p_Scale_d30cd9bf INTEGER;
  p_AllowsNull_d30cd9bf BOOLEAN;
  p_DefaultValue_d30cd9bf VARCHAR(255);
  p_IsPrimaryKey_d30cd9bf BOOLEAN;
  p_IsUniqueKey_d30cd9bf BOOLEAN;
  p_IsReadOnly_d30cd9bf BOOLEAN;
  p_IsRequired_d30cd9bf BOOLEAN;
  p_RelatedIntegrationObjectID_d30cd9bf UUID;
  p_RelatedIntegrationObjectFieldName_d30cd9bf VARCHAR(255);
  p_Sequence_d30cd9bf INTEGER;
  p_Configuration_d30cd9bf TEXT;
  p_Status_d30cd9bf VARCHAR(25);
  p_IsCustom_d30cd9bf BOOLEAN;
  p_MetadataSource_d30cd9bf VARCHAR(20);
BEGIN
  p_ID_d30cd9bf := 'FC01681A-80E5-4517-A7D4-4B4802A4A609';
  p_IntegrationObjectID_d30cd9bf := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_d30cd9bf := 'name';
  p_DisplayName_d30cd9bf := 'Name';
  p_Description_d30cd9bf := 'Full version name.';
  p_Type_d30cd9bf := 'TEXT';
  p_Length_d30cd9bf := 255;
  p_AllowsNull_d30cd9bf := TRUE;
  p_IsPrimaryKey_d30cd9bf := FALSE;
  p_IsUniqueKey_d30cd9bf := FALSE;
  p_IsReadOnly_d30cd9bf := TRUE;
  p_IsRequired_d30cd9bf := FALSE;
  p_Sequence_d30cd9bf := 3;
  p_Status_d30cd9bf := 'Active';
  p_IsCustom_d30cd9bf := FALSE;
  p_MetadataSource_d30cd9bf := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_d30cd9bf,
    'IntegrationObjectID', p_IntegrationObjectID_d30cd9bf,
    'Name', p_Name_d30cd9bf,
    'DisplayName', p_DisplayName_d30cd9bf,
    'Description', p_Description_d30cd9bf,
    'Category', p_Category_d30cd9bf,
    'Type', p_Type_d30cd9bf,
    'Length', p_Length_d30cd9bf,
    'Precision', p_Precision_d30cd9bf,
    'Scale', p_Scale_d30cd9bf,
    'AllowsNull', p_AllowsNull_d30cd9bf,
    'DefaultValue', p_DefaultValue_d30cd9bf,
    'IsPrimaryKey', p_IsPrimaryKey_d30cd9bf,
    'IsUniqueKey', p_IsUniqueKey_d30cd9bf,
    'IsReadOnly', p_IsReadOnly_d30cd9bf,
    'IsRequired', p_IsRequired_d30cd9bf,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_d30cd9bf,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_d30cd9bf,
    'Sequence', p_Sequence_d30cd9bf,
    'Configuration', p_Configuration_d30cd9bf,
    'Status', p_Status_d30cd9bf,
    'IsCustom', p_IsCustom_d30cd9bf,
    'MetadataSource', p_MetadataSource_d30cd9bf
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_d30cd9bf, p_IntegrationObjectID := p_IntegrationObjectID_d30cd9bf, p_Name := p_Name_d30cd9bf, p_DisplayName := p_DisplayName_d30cd9bf, p_Description := p_Description_d30cd9bf, p_Category := p_Category_d30cd9bf, p_Category_Clear := TRUE, p_Type := p_Type_d30cd9bf, p_Length := p_Length_d30cd9bf, p_Precision := p_Precision_d30cd9bf, p_Precision_Clear := TRUE, p_Scale := p_Scale_d30cd9bf, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_d30cd9bf, p_DefaultValue := p_DefaultValue_d30cd9bf, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_d30cd9bf, p_IsUniqueKey := p_IsUniqueKey_d30cd9bf, p_IsReadOnly := p_IsReadOnly_d30cd9bf, p_IsRequired := p_IsRequired_d30cd9bf, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_d30cd9bf, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_d30cd9bf, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_d30cd9bf, p_Configuration := p_Configuration_d30cd9bf, p_Configuration_Clear := TRUE, p_Status := p_Status_d30cd9bf, p_IsCustom := p_IsCustom_d30cd9bf, p_MetadataSource := p_MetadataSource_d30cd9bf);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_26625c58 UUID;
  p_IntegrationObjectID_26625c58 UUID;
  p_Name_26625c58 VARCHAR(255);
  p_DisplayName_26625c58 VARCHAR(255);
  p_Description_26625c58 TEXT;
  p_Category_26625c58 VARCHAR(100);
  p_Type_26625c58 VARCHAR(100);
  p_Length_26625c58 INTEGER;
  p_Precision_26625c58 INTEGER;
  p_Scale_26625c58 INTEGER;
  p_AllowsNull_26625c58 BOOLEAN;
  p_DefaultValue_26625c58 VARCHAR(255);
  p_IsPrimaryKey_26625c58 BOOLEAN;
  p_IsUniqueKey_26625c58 BOOLEAN;
  p_IsReadOnly_26625c58 BOOLEAN;
  p_IsRequired_26625c58 BOOLEAN;
  p_RelatedIntegrationObjectID_26625c58 UUID;
  p_RelatedIntegrationObjectFieldName_26625c58 VARCHAR(255);
  p_Sequence_26625c58 INTEGER;
  p_Configuration_26625c58 TEXT;
  p_Status_26625c58 VARCHAR(25);
  p_IsCustom_26625c58 BOOLEAN;
  p_MetadataSource_26625c58 VARCHAR(20);
BEGIN
  p_ID_26625c58 := '1A1DF488-6688-4C1E-B172-BB8B963D1570';
  p_IntegrationObjectID_26625c58 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_26625c58 := 'shortName';
  p_DisplayName_26625c58 := 'Short Name';
  p_Description_26625c58 := 'Abbreviated version name.';
  p_Type_26625c58 := 'TEXT';
  p_Length_26625c58 := 128;
  p_AllowsNull_26625c58 := TRUE;
  p_IsPrimaryKey_26625c58 := FALSE;
  p_IsUniqueKey_26625c58 := FALSE;
  p_IsReadOnly_26625c58 := TRUE;
  p_IsRequired_26625c58 := FALSE;
  p_Sequence_26625c58 := 4;
  p_Status_26625c58 := 'Active';
  p_IsCustom_26625c58 := FALSE;
  p_MetadataSource_26625c58 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_26625c58,
    'IntegrationObjectID', p_IntegrationObjectID_26625c58,
    'Name', p_Name_26625c58,
    'DisplayName', p_DisplayName_26625c58,
    'Description', p_Description_26625c58,
    'Category', p_Category_26625c58,
    'Type', p_Type_26625c58,
    'Length', p_Length_26625c58,
    'Precision', p_Precision_26625c58,
    'Scale', p_Scale_26625c58,
    'AllowsNull', p_AllowsNull_26625c58,
    'DefaultValue', p_DefaultValue_26625c58,
    'IsPrimaryKey', p_IsPrimaryKey_26625c58,
    'IsUniqueKey', p_IsUniqueKey_26625c58,
    'IsReadOnly', p_IsReadOnly_26625c58,
    'IsRequired', p_IsRequired_26625c58,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_26625c58,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_26625c58,
    'Sequence', p_Sequence_26625c58,
    'Configuration', p_Configuration_26625c58,
    'Status', p_Status_26625c58,
    'IsCustom', p_IsCustom_26625c58,
    'MetadataSource', p_MetadataSource_26625c58
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_26625c58, p_IntegrationObjectID := p_IntegrationObjectID_26625c58, p_Name := p_Name_26625c58, p_DisplayName := p_DisplayName_26625c58, p_Description := p_Description_26625c58, p_Category := p_Category_26625c58, p_Category_Clear := TRUE, p_Type := p_Type_26625c58, p_Length := p_Length_26625c58, p_Precision := p_Precision_26625c58, p_Precision_Clear := TRUE, p_Scale := p_Scale_26625c58, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_26625c58, p_DefaultValue := p_DefaultValue_26625c58, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_26625c58, p_IsUniqueKey := p_IsUniqueKey_26625c58, p_IsReadOnly := p_IsReadOnly_26625c58, p_IsRequired := p_IsRequired_26625c58, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_26625c58, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_26625c58, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_26625c58, p_Configuration := p_Configuration_26625c58, p_Configuration_Clear := TRUE, p_Status := p_Status_26625c58, p_IsCustom := p_IsCustom_26625c58, p_MetadataSource := p_MetadataSource_26625c58);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_de52499b UUID;
  p_IntegrationObjectID_de52499b UUID;
  p_Name_de52499b VARCHAR(255);
  p_DisplayName_de52499b VARCHAR(255);
  p_Description_de52499b TEXT;
  p_Category_de52499b VARCHAR(100);
  p_Type_de52499b VARCHAR(100);
  p_Length_de52499b INTEGER;
  p_Precision_de52499b INTEGER;
  p_Scale_de52499b INTEGER;
  p_AllowsNull_de52499b BOOLEAN;
  p_DefaultValue_de52499b VARCHAR(255);
  p_IsPrimaryKey_de52499b BOOLEAN;
  p_IsUniqueKey_de52499b BOOLEAN;
  p_IsReadOnly_de52499b BOOLEAN;
  p_IsRequired_de52499b BOOLEAN;
  p_RelatedIntegrationObjectID_de52499b UUID;
  p_RelatedIntegrationObjectFieldName_de52499b VARCHAR(255);
  p_Sequence_de52499b INTEGER;
  p_Configuration_de52499b TEXT;
  p_Status_de52499b VARCHAR(25);
  p_IsCustom_de52499b BOOLEAN;
  p_MetadataSource_de52499b VARCHAR(20);
BEGIN
  p_ID_de52499b := '57036FC0-22D9-4B56-927B-55D58907BAE5';
  p_IntegrationObjectID_de52499b := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_de52499b := 'type';
  p_DisplayName_de52499b := 'Type';
  p_Description_de52499b := 'Version category such as ACTUALS or PLAN.';
  p_Type_de52499b := 'TEXT';
  p_Length_de52499b := 64;
  p_AllowsNull_de52499b := TRUE;
  p_IsPrimaryKey_de52499b := FALSE;
  p_IsUniqueKey_de52499b := FALSE;
  p_IsReadOnly_de52499b := TRUE;
  p_IsRequired_de52499b := FALSE;
  p_Sequence_de52499b := 5;
  p_Status_de52499b := 'Active';
  p_IsCustom_de52499b := FALSE;
  p_MetadataSource_de52499b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_de52499b,
    'IntegrationObjectID', p_IntegrationObjectID_de52499b,
    'Name', p_Name_de52499b,
    'DisplayName', p_DisplayName_de52499b,
    'Description', p_Description_de52499b,
    'Category', p_Category_de52499b,
    'Type', p_Type_de52499b,
    'Length', p_Length_de52499b,
    'Precision', p_Precision_de52499b,
    'Scale', p_Scale_de52499b,
    'AllowsNull', p_AllowsNull_de52499b,
    'DefaultValue', p_DefaultValue_de52499b,
    'IsPrimaryKey', p_IsPrimaryKey_de52499b,
    'IsUniqueKey', p_IsUniqueKey_de52499b,
    'IsReadOnly', p_IsReadOnly_de52499b,
    'IsRequired', p_IsRequired_de52499b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_de52499b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_de52499b,
    'Sequence', p_Sequence_de52499b,
    'Configuration', p_Configuration_de52499b,
    'Status', p_Status_de52499b,
    'IsCustom', p_IsCustom_de52499b,
    'MetadataSource', p_MetadataSource_de52499b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_de52499b, p_IntegrationObjectID := p_IntegrationObjectID_de52499b, p_Name := p_Name_de52499b, p_DisplayName := p_DisplayName_de52499b, p_Description := p_Description_de52499b, p_Category := p_Category_de52499b, p_Category_Clear := TRUE, p_Type := p_Type_de52499b, p_Length := p_Length_de52499b, p_Precision := p_Precision_de52499b, p_Precision_Clear := TRUE, p_Scale := p_Scale_de52499b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_de52499b, p_DefaultValue := p_DefaultValue_de52499b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_de52499b, p_IsUniqueKey := p_IsUniqueKey_de52499b, p_IsReadOnly := p_IsReadOnly_de52499b, p_IsRequired := p_IsRequired_de52499b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_de52499b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_de52499b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_de52499b, p_Configuration := p_Configuration_de52499b, p_Configuration_Clear := TRUE, p_Status := p_Status_de52499b, p_IsCustom := p_IsCustom_de52499b, p_MetadataSource := p_MetadataSource_de52499b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_7aaa92c0 UUID;
  p_IntegrationObjectID_7aaa92c0 UUID;
  p_Name_7aaa92c0 VARCHAR(255);
  p_DisplayName_7aaa92c0 VARCHAR(255);
  p_Description_7aaa92c0 TEXT;
  p_Category_7aaa92c0 VARCHAR(100);
  p_Type_7aaa92c0 VARCHAR(100);
  p_Length_7aaa92c0 INTEGER;
  p_Precision_7aaa92c0 INTEGER;
  p_Scale_7aaa92c0 INTEGER;
  p_AllowsNull_7aaa92c0 BOOLEAN;
  p_DefaultValue_7aaa92c0 VARCHAR(255);
  p_IsPrimaryKey_7aaa92c0 BOOLEAN;
  p_IsUniqueKey_7aaa92c0 BOOLEAN;
  p_IsReadOnly_7aaa92c0 BOOLEAN;
  p_IsRequired_7aaa92c0 BOOLEAN;
  p_RelatedIntegrationObjectID_7aaa92c0 UUID;
  p_RelatedIntegrationObjectFieldName_7aaa92c0 VARCHAR(255);
  p_Sequence_7aaa92c0 INTEGER;
  p_Configuration_7aaa92c0 TEXT;
  p_Status_7aaa92c0 VARCHAR(25);
  p_IsCustom_7aaa92c0 BOOLEAN;
  p_MetadataSource_7aaa92c0 VARCHAR(20);
BEGIN
  p_ID_7aaa92c0 := '6333B162-F08C-43DC-A066-142494207A6C';
  p_IntegrationObjectID_7aaa92c0 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_7aaa92c0 := 'isVirtual';
  p_DisplayName_7aaa92c0 := 'Is Virtual';
  p_Description_7aaa92c0 := 'Whether the version is a virtual calculated version.';
  p_Type_7aaa92c0 := 'boolean';
  p_AllowsNull_7aaa92c0 := TRUE;
  p_IsPrimaryKey_7aaa92c0 := FALSE;
  p_IsUniqueKey_7aaa92c0 := FALSE;
  p_IsReadOnly_7aaa92c0 := TRUE;
  p_IsRequired_7aaa92c0 := FALSE;
  p_Sequence_7aaa92c0 := 6;
  p_Status_7aaa92c0 := 'Active';
  p_IsCustom_7aaa92c0 := FALSE;
  p_MetadataSource_7aaa92c0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_7aaa92c0,
    'IntegrationObjectID', p_IntegrationObjectID_7aaa92c0,
    'Name', p_Name_7aaa92c0,
    'DisplayName', p_DisplayName_7aaa92c0,
    'Description', p_Description_7aaa92c0,
    'Category', p_Category_7aaa92c0,
    'Type', p_Type_7aaa92c0,
    'Length', p_Length_7aaa92c0,
    'Precision', p_Precision_7aaa92c0,
    'Scale', p_Scale_7aaa92c0,
    'AllowsNull', p_AllowsNull_7aaa92c0,
    'DefaultValue', p_DefaultValue_7aaa92c0,
    'IsPrimaryKey', p_IsPrimaryKey_7aaa92c0,
    'IsUniqueKey', p_IsUniqueKey_7aaa92c0,
    'IsReadOnly', p_IsReadOnly_7aaa92c0,
    'IsRequired', p_IsRequired_7aaa92c0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_7aaa92c0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_7aaa92c0,
    'Sequence', p_Sequence_7aaa92c0,
    'Configuration', p_Configuration_7aaa92c0,
    'Status', p_Status_7aaa92c0,
    'IsCustom', p_IsCustom_7aaa92c0,
    'MetadataSource', p_MetadataSource_7aaa92c0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_7aaa92c0, p_IntegrationObjectID := p_IntegrationObjectID_7aaa92c0, p_Name := p_Name_7aaa92c0, p_DisplayName := p_DisplayName_7aaa92c0, p_Description := p_Description_7aaa92c0, p_Category := p_Category_7aaa92c0, p_Category_Clear := TRUE, p_Type := p_Type_7aaa92c0, p_Length := p_Length_7aaa92c0, p_Length_Clear := TRUE, p_Precision := p_Precision_7aaa92c0, p_Precision_Clear := TRUE, p_Scale := p_Scale_7aaa92c0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_7aaa92c0, p_DefaultValue := p_DefaultValue_7aaa92c0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_7aaa92c0, p_IsUniqueKey := p_IsUniqueKey_7aaa92c0, p_IsReadOnly := p_IsReadOnly_7aaa92c0, p_IsRequired := p_IsRequired_7aaa92c0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_7aaa92c0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_7aaa92c0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_7aaa92c0, p_Configuration := p_Configuration_7aaa92c0, p_Configuration_Clear := TRUE, p_Status := p_Status_7aaa92c0, p_IsCustom := p_IsCustom_7aaa92c0, p_MetadataSource := p_MetadataSource_7aaa92c0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5b28c1b3 UUID;
  p_IntegrationObjectID_5b28c1b3 UUID;
  p_Name_5b28c1b3 VARCHAR(255);
  p_DisplayName_5b28c1b3 VARCHAR(255);
  p_Description_5b28c1b3 TEXT;
  p_Category_5b28c1b3 VARCHAR(100);
  p_Type_5b28c1b3 VARCHAR(100);
  p_Length_5b28c1b3 INTEGER;
  p_Precision_5b28c1b3 INTEGER;
  p_Scale_5b28c1b3 INTEGER;
  p_AllowsNull_5b28c1b3 BOOLEAN;
  p_DefaultValue_5b28c1b3 VARCHAR(255);
  p_IsPrimaryKey_5b28c1b3 BOOLEAN;
  p_IsUniqueKey_5b28c1b3 BOOLEAN;
  p_IsReadOnly_5b28c1b3 BOOLEAN;
  p_IsRequired_5b28c1b3 BOOLEAN;
  p_RelatedIntegrationObjectID_5b28c1b3 UUID;
  p_RelatedIntegrationObjectFieldName_5b28c1b3 VARCHAR(255);
  p_Sequence_5b28c1b3 INTEGER;
  p_Configuration_5b28c1b3 TEXT;
  p_Status_5b28c1b3 VARCHAR(25);
  p_IsCustom_5b28c1b3 BOOLEAN;
  p_MetadataSource_5b28c1b3 VARCHAR(20);
BEGIN
  p_ID_5b28c1b3 := '346FC7F8-265C-470B-A7E5-4BC8BCFD40FA';
  p_IntegrationObjectID_5b28c1b3 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_5b28c1b3 := 'description';
  p_DisplayName_5b28c1b3 := 'Description';
  p_Description_5b28c1b3 := 'Version description text.';
  p_Type_5b28c1b3 := 'TEXT';
  p_Length_5b28c1b3 := 4000;
  p_AllowsNull_5b28c1b3 := TRUE;
  p_IsPrimaryKey_5b28c1b3 := FALSE;
  p_IsUniqueKey_5b28c1b3 := FALSE;
  p_IsReadOnly_5b28c1b3 := TRUE;
  p_IsRequired_5b28c1b3 := FALSE;
  p_Sequence_5b28c1b3 := 7;
  p_Status_5b28c1b3 := 'Active';
  p_IsCustom_5b28c1b3 := FALSE;
  p_MetadataSource_5b28c1b3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5b28c1b3,
    'IntegrationObjectID', p_IntegrationObjectID_5b28c1b3,
    'Name', p_Name_5b28c1b3,
    'DisplayName', p_DisplayName_5b28c1b3,
    'Description', p_Description_5b28c1b3,
    'Category', p_Category_5b28c1b3,
    'Type', p_Type_5b28c1b3,
    'Length', p_Length_5b28c1b3,
    'Precision', p_Precision_5b28c1b3,
    'Scale', p_Scale_5b28c1b3,
    'AllowsNull', p_AllowsNull_5b28c1b3,
    'DefaultValue', p_DefaultValue_5b28c1b3,
    'IsPrimaryKey', p_IsPrimaryKey_5b28c1b3,
    'IsUniqueKey', p_IsUniqueKey_5b28c1b3,
    'IsReadOnly', p_IsReadOnly_5b28c1b3,
    'IsRequired', p_IsRequired_5b28c1b3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5b28c1b3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5b28c1b3,
    'Sequence', p_Sequence_5b28c1b3,
    'Configuration', p_Configuration_5b28c1b3,
    'Status', p_Status_5b28c1b3,
    'IsCustom', p_IsCustom_5b28c1b3,
    'MetadataSource', p_MetadataSource_5b28c1b3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5b28c1b3, p_IntegrationObjectID := p_IntegrationObjectID_5b28c1b3, p_Name := p_Name_5b28c1b3, p_DisplayName := p_DisplayName_5b28c1b3, p_Description := p_Description_5b28c1b3, p_Category := p_Category_5b28c1b3, p_Category_Clear := TRUE, p_Type := p_Type_5b28c1b3, p_Length := p_Length_5b28c1b3, p_Precision := p_Precision_5b28c1b3, p_Precision_Clear := TRUE, p_Scale := p_Scale_5b28c1b3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5b28c1b3, p_DefaultValue := p_DefaultValue_5b28c1b3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5b28c1b3, p_IsUniqueKey := p_IsUniqueKey_5b28c1b3, p_IsReadOnly := p_IsReadOnly_5b28c1b3, p_IsRequired := p_IsRequired_5b28c1b3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5b28c1b3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5b28c1b3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5b28c1b3, p_Configuration := p_Configuration_5b28c1b3, p_Configuration_Clear := TRUE, p_Status := p_Status_5b28c1b3, p_IsCustom := p_IsCustom_5b28c1b3, p_MetadataSource := p_MetadataSource_5b28c1b3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f18c2b7b UUID;
  p_IntegrationObjectID_f18c2b7b UUID;
  p_Name_f18c2b7b VARCHAR(255);
  p_DisplayName_f18c2b7b VARCHAR(255);
  p_Description_f18c2b7b TEXT;
  p_Category_f18c2b7b VARCHAR(100);
  p_Type_f18c2b7b VARCHAR(100);
  p_Length_f18c2b7b INTEGER;
  p_Precision_f18c2b7b INTEGER;
  p_Scale_f18c2b7b INTEGER;
  p_AllowsNull_f18c2b7b BOOLEAN;
  p_DefaultValue_f18c2b7b VARCHAR(255);
  p_IsPrimaryKey_f18c2b7b BOOLEAN;
  p_IsUniqueKey_f18c2b7b BOOLEAN;
  p_IsReadOnly_f18c2b7b BOOLEAN;
  p_IsRequired_f18c2b7b BOOLEAN;
  p_RelatedIntegrationObjectID_f18c2b7b UUID;
  p_RelatedIntegrationObjectFieldName_f18c2b7b VARCHAR(255);
  p_Sequence_f18c2b7b INTEGER;
  p_Configuration_f18c2b7b TEXT;
  p_Status_f18c2b7b VARCHAR(25);
  p_IsCustom_f18c2b7b BOOLEAN;
  p_MetadataSource_f18c2b7b VARCHAR(20);
BEGIN
  p_ID_f18c2b7b := 'D57F3158-509E-4589-8D48-EB2FE59109E9';
  p_IntegrationObjectID_f18c2b7b := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_f18c2b7b := 'isDefaultVersion';
  p_DisplayName_f18c2b7b := 'Is Default Version';
  p_Description_f18c2b7b := 'Whether this is the default version on the instance.';
  p_Type_f18c2b7b := 'boolean';
  p_AllowsNull_f18c2b7b := TRUE;
  p_IsPrimaryKey_f18c2b7b := FALSE;
  p_IsUniqueKey_f18c2b7b := FALSE;
  p_IsReadOnly_f18c2b7b := TRUE;
  p_IsRequired_f18c2b7b := FALSE;
  p_Sequence_f18c2b7b := 8;
  p_Status_f18c2b7b := 'Active';
  p_IsCustom_f18c2b7b := FALSE;
  p_MetadataSource_f18c2b7b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f18c2b7b,
    'IntegrationObjectID', p_IntegrationObjectID_f18c2b7b,
    'Name', p_Name_f18c2b7b,
    'DisplayName', p_DisplayName_f18c2b7b,
    'Description', p_Description_f18c2b7b,
    'Category', p_Category_f18c2b7b,
    'Type', p_Type_f18c2b7b,
    'Length', p_Length_f18c2b7b,
    'Precision', p_Precision_f18c2b7b,
    'Scale', p_Scale_f18c2b7b,
    'AllowsNull', p_AllowsNull_f18c2b7b,
    'DefaultValue', p_DefaultValue_f18c2b7b,
    'IsPrimaryKey', p_IsPrimaryKey_f18c2b7b,
    'IsUniqueKey', p_IsUniqueKey_f18c2b7b,
    'IsReadOnly', p_IsReadOnly_f18c2b7b,
    'IsRequired', p_IsRequired_f18c2b7b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f18c2b7b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f18c2b7b,
    'Sequence', p_Sequence_f18c2b7b,
    'Configuration', p_Configuration_f18c2b7b,
    'Status', p_Status_f18c2b7b,
    'IsCustom', p_IsCustom_f18c2b7b,
    'MetadataSource', p_MetadataSource_f18c2b7b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f18c2b7b, p_IntegrationObjectID := p_IntegrationObjectID_f18c2b7b, p_Name := p_Name_f18c2b7b, p_DisplayName := p_DisplayName_f18c2b7b, p_Description := p_Description_f18c2b7b, p_Category := p_Category_f18c2b7b, p_Category_Clear := TRUE, p_Type := p_Type_f18c2b7b, p_Length := p_Length_f18c2b7b, p_Length_Clear := TRUE, p_Precision := p_Precision_f18c2b7b, p_Precision_Clear := TRUE, p_Scale := p_Scale_f18c2b7b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f18c2b7b, p_DefaultValue := p_DefaultValue_f18c2b7b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f18c2b7b, p_IsUniqueKey := p_IsUniqueKey_f18c2b7b, p_IsReadOnly := p_IsReadOnly_f18c2b7b, p_IsRequired := p_IsRequired_f18c2b7b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f18c2b7b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f18c2b7b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f18c2b7b, p_Configuration := p_Configuration_f18c2b7b, p_Configuration_Clear := TRUE, p_Status := p_Status_f18c2b7b, p_IsCustom := p_IsCustom_f18c2b7b, p_MetadataSource := p_MetadataSource_f18c2b7b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_d9494031 UUID;
  p_IntegrationObjectID_d9494031 UUID;
  p_Name_d9494031 VARCHAR(255);
  p_DisplayName_d9494031 VARCHAR(255);
  p_Description_d9494031 TEXT;
  p_Category_d9494031 VARCHAR(100);
  p_Type_d9494031 VARCHAR(100);
  p_Length_d9494031 INTEGER;
  p_Precision_d9494031 INTEGER;
  p_Scale_d9494031 INTEGER;
  p_AllowsNull_d9494031 BOOLEAN;
  p_DefaultValue_d9494031 VARCHAR(255);
  p_IsPrimaryKey_d9494031 BOOLEAN;
  p_IsUniqueKey_d9494031 BOOLEAN;
  p_IsReadOnly_d9494031 BOOLEAN;
  p_IsRequired_d9494031 BOOLEAN;
  p_RelatedIntegrationObjectID_d9494031 UUID;
  p_RelatedIntegrationObjectFieldName_d9494031 VARCHAR(255);
  p_Sequence_d9494031 INTEGER;
  p_Configuration_d9494031 TEXT;
  p_Status_d9494031 VARCHAR(25);
  p_IsCustom_d9494031 BOOLEAN;
  p_MetadataSource_d9494031 VARCHAR(20);
BEGIN
  p_ID_d9494031 := '8525959B-AD56-438F-8E64-6E8D9849D150';
  p_IntegrationObjectID_d9494031 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_d9494031 := 'isLocked';
  p_DisplayName_d9494031 := 'Is Locked';
  p_Description_d9494031 := 'Whether data edits are locked on this version.';
  p_Type_d9494031 := 'boolean';
  p_AllowsNull_d9494031 := TRUE;
  p_IsPrimaryKey_d9494031 := FALSE;
  p_IsUniqueKey_d9494031 := FALSE;
  p_IsReadOnly_d9494031 := TRUE;
  p_IsRequired_d9494031 := FALSE;
  p_Sequence_d9494031 := 9;
  p_Status_d9494031 := 'Active';
  p_IsCustom_d9494031 := FALSE;
  p_MetadataSource_d9494031 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_d9494031,
    'IntegrationObjectID', p_IntegrationObjectID_d9494031,
    'Name', p_Name_d9494031,
    'DisplayName', p_DisplayName_d9494031,
    'Description', p_Description_d9494031,
    'Category', p_Category_d9494031,
    'Type', p_Type_d9494031,
    'Length', p_Length_d9494031,
    'Precision', p_Precision_d9494031,
    'Scale', p_Scale_d9494031,
    'AllowsNull', p_AllowsNull_d9494031,
    'DefaultValue', p_DefaultValue_d9494031,
    'IsPrimaryKey', p_IsPrimaryKey_d9494031,
    'IsUniqueKey', p_IsUniqueKey_d9494031,
    'IsReadOnly', p_IsReadOnly_d9494031,
    'IsRequired', p_IsRequired_d9494031,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_d9494031,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_d9494031,
    'Sequence', p_Sequence_d9494031,
    'Configuration', p_Configuration_d9494031,
    'Status', p_Status_d9494031,
    'IsCustom', p_IsCustom_d9494031,
    'MetadataSource', p_MetadataSource_d9494031
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_d9494031, p_IntegrationObjectID := p_IntegrationObjectID_d9494031, p_Name := p_Name_d9494031, p_DisplayName := p_DisplayName_d9494031, p_Description := p_Description_d9494031, p_Category := p_Category_d9494031, p_Category_Clear := TRUE, p_Type := p_Type_d9494031, p_Length := p_Length_d9494031, p_Length_Clear := TRUE, p_Precision := p_Precision_d9494031, p_Precision_Clear := TRUE, p_Scale := p_Scale_d9494031, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_d9494031, p_DefaultValue := p_DefaultValue_d9494031, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_d9494031, p_IsUniqueKey := p_IsUniqueKey_d9494031, p_IsReadOnly := p_IsReadOnly_d9494031, p_IsRequired := p_IsRequired_d9494031, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_d9494031, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_d9494031, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_d9494031, p_Configuration := p_Configuration_d9494031, p_Configuration_Clear := TRUE, p_Status := p_Status_d9494031, p_IsCustom := p_IsCustom_d9494031, p_MetadataSource := p_MetadataSource_d9494031);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_8ea935c4 UUID;
  p_IntegrationObjectID_8ea935c4 UUID;
  p_Name_8ea935c4 VARCHAR(255);
  p_DisplayName_8ea935c4 VARCHAR(255);
  p_Description_8ea935c4 TEXT;
  p_Category_8ea935c4 VARCHAR(100);
  p_Type_8ea935c4 VARCHAR(100);
  p_Length_8ea935c4 INTEGER;
  p_Precision_8ea935c4 INTEGER;
  p_Scale_8ea935c4 INTEGER;
  p_AllowsNull_8ea935c4 BOOLEAN;
  p_DefaultValue_8ea935c4 VARCHAR(255);
  p_IsPrimaryKey_8ea935c4 BOOLEAN;
  p_IsUniqueKey_8ea935c4 BOOLEAN;
  p_IsReadOnly_8ea935c4 BOOLEAN;
  p_IsRequired_8ea935c4 BOOLEAN;
  p_RelatedIntegrationObjectID_8ea935c4 UUID;
  p_RelatedIntegrationObjectFieldName_8ea935c4 VARCHAR(255);
  p_Sequence_8ea935c4 INTEGER;
  p_Configuration_8ea935c4 TEXT;
  p_Status_8ea935c4 VARCHAR(25);
  p_IsCustom_8ea935c4 BOOLEAN;
  p_MetadataSource_8ea935c4 VARCHAR(20);
BEGIN
  p_ID_8ea935c4 := 'A0FFFDA2-F722-4861-9794-861C08474567';
  p_IntegrationObjectID_8ea935c4 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_8ea935c4 := 'hasAuditTrail';
  p_DisplayName_8ea935c4 := 'Has Audit Trail';
  p_Description_8ea935c4 := 'Whether cell audit trail logging is enabled.';
  p_Type_8ea935c4 := 'boolean';
  p_AllowsNull_8ea935c4 := TRUE;
  p_IsPrimaryKey_8ea935c4 := FALSE;
  p_IsUniqueKey_8ea935c4 := FALSE;
  p_IsReadOnly_8ea935c4 := TRUE;
  p_IsRequired_8ea935c4 := FALSE;
  p_Sequence_8ea935c4 := 10;
  p_Status_8ea935c4 := 'Active';
  p_IsCustom_8ea935c4 := FALSE;
  p_MetadataSource_8ea935c4 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_8ea935c4,
    'IntegrationObjectID', p_IntegrationObjectID_8ea935c4,
    'Name', p_Name_8ea935c4,
    'DisplayName', p_DisplayName_8ea935c4,
    'Description', p_Description_8ea935c4,
    'Category', p_Category_8ea935c4,
    'Type', p_Type_8ea935c4,
    'Length', p_Length_8ea935c4,
    'Precision', p_Precision_8ea935c4,
    'Scale', p_Scale_8ea935c4,
    'AllowsNull', p_AllowsNull_8ea935c4,
    'DefaultValue', p_DefaultValue_8ea935c4,
    'IsPrimaryKey', p_IsPrimaryKey_8ea935c4,
    'IsUniqueKey', p_IsUniqueKey_8ea935c4,
    'IsReadOnly', p_IsReadOnly_8ea935c4,
    'IsRequired', p_IsRequired_8ea935c4,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_8ea935c4,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_8ea935c4,
    'Sequence', p_Sequence_8ea935c4,
    'Configuration', p_Configuration_8ea935c4,
    'Status', p_Status_8ea935c4,
    'IsCustom', p_IsCustom_8ea935c4,
    'MetadataSource', p_MetadataSource_8ea935c4
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_8ea935c4, p_IntegrationObjectID := p_IntegrationObjectID_8ea935c4, p_Name := p_Name_8ea935c4, p_DisplayName := p_DisplayName_8ea935c4, p_Description := p_Description_8ea935c4, p_Category := p_Category_8ea935c4, p_Category_Clear := TRUE, p_Type := p_Type_8ea935c4, p_Length := p_Length_8ea935c4, p_Length_Clear := TRUE, p_Precision := p_Precision_8ea935c4, p_Precision_Clear := TRUE, p_Scale := p_Scale_8ea935c4, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_8ea935c4, p_DefaultValue := p_DefaultValue_8ea935c4, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_8ea935c4, p_IsUniqueKey := p_IsUniqueKey_8ea935c4, p_IsReadOnly := p_IsReadOnly_8ea935c4, p_IsRequired := p_IsRequired_8ea935c4, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_8ea935c4, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_8ea935c4, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_8ea935c4, p_Configuration := p_Configuration_8ea935c4, p_Configuration_Clear := TRUE, p_Status := p_Status_8ea935c4, p_IsCustom := p_IsCustom_8ea935c4, p_MetadataSource := p_MetadataSource_8ea935c4);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1e4363c9 UUID;
  p_IntegrationObjectID_1e4363c9 UUID;
  p_Name_1e4363c9 VARCHAR(255);
  p_DisplayName_1e4363c9 VARCHAR(255);
  p_Description_1e4363c9 TEXT;
  p_Category_1e4363c9 VARCHAR(100);
  p_Type_1e4363c9 VARCHAR(100);
  p_Length_1e4363c9 INTEGER;
  p_Precision_1e4363c9 INTEGER;
  p_Scale_1e4363c9 INTEGER;
  p_AllowsNull_1e4363c9 BOOLEAN;
  p_DefaultValue_1e4363c9 VARCHAR(255);
  p_IsPrimaryKey_1e4363c9 BOOLEAN;
  p_IsUniqueKey_1e4363c9 BOOLEAN;
  p_IsReadOnly_1e4363c9 BOOLEAN;
  p_IsRequired_1e4363c9 BOOLEAN;
  p_RelatedIntegrationObjectID_1e4363c9 UUID;
  p_RelatedIntegrationObjectFieldName_1e4363c9 VARCHAR(255);
  p_Sequence_1e4363c9 INTEGER;
  p_Configuration_1e4363c9 TEXT;
  p_Status_1e4363c9 VARCHAR(25);
  p_IsCustom_1e4363c9 BOOLEAN;
  p_MetadataSource_1e4363c9 VARCHAR(20);
BEGIN
  p_ID_1e4363c9 := '73C8CB32-853C-4625-9F73-686752F8D0A0';
  p_IntegrationObjectID_1e4363c9 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_1e4363c9 := 'enabledForWorkflow';
  p_DisplayName_1e4363c9 := 'Enabled For Workflow';
  p_Description_1e4363c9 := 'Whether planning workflow is enabled on this version.';
  p_Type_1e4363c9 := 'boolean';
  p_AllowsNull_1e4363c9 := TRUE;
  p_IsPrimaryKey_1e4363c9 := FALSE;
  p_IsUniqueKey_1e4363c9 := FALSE;
  p_IsReadOnly_1e4363c9 := TRUE;
  p_IsRequired_1e4363c9 := FALSE;
  p_Sequence_1e4363c9 := 11;
  p_Status_1e4363c9 := 'Active';
  p_IsCustom_1e4363c9 := FALSE;
  p_MetadataSource_1e4363c9 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1e4363c9,
    'IntegrationObjectID', p_IntegrationObjectID_1e4363c9,
    'Name', p_Name_1e4363c9,
    'DisplayName', p_DisplayName_1e4363c9,
    'Description', p_Description_1e4363c9,
    'Category', p_Category_1e4363c9,
    'Type', p_Type_1e4363c9,
    'Length', p_Length_1e4363c9,
    'Precision', p_Precision_1e4363c9,
    'Scale', p_Scale_1e4363c9,
    'AllowsNull', p_AllowsNull_1e4363c9,
    'DefaultValue', p_DefaultValue_1e4363c9,
    'IsPrimaryKey', p_IsPrimaryKey_1e4363c9,
    'IsUniqueKey', p_IsUniqueKey_1e4363c9,
    'IsReadOnly', p_IsReadOnly_1e4363c9,
    'IsRequired', p_IsRequired_1e4363c9,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1e4363c9,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1e4363c9,
    'Sequence', p_Sequence_1e4363c9,
    'Configuration', p_Configuration_1e4363c9,
    'Status', p_Status_1e4363c9,
    'IsCustom', p_IsCustom_1e4363c9,
    'MetadataSource', p_MetadataSource_1e4363c9
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1e4363c9, p_IntegrationObjectID := p_IntegrationObjectID_1e4363c9, p_Name := p_Name_1e4363c9, p_DisplayName := p_DisplayName_1e4363c9, p_Description := p_Description_1e4363c9, p_Category := p_Category_1e4363c9, p_Category_Clear := TRUE, p_Type := p_Type_1e4363c9, p_Length := p_Length_1e4363c9, p_Length_Clear := TRUE, p_Precision := p_Precision_1e4363c9, p_Precision_Clear := TRUE, p_Scale := p_Scale_1e4363c9, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1e4363c9, p_DefaultValue := p_DefaultValue_1e4363c9, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1e4363c9, p_IsUniqueKey := p_IsUniqueKey_1e4363c9, p_IsReadOnly := p_IsReadOnly_1e4363c9, p_IsRequired := p_IsRequired_1e4363c9, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1e4363c9, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1e4363c9, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_1e4363c9, p_Configuration := p_Configuration_1e4363c9, p_Configuration_Clear := TRUE, p_Status := p_Status_1e4363c9, p_IsCustom := p_IsCustom_1e4363c9, p_MetadataSource := p_MetadataSource_1e4363c9);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_72d4a7a0 UUID;
  p_IntegrationObjectID_72d4a7a0 UUID;
  p_Name_72d4a7a0 VARCHAR(255);
  p_DisplayName_72d4a7a0 VARCHAR(255);
  p_Description_72d4a7a0 TEXT;
  p_Category_72d4a7a0 VARCHAR(100);
  p_Type_72d4a7a0 VARCHAR(100);
  p_Length_72d4a7a0 INTEGER;
  p_Precision_72d4a7a0 INTEGER;
  p_Scale_72d4a7a0 INTEGER;
  p_AllowsNull_72d4a7a0 BOOLEAN;
  p_DefaultValue_72d4a7a0 VARCHAR(255);
  p_IsPrimaryKey_72d4a7a0 BOOLEAN;
  p_IsUniqueKey_72d4a7a0 BOOLEAN;
  p_IsReadOnly_72d4a7a0 BOOLEAN;
  p_IsRequired_72d4a7a0 BOOLEAN;
  p_RelatedIntegrationObjectID_72d4a7a0 UUID;
  p_RelatedIntegrationObjectFieldName_72d4a7a0 VARCHAR(255);
  p_Sequence_72d4a7a0 INTEGER;
  p_Configuration_72d4a7a0 TEXT;
  p_Status_72d4a7a0 VARCHAR(25);
  p_IsCustom_72d4a7a0 BOOLEAN;
  p_MetadataSource_72d4a7a0 VARCHAR(20);
BEGIN
  p_ID_72d4a7a0 := '95E46CA3-B33B-469F-8F6E-0C8FA71A2CC4';
  p_IntegrationObjectID_72d4a7a0 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_72d4a7a0 := 'isImportable';
  p_DisplayName_72d4a7a0 := 'Is Importable';
  p_Description_72d4a7a0 := 'Whether data imports are allowed into this version.';
  p_Type_72d4a7a0 := 'boolean';
  p_AllowsNull_72d4a7a0 := TRUE;
  p_IsPrimaryKey_72d4a7a0 := FALSE;
  p_IsUniqueKey_72d4a7a0 := FALSE;
  p_IsReadOnly_72d4a7a0 := TRUE;
  p_IsRequired_72d4a7a0 := FALSE;
  p_Sequence_72d4a7a0 := 12;
  p_Status_72d4a7a0 := 'Active';
  p_IsCustom_72d4a7a0 := FALSE;
  p_MetadataSource_72d4a7a0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_72d4a7a0,
    'IntegrationObjectID', p_IntegrationObjectID_72d4a7a0,
    'Name', p_Name_72d4a7a0,
    'DisplayName', p_DisplayName_72d4a7a0,
    'Description', p_Description_72d4a7a0,
    'Category', p_Category_72d4a7a0,
    'Type', p_Type_72d4a7a0,
    'Length', p_Length_72d4a7a0,
    'Precision', p_Precision_72d4a7a0,
    'Scale', p_Scale_72d4a7a0,
    'AllowsNull', p_AllowsNull_72d4a7a0,
    'DefaultValue', p_DefaultValue_72d4a7a0,
    'IsPrimaryKey', p_IsPrimaryKey_72d4a7a0,
    'IsUniqueKey', p_IsUniqueKey_72d4a7a0,
    'IsReadOnly', p_IsReadOnly_72d4a7a0,
    'IsRequired', p_IsRequired_72d4a7a0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_72d4a7a0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_72d4a7a0,
    'Sequence', p_Sequence_72d4a7a0,
    'Configuration', p_Configuration_72d4a7a0,
    'Status', p_Status_72d4a7a0,
    'IsCustom', p_IsCustom_72d4a7a0,
    'MetadataSource', p_MetadataSource_72d4a7a0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_72d4a7a0, p_IntegrationObjectID := p_IntegrationObjectID_72d4a7a0, p_Name := p_Name_72d4a7a0, p_DisplayName := p_DisplayName_72d4a7a0, p_Description := p_Description_72d4a7a0, p_Category := p_Category_72d4a7a0, p_Category_Clear := TRUE, p_Type := p_Type_72d4a7a0, p_Length := p_Length_72d4a7a0, p_Length_Clear := TRUE, p_Precision := p_Precision_72d4a7a0, p_Precision_Clear := TRUE, p_Scale := p_Scale_72d4a7a0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_72d4a7a0, p_DefaultValue := p_DefaultValue_72d4a7a0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_72d4a7a0, p_IsUniqueKey := p_IsUniqueKey_72d4a7a0, p_IsReadOnly := p_IsReadOnly_72d4a7a0, p_IsRequired := p_IsRequired_72d4a7a0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_72d4a7a0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_72d4a7a0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_72d4a7a0, p_Configuration := p_Configuration_72d4a7a0, p_Configuration_Clear := TRUE, p_Status := p_Status_72d4a7a0, p_IsCustom := p_IsCustom_72d4a7a0, p_MetadataSource := p_MetadataSource_72d4a7a0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_8879de41 UUID;
  p_IntegrationObjectID_8879de41 UUID;
  p_Name_8879de41 VARCHAR(255);
  p_DisplayName_8879de41 VARCHAR(255);
  p_Description_8879de41 TEXT;
  p_Category_8879de41 VARCHAR(100);
  p_Type_8879de41 VARCHAR(100);
  p_Length_8879de41 INTEGER;
  p_Precision_8879de41 INTEGER;
  p_Scale_8879de41 INTEGER;
  p_AllowsNull_8879de41 BOOLEAN;
  p_DefaultValue_8879de41 VARCHAR(255);
  p_IsPrimaryKey_8879de41 BOOLEAN;
  p_IsUniqueKey_8879de41 BOOLEAN;
  p_IsReadOnly_8879de41 BOOLEAN;
  p_IsRequired_8879de41 BOOLEAN;
  p_RelatedIntegrationObjectID_8879de41 UUID;
  p_RelatedIntegrationObjectFieldName_8879de41 VARCHAR(255);
  p_Sequence_8879de41 INTEGER;
  p_Configuration_8879de41 TEXT;
  p_Status_8879de41 VARCHAR(25);
  p_IsCustom_8879de41 BOOLEAN;
  p_MetadataSource_8879de41 VARCHAR(20);
BEGIN
  p_ID_8879de41 := 'C813D034-7AED-4647-9E16-1869EE8CDDC1';
  p_IntegrationObjectID_8879de41 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_8879de41 := 'isPredictive';
  p_DisplayName_8879de41 := 'Is Predictive';
  p_Description_8879de41 := 'Whether predictive forecasting is enabled on this version.';
  p_Type_8879de41 := 'boolean';
  p_AllowsNull_8879de41 := TRUE;
  p_IsPrimaryKey_8879de41 := FALSE;
  p_IsUniqueKey_8879de41 := FALSE;
  p_IsReadOnly_8879de41 := TRUE;
  p_IsRequired_8879de41 := FALSE;
  p_Sequence_8879de41 := 13;
  p_Status_8879de41 := 'Active';
  p_IsCustom_8879de41 := FALSE;
  p_MetadataSource_8879de41 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_8879de41,
    'IntegrationObjectID', p_IntegrationObjectID_8879de41,
    'Name', p_Name_8879de41,
    'DisplayName', p_DisplayName_8879de41,
    'Description', p_Description_8879de41,
    'Category', p_Category_8879de41,
    'Type', p_Type_8879de41,
    'Length', p_Length_8879de41,
    'Precision', p_Precision_8879de41,
    'Scale', p_Scale_8879de41,
    'AllowsNull', p_AllowsNull_8879de41,
    'DefaultValue', p_DefaultValue_8879de41,
    'IsPrimaryKey', p_IsPrimaryKey_8879de41,
    'IsUniqueKey', p_IsUniqueKey_8879de41,
    'IsReadOnly', p_IsReadOnly_8879de41,
    'IsRequired', p_IsRequired_8879de41,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_8879de41,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_8879de41,
    'Sequence', p_Sequence_8879de41,
    'Configuration', p_Configuration_8879de41,
    'Status', p_Status_8879de41,
    'IsCustom', p_IsCustom_8879de41,
    'MetadataSource', p_MetadataSource_8879de41
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_8879de41, p_IntegrationObjectID := p_IntegrationObjectID_8879de41, p_Name := p_Name_8879de41, p_DisplayName := p_DisplayName_8879de41, p_Description := p_Description_8879de41, p_Category := p_Category_8879de41, p_Category_Clear := TRUE, p_Type := p_Type_8879de41, p_Length := p_Length_8879de41, p_Length_Clear := TRUE, p_Precision := p_Precision_8879de41, p_Precision_Clear := TRUE, p_Scale := p_Scale_8879de41, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_8879de41, p_DefaultValue := p_DefaultValue_8879de41, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_8879de41, p_IsUniqueKey := p_IsUniqueKey_8879de41, p_IsReadOnly := p_IsReadOnly_8879de41, p_IsRequired := p_IsRequired_8879de41, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_8879de41, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_8879de41, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_8879de41, p_Configuration := p_Configuration_8879de41, p_Configuration_Clear := TRUE, p_Status := p_Status_8879de41, p_IsCustom := p_IsCustom_8879de41, p_MetadataSource := p_MetadataSource_8879de41);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_0984607e UUID;
  p_IntegrationObjectID_0984607e UUID;
  p_Name_0984607e VARCHAR(255);
  p_DisplayName_0984607e VARCHAR(255);
  p_Description_0984607e TEXT;
  p_Category_0984607e VARCHAR(100);
  p_Type_0984607e VARCHAR(100);
  p_Length_0984607e INTEGER;
  p_Precision_0984607e INTEGER;
  p_Scale_0984607e INTEGER;
  p_AllowsNull_0984607e BOOLEAN;
  p_DefaultValue_0984607e VARCHAR(255);
  p_IsPrimaryKey_0984607e BOOLEAN;
  p_IsUniqueKey_0984607e BOOLEAN;
  p_IsReadOnly_0984607e BOOLEAN;
  p_IsRequired_0984607e BOOLEAN;
  p_RelatedIntegrationObjectID_0984607e UUID;
  p_RelatedIntegrationObjectFieldName_0984607e VARCHAR(255);
  p_Sequence_0984607e INTEGER;
  p_Configuration_0984607e TEXT;
  p_Status_0984607e VARCHAR(25);
  p_IsCustom_0984607e BOOLEAN;
  p_MetadataSource_0984607e VARCHAR(20);
BEGIN
  p_ID_0984607e := 'A98228BE-D1EA-40DF-B4FC-42F106D68DB0';
  p_IntegrationObjectID_0984607e := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_0984607e := 'startVer';
  p_DisplayName_0984607e := 'Start Version Period';
  p_Description_0984607e := 'Start period or year of the version.';
  p_Type_0984607e := 'TEXT';
  p_Length_0984607e := 64;
  p_AllowsNull_0984607e := TRUE;
  p_IsPrimaryKey_0984607e := FALSE;
  p_IsUniqueKey_0984607e := FALSE;
  p_IsReadOnly_0984607e := TRUE;
  p_IsRequired_0984607e := FALSE;
  p_Sequence_0984607e := 14;
  p_Status_0984607e := 'Active';
  p_IsCustom_0984607e := FALSE;
  p_MetadataSource_0984607e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_0984607e,
    'IntegrationObjectID', p_IntegrationObjectID_0984607e,
    'Name', p_Name_0984607e,
    'DisplayName', p_DisplayName_0984607e,
    'Description', p_Description_0984607e,
    'Category', p_Category_0984607e,
    'Type', p_Type_0984607e,
    'Length', p_Length_0984607e,
    'Precision', p_Precision_0984607e,
    'Scale', p_Scale_0984607e,
    'AllowsNull', p_AllowsNull_0984607e,
    'DefaultValue', p_DefaultValue_0984607e,
    'IsPrimaryKey', p_IsPrimaryKey_0984607e,
    'IsUniqueKey', p_IsUniqueKey_0984607e,
    'IsReadOnly', p_IsReadOnly_0984607e,
    'IsRequired', p_IsRequired_0984607e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_0984607e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_0984607e,
    'Sequence', p_Sequence_0984607e,
    'Configuration', p_Configuration_0984607e,
    'Status', p_Status_0984607e,
    'IsCustom', p_IsCustom_0984607e,
    'MetadataSource', p_MetadataSource_0984607e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_0984607e, p_IntegrationObjectID := p_IntegrationObjectID_0984607e, p_Name := p_Name_0984607e, p_DisplayName := p_DisplayName_0984607e, p_Description := p_Description_0984607e, p_Category := p_Category_0984607e, p_Category_Clear := TRUE, p_Type := p_Type_0984607e, p_Length := p_Length_0984607e, p_Precision := p_Precision_0984607e, p_Precision_Clear := TRUE, p_Scale := p_Scale_0984607e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_0984607e, p_DefaultValue := p_DefaultValue_0984607e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_0984607e, p_IsUniqueKey := p_IsUniqueKey_0984607e, p_IsReadOnly := p_IsReadOnly_0984607e, p_IsRequired := p_IsRequired_0984607e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_0984607e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_0984607e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_0984607e, p_Configuration := p_Configuration_0984607e, p_Configuration_Clear := TRUE, p_Status := p_Status_0984607e, p_IsCustom := p_IsCustom_0984607e, p_MetadataSource := p_MetadataSource_0984607e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_fce1c8d5 UUID;
  p_IntegrationObjectID_fce1c8d5 UUID;
  p_Name_fce1c8d5 VARCHAR(255);
  p_DisplayName_fce1c8d5 VARCHAR(255);
  p_Description_fce1c8d5 TEXT;
  p_Category_fce1c8d5 VARCHAR(100);
  p_Type_fce1c8d5 VARCHAR(100);
  p_Length_fce1c8d5 INTEGER;
  p_Precision_fce1c8d5 INTEGER;
  p_Scale_fce1c8d5 INTEGER;
  p_AllowsNull_fce1c8d5 BOOLEAN;
  p_DefaultValue_fce1c8d5 VARCHAR(255);
  p_IsPrimaryKey_fce1c8d5 BOOLEAN;
  p_IsUniqueKey_fce1c8d5 BOOLEAN;
  p_IsReadOnly_fce1c8d5 BOOLEAN;
  p_IsRequired_fce1c8d5 BOOLEAN;
  p_RelatedIntegrationObjectID_fce1c8d5 UUID;
  p_RelatedIntegrationObjectFieldName_fce1c8d5 VARCHAR(255);
  p_Sequence_fce1c8d5 INTEGER;
  p_Configuration_fce1c8d5 TEXT;
  p_Status_fce1c8d5 VARCHAR(25);
  p_IsCustom_fce1c8d5 BOOLEAN;
  p_MetadataSource_fce1c8d5 VARCHAR(20);
BEGIN
  p_ID_fce1c8d5 := '68A798B4-3FE5-4925-8709-69BE048732AB';
  p_IntegrationObjectID_fce1c8d5 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_fce1c8d5 := 'endVer';
  p_DisplayName_fce1c8d5 := 'End Version Period';
  p_Description_fce1c8d5 := 'End period or year of the version.';
  p_Type_fce1c8d5 := 'TEXT';
  p_Length_fce1c8d5 := 64;
  p_AllowsNull_fce1c8d5 := TRUE;
  p_IsPrimaryKey_fce1c8d5 := FALSE;
  p_IsUniqueKey_fce1c8d5 := FALSE;
  p_IsReadOnly_fce1c8d5 := TRUE;
  p_IsRequired_fce1c8d5 := FALSE;
  p_Sequence_fce1c8d5 := 15;
  p_Status_fce1c8d5 := 'Active';
  p_IsCustom_fce1c8d5 := FALSE;
  p_MetadataSource_fce1c8d5 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_fce1c8d5,
    'IntegrationObjectID', p_IntegrationObjectID_fce1c8d5,
    'Name', p_Name_fce1c8d5,
    'DisplayName', p_DisplayName_fce1c8d5,
    'Description', p_Description_fce1c8d5,
    'Category', p_Category_fce1c8d5,
    'Type', p_Type_fce1c8d5,
    'Length', p_Length_fce1c8d5,
    'Precision', p_Precision_fce1c8d5,
    'Scale', p_Scale_fce1c8d5,
    'AllowsNull', p_AllowsNull_fce1c8d5,
    'DefaultValue', p_DefaultValue_fce1c8d5,
    'IsPrimaryKey', p_IsPrimaryKey_fce1c8d5,
    'IsUniqueKey', p_IsUniqueKey_fce1c8d5,
    'IsReadOnly', p_IsReadOnly_fce1c8d5,
    'IsRequired', p_IsRequired_fce1c8d5,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_fce1c8d5,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_fce1c8d5,
    'Sequence', p_Sequence_fce1c8d5,
    'Configuration', p_Configuration_fce1c8d5,
    'Status', p_Status_fce1c8d5,
    'IsCustom', p_IsCustom_fce1c8d5,
    'MetadataSource', p_MetadataSource_fce1c8d5
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_fce1c8d5, p_IntegrationObjectID := p_IntegrationObjectID_fce1c8d5, p_Name := p_Name_fce1c8d5, p_DisplayName := p_DisplayName_fce1c8d5, p_Description := p_Description_fce1c8d5, p_Category := p_Category_fce1c8d5, p_Category_Clear := TRUE, p_Type := p_Type_fce1c8d5, p_Length := p_Length_fce1c8d5, p_Precision := p_Precision_fce1c8d5, p_Precision_Clear := TRUE, p_Scale := p_Scale_fce1c8d5, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_fce1c8d5, p_DefaultValue := p_DefaultValue_fce1c8d5, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_fce1c8d5, p_IsUniqueKey := p_IsUniqueKey_fce1c8d5, p_IsReadOnly := p_IsReadOnly_fce1c8d5, p_IsRequired := p_IsRequired_fce1c8d5, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_fce1c8d5, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_fce1c8d5, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_fce1c8d5, p_Configuration := p_Configuration_fce1c8d5, p_Configuration_Clear := TRUE, p_Status := p_Status_fce1c8d5, p_IsCustom := p_IsCustom_fce1c8d5, p_MetadataSource := p_MetadataSource_fce1c8d5);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_d758f377 UUID;
  p_IntegrationObjectID_d758f377 UUID;
  p_Name_d758f377 VARCHAR(255);
  p_DisplayName_d758f377 VARCHAR(255);
  p_Description_d758f377 TEXT;
  p_Category_d758f377 VARCHAR(100);
  p_Type_d758f377 VARCHAR(100);
  p_Length_d758f377 INTEGER;
  p_Precision_d758f377 INTEGER;
  p_Scale_d758f377 INTEGER;
  p_AllowsNull_d758f377 BOOLEAN;
  p_DefaultValue_d758f377 VARCHAR(255);
  p_IsPrimaryKey_d758f377 BOOLEAN;
  p_IsUniqueKey_d758f377 BOOLEAN;
  p_IsReadOnly_d758f377 BOOLEAN;
  p_IsRequired_d758f377 BOOLEAN;
  p_RelatedIntegrationObjectID_d758f377 UUID;
  p_RelatedIntegrationObjectFieldName_d758f377 VARCHAR(255);
  p_Sequence_d758f377 INTEGER;
  p_Configuration_d758f377 TEXT;
  p_Status_d758f377 VARCHAR(25);
  p_IsCustom_d758f377 BOOLEAN;
  p_MetadataSource_d758f377 VARCHAR(20);
BEGIN
  p_ID_d758f377 := 'A7D467E5-66DB-493B-A235-F42177D81126';
  p_IntegrationObjectID_d758f377 := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_d758f377 := 'startPlan';
  p_DisplayName_d758f377 := 'Start Plan Period';
  p_Description_d758f377 := 'First plan period of a forecast or budget version.';
  p_Type_d758f377 := 'TEXT';
  p_Length_d758f377 := 64;
  p_AllowsNull_d758f377 := TRUE;
  p_IsPrimaryKey_d758f377 := FALSE;
  p_IsUniqueKey_d758f377 := FALSE;
  p_IsReadOnly_d758f377 := TRUE;
  p_IsRequired_d758f377 := FALSE;
  p_Sequence_d758f377 := 16;
  p_Status_d758f377 := 'Active';
  p_IsCustom_d758f377 := FALSE;
  p_MetadataSource_d758f377 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_d758f377,
    'IntegrationObjectID', p_IntegrationObjectID_d758f377,
    'Name', p_Name_d758f377,
    'DisplayName', p_DisplayName_d758f377,
    'Description', p_Description_d758f377,
    'Category', p_Category_d758f377,
    'Type', p_Type_d758f377,
    'Length', p_Length_d758f377,
    'Precision', p_Precision_d758f377,
    'Scale', p_Scale_d758f377,
    'AllowsNull', p_AllowsNull_d758f377,
    'DefaultValue', p_DefaultValue_d758f377,
    'IsPrimaryKey', p_IsPrimaryKey_d758f377,
    'IsUniqueKey', p_IsUniqueKey_d758f377,
    'IsReadOnly', p_IsReadOnly_d758f377,
    'IsRequired', p_IsRequired_d758f377,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_d758f377,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_d758f377,
    'Sequence', p_Sequence_d758f377,
    'Configuration', p_Configuration_d758f377,
    'Status', p_Status_d758f377,
    'IsCustom', p_IsCustom_d758f377,
    'MetadataSource', p_MetadataSource_d758f377
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_d758f377, p_IntegrationObjectID := p_IntegrationObjectID_d758f377, p_Name := p_Name_d758f377, p_DisplayName := p_DisplayName_d758f377, p_Description := p_Description_d758f377, p_Category := p_Category_d758f377, p_Category_Clear := TRUE, p_Type := p_Type_d758f377, p_Length := p_Length_d758f377, p_Precision := p_Precision_d758f377, p_Precision_Clear := TRUE, p_Scale := p_Scale_d758f377, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_d758f377, p_DefaultValue := p_DefaultValue_d758f377, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_d758f377, p_IsUniqueKey := p_IsUniqueKey_d758f377, p_IsReadOnly := p_IsReadOnly_d758f377, p_IsRequired := p_IsRequired_d758f377, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_d758f377, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_d758f377, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_d758f377, p_Configuration := p_Configuration_d758f377, p_Configuration_Clear := TRUE, p_Status := p_Status_d758f377, p_IsCustom := p_IsCustom_d758f377, p_MetadataSource := p_MetadataSource_d758f377);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_eed0111b UUID;
  p_IntegrationObjectID_eed0111b UUID;
  p_Name_eed0111b VARCHAR(255);
  p_DisplayName_eed0111b VARCHAR(255);
  p_Description_eed0111b TEXT;
  p_Category_eed0111b VARCHAR(100);
  p_Type_eed0111b VARCHAR(100);
  p_Length_eed0111b INTEGER;
  p_Precision_eed0111b INTEGER;
  p_Scale_eed0111b INTEGER;
  p_AllowsNull_eed0111b BOOLEAN;
  p_DefaultValue_eed0111b VARCHAR(255);
  p_IsPrimaryKey_eed0111b BOOLEAN;
  p_IsUniqueKey_eed0111b BOOLEAN;
  p_IsReadOnly_eed0111b BOOLEAN;
  p_IsRequired_eed0111b BOOLEAN;
  p_RelatedIntegrationObjectID_eed0111b UUID;
  p_RelatedIntegrationObjectFieldName_eed0111b VARCHAR(255);
  p_Sequence_eed0111b INTEGER;
  p_Configuration_eed0111b TEXT;
  p_Status_eed0111b VARCHAR(25);
  p_IsCustom_eed0111b BOOLEAN;
  p_MetadataSource_eed0111b VARCHAR(20);
BEGIN
  p_ID_eed0111b := '589BB543-2F0B-41FE-ABBC-52EAEA0D4F4A';
  p_IntegrationObjectID_eed0111b := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_eed0111b := 'endPlan';
  p_DisplayName_eed0111b := 'End Plan Period';
  p_Description_eed0111b := 'Last plan period of a forecast or budget version.';
  p_Type_eed0111b := 'TEXT';
  p_Length_eed0111b := 64;
  p_AllowsNull_eed0111b := TRUE;
  p_IsPrimaryKey_eed0111b := FALSE;
  p_IsUniqueKey_eed0111b := FALSE;
  p_IsReadOnly_eed0111b := TRUE;
  p_IsRequired_eed0111b := FALSE;
  p_Sequence_eed0111b := 17;
  p_Status_eed0111b := 'Active';
  p_IsCustom_eed0111b := FALSE;
  p_MetadataSource_eed0111b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_eed0111b,
    'IntegrationObjectID', p_IntegrationObjectID_eed0111b,
    'Name', p_Name_eed0111b,
    'DisplayName', p_DisplayName_eed0111b,
    'Description', p_Description_eed0111b,
    'Category', p_Category_eed0111b,
    'Type', p_Type_eed0111b,
    'Length', p_Length_eed0111b,
    'Precision', p_Precision_eed0111b,
    'Scale', p_Scale_eed0111b,
    'AllowsNull', p_AllowsNull_eed0111b,
    'DefaultValue', p_DefaultValue_eed0111b,
    'IsPrimaryKey', p_IsPrimaryKey_eed0111b,
    'IsUniqueKey', p_IsUniqueKey_eed0111b,
    'IsReadOnly', p_IsReadOnly_eed0111b,
    'IsRequired', p_IsRequired_eed0111b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_eed0111b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_eed0111b,
    'Sequence', p_Sequence_eed0111b,
    'Configuration', p_Configuration_eed0111b,
    'Status', p_Status_eed0111b,
    'IsCustom', p_IsCustom_eed0111b,
    'MetadataSource', p_MetadataSource_eed0111b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_eed0111b, p_IntegrationObjectID := p_IntegrationObjectID_eed0111b, p_Name := p_Name_eed0111b, p_DisplayName := p_DisplayName_eed0111b, p_Description := p_Description_eed0111b, p_Category := p_Category_eed0111b, p_Category_Clear := TRUE, p_Type := p_Type_eed0111b, p_Length := p_Length_eed0111b, p_Precision := p_Precision_eed0111b, p_Precision_Clear := TRUE, p_Scale := p_Scale_eed0111b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_eed0111b, p_DefaultValue := p_DefaultValue_eed0111b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_eed0111b, p_IsUniqueKey := p_IsUniqueKey_eed0111b, p_IsReadOnly := p_IsReadOnly_eed0111b, p_IsRequired := p_IsRequired_eed0111b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_eed0111b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_eed0111b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_eed0111b, p_Configuration := p_Configuration_eed0111b, p_Configuration_Clear := TRUE, p_Status := p_Status_eed0111b, p_IsCustom := p_IsCustom_eed0111b, p_MetadataSource := p_MetadataSource_eed0111b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f329868e UUID;
  p_IntegrationObjectID_f329868e UUID;
  p_Name_f329868e VARCHAR(255);
  p_DisplayName_f329868e VARCHAR(255);
  p_Description_f329868e TEXT;
  p_Category_f329868e VARCHAR(100);
  p_Type_f329868e VARCHAR(100);
  p_Length_f329868e INTEGER;
  p_Precision_f329868e INTEGER;
  p_Scale_f329868e INTEGER;
  p_AllowsNull_f329868e BOOLEAN;
  p_DefaultValue_f329868e VARCHAR(255);
  p_IsPrimaryKey_f329868e BOOLEAN;
  p_IsUniqueKey_f329868e BOOLEAN;
  p_IsReadOnly_f329868e BOOLEAN;
  p_IsRequired_f329868e BOOLEAN;
  p_RelatedIntegrationObjectID_f329868e UUID;
  p_RelatedIntegrationObjectFieldName_f329868e VARCHAR(255);
  p_Sequence_f329868e INTEGER;
  p_Configuration_f329868e TEXT;
  p_Status_f329868e VARCHAR(25);
  p_IsCustom_f329868e BOOLEAN;
  p_MetadataSource_f329868e VARCHAR(20);
BEGIN
  p_ID_f329868e := '4CE7140C-C6BB-40BF-A5FA-95885BC66A18';
  p_IntegrationObjectID_f329868e := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_f329868e := 'completedValuesThru';
  p_DisplayName_f329868e := 'Completed Values Thru';
  p_Description_f329868e := 'Last actuals period completed in this version.';
  p_Type_f329868e := 'TEXT';
  p_Length_f329868e := 64;
  p_AllowsNull_f329868e := TRUE;
  p_IsPrimaryKey_f329868e := FALSE;
  p_IsUniqueKey_f329868e := FALSE;
  p_IsReadOnly_f329868e := TRUE;
  p_IsRequired_f329868e := FALSE;
  p_Sequence_f329868e := 18;
  p_Status_f329868e := 'Active';
  p_IsCustom_f329868e := FALSE;
  p_MetadataSource_f329868e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f329868e,
    'IntegrationObjectID', p_IntegrationObjectID_f329868e,
    'Name', p_Name_f329868e,
    'DisplayName', p_DisplayName_f329868e,
    'Description', p_Description_f329868e,
    'Category', p_Category_f329868e,
    'Type', p_Type_f329868e,
    'Length', p_Length_f329868e,
    'Precision', p_Precision_f329868e,
    'Scale', p_Scale_f329868e,
    'AllowsNull', p_AllowsNull_f329868e,
    'DefaultValue', p_DefaultValue_f329868e,
    'IsPrimaryKey', p_IsPrimaryKey_f329868e,
    'IsUniqueKey', p_IsUniqueKey_f329868e,
    'IsReadOnly', p_IsReadOnly_f329868e,
    'IsRequired', p_IsRequired_f329868e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f329868e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f329868e,
    'Sequence', p_Sequence_f329868e,
    'Configuration', p_Configuration_f329868e,
    'Status', p_Status_f329868e,
    'IsCustom', p_IsCustom_f329868e,
    'MetadataSource', p_MetadataSource_f329868e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f329868e, p_IntegrationObjectID := p_IntegrationObjectID_f329868e, p_Name := p_Name_f329868e, p_DisplayName := p_DisplayName_f329868e, p_Description := p_Description_f329868e, p_Category := p_Category_f329868e, p_Category_Clear := TRUE, p_Type := p_Type_f329868e, p_Length := p_Length_f329868e, p_Precision := p_Precision_f329868e, p_Precision_Clear := TRUE, p_Scale := p_Scale_f329868e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f329868e, p_DefaultValue := p_DefaultValue_f329868e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f329868e, p_IsUniqueKey := p_IsUniqueKey_f329868e, p_IsReadOnly := p_IsReadOnly_f329868e, p_IsRequired := p_IsRequired_f329868e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f329868e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f329868e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f329868e, p_Configuration := p_Configuration_f329868e, p_Configuration_Clear := TRUE, p_Status := p_Status_f329868e, p_IsCustom := p_IsCustom_f329868e, p_MetadataSource := p_MetadataSource_f329868e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_64bdd4bf UUID;
  p_IntegrationObjectID_64bdd4bf UUID;
  p_Name_64bdd4bf VARCHAR(255);
  p_DisplayName_64bdd4bf VARCHAR(255);
  p_Description_64bdd4bf TEXT;
  p_Category_64bdd4bf VARCHAR(100);
  p_Type_64bdd4bf VARCHAR(100);
  p_Length_64bdd4bf INTEGER;
  p_Precision_64bdd4bf INTEGER;
  p_Scale_64bdd4bf INTEGER;
  p_AllowsNull_64bdd4bf BOOLEAN;
  p_DefaultValue_64bdd4bf VARCHAR(255);
  p_IsPrimaryKey_64bdd4bf BOOLEAN;
  p_IsUniqueKey_64bdd4bf BOOLEAN;
  p_IsReadOnly_64bdd4bf BOOLEAN;
  p_IsRequired_64bdd4bf BOOLEAN;
  p_RelatedIntegrationObjectID_64bdd4bf UUID;
  p_RelatedIntegrationObjectFieldName_64bdd4bf VARCHAR(255);
  p_Sequence_64bdd4bf INTEGER;
  p_Configuration_64bdd4bf TEXT;
  p_Status_64bdd4bf VARCHAR(25);
  p_IsCustom_64bdd4bf BOOLEAN;
  p_MetadataSource_64bdd4bf VARCHAR(20);
BEGIN
  p_ID_64bdd4bf := '81F0CD60-E079-4159-B393-0BF3C01F329D';
  p_IntegrationObjectID_64bdd4bf := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_64bdd4bf := 'startScroll';
  p_DisplayName_64bdd4bf := 'Start Scroll';
  p_Description_64bdd4bf := 'Default initial scroll period in sheets.';
  p_Type_64bdd4bf := 'TEXT';
  p_Length_64bdd4bf := 64;
  p_AllowsNull_64bdd4bf := TRUE;
  p_IsPrimaryKey_64bdd4bf := FALSE;
  p_IsUniqueKey_64bdd4bf := FALSE;
  p_IsReadOnly_64bdd4bf := TRUE;
  p_IsRequired_64bdd4bf := FALSE;
  p_Sequence_64bdd4bf := 19;
  p_Status_64bdd4bf := 'Active';
  p_IsCustom_64bdd4bf := FALSE;
  p_MetadataSource_64bdd4bf := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_64bdd4bf,
    'IntegrationObjectID', p_IntegrationObjectID_64bdd4bf,
    'Name', p_Name_64bdd4bf,
    'DisplayName', p_DisplayName_64bdd4bf,
    'Description', p_Description_64bdd4bf,
    'Category', p_Category_64bdd4bf,
    'Type', p_Type_64bdd4bf,
    'Length', p_Length_64bdd4bf,
    'Precision', p_Precision_64bdd4bf,
    'Scale', p_Scale_64bdd4bf,
    'AllowsNull', p_AllowsNull_64bdd4bf,
    'DefaultValue', p_DefaultValue_64bdd4bf,
    'IsPrimaryKey', p_IsPrimaryKey_64bdd4bf,
    'IsUniqueKey', p_IsUniqueKey_64bdd4bf,
    'IsReadOnly', p_IsReadOnly_64bdd4bf,
    'IsRequired', p_IsRequired_64bdd4bf,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_64bdd4bf,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_64bdd4bf,
    'Sequence', p_Sequence_64bdd4bf,
    'Configuration', p_Configuration_64bdd4bf,
    'Status', p_Status_64bdd4bf,
    'IsCustom', p_IsCustom_64bdd4bf,
    'MetadataSource', p_MetadataSource_64bdd4bf
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_64bdd4bf, p_IntegrationObjectID := p_IntegrationObjectID_64bdd4bf, p_Name := p_Name_64bdd4bf, p_DisplayName := p_DisplayName_64bdd4bf, p_Description := p_Description_64bdd4bf, p_Category := p_Category_64bdd4bf, p_Category_Clear := TRUE, p_Type := p_Type_64bdd4bf, p_Length := p_Length_64bdd4bf, p_Precision := p_Precision_64bdd4bf, p_Precision_Clear := TRUE, p_Scale := p_Scale_64bdd4bf, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_64bdd4bf, p_DefaultValue := p_DefaultValue_64bdd4bf, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_64bdd4bf, p_IsUniqueKey := p_IsUniqueKey_64bdd4bf, p_IsReadOnly := p_IsReadOnly_64bdd4bf, p_IsRequired := p_IsRequired_64bdd4bf, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_64bdd4bf, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_64bdd4bf, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_64bdd4bf, p_Configuration := p_Configuration_64bdd4bf, p_Configuration_Clear := TRUE, p_Status := p_Status_64bdd4bf, p_IsCustom := p_IsCustom_64bdd4bf, p_MetadataSource := p_MetadataSource_64bdd4bf);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_bb9798bc UUID;
  p_IntegrationObjectID_bb9798bc UUID;
  p_Name_bb9798bc VARCHAR(255);
  p_DisplayName_bb9798bc VARCHAR(255);
  p_Description_bb9798bc TEXT;
  p_Category_bb9798bc VARCHAR(100);
  p_Type_bb9798bc VARCHAR(100);
  p_Length_bb9798bc INTEGER;
  p_Precision_bb9798bc INTEGER;
  p_Scale_bb9798bc INTEGER;
  p_AllowsNull_bb9798bc BOOLEAN;
  p_DefaultValue_bb9798bc VARCHAR(255);
  p_IsPrimaryKey_bb9798bc BOOLEAN;
  p_IsUniqueKey_bb9798bc BOOLEAN;
  p_IsReadOnly_bb9798bc BOOLEAN;
  p_IsRequired_bb9798bc BOOLEAN;
  p_RelatedIntegrationObjectID_bb9798bc UUID;
  p_RelatedIntegrationObjectFieldName_bb9798bc VARCHAR(255);
  p_Sequence_bb9798bc INTEGER;
  p_Configuration_bb9798bc TEXT;
  p_Status_bb9798bc VARCHAR(25);
  p_IsCustom_bb9798bc BOOLEAN;
  p_MetadataSource_bb9798bc VARCHAR(20);
BEGIN
  p_ID_bb9798bc := '1015797C-4E66-47E3-98E4-38C90CB7C704';
  p_IntegrationObjectID_bb9798bc := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_bb9798bc := 'leftScroll';
  p_DisplayName_bb9798bc := 'Left Scroll';
  p_Description_bb9798bc := 'Leftmost scroll boundary period.';
  p_Type_bb9798bc := 'TEXT';
  p_Length_bb9798bc := 64;
  p_AllowsNull_bb9798bc := TRUE;
  p_IsPrimaryKey_bb9798bc := FALSE;
  p_IsUniqueKey_bb9798bc := FALSE;
  p_IsReadOnly_bb9798bc := TRUE;
  p_IsRequired_bb9798bc := FALSE;
  p_Sequence_bb9798bc := 20;
  p_Status_bb9798bc := 'Active';
  p_IsCustom_bb9798bc := FALSE;
  p_MetadataSource_bb9798bc := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_bb9798bc,
    'IntegrationObjectID', p_IntegrationObjectID_bb9798bc,
    'Name', p_Name_bb9798bc,
    'DisplayName', p_DisplayName_bb9798bc,
    'Description', p_Description_bb9798bc,
    'Category', p_Category_bb9798bc,
    'Type', p_Type_bb9798bc,
    'Length', p_Length_bb9798bc,
    'Precision', p_Precision_bb9798bc,
    'Scale', p_Scale_bb9798bc,
    'AllowsNull', p_AllowsNull_bb9798bc,
    'DefaultValue', p_DefaultValue_bb9798bc,
    'IsPrimaryKey', p_IsPrimaryKey_bb9798bc,
    'IsUniqueKey', p_IsUniqueKey_bb9798bc,
    'IsReadOnly', p_IsReadOnly_bb9798bc,
    'IsRequired', p_IsRequired_bb9798bc,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_bb9798bc,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_bb9798bc,
    'Sequence', p_Sequence_bb9798bc,
    'Configuration', p_Configuration_bb9798bc,
    'Status', p_Status_bb9798bc,
    'IsCustom', p_IsCustom_bb9798bc,
    'MetadataSource', p_MetadataSource_bb9798bc
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_bb9798bc, p_IntegrationObjectID := p_IntegrationObjectID_bb9798bc, p_Name := p_Name_bb9798bc, p_DisplayName := p_DisplayName_bb9798bc, p_Description := p_Description_bb9798bc, p_Category := p_Category_bb9798bc, p_Category_Clear := TRUE, p_Type := p_Type_bb9798bc, p_Length := p_Length_bb9798bc, p_Precision := p_Precision_bb9798bc, p_Precision_Clear := TRUE, p_Scale := p_Scale_bb9798bc, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_bb9798bc, p_DefaultValue := p_DefaultValue_bb9798bc, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_bb9798bc, p_IsUniqueKey := p_IsUniqueKey_bb9798bc, p_IsReadOnly := p_IsReadOnly_bb9798bc, p_IsRequired := p_IsRequired_bb9798bc, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_bb9798bc, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_bb9798bc, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_bb9798bc, p_Configuration := p_Configuration_bb9798bc, p_Configuration_Clear := TRUE, p_Status := p_Status_bb9798bc, p_IsCustom := p_IsCustom_bb9798bc, p_MetadataSource := p_MetadataSource_bb9798bc);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_cfcd599b UUID;
  p_IntegrationObjectID_cfcd599b UUID;
  p_Name_cfcd599b VARCHAR(255);
  p_DisplayName_cfcd599b VARCHAR(255);
  p_Description_cfcd599b TEXT;
  p_Category_cfcd599b VARCHAR(100);
  p_Type_cfcd599b VARCHAR(100);
  p_Length_cfcd599b INTEGER;
  p_Precision_cfcd599b INTEGER;
  p_Scale_cfcd599b INTEGER;
  p_AllowsNull_cfcd599b BOOLEAN;
  p_DefaultValue_cfcd599b VARCHAR(255);
  p_IsPrimaryKey_cfcd599b BOOLEAN;
  p_IsUniqueKey_cfcd599b BOOLEAN;
  p_IsReadOnly_cfcd599b BOOLEAN;
  p_IsRequired_cfcd599b BOOLEAN;
  p_RelatedIntegrationObjectID_cfcd599b UUID;
  p_RelatedIntegrationObjectFieldName_cfcd599b VARCHAR(255);
  p_Sequence_cfcd599b INTEGER;
  p_Configuration_cfcd599b TEXT;
  p_Status_cfcd599b VARCHAR(25);
  p_IsCustom_cfcd599b BOOLEAN;
  p_MetadataSource_cfcd599b VARCHAR(20);
BEGIN
  p_ID_cfcd599b := '9FA9C176-CFBD-4325-8405-D1E759845899';
  p_IntegrationObjectID_cfcd599b := '0BE0B8F9-9921-490A-8EF8-EAA858DFC84E';
  p_Name_cfcd599b := 'lockLeading';
  p_DisplayName_cfcd599b := 'Lock Leading';
  p_Description_cfcd599b := 'Leading period lock configuration.';
  p_Type_cfcd599b := 'TEXT';
  p_Length_cfcd599b := 64;
  p_AllowsNull_cfcd599b := TRUE;
  p_IsPrimaryKey_cfcd599b := FALSE;
  p_IsUniqueKey_cfcd599b := FALSE;
  p_IsReadOnly_cfcd599b := TRUE;
  p_IsRequired_cfcd599b := FALSE;
  p_Sequence_cfcd599b := 21;
  p_Status_cfcd599b := 'Active';
  p_IsCustom_cfcd599b := FALSE;
  p_MetadataSource_cfcd599b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_cfcd599b,
    'IntegrationObjectID', p_IntegrationObjectID_cfcd599b,
    'Name', p_Name_cfcd599b,
    'DisplayName', p_DisplayName_cfcd599b,
    'Description', p_Description_cfcd599b,
    'Category', p_Category_cfcd599b,
    'Type', p_Type_cfcd599b,
    'Length', p_Length_cfcd599b,
    'Precision', p_Precision_cfcd599b,
    'Scale', p_Scale_cfcd599b,
    'AllowsNull', p_AllowsNull_cfcd599b,
    'DefaultValue', p_DefaultValue_cfcd599b,
    'IsPrimaryKey', p_IsPrimaryKey_cfcd599b,
    'IsUniqueKey', p_IsUniqueKey_cfcd599b,
    'IsReadOnly', p_IsReadOnly_cfcd599b,
    'IsRequired', p_IsRequired_cfcd599b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_cfcd599b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_cfcd599b,
    'Sequence', p_Sequence_cfcd599b,
    'Configuration', p_Configuration_cfcd599b,
    'Status', p_Status_cfcd599b,
    'IsCustom', p_IsCustom_cfcd599b,
    'MetadataSource', p_MetadataSource_cfcd599b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_cfcd599b, p_IntegrationObjectID := p_IntegrationObjectID_cfcd599b, p_Name := p_Name_cfcd599b, p_DisplayName := p_DisplayName_cfcd599b, p_Description := p_Description_cfcd599b, p_Category := p_Category_cfcd599b, p_Category_Clear := TRUE, p_Type := p_Type_cfcd599b, p_Length := p_Length_cfcd599b, p_Precision := p_Precision_cfcd599b, p_Precision_Clear := TRUE, p_Scale := p_Scale_cfcd599b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_cfcd599b, p_DefaultValue := p_DefaultValue_cfcd599b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_cfcd599b, p_IsUniqueKey := p_IsUniqueKey_cfcd599b, p_IsReadOnly := p_IsReadOnly_cfcd599b, p_IsRequired := p_IsRequired_cfcd599b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_cfcd599b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_cfcd599b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_cfcd599b, p_Configuration := p_Configuration_cfcd599b, p_Configuration_Clear := TRUE, p_Status := p_Status_cfcd599b, p_IsCustom := p_IsCustom_cfcd599b, p_MetadataSource := p_MetadataSource_cfcd599b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5f1915bd UUID;
  p_IntegrationObjectID_5f1915bd UUID;
  p_Name_5f1915bd VARCHAR(255);
  p_DisplayName_5f1915bd VARCHAR(255);
  p_Description_5f1915bd TEXT;
  p_Category_5f1915bd VARCHAR(100);
  p_Type_5f1915bd VARCHAR(100);
  p_Length_5f1915bd INTEGER;
  p_Precision_5f1915bd INTEGER;
  p_Scale_5f1915bd INTEGER;
  p_AllowsNull_5f1915bd BOOLEAN;
  p_DefaultValue_5f1915bd VARCHAR(255);
  p_IsPrimaryKey_5f1915bd BOOLEAN;
  p_IsUniqueKey_5f1915bd BOOLEAN;
  p_IsReadOnly_5f1915bd BOOLEAN;
  p_IsRequired_5f1915bd BOOLEAN;
  p_RelatedIntegrationObjectID_5f1915bd UUID;
  p_RelatedIntegrationObjectFieldName_5f1915bd VARCHAR(255);
  p_Sequence_5f1915bd INTEGER;
  p_Configuration_5f1915bd TEXT;
  p_Status_5f1915bd VARCHAR(25);
  p_IsCustom_5f1915bd BOOLEAN;
  p_MetadataSource_5f1915bd VARCHAR(20);
BEGIN
  p_ID_5f1915bd := '0D250E06-39B1-421B-A122-AD1F9E6A8F02';
  p_IntegrationObjectID_5f1915bd := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_5f1915bd := 'id';
  p_DisplayName_5f1915bd := 'ID';
  p_Description_5f1915bd := 'Internal Adaptive account ID.';
  p_Type_5f1915bd := 'TEXT';
  p_Length_5f1915bd := 64;
  p_AllowsNull_5f1915bd := FALSE;
  p_IsPrimaryKey_5f1915bd := TRUE;
  p_IsUniqueKey_5f1915bd := TRUE;
  p_IsReadOnly_5f1915bd := TRUE;
  p_IsRequired_5f1915bd := TRUE;
  p_Sequence_5f1915bd := 1;
  p_Status_5f1915bd := 'Active';
  p_IsCustom_5f1915bd := FALSE;
  p_MetadataSource_5f1915bd := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5f1915bd,
    'IntegrationObjectID', p_IntegrationObjectID_5f1915bd,
    'Name', p_Name_5f1915bd,
    'DisplayName', p_DisplayName_5f1915bd,
    'Description', p_Description_5f1915bd,
    'Category', p_Category_5f1915bd,
    'Type', p_Type_5f1915bd,
    'Length', p_Length_5f1915bd,
    'Precision', p_Precision_5f1915bd,
    'Scale', p_Scale_5f1915bd,
    'AllowsNull', p_AllowsNull_5f1915bd,
    'DefaultValue', p_DefaultValue_5f1915bd,
    'IsPrimaryKey', p_IsPrimaryKey_5f1915bd,
    'IsUniqueKey', p_IsUniqueKey_5f1915bd,
    'IsReadOnly', p_IsReadOnly_5f1915bd,
    'IsRequired', p_IsRequired_5f1915bd,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5f1915bd,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5f1915bd,
    'Sequence', p_Sequence_5f1915bd,
    'Configuration', p_Configuration_5f1915bd,
    'Status', p_Status_5f1915bd,
    'IsCustom', p_IsCustom_5f1915bd,
    'MetadataSource', p_MetadataSource_5f1915bd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5f1915bd, p_IntegrationObjectID := p_IntegrationObjectID_5f1915bd, p_Name := p_Name_5f1915bd, p_DisplayName := p_DisplayName_5f1915bd, p_Description := p_Description_5f1915bd, p_Category := p_Category_5f1915bd, p_Category_Clear := TRUE, p_Type := p_Type_5f1915bd, p_Length := p_Length_5f1915bd, p_Precision := p_Precision_5f1915bd, p_Precision_Clear := TRUE, p_Scale := p_Scale_5f1915bd, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5f1915bd, p_DefaultValue := p_DefaultValue_5f1915bd, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5f1915bd, p_IsUniqueKey := p_IsUniqueKey_5f1915bd, p_IsReadOnly := p_IsReadOnly_5f1915bd, p_IsRequired := p_IsRequired_5f1915bd, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5f1915bd, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5f1915bd, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5f1915bd, p_Configuration := p_Configuration_5f1915bd, p_Configuration_Clear := TRUE, p_Status := p_Status_5f1915bd, p_IsCustom := p_IsCustom_5f1915bd, p_MetadataSource := p_MetadataSource_5f1915bd);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a67ffe77 UUID;
  p_IntegrationObjectID_a67ffe77 UUID;
  p_Name_a67ffe77 VARCHAR(255);
  p_DisplayName_a67ffe77 VARCHAR(255);
  p_Description_a67ffe77 TEXT;
  p_Category_a67ffe77 VARCHAR(100);
  p_Type_a67ffe77 VARCHAR(100);
  p_Length_a67ffe77 INTEGER;
  p_Precision_a67ffe77 INTEGER;
  p_Scale_a67ffe77 INTEGER;
  p_AllowsNull_a67ffe77 BOOLEAN;
  p_DefaultValue_a67ffe77 VARCHAR(255);
  p_IsPrimaryKey_a67ffe77 BOOLEAN;
  p_IsUniqueKey_a67ffe77 BOOLEAN;
  p_IsReadOnly_a67ffe77 BOOLEAN;
  p_IsRequired_a67ffe77 BOOLEAN;
  p_RelatedIntegrationObjectID_a67ffe77 UUID;
  p_RelatedIntegrationObjectFieldName_a67ffe77 VARCHAR(255);
  p_Sequence_a67ffe77 INTEGER;
  p_Configuration_a67ffe77 TEXT;
  p_Status_a67ffe77 VARCHAR(25);
  p_IsCustom_a67ffe77 BOOLEAN;
  p_MetadataSource_a67ffe77 VARCHAR(20);
BEGIN
  p_ID_a67ffe77 := '83E416D8-8725-4A4A-9A76-C4AEF081C0F7';
  p_IntegrationObjectID_a67ffe77 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_a67ffe77 := 'parentId';
  p_DisplayName_a67ffe77 := 'Parent ID';
  p_Description_a67ffe77 := 'Parent account ID in the account hierarchy.';
  p_Type_a67ffe77 := 'TEXT';
  p_Length_a67ffe77 := 64;
  p_AllowsNull_a67ffe77 := TRUE;
  p_IsPrimaryKey_a67ffe77 := FALSE;
  p_IsUniqueKey_a67ffe77 := FALSE;
  p_IsReadOnly_a67ffe77 := TRUE;
  p_IsRequired_a67ffe77 := FALSE;
  p_Sequence_a67ffe77 := 2;
  p_Status_a67ffe77 := 'Active';
  p_IsCustom_a67ffe77 := FALSE;
  p_MetadataSource_a67ffe77 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a67ffe77,
    'IntegrationObjectID', p_IntegrationObjectID_a67ffe77,
    'Name', p_Name_a67ffe77,
    'DisplayName', p_DisplayName_a67ffe77,
    'Description', p_Description_a67ffe77,
    'Category', p_Category_a67ffe77,
    'Type', p_Type_a67ffe77,
    'Length', p_Length_a67ffe77,
    'Precision', p_Precision_a67ffe77,
    'Scale', p_Scale_a67ffe77,
    'AllowsNull', p_AllowsNull_a67ffe77,
    'DefaultValue', p_DefaultValue_a67ffe77,
    'IsPrimaryKey', p_IsPrimaryKey_a67ffe77,
    'IsUniqueKey', p_IsUniqueKey_a67ffe77,
    'IsReadOnly', p_IsReadOnly_a67ffe77,
    'IsRequired', p_IsRequired_a67ffe77,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a67ffe77,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a67ffe77,
    'Sequence', p_Sequence_a67ffe77,
    'Configuration', p_Configuration_a67ffe77,
    'Status', p_Status_a67ffe77,
    'IsCustom', p_IsCustom_a67ffe77,
    'MetadataSource', p_MetadataSource_a67ffe77
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a67ffe77, p_IntegrationObjectID := p_IntegrationObjectID_a67ffe77, p_Name := p_Name_a67ffe77, p_DisplayName := p_DisplayName_a67ffe77, p_Description := p_Description_a67ffe77, p_Category := p_Category_a67ffe77, p_Category_Clear := TRUE, p_Type := p_Type_a67ffe77, p_Length := p_Length_a67ffe77, p_Precision := p_Precision_a67ffe77, p_Precision_Clear := TRUE, p_Scale := p_Scale_a67ffe77, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a67ffe77, p_DefaultValue := p_DefaultValue_a67ffe77, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a67ffe77, p_IsUniqueKey := p_IsUniqueKey_a67ffe77, p_IsReadOnly := p_IsReadOnly_a67ffe77, p_IsRequired := p_IsRequired_a67ffe77, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a67ffe77, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a67ffe77, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a67ffe77, p_Configuration := p_Configuration_a67ffe77, p_Configuration_Clear := TRUE, p_Status := p_Status_a67ffe77, p_IsCustom := p_IsCustom_a67ffe77, p_MetadataSource := p_MetadataSource_a67ffe77);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_ec636fb2 UUID;
  p_IntegrationObjectID_ec636fb2 UUID;
  p_Name_ec636fb2 VARCHAR(255);
  p_DisplayName_ec636fb2 VARCHAR(255);
  p_Description_ec636fb2 TEXT;
  p_Category_ec636fb2 VARCHAR(100);
  p_Type_ec636fb2 VARCHAR(100);
  p_Length_ec636fb2 INTEGER;
  p_Precision_ec636fb2 INTEGER;
  p_Scale_ec636fb2 INTEGER;
  p_AllowsNull_ec636fb2 BOOLEAN;
  p_DefaultValue_ec636fb2 VARCHAR(255);
  p_IsPrimaryKey_ec636fb2 BOOLEAN;
  p_IsUniqueKey_ec636fb2 BOOLEAN;
  p_IsReadOnly_ec636fb2 BOOLEAN;
  p_IsRequired_ec636fb2 BOOLEAN;
  p_RelatedIntegrationObjectID_ec636fb2 UUID;
  p_RelatedIntegrationObjectFieldName_ec636fb2 VARCHAR(255);
  p_Sequence_ec636fb2 INTEGER;
  p_Configuration_ec636fb2 TEXT;
  p_Status_ec636fb2 VARCHAR(25);
  p_IsCustom_ec636fb2 BOOLEAN;
  p_MetadataSource_ec636fb2 VARCHAR(20);
BEGIN
  p_ID_ec636fb2 := '81E0DD72-8B62-4CD0-96AE-85F695580CAB';
  p_IntegrationObjectID_ec636fb2 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_ec636fb2 := 'code';
  p_DisplayName_ec636fb2 := 'Code';
  p_Description_ec636fb2 := 'Account code identifier.';
  p_Type_ec636fb2 := 'TEXT';
  p_Length_ec636fb2 := 128;
  p_AllowsNull_ec636fb2 := TRUE;
  p_IsPrimaryKey_ec636fb2 := FALSE;
  p_IsUniqueKey_ec636fb2 := FALSE;
  p_IsReadOnly_ec636fb2 := TRUE;
  p_IsRequired_ec636fb2 := FALSE;
  p_Sequence_ec636fb2 := 3;
  p_Status_ec636fb2 := 'Active';
  p_IsCustom_ec636fb2 := FALSE;
  p_MetadataSource_ec636fb2 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_ec636fb2,
    'IntegrationObjectID', p_IntegrationObjectID_ec636fb2,
    'Name', p_Name_ec636fb2,
    'DisplayName', p_DisplayName_ec636fb2,
    'Description', p_Description_ec636fb2,
    'Category', p_Category_ec636fb2,
    'Type', p_Type_ec636fb2,
    'Length', p_Length_ec636fb2,
    'Precision', p_Precision_ec636fb2,
    'Scale', p_Scale_ec636fb2,
    'AllowsNull', p_AllowsNull_ec636fb2,
    'DefaultValue', p_DefaultValue_ec636fb2,
    'IsPrimaryKey', p_IsPrimaryKey_ec636fb2,
    'IsUniqueKey', p_IsUniqueKey_ec636fb2,
    'IsReadOnly', p_IsReadOnly_ec636fb2,
    'IsRequired', p_IsRequired_ec636fb2,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_ec636fb2,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_ec636fb2,
    'Sequence', p_Sequence_ec636fb2,
    'Configuration', p_Configuration_ec636fb2,
    'Status', p_Status_ec636fb2,
    'IsCustom', p_IsCustom_ec636fb2,
    'MetadataSource', p_MetadataSource_ec636fb2
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_ec636fb2, p_IntegrationObjectID := p_IntegrationObjectID_ec636fb2, p_Name := p_Name_ec636fb2, p_DisplayName := p_DisplayName_ec636fb2, p_Description := p_Description_ec636fb2, p_Category := p_Category_ec636fb2, p_Category_Clear := TRUE, p_Type := p_Type_ec636fb2, p_Length := p_Length_ec636fb2, p_Precision := p_Precision_ec636fb2, p_Precision_Clear := TRUE, p_Scale := p_Scale_ec636fb2, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_ec636fb2, p_DefaultValue := p_DefaultValue_ec636fb2, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_ec636fb2, p_IsUniqueKey := p_IsUniqueKey_ec636fb2, p_IsReadOnly := p_IsReadOnly_ec636fb2, p_IsRequired := p_IsRequired_ec636fb2, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_ec636fb2, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_ec636fb2, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_ec636fb2, p_Configuration := p_Configuration_ec636fb2, p_Configuration_Clear := TRUE, p_Status := p_Status_ec636fb2, p_IsCustom := p_IsCustom_ec636fb2, p_MetadataSource := p_MetadataSource_ec636fb2);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_dd688fdf UUID;
  p_IntegrationObjectID_dd688fdf UUID;
  p_Name_dd688fdf VARCHAR(255);
  p_DisplayName_dd688fdf VARCHAR(255);
  p_Description_dd688fdf TEXT;
  p_Category_dd688fdf VARCHAR(100);
  p_Type_dd688fdf VARCHAR(100);
  p_Length_dd688fdf INTEGER;
  p_Precision_dd688fdf INTEGER;
  p_Scale_dd688fdf INTEGER;
  p_AllowsNull_dd688fdf BOOLEAN;
  p_DefaultValue_dd688fdf VARCHAR(255);
  p_IsPrimaryKey_dd688fdf BOOLEAN;
  p_IsUniqueKey_dd688fdf BOOLEAN;
  p_IsReadOnly_dd688fdf BOOLEAN;
  p_IsRequired_dd688fdf BOOLEAN;
  p_RelatedIntegrationObjectID_dd688fdf UUID;
  p_RelatedIntegrationObjectFieldName_dd688fdf VARCHAR(255);
  p_Sequence_dd688fdf INTEGER;
  p_Configuration_dd688fdf TEXT;
  p_Status_dd688fdf VARCHAR(25);
  p_IsCustom_dd688fdf BOOLEAN;
  p_MetadataSource_dd688fdf VARCHAR(20);
BEGIN
  p_ID_dd688fdf := '13DAAE61-8FEA-4D20-8AB2-32F2BD3C3DB5';
  p_IntegrationObjectID_dd688fdf := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_dd688fdf := 'name';
  p_DisplayName_dd688fdf := 'Name';
  p_Description_dd688fdf := 'Account display name.';
  p_Type_dd688fdf := 'TEXT';
  p_Length_dd688fdf := 255;
  p_AllowsNull_dd688fdf := TRUE;
  p_IsPrimaryKey_dd688fdf := FALSE;
  p_IsUniqueKey_dd688fdf := FALSE;
  p_IsReadOnly_dd688fdf := TRUE;
  p_IsRequired_dd688fdf := FALSE;
  p_Sequence_dd688fdf := 4;
  p_Status_dd688fdf := 'Active';
  p_IsCustom_dd688fdf := FALSE;
  p_MetadataSource_dd688fdf := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_dd688fdf,
    'IntegrationObjectID', p_IntegrationObjectID_dd688fdf,
    'Name', p_Name_dd688fdf,
    'DisplayName', p_DisplayName_dd688fdf,
    'Description', p_Description_dd688fdf,
    'Category', p_Category_dd688fdf,
    'Type', p_Type_dd688fdf,
    'Length', p_Length_dd688fdf,
    'Precision', p_Precision_dd688fdf,
    'Scale', p_Scale_dd688fdf,
    'AllowsNull', p_AllowsNull_dd688fdf,
    'DefaultValue', p_DefaultValue_dd688fdf,
    'IsPrimaryKey', p_IsPrimaryKey_dd688fdf,
    'IsUniqueKey', p_IsUniqueKey_dd688fdf,
    'IsReadOnly', p_IsReadOnly_dd688fdf,
    'IsRequired', p_IsRequired_dd688fdf,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_dd688fdf,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_dd688fdf,
    'Sequence', p_Sequence_dd688fdf,
    'Configuration', p_Configuration_dd688fdf,
    'Status', p_Status_dd688fdf,
    'IsCustom', p_IsCustom_dd688fdf,
    'MetadataSource', p_MetadataSource_dd688fdf
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_dd688fdf, p_IntegrationObjectID := p_IntegrationObjectID_dd688fdf, p_Name := p_Name_dd688fdf, p_DisplayName := p_DisplayName_dd688fdf, p_Description := p_Description_dd688fdf, p_Category := p_Category_dd688fdf, p_Category_Clear := TRUE, p_Type := p_Type_dd688fdf, p_Length := p_Length_dd688fdf, p_Precision := p_Precision_dd688fdf, p_Precision_Clear := TRUE, p_Scale := p_Scale_dd688fdf, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_dd688fdf, p_DefaultValue := p_DefaultValue_dd688fdf, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_dd688fdf, p_IsUniqueKey := p_IsUniqueKey_dd688fdf, p_IsReadOnly := p_IsReadOnly_dd688fdf, p_IsRequired := p_IsRequired_dd688fdf, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_dd688fdf, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_dd688fdf, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_dd688fdf, p_Configuration := p_Configuration_dd688fdf, p_Configuration_Clear := TRUE, p_Status := p_Status_dd688fdf, p_IsCustom := p_IsCustom_dd688fdf, p_MetadataSource := p_MetadataSource_dd688fdf);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_7aa5fdec UUID;
  p_IntegrationObjectID_7aa5fdec UUID;
  p_Name_7aa5fdec VARCHAR(255);
  p_DisplayName_7aa5fdec VARCHAR(255);
  p_Description_7aa5fdec TEXT;
  p_Category_7aa5fdec VARCHAR(100);
  p_Type_7aa5fdec VARCHAR(100);
  p_Length_7aa5fdec INTEGER;
  p_Precision_7aa5fdec INTEGER;
  p_Scale_7aa5fdec INTEGER;
  p_AllowsNull_7aa5fdec BOOLEAN;
  p_DefaultValue_7aa5fdec VARCHAR(255);
  p_IsPrimaryKey_7aa5fdec BOOLEAN;
  p_IsUniqueKey_7aa5fdec BOOLEAN;
  p_IsReadOnly_7aa5fdec BOOLEAN;
  p_IsRequired_7aa5fdec BOOLEAN;
  p_RelatedIntegrationObjectID_7aa5fdec UUID;
  p_RelatedIntegrationObjectFieldName_7aa5fdec VARCHAR(255);
  p_Sequence_7aa5fdec INTEGER;
  p_Configuration_7aa5fdec TEXT;
  p_Status_7aa5fdec VARCHAR(25);
  p_IsCustom_7aa5fdec BOOLEAN;
  p_MetadataSource_7aa5fdec VARCHAR(20);
BEGIN
  p_ID_7aa5fdec := 'EF4DC241-DE63-437C-A289-1CB90241A158';
  p_IntegrationObjectID_7aa5fdec := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_7aa5fdec := 'shortName';
  p_DisplayName_7aa5fdec := 'Short Name';
  p_Description_7aa5fdec := 'Abbreviated account name.';
  p_Type_7aa5fdec := 'TEXT';
  p_Length_7aa5fdec := 128;
  p_AllowsNull_7aa5fdec := TRUE;
  p_IsPrimaryKey_7aa5fdec := FALSE;
  p_IsUniqueKey_7aa5fdec := FALSE;
  p_IsReadOnly_7aa5fdec := TRUE;
  p_IsRequired_7aa5fdec := FALSE;
  p_Sequence_7aa5fdec := 5;
  p_Status_7aa5fdec := 'Active';
  p_IsCustom_7aa5fdec := FALSE;
  p_MetadataSource_7aa5fdec := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_7aa5fdec,
    'IntegrationObjectID', p_IntegrationObjectID_7aa5fdec,
    'Name', p_Name_7aa5fdec,
    'DisplayName', p_DisplayName_7aa5fdec,
    'Description', p_Description_7aa5fdec,
    'Category', p_Category_7aa5fdec,
    'Type', p_Type_7aa5fdec,
    'Length', p_Length_7aa5fdec,
    'Precision', p_Precision_7aa5fdec,
    'Scale', p_Scale_7aa5fdec,
    'AllowsNull', p_AllowsNull_7aa5fdec,
    'DefaultValue', p_DefaultValue_7aa5fdec,
    'IsPrimaryKey', p_IsPrimaryKey_7aa5fdec,
    'IsUniqueKey', p_IsUniqueKey_7aa5fdec,
    'IsReadOnly', p_IsReadOnly_7aa5fdec,
    'IsRequired', p_IsRequired_7aa5fdec,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_7aa5fdec,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_7aa5fdec,
    'Sequence', p_Sequence_7aa5fdec,
    'Configuration', p_Configuration_7aa5fdec,
    'Status', p_Status_7aa5fdec,
    'IsCustom', p_IsCustom_7aa5fdec,
    'MetadataSource', p_MetadataSource_7aa5fdec
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_7aa5fdec, p_IntegrationObjectID := p_IntegrationObjectID_7aa5fdec, p_Name := p_Name_7aa5fdec, p_DisplayName := p_DisplayName_7aa5fdec, p_Description := p_Description_7aa5fdec, p_Category := p_Category_7aa5fdec, p_Category_Clear := TRUE, p_Type := p_Type_7aa5fdec, p_Length := p_Length_7aa5fdec, p_Precision := p_Precision_7aa5fdec, p_Precision_Clear := TRUE, p_Scale := p_Scale_7aa5fdec, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_7aa5fdec, p_DefaultValue := p_DefaultValue_7aa5fdec, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_7aa5fdec, p_IsUniqueKey := p_IsUniqueKey_7aa5fdec, p_IsReadOnly := p_IsReadOnly_7aa5fdec, p_IsRequired := p_IsRequired_7aa5fdec, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_7aa5fdec, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_7aa5fdec, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_7aa5fdec, p_Configuration := p_Configuration_7aa5fdec, p_Configuration_Clear := TRUE, p_Status := p_Status_7aa5fdec, p_IsCustom := p_IsCustom_7aa5fdec, p_MetadataSource := p_MetadataSource_7aa5fdec);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_916c07e9 UUID;
  p_IntegrationObjectID_916c07e9 UUID;
  p_Name_916c07e9 VARCHAR(255);
  p_DisplayName_916c07e9 VARCHAR(255);
  p_Description_916c07e9 TEXT;
  p_Category_916c07e9 VARCHAR(100);
  p_Type_916c07e9 VARCHAR(100);
  p_Length_916c07e9 INTEGER;
  p_Precision_916c07e9 INTEGER;
  p_Scale_916c07e9 INTEGER;
  p_AllowsNull_916c07e9 BOOLEAN;
  p_DefaultValue_916c07e9 VARCHAR(255);
  p_IsPrimaryKey_916c07e9 BOOLEAN;
  p_IsUniqueKey_916c07e9 BOOLEAN;
  p_IsReadOnly_916c07e9 BOOLEAN;
  p_IsRequired_916c07e9 BOOLEAN;
  p_RelatedIntegrationObjectID_916c07e9 UUID;
  p_RelatedIntegrationObjectFieldName_916c07e9 VARCHAR(255);
  p_Sequence_916c07e9 INTEGER;
  p_Configuration_916c07e9 TEXT;
  p_Status_916c07e9 VARCHAR(25);
  p_IsCustom_916c07e9 BOOLEAN;
  p_MetadataSource_916c07e9 VARCHAR(20);
BEGIN
  p_ID_916c07e9 := '28E6D3EE-FBE4-4986-85E0-5454F6912A0A';
  p_IntegrationObjectID_916c07e9 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_916c07e9 := 'description';
  p_DisplayName_916c07e9 := 'Description';
  p_Description_916c07e9 := 'Account description text.';
  p_Type_916c07e9 := 'TEXT';
  p_Length_916c07e9 := 4000;
  p_AllowsNull_916c07e9 := TRUE;
  p_IsPrimaryKey_916c07e9 := FALSE;
  p_IsUniqueKey_916c07e9 := FALSE;
  p_IsReadOnly_916c07e9 := TRUE;
  p_IsRequired_916c07e9 := FALSE;
  p_Sequence_916c07e9 := 6;
  p_Status_916c07e9 := 'Active';
  p_IsCustom_916c07e9 := FALSE;
  p_MetadataSource_916c07e9 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_916c07e9,
    'IntegrationObjectID', p_IntegrationObjectID_916c07e9,
    'Name', p_Name_916c07e9,
    'DisplayName', p_DisplayName_916c07e9,
    'Description', p_Description_916c07e9,
    'Category', p_Category_916c07e9,
    'Type', p_Type_916c07e9,
    'Length', p_Length_916c07e9,
    'Precision', p_Precision_916c07e9,
    'Scale', p_Scale_916c07e9,
    'AllowsNull', p_AllowsNull_916c07e9,
    'DefaultValue', p_DefaultValue_916c07e9,
    'IsPrimaryKey', p_IsPrimaryKey_916c07e9,
    'IsUniqueKey', p_IsUniqueKey_916c07e9,
    'IsReadOnly', p_IsReadOnly_916c07e9,
    'IsRequired', p_IsRequired_916c07e9,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_916c07e9,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_916c07e9,
    'Sequence', p_Sequence_916c07e9,
    'Configuration', p_Configuration_916c07e9,
    'Status', p_Status_916c07e9,
    'IsCustom', p_IsCustom_916c07e9,
    'MetadataSource', p_MetadataSource_916c07e9
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_916c07e9, p_IntegrationObjectID := p_IntegrationObjectID_916c07e9, p_Name := p_Name_916c07e9, p_DisplayName := p_DisplayName_916c07e9, p_Description := p_Description_916c07e9, p_Category := p_Category_916c07e9, p_Category_Clear := TRUE, p_Type := p_Type_916c07e9, p_Length := p_Length_916c07e9, p_Precision := p_Precision_916c07e9, p_Precision_Clear := TRUE, p_Scale := p_Scale_916c07e9, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_916c07e9, p_DefaultValue := p_DefaultValue_916c07e9, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_916c07e9, p_IsUniqueKey := p_IsUniqueKey_916c07e9, p_IsReadOnly := p_IsReadOnly_916c07e9, p_IsRequired := p_IsRequired_916c07e9, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_916c07e9, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_916c07e9, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_916c07e9, p_Configuration := p_Configuration_916c07e9, p_Configuration_Clear := TRUE, p_Status := p_Status_916c07e9, p_IsCustom := p_IsCustom_916c07e9, p_MetadataSource := p_MetadataSource_916c07e9);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e3435a67 UUID;
  p_IntegrationObjectID_e3435a67 UUID;
  p_Name_e3435a67 VARCHAR(255);
  p_DisplayName_e3435a67 VARCHAR(255);
  p_Description_e3435a67 TEXT;
  p_Category_e3435a67 VARCHAR(100);
  p_Type_e3435a67 VARCHAR(100);
  p_Length_e3435a67 INTEGER;
  p_Precision_e3435a67 INTEGER;
  p_Scale_e3435a67 INTEGER;
  p_AllowsNull_e3435a67 BOOLEAN;
  p_DefaultValue_e3435a67 VARCHAR(255);
  p_IsPrimaryKey_e3435a67 BOOLEAN;
  p_IsUniqueKey_e3435a67 BOOLEAN;
  p_IsReadOnly_e3435a67 BOOLEAN;
  p_IsRequired_e3435a67 BOOLEAN;
  p_RelatedIntegrationObjectID_e3435a67 UUID;
  p_RelatedIntegrationObjectFieldName_e3435a67 VARCHAR(255);
  p_Sequence_e3435a67 INTEGER;
  p_Configuration_e3435a67 TEXT;
  p_Status_e3435a67 VARCHAR(25);
  p_IsCustom_e3435a67 BOOLEAN;
  p_MetadataSource_e3435a67 VARCHAR(20);
BEGIN
  p_ID_e3435a67 := '8EC6CE4A-8A2D-46D3-BBC9-0E8D51C007C2';
  p_IntegrationObjectID_e3435a67 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_e3435a67 := 'accountTypeCode';
  p_DisplayName_e3435a67 := 'Account Type Code';
  p_Description_e3435a67 := 'Adaptive account type classification code.';
  p_Type_e3435a67 := 'TEXT';
  p_Length_e3435a67 := 64;
  p_AllowsNull_e3435a67 := TRUE;
  p_IsPrimaryKey_e3435a67 := FALSE;
  p_IsUniqueKey_e3435a67 := FALSE;
  p_IsReadOnly_e3435a67 := TRUE;
  p_IsRequired_e3435a67 := FALSE;
  p_Sequence_e3435a67 := 7;
  p_Status_e3435a67 := 'Active';
  p_IsCustom_e3435a67 := FALSE;
  p_MetadataSource_e3435a67 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e3435a67,
    'IntegrationObjectID', p_IntegrationObjectID_e3435a67,
    'Name', p_Name_e3435a67,
    'DisplayName', p_DisplayName_e3435a67,
    'Description', p_Description_e3435a67,
    'Category', p_Category_e3435a67,
    'Type', p_Type_e3435a67,
    'Length', p_Length_e3435a67,
    'Precision', p_Precision_e3435a67,
    'Scale', p_Scale_e3435a67,
    'AllowsNull', p_AllowsNull_e3435a67,
    'DefaultValue', p_DefaultValue_e3435a67,
    'IsPrimaryKey', p_IsPrimaryKey_e3435a67,
    'IsUniqueKey', p_IsUniqueKey_e3435a67,
    'IsReadOnly', p_IsReadOnly_e3435a67,
    'IsRequired', p_IsRequired_e3435a67,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e3435a67,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e3435a67,
    'Sequence', p_Sequence_e3435a67,
    'Configuration', p_Configuration_e3435a67,
    'Status', p_Status_e3435a67,
    'IsCustom', p_IsCustom_e3435a67,
    'MetadataSource', p_MetadataSource_e3435a67
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e3435a67, p_IntegrationObjectID := p_IntegrationObjectID_e3435a67, p_Name := p_Name_e3435a67, p_DisplayName := p_DisplayName_e3435a67, p_Description := p_Description_e3435a67, p_Category := p_Category_e3435a67, p_Category_Clear := TRUE, p_Type := p_Type_e3435a67, p_Length := p_Length_e3435a67, p_Precision := p_Precision_e3435a67, p_Precision_Clear := TRUE, p_Scale := p_Scale_e3435a67, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e3435a67, p_DefaultValue := p_DefaultValue_e3435a67, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e3435a67, p_IsUniqueKey := p_IsUniqueKey_e3435a67, p_IsReadOnly := p_IsReadOnly_e3435a67, p_IsRequired := p_IsRequired_e3435a67, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e3435a67, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e3435a67, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e3435a67, p_Configuration := p_Configuration_e3435a67, p_Configuration_Clear := TRUE, p_Status := p_Status_e3435a67, p_IsCustom := p_IsCustom_e3435a67, p_MetadataSource := p_MetadataSource_e3435a67);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_920a2b33 UUID;
  p_IntegrationObjectID_920a2b33 UUID;
  p_Name_920a2b33 VARCHAR(255);
  p_DisplayName_920a2b33 VARCHAR(255);
  p_Description_920a2b33 TEXT;
  p_Category_920a2b33 VARCHAR(100);
  p_Type_920a2b33 VARCHAR(100);
  p_Length_920a2b33 INTEGER;
  p_Precision_920a2b33 INTEGER;
  p_Scale_920a2b33 INTEGER;
  p_AllowsNull_920a2b33 BOOLEAN;
  p_DefaultValue_920a2b33 VARCHAR(255);
  p_IsPrimaryKey_920a2b33 BOOLEAN;
  p_IsUniqueKey_920a2b33 BOOLEAN;
  p_IsReadOnly_920a2b33 BOOLEAN;
  p_IsRequired_920a2b33 BOOLEAN;
  p_RelatedIntegrationObjectID_920a2b33 UUID;
  p_RelatedIntegrationObjectFieldName_920a2b33 VARCHAR(255);
  p_Sequence_920a2b33 INTEGER;
  p_Configuration_920a2b33 TEXT;
  p_Status_920a2b33 VARCHAR(25);
  p_IsCustom_920a2b33 BOOLEAN;
  p_MetadataSource_920a2b33 VARCHAR(20);
BEGIN
  p_ID_920a2b33 := 'A647980D-48BA-4C4F-A20A-4F86021046BB';
  p_IntegrationObjectID_920a2b33 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_920a2b33 := 'subType';
  p_DisplayName_920a2b33 := 'Sub Type';
  p_Description_920a2b33 := 'Account sub-type classification.';
  p_Type_920a2b33 := 'TEXT';
  p_Length_920a2b33 := 64;
  p_AllowsNull_920a2b33 := TRUE;
  p_IsPrimaryKey_920a2b33 := FALSE;
  p_IsUniqueKey_920a2b33 := FALSE;
  p_IsReadOnly_920a2b33 := TRUE;
  p_IsRequired_920a2b33 := FALSE;
  p_Sequence_920a2b33 := 8;
  p_Status_920a2b33 := 'Active';
  p_IsCustom_920a2b33 := FALSE;
  p_MetadataSource_920a2b33 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_920a2b33,
    'IntegrationObjectID', p_IntegrationObjectID_920a2b33,
    'Name', p_Name_920a2b33,
    'DisplayName', p_DisplayName_920a2b33,
    'Description', p_Description_920a2b33,
    'Category', p_Category_920a2b33,
    'Type', p_Type_920a2b33,
    'Length', p_Length_920a2b33,
    'Precision', p_Precision_920a2b33,
    'Scale', p_Scale_920a2b33,
    'AllowsNull', p_AllowsNull_920a2b33,
    'DefaultValue', p_DefaultValue_920a2b33,
    'IsPrimaryKey', p_IsPrimaryKey_920a2b33,
    'IsUniqueKey', p_IsUniqueKey_920a2b33,
    'IsReadOnly', p_IsReadOnly_920a2b33,
    'IsRequired', p_IsRequired_920a2b33,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_920a2b33,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_920a2b33,
    'Sequence', p_Sequence_920a2b33,
    'Configuration', p_Configuration_920a2b33,
    'Status', p_Status_920a2b33,
    'IsCustom', p_IsCustom_920a2b33,
    'MetadataSource', p_MetadataSource_920a2b33
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_920a2b33, p_IntegrationObjectID := p_IntegrationObjectID_920a2b33, p_Name := p_Name_920a2b33, p_DisplayName := p_DisplayName_920a2b33, p_Description := p_Description_920a2b33, p_Category := p_Category_920a2b33, p_Category_Clear := TRUE, p_Type := p_Type_920a2b33, p_Length := p_Length_920a2b33, p_Precision := p_Precision_920a2b33, p_Precision_Clear := TRUE, p_Scale := p_Scale_920a2b33, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_920a2b33, p_DefaultValue := p_DefaultValue_920a2b33, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_920a2b33, p_IsUniqueKey := p_IsUniqueKey_920a2b33, p_IsReadOnly := p_IsReadOnly_920a2b33, p_IsRequired := p_IsRequired_920a2b33, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_920a2b33, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_920a2b33, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_920a2b33, p_Configuration := p_Configuration_920a2b33, p_Configuration_Clear := TRUE, p_Status := p_Status_920a2b33, p_IsCustom := p_IsCustom_920a2b33, p_MetadataSource := p_MetadataSource_920a2b33);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c4ed3f00 UUID;
  p_IntegrationObjectID_c4ed3f00 UUID;
  p_Name_c4ed3f00 VARCHAR(255);
  p_DisplayName_c4ed3f00 VARCHAR(255);
  p_Description_c4ed3f00 TEXT;
  p_Category_c4ed3f00 VARCHAR(100);
  p_Type_c4ed3f00 VARCHAR(100);
  p_Length_c4ed3f00 INTEGER;
  p_Precision_c4ed3f00 INTEGER;
  p_Scale_c4ed3f00 INTEGER;
  p_AllowsNull_c4ed3f00 BOOLEAN;
  p_DefaultValue_c4ed3f00 VARCHAR(255);
  p_IsPrimaryKey_c4ed3f00 BOOLEAN;
  p_IsUniqueKey_c4ed3f00 BOOLEAN;
  p_IsReadOnly_c4ed3f00 BOOLEAN;
  p_IsRequired_c4ed3f00 BOOLEAN;
  p_RelatedIntegrationObjectID_c4ed3f00 UUID;
  p_RelatedIntegrationObjectFieldName_c4ed3f00 VARCHAR(255);
  p_Sequence_c4ed3f00 INTEGER;
  p_Configuration_c4ed3f00 TEXT;
  p_Status_c4ed3f00 VARCHAR(25);
  p_IsCustom_c4ed3f00 BOOLEAN;
  p_MetadataSource_c4ed3f00 VARCHAR(20);
BEGIN
  p_ID_c4ed3f00 := '8926A633-BA19-416F-9519-A6DA3C21E9EC';
  p_IntegrationObjectID_c4ed3f00 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_c4ed3f00 := 'timeStratum';
  p_DisplayName_c4ed3f00 := 'Time Stratum';
  p_Description_c4ed3f00 := 'Time granularity stratum configured for the account.';
  p_Type_c4ed3f00 := 'TEXT';
  p_Length_c4ed3f00 := 64;
  p_AllowsNull_c4ed3f00 := TRUE;
  p_IsPrimaryKey_c4ed3f00 := FALSE;
  p_IsUniqueKey_c4ed3f00 := FALSE;
  p_IsReadOnly_c4ed3f00 := TRUE;
  p_IsRequired_c4ed3f00 := FALSE;
  p_Sequence_c4ed3f00 := 9;
  p_Status_c4ed3f00 := 'Active';
  p_IsCustom_c4ed3f00 := FALSE;
  p_MetadataSource_c4ed3f00 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c4ed3f00,
    'IntegrationObjectID', p_IntegrationObjectID_c4ed3f00,
    'Name', p_Name_c4ed3f00,
    'DisplayName', p_DisplayName_c4ed3f00,
    'Description', p_Description_c4ed3f00,
    'Category', p_Category_c4ed3f00,
    'Type', p_Type_c4ed3f00,
    'Length', p_Length_c4ed3f00,
    'Precision', p_Precision_c4ed3f00,
    'Scale', p_Scale_c4ed3f00,
    'AllowsNull', p_AllowsNull_c4ed3f00,
    'DefaultValue', p_DefaultValue_c4ed3f00,
    'IsPrimaryKey', p_IsPrimaryKey_c4ed3f00,
    'IsUniqueKey', p_IsUniqueKey_c4ed3f00,
    'IsReadOnly', p_IsReadOnly_c4ed3f00,
    'IsRequired', p_IsRequired_c4ed3f00,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c4ed3f00,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c4ed3f00,
    'Sequence', p_Sequence_c4ed3f00,
    'Configuration', p_Configuration_c4ed3f00,
    'Status', p_Status_c4ed3f00,
    'IsCustom', p_IsCustom_c4ed3f00,
    'MetadataSource', p_MetadataSource_c4ed3f00
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c4ed3f00, p_IntegrationObjectID := p_IntegrationObjectID_c4ed3f00, p_Name := p_Name_c4ed3f00, p_DisplayName := p_DisplayName_c4ed3f00, p_Description := p_Description_c4ed3f00, p_Category := p_Category_c4ed3f00, p_Category_Clear := TRUE, p_Type := p_Type_c4ed3f00, p_Length := p_Length_c4ed3f00, p_Precision := p_Precision_c4ed3f00, p_Precision_Clear := TRUE, p_Scale := p_Scale_c4ed3f00, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c4ed3f00, p_DefaultValue := p_DefaultValue_c4ed3f00, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c4ed3f00, p_IsUniqueKey := p_IsUniqueKey_c4ed3f00, p_IsReadOnly := p_IsReadOnly_c4ed3f00, p_IsRequired := p_IsRequired_c4ed3f00, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c4ed3f00, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c4ed3f00, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c4ed3f00, p_Configuration := p_Configuration_c4ed3f00, p_Configuration_Clear := TRUE, p_Status := p_Status_c4ed3f00, p_IsCustom := p_IsCustom_c4ed3f00, p_MetadataSource := p_MetadataSource_c4ed3f00);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_20fec1d1 UUID;
  p_IntegrationObjectID_20fec1d1 UUID;
  p_Name_20fec1d1 VARCHAR(255);
  p_DisplayName_20fec1d1 VARCHAR(255);
  p_Description_20fec1d1 TEXT;
  p_Category_20fec1d1 VARCHAR(100);
  p_Type_20fec1d1 VARCHAR(100);
  p_Length_20fec1d1 INTEGER;
  p_Precision_20fec1d1 INTEGER;
  p_Scale_20fec1d1 INTEGER;
  p_AllowsNull_20fec1d1 BOOLEAN;
  p_DefaultValue_20fec1d1 VARCHAR(255);
  p_IsPrimaryKey_20fec1d1 BOOLEAN;
  p_IsUniqueKey_20fec1d1 BOOLEAN;
  p_IsReadOnly_20fec1d1 BOOLEAN;
  p_IsRequired_20fec1d1 BOOLEAN;
  p_RelatedIntegrationObjectID_20fec1d1 UUID;
  p_RelatedIntegrationObjectFieldName_20fec1d1 VARCHAR(255);
  p_Sequence_20fec1d1 INTEGER;
  p_Configuration_20fec1d1 TEXT;
  p_Status_20fec1d1 VARCHAR(25);
  p_IsCustom_20fec1d1 BOOLEAN;
  p_MetadataSource_20fec1d1 VARCHAR(20);
BEGIN
  p_ID_20fec1d1 := '02CC5C83-D9B7-4DAC-B9EC-CC83FB6ECD69';
  p_IntegrationObjectID_20fec1d1 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_20fec1d1 := 'displayAs';
  p_DisplayName_20fec1d1 := 'Display As';
  p_Description_20fec1d1 := 'Numeric display format setting.';
  p_Type_20fec1d1 := 'TEXT';
  p_Length_20fec1d1 := 64;
  p_AllowsNull_20fec1d1 := TRUE;
  p_IsPrimaryKey_20fec1d1 := FALSE;
  p_IsUniqueKey_20fec1d1 := FALSE;
  p_IsReadOnly_20fec1d1 := TRUE;
  p_IsRequired_20fec1d1 := FALSE;
  p_Sequence_20fec1d1 := 10;
  p_Status_20fec1d1 := 'Active';
  p_IsCustom_20fec1d1 := FALSE;
  p_MetadataSource_20fec1d1 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_20fec1d1,
    'IntegrationObjectID', p_IntegrationObjectID_20fec1d1,
    'Name', p_Name_20fec1d1,
    'DisplayName', p_DisplayName_20fec1d1,
    'Description', p_Description_20fec1d1,
    'Category', p_Category_20fec1d1,
    'Type', p_Type_20fec1d1,
    'Length', p_Length_20fec1d1,
    'Precision', p_Precision_20fec1d1,
    'Scale', p_Scale_20fec1d1,
    'AllowsNull', p_AllowsNull_20fec1d1,
    'DefaultValue', p_DefaultValue_20fec1d1,
    'IsPrimaryKey', p_IsPrimaryKey_20fec1d1,
    'IsUniqueKey', p_IsUniqueKey_20fec1d1,
    'IsReadOnly', p_IsReadOnly_20fec1d1,
    'IsRequired', p_IsRequired_20fec1d1,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_20fec1d1,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_20fec1d1,
    'Sequence', p_Sequence_20fec1d1,
    'Configuration', p_Configuration_20fec1d1,
    'Status', p_Status_20fec1d1,
    'IsCustom', p_IsCustom_20fec1d1,
    'MetadataSource', p_MetadataSource_20fec1d1
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_20fec1d1, p_IntegrationObjectID := p_IntegrationObjectID_20fec1d1, p_Name := p_Name_20fec1d1, p_DisplayName := p_DisplayName_20fec1d1, p_Description := p_Description_20fec1d1, p_Category := p_Category_20fec1d1, p_Category_Clear := TRUE, p_Type := p_Type_20fec1d1, p_Length := p_Length_20fec1d1, p_Precision := p_Precision_20fec1d1, p_Precision_Clear := TRUE, p_Scale := p_Scale_20fec1d1, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_20fec1d1, p_DefaultValue := p_DefaultValue_20fec1d1, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_20fec1d1, p_IsUniqueKey := p_IsUniqueKey_20fec1d1, p_IsReadOnly := p_IsReadOnly_20fec1d1, p_IsRequired := p_IsRequired_20fec1d1, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_20fec1d1, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_20fec1d1, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_20fec1d1, p_Configuration := p_Configuration_20fec1d1, p_Configuration_Clear := TRUE, p_Status := p_Status_20fec1d1, p_IsCustom := p_IsCustom_20fec1d1, p_MetadataSource := p_MetadataSource_20fec1d1);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_919295d6 UUID;
  p_IntegrationObjectID_919295d6 UUID;
  p_Name_919295d6 VARCHAR(255);
  p_DisplayName_919295d6 VARCHAR(255);
  p_Description_919295d6 TEXT;
  p_Category_919295d6 VARCHAR(100);
  p_Type_919295d6 VARCHAR(100);
  p_Length_919295d6 INTEGER;
  p_Precision_919295d6 INTEGER;
  p_Scale_919295d6 INTEGER;
  p_AllowsNull_919295d6 BOOLEAN;
  p_DefaultValue_919295d6 VARCHAR(255);
  p_IsPrimaryKey_919295d6 BOOLEAN;
  p_IsUniqueKey_919295d6 BOOLEAN;
  p_IsReadOnly_919295d6 BOOLEAN;
  p_IsRequired_919295d6 BOOLEAN;
  p_RelatedIntegrationObjectID_919295d6 UUID;
  p_RelatedIntegrationObjectFieldName_919295d6 VARCHAR(255);
  p_Sequence_919295d6 INTEGER;
  p_Configuration_919295d6 TEXT;
  p_Status_919295d6 VARCHAR(25);
  p_IsCustom_919295d6 BOOLEAN;
  p_MetadataSource_919295d6 VARCHAR(20);
BEGIN
  p_ID_919295d6 := '4BE2695A-3A7B-4D07-A105-505E01685D2C';
  p_IntegrationObjectID_919295d6 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_919295d6 := 'decimalPrecision';
  p_DisplayName_919295d6 := 'Decimal Precision';
  p_Description_919295d6 := 'Decimal places displayed for values.';
  p_Type_919295d6 := 'integer';
  p_AllowsNull_919295d6 := TRUE;
  p_IsPrimaryKey_919295d6 := FALSE;
  p_IsUniqueKey_919295d6 := FALSE;
  p_IsReadOnly_919295d6 := TRUE;
  p_IsRequired_919295d6 := FALSE;
  p_Sequence_919295d6 := 11;
  p_Status_919295d6 := 'Active';
  p_IsCustom_919295d6 := FALSE;
  p_MetadataSource_919295d6 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_919295d6,
    'IntegrationObjectID', p_IntegrationObjectID_919295d6,
    'Name', p_Name_919295d6,
    'DisplayName', p_DisplayName_919295d6,
    'Description', p_Description_919295d6,
    'Category', p_Category_919295d6,
    'Type', p_Type_919295d6,
    'Length', p_Length_919295d6,
    'Precision', p_Precision_919295d6,
    'Scale', p_Scale_919295d6,
    'AllowsNull', p_AllowsNull_919295d6,
    'DefaultValue', p_DefaultValue_919295d6,
    'IsPrimaryKey', p_IsPrimaryKey_919295d6,
    'IsUniqueKey', p_IsUniqueKey_919295d6,
    'IsReadOnly', p_IsReadOnly_919295d6,
    'IsRequired', p_IsRequired_919295d6,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_919295d6,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_919295d6,
    'Sequence', p_Sequence_919295d6,
    'Configuration', p_Configuration_919295d6,
    'Status', p_Status_919295d6,
    'IsCustom', p_IsCustom_919295d6,
    'MetadataSource', p_MetadataSource_919295d6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_919295d6, p_IntegrationObjectID := p_IntegrationObjectID_919295d6, p_Name := p_Name_919295d6, p_DisplayName := p_DisplayName_919295d6, p_Description := p_Description_919295d6, p_Category := p_Category_919295d6, p_Category_Clear := TRUE, p_Type := p_Type_919295d6, p_Length := p_Length_919295d6, p_Length_Clear := TRUE, p_Precision := p_Precision_919295d6, p_Precision_Clear := TRUE, p_Scale := p_Scale_919295d6, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_919295d6, p_DefaultValue := p_DefaultValue_919295d6, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_919295d6, p_IsUniqueKey := p_IsUniqueKey_919295d6, p_IsReadOnly := p_IsReadOnly_919295d6, p_IsRequired := p_IsRequired_919295d6, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_919295d6, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_919295d6, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_919295d6, p_Configuration := p_Configuration_919295d6, p_Configuration_Clear := TRUE, p_Status := p_Status_919295d6, p_IsCustom := p_IsCustom_919295d6, p_MetadataSource := p_MetadataSource_919295d6);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_672ab93f UUID;
  p_IntegrationObjectID_672ab93f UUID;
  p_Name_672ab93f VARCHAR(255);
  p_DisplayName_672ab93f VARCHAR(255);
  p_Description_672ab93f TEXT;
  p_Category_672ab93f VARCHAR(100);
  p_Type_672ab93f VARCHAR(100);
  p_Length_672ab93f INTEGER;
  p_Precision_672ab93f INTEGER;
  p_Scale_672ab93f INTEGER;
  p_AllowsNull_672ab93f BOOLEAN;
  p_DefaultValue_672ab93f VARCHAR(255);
  p_IsPrimaryKey_672ab93f BOOLEAN;
  p_IsUniqueKey_672ab93f BOOLEAN;
  p_IsReadOnly_672ab93f BOOLEAN;
  p_IsRequired_672ab93f BOOLEAN;
  p_RelatedIntegrationObjectID_672ab93f UUID;
  p_RelatedIntegrationObjectFieldName_672ab93f VARCHAR(255);
  p_Sequence_672ab93f INTEGER;
  p_Configuration_672ab93f TEXT;
  p_Status_672ab93f VARCHAR(25);
  p_IsCustom_672ab93f BOOLEAN;
  p_MetadataSource_672ab93f VARCHAR(20);
BEGIN
  p_ID_672ab93f := '1F52D5FF-9A71-466B-A9B4-083C68AFA8E8';
  p_IntegrationObjectID_672ab93f := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_672ab93f := 'isAssumption';
  p_DisplayName_672ab93f := 'Is Assumption';
  p_Description_672ab93f := 'Whether this is an assumption account.';
  p_Type_672ab93f := 'boolean';
  p_AllowsNull_672ab93f := TRUE;
  p_IsPrimaryKey_672ab93f := FALSE;
  p_IsUniqueKey_672ab93f := FALSE;
  p_IsReadOnly_672ab93f := TRUE;
  p_IsRequired_672ab93f := FALSE;
  p_Sequence_672ab93f := 12;
  p_Status_672ab93f := 'Active';
  p_IsCustom_672ab93f := FALSE;
  p_MetadataSource_672ab93f := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_672ab93f,
    'IntegrationObjectID', p_IntegrationObjectID_672ab93f,
    'Name', p_Name_672ab93f,
    'DisplayName', p_DisplayName_672ab93f,
    'Description', p_Description_672ab93f,
    'Category', p_Category_672ab93f,
    'Type', p_Type_672ab93f,
    'Length', p_Length_672ab93f,
    'Precision', p_Precision_672ab93f,
    'Scale', p_Scale_672ab93f,
    'AllowsNull', p_AllowsNull_672ab93f,
    'DefaultValue', p_DefaultValue_672ab93f,
    'IsPrimaryKey', p_IsPrimaryKey_672ab93f,
    'IsUniqueKey', p_IsUniqueKey_672ab93f,
    'IsReadOnly', p_IsReadOnly_672ab93f,
    'IsRequired', p_IsRequired_672ab93f,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_672ab93f,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_672ab93f,
    'Sequence', p_Sequence_672ab93f,
    'Configuration', p_Configuration_672ab93f,
    'Status', p_Status_672ab93f,
    'IsCustom', p_IsCustom_672ab93f,
    'MetadataSource', p_MetadataSource_672ab93f
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_672ab93f, p_IntegrationObjectID := p_IntegrationObjectID_672ab93f, p_Name := p_Name_672ab93f, p_DisplayName := p_DisplayName_672ab93f, p_Description := p_Description_672ab93f, p_Category := p_Category_672ab93f, p_Category_Clear := TRUE, p_Type := p_Type_672ab93f, p_Length := p_Length_672ab93f, p_Length_Clear := TRUE, p_Precision := p_Precision_672ab93f, p_Precision_Clear := TRUE, p_Scale := p_Scale_672ab93f, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_672ab93f, p_DefaultValue := p_DefaultValue_672ab93f, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_672ab93f, p_IsUniqueKey := p_IsUniqueKey_672ab93f, p_IsReadOnly := p_IsReadOnly_672ab93f, p_IsRequired := p_IsRequired_672ab93f, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_672ab93f, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_672ab93f, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_672ab93f, p_Configuration := p_Configuration_672ab93f, p_Configuration_Clear := TRUE, p_Status := p_Status_672ab93f, p_IsCustom := p_IsCustom_672ab93f, p_MetadataSource := p_MetadataSource_672ab93f);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_57ddbbd9 UUID;
  p_IntegrationObjectID_57ddbbd9 UUID;
  p_Name_57ddbbd9 VARCHAR(255);
  p_DisplayName_57ddbbd9 VARCHAR(255);
  p_Description_57ddbbd9 TEXT;
  p_Category_57ddbbd9 VARCHAR(100);
  p_Type_57ddbbd9 VARCHAR(100);
  p_Length_57ddbbd9 INTEGER;
  p_Precision_57ddbbd9 INTEGER;
  p_Scale_57ddbbd9 INTEGER;
  p_AllowsNull_57ddbbd9 BOOLEAN;
  p_DefaultValue_57ddbbd9 VARCHAR(255);
  p_IsPrimaryKey_57ddbbd9 BOOLEAN;
  p_IsUniqueKey_57ddbbd9 BOOLEAN;
  p_IsReadOnly_57ddbbd9 BOOLEAN;
  p_IsRequired_57ddbbd9 BOOLEAN;
  p_RelatedIntegrationObjectID_57ddbbd9 UUID;
  p_RelatedIntegrationObjectFieldName_57ddbbd9 VARCHAR(255);
  p_Sequence_57ddbbd9 INTEGER;
  p_Configuration_57ddbbd9 TEXT;
  p_Status_57ddbbd9 VARCHAR(25);
  p_IsCustom_57ddbbd9 BOOLEAN;
  p_MetadataSource_57ddbbd9 VARCHAR(20);
BEGIN
  p_ID_57ddbbd9 := '251130E8-27CF-47B7-9AAB-930183F5B9CD';
  p_IntegrationObjectID_57ddbbd9 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_57ddbbd9 := 'suppressZeroes';
  p_DisplayName_57ddbbd9 := 'Suppress Zeroes';
  p_Description_57ddbbd9 := 'Whether zero values are suppressed in reports.';
  p_Type_57ddbbd9 := 'boolean';
  p_AllowsNull_57ddbbd9 := TRUE;
  p_IsPrimaryKey_57ddbbd9 := FALSE;
  p_IsUniqueKey_57ddbbd9 := FALSE;
  p_IsReadOnly_57ddbbd9 := TRUE;
  p_IsRequired_57ddbbd9 := FALSE;
  p_Sequence_57ddbbd9 := 13;
  p_Status_57ddbbd9 := 'Active';
  p_IsCustom_57ddbbd9 := FALSE;
  p_MetadataSource_57ddbbd9 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_57ddbbd9,
    'IntegrationObjectID', p_IntegrationObjectID_57ddbbd9,
    'Name', p_Name_57ddbbd9,
    'DisplayName', p_DisplayName_57ddbbd9,
    'Description', p_Description_57ddbbd9,
    'Category', p_Category_57ddbbd9,
    'Type', p_Type_57ddbbd9,
    'Length', p_Length_57ddbbd9,
    'Precision', p_Precision_57ddbbd9,
    'Scale', p_Scale_57ddbbd9,
    'AllowsNull', p_AllowsNull_57ddbbd9,
    'DefaultValue', p_DefaultValue_57ddbbd9,
    'IsPrimaryKey', p_IsPrimaryKey_57ddbbd9,
    'IsUniqueKey', p_IsUniqueKey_57ddbbd9,
    'IsReadOnly', p_IsReadOnly_57ddbbd9,
    'IsRequired', p_IsRequired_57ddbbd9,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_57ddbbd9,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_57ddbbd9,
    'Sequence', p_Sequence_57ddbbd9,
    'Configuration', p_Configuration_57ddbbd9,
    'Status', p_Status_57ddbbd9,
    'IsCustom', p_IsCustom_57ddbbd9,
    'MetadataSource', p_MetadataSource_57ddbbd9
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_57ddbbd9, p_IntegrationObjectID := p_IntegrationObjectID_57ddbbd9, p_Name := p_Name_57ddbbd9, p_DisplayName := p_DisplayName_57ddbbd9, p_Description := p_Description_57ddbbd9, p_Category := p_Category_57ddbbd9, p_Category_Clear := TRUE, p_Type := p_Type_57ddbbd9, p_Length := p_Length_57ddbbd9, p_Length_Clear := TRUE, p_Precision := p_Precision_57ddbbd9, p_Precision_Clear := TRUE, p_Scale := p_Scale_57ddbbd9, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_57ddbbd9, p_DefaultValue := p_DefaultValue_57ddbbd9, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_57ddbbd9, p_IsUniqueKey := p_IsUniqueKey_57ddbbd9, p_IsReadOnly := p_IsReadOnly_57ddbbd9, p_IsRequired := p_IsRequired_57ddbbd9, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_57ddbbd9, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_57ddbbd9, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_57ddbbd9, p_Configuration := p_Configuration_57ddbbd9, p_Configuration_Clear := TRUE, p_Status := p_Status_57ddbbd9, p_IsCustom := p_IsCustom_57ddbbd9, p_MetadataSource := p_MetadataSource_57ddbbd9);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f69e9a14 UUID;
  p_IntegrationObjectID_f69e9a14 UUID;
  p_Name_f69e9a14 VARCHAR(255);
  p_DisplayName_f69e9a14 VARCHAR(255);
  p_Description_f69e9a14 TEXT;
  p_Category_f69e9a14 VARCHAR(100);
  p_Type_f69e9a14 VARCHAR(100);
  p_Length_f69e9a14 INTEGER;
  p_Precision_f69e9a14 INTEGER;
  p_Scale_f69e9a14 INTEGER;
  p_AllowsNull_f69e9a14 BOOLEAN;
  p_DefaultValue_f69e9a14 VARCHAR(255);
  p_IsPrimaryKey_f69e9a14 BOOLEAN;
  p_IsUniqueKey_f69e9a14 BOOLEAN;
  p_IsReadOnly_f69e9a14 BOOLEAN;
  p_IsRequired_f69e9a14 BOOLEAN;
  p_RelatedIntegrationObjectID_f69e9a14 UUID;
  p_RelatedIntegrationObjectFieldName_f69e9a14 VARCHAR(255);
  p_Sequence_f69e9a14 INTEGER;
  p_Configuration_f69e9a14 TEXT;
  p_Status_f69e9a14 VARCHAR(25);
  p_IsCustom_f69e9a14 BOOLEAN;
  p_MetadataSource_f69e9a14 VARCHAR(20);
BEGIN
  p_ID_f69e9a14 := 'FC2C7F5F-C32A-4A75-A2CC-69F6D7769781';
  p_IntegrationObjectID_f69e9a14 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_f69e9a14 := 'isDefaultRoot';
  p_DisplayName_f69e9a14 := 'Is Default Root';
  p_Description_f69e9a14 := 'Whether this account is a default root node.';
  p_Type_f69e9a14 := 'boolean';
  p_AllowsNull_f69e9a14 := TRUE;
  p_IsPrimaryKey_f69e9a14 := FALSE;
  p_IsUniqueKey_f69e9a14 := FALSE;
  p_IsReadOnly_f69e9a14 := TRUE;
  p_IsRequired_f69e9a14 := FALSE;
  p_Sequence_f69e9a14 := 14;
  p_Status_f69e9a14 := 'Active';
  p_IsCustom_f69e9a14 := FALSE;
  p_MetadataSource_f69e9a14 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f69e9a14,
    'IntegrationObjectID', p_IntegrationObjectID_f69e9a14,
    'Name', p_Name_f69e9a14,
    'DisplayName', p_DisplayName_f69e9a14,
    'Description', p_Description_f69e9a14,
    'Category', p_Category_f69e9a14,
    'Type', p_Type_f69e9a14,
    'Length', p_Length_f69e9a14,
    'Precision', p_Precision_f69e9a14,
    'Scale', p_Scale_f69e9a14,
    'AllowsNull', p_AllowsNull_f69e9a14,
    'DefaultValue', p_DefaultValue_f69e9a14,
    'IsPrimaryKey', p_IsPrimaryKey_f69e9a14,
    'IsUniqueKey', p_IsUniqueKey_f69e9a14,
    'IsReadOnly', p_IsReadOnly_f69e9a14,
    'IsRequired', p_IsRequired_f69e9a14,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f69e9a14,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f69e9a14,
    'Sequence', p_Sequence_f69e9a14,
    'Configuration', p_Configuration_f69e9a14,
    'Status', p_Status_f69e9a14,
    'IsCustom', p_IsCustom_f69e9a14,
    'MetadataSource', p_MetadataSource_f69e9a14
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f69e9a14, p_IntegrationObjectID := p_IntegrationObjectID_f69e9a14, p_Name := p_Name_f69e9a14, p_DisplayName := p_DisplayName_f69e9a14, p_Description := p_Description_f69e9a14, p_Category := p_Category_f69e9a14, p_Category_Clear := TRUE, p_Type := p_Type_f69e9a14, p_Length := p_Length_f69e9a14, p_Length_Clear := TRUE, p_Precision := p_Precision_f69e9a14, p_Precision_Clear := TRUE, p_Scale := p_Scale_f69e9a14, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f69e9a14, p_DefaultValue := p_DefaultValue_f69e9a14, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f69e9a14, p_IsUniqueKey := p_IsUniqueKey_f69e9a14, p_IsReadOnly := p_IsReadOnly_f69e9a14, p_IsRequired := p_IsRequired_f69e9a14, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f69e9a14, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f69e9a14, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f69e9a14, p_Configuration := p_Configuration_f69e9a14, p_Configuration_Clear := TRUE, p_Status := p_Status_f69e9a14, p_IsCustom := p_IsCustom_f69e9a14, p_MetadataSource := p_MetadataSource_f69e9a14);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e700c48f UUID;
  p_IntegrationObjectID_e700c48f UUID;
  p_Name_e700c48f VARCHAR(255);
  p_DisplayName_e700c48f VARCHAR(255);
  p_Description_e700c48f TEXT;
  p_Category_e700c48f VARCHAR(100);
  p_Type_e700c48f VARCHAR(100);
  p_Length_e700c48f INTEGER;
  p_Precision_e700c48f INTEGER;
  p_Scale_e700c48f INTEGER;
  p_AllowsNull_e700c48f BOOLEAN;
  p_DefaultValue_e700c48f VARCHAR(255);
  p_IsPrimaryKey_e700c48f BOOLEAN;
  p_IsUniqueKey_e700c48f BOOLEAN;
  p_IsReadOnly_e700c48f BOOLEAN;
  p_IsRequired_e700c48f BOOLEAN;
  p_RelatedIntegrationObjectID_e700c48f UUID;
  p_RelatedIntegrationObjectFieldName_e700c48f VARCHAR(255);
  p_Sequence_e700c48f INTEGER;
  p_Configuration_e700c48f TEXT;
  p_Status_e700c48f VARCHAR(25);
  p_IsCustom_e700c48f BOOLEAN;
  p_MetadataSource_e700c48f VARCHAR(20);
BEGIN
  p_ID_e700c48f := '332F5ABE-04B9-4B68-9A0E-85CD29185B5D';
  p_IntegrationObjectID_e700c48f := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_e700c48f := 'balanceType';
  p_DisplayName_e700c48f := 'Balance Type';
  p_Description_e700c48f := 'Debit or credit balance classification.';
  p_Type_e700c48f := 'TEXT';
  p_Length_e700c48f := 64;
  p_AllowsNull_e700c48f := TRUE;
  p_IsPrimaryKey_e700c48f := FALSE;
  p_IsUniqueKey_e700c48f := FALSE;
  p_IsReadOnly_e700c48f := TRUE;
  p_IsRequired_e700c48f := FALSE;
  p_Sequence_e700c48f := 15;
  p_Status_e700c48f := 'Active';
  p_IsCustom_e700c48f := FALSE;
  p_MetadataSource_e700c48f := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e700c48f,
    'IntegrationObjectID', p_IntegrationObjectID_e700c48f,
    'Name', p_Name_e700c48f,
    'DisplayName', p_DisplayName_e700c48f,
    'Description', p_Description_e700c48f,
    'Category', p_Category_e700c48f,
    'Type', p_Type_e700c48f,
    'Length', p_Length_e700c48f,
    'Precision', p_Precision_e700c48f,
    'Scale', p_Scale_e700c48f,
    'AllowsNull', p_AllowsNull_e700c48f,
    'DefaultValue', p_DefaultValue_e700c48f,
    'IsPrimaryKey', p_IsPrimaryKey_e700c48f,
    'IsUniqueKey', p_IsUniqueKey_e700c48f,
    'IsReadOnly', p_IsReadOnly_e700c48f,
    'IsRequired', p_IsRequired_e700c48f,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e700c48f,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e700c48f,
    'Sequence', p_Sequence_e700c48f,
    'Configuration', p_Configuration_e700c48f,
    'Status', p_Status_e700c48f,
    'IsCustom', p_IsCustom_e700c48f,
    'MetadataSource', p_MetadataSource_e700c48f
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e700c48f, p_IntegrationObjectID := p_IntegrationObjectID_e700c48f, p_Name := p_Name_e700c48f, p_DisplayName := p_DisplayName_e700c48f, p_Description := p_Description_e700c48f, p_Category := p_Category_e700c48f, p_Category_Clear := TRUE, p_Type := p_Type_e700c48f, p_Length := p_Length_e700c48f, p_Precision := p_Precision_e700c48f, p_Precision_Clear := TRUE, p_Scale := p_Scale_e700c48f, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e700c48f, p_DefaultValue := p_DefaultValue_e700c48f, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e700c48f, p_IsUniqueKey := p_IsUniqueKey_e700c48f, p_IsReadOnly := p_IsReadOnly_e700c48f, p_IsRequired := p_IsRequired_e700c48f, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e700c48f, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e700c48f, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e700c48f, p_Configuration := p_Configuration_e700c48f, p_Configuration_Clear := TRUE, p_Status := p_Status_e700c48f, p_IsCustom := p_IsCustom_e700c48f, p_MetadataSource := p_MetadataSource_e700c48f);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_ced45c35 UUID;
  p_IntegrationObjectID_ced45c35 UUID;
  p_Name_ced45c35 VARCHAR(255);
  p_DisplayName_ced45c35 VARCHAR(255);
  p_Description_ced45c35 TEXT;
  p_Category_ced45c35 VARCHAR(100);
  p_Type_ced45c35 VARCHAR(100);
  p_Length_ced45c35 INTEGER;
  p_Precision_ced45c35 INTEGER;
  p_Scale_ced45c35 INTEGER;
  p_AllowsNull_ced45c35 BOOLEAN;
  p_DefaultValue_ced45c35 VARCHAR(255);
  p_IsPrimaryKey_ced45c35 BOOLEAN;
  p_IsUniqueKey_ced45c35 BOOLEAN;
  p_IsReadOnly_ced45c35 BOOLEAN;
  p_IsRequired_ced45c35 BOOLEAN;
  p_RelatedIntegrationObjectID_ced45c35 UUID;
  p_RelatedIntegrationObjectFieldName_ced45c35 VARCHAR(255);
  p_Sequence_ced45c35 INTEGER;
  p_Configuration_ced45c35 TEXT;
  p_Status_ced45c35 VARCHAR(25);
  p_IsCustom_ced45c35 BOOLEAN;
  p_MetadataSource_ced45c35 VARCHAR(20);
BEGIN
  p_ID_ced45c35 := '60969F40-58E0-47AB-BFFB-2CD204EDAE1B';
  p_IntegrationObjectID_ced45c35 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_ced45c35 := 'isLinked';
  p_DisplayName_ced45c35 := 'Is Linked';
  p_Description_ced45c35 := 'Whether the account is linked to another sheet or account.';
  p_Type_ced45c35 := 'boolean';
  p_AllowsNull_ced45c35 := TRUE;
  p_IsPrimaryKey_ced45c35 := FALSE;
  p_IsUniqueKey_ced45c35 := FALSE;
  p_IsReadOnly_ced45c35 := TRUE;
  p_IsRequired_ced45c35 := FALSE;
  p_Sequence_ced45c35 := 16;
  p_Status_ced45c35 := 'Active';
  p_IsCustom_ced45c35 := FALSE;
  p_MetadataSource_ced45c35 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_ced45c35,
    'IntegrationObjectID', p_IntegrationObjectID_ced45c35,
    'Name', p_Name_ced45c35,
    'DisplayName', p_DisplayName_ced45c35,
    'Description', p_Description_ced45c35,
    'Category', p_Category_ced45c35,
    'Type', p_Type_ced45c35,
    'Length', p_Length_ced45c35,
    'Precision', p_Precision_ced45c35,
    'Scale', p_Scale_ced45c35,
    'AllowsNull', p_AllowsNull_ced45c35,
    'DefaultValue', p_DefaultValue_ced45c35,
    'IsPrimaryKey', p_IsPrimaryKey_ced45c35,
    'IsUniqueKey', p_IsUniqueKey_ced45c35,
    'IsReadOnly', p_IsReadOnly_ced45c35,
    'IsRequired', p_IsRequired_ced45c35,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_ced45c35,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_ced45c35,
    'Sequence', p_Sequence_ced45c35,
    'Configuration', p_Configuration_ced45c35,
    'Status', p_Status_ced45c35,
    'IsCustom', p_IsCustom_ced45c35,
    'MetadataSource', p_MetadataSource_ced45c35
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_ced45c35, p_IntegrationObjectID := p_IntegrationObjectID_ced45c35, p_Name := p_Name_ced45c35, p_DisplayName := p_DisplayName_ced45c35, p_Description := p_Description_ced45c35, p_Category := p_Category_ced45c35, p_Category_Clear := TRUE, p_Type := p_Type_ced45c35, p_Length := p_Length_ced45c35, p_Length_Clear := TRUE, p_Precision := p_Precision_ced45c35, p_Precision_Clear := TRUE, p_Scale := p_Scale_ced45c35, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_ced45c35, p_DefaultValue := p_DefaultValue_ced45c35, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_ced45c35, p_IsUniqueKey := p_IsUniqueKey_ced45c35, p_IsReadOnly := p_IsReadOnly_ced45c35, p_IsRequired := p_IsRequired_ced45c35, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_ced45c35, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_ced45c35, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_ced45c35, p_Configuration := p_Configuration_ced45c35, p_Configuration_Clear := TRUE, p_Status := p_Status_ced45c35, p_IsCustom := p_IsCustom_ced45c35, p_MetadataSource := p_MetadataSource_ced45c35);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c5fd21ed UUID;
  p_IntegrationObjectID_c5fd21ed UUID;
  p_Name_c5fd21ed VARCHAR(255);
  p_DisplayName_c5fd21ed VARCHAR(255);
  p_Description_c5fd21ed TEXT;
  p_Category_c5fd21ed VARCHAR(100);
  p_Type_c5fd21ed VARCHAR(100);
  p_Length_c5fd21ed INTEGER;
  p_Precision_c5fd21ed INTEGER;
  p_Scale_c5fd21ed INTEGER;
  p_AllowsNull_c5fd21ed BOOLEAN;
  p_DefaultValue_c5fd21ed VARCHAR(255);
  p_IsPrimaryKey_c5fd21ed BOOLEAN;
  p_IsUniqueKey_c5fd21ed BOOLEAN;
  p_IsReadOnly_c5fd21ed BOOLEAN;
  p_IsRequired_c5fd21ed BOOLEAN;
  p_RelatedIntegrationObjectID_c5fd21ed UUID;
  p_RelatedIntegrationObjectFieldName_c5fd21ed VARCHAR(255);
  p_Sequence_c5fd21ed INTEGER;
  p_Configuration_c5fd21ed TEXT;
  p_Status_c5fd21ed VARCHAR(25);
  p_IsCustom_c5fd21ed BOOLEAN;
  p_MetadataSource_c5fd21ed VARCHAR(20);
BEGIN
  p_ID_c5fd21ed := '0439301F-D9CA-43E3-9135-494A885B2268';
  p_IntegrationObjectID_c5fd21ed := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_c5fd21ed := 'owningSheetId';
  p_DisplayName_c5fd21ed := 'Owning Sheet ID';
  p_Description_c5fd21ed := 'Internal ID of the sheet owning this account.';
  p_Type_c5fd21ed := 'TEXT';
  p_Length_c5fd21ed := 64;
  p_AllowsNull_c5fd21ed := TRUE;
  p_IsPrimaryKey_c5fd21ed := FALSE;
  p_IsUniqueKey_c5fd21ed := FALSE;
  p_IsReadOnly_c5fd21ed := TRUE;
  p_IsRequired_c5fd21ed := FALSE;
  p_Sequence_c5fd21ed := 17;
  p_Status_c5fd21ed := 'Active';
  p_IsCustom_c5fd21ed := FALSE;
  p_MetadataSource_c5fd21ed := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c5fd21ed,
    'IntegrationObjectID', p_IntegrationObjectID_c5fd21ed,
    'Name', p_Name_c5fd21ed,
    'DisplayName', p_DisplayName_c5fd21ed,
    'Description', p_Description_c5fd21ed,
    'Category', p_Category_c5fd21ed,
    'Type', p_Type_c5fd21ed,
    'Length', p_Length_c5fd21ed,
    'Precision', p_Precision_c5fd21ed,
    'Scale', p_Scale_c5fd21ed,
    'AllowsNull', p_AllowsNull_c5fd21ed,
    'DefaultValue', p_DefaultValue_c5fd21ed,
    'IsPrimaryKey', p_IsPrimaryKey_c5fd21ed,
    'IsUniqueKey', p_IsUniqueKey_c5fd21ed,
    'IsReadOnly', p_IsReadOnly_c5fd21ed,
    'IsRequired', p_IsRequired_c5fd21ed,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c5fd21ed,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c5fd21ed,
    'Sequence', p_Sequence_c5fd21ed,
    'Configuration', p_Configuration_c5fd21ed,
    'Status', p_Status_c5fd21ed,
    'IsCustom', p_IsCustom_c5fd21ed,
    'MetadataSource', p_MetadataSource_c5fd21ed
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c5fd21ed, p_IntegrationObjectID := p_IntegrationObjectID_c5fd21ed, p_Name := p_Name_c5fd21ed, p_DisplayName := p_DisplayName_c5fd21ed, p_Description := p_Description_c5fd21ed, p_Category := p_Category_c5fd21ed, p_Category_Clear := TRUE, p_Type := p_Type_c5fd21ed, p_Length := p_Length_c5fd21ed, p_Precision := p_Precision_c5fd21ed, p_Precision_Clear := TRUE, p_Scale := p_Scale_c5fd21ed, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c5fd21ed, p_DefaultValue := p_DefaultValue_c5fd21ed, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c5fd21ed, p_IsUniqueKey := p_IsUniqueKey_c5fd21ed, p_IsReadOnly := p_IsReadOnly_c5fd21ed, p_IsRequired := p_IsRequired_c5fd21ed, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c5fd21ed, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c5fd21ed, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c5fd21ed, p_Configuration := p_Configuration_c5fd21ed, p_Configuration_Clear := TRUE, p_Status := p_Status_c5fd21ed, p_IsCustom := p_IsCustom_c5fd21ed, p_MetadataSource := p_MetadataSource_c5fd21ed);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_63529684 UUID;
  p_IntegrationObjectID_63529684 UUID;
  p_Name_63529684 VARCHAR(255);
  p_DisplayName_63529684 VARCHAR(255);
  p_Description_63529684 TEXT;
  p_Category_63529684 VARCHAR(100);
  p_Type_63529684 VARCHAR(100);
  p_Length_63529684 INTEGER;
  p_Precision_63529684 INTEGER;
  p_Scale_63529684 INTEGER;
  p_AllowsNull_63529684 BOOLEAN;
  p_DefaultValue_63529684 VARCHAR(255);
  p_IsPrimaryKey_63529684 BOOLEAN;
  p_IsUniqueKey_63529684 BOOLEAN;
  p_IsReadOnly_63529684 BOOLEAN;
  p_IsRequired_63529684 BOOLEAN;
  p_RelatedIntegrationObjectID_63529684 UUID;
  p_RelatedIntegrationObjectFieldName_63529684 VARCHAR(255);
  p_Sequence_63529684 INTEGER;
  p_Configuration_63529684 TEXT;
  p_Status_63529684 VARCHAR(25);
  p_IsCustom_63529684 BOOLEAN;
  p_MetadataSource_63529684 VARCHAR(20);
BEGIN
  p_ID_63529684 := 'F3C8610E-DC50-48F1-86DA-EC8473A697E6';
  p_IntegrationObjectID_63529684 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_63529684 := 'isSystem';
  p_DisplayName_63529684 := 'Is System';
  p_Description_63529684 := 'Whether this is a system-managed account.';
  p_Type_63529684 := 'boolean';
  p_AllowsNull_63529684 := TRUE;
  p_IsPrimaryKey_63529684 := FALSE;
  p_IsUniqueKey_63529684 := FALSE;
  p_IsReadOnly_63529684 := TRUE;
  p_IsRequired_63529684 := FALSE;
  p_Sequence_63529684 := 18;
  p_Status_63529684 := 'Active';
  p_IsCustom_63529684 := FALSE;
  p_MetadataSource_63529684 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_63529684,
    'IntegrationObjectID', p_IntegrationObjectID_63529684,
    'Name', p_Name_63529684,
    'DisplayName', p_DisplayName_63529684,
    'Description', p_Description_63529684,
    'Category', p_Category_63529684,
    'Type', p_Type_63529684,
    'Length', p_Length_63529684,
    'Precision', p_Precision_63529684,
    'Scale', p_Scale_63529684,
    'AllowsNull', p_AllowsNull_63529684,
    'DefaultValue', p_DefaultValue_63529684,
    'IsPrimaryKey', p_IsPrimaryKey_63529684,
    'IsUniqueKey', p_IsUniqueKey_63529684,
    'IsReadOnly', p_IsReadOnly_63529684,
    'IsRequired', p_IsRequired_63529684,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_63529684,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_63529684,
    'Sequence', p_Sequence_63529684,
    'Configuration', p_Configuration_63529684,
    'Status', p_Status_63529684,
    'IsCustom', p_IsCustom_63529684,
    'MetadataSource', p_MetadataSource_63529684
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_63529684, p_IntegrationObjectID := p_IntegrationObjectID_63529684, p_Name := p_Name_63529684, p_DisplayName := p_DisplayName_63529684, p_Description := p_Description_63529684, p_Category := p_Category_63529684, p_Category_Clear := TRUE, p_Type := p_Type_63529684, p_Length := p_Length_63529684, p_Length_Clear := TRUE, p_Precision := p_Precision_63529684, p_Precision_Clear := TRUE, p_Scale := p_Scale_63529684, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_63529684, p_DefaultValue := p_DefaultValue_63529684, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_63529684, p_IsUniqueKey := p_IsUniqueKey_63529684, p_IsReadOnly := p_IsReadOnly_63529684, p_IsRequired := p_IsRequired_63529684, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_63529684, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_63529684, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_63529684, p_Configuration := p_Configuration_63529684, p_Configuration_Clear := TRUE, p_Status := p_Status_63529684, p_IsCustom := p_IsCustom_63529684, p_MetadataSource := p_MetadataSource_63529684);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c67ed088 UUID;
  p_IntegrationObjectID_c67ed088 UUID;
  p_Name_c67ed088 VARCHAR(255);
  p_DisplayName_c67ed088 VARCHAR(255);
  p_Description_c67ed088 TEXT;
  p_Category_c67ed088 VARCHAR(100);
  p_Type_c67ed088 VARCHAR(100);
  p_Length_c67ed088 INTEGER;
  p_Precision_c67ed088 INTEGER;
  p_Scale_c67ed088 INTEGER;
  p_AllowsNull_c67ed088 BOOLEAN;
  p_DefaultValue_c67ed088 VARCHAR(255);
  p_IsPrimaryKey_c67ed088 BOOLEAN;
  p_IsUniqueKey_c67ed088 BOOLEAN;
  p_IsReadOnly_c67ed088 BOOLEAN;
  p_IsRequired_c67ed088 BOOLEAN;
  p_RelatedIntegrationObjectID_c67ed088 UUID;
  p_RelatedIntegrationObjectFieldName_c67ed088 VARCHAR(255);
  p_Sequence_c67ed088 INTEGER;
  p_Configuration_c67ed088 TEXT;
  p_Status_c67ed088 VARCHAR(25);
  p_IsCustom_c67ed088 BOOLEAN;
  p_MetadataSource_c67ed088 VARCHAR(20);
BEGIN
  p_ID_c67ed088 := 'C8776A46-68D7-4C89-AE61-EDD4EBDEACC6';
  p_IntegrationObjectID_c67ed088 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_c67ed088 := 'isIntercompany';
  p_DisplayName_c67ed088 := 'Is Intercompany';
  p_Description_c67ed088 := 'Whether intercompany eliminations apply.';
  p_Type_c67ed088 := 'boolean';
  p_AllowsNull_c67ed088 := TRUE;
  p_IsPrimaryKey_c67ed088 := FALSE;
  p_IsUniqueKey_c67ed088 := FALSE;
  p_IsReadOnly_c67ed088 := TRUE;
  p_IsRequired_c67ed088 := FALSE;
  p_Sequence_c67ed088 := 19;
  p_Status_c67ed088 := 'Active';
  p_IsCustom_c67ed088 := FALSE;
  p_MetadataSource_c67ed088 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c67ed088,
    'IntegrationObjectID', p_IntegrationObjectID_c67ed088,
    'Name', p_Name_c67ed088,
    'DisplayName', p_DisplayName_c67ed088,
    'Description', p_Description_c67ed088,
    'Category', p_Category_c67ed088,
    'Type', p_Type_c67ed088,
    'Length', p_Length_c67ed088,
    'Precision', p_Precision_c67ed088,
    'Scale', p_Scale_c67ed088,
    'AllowsNull', p_AllowsNull_c67ed088,
    'DefaultValue', p_DefaultValue_c67ed088,
    'IsPrimaryKey', p_IsPrimaryKey_c67ed088,
    'IsUniqueKey', p_IsUniqueKey_c67ed088,
    'IsReadOnly', p_IsReadOnly_c67ed088,
    'IsRequired', p_IsRequired_c67ed088,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c67ed088,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c67ed088,
    'Sequence', p_Sequence_c67ed088,
    'Configuration', p_Configuration_c67ed088,
    'Status', p_Status_c67ed088,
    'IsCustom', p_IsCustom_c67ed088,
    'MetadataSource', p_MetadataSource_c67ed088
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c67ed088, p_IntegrationObjectID := p_IntegrationObjectID_c67ed088, p_Name := p_Name_c67ed088, p_DisplayName := p_DisplayName_c67ed088, p_Description := p_Description_c67ed088, p_Category := p_Category_c67ed088, p_Category_Clear := TRUE, p_Type := p_Type_c67ed088, p_Length := p_Length_c67ed088, p_Length_Clear := TRUE, p_Precision := p_Precision_c67ed088, p_Precision_Clear := TRUE, p_Scale := p_Scale_c67ed088, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c67ed088, p_DefaultValue := p_DefaultValue_c67ed088, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c67ed088, p_IsUniqueKey := p_IsUniqueKey_c67ed088, p_IsReadOnly := p_IsReadOnly_c67ed088, p_IsRequired := p_IsRequired_c67ed088, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c67ed088, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c67ed088, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c67ed088, p_Configuration := p_Configuration_c67ed088, p_Configuration_Clear := TRUE, p_Status := p_Status_c67ed088, p_IsCustom := p_IsCustom_c67ed088, p_MetadataSource := p_MetadataSource_c67ed088);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_d864c6b2 UUID;
  p_IntegrationObjectID_d864c6b2 UUID;
  p_Name_d864c6b2 VARCHAR(255);
  p_DisplayName_d864c6b2 VARCHAR(255);
  p_Description_d864c6b2 TEXT;
  p_Category_d864c6b2 VARCHAR(100);
  p_Type_d864c6b2 VARCHAR(100);
  p_Length_d864c6b2 INTEGER;
  p_Precision_d864c6b2 INTEGER;
  p_Scale_d864c6b2 INTEGER;
  p_AllowsNull_d864c6b2 BOOLEAN;
  p_DefaultValue_d864c6b2 VARCHAR(255);
  p_IsPrimaryKey_d864c6b2 BOOLEAN;
  p_IsUniqueKey_d864c6b2 BOOLEAN;
  p_IsReadOnly_d864c6b2 BOOLEAN;
  p_IsRequired_d864c6b2 BOOLEAN;
  p_RelatedIntegrationObjectID_d864c6b2 UUID;
  p_RelatedIntegrationObjectFieldName_d864c6b2 VARCHAR(255);
  p_Sequence_d864c6b2 INTEGER;
  p_Configuration_d864c6b2 TEXT;
  p_Status_d864c6b2 VARCHAR(25);
  p_IsCustom_d864c6b2 BOOLEAN;
  p_MetadataSource_d864c6b2 VARCHAR(20);
BEGIN
  p_ID_d864c6b2 := 'B49C73A6-A8D9-4B4F-A112-566FCFB0AD49';
  p_IntegrationObjectID_d864c6b2 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_d864c6b2 := 'dataEntryType';
  p_DisplayName_d864c6b2 := 'Data Entry Type';
  p_Description_d864c6b2 := 'Data entry mode for this account.';
  p_Type_d864c6b2 := 'TEXT';
  p_Length_d864c6b2 := 64;
  p_AllowsNull_d864c6b2 := TRUE;
  p_IsPrimaryKey_d864c6b2 := FALSE;
  p_IsUniqueKey_d864c6b2 := FALSE;
  p_IsReadOnly_d864c6b2 := TRUE;
  p_IsRequired_d864c6b2 := FALSE;
  p_Sequence_d864c6b2 := 20;
  p_Status_d864c6b2 := 'Active';
  p_IsCustom_d864c6b2 := FALSE;
  p_MetadataSource_d864c6b2 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_d864c6b2,
    'IntegrationObjectID', p_IntegrationObjectID_d864c6b2,
    'Name', p_Name_d864c6b2,
    'DisplayName', p_DisplayName_d864c6b2,
    'Description', p_Description_d864c6b2,
    'Category', p_Category_d864c6b2,
    'Type', p_Type_d864c6b2,
    'Length', p_Length_d864c6b2,
    'Precision', p_Precision_d864c6b2,
    'Scale', p_Scale_d864c6b2,
    'AllowsNull', p_AllowsNull_d864c6b2,
    'DefaultValue', p_DefaultValue_d864c6b2,
    'IsPrimaryKey', p_IsPrimaryKey_d864c6b2,
    'IsUniqueKey', p_IsUniqueKey_d864c6b2,
    'IsReadOnly', p_IsReadOnly_d864c6b2,
    'IsRequired', p_IsRequired_d864c6b2,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_d864c6b2,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_d864c6b2,
    'Sequence', p_Sequence_d864c6b2,
    'Configuration', p_Configuration_d864c6b2,
    'Status', p_Status_d864c6b2,
    'IsCustom', p_IsCustom_d864c6b2,
    'MetadataSource', p_MetadataSource_d864c6b2
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_d864c6b2, p_IntegrationObjectID := p_IntegrationObjectID_d864c6b2, p_Name := p_Name_d864c6b2, p_DisplayName := p_DisplayName_d864c6b2, p_Description := p_Description_d864c6b2, p_Category := p_Category_d864c6b2, p_Category_Clear := TRUE, p_Type := p_Type_d864c6b2, p_Length := p_Length_d864c6b2, p_Precision := p_Precision_d864c6b2, p_Precision_Clear := TRUE, p_Scale := p_Scale_d864c6b2, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_d864c6b2, p_DefaultValue := p_DefaultValue_d864c6b2, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_d864c6b2, p_IsUniqueKey := p_IsUniqueKey_d864c6b2, p_IsReadOnly := p_IsReadOnly_d864c6b2, p_IsRequired := p_IsRequired_d864c6b2, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_d864c6b2, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_d864c6b2, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_d864c6b2, p_Configuration := p_Configuration_d864c6b2, p_Configuration_Clear := TRUE, p_Status := p_Status_d864c6b2, p_IsCustom := p_IsCustom_d864c6b2, p_MetadataSource := p_MetadataSource_d864c6b2);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5f7ccaa3 UUID;
  p_IntegrationObjectID_5f7ccaa3 UUID;
  p_Name_5f7ccaa3 VARCHAR(255);
  p_DisplayName_5f7ccaa3 VARCHAR(255);
  p_Description_5f7ccaa3 TEXT;
  p_Category_5f7ccaa3 VARCHAR(100);
  p_Type_5f7ccaa3 VARCHAR(100);
  p_Length_5f7ccaa3 INTEGER;
  p_Precision_5f7ccaa3 INTEGER;
  p_Scale_5f7ccaa3 INTEGER;
  p_AllowsNull_5f7ccaa3 BOOLEAN;
  p_DefaultValue_5f7ccaa3 VARCHAR(255);
  p_IsPrimaryKey_5f7ccaa3 BOOLEAN;
  p_IsUniqueKey_5f7ccaa3 BOOLEAN;
  p_IsReadOnly_5f7ccaa3 BOOLEAN;
  p_IsRequired_5f7ccaa3 BOOLEAN;
  p_RelatedIntegrationObjectID_5f7ccaa3 UUID;
  p_RelatedIntegrationObjectFieldName_5f7ccaa3 VARCHAR(255);
  p_Sequence_5f7ccaa3 INTEGER;
  p_Configuration_5f7ccaa3 TEXT;
  p_Status_5f7ccaa3 VARCHAR(25);
  p_IsCustom_5f7ccaa3 BOOLEAN;
  p_MetadataSource_5f7ccaa3 VARCHAR(20);
BEGIN
  p_ID_5f7ccaa3 := '9C353E02-D382-4C43-98F5-74316F1263D8';
  p_IntegrationObjectID_5f7ccaa3 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_5f7ccaa3 := 'planBy';
  p_DisplayName_5f7ccaa3 := 'Plan By';
  p_Description_5f7ccaa3 := 'Granularity used for planning values.';
  p_Type_5f7ccaa3 := 'TEXT';
  p_Length_5f7ccaa3 := 64;
  p_AllowsNull_5f7ccaa3 := TRUE;
  p_IsPrimaryKey_5f7ccaa3 := FALSE;
  p_IsUniqueKey_5f7ccaa3 := FALSE;
  p_IsReadOnly_5f7ccaa3 := TRUE;
  p_IsRequired_5f7ccaa3 := FALSE;
  p_Sequence_5f7ccaa3 := 21;
  p_Status_5f7ccaa3 := 'Active';
  p_IsCustom_5f7ccaa3 := FALSE;
  p_MetadataSource_5f7ccaa3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5f7ccaa3,
    'IntegrationObjectID', p_IntegrationObjectID_5f7ccaa3,
    'Name', p_Name_5f7ccaa3,
    'DisplayName', p_DisplayName_5f7ccaa3,
    'Description', p_Description_5f7ccaa3,
    'Category', p_Category_5f7ccaa3,
    'Type', p_Type_5f7ccaa3,
    'Length', p_Length_5f7ccaa3,
    'Precision', p_Precision_5f7ccaa3,
    'Scale', p_Scale_5f7ccaa3,
    'AllowsNull', p_AllowsNull_5f7ccaa3,
    'DefaultValue', p_DefaultValue_5f7ccaa3,
    'IsPrimaryKey', p_IsPrimaryKey_5f7ccaa3,
    'IsUniqueKey', p_IsUniqueKey_5f7ccaa3,
    'IsReadOnly', p_IsReadOnly_5f7ccaa3,
    'IsRequired', p_IsRequired_5f7ccaa3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5f7ccaa3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5f7ccaa3,
    'Sequence', p_Sequence_5f7ccaa3,
    'Configuration', p_Configuration_5f7ccaa3,
    'Status', p_Status_5f7ccaa3,
    'IsCustom', p_IsCustom_5f7ccaa3,
    'MetadataSource', p_MetadataSource_5f7ccaa3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5f7ccaa3, p_IntegrationObjectID := p_IntegrationObjectID_5f7ccaa3, p_Name := p_Name_5f7ccaa3, p_DisplayName := p_DisplayName_5f7ccaa3, p_Description := p_Description_5f7ccaa3, p_Category := p_Category_5f7ccaa3, p_Category_Clear := TRUE, p_Type := p_Type_5f7ccaa3, p_Length := p_Length_5f7ccaa3, p_Precision := p_Precision_5f7ccaa3, p_Precision_Clear := TRUE, p_Scale := p_Scale_5f7ccaa3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5f7ccaa3, p_DefaultValue := p_DefaultValue_5f7ccaa3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5f7ccaa3, p_IsUniqueKey := p_IsUniqueKey_5f7ccaa3, p_IsReadOnly := p_IsReadOnly_5f7ccaa3, p_IsRequired := p_IsRequired_5f7ccaa3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5f7ccaa3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5f7ccaa3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5f7ccaa3, p_Configuration := p_Configuration_5f7ccaa3, p_Configuration_Clear := TRUE, p_Status := p_Status_5f7ccaa3, p_IsCustom := p_IsCustom_5f7ccaa3, p_MetadataSource := p_MetadataSource_5f7ccaa3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_198f237c UUID;
  p_IntegrationObjectID_198f237c UUID;
  p_Name_198f237c VARCHAR(255);
  p_DisplayName_198f237c VARCHAR(255);
  p_Description_198f237c TEXT;
  p_Category_198f237c VARCHAR(100);
  p_Type_198f237c VARCHAR(100);
  p_Length_198f237c INTEGER;
  p_Precision_198f237c INTEGER;
  p_Scale_198f237c INTEGER;
  p_AllowsNull_198f237c BOOLEAN;
  p_DefaultValue_198f237c VARCHAR(255);
  p_IsPrimaryKey_198f237c BOOLEAN;
  p_IsUniqueKey_198f237c BOOLEAN;
  p_IsReadOnly_198f237c BOOLEAN;
  p_IsRequired_198f237c BOOLEAN;
  p_RelatedIntegrationObjectID_198f237c UUID;
  p_RelatedIntegrationObjectFieldName_198f237c VARCHAR(255);
  p_Sequence_198f237c INTEGER;
  p_Configuration_198f237c TEXT;
  p_Status_198f237c VARCHAR(25);
  p_IsCustom_198f237c BOOLEAN;
  p_MetadataSource_198f237c VARCHAR(20);
BEGIN
  p_ID_198f237c := '99247865-77C9-4EED-BD02-9F98A3DC27A4';
  p_IntegrationObjectID_198f237c := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_198f237c := 'actualsBy';
  p_DisplayName_198f237c := 'Actuals By';
  p_Description_198f237c := 'Granularity used for actuals values.';
  p_Type_198f237c := 'TEXT';
  p_Length_198f237c := 64;
  p_AllowsNull_198f237c := TRUE;
  p_IsPrimaryKey_198f237c := FALSE;
  p_IsUniqueKey_198f237c := FALSE;
  p_IsReadOnly_198f237c := TRUE;
  p_IsRequired_198f237c := FALSE;
  p_Sequence_198f237c := 22;
  p_Status_198f237c := 'Active';
  p_IsCustom_198f237c := FALSE;
  p_MetadataSource_198f237c := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_198f237c,
    'IntegrationObjectID', p_IntegrationObjectID_198f237c,
    'Name', p_Name_198f237c,
    'DisplayName', p_DisplayName_198f237c,
    'Description', p_Description_198f237c,
    'Category', p_Category_198f237c,
    'Type', p_Type_198f237c,
    'Length', p_Length_198f237c,
    'Precision', p_Precision_198f237c,
    'Scale', p_Scale_198f237c,
    'AllowsNull', p_AllowsNull_198f237c,
    'DefaultValue', p_DefaultValue_198f237c,
    'IsPrimaryKey', p_IsPrimaryKey_198f237c,
    'IsUniqueKey', p_IsUniqueKey_198f237c,
    'IsReadOnly', p_IsReadOnly_198f237c,
    'IsRequired', p_IsRequired_198f237c,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_198f237c,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_198f237c,
    'Sequence', p_Sequence_198f237c,
    'Configuration', p_Configuration_198f237c,
    'Status', p_Status_198f237c,
    'IsCustom', p_IsCustom_198f237c,
    'MetadataSource', p_MetadataSource_198f237c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_198f237c, p_IntegrationObjectID := p_IntegrationObjectID_198f237c, p_Name := p_Name_198f237c, p_DisplayName := p_DisplayName_198f237c, p_Description := p_Description_198f237c, p_Category := p_Category_198f237c, p_Category_Clear := TRUE, p_Type := p_Type_198f237c, p_Length := p_Length_198f237c, p_Precision := p_Precision_198f237c, p_Precision_Clear := TRUE, p_Scale := p_Scale_198f237c, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_198f237c, p_DefaultValue := p_DefaultValue_198f237c, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_198f237c, p_IsUniqueKey := p_IsUniqueKey_198f237c, p_IsReadOnly := p_IsReadOnly_198f237c, p_IsRequired := p_IsRequired_198f237c, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_198f237c, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_198f237c, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_198f237c, p_Configuration := p_Configuration_198f237c, p_Configuration_Clear := TRUE, p_Status := p_Status_198f237c, p_IsCustom := p_IsCustom_198f237c, p_MetadataSource := p_MetadataSource_198f237c);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_35a0e7c2 UUID;
  p_IntegrationObjectID_35a0e7c2 UUID;
  p_Name_35a0e7c2 VARCHAR(255);
  p_DisplayName_35a0e7c2 VARCHAR(255);
  p_Description_35a0e7c2 TEXT;
  p_Category_35a0e7c2 VARCHAR(100);
  p_Type_35a0e7c2 VARCHAR(100);
  p_Length_35a0e7c2 INTEGER;
  p_Precision_35a0e7c2 INTEGER;
  p_Scale_35a0e7c2 INTEGER;
  p_AllowsNull_35a0e7c2 BOOLEAN;
  p_DefaultValue_35a0e7c2 VARCHAR(255);
  p_IsPrimaryKey_35a0e7c2 BOOLEAN;
  p_IsUniqueKey_35a0e7c2 BOOLEAN;
  p_IsReadOnly_35a0e7c2 BOOLEAN;
  p_IsRequired_35a0e7c2 BOOLEAN;
  p_RelatedIntegrationObjectID_35a0e7c2 UUID;
  p_RelatedIntegrationObjectFieldName_35a0e7c2 VARCHAR(255);
  p_Sequence_35a0e7c2 INTEGER;
  p_Configuration_35a0e7c2 TEXT;
  p_Status_35a0e7c2 VARCHAR(25);
  p_IsCustom_35a0e7c2 BOOLEAN;
  p_MetadataSource_35a0e7c2 VARCHAR(20);
BEGIN
  p_ID_35a0e7c2 := 'D9A933CA-E524-46BC-AB09-D6BF063654D3';
  p_IntegrationObjectID_35a0e7c2 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_35a0e7c2 := 'timeRollup';
  p_DisplayName_35a0e7c2 := 'Time Rollup';
  p_Description_35a0e7c2 := 'Time aggregation rule (for example, SUM or END).';
  p_Type_35a0e7c2 := 'TEXT';
  p_Length_35a0e7c2 := 64;
  p_AllowsNull_35a0e7c2 := TRUE;
  p_IsPrimaryKey_35a0e7c2 := FALSE;
  p_IsUniqueKey_35a0e7c2 := FALSE;
  p_IsReadOnly_35a0e7c2 := TRUE;
  p_IsRequired_35a0e7c2 := FALSE;
  p_Sequence_35a0e7c2 := 23;
  p_Status_35a0e7c2 := 'Active';
  p_IsCustom_35a0e7c2 := FALSE;
  p_MetadataSource_35a0e7c2 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_35a0e7c2,
    'IntegrationObjectID', p_IntegrationObjectID_35a0e7c2,
    'Name', p_Name_35a0e7c2,
    'DisplayName', p_DisplayName_35a0e7c2,
    'Description', p_Description_35a0e7c2,
    'Category', p_Category_35a0e7c2,
    'Type', p_Type_35a0e7c2,
    'Length', p_Length_35a0e7c2,
    'Precision', p_Precision_35a0e7c2,
    'Scale', p_Scale_35a0e7c2,
    'AllowsNull', p_AllowsNull_35a0e7c2,
    'DefaultValue', p_DefaultValue_35a0e7c2,
    'IsPrimaryKey', p_IsPrimaryKey_35a0e7c2,
    'IsUniqueKey', p_IsUniqueKey_35a0e7c2,
    'IsReadOnly', p_IsReadOnly_35a0e7c2,
    'IsRequired', p_IsRequired_35a0e7c2,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_35a0e7c2,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_35a0e7c2,
    'Sequence', p_Sequence_35a0e7c2,
    'Configuration', p_Configuration_35a0e7c2,
    'Status', p_Status_35a0e7c2,
    'IsCustom', p_IsCustom_35a0e7c2,
    'MetadataSource', p_MetadataSource_35a0e7c2
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_35a0e7c2, p_IntegrationObjectID := p_IntegrationObjectID_35a0e7c2, p_Name := p_Name_35a0e7c2, p_DisplayName := p_DisplayName_35a0e7c2, p_Description := p_Description_35a0e7c2, p_Category := p_Category_35a0e7c2, p_Category_Clear := TRUE, p_Type := p_Type_35a0e7c2, p_Length := p_Length_35a0e7c2, p_Precision := p_Precision_35a0e7c2, p_Precision_Clear := TRUE, p_Scale := p_Scale_35a0e7c2, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_35a0e7c2, p_DefaultValue := p_DefaultValue_35a0e7c2, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_35a0e7c2, p_IsUniqueKey := p_IsUniqueKey_35a0e7c2, p_IsReadOnly := p_IsReadOnly_35a0e7c2, p_IsRequired := p_IsRequired_35a0e7c2, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_35a0e7c2, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_35a0e7c2, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_35a0e7c2, p_Configuration := p_Configuration_35a0e7c2, p_Configuration_Clear := TRUE, p_Status := p_Status_35a0e7c2, p_IsCustom := p_IsCustom_35a0e7c2, p_MetadataSource := p_MetadataSource_35a0e7c2);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_3bc531e0 UUID;
  p_IntegrationObjectID_3bc531e0 UUID;
  p_Name_3bc531e0 VARCHAR(255);
  p_DisplayName_3bc531e0 VARCHAR(255);
  p_Description_3bc531e0 TEXT;
  p_Category_3bc531e0 VARCHAR(100);
  p_Type_3bc531e0 VARCHAR(100);
  p_Length_3bc531e0 INTEGER;
  p_Precision_3bc531e0 INTEGER;
  p_Scale_3bc531e0 INTEGER;
  p_AllowsNull_3bc531e0 BOOLEAN;
  p_DefaultValue_3bc531e0 VARCHAR(255);
  p_IsPrimaryKey_3bc531e0 BOOLEAN;
  p_IsUniqueKey_3bc531e0 BOOLEAN;
  p_IsReadOnly_3bc531e0 BOOLEAN;
  p_IsRequired_3bc531e0 BOOLEAN;
  p_RelatedIntegrationObjectID_3bc531e0 UUID;
  p_RelatedIntegrationObjectFieldName_3bc531e0 VARCHAR(255);
  p_Sequence_3bc531e0 INTEGER;
  p_Configuration_3bc531e0 TEXT;
  p_Status_3bc531e0 VARCHAR(25);
  p_IsCustom_3bc531e0 BOOLEAN;
  p_MetadataSource_3bc531e0 VARCHAR(20);
BEGIN
  p_ID_3bc531e0 := '58E10548-F90E-4127-8A5E-A20E6C2EEE38';
  p_IntegrationObjectID_3bc531e0 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_3bc531e0 := 'timeWeightAcctId';
  p_DisplayName_3bc531e0 := 'Time Weight Account ID';
  p_Description_3bc531e0 := 'Weighting account ID for weighted time rollups.';
  p_Type_3bc531e0 := 'TEXT';
  p_Length_3bc531e0 := 64;
  p_AllowsNull_3bc531e0 := TRUE;
  p_IsPrimaryKey_3bc531e0 := FALSE;
  p_IsUniqueKey_3bc531e0 := FALSE;
  p_IsReadOnly_3bc531e0 := TRUE;
  p_IsRequired_3bc531e0 := FALSE;
  p_Sequence_3bc531e0 := 24;
  p_Status_3bc531e0 := 'Active';
  p_IsCustom_3bc531e0 := FALSE;
  p_MetadataSource_3bc531e0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_3bc531e0,
    'IntegrationObjectID', p_IntegrationObjectID_3bc531e0,
    'Name', p_Name_3bc531e0,
    'DisplayName', p_DisplayName_3bc531e0,
    'Description', p_Description_3bc531e0,
    'Category', p_Category_3bc531e0,
    'Type', p_Type_3bc531e0,
    'Length', p_Length_3bc531e0,
    'Precision', p_Precision_3bc531e0,
    'Scale', p_Scale_3bc531e0,
    'AllowsNull', p_AllowsNull_3bc531e0,
    'DefaultValue', p_DefaultValue_3bc531e0,
    'IsPrimaryKey', p_IsPrimaryKey_3bc531e0,
    'IsUniqueKey', p_IsUniqueKey_3bc531e0,
    'IsReadOnly', p_IsReadOnly_3bc531e0,
    'IsRequired', p_IsRequired_3bc531e0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_3bc531e0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_3bc531e0,
    'Sequence', p_Sequence_3bc531e0,
    'Configuration', p_Configuration_3bc531e0,
    'Status', p_Status_3bc531e0,
    'IsCustom', p_IsCustom_3bc531e0,
    'MetadataSource', p_MetadataSource_3bc531e0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_3bc531e0, p_IntegrationObjectID := p_IntegrationObjectID_3bc531e0, p_Name := p_Name_3bc531e0, p_DisplayName := p_DisplayName_3bc531e0, p_Description := p_Description_3bc531e0, p_Category := p_Category_3bc531e0, p_Category_Clear := TRUE, p_Type := p_Type_3bc531e0, p_Length := p_Length_3bc531e0, p_Precision := p_Precision_3bc531e0, p_Precision_Clear := TRUE, p_Scale := p_Scale_3bc531e0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_3bc531e0, p_DefaultValue := p_DefaultValue_3bc531e0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_3bc531e0, p_IsUniqueKey := p_IsUniqueKey_3bc531e0, p_IsReadOnly := p_IsReadOnly_3bc531e0, p_IsRequired := p_IsRequired_3bc531e0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_3bc531e0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_3bc531e0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_3bc531e0, p_Configuration := p_Configuration_3bc531e0, p_Configuration_Clear := TRUE, p_Status := p_Status_3bc531e0, p_IsCustom := p_IsCustom_3bc531e0, p_MetadataSource := p_MetadataSource_3bc531e0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_04a3a014 UUID;
  p_IntegrationObjectID_04a3a014 UUID;
  p_Name_04a3a014 VARCHAR(255);
  p_DisplayName_04a3a014 VARCHAR(255);
  p_Description_04a3a014 TEXT;
  p_Category_04a3a014 VARCHAR(100);
  p_Type_04a3a014 VARCHAR(100);
  p_Length_04a3a014 INTEGER;
  p_Precision_04a3a014 INTEGER;
  p_Scale_04a3a014 INTEGER;
  p_AllowsNull_04a3a014 BOOLEAN;
  p_DefaultValue_04a3a014 VARCHAR(255);
  p_IsPrimaryKey_04a3a014 BOOLEAN;
  p_IsUniqueKey_04a3a014 BOOLEAN;
  p_IsReadOnly_04a3a014 BOOLEAN;
  p_IsRequired_04a3a014 BOOLEAN;
  p_RelatedIntegrationObjectID_04a3a014 UUID;
  p_RelatedIntegrationObjectFieldName_04a3a014 VARCHAR(255);
  p_Sequence_04a3a014 INTEGER;
  p_Configuration_04a3a014 TEXT;
  p_Status_04a3a014 VARCHAR(25);
  p_IsCustom_04a3a014 BOOLEAN;
  p_MetadataSource_04a3a014 VARCHAR(20);
BEGIN
  p_ID_04a3a014 := '1D3D9D8E-51C4-4A38-BB55-9B75E42D9575';
  p_IntegrationObjectID_04a3a014 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_04a3a014 := 'levelDimRollup';
  p_DisplayName_04a3a014 := 'Level/Dim Rollup';
  p_Description_04a3a014 := 'Level and dimension aggregation rule.';
  p_Type_04a3a014 := 'TEXT';
  p_Length_04a3a014 := 64;
  p_AllowsNull_04a3a014 := TRUE;
  p_IsPrimaryKey_04a3a014 := FALSE;
  p_IsUniqueKey_04a3a014 := FALSE;
  p_IsReadOnly_04a3a014 := TRUE;
  p_IsRequired_04a3a014 := FALSE;
  p_Sequence_04a3a014 := 25;
  p_Status_04a3a014 := 'Active';
  p_IsCustom_04a3a014 := FALSE;
  p_MetadataSource_04a3a014 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_04a3a014,
    'IntegrationObjectID', p_IntegrationObjectID_04a3a014,
    'Name', p_Name_04a3a014,
    'DisplayName', p_DisplayName_04a3a014,
    'Description', p_Description_04a3a014,
    'Category', p_Category_04a3a014,
    'Type', p_Type_04a3a014,
    'Length', p_Length_04a3a014,
    'Precision', p_Precision_04a3a014,
    'Scale', p_Scale_04a3a014,
    'AllowsNull', p_AllowsNull_04a3a014,
    'DefaultValue', p_DefaultValue_04a3a014,
    'IsPrimaryKey', p_IsPrimaryKey_04a3a014,
    'IsUniqueKey', p_IsUniqueKey_04a3a014,
    'IsReadOnly', p_IsReadOnly_04a3a014,
    'IsRequired', p_IsRequired_04a3a014,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_04a3a014,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_04a3a014,
    'Sequence', p_Sequence_04a3a014,
    'Configuration', p_Configuration_04a3a014,
    'Status', p_Status_04a3a014,
    'IsCustom', p_IsCustom_04a3a014,
    'MetadataSource', p_MetadataSource_04a3a014
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_04a3a014, p_IntegrationObjectID := p_IntegrationObjectID_04a3a014, p_Name := p_Name_04a3a014, p_DisplayName := p_DisplayName_04a3a014, p_Description := p_Description_04a3a014, p_Category := p_Category_04a3a014, p_Category_Clear := TRUE, p_Type := p_Type_04a3a014, p_Length := p_Length_04a3a014, p_Precision := p_Precision_04a3a014, p_Precision_Clear := TRUE, p_Scale := p_Scale_04a3a014, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_04a3a014, p_DefaultValue := p_DefaultValue_04a3a014, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_04a3a014, p_IsUniqueKey := p_IsUniqueKey_04a3a014, p_IsReadOnly := p_IsReadOnly_04a3a014, p_IsRequired := p_IsRequired_04a3a014, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_04a3a014, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_04a3a014, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_04a3a014, p_Configuration := p_Configuration_04a3a014, p_Configuration_Clear := TRUE, p_Status := p_Status_04a3a014, p_IsCustom := p_IsCustom_04a3a014, p_MetadataSource := p_MetadataSource_04a3a014);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_179625c8 UUID;
  p_IntegrationObjectID_179625c8 UUID;
  p_Name_179625c8 VARCHAR(255);
  p_DisplayName_179625c8 VARCHAR(255);
  p_Description_179625c8 TEXT;
  p_Category_179625c8 VARCHAR(100);
  p_Type_179625c8 VARCHAR(100);
  p_Length_179625c8 INTEGER;
  p_Precision_179625c8 INTEGER;
  p_Scale_179625c8 INTEGER;
  p_AllowsNull_179625c8 BOOLEAN;
  p_DefaultValue_179625c8 VARCHAR(255);
  p_IsPrimaryKey_179625c8 BOOLEAN;
  p_IsUniqueKey_179625c8 BOOLEAN;
  p_IsReadOnly_179625c8 BOOLEAN;
  p_IsRequired_179625c8 BOOLEAN;
  p_RelatedIntegrationObjectID_179625c8 UUID;
  p_RelatedIntegrationObjectFieldName_179625c8 VARCHAR(255);
  p_Sequence_179625c8 INTEGER;
  p_Configuration_179625c8 TEXT;
  p_Status_179625c8 VARCHAR(25);
  p_IsCustom_179625c8 BOOLEAN;
  p_MetadataSource_179625c8 VARCHAR(20);
BEGIN
  p_ID_179625c8 := '29470A22-CD28-4ECD-AFAE-1A9D053E4089';
  p_IntegrationObjectID_179625c8 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_179625c8 := 'levelDimWeightAcctId';
  p_DisplayName_179625c8 := 'Level/Dim Weight Account ID';
  p_Description_179625c8 := 'Weighting account ID for level/dimension rollups.';
  p_Type_179625c8 := 'TEXT';
  p_Length_179625c8 := 64;
  p_AllowsNull_179625c8 := TRUE;
  p_IsPrimaryKey_179625c8 := FALSE;
  p_IsUniqueKey_179625c8 := FALSE;
  p_IsReadOnly_179625c8 := TRUE;
  p_IsRequired_179625c8 := FALSE;
  p_Sequence_179625c8 := 26;
  p_Status_179625c8 := 'Active';
  p_IsCustom_179625c8 := FALSE;
  p_MetadataSource_179625c8 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_179625c8,
    'IntegrationObjectID', p_IntegrationObjectID_179625c8,
    'Name', p_Name_179625c8,
    'DisplayName', p_DisplayName_179625c8,
    'Description', p_Description_179625c8,
    'Category', p_Category_179625c8,
    'Type', p_Type_179625c8,
    'Length', p_Length_179625c8,
    'Precision', p_Precision_179625c8,
    'Scale', p_Scale_179625c8,
    'AllowsNull', p_AllowsNull_179625c8,
    'DefaultValue', p_DefaultValue_179625c8,
    'IsPrimaryKey', p_IsPrimaryKey_179625c8,
    'IsUniqueKey', p_IsUniqueKey_179625c8,
    'IsReadOnly', p_IsReadOnly_179625c8,
    'IsRequired', p_IsRequired_179625c8,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_179625c8,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_179625c8,
    'Sequence', p_Sequence_179625c8,
    'Configuration', p_Configuration_179625c8,
    'Status', p_Status_179625c8,
    'IsCustom', p_IsCustom_179625c8,
    'MetadataSource', p_MetadataSource_179625c8
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_179625c8, p_IntegrationObjectID := p_IntegrationObjectID_179625c8, p_Name := p_Name_179625c8, p_DisplayName := p_DisplayName_179625c8, p_Description := p_Description_179625c8, p_Category := p_Category_179625c8, p_Category_Clear := TRUE, p_Type := p_Type_179625c8, p_Length := p_Length_179625c8, p_Precision := p_Precision_179625c8, p_Precision_Clear := TRUE, p_Scale := p_Scale_179625c8, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_179625c8, p_DefaultValue := p_DefaultValue_179625c8, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_179625c8, p_IsUniqueKey := p_IsUniqueKey_179625c8, p_IsReadOnly := p_IsReadOnly_179625c8, p_IsRequired := p_IsRequired_179625c8, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_179625c8, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_179625c8, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_179625c8, p_Configuration := p_Configuration_179625c8, p_Configuration_Clear := TRUE, p_Status := p_Status_179625c8, p_IsCustom := p_IsCustom_179625c8, p_MetadataSource := p_MetadataSource_179625c8);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_edc570c0 UUID;
  p_IntegrationObjectID_edc570c0 UUID;
  p_Name_edc570c0 VARCHAR(255);
  p_DisplayName_edc570c0 VARCHAR(255);
  p_Description_edc570c0 TEXT;
  p_Category_edc570c0 VARCHAR(100);
  p_Type_edc570c0 VARCHAR(100);
  p_Length_edc570c0 INTEGER;
  p_Precision_edc570c0 INTEGER;
  p_Scale_edc570c0 INTEGER;
  p_AllowsNull_edc570c0 BOOLEAN;
  p_DefaultValue_edc570c0 VARCHAR(255);
  p_IsPrimaryKey_edc570c0 BOOLEAN;
  p_IsUniqueKey_edc570c0 BOOLEAN;
  p_IsReadOnly_edc570c0 BOOLEAN;
  p_IsRequired_edc570c0 BOOLEAN;
  p_RelatedIntegrationObjectID_edc570c0 UUID;
  p_RelatedIntegrationObjectFieldName_edc570c0 VARCHAR(255);
  p_Sequence_edc570c0 INTEGER;
  p_Configuration_edc570c0 TEXT;
  p_Status_edc570c0 VARCHAR(25);
  p_IsCustom_edc570c0 BOOLEAN;
  p_MetadataSource_edc570c0 VARCHAR(20);
BEGIN
  p_ID_edc570c0 := 'B0470CDD-BA34-4990-B559-37EAA19F7CC0';
  p_IntegrationObjectID_edc570c0 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_edc570c0 := 'rollupText';
  p_DisplayName_edc570c0 := 'Rollup Text';
  p_Description_edc570c0 := 'Custom rollup formula or label text.';
  p_Type_edc570c0 := 'TEXT';
  p_Length_edc570c0 := 1024;
  p_AllowsNull_edc570c0 := TRUE;
  p_IsPrimaryKey_edc570c0 := FALSE;
  p_IsUniqueKey_edc570c0 := FALSE;
  p_IsReadOnly_edc570c0 := TRUE;
  p_IsRequired_edc570c0 := FALSE;
  p_Sequence_edc570c0 := 27;
  p_Status_edc570c0 := 'Active';
  p_IsCustom_edc570c0 := FALSE;
  p_MetadataSource_edc570c0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_edc570c0,
    'IntegrationObjectID', p_IntegrationObjectID_edc570c0,
    'Name', p_Name_edc570c0,
    'DisplayName', p_DisplayName_edc570c0,
    'Description', p_Description_edc570c0,
    'Category', p_Category_edc570c0,
    'Type', p_Type_edc570c0,
    'Length', p_Length_edc570c0,
    'Precision', p_Precision_edc570c0,
    'Scale', p_Scale_edc570c0,
    'AllowsNull', p_AllowsNull_edc570c0,
    'DefaultValue', p_DefaultValue_edc570c0,
    'IsPrimaryKey', p_IsPrimaryKey_edc570c0,
    'IsUniqueKey', p_IsUniqueKey_edc570c0,
    'IsReadOnly', p_IsReadOnly_edc570c0,
    'IsRequired', p_IsRequired_edc570c0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_edc570c0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_edc570c0,
    'Sequence', p_Sequence_edc570c0,
    'Configuration', p_Configuration_edc570c0,
    'Status', p_Status_edc570c0,
    'IsCustom', p_IsCustom_edc570c0,
    'MetadataSource', p_MetadataSource_edc570c0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_edc570c0, p_IntegrationObjectID := p_IntegrationObjectID_edc570c0, p_Name := p_Name_edc570c0, p_DisplayName := p_DisplayName_edc570c0, p_Description := p_Description_edc570c0, p_Category := p_Category_edc570c0, p_Category_Clear := TRUE, p_Type := p_Type_edc570c0, p_Length := p_Length_edc570c0, p_Precision := p_Precision_edc570c0, p_Precision_Clear := TRUE, p_Scale := p_Scale_edc570c0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_edc570c0, p_DefaultValue := p_DefaultValue_edc570c0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_edc570c0, p_IsUniqueKey := p_IsUniqueKey_edc570c0, p_IsReadOnly := p_IsReadOnly_edc570c0, p_IsRequired := p_IsRequired_edc570c0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_edc570c0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_edc570c0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_edc570c0, p_Configuration := p_Configuration_edc570c0, p_Configuration_Clear := TRUE, p_Status := p_Status_edc570c0, p_IsCustom := p_IsCustom_edc570c0, p_MetadataSource := p_MetadataSource_edc570c0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_2c4bce85 UUID;
  p_IntegrationObjectID_2c4bce85 UUID;
  p_Name_2c4bce85 VARCHAR(255);
  p_DisplayName_2c4bce85 VARCHAR(255);
  p_Description_2c4bce85 TEXT;
  p_Category_2c4bce85 VARCHAR(100);
  p_Type_2c4bce85 VARCHAR(100);
  p_Length_2c4bce85 INTEGER;
  p_Precision_2c4bce85 INTEGER;
  p_Scale_2c4bce85 INTEGER;
  p_AllowsNull_2c4bce85 BOOLEAN;
  p_DefaultValue_2c4bce85 VARCHAR(255);
  p_IsPrimaryKey_2c4bce85 BOOLEAN;
  p_IsUniqueKey_2c4bce85 BOOLEAN;
  p_IsReadOnly_2c4bce85 BOOLEAN;
  p_IsRequired_2c4bce85 BOOLEAN;
  p_RelatedIntegrationObjectID_2c4bce85 UUID;
  p_RelatedIntegrationObjectFieldName_2c4bce85 VARCHAR(255);
  p_Sequence_2c4bce85 INTEGER;
  p_Configuration_2c4bce85 TEXT;
  p_Status_2c4bce85 VARCHAR(25);
  p_IsCustom_2c4bce85 BOOLEAN;
  p_MetadataSource_2c4bce85 VARCHAR(20);
BEGIN
  p_ID_2c4bce85 := '002649E3-F6DA-4CF0-B208-6C3409F8ED41';
  p_IntegrationObjectID_2c4bce85 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_2c4bce85 := 'startExpanded';
  p_DisplayName_2c4bce85 := 'Start Expanded';
  p_Description_2c4bce85 := 'Whether child accounts start expanded in sheets.';
  p_Type_2c4bce85 := 'boolean';
  p_AllowsNull_2c4bce85 := TRUE;
  p_IsPrimaryKey_2c4bce85 := FALSE;
  p_IsUniqueKey_2c4bce85 := FALSE;
  p_IsReadOnly_2c4bce85 := TRUE;
  p_IsRequired_2c4bce85 := FALSE;
  p_Sequence_2c4bce85 := 28;
  p_Status_2c4bce85 := 'Active';
  p_IsCustom_2c4bce85 := FALSE;
  p_MetadataSource_2c4bce85 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_2c4bce85,
    'IntegrationObjectID', p_IntegrationObjectID_2c4bce85,
    'Name', p_Name_2c4bce85,
    'DisplayName', p_DisplayName_2c4bce85,
    'Description', p_Description_2c4bce85,
    'Category', p_Category_2c4bce85,
    'Type', p_Type_2c4bce85,
    'Length', p_Length_2c4bce85,
    'Precision', p_Precision_2c4bce85,
    'Scale', p_Scale_2c4bce85,
    'AllowsNull', p_AllowsNull_2c4bce85,
    'DefaultValue', p_DefaultValue_2c4bce85,
    'IsPrimaryKey', p_IsPrimaryKey_2c4bce85,
    'IsUniqueKey', p_IsUniqueKey_2c4bce85,
    'IsReadOnly', p_IsReadOnly_2c4bce85,
    'IsRequired', p_IsRequired_2c4bce85,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_2c4bce85,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_2c4bce85,
    'Sequence', p_Sequence_2c4bce85,
    'Configuration', p_Configuration_2c4bce85,
    'Status', p_Status_2c4bce85,
    'IsCustom', p_IsCustom_2c4bce85,
    'MetadataSource', p_MetadataSource_2c4bce85
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_2c4bce85, p_IntegrationObjectID := p_IntegrationObjectID_2c4bce85, p_Name := p_Name_2c4bce85, p_DisplayName := p_DisplayName_2c4bce85, p_Description := p_Description_2c4bce85, p_Category := p_Category_2c4bce85, p_Category_Clear := TRUE, p_Type := p_Type_2c4bce85, p_Length := p_Length_2c4bce85, p_Length_Clear := TRUE, p_Precision := p_Precision_2c4bce85, p_Precision_Clear := TRUE, p_Scale := p_Scale_2c4bce85, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_2c4bce85, p_DefaultValue := p_DefaultValue_2c4bce85, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_2c4bce85, p_IsUniqueKey := p_IsUniqueKey_2c4bce85, p_IsReadOnly := p_IsReadOnly_2c4bce85, p_IsRequired := p_IsRequired_2c4bce85, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_2c4bce85, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_2c4bce85, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_2c4bce85, p_Configuration := p_Configuration_2c4bce85, p_Configuration_Clear := TRUE, p_Status := p_Status_2c4bce85, p_IsCustom := p_IsCustom_2c4bce85, p_MetadataSource := p_MetadataSource_2c4bce85);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e52a20d9 UUID;
  p_IntegrationObjectID_e52a20d9 UUID;
  p_Name_e52a20d9 VARCHAR(255);
  p_DisplayName_e52a20d9 VARCHAR(255);
  p_Description_e52a20d9 TEXT;
  p_Category_e52a20d9 VARCHAR(100);
  p_Type_e52a20d9 VARCHAR(100);
  p_Length_e52a20d9 INTEGER;
  p_Precision_e52a20d9 INTEGER;
  p_Scale_e52a20d9 INTEGER;
  p_AllowsNull_e52a20d9 BOOLEAN;
  p_DefaultValue_e52a20d9 VARCHAR(255);
  p_IsPrimaryKey_e52a20d9 BOOLEAN;
  p_IsUniqueKey_e52a20d9 BOOLEAN;
  p_IsReadOnly_e52a20d9 BOOLEAN;
  p_IsRequired_e52a20d9 BOOLEAN;
  p_RelatedIntegrationObjectID_e52a20d9 UUID;
  p_RelatedIntegrationObjectFieldName_e52a20d9 VARCHAR(255);
  p_Sequence_e52a20d9 INTEGER;
  p_Configuration_e52a20d9 TEXT;
  p_Status_e52a20d9 VARCHAR(25);
  p_IsCustom_e52a20d9 BOOLEAN;
  p_MetadataSource_e52a20d9 VARCHAR(20);
BEGIN
  p_ID_e52a20d9 := 'CA21F95F-A314-4CA5-8330-544AF911F61C';
  p_IntegrationObjectID_e52a20d9 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_e52a20d9 := 'hasSalaryDetail';
  p_DisplayName_e52a20d9 := 'Has Salary Detail';
  p_Description_e52a20d9 := 'Whether personnel salary detail applies.';
  p_Type_e52a20d9 := 'boolean';
  p_AllowsNull_e52a20d9 := TRUE;
  p_IsPrimaryKey_e52a20d9 := FALSE;
  p_IsUniqueKey_e52a20d9 := FALSE;
  p_IsReadOnly_e52a20d9 := TRUE;
  p_IsRequired_e52a20d9 := FALSE;
  p_Sequence_e52a20d9 := 29;
  p_Status_e52a20d9 := 'Active';
  p_IsCustom_e52a20d9 := FALSE;
  p_MetadataSource_e52a20d9 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e52a20d9,
    'IntegrationObjectID', p_IntegrationObjectID_e52a20d9,
    'Name', p_Name_e52a20d9,
    'DisplayName', p_DisplayName_e52a20d9,
    'Description', p_Description_e52a20d9,
    'Category', p_Category_e52a20d9,
    'Type', p_Type_e52a20d9,
    'Length', p_Length_e52a20d9,
    'Precision', p_Precision_e52a20d9,
    'Scale', p_Scale_e52a20d9,
    'AllowsNull', p_AllowsNull_e52a20d9,
    'DefaultValue', p_DefaultValue_e52a20d9,
    'IsPrimaryKey', p_IsPrimaryKey_e52a20d9,
    'IsUniqueKey', p_IsUniqueKey_e52a20d9,
    'IsReadOnly', p_IsReadOnly_e52a20d9,
    'IsRequired', p_IsRequired_e52a20d9,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e52a20d9,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e52a20d9,
    'Sequence', p_Sequence_e52a20d9,
    'Configuration', p_Configuration_e52a20d9,
    'Status', p_Status_e52a20d9,
    'IsCustom', p_IsCustom_e52a20d9,
    'MetadataSource', p_MetadataSource_e52a20d9
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e52a20d9, p_IntegrationObjectID := p_IntegrationObjectID_e52a20d9, p_Name := p_Name_e52a20d9, p_DisplayName := p_DisplayName_e52a20d9, p_Description := p_Description_e52a20d9, p_Category := p_Category_e52a20d9, p_Category_Clear := TRUE, p_Type := p_Type_e52a20d9, p_Length := p_Length_e52a20d9, p_Length_Clear := TRUE, p_Precision := p_Precision_e52a20d9, p_Precision_Clear := TRUE, p_Scale := p_Scale_e52a20d9, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e52a20d9, p_DefaultValue := p_DefaultValue_e52a20d9, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e52a20d9, p_IsUniqueKey := p_IsUniqueKey_e52a20d9, p_IsReadOnly := p_IsReadOnly_e52a20d9, p_IsRequired := p_IsRequired_e52a20d9, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e52a20d9, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e52a20d9, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e52a20d9, p_Configuration := p_Configuration_e52a20d9, p_Configuration_Clear := TRUE, p_Status := p_Status_e52a20d9, p_IsCustom := p_IsCustom_e52a20d9, p_MetadataSource := p_MetadataSource_e52a20d9);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_2b0a47e2 UUID;
  p_IntegrationObjectID_2b0a47e2 UUID;
  p_Name_2b0a47e2 VARCHAR(255);
  p_DisplayName_2b0a47e2 VARCHAR(255);
  p_Description_2b0a47e2 TEXT;
  p_Category_2b0a47e2 VARCHAR(100);
  p_Type_2b0a47e2 VARCHAR(100);
  p_Length_2b0a47e2 INTEGER;
  p_Precision_2b0a47e2 INTEGER;
  p_Scale_2b0a47e2 INTEGER;
  p_AllowsNull_2b0a47e2 BOOLEAN;
  p_DefaultValue_2b0a47e2 VARCHAR(255);
  p_IsPrimaryKey_2b0a47e2 BOOLEAN;
  p_IsUniqueKey_2b0a47e2 BOOLEAN;
  p_IsReadOnly_2b0a47e2 BOOLEAN;
  p_IsRequired_2b0a47e2 BOOLEAN;
  p_RelatedIntegrationObjectID_2b0a47e2 UUID;
  p_RelatedIntegrationObjectFieldName_2b0a47e2 VARCHAR(255);
  p_Sequence_2b0a47e2 INTEGER;
  p_Configuration_2b0a47e2 TEXT;
  p_Status_2b0a47e2 VARCHAR(25);
  p_IsCustom_2b0a47e2 BOOLEAN;
  p_MetadataSource_2b0a47e2 VARCHAR(20);
BEGIN
  p_ID_2b0a47e2 := 'BCB7DAB2-A3FE-4C18-B00D-08B0F0390C50';
  p_IntegrationObjectID_2b0a47e2 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_2b0a47e2 := 'dataPrivacy';
  p_DisplayName_2b0a47e2 := 'Data Privacy';
  p_Description_2b0a47e2 := 'Data privacy classification.';
  p_Type_2b0a47e2 := 'TEXT';
  p_Length_2b0a47e2 := 64;
  p_AllowsNull_2b0a47e2 := TRUE;
  p_IsPrimaryKey_2b0a47e2 := FALSE;
  p_IsUniqueKey_2b0a47e2 := FALSE;
  p_IsReadOnly_2b0a47e2 := TRUE;
  p_IsRequired_2b0a47e2 := FALSE;
  p_Sequence_2b0a47e2 := 30;
  p_Status_2b0a47e2 := 'Active';
  p_IsCustom_2b0a47e2 := FALSE;
  p_MetadataSource_2b0a47e2 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_2b0a47e2,
    'IntegrationObjectID', p_IntegrationObjectID_2b0a47e2,
    'Name', p_Name_2b0a47e2,
    'DisplayName', p_DisplayName_2b0a47e2,
    'Description', p_Description_2b0a47e2,
    'Category', p_Category_2b0a47e2,
    'Type', p_Type_2b0a47e2,
    'Length', p_Length_2b0a47e2,
    'Precision', p_Precision_2b0a47e2,
    'Scale', p_Scale_2b0a47e2,
    'AllowsNull', p_AllowsNull_2b0a47e2,
    'DefaultValue', p_DefaultValue_2b0a47e2,
    'IsPrimaryKey', p_IsPrimaryKey_2b0a47e2,
    'IsUniqueKey', p_IsUniqueKey_2b0a47e2,
    'IsReadOnly', p_IsReadOnly_2b0a47e2,
    'IsRequired', p_IsRequired_2b0a47e2,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_2b0a47e2,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_2b0a47e2,
    'Sequence', p_Sequence_2b0a47e2,
    'Configuration', p_Configuration_2b0a47e2,
    'Status', p_Status_2b0a47e2,
    'IsCustom', p_IsCustom_2b0a47e2,
    'MetadataSource', p_MetadataSource_2b0a47e2
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_2b0a47e2, p_IntegrationObjectID := p_IntegrationObjectID_2b0a47e2, p_Name := p_Name_2b0a47e2, p_DisplayName := p_DisplayName_2b0a47e2, p_Description := p_Description_2b0a47e2, p_Category := p_Category_2b0a47e2, p_Category_Clear := TRUE, p_Type := p_Type_2b0a47e2, p_Length := p_Length_2b0a47e2, p_Precision := p_Precision_2b0a47e2, p_Precision_Clear := TRUE, p_Scale := p_Scale_2b0a47e2, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_2b0a47e2, p_DefaultValue := p_DefaultValue_2b0a47e2, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_2b0a47e2, p_IsUniqueKey := p_IsUniqueKey_2b0a47e2, p_IsReadOnly := p_IsReadOnly_2b0a47e2, p_IsRequired := p_IsRequired_2b0a47e2, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_2b0a47e2, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_2b0a47e2, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_2b0a47e2, p_Configuration := p_Configuration_2b0a47e2, p_Configuration_Clear := TRUE, p_Status := p_Status_2b0a47e2, p_IsCustom := p_IsCustom_2b0a47e2, p_MetadataSource := p_MetadataSource_2b0a47e2);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_7ca0a791 UUID;
  p_IntegrationObjectID_7ca0a791 UUID;
  p_Name_7ca0a791 VARCHAR(255);
  p_DisplayName_7ca0a791 VARCHAR(255);
  p_Description_7ca0a791 TEXT;
  p_Category_7ca0a791 VARCHAR(100);
  p_Type_7ca0a791 VARCHAR(100);
  p_Length_7ca0a791 INTEGER;
  p_Precision_7ca0a791 INTEGER;
  p_Scale_7ca0a791 INTEGER;
  p_AllowsNull_7ca0a791 BOOLEAN;
  p_DefaultValue_7ca0a791 VARCHAR(255);
  p_IsPrimaryKey_7ca0a791 BOOLEAN;
  p_IsUniqueKey_7ca0a791 BOOLEAN;
  p_IsReadOnly_7ca0a791 BOOLEAN;
  p_IsRequired_7ca0a791 BOOLEAN;
  p_RelatedIntegrationObjectID_7ca0a791 UUID;
  p_RelatedIntegrationObjectFieldName_7ca0a791 VARCHAR(255);
  p_Sequence_7ca0a791 INTEGER;
  p_Configuration_7ca0a791 TEXT;
  p_Status_7ca0a791 VARCHAR(25);
  p_IsCustom_7ca0a791 BOOLEAN;
  p_MetadataSource_7ca0a791 VARCHAR(20);
BEGIN
  p_ID_7ca0a791 := '20AB79C7-E79F-492C-AD53-6339DE967F99';
  p_IntegrationObjectID_7ca0a791 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_7ca0a791 := 'isBreakbackEligible';
  p_DisplayName_7ca0a791 := 'Is Breakback Eligible';
  p_Description_7ca0a791 := 'Whether breakback spreading is enabled.';
  p_Type_7ca0a791 := 'boolean';
  p_AllowsNull_7ca0a791 := TRUE;
  p_IsPrimaryKey_7ca0a791 := FALSE;
  p_IsUniqueKey_7ca0a791 := FALSE;
  p_IsReadOnly_7ca0a791 := TRUE;
  p_IsRequired_7ca0a791 := FALSE;
  p_Sequence_7ca0a791 := 31;
  p_Status_7ca0a791 := 'Active';
  p_IsCustom_7ca0a791 := FALSE;
  p_MetadataSource_7ca0a791 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_7ca0a791,
    'IntegrationObjectID', p_IntegrationObjectID_7ca0a791,
    'Name', p_Name_7ca0a791,
    'DisplayName', p_DisplayName_7ca0a791,
    'Description', p_Description_7ca0a791,
    'Category', p_Category_7ca0a791,
    'Type', p_Type_7ca0a791,
    'Length', p_Length_7ca0a791,
    'Precision', p_Precision_7ca0a791,
    'Scale', p_Scale_7ca0a791,
    'AllowsNull', p_AllowsNull_7ca0a791,
    'DefaultValue', p_DefaultValue_7ca0a791,
    'IsPrimaryKey', p_IsPrimaryKey_7ca0a791,
    'IsUniqueKey', p_IsUniqueKey_7ca0a791,
    'IsReadOnly', p_IsReadOnly_7ca0a791,
    'IsRequired', p_IsRequired_7ca0a791,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_7ca0a791,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_7ca0a791,
    'Sequence', p_Sequence_7ca0a791,
    'Configuration', p_Configuration_7ca0a791,
    'Status', p_Status_7ca0a791,
    'IsCustom', p_IsCustom_7ca0a791,
    'MetadataSource', p_MetadataSource_7ca0a791
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_7ca0a791, p_IntegrationObjectID := p_IntegrationObjectID_7ca0a791, p_Name := p_Name_7ca0a791, p_DisplayName := p_DisplayName_7ca0a791, p_Description := p_Description_7ca0a791, p_Category := p_Category_7ca0a791, p_Category_Clear := TRUE, p_Type := p_Type_7ca0a791, p_Length := p_Length_7ca0a791, p_Length_Clear := TRUE, p_Precision := p_Precision_7ca0a791, p_Precision_Clear := TRUE, p_Scale := p_Scale_7ca0a791, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_7ca0a791, p_DefaultValue := p_DefaultValue_7ca0a791, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_7ca0a791, p_IsUniqueKey := p_IsUniqueKey_7ca0a791, p_IsReadOnly := p_IsReadOnly_7ca0a791, p_IsRequired := p_IsRequired_7ca0a791, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_7ca0a791, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_7ca0a791, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_7ca0a791, p_Configuration := p_Configuration_7ca0a791, p_Configuration_Clear := TRUE, p_Status := p_Status_7ca0a791, p_IsCustom := p_IsCustom_7ca0a791, p_MetadataSource := p_MetadataSource_7ca0a791);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_4df41bcb UUID;
  p_IntegrationObjectID_4df41bcb UUID;
  p_Name_4df41bcb VARCHAR(255);
  p_DisplayName_4df41bcb VARCHAR(255);
  p_Description_4df41bcb TEXT;
  p_Category_4df41bcb VARCHAR(100);
  p_Type_4df41bcb VARCHAR(100);
  p_Length_4df41bcb INTEGER;
  p_Precision_4df41bcb INTEGER;
  p_Scale_4df41bcb INTEGER;
  p_AllowsNull_4df41bcb BOOLEAN;
  p_DefaultValue_4df41bcb VARCHAR(255);
  p_IsPrimaryKey_4df41bcb BOOLEAN;
  p_IsUniqueKey_4df41bcb BOOLEAN;
  p_IsReadOnly_4df41bcb BOOLEAN;
  p_IsRequired_4df41bcb BOOLEAN;
  p_RelatedIntegrationObjectID_4df41bcb UUID;
  p_RelatedIntegrationObjectFieldName_4df41bcb VARCHAR(255);
  p_Sequence_4df41bcb INTEGER;
  p_Configuration_4df41bcb TEXT;
  p_Status_4df41bcb VARCHAR(25);
  p_IsCustom_4df41bcb BOOLEAN;
  p_MetadataSource_4df41bcb VARCHAR(20);
BEGIN
  p_ID_4df41bcb := '084A40DC-68D6-45B6-9834-D2403D250F95';
  p_IntegrationObjectID_4df41bcb := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_4df41bcb := 'enableActuals';
  p_DisplayName_4df41bcb := 'Enable Actuals';
  p_Description_4df41bcb := 'Whether actuals entry is enabled on this account.';
  p_Type_4df41bcb := 'boolean';
  p_AllowsNull_4df41bcb := TRUE;
  p_IsPrimaryKey_4df41bcb := FALSE;
  p_IsUniqueKey_4df41bcb := FALSE;
  p_IsReadOnly_4df41bcb := TRUE;
  p_IsRequired_4df41bcb := FALSE;
  p_Sequence_4df41bcb := 32;
  p_Status_4df41bcb := 'Active';
  p_IsCustom_4df41bcb := FALSE;
  p_MetadataSource_4df41bcb := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_4df41bcb,
    'IntegrationObjectID', p_IntegrationObjectID_4df41bcb,
    'Name', p_Name_4df41bcb,
    'DisplayName', p_DisplayName_4df41bcb,
    'Description', p_Description_4df41bcb,
    'Category', p_Category_4df41bcb,
    'Type', p_Type_4df41bcb,
    'Length', p_Length_4df41bcb,
    'Precision', p_Precision_4df41bcb,
    'Scale', p_Scale_4df41bcb,
    'AllowsNull', p_AllowsNull_4df41bcb,
    'DefaultValue', p_DefaultValue_4df41bcb,
    'IsPrimaryKey', p_IsPrimaryKey_4df41bcb,
    'IsUniqueKey', p_IsUniqueKey_4df41bcb,
    'IsReadOnly', p_IsReadOnly_4df41bcb,
    'IsRequired', p_IsRequired_4df41bcb,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_4df41bcb,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_4df41bcb,
    'Sequence', p_Sequence_4df41bcb,
    'Configuration', p_Configuration_4df41bcb,
    'Status', p_Status_4df41bcb,
    'IsCustom', p_IsCustom_4df41bcb,
    'MetadataSource', p_MetadataSource_4df41bcb
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_4df41bcb, p_IntegrationObjectID := p_IntegrationObjectID_4df41bcb, p_Name := p_Name_4df41bcb, p_DisplayName := p_DisplayName_4df41bcb, p_Description := p_Description_4df41bcb, p_Category := p_Category_4df41bcb, p_Category_Clear := TRUE, p_Type := p_Type_4df41bcb, p_Length := p_Length_4df41bcb, p_Length_Clear := TRUE, p_Precision := p_Precision_4df41bcb, p_Precision_Clear := TRUE, p_Scale := p_Scale_4df41bcb, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_4df41bcb, p_DefaultValue := p_DefaultValue_4df41bcb, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_4df41bcb, p_IsUniqueKey := p_IsUniqueKey_4df41bcb, p_IsReadOnly := p_IsReadOnly_4df41bcb, p_IsRequired := p_IsRequired_4df41bcb, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_4df41bcb, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_4df41bcb, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_4df41bcb, p_Configuration := p_Configuration_4df41bcb, p_Configuration_Clear := TRUE, p_Status := p_Status_4df41bcb, p_IsCustom := p_IsCustom_4df41bcb, p_MetadataSource := p_MetadataSource_4df41bcb);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c1e1263e UUID;
  p_IntegrationObjectID_c1e1263e UUID;
  p_Name_c1e1263e VARCHAR(255);
  p_DisplayName_c1e1263e VARCHAR(255);
  p_Description_c1e1263e TEXT;
  p_Category_c1e1263e VARCHAR(100);
  p_Type_c1e1263e VARCHAR(100);
  p_Length_c1e1263e INTEGER;
  p_Precision_c1e1263e INTEGER;
  p_Scale_c1e1263e INTEGER;
  p_AllowsNull_c1e1263e BOOLEAN;
  p_DefaultValue_c1e1263e VARCHAR(255);
  p_IsPrimaryKey_c1e1263e BOOLEAN;
  p_IsUniqueKey_c1e1263e BOOLEAN;
  p_IsReadOnly_c1e1263e BOOLEAN;
  p_IsRequired_c1e1263e BOOLEAN;
  p_RelatedIntegrationObjectID_c1e1263e UUID;
  p_RelatedIntegrationObjectFieldName_c1e1263e VARCHAR(255);
  p_Sequence_c1e1263e INTEGER;
  p_Configuration_c1e1263e TEXT;
  p_Status_c1e1263e VARCHAR(25);
  p_IsCustom_c1e1263e BOOLEAN;
  p_MetadataSource_c1e1263e VARCHAR(20);
BEGIN
  p_ID_c1e1263e := '743020CD-9005-47B2-86BE-F59C345BECC4';
  p_IntegrationObjectID_c1e1263e := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_c1e1263e := 'isGroup';
  p_DisplayName_c1e1263e := 'Is Group';
  p_Description_c1e1263e := 'Whether this account is a grouping node.';
  p_Type_c1e1263e := 'boolean';
  p_AllowsNull_c1e1263e := TRUE;
  p_IsPrimaryKey_c1e1263e := FALSE;
  p_IsUniqueKey_c1e1263e := FALSE;
  p_IsReadOnly_c1e1263e := TRUE;
  p_IsRequired_c1e1263e := FALSE;
  p_Sequence_c1e1263e := 33;
  p_Status_c1e1263e := 'Active';
  p_IsCustom_c1e1263e := FALSE;
  p_MetadataSource_c1e1263e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c1e1263e,
    'IntegrationObjectID', p_IntegrationObjectID_c1e1263e,
    'Name', p_Name_c1e1263e,
    'DisplayName', p_DisplayName_c1e1263e,
    'Description', p_Description_c1e1263e,
    'Category', p_Category_c1e1263e,
    'Type', p_Type_c1e1263e,
    'Length', p_Length_c1e1263e,
    'Precision', p_Precision_c1e1263e,
    'Scale', p_Scale_c1e1263e,
    'AllowsNull', p_AllowsNull_c1e1263e,
    'DefaultValue', p_DefaultValue_c1e1263e,
    'IsPrimaryKey', p_IsPrimaryKey_c1e1263e,
    'IsUniqueKey', p_IsUniqueKey_c1e1263e,
    'IsReadOnly', p_IsReadOnly_c1e1263e,
    'IsRequired', p_IsRequired_c1e1263e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c1e1263e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c1e1263e,
    'Sequence', p_Sequence_c1e1263e,
    'Configuration', p_Configuration_c1e1263e,
    'Status', p_Status_c1e1263e,
    'IsCustom', p_IsCustom_c1e1263e,
    'MetadataSource', p_MetadataSource_c1e1263e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c1e1263e, p_IntegrationObjectID := p_IntegrationObjectID_c1e1263e, p_Name := p_Name_c1e1263e, p_DisplayName := p_DisplayName_c1e1263e, p_Description := p_Description_c1e1263e, p_Category := p_Category_c1e1263e, p_Category_Clear := TRUE, p_Type := p_Type_c1e1263e, p_Length := p_Length_c1e1263e, p_Length_Clear := TRUE, p_Precision := p_Precision_c1e1263e, p_Precision_Clear := TRUE, p_Scale := p_Scale_c1e1263e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c1e1263e, p_DefaultValue := p_DefaultValue_c1e1263e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c1e1263e, p_IsUniqueKey := p_IsUniqueKey_c1e1263e, p_IsReadOnly := p_IsReadOnly_c1e1263e, p_IsRequired := p_IsRequired_c1e1263e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c1e1263e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c1e1263e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c1e1263e, p_Configuration := p_Configuration_c1e1263e, p_Configuration_Clear := TRUE, p_Status := p_Status_c1e1263e, p_IsCustom := p_IsCustom_c1e1263e, p_MetadataSource := p_MetadataSource_c1e1263e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_26408d71 UUID;
  p_IntegrationObjectID_26408d71 UUID;
  p_Name_26408d71 VARCHAR(255);
  p_DisplayName_26408d71 VARCHAR(255);
  p_Description_26408d71 TEXT;
  p_Category_26408d71 VARCHAR(100);
  p_Type_26408d71 VARCHAR(100);
  p_Length_26408d71 INTEGER;
  p_Precision_26408d71 INTEGER;
  p_Scale_26408d71 INTEGER;
  p_AllowsNull_26408d71 BOOLEAN;
  p_DefaultValue_26408d71 VARCHAR(255);
  p_IsPrimaryKey_26408d71 BOOLEAN;
  p_IsUniqueKey_26408d71 BOOLEAN;
  p_IsReadOnly_26408d71 BOOLEAN;
  p_IsRequired_26408d71 BOOLEAN;
  p_RelatedIntegrationObjectID_26408d71 UUID;
  p_RelatedIntegrationObjectFieldName_26408d71 VARCHAR(255);
  p_Sequence_26408d71 INTEGER;
  p_Configuration_26408d71 TEXT;
  p_Status_26408d71 VARCHAR(25);
  p_IsCustom_26408d71 BOOLEAN;
  p_MetadataSource_26408d71 VARCHAR(20);
BEGIN
  p_ID_26408d71 := '7CEDB132-8051-4DA4-82F7-5377EE637BED';
  p_IntegrationObjectID_26408d71 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_26408d71 := 'hasFormula';
  p_DisplayName_26408d71 := 'Has Formula';
  p_Description_26408d71 := 'Whether the account is calculated by a formula.';
  p_Type_26408d71 := 'boolean';
  p_AllowsNull_26408d71 := TRUE;
  p_IsPrimaryKey_26408d71 := FALSE;
  p_IsUniqueKey_26408d71 := FALSE;
  p_IsReadOnly_26408d71 := TRUE;
  p_IsRequired_26408d71 := FALSE;
  p_Sequence_26408d71 := 34;
  p_Status_26408d71 := 'Active';
  p_IsCustom_26408d71 := FALSE;
  p_MetadataSource_26408d71 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_26408d71,
    'IntegrationObjectID', p_IntegrationObjectID_26408d71,
    'Name', p_Name_26408d71,
    'DisplayName', p_DisplayName_26408d71,
    'Description', p_Description_26408d71,
    'Category', p_Category_26408d71,
    'Type', p_Type_26408d71,
    'Length', p_Length_26408d71,
    'Precision', p_Precision_26408d71,
    'Scale', p_Scale_26408d71,
    'AllowsNull', p_AllowsNull_26408d71,
    'DefaultValue', p_DefaultValue_26408d71,
    'IsPrimaryKey', p_IsPrimaryKey_26408d71,
    'IsUniqueKey', p_IsUniqueKey_26408d71,
    'IsReadOnly', p_IsReadOnly_26408d71,
    'IsRequired', p_IsRequired_26408d71,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_26408d71,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_26408d71,
    'Sequence', p_Sequence_26408d71,
    'Configuration', p_Configuration_26408d71,
    'Status', p_Status_26408d71,
    'IsCustom', p_IsCustom_26408d71,
    'MetadataSource', p_MetadataSource_26408d71
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_26408d71, p_IntegrationObjectID := p_IntegrationObjectID_26408d71, p_Name := p_Name_26408d71, p_DisplayName := p_DisplayName_26408d71, p_Description := p_Description_26408d71, p_Category := p_Category_26408d71, p_Category_Clear := TRUE, p_Type := p_Type_26408d71, p_Length := p_Length_26408d71, p_Length_Clear := TRUE, p_Precision := p_Precision_26408d71, p_Precision_Clear := TRUE, p_Scale := p_Scale_26408d71, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_26408d71, p_DefaultValue := p_DefaultValue_26408d71, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_26408d71, p_IsUniqueKey := p_IsUniqueKey_26408d71, p_IsReadOnly := p_IsReadOnly_26408d71, p_IsRequired := p_IsRequired_26408d71, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_26408d71, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_26408d71, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_26408d71, p_Configuration := p_Configuration_26408d71, p_Configuration_Clear := TRUE, p_Status := p_Status_26408d71, p_IsCustom := p_IsCustom_26408d71, p_MetadataSource := p_MetadataSource_26408d71);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_95c72ed0 UUID;
  p_IntegrationObjectID_95c72ed0 UUID;
  p_Name_95c72ed0 VARCHAR(255);
  p_DisplayName_95c72ed0 VARCHAR(255);
  p_Description_95c72ed0 TEXT;
  p_Category_95c72ed0 VARCHAR(100);
  p_Type_95c72ed0 VARCHAR(100);
  p_Length_95c72ed0 INTEGER;
  p_Precision_95c72ed0 INTEGER;
  p_Scale_95c72ed0 INTEGER;
  p_AllowsNull_95c72ed0 BOOLEAN;
  p_DefaultValue_95c72ed0 VARCHAR(255);
  p_IsPrimaryKey_95c72ed0 BOOLEAN;
  p_IsUniqueKey_95c72ed0 BOOLEAN;
  p_IsReadOnly_95c72ed0 BOOLEAN;
  p_IsRequired_95c72ed0 BOOLEAN;
  p_RelatedIntegrationObjectID_95c72ed0 UUID;
  p_RelatedIntegrationObjectFieldName_95c72ed0 VARCHAR(255);
  p_Sequence_95c72ed0 INTEGER;
  p_Configuration_95c72ed0 TEXT;
  p_Status_95c72ed0 VARCHAR(25);
  p_IsCustom_95c72ed0 BOOLEAN;
  p_MetadataSource_95c72ed0 VARCHAR(20);
BEGIN
  p_ID_95c72ed0 := '6306F796-81B6-468A-B0E8-79EC3E5F17BA';
  p_IntegrationObjectID_95c72ed0 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_95c72ed0 := 'isContra';
  p_DisplayName_95c72ed0 := 'Is Contra';
  p_Description_95c72ed0 := 'Whether this is a contra account.';
  p_Type_95c72ed0 := 'boolean';
  p_AllowsNull_95c72ed0 := TRUE;
  p_IsPrimaryKey_95c72ed0 := FALSE;
  p_IsUniqueKey_95c72ed0 := FALSE;
  p_IsReadOnly_95c72ed0 := TRUE;
  p_IsRequired_95c72ed0 := FALSE;
  p_Sequence_95c72ed0 := 35;
  p_Status_95c72ed0 := 'Active';
  p_IsCustom_95c72ed0 := FALSE;
  p_MetadataSource_95c72ed0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_95c72ed0,
    'IntegrationObjectID', p_IntegrationObjectID_95c72ed0,
    'Name', p_Name_95c72ed0,
    'DisplayName', p_DisplayName_95c72ed0,
    'Description', p_Description_95c72ed0,
    'Category', p_Category_95c72ed0,
    'Type', p_Type_95c72ed0,
    'Length', p_Length_95c72ed0,
    'Precision', p_Precision_95c72ed0,
    'Scale', p_Scale_95c72ed0,
    'AllowsNull', p_AllowsNull_95c72ed0,
    'DefaultValue', p_DefaultValue_95c72ed0,
    'IsPrimaryKey', p_IsPrimaryKey_95c72ed0,
    'IsUniqueKey', p_IsUniqueKey_95c72ed0,
    'IsReadOnly', p_IsReadOnly_95c72ed0,
    'IsRequired', p_IsRequired_95c72ed0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_95c72ed0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_95c72ed0,
    'Sequence', p_Sequence_95c72ed0,
    'Configuration', p_Configuration_95c72ed0,
    'Status', p_Status_95c72ed0,
    'IsCustom', p_IsCustom_95c72ed0,
    'MetadataSource', p_MetadataSource_95c72ed0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_95c72ed0, p_IntegrationObjectID := p_IntegrationObjectID_95c72ed0, p_Name := p_Name_95c72ed0, p_DisplayName := p_DisplayName_95c72ed0, p_Description := p_Description_95c72ed0, p_Category := p_Category_95c72ed0, p_Category_Clear := TRUE, p_Type := p_Type_95c72ed0, p_Length := p_Length_95c72ed0, p_Length_Clear := TRUE, p_Precision := p_Precision_95c72ed0, p_Precision_Clear := TRUE, p_Scale := p_Scale_95c72ed0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_95c72ed0, p_DefaultValue := p_DefaultValue_95c72ed0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_95c72ed0, p_IsUniqueKey := p_IsUniqueKey_95c72ed0, p_IsReadOnly := p_IsReadOnly_95c72ed0, p_IsRequired := p_IsRequired_95c72ed0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_95c72ed0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_95c72ed0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_95c72ed0, p_Configuration := p_Configuration_95c72ed0, p_Configuration_Clear := TRUE, p_Status := p_Status_95c72ed0, p_IsCustom := p_IsCustom_95c72ed0, p_MetadataSource := p_MetadataSource_95c72ed0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_12696d65 UUID;
  p_IntegrationObjectID_12696d65 UUID;
  p_Name_12696d65 VARCHAR(255);
  p_DisplayName_12696d65 VARCHAR(255);
  p_Description_12696d65 TEXT;
  p_Category_12696d65 VARCHAR(100);
  p_Type_12696d65 VARCHAR(100);
  p_Length_12696d65 INTEGER;
  p_Precision_12696d65 INTEGER;
  p_Scale_12696d65 INTEGER;
  p_AllowsNull_12696d65 BOOLEAN;
  p_DefaultValue_12696d65 VARCHAR(255);
  p_IsPrimaryKey_12696d65 BOOLEAN;
  p_IsUniqueKey_12696d65 BOOLEAN;
  p_IsReadOnly_12696d65 BOOLEAN;
  p_IsRequired_12696d65 BOOLEAN;
  p_RelatedIntegrationObjectID_12696d65 UUID;
  p_RelatedIntegrationObjectFieldName_12696d65 VARCHAR(255);
  p_Sequence_12696d65 INTEGER;
  p_Configuration_12696d65 TEXT;
  p_Status_12696d65 VARCHAR(25);
  p_IsCustom_12696d65 BOOLEAN;
  p_MetadataSource_12696d65 VARCHAR(20);
BEGIN
  p_ID_12696d65 := 'DF640BAB-B8B2-4158-996C-C0B394153CE3';
  p_IntegrationObjectID_12696d65 := 'AD307A24-71B7-482B-B1BC-1CFF5A02372D';
  p_Name_12696d65 := 'exchangeRateType';
  p_DisplayName_12696d65 := 'Exchange Rate Type';
  p_Description_12696d65 := 'Currency translation exchange rate type.';
  p_Type_12696d65 := 'TEXT';
  p_Length_12696d65 := 64;
  p_AllowsNull_12696d65 := TRUE;
  p_IsPrimaryKey_12696d65 := FALSE;
  p_IsUniqueKey_12696d65 := FALSE;
  p_IsReadOnly_12696d65 := TRUE;
  p_IsRequired_12696d65 := FALSE;
  p_Sequence_12696d65 := 36;
  p_Status_12696d65 := 'Active';
  p_IsCustom_12696d65 := FALSE;
  p_MetadataSource_12696d65 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_12696d65,
    'IntegrationObjectID', p_IntegrationObjectID_12696d65,
    'Name', p_Name_12696d65,
    'DisplayName', p_DisplayName_12696d65,
    'Description', p_Description_12696d65,
    'Category', p_Category_12696d65,
    'Type', p_Type_12696d65,
    'Length', p_Length_12696d65,
    'Precision', p_Precision_12696d65,
    'Scale', p_Scale_12696d65,
    'AllowsNull', p_AllowsNull_12696d65,
    'DefaultValue', p_DefaultValue_12696d65,
    'IsPrimaryKey', p_IsPrimaryKey_12696d65,
    'IsUniqueKey', p_IsUniqueKey_12696d65,
    'IsReadOnly', p_IsReadOnly_12696d65,
    'IsRequired', p_IsRequired_12696d65,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_12696d65,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_12696d65,
    'Sequence', p_Sequence_12696d65,
    'Configuration', p_Configuration_12696d65,
    'Status', p_Status_12696d65,
    'IsCustom', p_IsCustom_12696d65,
    'MetadataSource', p_MetadataSource_12696d65
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_12696d65, p_IntegrationObjectID := p_IntegrationObjectID_12696d65, p_Name := p_Name_12696d65, p_DisplayName := p_DisplayName_12696d65, p_Description := p_Description_12696d65, p_Category := p_Category_12696d65, p_Category_Clear := TRUE, p_Type := p_Type_12696d65, p_Length := p_Length_12696d65, p_Precision := p_Precision_12696d65, p_Precision_Clear := TRUE, p_Scale := p_Scale_12696d65, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_12696d65, p_DefaultValue := p_DefaultValue_12696d65, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_12696d65, p_IsUniqueKey := p_IsUniqueKey_12696d65, p_IsReadOnly := p_IsReadOnly_12696d65, p_IsRequired := p_IsRequired_12696d65, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_12696d65, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_12696d65, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_12696d65, p_Configuration := p_Configuration_12696d65, p_Configuration_Clear := TRUE, p_Status := p_Status_12696d65, p_IsCustom := p_IsCustom_12696d65, p_MetadataSource := p_MetadataSource_12696d65);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_8a940a4d UUID;
  p_IntegrationObjectID_8a940a4d UUID;
  p_Name_8a940a4d VARCHAR(255);
  p_DisplayName_8a940a4d VARCHAR(255);
  p_Description_8a940a4d TEXT;
  p_Category_8a940a4d VARCHAR(100);
  p_Type_8a940a4d VARCHAR(100);
  p_Length_8a940a4d INTEGER;
  p_Precision_8a940a4d INTEGER;
  p_Scale_8a940a4d INTEGER;
  p_AllowsNull_8a940a4d BOOLEAN;
  p_DefaultValue_8a940a4d VARCHAR(255);
  p_IsPrimaryKey_8a940a4d BOOLEAN;
  p_IsUniqueKey_8a940a4d BOOLEAN;
  p_IsReadOnly_8a940a4d BOOLEAN;
  p_IsRequired_8a940a4d BOOLEAN;
  p_RelatedIntegrationObjectID_8a940a4d UUID;
  p_RelatedIntegrationObjectFieldName_8a940a4d VARCHAR(255);
  p_Sequence_8a940a4d INTEGER;
  p_Configuration_8a940a4d TEXT;
  p_Status_8a940a4d VARCHAR(25);
  p_IsCustom_8a940a4d BOOLEAN;
  p_MetadataSource_8a940a4d VARCHAR(20);
BEGIN
  p_ID_8a940a4d := '7C7D1E15-CDE6-4E3C-B52D-BDB539597C4E';
  p_IntegrationObjectID_8a940a4d := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_8a940a4d := 'id';
  p_DisplayName_8a940a4d := 'ID';
  p_Description_8a940a4d := 'Internal Adaptive level ID.';
  p_Type_8a940a4d := 'TEXT';
  p_Length_8a940a4d := 64;
  p_AllowsNull_8a940a4d := FALSE;
  p_IsPrimaryKey_8a940a4d := TRUE;
  p_IsUniqueKey_8a940a4d := TRUE;
  p_IsReadOnly_8a940a4d := TRUE;
  p_IsRequired_8a940a4d := TRUE;
  p_Sequence_8a940a4d := 1;
  p_Status_8a940a4d := 'Active';
  p_IsCustom_8a940a4d := FALSE;
  p_MetadataSource_8a940a4d := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_8a940a4d,
    'IntegrationObjectID', p_IntegrationObjectID_8a940a4d,
    'Name', p_Name_8a940a4d,
    'DisplayName', p_DisplayName_8a940a4d,
    'Description', p_Description_8a940a4d,
    'Category', p_Category_8a940a4d,
    'Type', p_Type_8a940a4d,
    'Length', p_Length_8a940a4d,
    'Precision', p_Precision_8a940a4d,
    'Scale', p_Scale_8a940a4d,
    'AllowsNull', p_AllowsNull_8a940a4d,
    'DefaultValue', p_DefaultValue_8a940a4d,
    'IsPrimaryKey', p_IsPrimaryKey_8a940a4d,
    'IsUniqueKey', p_IsUniqueKey_8a940a4d,
    'IsReadOnly', p_IsReadOnly_8a940a4d,
    'IsRequired', p_IsRequired_8a940a4d,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_8a940a4d,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_8a940a4d,
    'Sequence', p_Sequence_8a940a4d,
    'Configuration', p_Configuration_8a940a4d,
    'Status', p_Status_8a940a4d,
    'IsCustom', p_IsCustom_8a940a4d,
    'MetadataSource', p_MetadataSource_8a940a4d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_8a940a4d, p_IntegrationObjectID := p_IntegrationObjectID_8a940a4d, p_Name := p_Name_8a940a4d, p_DisplayName := p_DisplayName_8a940a4d, p_Description := p_Description_8a940a4d, p_Category := p_Category_8a940a4d, p_Category_Clear := TRUE, p_Type := p_Type_8a940a4d, p_Length := p_Length_8a940a4d, p_Precision := p_Precision_8a940a4d, p_Precision_Clear := TRUE, p_Scale := p_Scale_8a940a4d, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_8a940a4d, p_DefaultValue := p_DefaultValue_8a940a4d, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_8a940a4d, p_IsUniqueKey := p_IsUniqueKey_8a940a4d, p_IsReadOnly := p_IsReadOnly_8a940a4d, p_IsRequired := p_IsRequired_8a940a4d, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_8a940a4d, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_8a940a4d, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_8a940a4d, p_Configuration := p_Configuration_8a940a4d, p_Configuration_Clear := TRUE, p_Status := p_Status_8a940a4d, p_IsCustom := p_IsCustom_8a940a4d, p_MetadataSource := p_MetadataSource_8a940a4d);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e2abc59b UUID;
  p_IntegrationObjectID_e2abc59b UUID;
  p_Name_e2abc59b VARCHAR(255);
  p_DisplayName_e2abc59b VARCHAR(255);
  p_Description_e2abc59b TEXT;
  p_Category_e2abc59b VARCHAR(100);
  p_Type_e2abc59b VARCHAR(100);
  p_Length_e2abc59b INTEGER;
  p_Precision_e2abc59b INTEGER;
  p_Scale_e2abc59b INTEGER;
  p_AllowsNull_e2abc59b BOOLEAN;
  p_DefaultValue_e2abc59b VARCHAR(255);
  p_IsPrimaryKey_e2abc59b BOOLEAN;
  p_IsUniqueKey_e2abc59b BOOLEAN;
  p_IsReadOnly_e2abc59b BOOLEAN;
  p_IsRequired_e2abc59b BOOLEAN;
  p_RelatedIntegrationObjectID_e2abc59b UUID;
  p_RelatedIntegrationObjectFieldName_e2abc59b VARCHAR(255);
  p_Sequence_e2abc59b INTEGER;
  p_Configuration_e2abc59b TEXT;
  p_Status_e2abc59b VARCHAR(25);
  p_IsCustom_e2abc59b BOOLEAN;
  p_MetadataSource_e2abc59b VARCHAR(20);
BEGIN
  p_ID_e2abc59b := 'B98C172F-8F7A-4DC3-AA25-FCCC38E68B4A';
  p_IntegrationObjectID_e2abc59b := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_e2abc59b := 'parentId';
  p_DisplayName_e2abc59b := 'Parent ID';
  p_Description_e2abc59b := 'Parent level ID in the organization tree.';
  p_Type_e2abc59b := 'TEXT';
  p_Length_e2abc59b := 64;
  p_AllowsNull_e2abc59b := TRUE;
  p_IsPrimaryKey_e2abc59b := FALSE;
  p_IsUniqueKey_e2abc59b := FALSE;
  p_IsReadOnly_e2abc59b := TRUE;
  p_IsRequired_e2abc59b := FALSE;
  p_Sequence_e2abc59b := 2;
  p_Status_e2abc59b := 'Active';
  p_IsCustom_e2abc59b := FALSE;
  p_MetadataSource_e2abc59b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e2abc59b,
    'IntegrationObjectID', p_IntegrationObjectID_e2abc59b,
    'Name', p_Name_e2abc59b,
    'DisplayName', p_DisplayName_e2abc59b,
    'Description', p_Description_e2abc59b,
    'Category', p_Category_e2abc59b,
    'Type', p_Type_e2abc59b,
    'Length', p_Length_e2abc59b,
    'Precision', p_Precision_e2abc59b,
    'Scale', p_Scale_e2abc59b,
    'AllowsNull', p_AllowsNull_e2abc59b,
    'DefaultValue', p_DefaultValue_e2abc59b,
    'IsPrimaryKey', p_IsPrimaryKey_e2abc59b,
    'IsUniqueKey', p_IsUniqueKey_e2abc59b,
    'IsReadOnly', p_IsReadOnly_e2abc59b,
    'IsRequired', p_IsRequired_e2abc59b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e2abc59b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e2abc59b,
    'Sequence', p_Sequence_e2abc59b,
    'Configuration', p_Configuration_e2abc59b,
    'Status', p_Status_e2abc59b,
    'IsCustom', p_IsCustom_e2abc59b,
    'MetadataSource', p_MetadataSource_e2abc59b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e2abc59b, p_IntegrationObjectID := p_IntegrationObjectID_e2abc59b, p_Name := p_Name_e2abc59b, p_DisplayName := p_DisplayName_e2abc59b, p_Description := p_Description_e2abc59b, p_Category := p_Category_e2abc59b, p_Category_Clear := TRUE, p_Type := p_Type_e2abc59b, p_Length := p_Length_e2abc59b, p_Precision := p_Precision_e2abc59b, p_Precision_Clear := TRUE, p_Scale := p_Scale_e2abc59b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e2abc59b, p_DefaultValue := p_DefaultValue_e2abc59b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e2abc59b, p_IsUniqueKey := p_IsUniqueKey_e2abc59b, p_IsReadOnly := p_IsReadOnly_e2abc59b, p_IsRequired := p_IsRequired_e2abc59b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e2abc59b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e2abc59b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e2abc59b, p_Configuration := p_Configuration_e2abc59b, p_Configuration_Clear := TRUE, p_Status := p_Status_e2abc59b, p_IsCustom := p_IsCustom_e2abc59b, p_MetadataSource := p_MetadataSource_e2abc59b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_db703a61 UUID;
  p_IntegrationObjectID_db703a61 UUID;
  p_Name_db703a61 VARCHAR(255);
  p_DisplayName_db703a61 VARCHAR(255);
  p_Description_db703a61 TEXT;
  p_Category_db703a61 VARCHAR(100);
  p_Type_db703a61 VARCHAR(100);
  p_Length_db703a61 INTEGER;
  p_Precision_db703a61 INTEGER;
  p_Scale_db703a61 INTEGER;
  p_AllowsNull_db703a61 BOOLEAN;
  p_DefaultValue_db703a61 VARCHAR(255);
  p_IsPrimaryKey_db703a61 BOOLEAN;
  p_IsUniqueKey_db703a61 BOOLEAN;
  p_IsReadOnly_db703a61 BOOLEAN;
  p_IsRequired_db703a61 BOOLEAN;
  p_RelatedIntegrationObjectID_db703a61 UUID;
  p_RelatedIntegrationObjectFieldName_db703a61 VARCHAR(255);
  p_Sequence_db703a61 INTEGER;
  p_Configuration_db703a61 TEXT;
  p_Status_db703a61 VARCHAR(25);
  p_IsCustom_db703a61 BOOLEAN;
  p_MetadataSource_db703a61 VARCHAR(20);
BEGIN
  p_ID_db703a61 := 'A503FB0A-368A-44C4-8024-B869F744C6FF';
  p_IntegrationObjectID_db703a61 := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_db703a61 := 'name';
  p_DisplayName_db703a61 := 'Name';
  p_Description_db703a61 := 'Organization level name.';
  p_Type_db703a61 := 'TEXT';
  p_Length_db703a61 := 255;
  p_AllowsNull_db703a61 := TRUE;
  p_IsPrimaryKey_db703a61 := FALSE;
  p_IsUniqueKey_db703a61 := FALSE;
  p_IsReadOnly_db703a61 := TRUE;
  p_IsRequired_db703a61 := FALSE;
  p_Sequence_db703a61 := 3;
  p_Status_db703a61 := 'Active';
  p_IsCustom_db703a61 := FALSE;
  p_MetadataSource_db703a61 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_db703a61,
    'IntegrationObjectID', p_IntegrationObjectID_db703a61,
    'Name', p_Name_db703a61,
    'DisplayName', p_DisplayName_db703a61,
    'Description', p_Description_db703a61,
    'Category', p_Category_db703a61,
    'Type', p_Type_db703a61,
    'Length', p_Length_db703a61,
    'Precision', p_Precision_db703a61,
    'Scale', p_Scale_db703a61,
    'AllowsNull', p_AllowsNull_db703a61,
    'DefaultValue', p_DefaultValue_db703a61,
    'IsPrimaryKey', p_IsPrimaryKey_db703a61,
    'IsUniqueKey', p_IsUniqueKey_db703a61,
    'IsReadOnly', p_IsReadOnly_db703a61,
    'IsRequired', p_IsRequired_db703a61,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_db703a61,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_db703a61,
    'Sequence', p_Sequence_db703a61,
    'Configuration', p_Configuration_db703a61,
    'Status', p_Status_db703a61,
    'IsCustom', p_IsCustom_db703a61,
    'MetadataSource', p_MetadataSource_db703a61
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_db703a61, p_IntegrationObjectID := p_IntegrationObjectID_db703a61, p_Name := p_Name_db703a61, p_DisplayName := p_DisplayName_db703a61, p_Description := p_Description_db703a61, p_Category := p_Category_db703a61, p_Category_Clear := TRUE, p_Type := p_Type_db703a61, p_Length := p_Length_db703a61, p_Precision := p_Precision_db703a61, p_Precision_Clear := TRUE, p_Scale := p_Scale_db703a61, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_db703a61, p_DefaultValue := p_DefaultValue_db703a61, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_db703a61, p_IsUniqueKey := p_IsUniqueKey_db703a61, p_IsReadOnly := p_IsReadOnly_db703a61, p_IsRequired := p_IsRequired_db703a61, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_db703a61, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_db703a61, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_db703a61, p_Configuration := p_Configuration_db703a61, p_Configuration_Clear := TRUE, p_Status := p_Status_db703a61, p_IsCustom := p_IsCustom_db703a61, p_MetadataSource := p_MetadataSource_db703a61);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a53b821c UUID;
  p_IntegrationObjectID_a53b821c UUID;
  p_Name_a53b821c VARCHAR(255);
  p_DisplayName_a53b821c VARCHAR(255);
  p_Description_a53b821c TEXT;
  p_Category_a53b821c VARCHAR(100);
  p_Type_a53b821c VARCHAR(100);
  p_Length_a53b821c INTEGER;
  p_Precision_a53b821c INTEGER;
  p_Scale_a53b821c INTEGER;
  p_AllowsNull_a53b821c BOOLEAN;
  p_DefaultValue_a53b821c VARCHAR(255);
  p_IsPrimaryKey_a53b821c BOOLEAN;
  p_IsUniqueKey_a53b821c BOOLEAN;
  p_IsReadOnly_a53b821c BOOLEAN;
  p_IsRequired_a53b821c BOOLEAN;
  p_RelatedIntegrationObjectID_a53b821c UUID;
  p_RelatedIntegrationObjectFieldName_a53b821c VARCHAR(255);
  p_Sequence_a53b821c INTEGER;
  p_Configuration_a53b821c TEXT;
  p_Status_a53b821c VARCHAR(25);
  p_IsCustom_a53b821c BOOLEAN;
  p_MetadataSource_a53b821c VARCHAR(20);
BEGIN
  p_ID_a53b821c := '08AB06D7-DC78-49B6-A451-F09254E12DC8';
  p_IntegrationObjectID_a53b821c := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_a53b821c := 'shortName';
  p_DisplayName_a53b821c := 'Short Name';
  p_Description_a53b821c := 'Abbreviated level name.';
  p_Type_a53b821c := 'TEXT';
  p_Length_a53b821c := 128;
  p_AllowsNull_a53b821c := TRUE;
  p_IsPrimaryKey_a53b821c := FALSE;
  p_IsUniqueKey_a53b821c := FALSE;
  p_IsReadOnly_a53b821c := TRUE;
  p_IsRequired_a53b821c := FALSE;
  p_Sequence_a53b821c := 4;
  p_Status_a53b821c := 'Active';
  p_IsCustom_a53b821c := FALSE;
  p_MetadataSource_a53b821c := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a53b821c,
    'IntegrationObjectID', p_IntegrationObjectID_a53b821c,
    'Name', p_Name_a53b821c,
    'DisplayName', p_DisplayName_a53b821c,
    'Description', p_Description_a53b821c,
    'Category', p_Category_a53b821c,
    'Type', p_Type_a53b821c,
    'Length', p_Length_a53b821c,
    'Precision', p_Precision_a53b821c,
    'Scale', p_Scale_a53b821c,
    'AllowsNull', p_AllowsNull_a53b821c,
    'DefaultValue', p_DefaultValue_a53b821c,
    'IsPrimaryKey', p_IsPrimaryKey_a53b821c,
    'IsUniqueKey', p_IsUniqueKey_a53b821c,
    'IsReadOnly', p_IsReadOnly_a53b821c,
    'IsRequired', p_IsRequired_a53b821c,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a53b821c,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a53b821c,
    'Sequence', p_Sequence_a53b821c,
    'Configuration', p_Configuration_a53b821c,
    'Status', p_Status_a53b821c,
    'IsCustom', p_IsCustom_a53b821c,
    'MetadataSource', p_MetadataSource_a53b821c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a53b821c, p_IntegrationObjectID := p_IntegrationObjectID_a53b821c, p_Name := p_Name_a53b821c, p_DisplayName := p_DisplayName_a53b821c, p_Description := p_Description_a53b821c, p_Category := p_Category_a53b821c, p_Category_Clear := TRUE, p_Type := p_Type_a53b821c, p_Length := p_Length_a53b821c, p_Precision := p_Precision_a53b821c, p_Precision_Clear := TRUE, p_Scale := p_Scale_a53b821c, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a53b821c, p_DefaultValue := p_DefaultValue_a53b821c, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a53b821c, p_IsUniqueKey := p_IsUniqueKey_a53b821c, p_IsReadOnly := p_IsReadOnly_a53b821c, p_IsRequired := p_IsRequired_a53b821c, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a53b821c, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a53b821c, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a53b821c, p_Configuration := p_Configuration_a53b821c, p_Configuration_Clear := TRUE, p_Status := p_Status_a53b821c, p_IsCustom := p_IsCustom_a53b821c, p_MetadataSource := p_MetadataSource_a53b821c);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1f4b559c UUID;
  p_IntegrationObjectID_1f4b559c UUID;
  p_Name_1f4b559c VARCHAR(255);
  p_DisplayName_1f4b559c VARCHAR(255);
  p_Description_1f4b559c TEXT;
  p_Category_1f4b559c VARCHAR(100);
  p_Type_1f4b559c VARCHAR(100);
  p_Length_1f4b559c INTEGER;
  p_Precision_1f4b559c INTEGER;
  p_Scale_1f4b559c INTEGER;
  p_AllowsNull_1f4b559c BOOLEAN;
  p_DefaultValue_1f4b559c VARCHAR(255);
  p_IsPrimaryKey_1f4b559c BOOLEAN;
  p_IsUniqueKey_1f4b559c BOOLEAN;
  p_IsReadOnly_1f4b559c BOOLEAN;
  p_IsRequired_1f4b559c BOOLEAN;
  p_RelatedIntegrationObjectID_1f4b559c UUID;
  p_RelatedIntegrationObjectFieldName_1f4b559c VARCHAR(255);
  p_Sequence_1f4b559c INTEGER;
  p_Configuration_1f4b559c TEXT;
  p_Status_1f4b559c VARCHAR(25);
  p_IsCustom_1f4b559c BOOLEAN;
  p_MetadataSource_1f4b559c VARCHAR(20);
BEGIN
  p_ID_1f4b559c := 'C7CEAE9F-E126-4B3F-BD41-654C3FC9BADE';
  p_IntegrationObjectID_1f4b559c := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_1f4b559c := 'currency';
  p_DisplayName_1f4b559c := 'Currency';
  p_Description_1f4b559c := 'Local currency code assigned to the level.';
  p_Type_1f4b559c := 'TEXT';
  p_Length_1f4b559c := 32;
  p_AllowsNull_1f4b559c := TRUE;
  p_IsPrimaryKey_1f4b559c := FALSE;
  p_IsUniqueKey_1f4b559c := FALSE;
  p_IsReadOnly_1f4b559c := TRUE;
  p_IsRequired_1f4b559c := FALSE;
  p_Sequence_1f4b559c := 5;
  p_Status_1f4b559c := 'Active';
  p_IsCustom_1f4b559c := FALSE;
  p_MetadataSource_1f4b559c := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1f4b559c,
    'IntegrationObjectID', p_IntegrationObjectID_1f4b559c,
    'Name', p_Name_1f4b559c,
    'DisplayName', p_DisplayName_1f4b559c,
    'Description', p_Description_1f4b559c,
    'Category', p_Category_1f4b559c,
    'Type', p_Type_1f4b559c,
    'Length', p_Length_1f4b559c,
    'Precision', p_Precision_1f4b559c,
    'Scale', p_Scale_1f4b559c,
    'AllowsNull', p_AllowsNull_1f4b559c,
    'DefaultValue', p_DefaultValue_1f4b559c,
    'IsPrimaryKey', p_IsPrimaryKey_1f4b559c,
    'IsUniqueKey', p_IsUniqueKey_1f4b559c,
    'IsReadOnly', p_IsReadOnly_1f4b559c,
    'IsRequired', p_IsRequired_1f4b559c,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1f4b559c,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1f4b559c,
    'Sequence', p_Sequence_1f4b559c,
    'Configuration', p_Configuration_1f4b559c,
    'Status', p_Status_1f4b559c,
    'IsCustom', p_IsCustom_1f4b559c,
    'MetadataSource', p_MetadataSource_1f4b559c
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1f4b559c, p_IntegrationObjectID := p_IntegrationObjectID_1f4b559c, p_Name := p_Name_1f4b559c, p_DisplayName := p_DisplayName_1f4b559c, p_Description := p_Description_1f4b559c, p_Category := p_Category_1f4b559c, p_Category_Clear := TRUE, p_Type := p_Type_1f4b559c, p_Length := p_Length_1f4b559c, p_Precision := p_Precision_1f4b559c, p_Precision_Clear := TRUE, p_Scale := p_Scale_1f4b559c, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1f4b559c, p_DefaultValue := p_DefaultValue_1f4b559c, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1f4b559c, p_IsUniqueKey := p_IsUniqueKey_1f4b559c, p_IsReadOnly := p_IsReadOnly_1f4b559c, p_IsRequired := p_IsRequired_1f4b559c, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1f4b559c, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1f4b559c, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_1f4b559c, p_Configuration := p_Configuration_1f4b559c, p_Configuration_Clear := TRUE, p_Status := p_Status_1f4b559c, p_IsCustom := p_IsCustom_1f4b559c, p_MetadataSource := p_MetadataSource_1f4b559c);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_0484d089 UUID;
  p_IntegrationObjectID_0484d089 UUID;
  p_Name_0484d089 VARCHAR(255);
  p_DisplayName_0484d089 VARCHAR(255);
  p_Description_0484d089 TEXT;
  p_Category_0484d089 VARCHAR(100);
  p_Type_0484d089 VARCHAR(100);
  p_Length_0484d089 INTEGER;
  p_Precision_0484d089 INTEGER;
  p_Scale_0484d089 INTEGER;
  p_AllowsNull_0484d089 BOOLEAN;
  p_DefaultValue_0484d089 VARCHAR(255);
  p_IsPrimaryKey_0484d089 BOOLEAN;
  p_IsUniqueKey_0484d089 BOOLEAN;
  p_IsReadOnly_0484d089 BOOLEAN;
  p_IsRequired_0484d089 BOOLEAN;
  p_RelatedIntegrationObjectID_0484d089 UUID;
  p_RelatedIntegrationObjectFieldName_0484d089 VARCHAR(255);
  p_Sequence_0484d089 INTEGER;
  p_Configuration_0484d089 TEXT;
  p_Status_0484d089 VARCHAR(25);
  p_IsCustom_0484d089 BOOLEAN;
  p_MetadataSource_0484d089 VARCHAR(20);
BEGIN
  p_ID_0484d089 := 'D981E1C0-7E07-4D99-A0C6-A88971CF7BBF';
  p_IntegrationObjectID_0484d089 := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_0484d089 := 'isElimination';
  p_DisplayName_0484d089 := 'Is Elimination';
  p_Description_0484d089 := 'Whether the level is an elimination entity.';
  p_Type_0484d089 := 'boolean';
  p_AllowsNull_0484d089 := TRUE;
  p_IsPrimaryKey_0484d089 := FALSE;
  p_IsUniqueKey_0484d089 := FALSE;
  p_IsReadOnly_0484d089 := TRUE;
  p_IsRequired_0484d089 := FALSE;
  p_Sequence_0484d089 := 6;
  p_Status_0484d089 := 'Active';
  p_IsCustom_0484d089 := FALSE;
  p_MetadataSource_0484d089 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_0484d089,
    'IntegrationObjectID', p_IntegrationObjectID_0484d089,
    'Name', p_Name_0484d089,
    'DisplayName', p_DisplayName_0484d089,
    'Description', p_Description_0484d089,
    'Category', p_Category_0484d089,
    'Type', p_Type_0484d089,
    'Length', p_Length_0484d089,
    'Precision', p_Precision_0484d089,
    'Scale', p_Scale_0484d089,
    'AllowsNull', p_AllowsNull_0484d089,
    'DefaultValue', p_DefaultValue_0484d089,
    'IsPrimaryKey', p_IsPrimaryKey_0484d089,
    'IsUniqueKey', p_IsUniqueKey_0484d089,
    'IsReadOnly', p_IsReadOnly_0484d089,
    'IsRequired', p_IsRequired_0484d089,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_0484d089,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_0484d089,
    'Sequence', p_Sequence_0484d089,
    'Configuration', p_Configuration_0484d089,
    'Status', p_Status_0484d089,
    'IsCustom', p_IsCustom_0484d089,
    'MetadataSource', p_MetadataSource_0484d089
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_0484d089, p_IntegrationObjectID := p_IntegrationObjectID_0484d089, p_Name := p_Name_0484d089, p_DisplayName := p_DisplayName_0484d089, p_Description := p_Description_0484d089, p_Category := p_Category_0484d089, p_Category_Clear := TRUE, p_Type := p_Type_0484d089, p_Length := p_Length_0484d089, p_Length_Clear := TRUE, p_Precision := p_Precision_0484d089, p_Precision_Clear := TRUE, p_Scale := p_Scale_0484d089, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_0484d089, p_DefaultValue := p_DefaultValue_0484d089, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_0484d089, p_IsUniqueKey := p_IsUniqueKey_0484d089, p_IsReadOnly := p_IsReadOnly_0484d089, p_IsRequired := p_IsRequired_0484d089, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_0484d089, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_0484d089, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_0484d089, p_Configuration := p_Configuration_0484d089, p_Configuration_Clear := TRUE, p_Status := p_Status_0484d089, p_IsCustom := p_IsCustom_0484d089, p_MetadataSource := p_MetadataSource_0484d089);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_701217d9 UUID;
  p_IntegrationObjectID_701217d9 UUID;
  p_Name_701217d9 VARCHAR(255);
  p_DisplayName_701217d9 VARCHAR(255);
  p_Description_701217d9 TEXT;
  p_Category_701217d9 VARCHAR(100);
  p_Type_701217d9 VARCHAR(100);
  p_Length_701217d9 INTEGER;
  p_Precision_701217d9 INTEGER;
  p_Scale_701217d9 INTEGER;
  p_AllowsNull_701217d9 BOOLEAN;
  p_DefaultValue_701217d9 VARCHAR(255);
  p_IsPrimaryKey_701217d9 BOOLEAN;
  p_IsUniqueKey_701217d9 BOOLEAN;
  p_IsReadOnly_701217d9 BOOLEAN;
  p_IsRequired_701217d9 BOOLEAN;
  p_RelatedIntegrationObjectID_701217d9 UUID;
  p_RelatedIntegrationObjectFieldName_701217d9 VARCHAR(255);
  p_Sequence_701217d9 INTEGER;
  p_Configuration_701217d9 TEXT;
  p_Status_701217d9 VARCHAR(25);
  p_IsCustom_701217d9 BOOLEAN;
  p_MetadataSource_701217d9 VARCHAR(20);
BEGIN
  p_ID_701217d9 := '5469E210-61A3-4AFF-BF66-FC42ED6C1CFB';
  p_IntegrationObjectID_701217d9 := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_701217d9 := 'isLinked';
  p_DisplayName_701217d9 := 'Is Linked';
  p_Description_701217d9 := 'Whether the level is linked across models.';
  p_Type_701217d9 := 'boolean';
  p_AllowsNull_701217d9 := TRUE;
  p_IsPrimaryKey_701217d9 := FALSE;
  p_IsUniqueKey_701217d9 := FALSE;
  p_IsReadOnly_701217d9 := TRUE;
  p_IsRequired_701217d9 := FALSE;
  p_Sequence_701217d9 := 7;
  p_Status_701217d9 := 'Active';
  p_IsCustom_701217d9 := FALSE;
  p_MetadataSource_701217d9 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_701217d9,
    'IntegrationObjectID', p_IntegrationObjectID_701217d9,
    'Name', p_Name_701217d9,
    'DisplayName', p_DisplayName_701217d9,
    'Description', p_Description_701217d9,
    'Category', p_Category_701217d9,
    'Type', p_Type_701217d9,
    'Length', p_Length_701217d9,
    'Precision', p_Precision_701217d9,
    'Scale', p_Scale_701217d9,
    'AllowsNull', p_AllowsNull_701217d9,
    'DefaultValue', p_DefaultValue_701217d9,
    'IsPrimaryKey', p_IsPrimaryKey_701217d9,
    'IsUniqueKey', p_IsUniqueKey_701217d9,
    'IsReadOnly', p_IsReadOnly_701217d9,
    'IsRequired', p_IsRequired_701217d9,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_701217d9,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_701217d9,
    'Sequence', p_Sequence_701217d9,
    'Configuration', p_Configuration_701217d9,
    'Status', p_Status_701217d9,
    'IsCustom', p_IsCustom_701217d9,
    'MetadataSource', p_MetadataSource_701217d9
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_701217d9, p_IntegrationObjectID := p_IntegrationObjectID_701217d9, p_Name := p_Name_701217d9, p_DisplayName := p_DisplayName_701217d9, p_Description := p_Description_701217d9, p_Category := p_Category_701217d9, p_Category_Clear := TRUE, p_Type := p_Type_701217d9, p_Length := p_Length_701217d9, p_Length_Clear := TRUE, p_Precision := p_Precision_701217d9, p_Precision_Clear := TRUE, p_Scale := p_Scale_701217d9, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_701217d9, p_DefaultValue := p_DefaultValue_701217d9, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_701217d9, p_IsUniqueKey := p_IsUniqueKey_701217d9, p_IsReadOnly := p_IsReadOnly_701217d9, p_IsRequired := p_IsRequired_701217d9, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_701217d9, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_701217d9, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_701217d9, p_Configuration := p_Configuration_701217d9, p_Configuration_Clear := TRUE, p_Status := p_Status_701217d9, p_IsCustom := p_IsCustom_701217d9, p_MetadataSource := p_MetadataSource_701217d9);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e540c9f7 UUID;
  p_IntegrationObjectID_e540c9f7 UUID;
  p_Name_e540c9f7 VARCHAR(255);
  p_DisplayName_e540c9f7 VARCHAR(255);
  p_Description_e540c9f7 TEXT;
  p_Category_e540c9f7 VARCHAR(100);
  p_Type_e540c9f7 VARCHAR(100);
  p_Length_e540c9f7 INTEGER;
  p_Precision_e540c9f7 INTEGER;
  p_Scale_e540c9f7 INTEGER;
  p_AllowsNull_e540c9f7 BOOLEAN;
  p_DefaultValue_e540c9f7 VARCHAR(255);
  p_IsPrimaryKey_e540c9f7 BOOLEAN;
  p_IsUniqueKey_e540c9f7 BOOLEAN;
  p_IsReadOnly_e540c9f7 BOOLEAN;
  p_IsRequired_e540c9f7 BOOLEAN;
  p_RelatedIntegrationObjectID_e540c9f7 UUID;
  p_RelatedIntegrationObjectFieldName_e540c9f7 VARCHAR(255);
  p_Sequence_e540c9f7 INTEGER;
  p_Configuration_e540c9f7 TEXT;
  p_Status_e540c9f7 VARCHAR(25);
  p_IsCustom_e540c9f7 BOOLEAN;
  p_MetadataSource_e540c9f7 VARCHAR(20);
BEGIN
  p_ID_e540c9f7 := '17048E5A-CDA2-4739-A862-1B170E3E3319';
  p_IntegrationObjectID_e540c9f7 := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_Name_e540c9f7 := 'hasChildren';
  p_DisplayName_e540c9f7 := 'Has Children';
  p_Description_e540c9f7 := 'Whether the level has child organization nodes.';
  p_Type_e540c9f7 := 'boolean';
  p_AllowsNull_e540c9f7 := TRUE;
  p_IsPrimaryKey_e540c9f7 := FALSE;
  p_IsUniqueKey_e540c9f7 := FALSE;
  p_IsReadOnly_e540c9f7 := TRUE;
  p_IsRequired_e540c9f7 := FALSE;
  p_Sequence_e540c9f7 := 8;
  p_Status_e540c9f7 := 'Active';
  p_IsCustom_e540c9f7 := FALSE;
  p_MetadataSource_e540c9f7 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e540c9f7,
    'IntegrationObjectID', p_IntegrationObjectID_e540c9f7,
    'Name', p_Name_e540c9f7,
    'DisplayName', p_DisplayName_e540c9f7,
    'Description', p_Description_e540c9f7,
    'Category', p_Category_e540c9f7,
    'Type', p_Type_e540c9f7,
    'Length', p_Length_e540c9f7,
    'Precision', p_Precision_e540c9f7,
    'Scale', p_Scale_e540c9f7,
    'AllowsNull', p_AllowsNull_e540c9f7,
    'DefaultValue', p_DefaultValue_e540c9f7,
    'IsPrimaryKey', p_IsPrimaryKey_e540c9f7,
    'IsUniqueKey', p_IsUniqueKey_e540c9f7,
    'IsReadOnly', p_IsReadOnly_e540c9f7,
    'IsRequired', p_IsRequired_e540c9f7,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e540c9f7,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e540c9f7,
    'Sequence', p_Sequence_e540c9f7,
    'Configuration', p_Configuration_e540c9f7,
    'Status', p_Status_e540c9f7,
    'IsCustom', p_IsCustom_e540c9f7,
    'MetadataSource', p_MetadataSource_e540c9f7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e540c9f7, p_IntegrationObjectID := p_IntegrationObjectID_e540c9f7, p_Name := p_Name_e540c9f7, p_DisplayName := p_DisplayName_e540c9f7, p_Description := p_Description_e540c9f7, p_Category := p_Category_e540c9f7, p_Category_Clear := TRUE, p_Type := p_Type_e540c9f7, p_Length := p_Length_e540c9f7, p_Length_Clear := TRUE, p_Precision := p_Precision_e540c9f7, p_Precision_Clear := TRUE, p_Scale := p_Scale_e540c9f7, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e540c9f7, p_DefaultValue := p_DefaultValue_e540c9f7, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e540c9f7, p_IsUniqueKey := p_IsUniqueKey_e540c9f7, p_IsReadOnly := p_IsReadOnly_e540c9f7, p_IsRequired := p_IsRequired_e540c9f7, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e540c9f7, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e540c9f7, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e540c9f7, p_Configuration := p_Configuration_e540c9f7, p_Configuration_Clear := TRUE, p_Status := p_Status_e540c9f7, p_IsCustom := p_IsCustom_e540c9f7, p_MetadataSource := p_MetadataSource_e540c9f7);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5f65aca7 UUID;
  p_IntegrationObjectID_5f65aca7 UUID;
  p_Name_5f65aca7 VARCHAR(255);
  p_DisplayName_5f65aca7 VARCHAR(255);
  p_Description_5f65aca7 TEXT;
  p_Category_5f65aca7 VARCHAR(100);
  p_Type_5f65aca7 VARCHAR(100);
  p_Length_5f65aca7 INTEGER;
  p_Precision_5f65aca7 INTEGER;
  p_Scale_5f65aca7 INTEGER;
  p_AllowsNull_5f65aca7 BOOLEAN;
  p_DefaultValue_5f65aca7 VARCHAR(255);
  p_IsPrimaryKey_5f65aca7 BOOLEAN;
  p_IsUniqueKey_5f65aca7 BOOLEAN;
  p_IsReadOnly_5f65aca7 BOOLEAN;
  p_IsRequired_5f65aca7 BOOLEAN;
  p_RelatedIntegrationObjectID_5f65aca7 UUID;
  p_RelatedIntegrationObjectFieldName_5f65aca7 VARCHAR(255);
  p_Sequence_5f65aca7 INTEGER;
  p_Configuration_5f65aca7 TEXT;
  p_Status_5f65aca7 VARCHAR(25);
  p_IsCustom_5f65aca7 BOOLEAN;
  p_MetadataSource_5f65aca7 VARCHAR(20);
BEGIN
  p_ID_5f65aca7 := '3D249ADE-AFF2-4587-9B97-BACB951FB650';
  p_IntegrationObjectID_5f65aca7 := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_Name_5f65aca7 := 'id';
  p_DisplayName_5f65aca7 := 'ID';
  p_Description_5f65aca7 := 'Composite key levelId|attributeId|valueId.';
  p_Type_5f65aca7 := 'TEXT';
  p_Length_5f65aca7 := 255;
  p_AllowsNull_5f65aca7 := FALSE;
  p_IsPrimaryKey_5f65aca7 := TRUE;
  p_IsUniqueKey_5f65aca7 := TRUE;
  p_IsReadOnly_5f65aca7 := TRUE;
  p_IsRequired_5f65aca7 := TRUE;
  p_Sequence_5f65aca7 := 1;
  p_Status_5f65aca7 := 'Active';
  p_IsCustom_5f65aca7 := FALSE;
  p_MetadataSource_5f65aca7 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5f65aca7,
    'IntegrationObjectID', p_IntegrationObjectID_5f65aca7,
    'Name', p_Name_5f65aca7,
    'DisplayName', p_DisplayName_5f65aca7,
    'Description', p_Description_5f65aca7,
    'Category', p_Category_5f65aca7,
    'Type', p_Type_5f65aca7,
    'Length', p_Length_5f65aca7,
    'Precision', p_Precision_5f65aca7,
    'Scale', p_Scale_5f65aca7,
    'AllowsNull', p_AllowsNull_5f65aca7,
    'DefaultValue', p_DefaultValue_5f65aca7,
    'IsPrimaryKey', p_IsPrimaryKey_5f65aca7,
    'IsUniqueKey', p_IsUniqueKey_5f65aca7,
    'IsReadOnly', p_IsReadOnly_5f65aca7,
    'IsRequired', p_IsRequired_5f65aca7,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5f65aca7,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5f65aca7,
    'Sequence', p_Sequence_5f65aca7,
    'Configuration', p_Configuration_5f65aca7,
    'Status', p_Status_5f65aca7,
    'IsCustom', p_IsCustom_5f65aca7,
    'MetadataSource', p_MetadataSource_5f65aca7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5f65aca7, p_IntegrationObjectID := p_IntegrationObjectID_5f65aca7, p_Name := p_Name_5f65aca7, p_DisplayName := p_DisplayName_5f65aca7, p_Description := p_Description_5f65aca7, p_Category := p_Category_5f65aca7, p_Category_Clear := TRUE, p_Type := p_Type_5f65aca7, p_Length := p_Length_5f65aca7, p_Precision := p_Precision_5f65aca7, p_Precision_Clear := TRUE, p_Scale := p_Scale_5f65aca7, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5f65aca7, p_DefaultValue := p_DefaultValue_5f65aca7, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5f65aca7, p_IsUniqueKey := p_IsUniqueKey_5f65aca7, p_IsReadOnly := p_IsReadOnly_5f65aca7, p_IsRequired := p_IsRequired_5f65aca7, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5f65aca7, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5f65aca7, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5f65aca7, p_Configuration := p_Configuration_5f65aca7, p_Configuration_Clear := TRUE, p_Status := p_Status_5f65aca7, p_IsCustom := p_IsCustom_5f65aca7, p_MetadataSource := p_MetadataSource_5f65aca7);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_03ecc093 UUID;
  p_IntegrationObjectID_03ecc093 UUID;
  p_Name_03ecc093 VARCHAR(255);
  p_DisplayName_03ecc093 VARCHAR(255);
  p_Description_03ecc093 TEXT;
  p_Category_03ecc093 VARCHAR(100);
  p_Type_03ecc093 VARCHAR(100);
  p_Length_03ecc093 INTEGER;
  p_Precision_03ecc093 INTEGER;
  p_Scale_03ecc093 INTEGER;
  p_AllowsNull_03ecc093 BOOLEAN;
  p_DefaultValue_03ecc093 VARCHAR(255);
  p_IsPrimaryKey_03ecc093 BOOLEAN;
  p_IsUniqueKey_03ecc093 BOOLEAN;
  p_IsReadOnly_03ecc093 BOOLEAN;
  p_IsRequired_03ecc093 BOOLEAN;
  p_RelatedIntegrationObjectID_03ecc093 UUID;
  p_RelatedIntegrationObjectFieldName_03ecc093 VARCHAR(255);
  p_Sequence_03ecc093 INTEGER;
  p_Configuration_03ecc093 TEXT;
  p_Status_03ecc093 VARCHAR(25);
  p_IsCustom_03ecc093 BOOLEAN;
  p_MetadataSource_03ecc093 VARCHAR(20);
BEGIN
  p_ID_03ecc093 := 'FEAA5947-9A19-4671-BF8A-B562CE46FF62';
  p_IntegrationObjectID_03ecc093 := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_Name_03ecc093 := 'levelId';
  p_DisplayName_03ecc093 := 'Level ID';
  p_Description_03ecc093 := 'ID of the organizational level.';
  p_Type_03ecc093 := 'TEXT';
  p_Length_03ecc093 := 64;
  p_AllowsNull_03ecc093 := TRUE;
  p_IsPrimaryKey_03ecc093 := FALSE;
  p_IsUniqueKey_03ecc093 := FALSE;
  p_IsReadOnly_03ecc093 := TRUE;
  p_IsRequired_03ecc093 := FALSE;
  p_RelatedIntegrationObjectID_03ecc093 := 'D075B186-58C2-4A12-AC64-FCDB0C9307C8';
  p_RelatedIntegrationObjectFieldName_03ecc093 := 'id';
  p_Sequence_03ecc093 := 2;
  p_Status_03ecc093 := 'Active';
  p_IsCustom_03ecc093 := FALSE;
  p_MetadataSource_03ecc093 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_03ecc093,
    'IntegrationObjectID', p_IntegrationObjectID_03ecc093,
    'Name', p_Name_03ecc093,
    'DisplayName', p_DisplayName_03ecc093,
    'Description', p_Description_03ecc093,
    'Category', p_Category_03ecc093,
    'Type', p_Type_03ecc093,
    'Length', p_Length_03ecc093,
    'Precision', p_Precision_03ecc093,
    'Scale', p_Scale_03ecc093,
    'AllowsNull', p_AllowsNull_03ecc093,
    'DefaultValue', p_DefaultValue_03ecc093,
    'IsPrimaryKey', p_IsPrimaryKey_03ecc093,
    'IsUniqueKey', p_IsUniqueKey_03ecc093,
    'IsReadOnly', p_IsReadOnly_03ecc093,
    'IsRequired', p_IsRequired_03ecc093,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_03ecc093,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_03ecc093,
    'Sequence', p_Sequence_03ecc093,
    'Configuration', p_Configuration_03ecc093,
    'Status', p_Status_03ecc093,
    'IsCustom', p_IsCustom_03ecc093,
    'MetadataSource', p_MetadataSource_03ecc093
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_03ecc093, p_IntegrationObjectID := p_IntegrationObjectID_03ecc093, p_Name := p_Name_03ecc093, p_DisplayName := p_DisplayName_03ecc093, p_Description := p_Description_03ecc093, p_Category := p_Category_03ecc093, p_Category_Clear := TRUE, p_Type := p_Type_03ecc093, p_Length := p_Length_03ecc093, p_Precision := p_Precision_03ecc093, p_Precision_Clear := TRUE, p_Scale := p_Scale_03ecc093, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_03ecc093, p_DefaultValue := p_DefaultValue_03ecc093, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_03ecc093, p_IsUniqueKey := p_IsUniqueKey_03ecc093, p_IsReadOnly := p_IsReadOnly_03ecc093, p_IsRequired := p_IsRequired_03ecc093, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_03ecc093, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_03ecc093, p_Sequence := p_Sequence_03ecc093, p_Configuration := p_Configuration_03ecc093, p_Configuration_Clear := TRUE, p_Status := p_Status_03ecc093, p_IsCustom := p_IsCustom_03ecc093, p_MetadataSource := p_MetadataSource_03ecc093);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_0041e990 UUID;
  p_IntegrationObjectID_0041e990 UUID;
  p_Name_0041e990 VARCHAR(255);
  p_DisplayName_0041e990 VARCHAR(255);
  p_Description_0041e990 TEXT;
  p_Category_0041e990 VARCHAR(100);
  p_Type_0041e990 VARCHAR(100);
  p_Length_0041e990 INTEGER;
  p_Precision_0041e990 INTEGER;
  p_Scale_0041e990 INTEGER;
  p_AllowsNull_0041e990 BOOLEAN;
  p_DefaultValue_0041e990 VARCHAR(255);
  p_IsPrimaryKey_0041e990 BOOLEAN;
  p_IsUniqueKey_0041e990 BOOLEAN;
  p_IsReadOnly_0041e990 BOOLEAN;
  p_IsRequired_0041e990 BOOLEAN;
  p_RelatedIntegrationObjectID_0041e990 UUID;
  p_RelatedIntegrationObjectFieldName_0041e990 VARCHAR(255);
  p_Sequence_0041e990 INTEGER;
  p_Configuration_0041e990 TEXT;
  p_Status_0041e990 VARCHAR(25);
  p_IsCustom_0041e990 BOOLEAN;
  p_MetadataSource_0041e990 VARCHAR(20);
BEGIN
  p_ID_0041e990 := '40524144-7217-4989-AE9F-1966E5A945AA';
  p_IntegrationObjectID_0041e990 := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_Name_0041e990 := 'attributeId';
  p_DisplayName_0041e990 := 'Attribute ID';
  p_Description_0041e990 := 'ID of the assigned attribute definition.';
  p_Type_0041e990 := 'TEXT';
  p_Length_0041e990 := 64;
  p_AllowsNull_0041e990 := TRUE;
  p_IsPrimaryKey_0041e990 := FALSE;
  p_IsUniqueKey_0041e990 := FALSE;
  p_IsReadOnly_0041e990 := TRUE;
  p_IsRequired_0041e990 := FALSE;
  p_RelatedIntegrationObjectID_0041e990 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_RelatedIntegrationObjectFieldName_0041e990 := 'id';
  p_Sequence_0041e990 := 3;
  p_Status_0041e990 := 'Active';
  p_IsCustom_0041e990 := FALSE;
  p_MetadataSource_0041e990 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_0041e990,
    'IntegrationObjectID', p_IntegrationObjectID_0041e990,
    'Name', p_Name_0041e990,
    'DisplayName', p_DisplayName_0041e990,
    'Description', p_Description_0041e990,
    'Category', p_Category_0041e990,
    'Type', p_Type_0041e990,
    'Length', p_Length_0041e990,
    'Precision', p_Precision_0041e990,
    'Scale', p_Scale_0041e990,
    'AllowsNull', p_AllowsNull_0041e990,
    'DefaultValue', p_DefaultValue_0041e990,
    'IsPrimaryKey', p_IsPrimaryKey_0041e990,
    'IsUniqueKey', p_IsUniqueKey_0041e990,
    'IsReadOnly', p_IsReadOnly_0041e990,
    'IsRequired', p_IsRequired_0041e990,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_0041e990,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_0041e990,
    'Sequence', p_Sequence_0041e990,
    'Configuration', p_Configuration_0041e990,
    'Status', p_Status_0041e990,
    'IsCustom', p_IsCustom_0041e990,
    'MetadataSource', p_MetadataSource_0041e990
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_0041e990, p_IntegrationObjectID := p_IntegrationObjectID_0041e990, p_Name := p_Name_0041e990, p_DisplayName := p_DisplayName_0041e990, p_Description := p_Description_0041e990, p_Category := p_Category_0041e990, p_Category_Clear := TRUE, p_Type := p_Type_0041e990, p_Length := p_Length_0041e990, p_Precision := p_Precision_0041e990, p_Precision_Clear := TRUE, p_Scale := p_Scale_0041e990, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_0041e990, p_DefaultValue := p_DefaultValue_0041e990, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_0041e990, p_IsUniqueKey := p_IsUniqueKey_0041e990, p_IsReadOnly := p_IsReadOnly_0041e990, p_IsRequired := p_IsRequired_0041e990, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_0041e990, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_0041e990, p_Sequence := p_Sequence_0041e990, p_Configuration := p_Configuration_0041e990, p_Configuration_Clear := TRUE, p_Status := p_Status_0041e990, p_IsCustom := p_IsCustom_0041e990, p_MetadataSource := p_MetadataSource_0041e990);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e633a539 UUID;
  p_IntegrationObjectID_e633a539 UUID;
  p_Name_e633a539 VARCHAR(255);
  p_DisplayName_e633a539 VARCHAR(255);
  p_Description_e633a539 TEXT;
  p_Category_e633a539 VARCHAR(100);
  p_Type_e633a539 VARCHAR(100);
  p_Length_e633a539 INTEGER;
  p_Precision_e633a539 INTEGER;
  p_Scale_e633a539 INTEGER;
  p_AllowsNull_e633a539 BOOLEAN;
  p_DefaultValue_e633a539 VARCHAR(255);
  p_IsPrimaryKey_e633a539 BOOLEAN;
  p_IsUniqueKey_e633a539 BOOLEAN;
  p_IsReadOnly_e633a539 BOOLEAN;
  p_IsRequired_e633a539 BOOLEAN;
  p_RelatedIntegrationObjectID_e633a539 UUID;
  p_RelatedIntegrationObjectFieldName_e633a539 VARCHAR(255);
  p_Sequence_e633a539 INTEGER;
  p_Configuration_e633a539 TEXT;
  p_Status_e633a539 VARCHAR(25);
  p_IsCustom_e633a539 BOOLEAN;
  p_MetadataSource_e633a539 VARCHAR(20);
BEGIN
  p_ID_e633a539 := '477675ED-50C1-404C-A218-A29F9B996CD1';
  p_IntegrationObjectID_e633a539 := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_Name_e633a539 := 'name';
  p_DisplayName_e633a539 := 'Attribute Name';
  p_Description_e633a539 := 'Display name of the assigned attribute.';
  p_Type_e633a539 := 'TEXT';
  p_Length_e633a539 := 255;
  p_AllowsNull_e633a539 := TRUE;
  p_IsPrimaryKey_e633a539 := FALSE;
  p_IsUniqueKey_e633a539 := FALSE;
  p_IsReadOnly_e633a539 := TRUE;
  p_IsRequired_e633a539 := FALSE;
  p_Sequence_e633a539 := 4;
  p_Status_e633a539 := 'Active';
  p_IsCustom_e633a539 := FALSE;
  p_MetadataSource_e633a539 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e633a539,
    'IntegrationObjectID', p_IntegrationObjectID_e633a539,
    'Name', p_Name_e633a539,
    'DisplayName', p_DisplayName_e633a539,
    'Description', p_Description_e633a539,
    'Category', p_Category_e633a539,
    'Type', p_Type_e633a539,
    'Length', p_Length_e633a539,
    'Precision', p_Precision_e633a539,
    'Scale', p_Scale_e633a539,
    'AllowsNull', p_AllowsNull_e633a539,
    'DefaultValue', p_DefaultValue_e633a539,
    'IsPrimaryKey', p_IsPrimaryKey_e633a539,
    'IsUniqueKey', p_IsUniqueKey_e633a539,
    'IsReadOnly', p_IsReadOnly_e633a539,
    'IsRequired', p_IsRequired_e633a539,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e633a539,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e633a539,
    'Sequence', p_Sequence_e633a539,
    'Configuration', p_Configuration_e633a539,
    'Status', p_Status_e633a539,
    'IsCustom', p_IsCustom_e633a539,
    'MetadataSource', p_MetadataSource_e633a539
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e633a539, p_IntegrationObjectID := p_IntegrationObjectID_e633a539, p_Name := p_Name_e633a539, p_DisplayName := p_DisplayName_e633a539, p_Description := p_Description_e633a539, p_Category := p_Category_e633a539, p_Category_Clear := TRUE, p_Type := p_Type_e633a539, p_Length := p_Length_e633a539, p_Precision := p_Precision_e633a539, p_Precision_Clear := TRUE, p_Scale := p_Scale_e633a539, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e633a539, p_DefaultValue := p_DefaultValue_e633a539, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e633a539, p_IsUniqueKey := p_IsUniqueKey_e633a539, p_IsReadOnly := p_IsReadOnly_e633a539, p_IsRequired := p_IsRequired_e633a539, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e633a539, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e633a539, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e633a539, p_Configuration := p_Configuration_e633a539, p_Configuration_Clear := TRUE, p_Status := p_Status_e633a539, p_IsCustom := p_IsCustom_e633a539, p_MetadataSource := p_MetadataSource_e633a539);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_6c49e3f5 UUID;
  p_IntegrationObjectID_6c49e3f5 UUID;
  p_Name_6c49e3f5 VARCHAR(255);
  p_DisplayName_6c49e3f5 VARCHAR(255);
  p_Description_6c49e3f5 TEXT;
  p_Category_6c49e3f5 VARCHAR(100);
  p_Type_6c49e3f5 VARCHAR(100);
  p_Length_6c49e3f5 INTEGER;
  p_Precision_6c49e3f5 INTEGER;
  p_Scale_6c49e3f5 INTEGER;
  p_AllowsNull_6c49e3f5 BOOLEAN;
  p_DefaultValue_6c49e3f5 VARCHAR(255);
  p_IsPrimaryKey_6c49e3f5 BOOLEAN;
  p_IsUniqueKey_6c49e3f5 BOOLEAN;
  p_IsReadOnly_6c49e3f5 BOOLEAN;
  p_IsRequired_6c49e3f5 BOOLEAN;
  p_RelatedIntegrationObjectID_6c49e3f5 UUID;
  p_RelatedIntegrationObjectFieldName_6c49e3f5 VARCHAR(255);
  p_Sequence_6c49e3f5 INTEGER;
  p_Configuration_6c49e3f5 TEXT;
  p_Status_6c49e3f5 VARCHAR(25);
  p_IsCustom_6c49e3f5 BOOLEAN;
  p_MetadataSource_6c49e3f5 VARCHAR(20);
BEGIN
  p_ID_6c49e3f5 := '61158EE7-FD7A-4809-90A1-BB54FC7DCF76';
  p_IntegrationObjectID_6c49e3f5 := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_Name_6c49e3f5 := 'valueId';
  p_DisplayName_6c49e3f5 := 'Value ID';
  p_Description_6c49e3f5 := 'ID of the assigned attribute value.';
  p_Type_6c49e3f5 := 'TEXT';
  p_Length_6c49e3f5 := 64;
  p_AllowsNull_6c49e3f5 := TRUE;
  p_IsPrimaryKey_6c49e3f5 := FALSE;
  p_IsUniqueKey_6c49e3f5 := FALSE;
  p_IsReadOnly_6c49e3f5 := TRUE;
  p_IsRequired_6c49e3f5 := FALSE;
  p_RelatedIntegrationObjectID_6c49e3f5 := 'BDB51AB5-584F-4BEF-8D2F-482B87477986';
  p_RelatedIntegrationObjectFieldName_6c49e3f5 := 'id';
  p_Sequence_6c49e3f5 := 5;
  p_Status_6c49e3f5 := 'Active';
  p_IsCustom_6c49e3f5 := FALSE;
  p_MetadataSource_6c49e3f5 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_6c49e3f5,
    'IntegrationObjectID', p_IntegrationObjectID_6c49e3f5,
    'Name', p_Name_6c49e3f5,
    'DisplayName', p_DisplayName_6c49e3f5,
    'Description', p_Description_6c49e3f5,
    'Category', p_Category_6c49e3f5,
    'Type', p_Type_6c49e3f5,
    'Length', p_Length_6c49e3f5,
    'Precision', p_Precision_6c49e3f5,
    'Scale', p_Scale_6c49e3f5,
    'AllowsNull', p_AllowsNull_6c49e3f5,
    'DefaultValue', p_DefaultValue_6c49e3f5,
    'IsPrimaryKey', p_IsPrimaryKey_6c49e3f5,
    'IsUniqueKey', p_IsUniqueKey_6c49e3f5,
    'IsReadOnly', p_IsReadOnly_6c49e3f5,
    'IsRequired', p_IsRequired_6c49e3f5,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_6c49e3f5,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_6c49e3f5,
    'Sequence', p_Sequence_6c49e3f5,
    'Configuration', p_Configuration_6c49e3f5,
    'Status', p_Status_6c49e3f5,
    'IsCustom', p_IsCustom_6c49e3f5,
    'MetadataSource', p_MetadataSource_6c49e3f5
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_6c49e3f5, p_IntegrationObjectID := p_IntegrationObjectID_6c49e3f5, p_Name := p_Name_6c49e3f5, p_DisplayName := p_DisplayName_6c49e3f5, p_Description := p_Description_6c49e3f5, p_Category := p_Category_6c49e3f5, p_Category_Clear := TRUE, p_Type := p_Type_6c49e3f5, p_Length := p_Length_6c49e3f5, p_Precision := p_Precision_6c49e3f5, p_Precision_Clear := TRUE, p_Scale := p_Scale_6c49e3f5, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_6c49e3f5, p_DefaultValue := p_DefaultValue_6c49e3f5, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_6c49e3f5, p_IsUniqueKey := p_IsUniqueKey_6c49e3f5, p_IsReadOnly := p_IsReadOnly_6c49e3f5, p_IsRequired := p_IsRequired_6c49e3f5, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_6c49e3f5, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_6c49e3f5, p_Sequence := p_Sequence_6c49e3f5, p_Configuration := p_Configuration_6c49e3f5, p_Configuration_Clear := TRUE, p_Status := p_Status_6c49e3f5, p_IsCustom := p_IsCustom_6c49e3f5, p_MetadataSource := p_MetadataSource_6c49e3f5);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_4fe37e89 UUID;
  p_IntegrationObjectID_4fe37e89 UUID;
  p_Name_4fe37e89 VARCHAR(255);
  p_DisplayName_4fe37e89 VARCHAR(255);
  p_Description_4fe37e89 TEXT;
  p_Category_4fe37e89 VARCHAR(100);
  p_Type_4fe37e89 VARCHAR(100);
  p_Length_4fe37e89 INTEGER;
  p_Precision_4fe37e89 INTEGER;
  p_Scale_4fe37e89 INTEGER;
  p_AllowsNull_4fe37e89 BOOLEAN;
  p_DefaultValue_4fe37e89 VARCHAR(255);
  p_IsPrimaryKey_4fe37e89 BOOLEAN;
  p_IsUniqueKey_4fe37e89 BOOLEAN;
  p_IsReadOnly_4fe37e89 BOOLEAN;
  p_IsRequired_4fe37e89 BOOLEAN;
  p_RelatedIntegrationObjectID_4fe37e89 UUID;
  p_RelatedIntegrationObjectFieldName_4fe37e89 VARCHAR(255);
  p_Sequence_4fe37e89 INTEGER;
  p_Configuration_4fe37e89 TEXT;
  p_Status_4fe37e89 VARCHAR(25);
  p_IsCustom_4fe37e89 BOOLEAN;
  p_MetadataSource_4fe37e89 VARCHAR(20);
BEGIN
  p_ID_4fe37e89 := 'CE9D26F4-3AED-4A30-864E-8D71E290FE0C';
  p_IntegrationObjectID_4fe37e89 := '5DB020C1-CA2D-4024-A980-5AB8F469E12F';
  p_Name_4fe37e89 := 'value';
  p_DisplayName_4fe37e89 := 'Value';
  p_Description_4fe37e89 := 'Display value assigned to the level.';
  p_Type_4fe37e89 := 'TEXT';
  p_Length_4fe37e89 := 255;
  p_AllowsNull_4fe37e89 := TRUE;
  p_IsPrimaryKey_4fe37e89 := FALSE;
  p_IsUniqueKey_4fe37e89 := FALSE;
  p_IsReadOnly_4fe37e89 := TRUE;
  p_IsRequired_4fe37e89 := FALSE;
  p_Sequence_4fe37e89 := 6;
  p_Status_4fe37e89 := 'Active';
  p_IsCustom_4fe37e89 := FALSE;
  p_MetadataSource_4fe37e89 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_4fe37e89,
    'IntegrationObjectID', p_IntegrationObjectID_4fe37e89,
    'Name', p_Name_4fe37e89,
    'DisplayName', p_DisplayName_4fe37e89,
    'Description', p_Description_4fe37e89,
    'Category', p_Category_4fe37e89,
    'Type', p_Type_4fe37e89,
    'Length', p_Length_4fe37e89,
    'Precision', p_Precision_4fe37e89,
    'Scale', p_Scale_4fe37e89,
    'AllowsNull', p_AllowsNull_4fe37e89,
    'DefaultValue', p_DefaultValue_4fe37e89,
    'IsPrimaryKey', p_IsPrimaryKey_4fe37e89,
    'IsUniqueKey', p_IsUniqueKey_4fe37e89,
    'IsReadOnly', p_IsReadOnly_4fe37e89,
    'IsRequired', p_IsRequired_4fe37e89,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_4fe37e89,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_4fe37e89,
    'Sequence', p_Sequence_4fe37e89,
    'Configuration', p_Configuration_4fe37e89,
    'Status', p_Status_4fe37e89,
    'IsCustom', p_IsCustom_4fe37e89,
    'MetadataSource', p_MetadataSource_4fe37e89
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_4fe37e89, p_IntegrationObjectID := p_IntegrationObjectID_4fe37e89, p_Name := p_Name_4fe37e89, p_DisplayName := p_DisplayName_4fe37e89, p_Description := p_Description_4fe37e89, p_Category := p_Category_4fe37e89, p_Category_Clear := TRUE, p_Type := p_Type_4fe37e89, p_Length := p_Length_4fe37e89, p_Precision := p_Precision_4fe37e89, p_Precision_Clear := TRUE, p_Scale := p_Scale_4fe37e89, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_4fe37e89, p_DefaultValue := p_DefaultValue_4fe37e89, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_4fe37e89, p_IsUniqueKey := p_IsUniqueKey_4fe37e89, p_IsReadOnly := p_IsReadOnly_4fe37e89, p_IsRequired := p_IsRequired_4fe37e89, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_4fe37e89, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_4fe37e89, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_4fe37e89, p_Configuration := p_Configuration_4fe37e89, p_Configuration_Clear := TRUE, p_Status := p_Status_4fe37e89, p_IsCustom := p_IsCustom_4fe37e89, p_MetadataSource := p_MetadataSource_4fe37e89);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_15dc5c91 UUID;
  p_IntegrationObjectID_15dc5c91 UUID;
  p_Name_15dc5c91 VARCHAR(255);
  p_DisplayName_15dc5c91 VARCHAR(255);
  p_Description_15dc5c91 TEXT;
  p_Category_15dc5c91 VARCHAR(100);
  p_Type_15dc5c91 VARCHAR(100);
  p_Length_15dc5c91 INTEGER;
  p_Precision_15dc5c91 INTEGER;
  p_Scale_15dc5c91 INTEGER;
  p_AllowsNull_15dc5c91 BOOLEAN;
  p_DefaultValue_15dc5c91 VARCHAR(255);
  p_IsPrimaryKey_15dc5c91 BOOLEAN;
  p_IsUniqueKey_15dc5c91 BOOLEAN;
  p_IsReadOnly_15dc5c91 BOOLEAN;
  p_IsRequired_15dc5c91 BOOLEAN;
  p_RelatedIntegrationObjectID_15dc5c91 UUID;
  p_RelatedIntegrationObjectFieldName_15dc5c91 VARCHAR(255);
  p_Sequence_15dc5c91 INTEGER;
  p_Configuration_15dc5c91 TEXT;
  p_Status_15dc5c91 VARCHAR(25);
  p_IsCustom_15dc5c91 BOOLEAN;
  p_MetadataSource_15dc5c91 VARCHAR(20);
BEGIN
  p_ID_15dc5c91 := '4C73105D-FEBE-4F99-853F-D4486CB66309';
  p_IntegrationObjectID_15dc5c91 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_15dc5c91 := 'id';
  p_DisplayName_15dc5c91 := 'ID';
  p_Description_15dc5c91 := 'Internal Adaptive dimension ID.';
  p_Type_15dc5c91 := 'TEXT';
  p_Length_15dc5c91 := 64;
  p_AllowsNull_15dc5c91 := FALSE;
  p_IsPrimaryKey_15dc5c91 := TRUE;
  p_IsUniqueKey_15dc5c91 := TRUE;
  p_IsReadOnly_15dc5c91 := TRUE;
  p_IsRequired_15dc5c91 := TRUE;
  p_Sequence_15dc5c91 := 1;
  p_Status_15dc5c91 := 'Active';
  p_IsCustom_15dc5c91 := FALSE;
  p_MetadataSource_15dc5c91 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_15dc5c91,
    'IntegrationObjectID', p_IntegrationObjectID_15dc5c91,
    'Name', p_Name_15dc5c91,
    'DisplayName', p_DisplayName_15dc5c91,
    'Description', p_Description_15dc5c91,
    'Category', p_Category_15dc5c91,
    'Type', p_Type_15dc5c91,
    'Length', p_Length_15dc5c91,
    'Precision', p_Precision_15dc5c91,
    'Scale', p_Scale_15dc5c91,
    'AllowsNull', p_AllowsNull_15dc5c91,
    'DefaultValue', p_DefaultValue_15dc5c91,
    'IsPrimaryKey', p_IsPrimaryKey_15dc5c91,
    'IsUniqueKey', p_IsUniqueKey_15dc5c91,
    'IsReadOnly', p_IsReadOnly_15dc5c91,
    'IsRequired', p_IsRequired_15dc5c91,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_15dc5c91,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_15dc5c91,
    'Sequence', p_Sequence_15dc5c91,
    'Configuration', p_Configuration_15dc5c91,
    'Status', p_Status_15dc5c91,
    'IsCustom', p_IsCustom_15dc5c91,
    'MetadataSource', p_MetadataSource_15dc5c91
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_15dc5c91, p_IntegrationObjectID := p_IntegrationObjectID_15dc5c91, p_Name := p_Name_15dc5c91, p_DisplayName := p_DisplayName_15dc5c91, p_Description := p_Description_15dc5c91, p_Category := p_Category_15dc5c91, p_Category_Clear := TRUE, p_Type := p_Type_15dc5c91, p_Length := p_Length_15dc5c91, p_Precision := p_Precision_15dc5c91, p_Precision_Clear := TRUE, p_Scale := p_Scale_15dc5c91, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_15dc5c91, p_DefaultValue := p_DefaultValue_15dc5c91, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_15dc5c91, p_IsUniqueKey := p_IsUniqueKey_15dc5c91, p_IsReadOnly := p_IsReadOnly_15dc5c91, p_IsRequired := p_IsRequired_15dc5c91, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_15dc5c91, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_15dc5c91, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_15dc5c91, p_Configuration := p_Configuration_15dc5c91, p_Configuration_Clear := TRUE, p_Status := p_Status_15dc5c91, p_IsCustom := p_IsCustom_15dc5c91, p_MetadataSource := p_MetadataSource_15dc5c91);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_defeaffd UUID;
  p_IntegrationObjectID_defeaffd UUID;
  p_Name_defeaffd VARCHAR(255);
  p_DisplayName_defeaffd VARCHAR(255);
  p_Description_defeaffd TEXT;
  p_Category_defeaffd VARCHAR(100);
  p_Type_defeaffd VARCHAR(100);
  p_Length_defeaffd INTEGER;
  p_Precision_defeaffd INTEGER;
  p_Scale_defeaffd INTEGER;
  p_AllowsNull_defeaffd BOOLEAN;
  p_DefaultValue_defeaffd VARCHAR(255);
  p_IsPrimaryKey_defeaffd BOOLEAN;
  p_IsUniqueKey_defeaffd BOOLEAN;
  p_IsReadOnly_defeaffd BOOLEAN;
  p_IsRequired_defeaffd BOOLEAN;
  p_RelatedIntegrationObjectID_defeaffd UUID;
  p_RelatedIntegrationObjectFieldName_defeaffd VARCHAR(255);
  p_Sequence_defeaffd INTEGER;
  p_Configuration_defeaffd TEXT;
  p_Status_defeaffd VARCHAR(25);
  p_IsCustom_defeaffd BOOLEAN;
  p_MetadataSource_defeaffd VARCHAR(20);
BEGIN
  p_ID_defeaffd := '90D1B711-1BDB-40FB-A931-4E097660D758';
  p_IntegrationObjectID_defeaffd := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_defeaffd := 'code';
  p_DisplayName_defeaffd := 'Code';
  p_Description_defeaffd := 'Dimension code identifier.';
  p_Type_defeaffd := 'TEXT';
  p_Length_defeaffd := 128;
  p_AllowsNull_defeaffd := TRUE;
  p_IsPrimaryKey_defeaffd := FALSE;
  p_IsUniqueKey_defeaffd := FALSE;
  p_IsReadOnly_defeaffd := TRUE;
  p_IsRequired_defeaffd := FALSE;
  p_Sequence_defeaffd := 2;
  p_Status_defeaffd := 'Active';
  p_IsCustom_defeaffd := FALSE;
  p_MetadataSource_defeaffd := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_defeaffd,
    'IntegrationObjectID', p_IntegrationObjectID_defeaffd,
    'Name', p_Name_defeaffd,
    'DisplayName', p_DisplayName_defeaffd,
    'Description', p_Description_defeaffd,
    'Category', p_Category_defeaffd,
    'Type', p_Type_defeaffd,
    'Length', p_Length_defeaffd,
    'Precision', p_Precision_defeaffd,
    'Scale', p_Scale_defeaffd,
    'AllowsNull', p_AllowsNull_defeaffd,
    'DefaultValue', p_DefaultValue_defeaffd,
    'IsPrimaryKey', p_IsPrimaryKey_defeaffd,
    'IsUniqueKey', p_IsUniqueKey_defeaffd,
    'IsReadOnly', p_IsReadOnly_defeaffd,
    'IsRequired', p_IsRequired_defeaffd,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_defeaffd,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_defeaffd,
    'Sequence', p_Sequence_defeaffd,
    'Configuration', p_Configuration_defeaffd,
    'Status', p_Status_defeaffd,
    'IsCustom', p_IsCustom_defeaffd,
    'MetadataSource', p_MetadataSource_defeaffd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_defeaffd, p_IntegrationObjectID := p_IntegrationObjectID_defeaffd, p_Name := p_Name_defeaffd, p_DisplayName := p_DisplayName_defeaffd, p_Description := p_Description_defeaffd, p_Category := p_Category_defeaffd, p_Category_Clear := TRUE, p_Type := p_Type_defeaffd, p_Length := p_Length_defeaffd, p_Precision := p_Precision_defeaffd, p_Precision_Clear := TRUE, p_Scale := p_Scale_defeaffd, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_defeaffd, p_DefaultValue := p_DefaultValue_defeaffd, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_defeaffd, p_IsUniqueKey := p_IsUniqueKey_defeaffd, p_IsReadOnly := p_IsReadOnly_defeaffd, p_IsRequired := p_IsRequired_defeaffd, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_defeaffd, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_defeaffd, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_defeaffd, p_Configuration := p_Configuration_defeaffd, p_Configuration_Clear := TRUE, p_Status := p_Status_defeaffd, p_IsCustom := p_IsCustom_defeaffd, p_MetadataSource := p_MetadataSource_defeaffd);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e80e7d62 UUID;
  p_IntegrationObjectID_e80e7d62 UUID;
  p_Name_e80e7d62 VARCHAR(255);
  p_DisplayName_e80e7d62 VARCHAR(255);
  p_Description_e80e7d62 TEXT;
  p_Category_e80e7d62 VARCHAR(100);
  p_Type_e80e7d62 VARCHAR(100);
  p_Length_e80e7d62 INTEGER;
  p_Precision_e80e7d62 INTEGER;
  p_Scale_e80e7d62 INTEGER;
  p_AllowsNull_e80e7d62 BOOLEAN;
  p_DefaultValue_e80e7d62 VARCHAR(255);
  p_IsPrimaryKey_e80e7d62 BOOLEAN;
  p_IsUniqueKey_e80e7d62 BOOLEAN;
  p_IsReadOnly_e80e7d62 BOOLEAN;
  p_IsRequired_e80e7d62 BOOLEAN;
  p_RelatedIntegrationObjectID_e80e7d62 UUID;
  p_RelatedIntegrationObjectFieldName_e80e7d62 VARCHAR(255);
  p_Sequence_e80e7d62 INTEGER;
  p_Configuration_e80e7d62 TEXT;
  p_Status_e80e7d62 VARCHAR(25);
  p_IsCustom_e80e7d62 BOOLEAN;
  p_MetadataSource_e80e7d62 VARCHAR(20);
BEGIN
  p_ID_e80e7d62 := 'DA1ECF72-144A-411B-9AC8-B6FBF6692649';
  p_IntegrationObjectID_e80e7d62 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_e80e7d62 := 'name';
  p_DisplayName_e80e7d62 := 'Name';
  p_Description_e80e7d62 := 'Dimension display name.';
  p_Type_e80e7d62 := 'TEXT';
  p_Length_e80e7d62 := 255;
  p_AllowsNull_e80e7d62 := TRUE;
  p_IsPrimaryKey_e80e7d62 := FALSE;
  p_IsUniqueKey_e80e7d62 := FALSE;
  p_IsReadOnly_e80e7d62 := TRUE;
  p_IsRequired_e80e7d62 := FALSE;
  p_Sequence_e80e7d62 := 3;
  p_Status_e80e7d62 := 'Active';
  p_IsCustom_e80e7d62 := FALSE;
  p_MetadataSource_e80e7d62 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e80e7d62,
    'IntegrationObjectID', p_IntegrationObjectID_e80e7d62,
    'Name', p_Name_e80e7d62,
    'DisplayName', p_DisplayName_e80e7d62,
    'Description', p_Description_e80e7d62,
    'Category', p_Category_e80e7d62,
    'Type', p_Type_e80e7d62,
    'Length', p_Length_e80e7d62,
    'Precision', p_Precision_e80e7d62,
    'Scale', p_Scale_e80e7d62,
    'AllowsNull', p_AllowsNull_e80e7d62,
    'DefaultValue', p_DefaultValue_e80e7d62,
    'IsPrimaryKey', p_IsPrimaryKey_e80e7d62,
    'IsUniqueKey', p_IsUniqueKey_e80e7d62,
    'IsReadOnly', p_IsReadOnly_e80e7d62,
    'IsRequired', p_IsRequired_e80e7d62,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e80e7d62,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e80e7d62,
    'Sequence', p_Sequence_e80e7d62,
    'Configuration', p_Configuration_e80e7d62,
    'Status', p_Status_e80e7d62,
    'IsCustom', p_IsCustom_e80e7d62,
    'MetadataSource', p_MetadataSource_e80e7d62
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e80e7d62, p_IntegrationObjectID := p_IntegrationObjectID_e80e7d62, p_Name := p_Name_e80e7d62, p_DisplayName := p_DisplayName_e80e7d62, p_Description := p_Description_e80e7d62, p_Category := p_Category_e80e7d62, p_Category_Clear := TRUE, p_Type := p_Type_e80e7d62, p_Length := p_Length_e80e7d62, p_Precision := p_Precision_e80e7d62, p_Precision_Clear := TRUE, p_Scale := p_Scale_e80e7d62, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e80e7d62, p_DefaultValue := p_DefaultValue_e80e7d62, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e80e7d62, p_IsUniqueKey := p_IsUniqueKey_e80e7d62, p_IsReadOnly := p_IsReadOnly_e80e7d62, p_IsRequired := p_IsRequired_e80e7d62, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e80e7d62, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e80e7d62, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e80e7d62, p_Configuration := p_Configuration_e80e7d62, p_Configuration_Clear := TRUE, p_Status := p_Status_e80e7d62, p_IsCustom := p_IsCustom_e80e7d62, p_MetadataSource := p_MetadataSource_e80e7d62);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_b9a7723e UUID;
  p_IntegrationObjectID_b9a7723e UUID;
  p_Name_b9a7723e VARCHAR(255);
  p_DisplayName_b9a7723e VARCHAR(255);
  p_Description_b9a7723e TEXT;
  p_Category_b9a7723e VARCHAR(100);
  p_Type_b9a7723e VARCHAR(100);
  p_Length_b9a7723e INTEGER;
  p_Precision_b9a7723e INTEGER;
  p_Scale_b9a7723e INTEGER;
  p_AllowsNull_b9a7723e BOOLEAN;
  p_DefaultValue_b9a7723e VARCHAR(255);
  p_IsPrimaryKey_b9a7723e BOOLEAN;
  p_IsUniqueKey_b9a7723e BOOLEAN;
  p_IsReadOnly_b9a7723e BOOLEAN;
  p_IsRequired_b9a7723e BOOLEAN;
  p_RelatedIntegrationObjectID_b9a7723e UUID;
  p_RelatedIntegrationObjectFieldName_b9a7723e VARCHAR(255);
  p_Sequence_b9a7723e INTEGER;
  p_Configuration_b9a7723e TEXT;
  p_Status_b9a7723e VARCHAR(25);
  p_IsCustom_b9a7723e BOOLEAN;
  p_MetadataSource_b9a7723e VARCHAR(20);
BEGIN
  p_ID_b9a7723e := 'A61691FC-E0B7-4D86-B061-21C45969BF28';
  p_IntegrationObjectID_b9a7723e := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_b9a7723e := 'shortName';
  p_DisplayName_b9a7723e := 'Short Name';
  p_Description_b9a7723e := 'Abbreviated dimension name.';
  p_Type_b9a7723e := 'TEXT';
  p_Length_b9a7723e := 128;
  p_AllowsNull_b9a7723e := TRUE;
  p_IsPrimaryKey_b9a7723e := FALSE;
  p_IsUniqueKey_b9a7723e := FALSE;
  p_IsReadOnly_b9a7723e := TRUE;
  p_IsRequired_b9a7723e := FALSE;
  p_Sequence_b9a7723e := 4;
  p_Status_b9a7723e := 'Active';
  p_IsCustom_b9a7723e := FALSE;
  p_MetadataSource_b9a7723e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_b9a7723e,
    'IntegrationObjectID', p_IntegrationObjectID_b9a7723e,
    'Name', p_Name_b9a7723e,
    'DisplayName', p_DisplayName_b9a7723e,
    'Description', p_Description_b9a7723e,
    'Category', p_Category_b9a7723e,
    'Type', p_Type_b9a7723e,
    'Length', p_Length_b9a7723e,
    'Precision', p_Precision_b9a7723e,
    'Scale', p_Scale_b9a7723e,
    'AllowsNull', p_AllowsNull_b9a7723e,
    'DefaultValue', p_DefaultValue_b9a7723e,
    'IsPrimaryKey', p_IsPrimaryKey_b9a7723e,
    'IsUniqueKey', p_IsUniqueKey_b9a7723e,
    'IsReadOnly', p_IsReadOnly_b9a7723e,
    'IsRequired', p_IsRequired_b9a7723e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_b9a7723e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_b9a7723e,
    'Sequence', p_Sequence_b9a7723e,
    'Configuration', p_Configuration_b9a7723e,
    'Status', p_Status_b9a7723e,
    'IsCustom', p_IsCustom_b9a7723e,
    'MetadataSource', p_MetadataSource_b9a7723e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_b9a7723e, p_IntegrationObjectID := p_IntegrationObjectID_b9a7723e, p_Name := p_Name_b9a7723e, p_DisplayName := p_DisplayName_b9a7723e, p_Description := p_Description_b9a7723e, p_Category := p_Category_b9a7723e, p_Category_Clear := TRUE, p_Type := p_Type_b9a7723e, p_Length := p_Length_b9a7723e, p_Precision := p_Precision_b9a7723e, p_Precision_Clear := TRUE, p_Scale := p_Scale_b9a7723e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_b9a7723e, p_DefaultValue := p_DefaultValue_b9a7723e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_b9a7723e, p_IsUniqueKey := p_IsUniqueKey_b9a7723e, p_IsReadOnly := p_IsReadOnly_b9a7723e, p_IsRequired := p_IsRequired_b9a7723e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_b9a7723e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_b9a7723e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_b9a7723e, p_Configuration := p_Configuration_b9a7723e, p_Configuration_Clear := TRUE, p_Status := p_Status_b9a7723e, p_IsCustom := p_IsCustom_b9a7723e, p_MetadataSource := p_MetadataSource_b9a7723e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_dc80f281 UUID;
  p_IntegrationObjectID_dc80f281 UUID;
  p_Name_dc80f281 VARCHAR(255);
  p_DisplayName_dc80f281 VARCHAR(255);
  p_Description_dc80f281 TEXT;
  p_Category_dc80f281 VARCHAR(100);
  p_Type_dc80f281 VARCHAR(100);
  p_Length_dc80f281 INTEGER;
  p_Precision_dc80f281 INTEGER;
  p_Scale_dc80f281 INTEGER;
  p_AllowsNull_dc80f281 BOOLEAN;
  p_DefaultValue_dc80f281 VARCHAR(255);
  p_IsPrimaryKey_dc80f281 BOOLEAN;
  p_IsUniqueKey_dc80f281 BOOLEAN;
  p_IsReadOnly_dc80f281 BOOLEAN;
  p_IsRequired_dc80f281 BOOLEAN;
  p_RelatedIntegrationObjectID_dc80f281 UUID;
  p_RelatedIntegrationObjectFieldName_dc80f281 VARCHAR(255);
  p_Sequence_dc80f281 INTEGER;
  p_Configuration_dc80f281 TEXT;
  p_Status_dc80f281 VARCHAR(25);
  p_IsCustom_dc80f281 BOOLEAN;
  p_MetadataSource_dc80f281 VARCHAR(20);
BEGIN
  p_ID_dc80f281 := '0EDD3A3A-07CD-4907-A485-BDE612FA341F';
  p_IntegrationObjectID_dc80f281 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_dc80f281 := 'autoCreate';
  p_DisplayName_dc80f281 := 'Auto Create';
  p_Description_dc80f281 := 'Whether missing dimension values are auto-created on import.';
  p_Type_dc80f281 := 'boolean';
  p_AllowsNull_dc80f281 := TRUE;
  p_IsPrimaryKey_dc80f281 := FALSE;
  p_IsUniqueKey_dc80f281 := FALSE;
  p_IsReadOnly_dc80f281 := TRUE;
  p_IsRequired_dc80f281 := FALSE;
  p_Sequence_dc80f281 := 5;
  p_Status_dc80f281 := 'Active';
  p_IsCustom_dc80f281 := FALSE;
  p_MetadataSource_dc80f281 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_dc80f281,
    'IntegrationObjectID', p_IntegrationObjectID_dc80f281,
    'Name', p_Name_dc80f281,
    'DisplayName', p_DisplayName_dc80f281,
    'Description', p_Description_dc80f281,
    'Category', p_Category_dc80f281,
    'Type', p_Type_dc80f281,
    'Length', p_Length_dc80f281,
    'Precision', p_Precision_dc80f281,
    'Scale', p_Scale_dc80f281,
    'AllowsNull', p_AllowsNull_dc80f281,
    'DefaultValue', p_DefaultValue_dc80f281,
    'IsPrimaryKey', p_IsPrimaryKey_dc80f281,
    'IsUniqueKey', p_IsUniqueKey_dc80f281,
    'IsReadOnly', p_IsReadOnly_dc80f281,
    'IsRequired', p_IsRequired_dc80f281,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_dc80f281,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_dc80f281,
    'Sequence', p_Sequence_dc80f281,
    'Configuration', p_Configuration_dc80f281,
    'Status', p_Status_dc80f281,
    'IsCustom', p_IsCustom_dc80f281,
    'MetadataSource', p_MetadataSource_dc80f281
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_dc80f281, p_IntegrationObjectID := p_IntegrationObjectID_dc80f281, p_Name := p_Name_dc80f281, p_DisplayName := p_DisplayName_dc80f281, p_Description := p_Description_dc80f281, p_Category := p_Category_dc80f281, p_Category_Clear := TRUE, p_Type := p_Type_dc80f281, p_Length := p_Length_dc80f281, p_Length_Clear := TRUE, p_Precision := p_Precision_dc80f281, p_Precision_Clear := TRUE, p_Scale := p_Scale_dc80f281, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_dc80f281, p_DefaultValue := p_DefaultValue_dc80f281, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_dc80f281, p_IsUniqueKey := p_IsUniqueKey_dc80f281, p_IsReadOnly := p_IsReadOnly_dc80f281, p_IsRequired := p_IsRequired_dc80f281, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_dc80f281, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_dc80f281, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_dc80f281, p_Configuration := p_Configuration_dc80f281, p_Configuration_Clear := TRUE, p_Status := p_Status_dc80f281, p_IsCustom := p_IsCustom_dc80f281, p_MetadataSource := p_MetadataSource_dc80f281);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_af89cc74 UUID;
  p_IntegrationObjectID_af89cc74 UUID;
  p_Name_af89cc74 VARCHAR(255);
  p_DisplayName_af89cc74 VARCHAR(255);
  p_Description_af89cc74 TEXT;
  p_Category_af89cc74 VARCHAR(100);
  p_Type_af89cc74 VARCHAR(100);
  p_Length_af89cc74 INTEGER;
  p_Precision_af89cc74 INTEGER;
  p_Scale_af89cc74 INTEGER;
  p_AllowsNull_af89cc74 BOOLEAN;
  p_DefaultValue_af89cc74 VARCHAR(255);
  p_IsPrimaryKey_af89cc74 BOOLEAN;
  p_IsUniqueKey_af89cc74 BOOLEAN;
  p_IsReadOnly_af89cc74 BOOLEAN;
  p_IsRequired_af89cc74 BOOLEAN;
  p_RelatedIntegrationObjectID_af89cc74 UUID;
  p_RelatedIntegrationObjectFieldName_af89cc74 VARCHAR(255);
  p_Sequence_af89cc74 INTEGER;
  p_Configuration_af89cc74 TEXT;
  p_Status_af89cc74 VARCHAR(25);
  p_IsCustom_af89cc74 BOOLEAN;
  p_MetadataSource_af89cc74 VARCHAR(20);
BEGIN
  p_ID_af89cc74 := 'EC7FD795-F2D7-47FC-A321-96069B8CA119';
  p_IntegrationObjectID_af89cc74 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_af89cc74 := 'listDimension';
  p_DisplayName_af89cc74 := 'List Dimension';
  p_Description_af89cc74 := 'Whether this dimension behaves as a flat list.';
  p_Type_af89cc74 := 'boolean';
  p_AllowsNull_af89cc74 := TRUE;
  p_IsPrimaryKey_af89cc74 := FALSE;
  p_IsUniqueKey_af89cc74 := FALSE;
  p_IsReadOnly_af89cc74 := TRUE;
  p_IsRequired_af89cc74 := FALSE;
  p_Sequence_af89cc74 := 6;
  p_Status_af89cc74 := 'Active';
  p_IsCustom_af89cc74 := FALSE;
  p_MetadataSource_af89cc74 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_af89cc74,
    'IntegrationObjectID', p_IntegrationObjectID_af89cc74,
    'Name', p_Name_af89cc74,
    'DisplayName', p_DisplayName_af89cc74,
    'Description', p_Description_af89cc74,
    'Category', p_Category_af89cc74,
    'Type', p_Type_af89cc74,
    'Length', p_Length_af89cc74,
    'Precision', p_Precision_af89cc74,
    'Scale', p_Scale_af89cc74,
    'AllowsNull', p_AllowsNull_af89cc74,
    'DefaultValue', p_DefaultValue_af89cc74,
    'IsPrimaryKey', p_IsPrimaryKey_af89cc74,
    'IsUniqueKey', p_IsUniqueKey_af89cc74,
    'IsReadOnly', p_IsReadOnly_af89cc74,
    'IsRequired', p_IsRequired_af89cc74,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_af89cc74,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_af89cc74,
    'Sequence', p_Sequence_af89cc74,
    'Configuration', p_Configuration_af89cc74,
    'Status', p_Status_af89cc74,
    'IsCustom', p_IsCustom_af89cc74,
    'MetadataSource', p_MetadataSource_af89cc74
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_af89cc74, p_IntegrationObjectID := p_IntegrationObjectID_af89cc74, p_Name := p_Name_af89cc74, p_DisplayName := p_DisplayName_af89cc74, p_Description := p_Description_af89cc74, p_Category := p_Category_af89cc74, p_Category_Clear := TRUE, p_Type := p_Type_af89cc74, p_Length := p_Length_af89cc74, p_Length_Clear := TRUE, p_Precision := p_Precision_af89cc74, p_Precision_Clear := TRUE, p_Scale := p_Scale_af89cc74, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_af89cc74, p_DefaultValue := p_DefaultValue_af89cc74, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_af89cc74, p_IsUniqueKey := p_IsUniqueKey_af89cc74, p_IsReadOnly := p_IsReadOnly_af89cc74, p_IsRequired := p_IsRequired_af89cc74, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_af89cc74, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_af89cc74, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_af89cc74, p_Configuration := p_Configuration_af89cc74, p_Configuration_Clear := TRUE, p_Status := p_Status_af89cc74, p_IsCustom := p_IsCustom_af89cc74, p_MetadataSource := p_MetadataSource_af89cc74);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c439fbf6 UUID;
  p_IntegrationObjectID_c439fbf6 UUID;
  p_Name_c439fbf6 VARCHAR(255);
  p_DisplayName_c439fbf6 VARCHAR(255);
  p_Description_c439fbf6 TEXT;
  p_Category_c439fbf6 VARCHAR(100);
  p_Type_c439fbf6 VARCHAR(100);
  p_Length_c439fbf6 INTEGER;
  p_Precision_c439fbf6 INTEGER;
  p_Scale_c439fbf6 INTEGER;
  p_AllowsNull_c439fbf6 BOOLEAN;
  p_DefaultValue_c439fbf6 VARCHAR(255);
  p_IsPrimaryKey_c439fbf6 BOOLEAN;
  p_IsUniqueKey_c439fbf6 BOOLEAN;
  p_IsReadOnly_c439fbf6 BOOLEAN;
  p_IsRequired_c439fbf6 BOOLEAN;
  p_RelatedIntegrationObjectID_c439fbf6 UUID;
  p_RelatedIntegrationObjectFieldName_c439fbf6 VARCHAR(255);
  p_Sequence_c439fbf6 INTEGER;
  p_Configuration_c439fbf6 TEXT;
  p_Status_c439fbf6 VARCHAR(25);
  p_IsCustom_c439fbf6 BOOLEAN;
  p_MetadataSource_c439fbf6 VARCHAR(20);
BEGIN
  p_ID_c439fbf6 := '43F1968A-DF5A-4A8C-812C-867EC7FF2967';
  p_IntegrationObjectID_c439fbf6 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_c439fbf6 := 'keepSorted';
  p_DisplayName_c439fbf6 := 'Keep Sorted';
  p_Description_c439fbf6 := 'Whether values are kept alphabetically sorted.';
  p_Type_c439fbf6 := 'boolean';
  p_AllowsNull_c439fbf6 := TRUE;
  p_IsPrimaryKey_c439fbf6 := FALSE;
  p_IsUniqueKey_c439fbf6 := FALSE;
  p_IsReadOnly_c439fbf6 := TRUE;
  p_IsRequired_c439fbf6 := FALSE;
  p_Sequence_c439fbf6 := 7;
  p_Status_c439fbf6 := 'Active';
  p_IsCustom_c439fbf6 := FALSE;
  p_MetadataSource_c439fbf6 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c439fbf6,
    'IntegrationObjectID', p_IntegrationObjectID_c439fbf6,
    'Name', p_Name_c439fbf6,
    'DisplayName', p_DisplayName_c439fbf6,
    'Description', p_Description_c439fbf6,
    'Category', p_Category_c439fbf6,
    'Type', p_Type_c439fbf6,
    'Length', p_Length_c439fbf6,
    'Precision', p_Precision_c439fbf6,
    'Scale', p_Scale_c439fbf6,
    'AllowsNull', p_AllowsNull_c439fbf6,
    'DefaultValue', p_DefaultValue_c439fbf6,
    'IsPrimaryKey', p_IsPrimaryKey_c439fbf6,
    'IsUniqueKey', p_IsUniqueKey_c439fbf6,
    'IsReadOnly', p_IsReadOnly_c439fbf6,
    'IsRequired', p_IsRequired_c439fbf6,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c439fbf6,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c439fbf6,
    'Sequence', p_Sequence_c439fbf6,
    'Configuration', p_Configuration_c439fbf6,
    'Status', p_Status_c439fbf6,
    'IsCustom', p_IsCustom_c439fbf6,
    'MetadataSource', p_MetadataSource_c439fbf6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c439fbf6, p_IntegrationObjectID := p_IntegrationObjectID_c439fbf6, p_Name := p_Name_c439fbf6, p_DisplayName := p_DisplayName_c439fbf6, p_Description := p_Description_c439fbf6, p_Category := p_Category_c439fbf6, p_Category_Clear := TRUE, p_Type := p_Type_c439fbf6, p_Length := p_Length_c439fbf6, p_Length_Clear := TRUE, p_Precision := p_Precision_c439fbf6, p_Precision_Clear := TRUE, p_Scale := p_Scale_c439fbf6, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c439fbf6, p_DefaultValue := p_DefaultValue_c439fbf6, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c439fbf6, p_IsUniqueKey := p_IsUniqueKey_c439fbf6, p_IsReadOnly := p_IsReadOnly_c439fbf6, p_IsRequired := p_IsRequired_c439fbf6, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c439fbf6, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c439fbf6, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c439fbf6, p_Configuration := p_Configuration_c439fbf6, p_Configuration_Clear := TRUE, p_Status := p_Status_c439fbf6, p_IsCustom := p_IsCustom_c439fbf6, p_MetadataSource := p_MetadataSource_c439fbf6);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5d1e5ea6 UUID;
  p_IntegrationObjectID_5d1e5ea6 UUID;
  p_Name_5d1e5ea6 VARCHAR(255);
  p_DisplayName_5d1e5ea6 VARCHAR(255);
  p_Description_5d1e5ea6 TEXT;
  p_Category_5d1e5ea6 VARCHAR(100);
  p_Type_5d1e5ea6 VARCHAR(100);
  p_Length_5d1e5ea6 INTEGER;
  p_Precision_5d1e5ea6 INTEGER;
  p_Scale_5d1e5ea6 INTEGER;
  p_AllowsNull_5d1e5ea6 BOOLEAN;
  p_DefaultValue_5d1e5ea6 VARCHAR(255);
  p_IsPrimaryKey_5d1e5ea6 BOOLEAN;
  p_IsUniqueKey_5d1e5ea6 BOOLEAN;
  p_IsReadOnly_5d1e5ea6 BOOLEAN;
  p_IsRequired_5d1e5ea6 BOOLEAN;
  p_RelatedIntegrationObjectID_5d1e5ea6 UUID;
  p_RelatedIntegrationObjectFieldName_5d1e5ea6 VARCHAR(255);
  p_Sequence_5d1e5ea6 INTEGER;
  p_Configuration_5d1e5ea6 TEXT;
  p_Status_5d1e5ea6 VARCHAR(25);
  p_IsCustom_5d1e5ea6 BOOLEAN;
  p_MetadataSource_5d1e5ea6 VARCHAR(20);
BEGIN
  p_ID_5d1e5ea6 := 'E891ECA4-66A6-45AD-B8BF-01BD7B9C1136';
  p_IntegrationObjectID_5d1e5ea6 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_5d1e5ea6 := 'useOnLevels';
  p_DisplayName_5d1e5ea6 := 'Use On Levels';
  p_Description_5d1e5ea6 := 'Whether this dimension is enabled on organization levels.';
  p_Type_5d1e5ea6 := 'boolean';
  p_AllowsNull_5d1e5ea6 := TRUE;
  p_IsPrimaryKey_5d1e5ea6 := FALSE;
  p_IsUniqueKey_5d1e5ea6 := FALSE;
  p_IsReadOnly_5d1e5ea6 := TRUE;
  p_IsRequired_5d1e5ea6 := FALSE;
  p_Sequence_5d1e5ea6 := 8;
  p_Status_5d1e5ea6 := 'Active';
  p_IsCustom_5d1e5ea6 := FALSE;
  p_MetadataSource_5d1e5ea6 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5d1e5ea6,
    'IntegrationObjectID', p_IntegrationObjectID_5d1e5ea6,
    'Name', p_Name_5d1e5ea6,
    'DisplayName', p_DisplayName_5d1e5ea6,
    'Description', p_Description_5d1e5ea6,
    'Category', p_Category_5d1e5ea6,
    'Type', p_Type_5d1e5ea6,
    'Length', p_Length_5d1e5ea6,
    'Precision', p_Precision_5d1e5ea6,
    'Scale', p_Scale_5d1e5ea6,
    'AllowsNull', p_AllowsNull_5d1e5ea6,
    'DefaultValue', p_DefaultValue_5d1e5ea6,
    'IsPrimaryKey', p_IsPrimaryKey_5d1e5ea6,
    'IsUniqueKey', p_IsUniqueKey_5d1e5ea6,
    'IsReadOnly', p_IsReadOnly_5d1e5ea6,
    'IsRequired', p_IsRequired_5d1e5ea6,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5d1e5ea6,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5d1e5ea6,
    'Sequence', p_Sequence_5d1e5ea6,
    'Configuration', p_Configuration_5d1e5ea6,
    'Status', p_Status_5d1e5ea6,
    'IsCustom', p_IsCustom_5d1e5ea6,
    'MetadataSource', p_MetadataSource_5d1e5ea6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5d1e5ea6, p_IntegrationObjectID := p_IntegrationObjectID_5d1e5ea6, p_Name := p_Name_5d1e5ea6, p_DisplayName := p_DisplayName_5d1e5ea6, p_Description := p_Description_5d1e5ea6, p_Category := p_Category_5d1e5ea6, p_Category_Clear := TRUE, p_Type := p_Type_5d1e5ea6, p_Length := p_Length_5d1e5ea6, p_Length_Clear := TRUE, p_Precision := p_Precision_5d1e5ea6, p_Precision_Clear := TRUE, p_Scale := p_Scale_5d1e5ea6, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5d1e5ea6, p_DefaultValue := p_DefaultValue_5d1e5ea6, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5d1e5ea6, p_IsUniqueKey := p_IsUniqueKey_5d1e5ea6, p_IsReadOnly := p_IsReadOnly_5d1e5ea6, p_IsRequired := p_IsRequired_5d1e5ea6, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5d1e5ea6, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5d1e5ea6, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5d1e5ea6, p_Configuration := p_Configuration_5d1e5ea6, p_Configuration_Clear := TRUE, p_Status := p_Status_5d1e5ea6, p_IsCustom := p_IsCustom_5d1e5ea6, p_MetadataSource := p_MetadataSource_5d1e5ea6);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_31a763e3 UUID;
  p_IntegrationObjectID_31a763e3 UUID;
  p_Name_31a763e3 VARCHAR(255);
  p_DisplayName_31a763e3 VARCHAR(255);
  p_Description_31a763e3 TEXT;
  p_Category_31a763e3 VARCHAR(100);
  p_Type_31a763e3 VARCHAR(100);
  p_Length_31a763e3 INTEGER;
  p_Precision_31a763e3 INTEGER;
  p_Scale_31a763e3 INTEGER;
  p_AllowsNull_31a763e3 BOOLEAN;
  p_DefaultValue_31a763e3 VARCHAR(255);
  p_IsPrimaryKey_31a763e3 BOOLEAN;
  p_IsUniqueKey_31a763e3 BOOLEAN;
  p_IsReadOnly_31a763e3 BOOLEAN;
  p_IsRequired_31a763e3 BOOLEAN;
  p_RelatedIntegrationObjectID_31a763e3 UUID;
  p_RelatedIntegrationObjectFieldName_31a763e3 VARCHAR(255);
  p_Sequence_31a763e3 INTEGER;
  p_Configuration_31a763e3 TEXT;
  p_Status_31a763e3 VARCHAR(25);
  p_IsCustom_31a763e3 BOOLEAN;
  p_MetadataSource_31a763e3 VARCHAR(20);
BEGIN
  p_ID_31a763e3 := '17A52B92-0D5D-45B3-834B-CED31C25C6DD';
  p_IntegrationObjectID_31a763e3 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_Name_31a763e3 := 'seqNo';
  p_DisplayName_31a763e3 := 'Sequence Number';
  p_Description_31a763e3 := 'Dimension display sequence number.';
  p_Type_31a763e3 := 'TEXT';
  p_Length_31a763e3 := 64;
  p_AllowsNull_31a763e3 := TRUE;
  p_IsPrimaryKey_31a763e3 := FALSE;
  p_IsUniqueKey_31a763e3 := FALSE;
  p_IsReadOnly_31a763e3 := TRUE;
  p_IsRequired_31a763e3 := FALSE;
  p_Sequence_31a763e3 := 9;
  p_Status_31a763e3 := 'Active';
  p_IsCustom_31a763e3 := FALSE;
  p_MetadataSource_31a763e3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_31a763e3,
    'IntegrationObjectID', p_IntegrationObjectID_31a763e3,
    'Name', p_Name_31a763e3,
    'DisplayName', p_DisplayName_31a763e3,
    'Description', p_Description_31a763e3,
    'Category', p_Category_31a763e3,
    'Type', p_Type_31a763e3,
    'Length', p_Length_31a763e3,
    'Precision', p_Precision_31a763e3,
    'Scale', p_Scale_31a763e3,
    'AllowsNull', p_AllowsNull_31a763e3,
    'DefaultValue', p_DefaultValue_31a763e3,
    'IsPrimaryKey', p_IsPrimaryKey_31a763e3,
    'IsUniqueKey', p_IsUniqueKey_31a763e3,
    'IsReadOnly', p_IsReadOnly_31a763e3,
    'IsRequired', p_IsRequired_31a763e3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_31a763e3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_31a763e3,
    'Sequence', p_Sequence_31a763e3,
    'Configuration', p_Configuration_31a763e3,
    'Status', p_Status_31a763e3,
    'IsCustom', p_IsCustom_31a763e3,
    'MetadataSource', p_MetadataSource_31a763e3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_31a763e3, p_IntegrationObjectID := p_IntegrationObjectID_31a763e3, p_Name := p_Name_31a763e3, p_DisplayName := p_DisplayName_31a763e3, p_Description := p_Description_31a763e3, p_Category := p_Category_31a763e3, p_Category_Clear := TRUE, p_Type := p_Type_31a763e3, p_Length := p_Length_31a763e3, p_Precision := p_Precision_31a763e3, p_Precision_Clear := TRUE, p_Scale := p_Scale_31a763e3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_31a763e3, p_DefaultValue := p_DefaultValue_31a763e3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_31a763e3, p_IsUniqueKey := p_IsUniqueKey_31a763e3, p_IsReadOnly := p_IsReadOnly_31a763e3, p_IsRequired := p_IsRequired_31a763e3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_31a763e3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_31a763e3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_31a763e3, p_Configuration := p_Configuration_31a763e3, p_Configuration_Clear := TRUE, p_Status := p_Status_31a763e3, p_IsCustom := p_IsCustom_31a763e3, p_MetadataSource := p_MetadataSource_31a763e3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_bfd3ac2a UUID;
  p_IntegrationObjectID_bfd3ac2a UUID;
  p_Name_bfd3ac2a VARCHAR(255);
  p_DisplayName_bfd3ac2a VARCHAR(255);
  p_Description_bfd3ac2a TEXT;
  p_Category_bfd3ac2a VARCHAR(100);
  p_Type_bfd3ac2a VARCHAR(100);
  p_Length_bfd3ac2a INTEGER;
  p_Precision_bfd3ac2a INTEGER;
  p_Scale_bfd3ac2a INTEGER;
  p_AllowsNull_bfd3ac2a BOOLEAN;
  p_DefaultValue_bfd3ac2a VARCHAR(255);
  p_IsPrimaryKey_bfd3ac2a BOOLEAN;
  p_IsUniqueKey_bfd3ac2a BOOLEAN;
  p_IsReadOnly_bfd3ac2a BOOLEAN;
  p_IsRequired_bfd3ac2a BOOLEAN;
  p_RelatedIntegrationObjectID_bfd3ac2a UUID;
  p_RelatedIntegrationObjectFieldName_bfd3ac2a VARCHAR(255);
  p_Sequence_bfd3ac2a INTEGER;
  p_Configuration_bfd3ac2a TEXT;
  p_Status_bfd3ac2a VARCHAR(25);
  p_IsCustom_bfd3ac2a BOOLEAN;
  p_MetadataSource_bfd3ac2a VARCHAR(20);
BEGIN
  p_ID_bfd3ac2a := '250D541C-B557-4B9F-A663-645D0FA4608B';
  p_IntegrationObjectID_bfd3ac2a := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_Name_bfd3ac2a := 'id';
  p_DisplayName_bfd3ac2a := 'ID';
  p_Description_bfd3ac2a := 'Internal Adaptive dimension value ID.';
  p_Type_bfd3ac2a := 'TEXT';
  p_Length_bfd3ac2a := 64;
  p_AllowsNull_bfd3ac2a := FALSE;
  p_IsPrimaryKey_bfd3ac2a := TRUE;
  p_IsUniqueKey_bfd3ac2a := TRUE;
  p_IsReadOnly_bfd3ac2a := TRUE;
  p_IsRequired_bfd3ac2a := TRUE;
  p_Sequence_bfd3ac2a := 1;
  p_Status_bfd3ac2a := 'Active';
  p_IsCustom_bfd3ac2a := FALSE;
  p_MetadataSource_bfd3ac2a := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_bfd3ac2a,
    'IntegrationObjectID', p_IntegrationObjectID_bfd3ac2a,
    'Name', p_Name_bfd3ac2a,
    'DisplayName', p_DisplayName_bfd3ac2a,
    'Description', p_Description_bfd3ac2a,
    'Category', p_Category_bfd3ac2a,
    'Type', p_Type_bfd3ac2a,
    'Length', p_Length_bfd3ac2a,
    'Precision', p_Precision_bfd3ac2a,
    'Scale', p_Scale_bfd3ac2a,
    'AllowsNull', p_AllowsNull_bfd3ac2a,
    'DefaultValue', p_DefaultValue_bfd3ac2a,
    'IsPrimaryKey', p_IsPrimaryKey_bfd3ac2a,
    'IsUniqueKey', p_IsUniqueKey_bfd3ac2a,
    'IsReadOnly', p_IsReadOnly_bfd3ac2a,
    'IsRequired', p_IsRequired_bfd3ac2a,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_bfd3ac2a,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_bfd3ac2a,
    'Sequence', p_Sequence_bfd3ac2a,
    'Configuration', p_Configuration_bfd3ac2a,
    'Status', p_Status_bfd3ac2a,
    'IsCustom', p_IsCustom_bfd3ac2a,
    'MetadataSource', p_MetadataSource_bfd3ac2a
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_bfd3ac2a, p_IntegrationObjectID := p_IntegrationObjectID_bfd3ac2a, p_Name := p_Name_bfd3ac2a, p_DisplayName := p_DisplayName_bfd3ac2a, p_Description := p_Description_bfd3ac2a, p_Category := p_Category_bfd3ac2a, p_Category_Clear := TRUE, p_Type := p_Type_bfd3ac2a, p_Length := p_Length_bfd3ac2a, p_Precision := p_Precision_bfd3ac2a, p_Precision_Clear := TRUE, p_Scale := p_Scale_bfd3ac2a, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_bfd3ac2a, p_DefaultValue := p_DefaultValue_bfd3ac2a, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_bfd3ac2a, p_IsUniqueKey := p_IsUniqueKey_bfd3ac2a, p_IsReadOnly := p_IsReadOnly_bfd3ac2a, p_IsRequired := p_IsRequired_bfd3ac2a, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_bfd3ac2a, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_bfd3ac2a, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_bfd3ac2a, p_Configuration := p_Configuration_bfd3ac2a, p_Configuration_Clear := TRUE, p_Status := p_Status_bfd3ac2a, p_IsCustom := p_IsCustom_bfd3ac2a, p_MetadataSource := p_MetadataSource_bfd3ac2a);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_25c6c9d8 UUID;
  p_IntegrationObjectID_25c6c9d8 UUID;
  p_Name_25c6c9d8 VARCHAR(255);
  p_DisplayName_25c6c9d8 VARCHAR(255);
  p_Description_25c6c9d8 TEXT;
  p_Category_25c6c9d8 VARCHAR(100);
  p_Type_25c6c9d8 VARCHAR(100);
  p_Length_25c6c9d8 INTEGER;
  p_Precision_25c6c9d8 INTEGER;
  p_Scale_25c6c9d8 INTEGER;
  p_AllowsNull_25c6c9d8 BOOLEAN;
  p_DefaultValue_25c6c9d8 VARCHAR(255);
  p_IsPrimaryKey_25c6c9d8 BOOLEAN;
  p_IsUniqueKey_25c6c9d8 BOOLEAN;
  p_IsReadOnly_25c6c9d8 BOOLEAN;
  p_IsRequired_25c6c9d8 BOOLEAN;
  p_RelatedIntegrationObjectID_25c6c9d8 UUID;
  p_RelatedIntegrationObjectFieldName_25c6c9d8 VARCHAR(255);
  p_Sequence_25c6c9d8 INTEGER;
  p_Configuration_25c6c9d8 TEXT;
  p_Status_25c6c9d8 VARCHAR(25);
  p_IsCustom_25c6c9d8 BOOLEAN;
  p_MetadataSource_25c6c9d8 VARCHAR(20);
BEGIN
  p_ID_25c6c9d8 := 'E602BDF0-E281-4CA9-B891-C01FE4BA6912';
  p_IntegrationObjectID_25c6c9d8 := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_Name_25c6c9d8 := 'dimensionId';
  p_DisplayName_25c6c9d8 := 'Dimension ID';
  p_Description_25c6c9d8 := 'Parent dimension definition ID.';
  p_Type_25c6c9d8 := 'TEXT';
  p_Length_25c6c9d8 := 64;
  p_AllowsNull_25c6c9d8 := TRUE;
  p_IsPrimaryKey_25c6c9d8 := FALSE;
  p_IsUniqueKey_25c6c9d8 := FALSE;
  p_IsReadOnly_25c6c9d8 := TRUE;
  p_IsRequired_25c6c9d8 := FALSE;
  p_RelatedIntegrationObjectID_25c6c9d8 := 'CF038753-A8D6-4597-92BE-232711DF50AD';
  p_RelatedIntegrationObjectFieldName_25c6c9d8 := 'id';
  p_Sequence_25c6c9d8 := 2;
  p_Status_25c6c9d8 := 'Active';
  p_IsCustom_25c6c9d8 := FALSE;
  p_MetadataSource_25c6c9d8 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_25c6c9d8,
    'IntegrationObjectID', p_IntegrationObjectID_25c6c9d8,
    'Name', p_Name_25c6c9d8,
    'DisplayName', p_DisplayName_25c6c9d8,
    'Description', p_Description_25c6c9d8,
    'Category', p_Category_25c6c9d8,
    'Type', p_Type_25c6c9d8,
    'Length', p_Length_25c6c9d8,
    'Precision', p_Precision_25c6c9d8,
    'Scale', p_Scale_25c6c9d8,
    'AllowsNull', p_AllowsNull_25c6c9d8,
    'DefaultValue', p_DefaultValue_25c6c9d8,
    'IsPrimaryKey', p_IsPrimaryKey_25c6c9d8,
    'IsUniqueKey', p_IsUniqueKey_25c6c9d8,
    'IsReadOnly', p_IsReadOnly_25c6c9d8,
    'IsRequired', p_IsRequired_25c6c9d8,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_25c6c9d8,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_25c6c9d8,
    'Sequence', p_Sequence_25c6c9d8,
    'Configuration', p_Configuration_25c6c9d8,
    'Status', p_Status_25c6c9d8,
    'IsCustom', p_IsCustom_25c6c9d8,
    'MetadataSource', p_MetadataSource_25c6c9d8
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_25c6c9d8, p_IntegrationObjectID := p_IntegrationObjectID_25c6c9d8, p_Name := p_Name_25c6c9d8, p_DisplayName := p_DisplayName_25c6c9d8, p_Description := p_Description_25c6c9d8, p_Category := p_Category_25c6c9d8, p_Category_Clear := TRUE, p_Type := p_Type_25c6c9d8, p_Length := p_Length_25c6c9d8, p_Precision := p_Precision_25c6c9d8, p_Precision_Clear := TRUE, p_Scale := p_Scale_25c6c9d8, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_25c6c9d8, p_DefaultValue := p_DefaultValue_25c6c9d8, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_25c6c9d8, p_IsUniqueKey := p_IsUniqueKey_25c6c9d8, p_IsReadOnly := p_IsReadOnly_25c6c9d8, p_IsRequired := p_IsRequired_25c6c9d8, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_25c6c9d8, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_25c6c9d8, p_Sequence := p_Sequence_25c6c9d8, p_Configuration := p_Configuration_25c6c9d8, p_Configuration_Clear := TRUE, p_Status := p_Status_25c6c9d8, p_IsCustom := p_IsCustom_25c6c9d8, p_MetadataSource := p_MetadataSource_25c6c9d8);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_4c614e8d UUID;
  p_IntegrationObjectID_4c614e8d UUID;
  p_Name_4c614e8d VARCHAR(255);
  p_DisplayName_4c614e8d VARCHAR(255);
  p_Description_4c614e8d TEXT;
  p_Category_4c614e8d VARCHAR(100);
  p_Type_4c614e8d VARCHAR(100);
  p_Length_4c614e8d INTEGER;
  p_Precision_4c614e8d INTEGER;
  p_Scale_4c614e8d INTEGER;
  p_AllowsNull_4c614e8d BOOLEAN;
  p_DefaultValue_4c614e8d VARCHAR(255);
  p_IsPrimaryKey_4c614e8d BOOLEAN;
  p_IsUniqueKey_4c614e8d BOOLEAN;
  p_IsReadOnly_4c614e8d BOOLEAN;
  p_IsRequired_4c614e8d BOOLEAN;
  p_RelatedIntegrationObjectID_4c614e8d UUID;
  p_RelatedIntegrationObjectFieldName_4c614e8d VARCHAR(255);
  p_Sequence_4c614e8d INTEGER;
  p_Configuration_4c614e8d TEXT;
  p_Status_4c614e8d VARCHAR(25);
  p_IsCustom_4c614e8d BOOLEAN;
  p_MetadataSource_4c614e8d VARCHAR(20);
BEGIN
  p_ID_4c614e8d := 'BF97772D-74B7-4494-8324-8436443BAE58';
  p_IntegrationObjectID_4c614e8d := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_Name_4c614e8d := 'parentId';
  p_DisplayName_4c614e8d := 'Parent ID';
  p_Description_4c614e8d := 'Parent dimension value ID when nested.';
  p_Type_4c614e8d := 'TEXT';
  p_Length_4c614e8d := 64;
  p_AllowsNull_4c614e8d := TRUE;
  p_IsPrimaryKey_4c614e8d := FALSE;
  p_IsUniqueKey_4c614e8d := FALSE;
  p_IsReadOnly_4c614e8d := TRUE;
  p_IsRequired_4c614e8d := FALSE;
  p_Sequence_4c614e8d := 3;
  p_Status_4c614e8d := 'Active';
  p_IsCustom_4c614e8d := FALSE;
  p_MetadataSource_4c614e8d := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_4c614e8d,
    'IntegrationObjectID', p_IntegrationObjectID_4c614e8d,
    'Name', p_Name_4c614e8d,
    'DisplayName', p_DisplayName_4c614e8d,
    'Description', p_Description_4c614e8d,
    'Category', p_Category_4c614e8d,
    'Type', p_Type_4c614e8d,
    'Length', p_Length_4c614e8d,
    'Precision', p_Precision_4c614e8d,
    'Scale', p_Scale_4c614e8d,
    'AllowsNull', p_AllowsNull_4c614e8d,
    'DefaultValue', p_DefaultValue_4c614e8d,
    'IsPrimaryKey', p_IsPrimaryKey_4c614e8d,
    'IsUniqueKey', p_IsUniqueKey_4c614e8d,
    'IsReadOnly', p_IsReadOnly_4c614e8d,
    'IsRequired', p_IsRequired_4c614e8d,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_4c614e8d,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_4c614e8d,
    'Sequence', p_Sequence_4c614e8d,
    'Configuration', p_Configuration_4c614e8d,
    'Status', p_Status_4c614e8d,
    'IsCustom', p_IsCustom_4c614e8d,
    'MetadataSource', p_MetadataSource_4c614e8d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_4c614e8d, p_IntegrationObjectID := p_IntegrationObjectID_4c614e8d, p_Name := p_Name_4c614e8d, p_DisplayName := p_DisplayName_4c614e8d, p_Description := p_Description_4c614e8d, p_Category := p_Category_4c614e8d, p_Category_Clear := TRUE, p_Type := p_Type_4c614e8d, p_Length := p_Length_4c614e8d, p_Precision := p_Precision_4c614e8d, p_Precision_Clear := TRUE, p_Scale := p_Scale_4c614e8d, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_4c614e8d, p_DefaultValue := p_DefaultValue_4c614e8d, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_4c614e8d, p_IsUniqueKey := p_IsUniqueKey_4c614e8d, p_IsReadOnly := p_IsReadOnly_4c614e8d, p_IsRequired := p_IsRequired_4c614e8d, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_4c614e8d, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_4c614e8d, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_4c614e8d, p_Configuration := p_Configuration_4c614e8d, p_Configuration_Clear := TRUE, p_Status := p_Status_4c614e8d, p_IsCustom := p_IsCustom_4c614e8d, p_MetadataSource := p_MetadataSource_4c614e8d);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5fc3307b UUID;
  p_IntegrationObjectID_5fc3307b UUID;
  p_Name_5fc3307b VARCHAR(255);
  p_DisplayName_5fc3307b VARCHAR(255);
  p_Description_5fc3307b TEXT;
  p_Category_5fc3307b VARCHAR(100);
  p_Type_5fc3307b VARCHAR(100);
  p_Length_5fc3307b INTEGER;
  p_Precision_5fc3307b INTEGER;
  p_Scale_5fc3307b INTEGER;
  p_AllowsNull_5fc3307b BOOLEAN;
  p_DefaultValue_5fc3307b VARCHAR(255);
  p_IsPrimaryKey_5fc3307b BOOLEAN;
  p_IsUniqueKey_5fc3307b BOOLEAN;
  p_IsReadOnly_5fc3307b BOOLEAN;
  p_IsRequired_5fc3307b BOOLEAN;
  p_RelatedIntegrationObjectID_5fc3307b UUID;
  p_RelatedIntegrationObjectFieldName_5fc3307b VARCHAR(255);
  p_Sequence_5fc3307b INTEGER;
  p_Configuration_5fc3307b TEXT;
  p_Status_5fc3307b VARCHAR(25);
  p_IsCustom_5fc3307b BOOLEAN;
  p_MetadataSource_5fc3307b VARCHAR(20);
BEGIN
  p_ID_5fc3307b := '3DD3A915-0E22-472E-9382-8C83AD65F0A2';
  p_IntegrationObjectID_5fc3307b := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_Name_5fc3307b := 'name';
  p_DisplayName_5fc3307b := 'Name';
  p_Description_5fc3307b := 'Dimension value name.';
  p_Type_5fc3307b := 'TEXT';
  p_Length_5fc3307b := 255;
  p_AllowsNull_5fc3307b := TRUE;
  p_IsPrimaryKey_5fc3307b := FALSE;
  p_IsUniqueKey_5fc3307b := FALSE;
  p_IsReadOnly_5fc3307b := TRUE;
  p_IsRequired_5fc3307b := FALSE;
  p_Sequence_5fc3307b := 4;
  p_Status_5fc3307b := 'Active';
  p_IsCustom_5fc3307b := FALSE;
  p_MetadataSource_5fc3307b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5fc3307b,
    'IntegrationObjectID', p_IntegrationObjectID_5fc3307b,
    'Name', p_Name_5fc3307b,
    'DisplayName', p_DisplayName_5fc3307b,
    'Description', p_Description_5fc3307b,
    'Category', p_Category_5fc3307b,
    'Type', p_Type_5fc3307b,
    'Length', p_Length_5fc3307b,
    'Precision', p_Precision_5fc3307b,
    'Scale', p_Scale_5fc3307b,
    'AllowsNull', p_AllowsNull_5fc3307b,
    'DefaultValue', p_DefaultValue_5fc3307b,
    'IsPrimaryKey', p_IsPrimaryKey_5fc3307b,
    'IsUniqueKey', p_IsUniqueKey_5fc3307b,
    'IsReadOnly', p_IsReadOnly_5fc3307b,
    'IsRequired', p_IsRequired_5fc3307b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5fc3307b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5fc3307b,
    'Sequence', p_Sequence_5fc3307b,
    'Configuration', p_Configuration_5fc3307b,
    'Status', p_Status_5fc3307b,
    'IsCustom', p_IsCustom_5fc3307b,
    'MetadataSource', p_MetadataSource_5fc3307b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5fc3307b, p_IntegrationObjectID := p_IntegrationObjectID_5fc3307b, p_Name := p_Name_5fc3307b, p_DisplayName := p_DisplayName_5fc3307b, p_Description := p_Description_5fc3307b, p_Category := p_Category_5fc3307b, p_Category_Clear := TRUE, p_Type := p_Type_5fc3307b, p_Length := p_Length_5fc3307b, p_Precision := p_Precision_5fc3307b, p_Precision_Clear := TRUE, p_Scale := p_Scale_5fc3307b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5fc3307b, p_DefaultValue := p_DefaultValue_5fc3307b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5fc3307b, p_IsUniqueKey := p_IsUniqueKey_5fc3307b, p_IsReadOnly := p_IsReadOnly_5fc3307b, p_IsRequired := p_IsRequired_5fc3307b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5fc3307b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5fc3307b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5fc3307b, p_Configuration := p_Configuration_5fc3307b, p_Configuration_Clear := TRUE, p_Status := p_Status_5fc3307b, p_IsCustom := p_IsCustom_5fc3307b, p_MetadataSource := p_MetadataSource_5fc3307b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c7cf5e9d UUID;
  p_IntegrationObjectID_c7cf5e9d UUID;
  p_Name_c7cf5e9d VARCHAR(255);
  p_DisplayName_c7cf5e9d VARCHAR(255);
  p_Description_c7cf5e9d TEXT;
  p_Category_c7cf5e9d VARCHAR(100);
  p_Type_c7cf5e9d VARCHAR(100);
  p_Length_c7cf5e9d INTEGER;
  p_Precision_c7cf5e9d INTEGER;
  p_Scale_c7cf5e9d INTEGER;
  p_AllowsNull_c7cf5e9d BOOLEAN;
  p_DefaultValue_c7cf5e9d VARCHAR(255);
  p_IsPrimaryKey_c7cf5e9d BOOLEAN;
  p_IsUniqueKey_c7cf5e9d BOOLEAN;
  p_IsReadOnly_c7cf5e9d BOOLEAN;
  p_IsRequired_c7cf5e9d BOOLEAN;
  p_RelatedIntegrationObjectID_c7cf5e9d UUID;
  p_RelatedIntegrationObjectFieldName_c7cf5e9d VARCHAR(255);
  p_Sequence_c7cf5e9d INTEGER;
  p_Configuration_c7cf5e9d TEXT;
  p_Status_c7cf5e9d VARCHAR(25);
  p_IsCustom_c7cf5e9d BOOLEAN;
  p_MetadataSource_c7cf5e9d VARCHAR(20);
BEGIN
  p_ID_c7cf5e9d := '502F83B3-7D3C-4FD8-957E-14AA3D925BB8';
  p_IntegrationObjectID_c7cf5e9d := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_Name_c7cf5e9d := 'shortName';
  p_DisplayName_c7cf5e9d := 'Short Name';
  p_Description_c7cf5e9d := 'Abbreviated dimension value name.';
  p_Type_c7cf5e9d := 'TEXT';
  p_Length_c7cf5e9d := 128;
  p_AllowsNull_c7cf5e9d := TRUE;
  p_IsPrimaryKey_c7cf5e9d := FALSE;
  p_IsUniqueKey_c7cf5e9d := FALSE;
  p_IsReadOnly_c7cf5e9d := TRUE;
  p_IsRequired_c7cf5e9d := FALSE;
  p_Sequence_c7cf5e9d := 5;
  p_Status_c7cf5e9d := 'Active';
  p_IsCustom_c7cf5e9d := FALSE;
  p_MetadataSource_c7cf5e9d := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c7cf5e9d,
    'IntegrationObjectID', p_IntegrationObjectID_c7cf5e9d,
    'Name', p_Name_c7cf5e9d,
    'DisplayName', p_DisplayName_c7cf5e9d,
    'Description', p_Description_c7cf5e9d,
    'Category', p_Category_c7cf5e9d,
    'Type', p_Type_c7cf5e9d,
    'Length', p_Length_c7cf5e9d,
    'Precision', p_Precision_c7cf5e9d,
    'Scale', p_Scale_c7cf5e9d,
    'AllowsNull', p_AllowsNull_c7cf5e9d,
    'DefaultValue', p_DefaultValue_c7cf5e9d,
    'IsPrimaryKey', p_IsPrimaryKey_c7cf5e9d,
    'IsUniqueKey', p_IsUniqueKey_c7cf5e9d,
    'IsReadOnly', p_IsReadOnly_c7cf5e9d,
    'IsRequired', p_IsRequired_c7cf5e9d,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c7cf5e9d,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c7cf5e9d,
    'Sequence', p_Sequence_c7cf5e9d,
    'Configuration', p_Configuration_c7cf5e9d,
    'Status', p_Status_c7cf5e9d,
    'IsCustom', p_IsCustom_c7cf5e9d,
    'MetadataSource', p_MetadataSource_c7cf5e9d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c7cf5e9d, p_IntegrationObjectID := p_IntegrationObjectID_c7cf5e9d, p_Name := p_Name_c7cf5e9d, p_DisplayName := p_DisplayName_c7cf5e9d, p_Description := p_Description_c7cf5e9d, p_Category := p_Category_c7cf5e9d, p_Category_Clear := TRUE, p_Type := p_Type_c7cf5e9d, p_Length := p_Length_c7cf5e9d, p_Precision := p_Precision_c7cf5e9d, p_Precision_Clear := TRUE, p_Scale := p_Scale_c7cf5e9d, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c7cf5e9d, p_DefaultValue := p_DefaultValue_c7cf5e9d, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c7cf5e9d, p_IsUniqueKey := p_IsUniqueKey_c7cf5e9d, p_IsReadOnly := p_IsReadOnly_c7cf5e9d, p_IsRequired := p_IsRequired_c7cf5e9d, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c7cf5e9d, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c7cf5e9d, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c7cf5e9d, p_Configuration := p_Configuration_c7cf5e9d, p_Configuration_Clear := TRUE, p_Status := p_Status_c7cf5e9d, p_IsCustom := p_IsCustom_c7cf5e9d, p_MetadataSource := p_MetadataSource_c7cf5e9d);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_24b59ca8 UUID;
  p_IntegrationObjectID_24b59ca8 UUID;
  p_Name_24b59ca8 VARCHAR(255);
  p_DisplayName_24b59ca8 VARCHAR(255);
  p_Description_24b59ca8 TEXT;
  p_Category_24b59ca8 VARCHAR(100);
  p_Type_24b59ca8 VARCHAR(100);
  p_Length_24b59ca8 INTEGER;
  p_Precision_24b59ca8 INTEGER;
  p_Scale_24b59ca8 INTEGER;
  p_AllowsNull_24b59ca8 BOOLEAN;
  p_DefaultValue_24b59ca8 VARCHAR(255);
  p_IsPrimaryKey_24b59ca8 BOOLEAN;
  p_IsUniqueKey_24b59ca8 BOOLEAN;
  p_IsReadOnly_24b59ca8 BOOLEAN;
  p_IsRequired_24b59ca8 BOOLEAN;
  p_RelatedIntegrationObjectID_24b59ca8 UUID;
  p_RelatedIntegrationObjectFieldName_24b59ca8 VARCHAR(255);
  p_Sequence_24b59ca8 INTEGER;
  p_Configuration_24b59ca8 TEXT;
  p_Status_24b59ca8 VARCHAR(25);
  p_IsCustom_24b59ca8 BOOLEAN;
  p_MetadataSource_24b59ca8 VARCHAR(20);
BEGIN
  p_ID_24b59ca8 := '79E9288B-6CE5-4833-B905-4E33CB0B4FBF';
  p_IntegrationObjectID_24b59ca8 := '1E5C3003-5CD4-4E2F-B700-D850B82850AE';
  p_Name_24b59ca8 := 'description';
  p_DisplayName_24b59ca8 := 'Description';
  p_Description_24b59ca8 := 'Dimension value description text.';
  p_Type_24b59ca8 := 'TEXT';
  p_Length_24b59ca8 := 4000;
  p_AllowsNull_24b59ca8 := TRUE;
  p_IsPrimaryKey_24b59ca8 := FALSE;
  p_IsUniqueKey_24b59ca8 := FALSE;
  p_IsReadOnly_24b59ca8 := TRUE;
  p_IsRequired_24b59ca8 := FALSE;
  p_Sequence_24b59ca8 := 6;
  p_Status_24b59ca8 := 'Active';
  p_IsCustom_24b59ca8 := FALSE;
  p_MetadataSource_24b59ca8 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_24b59ca8,
    'IntegrationObjectID', p_IntegrationObjectID_24b59ca8,
    'Name', p_Name_24b59ca8,
    'DisplayName', p_DisplayName_24b59ca8,
    'Description', p_Description_24b59ca8,
    'Category', p_Category_24b59ca8,
    'Type', p_Type_24b59ca8,
    'Length', p_Length_24b59ca8,
    'Precision', p_Precision_24b59ca8,
    'Scale', p_Scale_24b59ca8,
    'AllowsNull', p_AllowsNull_24b59ca8,
    'DefaultValue', p_DefaultValue_24b59ca8,
    'IsPrimaryKey', p_IsPrimaryKey_24b59ca8,
    'IsUniqueKey', p_IsUniqueKey_24b59ca8,
    'IsReadOnly', p_IsReadOnly_24b59ca8,
    'IsRequired', p_IsRequired_24b59ca8,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_24b59ca8,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_24b59ca8,
    'Sequence', p_Sequence_24b59ca8,
    'Configuration', p_Configuration_24b59ca8,
    'Status', p_Status_24b59ca8,
    'IsCustom', p_IsCustom_24b59ca8,
    'MetadataSource', p_MetadataSource_24b59ca8
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_24b59ca8, p_IntegrationObjectID := p_IntegrationObjectID_24b59ca8, p_Name := p_Name_24b59ca8, p_DisplayName := p_DisplayName_24b59ca8, p_Description := p_Description_24b59ca8, p_Category := p_Category_24b59ca8, p_Category_Clear := TRUE, p_Type := p_Type_24b59ca8, p_Length := p_Length_24b59ca8, p_Precision := p_Precision_24b59ca8, p_Precision_Clear := TRUE, p_Scale := p_Scale_24b59ca8, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_24b59ca8, p_DefaultValue := p_DefaultValue_24b59ca8, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_24b59ca8, p_IsUniqueKey := p_IsUniqueKey_24b59ca8, p_IsReadOnly := p_IsReadOnly_24b59ca8, p_IsRequired := p_IsRequired_24b59ca8, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_24b59ca8, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_24b59ca8, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_24b59ca8, p_Configuration := p_Configuration_24b59ca8, p_Configuration_Clear := TRUE, p_Status := p_Status_24b59ca8, p_IsCustom := p_IsCustom_24b59ca8, p_MetadataSource := p_MetadataSource_24b59ca8);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e2bfb6a6 UUID;
  p_IntegrationObjectID_e2bfb6a6 UUID;
  p_Name_e2bfb6a6 VARCHAR(255);
  p_DisplayName_e2bfb6a6 VARCHAR(255);
  p_Description_e2bfb6a6 TEXT;
  p_Category_e2bfb6a6 VARCHAR(100);
  p_Type_e2bfb6a6 VARCHAR(100);
  p_Length_e2bfb6a6 INTEGER;
  p_Precision_e2bfb6a6 INTEGER;
  p_Scale_e2bfb6a6 INTEGER;
  p_AllowsNull_e2bfb6a6 BOOLEAN;
  p_DefaultValue_e2bfb6a6 VARCHAR(255);
  p_IsPrimaryKey_e2bfb6a6 BOOLEAN;
  p_IsUniqueKey_e2bfb6a6 BOOLEAN;
  p_IsReadOnly_e2bfb6a6 BOOLEAN;
  p_IsRequired_e2bfb6a6 BOOLEAN;
  p_RelatedIntegrationObjectID_e2bfb6a6 UUID;
  p_RelatedIntegrationObjectFieldName_e2bfb6a6 VARCHAR(255);
  p_Sequence_e2bfb6a6 INTEGER;
  p_Configuration_e2bfb6a6 TEXT;
  p_Status_e2bfb6a6 VARCHAR(25);
  p_IsCustom_e2bfb6a6 BOOLEAN;
  p_MetadataSource_e2bfb6a6 VARCHAR(20);
BEGIN
  p_ID_e2bfb6a6 := '1582CA58-D3BA-4EA3-AEFE-93335B01F784';
  p_IntegrationObjectID_e2bfb6a6 := 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B';
  p_Name_e2bfb6a6 := 'id';
  p_DisplayName_e2bfb6a6 := 'ID';
  p_Description_e2bfb6a6 := 'Internal dimension family ID.';
  p_Type_e2bfb6a6 := 'TEXT';
  p_Length_e2bfb6a6 := 64;
  p_AllowsNull_e2bfb6a6 := FALSE;
  p_IsPrimaryKey_e2bfb6a6 := TRUE;
  p_IsUniqueKey_e2bfb6a6 := TRUE;
  p_IsReadOnly_e2bfb6a6 := TRUE;
  p_IsRequired_e2bfb6a6 := TRUE;
  p_Sequence_e2bfb6a6 := 1;
  p_Status_e2bfb6a6 := 'Active';
  p_IsCustom_e2bfb6a6 := FALSE;
  p_MetadataSource_e2bfb6a6 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e2bfb6a6,
    'IntegrationObjectID', p_IntegrationObjectID_e2bfb6a6,
    'Name', p_Name_e2bfb6a6,
    'DisplayName', p_DisplayName_e2bfb6a6,
    'Description', p_Description_e2bfb6a6,
    'Category', p_Category_e2bfb6a6,
    'Type', p_Type_e2bfb6a6,
    'Length', p_Length_e2bfb6a6,
    'Precision', p_Precision_e2bfb6a6,
    'Scale', p_Scale_e2bfb6a6,
    'AllowsNull', p_AllowsNull_e2bfb6a6,
    'DefaultValue', p_DefaultValue_e2bfb6a6,
    'IsPrimaryKey', p_IsPrimaryKey_e2bfb6a6,
    'IsUniqueKey', p_IsUniqueKey_e2bfb6a6,
    'IsReadOnly', p_IsReadOnly_e2bfb6a6,
    'IsRequired', p_IsRequired_e2bfb6a6,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e2bfb6a6,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e2bfb6a6,
    'Sequence', p_Sequence_e2bfb6a6,
    'Configuration', p_Configuration_e2bfb6a6,
    'Status', p_Status_e2bfb6a6,
    'IsCustom', p_IsCustom_e2bfb6a6,
    'MetadataSource', p_MetadataSource_e2bfb6a6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e2bfb6a6, p_IntegrationObjectID := p_IntegrationObjectID_e2bfb6a6, p_Name := p_Name_e2bfb6a6, p_DisplayName := p_DisplayName_e2bfb6a6, p_Description := p_Description_e2bfb6a6, p_Category := p_Category_e2bfb6a6, p_Category_Clear := TRUE, p_Type := p_Type_e2bfb6a6, p_Length := p_Length_e2bfb6a6, p_Precision := p_Precision_e2bfb6a6, p_Precision_Clear := TRUE, p_Scale := p_Scale_e2bfb6a6, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e2bfb6a6, p_DefaultValue := p_DefaultValue_e2bfb6a6, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e2bfb6a6, p_IsUniqueKey := p_IsUniqueKey_e2bfb6a6, p_IsReadOnly := p_IsReadOnly_e2bfb6a6, p_IsRequired := p_IsRequired_e2bfb6a6, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e2bfb6a6, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e2bfb6a6, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e2bfb6a6, p_Configuration := p_Configuration_e2bfb6a6, p_Configuration_Clear := TRUE, p_Status := p_Status_e2bfb6a6, p_IsCustom := p_IsCustom_e2bfb6a6, p_MetadataSource := p_MetadataSource_e2bfb6a6);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_9f735fcd UUID;
  p_IntegrationObjectID_9f735fcd UUID;
  p_Name_9f735fcd VARCHAR(255);
  p_DisplayName_9f735fcd VARCHAR(255);
  p_Description_9f735fcd TEXT;
  p_Category_9f735fcd VARCHAR(100);
  p_Type_9f735fcd VARCHAR(100);
  p_Length_9f735fcd INTEGER;
  p_Precision_9f735fcd INTEGER;
  p_Scale_9f735fcd INTEGER;
  p_AllowsNull_9f735fcd BOOLEAN;
  p_DefaultValue_9f735fcd VARCHAR(255);
  p_IsPrimaryKey_9f735fcd BOOLEAN;
  p_IsUniqueKey_9f735fcd BOOLEAN;
  p_IsReadOnly_9f735fcd BOOLEAN;
  p_IsRequired_9f735fcd BOOLEAN;
  p_RelatedIntegrationObjectID_9f735fcd UUID;
  p_RelatedIntegrationObjectFieldName_9f735fcd VARCHAR(255);
  p_Sequence_9f735fcd INTEGER;
  p_Configuration_9f735fcd TEXT;
  p_Status_9f735fcd VARCHAR(25);
  p_IsCustom_9f735fcd BOOLEAN;
  p_MetadataSource_9f735fcd VARCHAR(20);
BEGIN
  p_ID_9f735fcd := '271DBE78-D6AC-47FC-9B3C-E6D7B8DFD7C0';
  p_IntegrationObjectID_9f735fcd := 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B';
  p_Name_9f735fcd := 'name';
  p_DisplayName_9f735fcd := 'Name';
  p_Description_9f735fcd := 'Dimension family name.';
  p_Type_9f735fcd := 'TEXT';
  p_Length_9f735fcd := 255;
  p_AllowsNull_9f735fcd := TRUE;
  p_IsPrimaryKey_9f735fcd := FALSE;
  p_IsUniqueKey_9f735fcd := FALSE;
  p_IsReadOnly_9f735fcd := TRUE;
  p_IsRequired_9f735fcd := FALSE;
  p_Sequence_9f735fcd := 2;
  p_Status_9f735fcd := 'Active';
  p_IsCustom_9f735fcd := FALSE;
  p_MetadataSource_9f735fcd := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_9f735fcd,
    'IntegrationObjectID', p_IntegrationObjectID_9f735fcd,
    'Name', p_Name_9f735fcd,
    'DisplayName', p_DisplayName_9f735fcd,
    'Description', p_Description_9f735fcd,
    'Category', p_Category_9f735fcd,
    'Type', p_Type_9f735fcd,
    'Length', p_Length_9f735fcd,
    'Precision', p_Precision_9f735fcd,
    'Scale', p_Scale_9f735fcd,
    'AllowsNull', p_AllowsNull_9f735fcd,
    'DefaultValue', p_DefaultValue_9f735fcd,
    'IsPrimaryKey', p_IsPrimaryKey_9f735fcd,
    'IsUniqueKey', p_IsUniqueKey_9f735fcd,
    'IsReadOnly', p_IsReadOnly_9f735fcd,
    'IsRequired', p_IsRequired_9f735fcd,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_9f735fcd,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_9f735fcd,
    'Sequence', p_Sequence_9f735fcd,
    'Configuration', p_Configuration_9f735fcd,
    'Status', p_Status_9f735fcd,
    'IsCustom', p_IsCustom_9f735fcd,
    'MetadataSource', p_MetadataSource_9f735fcd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_9f735fcd, p_IntegrationObjectID := p_IntegrationObjectID_9f735fcd, p_Name := p_Name_9f735fcd, p_DisplayName := p_DisplayName_9f735fcd, p_Description := p_Description_9f735fcd, p_Category := p_Category_9f735fcd, p_Category_Clear := TRUE, p_Type := p_Type_9f735fcd, p_Length := p_Length_9f735fcd, p_Precision := p_Precision_9f735fcd, p_Precision_Clear := TRUE, p_Scale := p_Scale_9f735fcd, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_9f735fcd, p_DefaultValue := p_DefaultValue_9f735fcd, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_9f735fcd, p_IsUniqueKey := p_IsUniqueKey_9f735fcd, p_IsReadOnly := p_IsReadOnly_9f735fcd, p_IsRequired := p_IsRequired_9f735fcd, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_9f735fcd, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_9f735fcd, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_9f735fcd, p_Configuration := p_Configuration_9f735fcd, p_Configuration_Clear := TRUE, p_Status := p_Status_9f735fcd, p_IsCustom := p_IsCustom_9f735fcd, p_MetadataSource := p_MetadataSource_9f735fcd);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f6cad6d6 UUID;
  p_IntegrationObjectID_f6cad6d6 UUID;
  p_Name_f6cad6d6 VARCHAR(255);
  p_DisplayName_f6cad6d6 VARCHAR(255);
  p_Description_f6cad6d6 TEXT;
  p_Category_f6cad6d6 VARCHAR(100);
  p_Type_f6cad6d6 VARCHAR(100);
  p_Length_f6cad6d6 INTEGER;
  p_Precision_f6cad6d6 INTEGER;
  p_Scale_f6cad6d6 INTEGER;
  p_AllowsNull_f6cad6d6 BOOLEAN;
  p_DefaultValue_f6cad6d6 VARCHAR(255);
  p_IsPrimaryKey_f6cad6d6 BOOLEAN;
  p_IsUniqueKey_f6cad6d6 BOOLEAN;
  p_IsReadOnly_f6cad6d6 BOOLEAN;
  p_IsRequired_f6cad6d6 BOOLEAN;
  p_RelatedIntegrationObjectID_f6cad6d6 UUID;
  p_RelatedIntegrationObjectFieldName_f6cad6d6 VARCHAR(255);
  p_Sequence_f6cad6d6 INTEGER;
  p_Configuration_f6cad6d6 TEXT;
  p_Status_f6cad6d6 VARCHAR(25);
  p_IsCustom_f6cad6d6 BOOLEAN;
  p_MetadataSource_f6cad6d6 VARCHAR(20);
BEGIN
  p_ID_f6cad6d6 := '8FAFF328-2323-493E-82EC-D497B3FADFB4';
  p_IntegrationObjectID_f6cad6d6 := 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B';
  p_Name_f6cad6d6 := 'accounts';
  p_DisplayName_f6cad6d6 := 'Accounts';
  p_Description_f6cad6d6 := 'Account IDs or codes assigned to this family.';
  p_Type_f6cad6d6 := 'TEXT';
  p_Length_f6cad6d6 := 4000;
  p_AllowsNull_f6cad6d6 := TRUE;
  p_IsPrimaryKey_f6cad6d6 := FALSE;
  p_IsUniqueKey_f6cad6d6 := FALSE;
  p_IsReadOnly_f6cad6d6 := TRUE;
  p_IsRequired_f6cad6d6 := FALSE;
  p_Sequence_f6cad6d6 := 3;
  p_Status_f6cad6d6 := 'Active';
  p_IsCustom_f6cad6d6 := FALSE;
  p_MetadataSource_f6cad6d6 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f6cad6d6,
    'IntegrationObjectID', p_IntegrationObjectID_f6cad6d6,
    'Name', p_Name_f6cad6d6,
    'DisplayName', p_DisplayName_f6cad6d6,
    'Description', p_Description_f6cad6d6,
    'Category', p_Category_f6cad6d6,
    'Type', p_Type_f6cad6d6,
    'Length', p_Length_f6cad6d6,
    'Precision', p_Precision_f6cad6d6,
    'Scale', p_Scale_f6cad6d6,
    'AllowsNull', p_AllowsNull_f6cad6d6,
    'DefaultValue', p_DefaultValue_f6cad6d6,
    'IsPrimaryKey', p_IsPrimaryKey_f6cad6d6,
    'IsUniqueKey', p_IsUniqueKey_f6cad6d6,
    'IsReadOnly', p_IsReadOnly_f6cad6d6,
    'IsRequired', p_IsRequired_f6cad6d6,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f6cad6d6,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f6cad6d6,
    'Sequence', p_Sequence_f6cad6d6,
    'Configuration', p_Configuration_f6cad6d6,
    'Status', p_Status_f6cad6d6,
    'IsCustom', p_IsCustom_f6cad6d6,
    'MetadataSource', p_MetadataSource_f6cad6d6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f6cad6d6, p_IntegrationObjectID := p_IntegrationObjectID_f6cad6d6, p_Name := p_Name_f6cad6d6, p_DisplayName := p_DisplayName_f6cad6d6, p_Description := p_Description_f6cad6d6, p_Category := p_Category_f6cad6d6, p_Category_Clear := TRUE, p_Type := p_Type_f6cad6d6, p_Length := p_Length_f6cad6d6, p_Precision := p_Precision_f6cad6d6, p_Precision_Clear := TRUE, p_Scale := p_Scale_f6cad6d6, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f6cad6d6, p_DefaultValue := p_DefaultValue_f6cad6d6, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f6cad6d6, p_IsUniqueKey := p_IsUniqueKey_f6cad6d6, p_IsReadOnly := p_IsReadOnly_f6cad6d6, p_IsRequired := p_IsRequired_f6cad6d6, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f6cad6d6, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f6cad6d6, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f6cad6d6, p_Configuration := p_Configuration_f6cad6d6, p_Configuration_Clear := TRUE, p_Status := p_Status_f6cad6d6, p_IsCustom := p_IsCustom_f6cad6d6, p_MetadataSource := p_MetadataSource_f6cad6d6);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_ca2f94bb UUID;
  p_IntegrationObjectID_ca2f94bb UUID;
  p_Name_ca2f94bb VARCHAR(255);
  p_DisplayName_ca2f94bb VARCHAR(255);
  p_Description_ca2f94bb TEXT;
  p_Category_ca2f94bb VARCHAR(100);
  p_Type_ca2f94bb VARCHAR(100);
  p_Length_ca2f94bb INTEGER;
  p_Precision_ca2f94bb INTEGER;
  p_Scale_ca2f94bb INTEGER;
  p_AllowsNull_ca2f94bb BOOLEAN;
  p_DefaultValue_ca2f94bb VARCHAR(255);
  p_IsPrimaryKey_ca2f94bb BOOLEAN;
  p_IsUniqueKey_ca2f94bb BOOLEAN;
  p_IsReadOnly_ca2f94bb BOOLEAN;
  p_IsRequired_ca2f94bb BOOLEAN;
  p_RelatedIntegrationObjectID_ca2f94bb UUID;
  p_RelatedIntegrationObjectFieldName_ca2f94bb VARCHAR(255);
  p_Sequence_ca2f94bb INTEGER;
  p_Configuration_ca2f94bb TEXT;
  p_Status_ca2f94bb VARCHAR(25);
  p_IsCustom_ca2f94bb BOOLEAN;
  p_MetadataSource_ca2f94bb VARCHAR(20);
BEGIN
  p_ID_ca2f94bb := '3640B0D4-4A16-4391-AC36-8303ADDAC5CF';
  p_IntegrationObjectID_ca2f94bb := 'A7D99191-62D7-4FE0-9DC2-DDC8130BEF6B';
  p_Name_ca2f94bb := 'dimensions';
  p_DisplayName_ca2f94bb := 'Dimensions';
  p_Description_ca2f94bb := 'Dimension IDs or codes assigned to this family.';
  p_Type_ca2f94bb := 'TEXT';
  p_Length_ca2f94bb := 4000;
  p_AllowsNull_ca2f94bb := TRUE;
  p_IsPrimaryKey_ca2f94bb := FALSE;
  p_IsUniqueKey_ca2f94bb := FALSE;
  p_IsReadOnly_ca2f94bb := TRUE;
  p_IsRequired_ca2f94bb := FALSE;
  p_Sequence_ca2f94bb := 4;
  p_Status_ca2f94bb := 'Active';
  p_IsCustom_ca2f94bb := FALSE;
  p_MetadataSource_ca2f94bb := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_ca2f94bb,
    'IntegrationObjectID', p_IntegrationObjectID_ca2f94bb,
    'Name', p_Name_ca2f94bb,
    'DisplayName', p_DisplayName_ca2f94bb,
    'Description', p_Description_ca2f94bb,
    'Category', p_Category_ca2f94bb,
    'Type', p_Type_ca2f94bb,
    'Length', p_Length_ca2f94bb,
    'Precision', p_Precision_ca2f94bb,
    'Scale', p_Scale_ca2f94bb,
    'AllowsNull', p_AllowsNull_ca2f94bb,
    'DefaultValue', p_DefaultValue_ca2f94bb,
    'IsPrimaryKey', p_IsPrimaryKey_ca2f94bb,
    'IsUniqueKey', p_IsUniqueKey_ca2f94bb,
    'IsReadOnly', p_IsReadOnly_ca2f94bb,
    'IsRequired', p_IsRequired_ca2f94bb,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_ca2f94bb,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_ca2f94bb,
    'Sequence', p_Sequence_ca2f94bb,
    'Configuration', p_Configuration_ca2f94bb,
    'Status', p_Status_ca2f94bb,
    'IsCustom', p_IsCustom_ca2f94bb,
    'MetadataSource', p_MetadataSource_ca2f94bb
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_ca2f94bb, p_IntegrationObjectID := p_IntegrationObjectID_ca2f94bb, p_Name := p_Name_ca2f94bb, p_DisplayName := p_DisplayName_ca2f94bb, p_Description := p_Description_ca2f94bb, p_Category := p_Category_ca2f94bb, p_Category_Clear := TRUE, p_Type := p_Type_ca2f94bb, p_Length := p_Length_ca2f94bb, p_Precision := p_Precision_ca2f94bb, p_Precision_Clear := TRUE, p_Scale := p_Scale_ca2f94bb, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_ca2f94bb, p_DefaultValue := p_DefaultValue_ca2f94bb, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_ca2f94bb, p_IsUniqueKey := p_IsUniqueKey_ca2f94bb, p_IsReadOnly := p_IsReadOnly_ca2f94bb, p_IsRequired := p_IsRequired_ca2f94bb, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_ca2f94bb, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_ca2f94bb, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_ca2f94bb, p_Configuration := p_Configuration_ca2f94bb, p_Configuration_Clear := TRUE, p_Status := p_Status_ca2f94bb, p_IsCustom := p_IsCustom_ca2f94bb, p_MetadataSource := p_MetadataSource_ca2f94bb);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_51406b90 UUID;
  p_IntegrationObjectID_51406b90 UUID;
  p_Name_51406b90 VARCHAR(255);
  p_DisplayName_51406b90 VARCHAR(255);
  p_Description_51406b90 TEXT;
  p_Category_51406b90 VARCHAR(100);
  p_Type_51406b90 VARCHAR(100);
  p_Length_51406b90 INTEGER;
  p_Precision_51406b90 INTEGER;
  p_Scale_51406b90 INTEGER;
  p_AllowsNull_51406b90 BOOLEAN;
  p_DefaultValue_51406b90 VARCHAR(255);
  p_IsPrimaryKey_51406b90 BOOLEAN;
  p_IsUniqueKey_51406b90 BOOLEAN;
  p_IsReadOnly_51406b90 BOOLEAN;
  p_IsRequired_51406b90 BOOLEAN;
  p_RelatedIntegrationObjectID_51406b90 UUID;
  p_RelatedIntegrationObjectFieldName_51406b90 VARCHAR(255);
  p_Sequence_51406b90 INTEGER;
  p_Configuration_51406b90 TEXT;
  p_Status_51406b90 VARCHAR(25);
  p_IsCustom_51406b90 BOOLEAN;
  p_MetadataSource_51406b90 VARCHAR(20);
BEGIN
  p_ID_51406b90 := '80B83D09-AFCE-41FB-96C1-F0427BD74E43';
  p_IntegrationObjectID_51406b90 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_51406b90 := 'id';
  p_DisplayName_51406b90 := 'ID';
  p_Description_51406b90 := 'Internal Adaptive attribute ID.';
  p_Type_51406b90 := 'TEXT';
  p_Length_51406b90 := 64;
  p_AllowsNull_51406b90 := FALSE;
  p_IsPrimaryKey_51406b90 := TRUE;
  p_IsUniqueKey_51406b90 := TRUE;
  p_IsReadOnly_51406b90 := TRUE;
  p_IsRequired_51406b90 := TRUE;
  p_Sequence_51406b90 := 1;
  p_Status_51406b90 := 'Active';
  p_IsCustom_51406b90 := FALSE;
  p_MetadataSource_51406b90 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_51406b90,
    'IntegrationObjectID', p_IntegrationObjectID_51406b90,
    'Name', p_Name_51406b90,
    'DisplayName', p_DisplayName_51406b90,
    'Description', p_Description_51406b90,
    'Category', p_Category_51406b90,
    'Type', p_Type_51406b90,
    'Length', p_Length_51406b90,
    'Precision', p_Precision_51406b90,
    'Scale', p_Scale_51406b90,
    'AllowsNull', p_AllowsNull_51406b90,
    'DefaultValue', p_DefaultValue_51406b90,
    'IsPrimaryKey', p_IsPrimaryKey_51406b90,
    'IsUniqueKey', p_IsUniqueKey_51406b90,
    'IsReadOnly', p_IsReadOnly_51406b90,
    'IsRequired', p_IsRequired_51406b90,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_51406b90,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_51406b90,
    'Sequence', p_Sequence_51406b90,
    'Configuration', p_Configuration_51406b90,
    'Status', p_Status_51406b90,
    'IsCustom', p_IsCustom_51406b90,
    'MetadataSource', p_MetadataSource_51406b90
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_51406b90, p_IntegrationObjectID := p_IntegrationObjectID_51406b90, p_Name := p_Name_51406b90, p_DisplayName := p_DisplayName_51406b90, p_Description := p_Description_51406b90, p_Category := p_Category_51406b90, p_Category_Clear := TRUE, p_Type := p_Type_51406b90, p_Length := p_Length_51406b90, p_Precision := p_Precision_51406b90, p_Precision_Clear := TRUE, p_Scale := p_Scale_51406b90, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_51406b90, p_DefaultValue := p_DefaultValue_51406b90, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_51406b90, p_IsUniqueKey := p_IsUniqueKey_51406b90, p_IsReadOnly := p_IsReadOnly_51406b90, p_IsRequired := p_IsRequired_51406b90, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_51406b90, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_51406b90, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_51406b90, p_Configuration := p_Configuration_51406b90, p_Configuration_Clear := TRUE, p_Status := p_Status_51406b90, p_IsCustom := p_IsCustom_51406b90, p_MetadataSource := p_MetadataSource_51406b90);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_310c9634 UUID;
  p_IntegrationObjectID_310c9634 UUID;
  p_Name_310c9634 VARCHAR(255);
  p_DisplayName_310c9634 VARCHAR(255);
  p_Description_310c9634 TEXT;
  p_Category_310c9634 VARCHAR(100);
  p_Type_310c9634 VARCHAR(100);
  p_Length_310c9634 INTEGER;
  p_Precision_310c9634 INTEGER;
  p_Scale_310c9634 INTEGER;
  p_AllowsNull_310c9634 BOOLEAN;
  p_DefaultValue_310c9634 VARCHAR(255);
  p_IsPrimaryKey_310c9634 BOOLEAN;
  p_IsUniqueKey_310c9634 BOOLEAN;
  p_IsReadOnly_310c9634 BOOLEAN;
  p_IsRequired_310c9634 BOOLEAN;
  p_RelatedIntegrationObjectID_310c9634 UUID;
  p_RelatedIntegrationObjectFieldName_310c9634 VARCHAR(255);
  p_Sequence_310c9634 INTEGER;
  p_Configuration_310c9634 TEXT;
  p_Status_310c9634 VARCHAR(25);
  p_IsCustom_310c9634 BOOLEAN;
  p_MetadataSource_310c9634 VARCHAR(20);
BEGIN
  p_ID_310c9634 := '242A1A74-CAC6-4196-8FB4-6F41966A668D';
  p_IntegrationObjectID_310c9634 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_310c9634 := 'code';
  p_DisplayName_310c9634 := 'Code';
  p_Description_310c9634 := 'Attribute code identifier.';
  p_Type_310c9634 := 'TEXT';
  p_Length_310c9634 := 128;
  p_AllowsNull_310c9634 := TRUE;
  p_IsPrimaryKey_310c9634 := FALSE;
  p_IsUniqueKey_310c9634 := FALSE;
  p_IsReadOnly_310c9634 := TRUE;
  p_IsRequired_310c9634 := FALSE;
  p_Sequence_310c9634 := 2;
  p_Status_310c9634 := 'Active';
  p_IsCustom_310c9634 := FALSE;
  p_MetadataSource_310c9634 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_310c9634,
    'IntegrationObjectID', p_IntegrationObjectID_310c9634,
    'Name', p_Name_310c9634,
    'DisplayName', p_DisplayName_310c9634,
    'Description', p_Description_310c9634,
    'Category', p_Category_310c9634,
    'Type', p_Type_310c9634,
    'Length', p_Length_310c9634,
    'Precision', p_Precision_310c9634,
    'Scale', p_Scale_310c9634,
    'AllowsNull', p_AllowsNull_310c9634,
    'DefaultValue', p_DefaultValue_310c9634,
    'IsPrimaryKey', p_IsPrimaryKey_310c9634,
    'IsUniqueKey', p_IsUniqueKey_310c9634,
    'IsReadOnly', p_IsReadOnly_310c9634,
    'IsRequired', p_IsRequired_310c9634,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_310c9634,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_310c9634,
    'Sequence', p_Sequence_310c9634,
    'Configuration', p_Configuration_310c9634,
    'Status', p_Status_310c9634,
    'IsCustom', p_IsCustom_310c9634,
    'MetadataSource', p_MetadataSource_310c9634
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_310c9634, p_IntegrationObjectID := p_IntegrationObjectID_310c9634, p_Name := p_Name_310c9634, p_DisplayName := p_DisplayName_310c9634, p_Description := p_Description_310c9634, p_Category := p_Category_310c9634, p_Category_Clear := TRUE, p_Type := p_Type_310c9634, p_Length := p_Length_310c9634, p_Precision := p_Precision_310c9634, p_Precision_Clear := TRUE, p_Scale := p_Scale_310c9634, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_310c9634, p_DefaultValue := p_DefaultValue_310c9634, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_310c9634, p_IsUniqueKey := p_IsUniqueKey_310c9634, p_IsReadOnly := p_IsReadOnly_310c9634, p_IsRequired := p_IsRequired_310c9634, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_310c9634, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_310c9634, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_310c9634, p_Configuration := p_Configuration_310c9634, p_Configuration_Clear := TRUE, p_Status := p_Status_310c9634, p_IsCustom := p_IsCustom_310c9634, p_MetadataSource := p_MetadataSource_310c9634);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c324425a UUID;
  p_IntegrationObjectID_c324425a UUID;
  p_Name_c324425a VARCHAR(255);
  p_DisplayName_c324425a VARCHAR(255);
  p_Description_c324425a TEXT;
  p_Category_c324425a VARCHAR(100);
  p_Type_c324425a VARCHAR(100);
  p_Length_c324425a INTEGER;
  p_Precision_c324425a INTEGER;
  p_Scale_c324425a INTEGER;
  p_AllowsNull_c324425a BOOLEAN;
  p_DefaultValue_c324425a VARCHAR(255);
  p_IsPrimaryKey_c324425a BOOLEAN;
  p_IsUniqueKey_c324425a BOOLEAN;
  p_IsReadOnly_c324425a BOOLEAN;
  p_IsRequired_c324425a BOOLEAN;
  p_RelatedIntegrationObjectID_c324425a UUID;
  p_RelatedIntegrationObjectFieldName_c324425a VARCHAR(255);
  p_Sequence_c324425a INTEGER;
  p_Configuration_c324425a TEXT;
  p_Status_c324425a VARCHAR(25);
  p_IsCustom_c324425a BOOLEAN;
  p_MetadataSource_c324425a VARCHAR(20);
BEGIN
  p_ID_c324425a := '0955D5D2-5B00-4AA5-9A26-97AEFE2E32E6';
  p_IntegrationObjectID_c324425a := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_c324425a := 'name';
  p_DisplayName_c324425a := 'Name';
  p_Description_c324425a := 'Attribute display name.';
  p_Type_c324425a := 'TEXT';
  p_Length_c324425a := 255;
  p_AllowsNull_c324425a := TRUE;
  p_IsPrimaryKey_c324425a := FALSE;
  p_IsUniqueKey_c324425a := FALSE;
  p_IsReadOnly_c324425a := TRUE;
  p_IsRequired_c324425a := FALSE;
  p_Sequence_c324425a := 3;
  p_Status_c324425a := 'Active';
  p_IsCustom_c324425a := FALSE;
  p_MetadataSource_c324425a := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_c324425a,
    'IntegrationObjectID', p_IntegrationObjectID_c324425a,
    'Name', p_Name_c324425a,
    'DisplayName', p_DisplayName_c324425a,
    'Description', p_Description_c324425a,
    'Category', p_Category_c324425a,
    'Type', p_Type_c324425a,
    'Length', p_Length_c324425a,
    'Precision', p_Precision_c324425a,
    'Scale', p_Scale_c324425a,
    'AllowsNull', p_AllowsNull_c324425a,
    'DefaultValue', p_DefaultValue_c324425a,
    'IsPrimaryKey', p_IsPrimaryKey_c324425a,
    'IsUniqueKey', p_IsUniqueKey_c324425a,
    'IsReadOnly', p_IsReadOnly_c324425a,
    'IsRequired', p_IsRequired_c324425a,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_c324425a,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_c324425a,
    'Sequence', p_Sequence_c324425a,
    'Configuration', p_Configuration_c324425a,
    'Status', p_Status_c324425a,
    'IsCustom', p_IsCustom_c324425a,
    'MetadataSource', p_MetadataSource_c324425a
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c324425a, p_IntegrationObjectID := p_IntegrationObjectID_c324425a, p_Name := p_Name_c324425a, p_DisplayName := p_DisplayName_c324425a, p_Description := p_Description_c324425a, p_Category := p_Category_c324425a, p_Category_Clear := TRUE, p_Type := p_Type_c324425a, p_Length := p_Length_c324425a, p_Precision := p_Precision_c324425a, p_Precision_Clear := TRUE, p_Scale := p_Scale_c324425a, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c324425a, p_DefaultValue := p_DefaultValue_c324425a, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c324425a, p_IsUniqueKey := p_IsUniqueKey_c324425a, p_IsReadOnly := p_IsReadOnly_c324425a, p_IsRequired := p_IsRequired_c324425a, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c324425a, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c324425a, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c324425a, p_Configuration := p_Configuration_c324425a, p_Configuration_Clear := TRUE, p_Status := p_Status_c324425a, p_IsCustom := p_IsCustom_c324425a, p_MetadataSource := p_MetadataSource_c324425a);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_2c7949a7 UUID;
  p_IntegrationObjectID_2c7949a7 UUID;
  p_Name_2c7949a7 VARCHAR(255);
  p_DisplayName_2c7949a7 VARCHAR(255);
  p_Description_2c7949a7 TEXT;
  p_Category_2c7949a7 VARCHAR(100);
  p_Type_2c7949a7 VARCHAR(100);
  p_Length_2c7949a7 INTEGER;
  p_Precision_2c7949a7 INTEGER;
  p_Scale_2c7949a7 INTEGER;
  p_AllowsNull_2c7949a7 BOOLEAN;
  p_DefaultValue_2c7949a7 VARCHAR(255);
  p_IsPrimaryKey_2c7949a7 BOOLEAN;
  p_IsUniqueKey_2c7949a7 BOOLEAN;
  p_IsReadOnly_2c7949a7 BOOLEAN;
  p_IsRequired_2c7949a7 BOOLEAN;
  p_RelatedIntegrationObjectID_2c7949a7 UUID;
  p_RelatedIntegrationObjectFieldName_2c7949a7 VARCHAR(255);
  p_Sequence_2c7949a7 INTEGER;
  p_Configuration_2c7949a7 TEXT;
  p_Status_2c7949a7 VARCHAR(25);
  p_IsCustom_2c7949a7 BOOLEAN;
  p_MetadataSource_2c7949a7 VARCHAR(20);
BEGIN
  p_ID_2c7949a7 := '2F7CDD63-9333-449D-AB94-F79EA8800AD4';
  p_IntegrationObjectID_2c7949a7 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_2c7949a7 := 'type';
  p_DisplayName_2c7949a7 := 'Type';
  p_Description_2c7949a7 := 'Target object type for this attribute (for example, LEVEL or ACCOUNT).';
  p_Type_2c7949a7 := 'TEXT';
  p_Length_2c7949a7 := 64;
  p_AllowsNull_2c7949a7 := TRUE;
  p_IsPrimaryKey_2c7949a7 := FALSE;
  p_IsUniqueKey_2c7949a7 := FALSE;
  p_IsReadOnly_2c7949a7 := TRUE;
  p_IsRequired_2c7949a7 := FALSE;
  p_Sequence_2c7949a7 := 4;
  p_Status_2c7949a7 := 'Active';
  p_IsCustom_2c7949a7 := FALSE;
  p_MetadataSource_2c7949a7 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_2c7949a7,
    'IntegrationObjectID', p_IntegrationObjectID_2c7949a7,
    'Name', p_Name_2c7949a7,
    'DisplayName', p_DisplayName_2c7949a7,
    'Description', p_Description_2c7949a7,
    'Category', p_Category_2c7949a7,
    'Type', p_Type_2c7949a7,
    'Length', p_Length_2c7949a7,
    'Precision', p_Precision_2c7949a7,
    'Scale', p_Scale_2c7949a7,
    'AllowsNull', p_AllowsNull_2c7949a7,
    'DefaultValue', p_DefaultValue_2c7949a7,
    'IsPrimaryKey', p_IsPrimaryKey_2c7949a7,
    'IsUniqueKey', p_IsUniqueKey_2c7949a7,
    'IsReadOnly', p_IsReadOnly_2c7949a7,
    'IsRequired', p_IsRequired_2c7949a7,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_2c7949a7,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_2c7949a7,
    'Sequence', p_Sequence_2c7949a7,
    'Configuration', p_Configuration_2c7949a7,
    'Status', p_Status_2c7949a7,
    'IsCustom', p_IsCustom_2c7949a7,
    'MetadataSource', p_MetadataSource_2c7949a7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_2c7949a7, p_IntegrationObjectID := p_IntegrationObjectID_2c7949a7, p_Name := p_Name_2c7949a7, p_DisplayName := p_DisplayName_2c7949a7, p_Description := p_Description_2c7949a7, p_Category := p_Category_2c7949a7, p_Category_Clear := TRUE, p_Type := p_Type_2c7949a7, p_Length := p_Length_2c7949a7, p_Precision := p_Precision_2c7949a7, p_Precision_Clear := TRUE, p_Scale := p_Scale_2c7949a7, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_2c7949a7, p_DefaultValue := p_DefaultValue_2c7949a7, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_2c7949a7, p_IsUniqueKey := p_IsUniqueKey_2c7949a7, p_IsReadOnly := p_IsReadOnly_2c7949a7, p_IsRequired := p_IsRequired_2c7949a7, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_2c7949a7, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_2c7949a7, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_2c7949a7, p_Configuration := p_Configuration_2c7949a7, p_Configuration_Clear := TRUE, p_Status := p_Status_2c7949a7, p_IsCustom := p_IsCustom_2c7949a7, p_MetadataSource := p_MetadataSource_2c7949a7);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_3f3c55e6 UUID;
  p_IntegrationObjectID_3f3c55e6 UUID;
  p_Name_3f3c55e6 VARCHAR(255);
  p_DisplayName_3f3c55e6 VARCHAR(255);
  p_Description_3f3c55e6 TEXT;
  p_Category_3f3c55e6 VARCHAR(100);
  p_Type_3f3c55e6 VARCHAR(100);
  p_Length_3f3c55e6 INTEGER;
  p_Precision_3f3c55e6 INTEGER;
  p_Scale_3f3c55e6 INTEGER;
  p_AllowsNull_3f3c55e6 BOOLEAN;
  p_DefaultValue_3f3c55e6 VARCHAR(255);
  p_IsPrimaryKey_3f3c55e6 BOOLEAN;
  p_IsUniqueKey_3f3c55e6 BOOLEAN;
  p_IsReadOnly_3f3c55e6 BOOLEAN;
  p_IsRequired_3f3c55e6 BOOLEAN;
  p_RelatedIntegrationObjectID_3f3c55e6 UUID;
  p_RelatedIntegrationObjectFieldName_3f3c55e6 VARCHAR(255);
  p_Sequence_3f3c55e6 INTEGER;
  p_Configuration_3f3c55e6 TEXT;
  p_Status_3f3c55e6 VARCHAR(25);
  p_IsCustom_3f3c55e6 BOOLEAN;
  p_MetadataSource_3f3c55e6 VARCHAR(20);
BEGIN
  p_ID_3f3c55e6 := '6823CC3E-A7F4-4B34-80EB-C1F9E747EBFB';
  p_IntegrationObjectID_3f3c55e6 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_3f3c55e6 := 'autoCreate';
  p_DisplayName_3f3c55e6 := 'Auto Create';
  p_Description_3f3c55e6 := 'Whether missing values are auto-created on import.';
  p_Type_3f3c55e6 := 'boolean';
  p_AllowsNull_3f3c55e6 := TRUE;
  p_IsPrimaryKey_3f3c55e6 := FALSE;
  p_IsUniqueKey_3f3c55e6 := FALSE;
  p_IsReadOnly_3f3c55e6 := TRUE;
  p_IsRequired_3f3c55e6 := FALSE;
  p_Sequence_3f3c55e6 := 5;
  p_Status_3f3c55e6 := 'Active';
  p_IsCustom_3f3c55e6 := FALSE;
  p_MetadataSource_3f3c55e6 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_3f3c55e6,
    'IntegrationObjectID', p_IntegrationObjectID_3f3c55e6,
    'Name', p_Name_3f3c55e6,
    'DisplayName', p_DisplayName_3f3c55e6,
    'Description', p_Description_3f3c55e6,
    'Category', p_Category_3f3c55e6,
    'Type', p_Type_3f3c55e6,
    'Length', p_Length_3f3c55e6,
    'Precision', p_Precision_3f3c55e6,
    'Scale', p_Scale_3f3c55e6,
    'AllowsNull', p_AllowsNull_3f3c55e6,
    'DefaultValue', p_DefaultValue_3f3c55e6,
    'IsPrimaryKey', p_IsPrimaryKey_3f3c55e6,
    'IsUniqueKey', p_IsUniqueKey_3f3c55e6,
    'IsReadOnly', p_IsReadOnly_3f3c55e6,
    'IsRequired', p_IsRequired_3f3c55e6,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_3f3c55e6,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_3f3c55e6,
    'Sequence', p_Sequence_3f3c55e6,
    'Configuration', p_Configuration_3f3c55e6,
    'Status', p_Status_3f3c55e6,
    'IsCustom', p_IsCustom_3f3c55e6,
    'MetadataSource', p_MetadataSource_3f3c55e6
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_3f3c55e6, p_IntegrationObjectID := p_IntegrationObjectID_3f3c55e6, p_Name := p_Name_3f3c55e6, p_DisplayName := p_DisplayName_3f3c55e6, p_Description := p_Description_3f3c55e6, p_Category := p_Category_3f3c55e6, p_Category_Clear := TRUE, p_Type := p_Type_3f3c55e6, p_Length := p_Length_3f3c55e6, p_Length_Clear := TRUE, p_Precision := p_Precision_3f3c55e6, p_Precision_Clear := TRUE, p_Scale := p_Scale_3f3c55e6, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_3f3c55e6, p_DefaultValue := p_DefaultValue_3f3c55e6, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_3f3c55e6, p_IsUniqueKey := p_IsUniqueKey_3f3c55e6, p_IsReadOnly := p_IsReadOnly_3f3c55e6, p_IsRequired := p_IsRequired_3f3c55e6, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_3f3c55e6, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_3f3c55e6, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_3f3c55e6, p_Configuration := p_Configuration_3f3c55e6, p_Configuration_Clear := TRUE, p_Status := p_Status_3f3c55e6, p_IsCustom := p_IsCustom_3f3c55e6, p_MetadataSource := p_MetadataSource_3f3c55e6);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_05ab6926 UUID;
  p_IntegrationObjectID_05ab6926 UUID;
  p_Name_05ab6926 VARCHAR(255);
  p_DisplayName_05ab6926 VARCHAR(255);
  p_Description_05ab6926 TEXT;
  p_Category_05ab6926 VARCHAR(100);
  p_Type_05ab6926 VARCHAR(100);
  p_Length_05ab6926 INTEGER;
  p_Precision_05ab6926 INTEGER;
  p_Scale_05ab6926 INTEGER;
  p_AllowsNull_05ab6926 BOOLEAN;
  p_DefaultValue_05ab6926 VARCHAR(255);
  p_IsPrimaryKey_05ab6926 BOOLEAN;
  p_IsUniqueKey_05ab6926 BOOLEAN;
  p_IsReadOnly_05ab6926 BOOLEAN;
  p_IsRequired_05ab6926 BOOLEAN;
  p_RelatedIntegrationObjectID_05ab6926 UUID;
  p_RelatedIntegrationObjectFieldName_05ab6926 VARCHAR(255);
  p_Sequence_05ab6926 INTEGER;
  p_Configuration_05ab6926 TEXT;
  p_Status_05ab6926 VARCHAR(25);
  p_IsCustom_05ab6926 BOOLEAN;
  p_MetadataSource_05ab6926 VARCHAR(20);
BEGIN
  p_ID_05ab6926 := '48F953D1-25F7-417A-9032-9662AF0B0822';
  p_IntegrationObjectID_05ab6926 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_05ab6926 := 'keepSorted';
  p_DisplayName_05ab6926 := 'Keep Sorted';
  p_Description_05ab6926 := 'Whether attribute values are kept sorted.';
  p_Type_05ab6926 := 'boolean';
  p_AllowsNull_05ab6926 := TRUE;
  p_IsPrimaryKey_05ab6926 := FALSE;
  p_IsUniqueKey_05ab6926 := FALSE;
  p_IsReadOnly_05ab6926 := TRUE;
  p_IsRequired_05ab6926 := FALSE;
  p_Sequence_05ab6926 := 6;
  p_Status_05ab6926 := 'Active';
  p_IsCustom_05ab6926 := FALSE;
  p_MetadataSource_05ab6926 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_05ab6926,
    'IntegrationObjectID', p_IntegrationObjectID_05ab6926,
    'Name', p_Name_05ab6926,
    'DisplayName', p_DisplayName_05ab6926,
    'Description', p_Description_05ab6926,
    'Category', p_Category_05ab6926,
    'Type', p_Type_05ab6926,
    'Length', p_Length_05ab6926,
    'Precision', p_Precision_05ab6926,
    'Scale', p_Scale_05ab6926,
    'AllowsNull', p_AllowsNull_05ab6926,
    'DefaultValue', p_DefaultValue_05ab6926,
    'IsPrimaryKey', p_IsPrimaryKey_05ab6926,
    'IsUniqueKey', p_IsUniqueKey_05ab6926,
    'IsReadOnly', p_IsReadOnly_05ab6926,
    'IsRequired', p_IsRequired_05ab6926,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_05ab6926,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_05ab6926,
    'Sequence', p_Sequence_05ab6926,
    'Configuration', p_Configuration_05ab6926,
    'Status', p_Status_05ab6926,
    'IsCustom', p_IsCustom_05ab6926,
    'MetadataSource', p_MetadataSource_05ab6926
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_05ab6926, p_IntegrationObjectID := p_IntegrationObjectID_05ab6926, p_Name := p_Name_05ab6926, p_DisplayName := p_DisplayName_05ab6926, p_Description := p_Description_05ab6926, p_Category := p_Category_05ab6926, p_Category_Clear := TRUE, p_Type := p_Type_05ab6926, p_Length := p_Length_05ab6926, p_Length_Clear := TRUE, p_Precision := p_Precision_05ab6926, p_Precision_Clear := TRUE, p_Scale := p_Scale_05ab6926, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_05ab6926, p_DefaultValue := p_DefaultValue_05ab6926, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_05ab6926, p_IsUniqueKey := p_IsUniqueKey_05ab6926, p_IsReadOnly := p_IsReadOnly_05ab6926, p_IsRequired := p_IsRequired_05ab6926, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_05ab6926, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_05ab6926, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_05ab6926, p_Configuration := p_Configuration_05ab6926, p_Configuration_Clear := TRUE, p_Status := p_Status_05ab6926, p_IsCustom := p_IsCustom_05ab6926, p_MetadataSource := p_MetadataSource_05ab6926);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_49e71501 UUID;
  p_IntegrationObjectID_49e71501 UUID;
  p_Name_49e71501 VARCHAR(255);
  p_DisplayName_49e71501 VARCHAR(255);
  p_Description_49e71501 TEXT;
  p_Category_49e71501 VARCHAR(100);
  p_Type_49e71501 VARCHAR(100);
  p_Length_49e71501 INTEGER;
  p_Precision_49e71501 INTEGER;
  p_Scale_49e71501 INTEGER;
  p_AllowsNull_49e71501 BOOLEAN;
  p_DefaultValue_49e71501 VARCHAR(255);
  p_IsPrimaryKey_49e71501 BOOLEAN;
  p_IsUniqueKey_49e71501 BOOLEAN;
  p_IsReadOnly_49e71501 BOOLEAN;
  p_IsRequired_49e71501 BOOLEAN;
  p_RelatedIntegrationObjectID_49e71501 UUID;
  p_RelatedIntegrationObjectFieldName_49e71501 VARCHAR(255);
  p_Sequence_49e71501 INTEGER;
  p_Configuration_49e71501 TEXT;
  p_Status_49e71501 VARCHAR(25);
  p_IsCustom_49e71501 BOOLEAN;
  p_MetadataSource_49e71501 VARCHAR(20);
BEGIN
  p_ID_49e71501 := '0CEEB896-EFA3-45D9-80E3-56F6BAB6D3CC';
  p_IntegrationObjectID_49e71501 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_Name_49e71501 := 'seqNo';
  p_DisplayName_49e71501 := 'Sequence Number';
  p_Description_49e71501 := 'Attribute display sequence number.';
  p_Type_49e71501 := 'TEXT';
  p_Length_49e71501 := 64;
  p_AllowsNull_49e71501 := TRUE;
  p_IsPrimaryKey_49e71501 := FALSE;
  p_IsUniqueKey_49e71501 := FALSE;
  p_IsReadOnly_49e71501 := TRUE;
  p_IsRequired_49e71501 := FALSE;
  p_Sequence_49e71501 := 7;
  p_Status_49e71501 := 'Active';
  p_IsCustom_49e71501 := FALSE;
  p_MetadataSource_49e71501 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_49e71501,
    'IntegrationObjectID', p_IntegrationObjectID_49e71501,
    'Name', p_Name_49e71501,
    'DisplayName', p_DisplayName_49e71501,
    'Description', p_Description_49e71501,
    'Category', p_Category_49e71501,
    'Type', p_Type_49e71501,
    'Length', p_Length_49e71501,
    'Precision', p_Precision_49e71501,
    'Scale', p_Scale_49e71501,
    'AllowsNull', p_AllowsNull_49e71501,
    'DefaultValue', p_DefaultValue_49e71501,
    'IsPrimaryKey', p_IsPrimaryKey_49e71501,
    'IsUniqueKey', p_IsUniqueKey_49e71501,
    'IsReadOnly', p_IsReadOnly_49e71501,
    'IsRequired', p_IsRequired_49e71501,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_49e71501,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_49e71501,
    'Sequence', p_Sequence_49e71501,
    'Configuration', p_Configuration_49e71501,
    'Status', p_Status_49e71501,
    'IsCustom', p_IsCustom_49e71501,
    'MetadataSource', p_MetadataSource_49e71501
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_49e71501, p_IntegrationObjectID := p_IntegrationObjectID_49e71501, p_Name := p_Name_49e71501, p_DisplayName := p_DisplayName_49e71501, p_Description := p_Description_49e71501, p_Category := p_Category_49e71501, p_Category_Clear := TRUE, p_Type := p_Type_49e71501, p_Length := p_Length_49e71501, p_Precision := p_Precision_49e71501, p_Precision_Clear := TRUE, p_Scale := p_Scale_49e71501, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_49e71501, p_DefaultValue := p_DefaultValue_49e71501, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_49e71501, p_IsUniqueKey := p_IsUniqueKey_49e71501, p_IsReadOnly := p_IsReadOnly_49e71501, p_IsRequired := p_IsRequired_49e71501, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_49e71501, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_49e71501, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_49e71501, p_Configuration := p_Configuration_49e71501, p_Configuration_Clear := TRUE, p_Status := p_Status_49e71501, p_IsCustom := p_IsCustom_49e71501, p_MetadataSource := p_MetadataSource_49e71501);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_49f90d66 UUID;
  p_IntegrationObjectID_49f90d66 UUID;
  p_Name_49f90d66 VARCHAR(255);
  p_DisplayName_49f90d66 VARCHAR(255);
  p_Description_49f90d66 TEXT;
  p_Category_49f90d66 VARCHAR(100);
  p_Type_49f90d66 VARCHAR(100);
  p_Length_49f90d66 INTEGER;
  p_Precision_49f90d66 INTEGER;
  p_Scale_49f90d66 INTEGER;
  p_AllowsNull_49f90d66 BOOLEAN;
  p_DefaultValue_49f90d66 VARCHAR(255);
  p_IsPrimaryKey_49f90d66 BOOLEAN;
  p_IsUniqueKey_49f90d66 BOOLEAN;
  p_IsReadOnly_49f90d66 BOOLEAN;
  p_IsRequired_49f90d66 BOOLEAN;
  p_RelatedIntegrationObjectID_49f90d66 UUID;
  p_RelatedIntegrationObjectFieldName_49f90d66 VARCHAR(255);
  p_Sequence_49f90d66 INTEGER;
  p_Configuration_49f90d66 TEXT;
  p_Status_49f90d66 VARCHAR(25);
  p_IsCustom_49f90d66 BOOLEAN;
  p_MetadataSource_49f90d66 VARCHAR(20);
BEGIN
  p_ID_49f90d66 := '3977474C-D007-43D2-B8C2-894D1F2D7762';
  p_IntegrationObjectID_49f90d66 := 'BDB51AB5-584F-4BEF-8D2F-482B87477986';
  p_Name_49f90d66 := 'id';
  p_DisplayName_49f90d66 := 'ID';
  p_Description_49f90d66 := 'Internal Adaptive attribute value ID.';
  p_Type_49f90d66 := 'TEXT';
  p_Length_49f90d66 := 64;
  p_AllowsNull_49f90d66 := FALSE;
  p_IsPrimaryKey_49f90d66 := TRUE;
  p_IsUniqueKey_49f90d66 := TRUE;
  p_IsReadOnly_49f90d66 := TRUE;
  p_IsRequired_49f90d66 := TRUE;
  p_Sequence_49f90d66 := 1;
  p_Status_49f90d66 := 'Active';
  p_IsCustom_49f90d66 := FALSE;
  p_MetadataSource_49f90d66 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_49f90d66,
    'IntegrationObjectID', p_IntegrationObjectID_49f90d66,
    'Name', p_Name_49f90d66,
    'DisplayName', p_DisplayName_49f90d66,
    'Description', p_Description_49f90d66,
    'Category', p_Category_49f90d66,
    'Type', p_Type_49f90d66,
    'Length', p_Length_49f90d66,
    'Precision', p_Precision_49f90d66,
    'Scale', p_Scale_49f90d66,
    'AllowsNull', p_AllowsNull_49f90d66,
    'DefaultValue', p_DefaultValue_49f90d66,
    'IsPrimaryKey', p_IsPrimaryKey_49f90d66,
    'IsUniqueKey', p_IsUniqueKey_49f90d66,
    'IsReadOnly', p_IsReadOnly_49f90d66,
    'IsRequired', p_IsRequired_49f90d66,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_49f90d66,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_49f90d66,
    'Sequence', p_Sequence_49f90d66,
    'Configuration', p_Configuration_49f90d66,
    'Status', p_Status_49f90d66,
    'IsCustom', p_IsCustom_49f90d66,
    'MetadataSource', p_MetadataSource_49f90d66
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_49f90d66, p_IntegrationObjectID := p_IntegrationObjectID_49f90d66, p_Name := p_Name_49f90d66, p_DisplayName := p_DisplayName_49f90d66, p_Description := p_Description_49f90d66, p_Category := p_Category_49f90d66, p_Category_Clear := TRUE, p_Type := p_Type_49f90d66, p_Length := p_Length_49f90d66, p_Precision := p_Precision_49f90d66, p_Precision_Clear := TRUE, p_Scale := p_Scale_49f90d66, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_49f90d66, p_DefaultValue := p_DefaultValue_49f90d66, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_49f90d66, p_IsUniqueKey := p_IsUniqueKey_49f90d66, p_IsReadOnly := p_IsReadOnly_49f90d66, p_IsRequired := p_IsRequired_49f90d66, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_49f90d66, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_49f90d66, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_49f90d66, p_Configuration := p_Configuration_49f90d66, p_Configuration_Clear := TRUE, p_Status := p_Status_49f90d66, p_IsCustom := p_IsCustom_49f90d66, p_MetadataSource := p_MetadataSource_49f90d66);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5f5fd503 UUID;
  p_IntegrationObjectID_5f5fd503 UUID;
  p_Name_5f5fd503 VARCHAR(255);
  p_DisplayName_5f5fd503 VARCHAR(255);
  p_Description_5f5fd503 TEXT;
  p_Category_5f5fd503 VARCHAR(100);
  p_Type_5f5fd503 VARCHAR(100);
  p_Length_5f5fd503 INTEGER;
  p_Precision_5f5fd503 INTEGER;
  p_Scale_5f5fd503 INTEGER;
  p_AllowsNull_5f5fd503 BOOLEAN;
  p_DefaultValue_5f5fd503 VARCHAR(255);
  p_IsPrimaryKey_5f5fd503 BOOLEAN;
  p_IsUniqueKey_5f5fd503 BOOLEAN;
  p_IsReadOnly_5f5fd503 BOOLEAN;
  p_IsRequired_5f5fd503 BOOLEAN;
  p_RelatedIntegrationObjectID_5f5fd503 UUID;
  p_RelatedIntegrationObjectFieldName_5f5fd503 VARCHAR(255);
  p_Sequence_5f5fd503 INTEGER;
  p_Configuration_5f5fd503 TEXT;
  p_Status_5f5fd503 VARCHAR(25);
  p_IsCustom_5f5fd503 BOOLEAN;
  p_MetadataSource_5f5fd503 VARCHAR(20);
BEGIN
  p_ID_5f5fd503 := '59512D97-05C9-464E-BB6F-5E22A2E339E3';
  p_IntegrationObjectID_5f5fd503 := 'BDB51AB5-584F-4BEF-8D2F-482B87477986';
  p_Name_5f5fd503 := 'attributeId';
  p_DisplayName_5f5fd503 := 'Attribute ID';
  p_Description_5f5fd503 := 'Parent attribute definition ID.';
  p_Type_5f5fd503 := 'TEXT';
  p_Length_5f5fd503 := 64;
  p_AllowsNull_5f5fd503 := TRUE;
  p_IsPrimaryKey_5f5fd503 := FALSE;
  p_IsUniqueKey_5f5fd503 := FALSE;
  p_IsReadOnly_5f5fd503 := TRUE;
  p_IsRequired_5f5fd503 := FALSE;
  p_RelatedIntegrationObjectID_5f5fd503 := '28B0851D-C8F8-4AB0-AA5E-314D8217E903';
  p_RelatedIntegrationObjectFieldName_5f5fd503 := 'id';
  p_Sequence_5f5fd503 := 2;
  p_Status_5f5fd503 := 'Active';
  p_IsCustom_5f5fd503 := FALSE;
  p_MetadataSource_5f5fd503 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5f5fd503,
    'IntegrationObjectID', p_IntegrationObjectID_5f5fd503,
    'Name', p_Name_5f5fd503,
    'DisplayName', p_DisplayName_5f5fd503,
    'Description', p_Description_5f5fd503,
    'Category', p_Category_5f5fd503,
    'Type', p_Type_5f5fd503,
    'Length', p_Length_5f5fd503,
    'Precision', p_Precision_5f5fd503,
    'Scale', p_Scale_5f5fd503,
    'AllowsNull', p_AllowsNull_5f5fd503,
    'DefaultValue', p_DefaultValue_5f5fd503,
    'IsPrimaryKey', p_IsPrimaryKey_5f5fd503,
    'IsUniqueKey', p_IsUniqueKey_5f5fd503,
    'IsReadOnly', p_IsReadOnly_5f5fd503,
    'IsRequired', p_IsRequired_5f5fd503,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5f5fd503,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5f5fd503,
    'Sequence', p_Sequence_5f5fd503,
    'Configuration', p_Configuration_5f5fd503,
    'Status', p_Status_5f5fd503,
    'IsCustom', p_IsCustom_5f5fd503,
    'MetadataSource', p_MetadataSource_5f5fd503
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5f5fd503, p_IntegrationObjectID := p_IntegrationObjectID_5f5fd503, p_Name := p_Name_5f5fd503, p_DisplayName := p_DisplayName_5f5fd503, p_Description := p_Description_5f5fd503, p_Category := p_Category_5f5fd503, p_Category_Clear := TRUE, p_Type := p_Type_5f5fd503, p_Length := p_Length_5f5fd503, p_Precision := p_Precision_5f5fd503, p_Precision_Clear := TRUE, p_Scale := p_Scale_5f5fd503, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5f5fd503, p_DefaultValue := p_DefaultValue_5f5fd503, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5f5fd503, p_IsUniqueKey := p_IsUniqueKey_5f5fd503, p_IsReadOnly := p_IsReadOnly_5f5fd503, p_IsRequired := p_IsRequired_5f5fd503, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5f5fd503, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5f5fd503, p_Sequence := p_Sequence_5f5fd503, p_Configuration := p_Configuration_5f5fd503, p_Configuration_Clear := TRUE, p_Status := p_Status_5f5fd503, p_IsCustom := p_IsCustom_5f5fd503, p_MetadataSource := p_MetadataSource_5f5fd503);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a773bb57 UUID;
  p_IntegrationObjectID_a773bb57 UUID;
  p_Name_a773bb57 VARCHAR(255);
  p_DisplayName_a773bb57 VARCHAR(255);
  p_Description_a773bb57 TEXT;
  p_Category_a773bb57 VARCHAR(100);
  p_Type_a773bb57 VARCHAR(100);
  p_Length_a773bb57 INTEGER;
  p_Precision_a773bb57 INTEGER;
  p_Scale_a773bb57 INTEGER;
  p_AllowsNull_a773bb57 BOOLEAN;
  p_DefaultValue_a773bb57 VARCHAR(255);
  p_IsPrimaryKey_a773bb57 BOOLEAN;
  p_IsUniqueKey_a773bb57 BOOLEAN;
  p_IsReadOnly_a773bb57 BOOLEAN;
  p_IsRequired_a773bb57 BOOLEAN;
  p_RelatedIntegrationObjectID_a773bb57 UUID;
  p_RelatedIntegrationObjectFieldName_a773bb57 VARCHAR(255);
  p_Sequence_a773bb57 INTEGER;
  p_Configuration_a773bb57 TEXT;
  p_Status_a773bb57 VARCHAR(25);
  p_IsCustom_a773bb57 BOOLEAN;
  p_MetadataSource_a773bb57 VARCHAR(20);
BEGIN
  p_ID_a773bb57 := '44BA21AA-19DA-4612-A020-2BFDF107D3E1';
  p_IntegrationObjectID_a773bb57 := 'BDB51AB5-584F-4BEF-8D2F-482B87477986';
  p_Name_a773bb57 := 'parentId';
  p_DisplayName_a773bb57 := 'Parent ID';
  p_Description_a773bb57 := 'Parent attribute value ID when nested.';
  p_Type_a773bb57 := 'TEXT';
  p_Length_a773bb57 := 64;
  p_AllowsNull_a773bb57 := TRUE;
  p_IsPrimaryKey_a773bb57 := FALSE;
  p_IsUniqueKey_a773bb57 := FALSE;
  p_IsReadOnly_a773bb57 := TRUE;
  p_IsRequired_a773bb57 := FALSE;
  p_Sequence_a773bb57 := 3;
  p_Status_a773bb57 := 'Active';
  p_IsCustom_a773bb57 := FALSE;
  p_MetadataSource_a773bb57 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a773bb57,
    'IntegrationObjectID', p_IntegrationObjectID_a773bb57,
    'Name', p_Name_a773bb57,
    'DisplayName', p_DisplayName_a773bb57,
    'Description', p_Description_a773bb57,
    'Category', p_Category_a773bb57,
    'Type', p_Type_a773bb57,
    'Length', p_Length_a773bb57,
    'Precision', p_Precision_a773bb57,
    'Scale', p_Scale_a773bb57,
    'AllowsNull', p_AllowsNull_a773bb57,
    'DefaultValue', p_DefaultValue_a773bb57,
    'IsPrimaryKey', p_IsPrimaryKey_a773bb57,
    'IsUniqueKey', p_IsUniqueKey_a773bb57,
    'IsReadOnly', p_IsReadOnly_a773bb57,
    'IsRequired', p_IsRequired_a773bb57,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a773bb57,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a773bb57,
    'Sequence', p_Sequence_a773bb57,
    'Configuration', p_Configuration_a773bb57,
    'Status', p_Status_a773bb57,
    'IsCustom', p_IsCustom_a773bb57,
    'MetadataSource', p_MetadataSource_a773bb57
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a773bb57, p_IntegrationObjectID := p_IntegrationObjectID_a773bb57, p_Name := p_Name_a773bb57, p_DisplayName := p_DisplayName_a773bb57, p_Description := p_Description_a773bb57, p_Category := p_Category_a773bb57, p_Category_Clear := TRUE, p_Type := p_Type_a773bb57, p_Length := p_Length_a773bb57, p_Precision := p_Precision_a773bb57, p_Precision_Clear := TRUE, p_Scale := p_Scale_a773bb57, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a773bb57, p_DefaultValue := p_DefaultValue_a773bb57, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a773bb57, p_IsUniqueKey := p_IsUniqueKey_a773bb57, p_IsReadOnly := p_IsReadOnly_a773bb57, p_IsRequired := p_IsRequired_a773bb57, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a773bb57, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a773bb57, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a773bb57, p_Configuration := p_Configuration_a773bb57, p_Configuration_Clear := TRUE, p_Status := p_Status_a773bb57, p_IsCustom := p_IsCustom_a773bb57, p_MetadataSource := p_MetadataSource_a773bb57);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_60507f14 UUID;
  p_IntegrationObjectID_60507f14 UUID;
  p_Name_60507f14 VARCHAR(255);
  p_DisplayName_60507f14 VARCHAR(255);
  p_Description_60507f14 TEXT;
  p_Category_60507f14 VARCHAR(100);
  p_Type_60507f14 VARCHAR(100);
  p_Length_60507f14 INTEGER;
  p_Precision_60507f14 INTEGER;
  p_Scale_60507f14 INTEGER;
  p_AllowsNull_60507f14 BOOLEAN;
  p_DefaultValue_60507f14 VARCHAR(255);
  p_IsPrimaryKey_60507f14 BOOLEAN;
  p_IsUniqueKey_60507f14 BOOLEAN;
  p_IsReadOnly_60507f14 BOOLEAN;
  p_IsRequired_60507f14 BOOLEAN;
  p_RelatedIntegrationObjectID_60507f14 UUID;
  p_RelatedIntegrationObjectFieldName_60507f14 VARCHAR(255);
  p_Sequence_60507f14 INTEGER;
  p_Configuration_60507f14 TEXT;
  p_Status_60507f14 VARCHAR(25);
  p_IsCustom_60507f14 BOOLEAN;
  p_MetadataSource_60507f14 VARCHAR(20);
BEGIN
  p_ID_60507f14 := '18525936-694F-4E43-AEA6-18213CB9B477';
  p_IntegrationObjectID_60507f14 := 'BDB51AB5-584F-4BEF-8D2F-482B87477986';
  p_Name_60507f14 := 'name';
  p_DisplayName_60507f14 := 'Name';
  p_Description_60507f14 := 'Attribute value name.';
  p_Type_60507f14 := 'TEXT';
  p_Length_60507f14 := 255;
  p_AllowsNull_60507f14 := TRUE;
  p_IsPrimaryKey_60507f14 := FALSE;
  p_IsUniqueKey_60507f14 := FALSE;
  p_IsReadOnly_60507f14 := TRUE;
  p_IsRequired_60507f14 := FALSE;
  p_Sequence_60507f14 := 4;
  p_Status_60507f14 := 'Active';
  p_IsCustom_60507f14 := FALSE;
  p_MetadataSource_60507f14 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_60507f14,
    'IntegrationObjectID', p_IntegrationObjectID_60507f14,
    'Name', p_Name_60507f14,
    'DisplayName', p_DisplayName_60507f14,
    'Description', p_Description_60507f14,
    'Category', p_Category_60507f14,
    'Type', p_Type_60507f14,
    'Length', p_Length_60507f14,
    'Precision', p_Precision_60507f14,
    'Scale', p_Scale_60507f14,
    'AllowsNull', p_AllowsNull_60507f14,
    'DefaultValue', p_DefaultValue_60507f14,
    'IsPrimaryKey', p_IsPrimaryKey_60507f14,
    'IsUniqueKey', p_IsUniqueKey_60507f14,
    'IsReadOnly', p_IsReadOnly_60507f14,
    'IsRequired', p_IsRequired_60507f14,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_60507f14,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_60507f14,
    'Sequence', p_Sequence_60507f14,
    'Configuration', p_Configuration_60507f14,
    'Status', p_Status_60507f14,
    'IsCustom', p_IsCustom_60507f14,
    'MetadataSource', p_MetadataSource_60507f14
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_60507f14, p_IntegrationObjectID := p_IntegrationObjectID_60507f14, p_Name := p_Name_60507f14, p_DisplayName := p_DisplayName_60507f14, p_Description := p_Description_60507f14, p_Category := p_Category_60507f14, p_Category_Clear := TRUE, p_Type := p_Type_60507f14, p_Length := p_Length_60507f14, p_Precision := p_Precision_60507f14, p_Precision_Clear := TRUE, p_Scale := p_Scale_60507f14, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_60507f14, p_DefaultValue := p_DefaultValue_60507f14, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_60507f14, p_IsUniqueKey := p_IsUniqueKey_60507f14, p_IsReadOnly := p_IsReadOnly_60507f14, p_IsRequired := p_IsRequired_60507f14, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_60507f14, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_60507f14, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_60507f14, p_Configuration := p_Configuration_60507f14, p_Configuration_Clear := TRUE, p_Status := p_Status_60507f14, p_IsCustom := p_IsCustom_60507f14, p_MetadataSource := p_MetadataSource_60507f14);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_6cf87068 UUID;
  p_IntegrationObjectID_6cf87068 UUID;
  p_Name_6cf87068 VARCHAR(255);
  p_DisplayName_6cf87068 VARCHAR(255);
  p_Description_6cf87068 TEXT;
  p_Category_6cf87068 VARCHAR(100);
  p_Type_6cf87068 VARCHAR(100);
  p_Length_6cf87068 INTEGER;
  p_Precision_6cf87068 INTEGER;
  p_Scale_6cf87068 INTEGER;
  p_AllowsNull_6cf87068 BOOLEAN;
  p_DefaultValue_6cf87068 VARCHAR(255);
  p_IsPrimaryKey_6cf87068 BOOLEAN;
  p_IsUniqueKey_6cf87068 BOOLEAN;
  p_IsReadOnly_6cf87068 BOOLEAN;
  p_IsRequired_6cf87068 BOOLEAN;
  p_RelatedIntegrationObjectID_6cf87068 UUID;
  p_RelatedIntegrationObjectFieldName_6cf87068 VARCHAR(255);
  p_Sequence_6cf87068 INTEGER;
  p_Configuration_6cf87068 TEXT;
  p_Status_6cf87068 VARCHAR(25);
  p_IsCustom_6cf87068 BOOLEAN;
  p_MetadataSource_6cf87068 VARCHAR(20);
BEGIN
  p_ID_6cf87068 := 'DE077BC4-6150-4185-9AB6-37326A721D26';
  p_IntegrationObjectID_6cf87068 := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_6cf87068 := 'id';
  p_DisplayName_6cf87068 := 'ID';
  p_Description_6cf87068 := 'Internal Adaptive currency ID.';
  p_Type_6cf87068 := 'TEXT';
  p_Length_6cf87068 := 64;
  p_AllowsNull_6cf87068 := FALSE;
  p_IsPrimaryKey_6cf87068 := TRUE;
  p_IsUniqueKey_6cf87068 := TRUE;
  p_IsReadOnly_6cf87068 := TRUE;
  p_IsRequired_6cf87068 := TRUE;
  p_Sequence_6cf87068 := 1;
  p_Status_6cf87068 := 'Active';
  p_IsCustom_6cf87068 := FALSE;
  p_MetadataSource_6cf87068 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_6cf87068,
    'IntegrationObjectID', p_IntegrationObjectID_6cf87068,
    'Name', p_Name_6cf87068,
    'DisplayName', p_DisplayName_6cf87068,
    'Description', p_Description_6cf87068,
    'Category', p_Category_6cf87068,
    'Type', p_Type_6cf87068,
    'Length', p_Length_6cf87068,
    'Precision', p_Precision_6cf87068,
    'Scale', p_Scale_6cf87068,
    'AllowsNull', p_AllowsNull_6cf87068,
    'DefaultValue', p_DefaultValue_6cf87068,
    'IsPrimaryKey', p_IsPrimaryKey_6cf87068,
    'IsUniqueKey', p_IsUniqueKey_6cf87068,
    'IsReadOnly', p_IsReadOnly_6cf87068,
    'IsRequired', p_IsRequired_6cf87068,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_6cf87068,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_6cf87068,
    'Sequence', p_Sequence_6cf87068,
    'Configuration', p_Configuration_6cf87068,
    'Status', p_Status_6cf87068,
    'IsCustom', p_IsCustom_6cf87068,
    'MetadataSource', p_MetadataSource_6cf87068
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_6cf87068, p_IntegrationObjectID := p_IntegrationObjectID_6cf87068, p_Name := p_Name_6cf87068, p_DisplayName := p_DisplayName_6cf87068, p_Description := p_Description_6cf87068, p_Category := p_Category_6cf87068, p_Category_Clear := TRUE, p_Type := p_Type_6cf87068, p_Length := p_Length_6cf87068, p_Precision := p_Precision_6cf87068, p_Precision_Clear := TRUE, p_Scale := p_Scale_6cf87068, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_6cf87068, p_DefaultValue := p_DefaultValue_6cf87068, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_6cf87068, p_IsUniqueKey := p_IsUniqueKey_6cf87068, p_IsReadOnly := p_IsReadOnly_6cf87068, p_IsRequired := p_IsRequired_6cf87068, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_6cf87068, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_6cf87068, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_6cf87068, p_Configuration := p_Configuration_6cf87068, p_Configuration_Clear := TRUE, p_Status := p_Status_6cf87068, p_IsCustom := p_IsCustom_6cf87068, p_MetadataSource := p_MetadataSource_6cf87068);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_0502d950 UUID;
  p_IntegrationObjectID_0502d950 UUID;
  p_Name_0502d950 VARCHAR(255);
  p_DisplayName_0502d950 VARCHAR(255);
  p_Description_0502d950 TEXT;
  p_Category_0502d950 VARCHAR(100);
  p_Type_0502d950 VARCHAR(100);
  p_Length_0502d950 INTEGER;
  p_Precision_0502d950 INTEGER;
  p_Scale_0502d950 INTEGER;
  p_AllowsNull_0502d950 BOOLEAN;
  p_DefaultValue_0502d950 VARCHAR(255);
  p_IsPrimaryKey_0502d950 BOOLEAN;
  p_IsUniqueKey_0502d950 BOOLEAN;
  p_IsReadOnly_0502d950 BOOLEAN;
  p_IsRequired_0502d950 BOOLEAN;
  p_RelatedIntegrationObjectID_0502d950 UUID;
  p_RelatedIntegrationObjectFieldName_0502d950 VARCHAR(255);
  p_Sequence_0502d950 INTEGER;
  p_Configuration_0502d950 TEXT;
  p_Status_0502d950 VARCHAR(25);
  p_IsCustom_0502d950 BOOLEAN;
  p_MetadataSource_0502d950 VARCHAR(20);
BEGIN
  p_ID_0502d950 := '4F8B1A6A-FBF0-4C05-AD3E-226B044483A4';
  p_IntegrationObjectID_0502d950 := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_0502d950 := 'code';
  p_DisplayName_0502d950 := 'Code';
  p_Description_0502d950 := 'ISO currency code (for example, USD).';
  p_Type_0502d950 := 'TEXT';
  p_Length_0502d950 := 32;
  p_AllowsNull_0502d950 := TRUE;
  p_IsPrimaryKey_0502d950 := FALSE;
  p_IsUniqueKey_0502d950 := FALSE;
  p_IsReadOnly_0502d950 := TRUE;
  p_IsRequired_0502d950 := FALSE;
  p_Sequence_0502d950 := 2;
  p_Status_0502d950 := 'Active';
  p_IsCustom_0502d950 := FALSE;
  p_MetadataSource_0502d950 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_0502d950,
    'IntegrationObjectID', p_IntegrationObjectID_0502d950,
    'Name', p_Name_0502d950,
    'DisplayName', p_DisplayName_0502d950,
    'Description', p_Description_0502d950,
    'Category', p_Category_0502d950,
    'Type', p_Type_0502d950,
    'Length', p_Length_0502d950,
    'Precision', p_Precision_0502d950,
    'Scale', p_Scale_0502d950,
    'AllowsNull', p_AllowsNull_0502d950,
    'DefaultValue', p_DefaultValue_0502d950,
    'IsPrimaryKey', p_IsPrimaryKey_0502d950,
    'IsUniqueKey', p_IsUniqueKey_0502d950,
    'IsReadOnly', p_IsReadOnly_0502d950,
    'IsRequired', p_IsRequired_0502d950,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_0502d950,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_0502d950,
    'Sequence', p_Sequence_0502d950,
    'Configuration', p_Configuration_0502d950,
    'Status', p_Status_0502d950,
    'IsCustom', p_IsCustom_0502d950,
    'MetadataSource', p_MetadataSource_0502d950
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_0502d950, p_IntegrationObjectID := p_IntegrationObjectID_0502d950, p_Name := p_Name_0502d950, p_DisplayName := p_DisplayName_0502d950, p_Description := p_Description_0502d950, p_Category := p_Category_0502d950, p_Category_Clear := TRUE, p_Type := p_Type_0502d950, p_Length := p_Length_0502d950, p_Precision := p_Precision_0502d950, p_Precision_Clear := TRUE, p_Scale := p_Scale_0502d950, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_0502d950, p_DefaultValue := p_DefaultValue_0502d950, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_0502d950, p_IsUniqueKey := p_IsUniqueKey_0502d950, p_IsReadOnly := p_IsReadOnly_0502d950, p_IsRequired := p_IsRequired_0502d950, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_0502d950, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_0502d950, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_0502d950, p_Configuration := p_Configuration_0502d950, p_Configuration_Clear := TRUE, p_Status := p_Status_0502d950, p_IsCustom := p_IsCustom_0502d950, p_MetadataSource := p_MetadataSource_0502d950);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_907716b4 UUID;
  p_IntegrationObjectID_907716b4 UUID;
  p_Name_907716b4 VARCHAR(255);
  p_DisplayName_907716b4 VARCHAR(255);
  p_Description_907716b4 TEXT;
  p_Category_907716b4 VARCHAR(100);
  p_Type_907716b4 VARCHAR(100);
  p_Length_907716b4 INTEGER;
  p_Precision_907716b4 INTEGER;
  p_Scale_907716b4 INTEGER;
  p_AllowsNull_907716b4 BOOLEAN;
  p_DefaultValue_907716b4 VARCHAR(255);
  p_IsPrimaryKey_907716b4 BOOLEAN;
  p_IsUniqueKey_907716b4 BOOLEAN;
  p_IsReadOnly_907716b4 BOOLEAN;
  p_IsRequired_907716b4 BOOLEAN;
  p_RelatedIntegrationObjectID_907716b4 UUID;
  p_RelatedIntegrationObjectFieldName_907716b4 VARCHAR(255);
  p_Sequence_907716b4 INTEGER;
  p_Configuration_907716b4 TEXT;
  p_Status_907716b4 VARCHAR(25);
  p_IsCustom_907716b4 BOOLEAN;
  p_MetadataSource_907716b4 VARCHAR(20);
BEGIN
  p_ID_907716b4 := 'A493C2F6-6B18-495A-A373-DAD4454497C9';
  p_IntegrationObjectID_907716b4 := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_907716b4 := 'precision';
  p_DisplayName_907716b4 := 'Precision';
  p_Description_907716b4 := 'Decimal precision configured for this currency.';
  p_Type_907716b4 := 'integer';
  p_AllowsNull_907716b4 := TRUE;
  p_IsPrimaryKey_907716b4 := FALSE;
  p_IsUniqueKey_907716b4 := FALSE;
  p_IsReadOnly_907716b4 := TRUE;
  p_IsRequired_907716b4 := FALSE;
  p_Sequence_907716b4 := 3;
  p_Status_907716b4 := 'Active';
  p_IsCustom_907716b4 := FALSE;
  p_MetadataSource_907716b4 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_907716b4,
    'IntegrationObjectID', p_IntegrationObjectID_907716b4,
    'Name', p_Name_907716b4,
    'DisplayName', p_DisplayName_907716b4,
    'Description', p_Description_907716b4,
    'Category', p_Category_907716b4,
    'Type', p_Type_907716b4,
    'Length', p_Length_907716b4,
    'Precision', p_Precision_907716b4,
    'Scale', p_Scale_907716b4,
    'AllowsNull', p_AllowsNull_907716b4,
    'DefaultValue', p_DefaultValue_907716b4,
    'IsPrimaryKey', p_IsPrimaryKey_907716b4,
    'IsUniqueKey', p_IsUniqueKey_907716b4,
    'IsReadOnly', p_IsReadOnly_907716b4,
    'IsRequired', p_IsRequired_907716b4,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_907716b4,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_907716b4,
    'Sequence', p_Sequence_907716b4,
    'Configuration', p_Configuration_907716b4,
    'Status', p_Status_907716b4,
    'IsCustom', p_IsCustom_907716b4,
    'MetadataSource', p_MetadataSource_907716b4
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_907716b4, p_IntegrationObjectID := p_IntegrationObjectID_907716b4, p_Name := p_Name_907716b4, p_DisplayName := p_DisplayName_907716b4, p_Description := p_Description_907716b4, p_Category := p_Category_907716b4, p_Category_Clear := TRUE, p_Type := p_Type_907716b4, p_Length := p_Length_907716b4, p_Length_Clear := TRUE, p_Precision := p_Precision_907716b4, p_Precision_Clear := TRUE, p_Scale := p_Scale_907716b4, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_907716b4, p_DefaultValue := p_DefaultValue_907716b4, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_907716b4, p_IsUniqueKey := p_IsUniqueKey_907716b4, p_IsReadOnly := p_IsReadOnly_907716b4, p_IsRequired := p_IsRequired_907716b4, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_907716b4, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_907716b4, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_907716b4, p_Configuration := p_Configuration_907716b4, p_Configuration_Clear := TRUE, p_Status := p_Status_907716b4, p_IsCustom := p_IsCustom_907716b4, p_MetadataSource := p_MetadataSource_907716b4);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_82f15699 UUID;
  p_IntegrationObjectID_82f15699 UUID;
  p_Name_82f15699 VARCHAR(255);
  p_DisplayName_82f15699 VARCHAR(255);
  p_Description_82f15699 TEXT;
  p_Category_82f15699 VARCHAR(100);
  p_Type_82f15699 VARCHAR(100);
  p_Length_82f15699 INTEGER;
  p_Precision_82f15699 INTEGER;
  p_Scale_82f15699 INTEGER;
  p_AllowsNull_82f15699 BOOLEAN;
  p_DefaultValue_82f15699 VARCHAR(255);
  p_IsPrimaryKey_82f15699 BOOLEAN;
  p_IsUniqueKey_82f15699 BOOLEAN;
  p_IsReadOnly_82f15699 BOOLEAN;
  p_IsRequired_82f15699 BOOLEAN;
  p_RelatedIntegrationObjectID_82f15699 UUID;
  p_RelatedIntegrationObjectFieldName_82f15699 VARCHAR(255);
  p_Sequence_82f15699 INTEGER;
  p_Configuration_82f15699 TEXT;
  p_Status_82f15699 VARCHAR(25);
  p_IsCustom_82f15699 BOOLEAN;
  p_MetadataSource_82f15699 VARCHAR(20);
BEGIN
  p_ID_82f15699 := 'D11D8517-621A-42B1-9F54-AB3154267A20';
  p_IntegrationObjectID_82f15699 := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_82f15699 := 'isReportingCurrency';
  p_DisplayName_82f15699 := 'Is Reporting Currency';
  p_Description_82f15699 := 'Whether enabled as a reporting currency.';
  p_Type_82f15699 := 'boolean';
  p_AllowsNull_82f15699 := TRUE;
  p_IsPrimaryKey_82f15699 := FALSE;
  p_IsUniqueKey_82f15699 := FALSE;
  p_IsReadOnly_82f15699 := TRUE;
  p_IsRequired_82f15699 := FALSE;
  p_Sequence_82f15699 := 4;
  p_Status_82f15699 := 'Active';
  p_IsCustom_82f15699 := FALSE;
  p_MetadataSource_82f15699 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_82f15699,
    'IntegrationObjectID', p_IntegrationObjectID_82f15699,
    'Name', p_Name_82f15699,
    'DisplayName', p_DisplayName_82f15699,
    'Description', p_Description_82f15699,
    'Category', p_Category_82f15699,
    'Type', p_Type_82f15699,
    'Length', p_Length_82f15699,
    'Precision', p_Precision_82f15699,
    'Scale', p_Scale_82f15699,
    'AllowsNull', p_AllowsNull_82f15699,
    'DefaultValue', p_DefaultValue_82f15699,
    'IsPrimaryKey', p_IsPrimaryKey_82f15699,
    'IsUniqueKey', p_IsUniqueKey_82f15699,
    'IsReadOnly', p_IsReadOnly_82f15699,
    'IsRequired', p_IsRequired_82f15699,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_82f15699,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_82f15699,
    'Sequence', p_Sequence_82f15699,
    'Configuration', p_Configuration_82f15699,
    'Status', p_Status_82f15699,
    'IsCustom', p_IsCustom_82f15699,
    'MetadataSource', p_MetadataSource_82f15699
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_82f15699, p_IntegrationObjectID := p_IntegrationObjectID_82f15699, p_Name := p_Name_82f15699, p_DisplayName := p_DisplayName_82f15699, p_Description := p_Description_82f15699, p_Category := p_Category_82f15699, p_Category_Clear := TRUE, p_Type := p_Type_82f15699, p_Length := p_Length_82f15699, p_Length_Clear := TRUE, p_Precision := p_Precision_82f15699, p_Precision_Clear := TRUE, p_Scale := p_Scale_82f15699, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_82f15699, p_DefaultValue := p_DefaultValue_82f15699, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_82f15699, p_IsUniqueKey := p_IsUniqueKey_82f15699, p_IsReadOnly := p_IsReadOnly_82f15699, p_IsRequired := p_IsRequired_82f15699, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_82f15699, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_82f15699, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_82f15699, p_Configuration := p_Configuration_82f15699, p_Configuration_Clear := TRUE, p_Status := p_Status_82f15699, p_IsCustom := p_IsCustom_82f15699, p_MetadataSource := p_MetadataSource_82f15699);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_638ae6ed UUID;
  p_IntegrationObjectID_638ae6ed UUID;
  p_Name_638ae6ed VARCHAR(255);
  p_DisplayName_638ae6ed VARCHAR(255);
  p_Description_638ae6ed TEXT;
  p_Category_638ae6ed VARCHAR(100);
  p_Type_638ae6ed VARCHAR(100);
  p_Length_638ae6ed INTEGER;
  p_Precision_638ae6ed INTEGER;
  p_Scale_638ae6ed INTEGER;
  p_AllowsNull_638ae6ed BOOLEAN;
  p_DefaultValue_638ae6ed VARCHAR(255);
  p_IsPrimaryKey_638ae6ed BOOLEAN;
  p_IsUniqueKey_638ae6ed BOOLEAN;
  p_IsReadOnly_638ae6ed BOOLEAN;
  p_IsRequired_638ae6ed BOOLEAN;
  p_RelatedIntegrationObjectID_638ae6ed UUID;
  p_RelatedIntegrationObjectFieldName_638ae6ed VARCHAR(255);
  p_Sequence_638ae6ed INTEGER;
  p_Configuration_638ae6ed TEXT;
  p_Status_638ae6ed VARCHAR(25);
  p_IsCustom_638ae6ed BOOLEAN;
  p_MetadataSource_638ae6ed VARCHAR(20);
BEGIN
  p_ID_638ae6ed := '9ECEDC64-C357-4DE3-9C84-AD2041906FD7';
  p_IntegrationObjectID_638ae6ed := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_638ae6ed := 'isCorporateCurrency';
  p_DisplayName_638ae6ed := 'Is Corporate Currency';
  p_Description_638ae6ed := 'Whether this is the corporate base currency.';
  p_Type_638ae6ed := 'boolean';
  p_AllowsNull_638ae6ed := TRUE;
  p_IsPrimaryKey_638ae6ed := FALSE;
  p_IsUniqueKey_638ae6ed := FALSE;
  p_IsReadOnly_638ae6ed := TRUE;
  p_IsRequired_638ae6ed := FALSE;
  p_Sequence_638ae6ed := 5;
  p_Status_638ae6ed := 'Active';
  p_IsCustom_638ae6ed := FALSE;
  p_MetadataSource_638ae6ed := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_638ae6ed,
    'IntegrationObjectID', p_IntegrationObjectID_638ae6ed,
    'Name', p_Name_638ae6ed,
    'DisplayName', p_DisplayName_638ae6ed,
    'Description', p_Description_638ae6ed,
    'Category', p_Category_638ae6ed,
    'Type', p_Type_638ae6ed,
    'Length', p_Length_638ae6ed,
    'Precision', p_Precision_638ae6ed,
    'Scale', p_Scale_638ae6ed,
    'AllowsNull', p_AllowsNull_638ae6ed,
    'DefaultValue', p_DefaultValue_638ae6ed,
    'IsPrimaryKey', p_IsPrimaryKey_638ae6ed,
    'IsUniqueKey', p_IsUniqueKey_638ae6ed,
    'IsReadOnly', p_IsReadOnly_638ae6ed,
    'IsRequired', p_IsRequired_638ae6ed,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_638ae6ed,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_638ae6ed,
    'Sequence', p_Sequence_638ae6ed,
    'Configuration', p_Configuration_638ae6ed,
    'Status', p_Status_638ae6ed,
    'IsCustom', p_IsCustom_638ae6ed,
    'MetadataSource', p_MetadataSource_638ae6ed
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_638ae6ed, p_IntegrationObjectID := p_IntegrationObjectID_638ae6ed, p_Name := p_Name_638ae6ed, p_DisplayName := p_DisplayName_638ae6ed, p_Description := p_Description_638ae6ed, p_Category := p_Category_638ae6ed, p_Category_Clear := TRUE, p_Type := p_Type_638ae6ed, p_Length := p_Length_638ae6ed, p_Length_Clear := TRUE, p_Precision := p_Precision_638ae6ed, p_Precision_Clear := TRUE, p_Scale := p_Scale_638ae6ed, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_638ae6ed, p_DefaultValue := p_DefaultValue_638ae6ed, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_638ae6ed, p_IsUniqueKey := p_IsUniqueKey_638ae6ed, p_IsReadOnly := p_IsReadOnly_638ae6ed, p_IsRequired := p_IsRequired_638ae6ed, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_638ae6ed, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_638ae6ed, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_638ae6ed, p_Configuration := p_Configuration_638ae6ed, p_Configuration_Clear := TRUE, p_Status := p_Status_638ae6ed, p_IsCustom := p_IsCustom_638ae6ed, p_MetadataSource := p_MetadataSource_638ae6ed);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_72f4c362 UUID;
  p_IntegrationObjectID_72f4c362 UUID;
  p_Name_72f4c362 VARCHAR(255);
  p_DisplayName_72f4c362 VARCHAR(255);
  p_Description_72f4c362 TEXT;
  p_Category_72f4c362 VARCHAR(100);
  p_Type_72f4c362 VARCHAR(100);
  p_Length_72f4c362 INTEGER;
  p_Precision_72f4c362 INTEGER;
  p_Scale_72f4c362 INTEGER;
  p_AllowsNull_72f4c362 BOOLEAN;
  p_DefaultValue_72f4c362 VARCHAR(255);
  p_IsPrimaryKey_72f4c362 BOOLEAN;
  p_IsUniqueKey_72f4c362 BOOLEAN;
  p_IsReadOnly_72f4c362 BOOLEAN;
  p_IsRequired_72f4c362 BOOLEAN;
  p_RelatedIntegrationObjectID_72f4c362 UUID;
  p_RelatedIntegrationObjectFieldName_72f4c362 VARCHAR(255);
  p_Sequence_72f4c362 INTEGER;
  p_Configuration_72f4c362 TEXT;
  p_Status_72f4c362 VARCHAR(25);
  p_IsCustom_72f4c362 BOOLEAN;
  p_MetadataSource_72f4c362 VARCHAR(20);
BEGIN
  p_ID_72f4c362 := '1653F904-D64A-4315-895D-AAB048E106F3';
  p_IntegrationObjectID_72f4c362 := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_72f4c362 := 'userDefined';
  p_DisplayName_72f4c362 := 'User Defined';
  p_Description_72f4c362 := 'Whether the currency is custom-defined.';
  p_Type_72f4c362 := 'boolean';
  p_AllowsNull_72f4c362 := TRUE;
  p_IsPrimaryKey_72f4c362 := FALSE;
  p_IsUniqueKey_72f4c362 := FALSE;
  p_IsReadOnly_72f4c362 := TRUE;
  p_IsRequired_72f4c362 := FALSE;
  p_Sequence_72f4c362 := 6;
  p_Status_72f4c362 := 'Active';
  p_IsCustom_72f4c362 := FALSE;
  p_MetadataSource_72f4c362 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_72f4c362,
    'IntegrationObjectID', p_IntegrationObjectID_72f4c362,
    'Name', p_Name_72f4c362,
    'DisplayName', p_DisplayName_72f4c362,
    'Description', p_Description_72f4c362,
    'Category', p_Category_72f4c362,
    'Type', p_Type_72f4c362,
    'Length', p_Length_72f4c362,
    'Precision', p_Precision_72f4c362,
    'Scale', p_Scale_72f4c362,
    'AllowsNull', p_AllowsNull_72f4c362,
    'DefaultValue', p_DefaultValue_72f4c362,
    'IsPrimaryKey', p_IsPrimaryKey_72f4c362,
    'IsUniqueKey', p_IsUniqueKey_72f4c362,
    'IsReadOnly', p_IsReadOnly_72f4c362,
    'IsRequired', p_IsRequired_72f4c362,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_72f4c362,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_72f4c362,
    'Sequence', p_Sequence_72f4c362,
    'Configuration', p_Configuration_72f4c362,
    'Status', p_Status_72f4c362,
    'IsCustom', p_IsCustom_72f4c362,
    'MetadataSource', p_MetadataSource_72f4c362
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_72f4c362, p_IntegrationObjectID := p_IntegrationObjectID_72f4c362, p_Name := p_Name_72f4c362, p_DisplayName := p_DisplayName_72f4c362, p_Description := p_Description_72f4c362, p_Category := p_Category_72f4c362, p_Category_Clear := TRUE, p_Type := p_Type_72f4c362, p_Length := p_Length_72f4c362, p_Length_Clear := TRUE, p_Precision := p_Precision_72f4c362, p_Precision_Clear := TRUE, p_Scale := p_Scale_72f4c362, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_72f4c362, p_DefaultValue := p_DefaultValue_72f4c362, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_72f4c362, p_IsUniqueKey := p_IsUniqueKey_72f4c362, p_IsReadOnly := p_IsReadOnly_72f4c362, p_IsRequired := p_IsRequired_72f4c362, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_72f4c362, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_72f4c362, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_72f4c362, p_Configuration := p_Configuration_72f4c362, p_Configuration_Clear := TRUE, p_Status := p_Status_72f4c362, p_IsCustom := p_IsCustom_72f4c362, p_MetadataSource := p_MetadataSource_72f4c362);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_44ddab2f UUID;
  p_IntegrationObjectID_44ddab2f UUID;
  p_Name_44ddab2f VARCHAR(255);
  p_DisplayName_44ddab2f VARCHAR(255);
  p_Description_44ddab2f TEXT;
  p_Category_44ddab2f VARCHAR(100);
  p_Type_44ddab2f VARCHAR(100);
  p_Length_44ddab2f INTEGER;
  p_Precision_44ddab2f INTEGER;
  p_Scale_44ddab2f INTEGER;
  p_AllowsNull_44ddab2f BOOLEAN;
  p_DefaultValue_44ddab2f VARCHAR(255);
  p_IsPrimaryKey_44ddab2f BOOLEAN;
  p_IsUniqueKey_44ddab2f BOOLEAN;
  p_IsReadOnly_44ddab2f BOOLEAN;
  p_IsRequired_44ddab2f BOOLEAN;
  p_RelatedIntegrationObjectID_44ddab2f UUID;
  p_RelatedIntegrationObjectFieldName_44ddab2f VARCHAR(255);
  p_Sequence_44ddab2f INTEGER;
  p_Configuration_44ddab2f TEXT;
  p_Status_44ddab2f VARCHAR(25);
  p_IsCustom_44ddab2f BOOLEAN;
  p_MetadataSource_44ddab2f VARCHAR(20);
BEGIN
  p_ID_44ddab2f := 'FBD2CB75-B017-467C-A9D9-7D9877A94C40';
  p_IntegrationObjectID_44ddab2f := 'B4CE6ABC-798B-4B03-98C7-68A9DC20F7F6';
  p_Name_44ddab2f := 'description';
  p_DisplayName_44ddab2f := 'Description';
  p_Description_44ddab2f := 'Currency description text.';
  p_Type_44ddab2f := 'TEXT';
  p_Length_44ddab2f := 4000;
  p_AllowsNull_44ddab2f := TRUE;
  p_IsPrimaryKey_44ddab2f := FALSE;
  p_IsUniqueKey_44ddab2f := FALSE;
  p_IsReadOnly_44ddab2f := TRUE;
  p_IsRequired_44ddab2f := FALSE;
  p_Sequence_44ddab2f := 7;
  p_Status_44ddab2f := 'Active';
  p_IsCustom_44ddab2f := FALSE;
  p_MetadataSource_44ddab2f := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_44ddab2f,
    'IntegrationObjectID', p_IntegrationObjectID_44ddab2f,
    'Name', p_Name_44ddab2f,
    'DisplayName', p_DisplayName_44ddab2f,
    'Description', p_Description_44ddab2f,
    'Category', p_Category_44ddab2f,
    'Type', p_Type_44ddab2f,
    'Length', p_Length_44ddab2f,
    'Precision', p_Precision_44ddab2f,
    'Scale', p_Scale_44ddab2f,
    'AllowsNull', p_AllowsNull_44ddab2f,
    'DefaultValue', p_DefaultValue_44ddab2f,
    'IsPrimaryKey', p_IsPrimaryKey_44ddab2f,
    'IsUniqueKey', p_IsUniqueKey_44ddab2f,
    'IsReadOnly', p_IsReadOnly_44ddab2f,
    'IsRequired', p_IsRequired_44ddab2f,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_44ddab2f,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_44ddab2f,
    'Sequence', p_Sequence_44ddab2f,
    'Configuration', p_Configuration_44ddab2f,
    'Status', p_Status_44ddab2f,
    'IsCustom', p_IsCustom_44ddab2f,
    'MetadataSource', p_MetadataSource_44ddab2f
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_44ddab2f, p_IntegrationObjectID := p_IntegrationObjectID_44ddab2f, p_Name := p_Name_44ddab2f, p_DisplayName := p_DisplayName_44ddab2f, p_Description := p_Description_44ddab2f, p_Category := p_Category_44ddab2f, p_Category_Clear := TRUE, p_Type := p_Type_44ddab2f, p_Length := p_Length_44ddab2f, p_Precision := p_Precision_44ddab2f, p_Precision_Clear := TRUE, p_Scale := p_Scale_44ddab2f, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_44ddab2f, p_DefaultValue := p_DefaultValue_44ddab2f, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_44ddab2f, p_IsUniqueKey := p_IsUniqueKey_44ddab2f, p_IsReadOnly := p_IsReadOnly_44ddab2f, p_IsRequired := p_IsRequired_44ddab2f, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_44ddab2f, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_44ddab2f, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_44ddab2f, p_Configuration := p_Configuration_44ddab2f, p_Configuration_Clear := TRUE, p_Status := p_Status_44ddab2f, p_IsCustom := p_IsCustom_44ddab2f, p_MetadataSource := p_MetadataSource_44ddab2f);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5b9b9cca UUID;
  p_IntegrationObjectID_5b9b9cca UUID;
  p_Name_5b9b9cca VARCHAR(255);
  p_DisplayName_5b9b9cca VARCHAR(255);
  p_Description_5b9b9cca TEXT;
  p_Category_5b9b9cca VARCHAR(100);
  p_Type_5b9b9cca VARCHAR(100);
  p_Length_5b9b9cca INTEGER;
  p_Precision_5b9b9cca INTEGER;
  p_Scale_5b9b9cca INTEGER;
  p_AllowsNull_5b9b9cca BOOLEAN;
  p_DefaultValue_5b9b9cca VARCHAR(255);
  p_IsPrimaryKey_5b9b9cca BOOLEAN;
  p_IsUniqueKey_5b9b9cca BOOLEAN;
  p_IsReadOnly_5b9b9cca BOOLEAN;
  p_IsRequired_5b9b9cca BOOLEAN;
  p_RelatedIntegrationObjectID_5b9b9cca UUID;
  p_RelatedIntegrationObjectFieldName_5b9b9cca VARCHAR(255);
  p_Sequence_5b9b9cca INTEGER;
  p_Configuration_5b9b9cca TEXT;
  p_Status_5b9b9cca VARCHAR(25);
  p_IsCustom_5b9b9cca BOOLEAN;
  p_MetadataSource_5b9b9cca VARCHAR(20);
BEGIN
  p_ID_5b9b9cca := '0AF73931-AD1E-4F3C-BD66-C7CCC13713DD';
  p_IntegrationObjectID_5b9b9cca := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_Name_5b9b9cca := 'id';
  p_DisplayName_5b9b9cca := 'ID';
  p_Description_5b9b9cca := 'Internal Adaptive calendar ID.';
  p_Type_5b9b9cca := 'TEXT';
  p_Length_5b9b9cca := 64;
  p_AllowsNull_5b9b9cca := FALSE;
  p_IsPrimaryKey_5b9b9cca := TRUE;
  p_IsUniqueKey_5b9b9cca := TRUE;
  p_IsReadOnly_5b9b9cca := TRUE;
  p_IsRequired_5b9b9cca := TRUE;
  p_Sequence_5b9b9cca := 1;
  p_Status_5b9b9cca := 'Active';
  p_IsCustom_5b9b9cca := FALSE;
  p_MetadataSource_5b9b9cca := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5b9b9cca,
    'IntegrationObjectID', p_IntegrationObjectID_5b9b9cca,
    'Name', p_Name_5b9b9cca,
    'DisplayName', p_DisplayName_5b9b9cca,
    'Description', p_Description_5b9b9cca,
    'Category', p_Category_5b9b9cca,
    'Type', p_Type_5b9b9cca,
    'Length', p_Length_5b9b9cca,
    'Precision', p_Precision_5b9b9cca,
    'Scale', p_Scale_5b9b9cca,
    'AllowsNull', p_AllowsNull_5b9b9cca,
    'DefaultValue', p_DefaultValue_5b9b9cca,
    'IsPrimaryKey', p_IsPrimaryKey_5b9b9cca,
    'IsUniqueKey', p_IsUniqueKey_5b9b9cca,
    'IsReadOnly', p_IsReadOnly_5b9b9cca,
    'IsRequired', p_IsRequired_5b9b9cca,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5b9b9cca,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5b9b9cca,
    'Sequence', p_Sequence_5b9b9cca,
    'Configuration', p_Configuration_5b9b9cca,
    'Status', p_Status_5b9b9cca,
    'IsCustom', p_IsCustom_5b9b9cca,
    'MetadataSource', p_MetadataSource_5b9b9cca
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5b9b9cca, p_IntegrationObjectID := p_IntegrationObjectID_5b9b9cca, p_Name := p_Name_5b9b9cca, p_DisplayName := p_DisplayName_5b9b9cca, p_Description := p_Description_5b9b9cca, p_Category := p_Category_5b9b9cca, p_Category_Clear := TRUE, p_Type := p_Type_5b9b9cca, p_Length := p_Length_5b9b9cca, p_Precision := p_Precision_5b9b9cca, p_Precision_Clear := TRUE, p_Scale := p_Scale_5b9b9cca, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5b9b9cca, p_DefaultValue := p_DefaultValue_5b9b9cca, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5b9b9cca, p_IsUniqueKey := p_IsUniqueKey_5b9b9cca, p_IsReadOnly := p_IsReadOnly_5b9b9cca, p_IsRequired := p_IsRequired_5b9b9cca, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5b9b9cca, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5b9b9cca, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5b9b9cca, p_Configuration := p_Configuration_5b9b9cca, p_Configuration_Clear := TRUE, p_Status := p_Status_5b9b9cca, p_IsCustom := p_IsCustom_5b9b9cca, p_MetadataSource := p_MetadataSource_5b9b9cca);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_57c5ebb7 UUID;
  p_IntegrationObjectID_57c5ebb7 UUID;
  p_Name_57c5ebb7 VARCHAR(255);
  p_DisplayName_57c5ebb7 VARCHAR(255);
  p_Description_57c5ebb7 TEXT;
  p_Category_57c5ebb7 VARCHAR(100);
  p_Type_57c5ebb7 VARCHAR(100);
  p_Length_57c5ebb7 INTEGER;
  p_Precision_57c5ebb7 INTEGER;
  p_Scale_57c5ebb7 INTEGER;
  p_AllowsNull_57c5ebb7 BOOLEAN;
  p_DefaultValue_57c5ebb7 VARCHAR(255);
  p_IsPrimaryKey_57c5ebb7 BOOLEAN;
  p_IsUniqueKey_57c5ebb7 BOOLEAN;
  p_IsReadOnly_57c5ebb7 BOOLEAN;
  p_IsRequired_57c5ebb7 BOOLEAN;
  p_RelatedIntegrationObjectID_57c5ebb7 UUID;
  p_RelatedIntegrationObjectFieldName_57c5ebb7 VARCHAR(255);
  p_Sequence_57c5ebb7 INTEGER;
  p_Configuration_57c5ebb7 TEXT;
  p_Status_57c5ebb7 VARCHAR(25);
  p_IsCustom_57c5ebb7 BOOLEAN;
  p_MetadataSource_57c5ebb7 VARCHAR(20);
BEGIN
  p_ID_57c5ebb7 := 'EE65DCE7-4849-4BDD-BC95-A5BFBB4EDC65';
  p_IntegrationObjectID_57c5ebb7 := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_Name_57c5ebb7 := 'code';
  p_DisplayName_57c5ebb7 := 'Code';
  p_Description_57c5ebb7 := 'Calendar code identifier.';
  p_Type_57c5ebb7 := 'TEXT';
  p_Length_57c5ebb7 := 128;
  p_AllowsNull_57c5ebb7 := TRUE;
  p_IsPrimaryKey_57c5ebb7 := FALSE;
  p_IsUniqueKey_57c5ebb7 := FALSE;
  p_IsReadOnly_57c5ebb7 := TRUE;
  p_IsRequired_57c5ebb7 := FALSE;
  p_Sequence_57c5ebb7 := 2;
  p_Status_57c5ebb7 := 'Active';
  p_IsCustom_57c5ebb7 := FALSE;
  p_MetadataSource_57c5ebb7 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_57c5ebb7,
    'IntegrationObjectID', p_IntegrationObjectID_57c5ebb7,
    'Name', p_Name_57c5ebb7,
    'DisplayName', p_DisplayName_57c5ebb7,
    'Description', p_Description_57c5ebb7,
    'Category', p_Category_57c5ebb7,
    'Type', p_Type_57c5ebb7,
    'Length', p_Length_57c5ebb7,
    'Precision', p_Precision_57c5ebb7,
    'Scale', p_Scale_57c5ebb7,
    'AllowsNull', p_AllowsNull_57c5ebb7,
    'DefaultValue', p_DefaultValue_57c5ebb7,
    'IsPrimaryKey', p_IsPrimaryKey_57c5ebb7,
    'IsUniqueKey', p_IsUniqueKey_57c5ebb7,
    'IsReadOnly', p_IsReadOnly_57c5ebb7,
    'IsRequired', p_IsRequired_57c5ebb7,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_57c5ebb7,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_57c5ebb7,
    'Sequence', p_Sequence_57c5ebb7,
    'Configuration', p_Configuration_57c5ebb7,
    'Status', p_Status_57c5ebb7,
    'IsCustom', p_IsCustom_57c5ebb7,
    'MetadataSource', p_MetadataSource_57c5ebb7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_57c5ebb7, p_IntegrationObjectID := p_IntegrationObjectID_57c5ebb7, p_Name := p_Name_57c5ebb7, p_DisplayName := p_DisplayName_57c5ebb7, p_Description := p_Description_57c5ebb7, p_Category := p_Category_57c5ebb7, p_Category_Clear := TRUE, p_Type := p_Type_57c5ebb7, p_Length := p_Length_57c5ebb7, p_Precision := p_Precision_57c5ebb7, p_Precision_Clear := TRUE, p_Scale := p_Scale_57c5ebb7, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_57c5ebb7, p_DefaultValue := p_DefaultValue_57c5ebb7, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_57c5ebb7, p_IsUniqueKey := p_IsUniqueKey_57c5ebb7, p_IsReadOnly := p_IsReadOnly_57c5ebb7, p_IsRequired := p_IsRequired_57c5ebb7, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_57c5ebb7, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_57c5ebb7, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_57c5ebb7, p_Configuration := p_Configuration_57c5ebb7, p_Configuration_Clear := TRUE, p_Status := p_Status_57c5ebb7, p_IsCustom := p_IsCustom_57c5ebb7, p_MetadataSource := p_MetadataSource_57c5ebb7);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_be43cb62 UUID;
  p_IntegrationObjectID_be43cb62 UUID;
  p_Name_be43cb62 VARCHAR(255);
  p_DisplayName_be43cb62 VARCHAR(255);
  p_Description_be43cb62 TEXT;
  p_Category_be43cb62 VARCHAR(100);
  p_Type_be43cb62 VARCHAR(100);
  p_Length_be43cb62 INTEGER;
  p_Precision_be43cb62 INTEGER;
  p_Scale_be43cb62 INTEGER;
  p_AllowsNull_be43cb62 BOOLEAN;
  p_DefaultValue_be43cb62 VARCHAR(255);
  p_IsPrimaryKey_be43cb62 BOOLEAN;
  p_IsUniqueKey_be43cb62 BOOLEAN;
  p_IsReadOnly_be43cb62 BOOLEAN;
  p_IsRequired_be43cb62 BOOLEAN;
  p_RelatedIntegrationObjectID_be43cb62 UUID;
  p_RelatedIntegrationObjectFieldName_be43cb62 VARCHAR(255);
  p_Sequence_be43cb62 INTEGER;
  p_Configuration_be43cb62 TEXT;
  p_Status_be43cb62 VARCHAR(25);
  p_IsCustom_be43cb62 BOOLEAN;
  p_MetadataSource_be43cb62 VARCHAR(20);
BEGIN
  p_ID_be43cb62 := '2E870F50-C4B3-4D90-8EA7-5F8550522FFF';
  p_IntegrationObjectID_be43cb62 := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_Name_be43cb62 := 'name';
  p_DisplayName_be43cb62 := 'Name';
  p_Description_be43cb62 := 'Calendar display name.';
  p_Type_be43cb62 := 'TEXT';
  p_Length_be43cb62 := 255;
  p_AllowsNull_be43cb62 := TRUE;
  p_IsPrimaryKey_be43cb62 := FALSE;
  p_IsUniqueKey_be43cb62 := FALSE;
  p_IsReadOnly_be43cb62 := TRUE;
  p_IsRequired_be43cb62 := FALSE;
  p_Sequence_be43cb62 := 3;
  p_Status_be43cb62 := 'Active';
  p_IsCustom_be43cb62 := FALSE;
  p_MetadataSource_be43cb62 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_be43cb62,
    'IntegrationObjectID', p_IntegrationObjectID_be43cb62,
    'Name', p_Name_be43cb62,
    'DisplayName', p_DisplayName_be43cb62,
    'Description', p_Description_be43cb62,
    'Category', p_Category_be43cb62,
    'Type', p_Type_be43cb62,
    'Length', p_Length_be43cb62,
    'Precision', p_Precision_be43cb62,
    'Scale', p_Scale_be43cb62,
    'AllowsNull', p_AllowsNull_be43cb62,
    'DefaultValue', p_DefaultValue_be43cb62,
    'IsPrimaryKey', p_IsPrimaryKey_be43cb62,
    'IsUniqueKey', p_IsUniqueKey_be43cb62,
    'IsReadOnly', p_IsReadOnly_be43cb62,
    'IsRequired', p_IsRequired_be43cb62,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_be43cb62,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_be43cb62,
    'Sequence', p_Sequence_be43cb62,
    'Configuration', p_Configuration_be43cb62,
    'Status', p_Status_be43cb62,
    'IsCustom', p_IsCustom_be43cb62,
    'MetadataSource', p_MetadataSource_be43cb62
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_be43cb62, p_IntegrationObjectID := p_IntegrationObjectID_be43cb62, p_Name := p_Name_be43cb62, p_DisplayName := p_DisplayName_be43cb62, p_Description := p_Description_be43cb62, p_Category := p_Category_be43cb62, p_Category_Clear := TRUE, p_Type := p_Type_be43cb62, p_Length := p_Length_be43cb62, p_Precision := p_Precision_be43cb62, p_Precision_Clear := TRUE, p_Scale := p_Scale_be43cb62, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_be43cb62, p_DefaultValue := p_DefaultValue_be43cb62, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_be43cb62, p_IsUniqueKey := p_IsUniqueKey_be43cb62, p_IsReadOnly := p_IsReadOnly_be43cb62, p_IsRequired := p_IsRequired_be43cb62, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_be43cb62, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_be43cb62, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_be43cb62, p_Configuration := p_Configuration_be43cb62, p_Configuration_Clear := TRUE, p_Status := p_Status_be43cb62, p_IsCustom := p_IsCustom_be43cb62, p_MetadataSource := p_MetadataSource_be43cb62);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_b6ae2df5 UUID;
  p_IntegrationObjectID_b6ae2df5 UUID;
  p_Name_b6ae2df5 VARCHAR(255);
  p_DisplayName_b6ae2df5 VARCHAR(255);
  p_Description_b6ae2df5 TEXT;
  p_Category_b6ae2df5 VARCHAR(100);
  p_Type_b6ae2df5 VARCHAR(100);
  p_Length_b6ae2df5 INTEGER;
  p_Precision_b6ae2df5 INTEGER;
  p_Scale_b6ae2df5 INTEGER;
  p_AllowsNull_b6ae2df5 BOOLEAN;
  p_DefaultValue_b6ae2df5 VARCHAR(255);
  p_IsPrimaryKey_b6ae2df5 BOOLEAN;
  p_IsUniqueKey_b6ae2df5 BOOLEAN;
  p_IsReadOnly_b6ae2df5 BOOLEAN;
  p_IsRequired_b6ae2df5 BOOLEAN;
  p_RelatedIntegrationObjectID_b6ae2df5 UUID;
  p_RelatedIntegrationObjectFieldName_b6ae2df5 VARCHAR(255);
  p_Sequence_b6ae2df5 INTEGER;
  p_Configuration_b6ae2df5 TEXT;
  p_Status_b6ae2df5 VARCHAR(25);
  p_IsCustom_b6ae2df5 BOOLEAN;
  p_MetadataSource_b6ae2df5 VARCHAR(20);
BEGIN
  p_ID_b6ae2df5 := '9B69A6BF-6972-4194-BECF-923D2C33976B';
  p_IntegrationObjectID_b6ae2df5 := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_Name_b6ae2df5 := 'isDefault';
  p_DisplayName_b6ae2df5 := 'Is Default';
  p_Description_b6ae2df5 := 'Whether this is the default fiscal calendar.';
  p_Type_b6ae2df5 := 'boolean';
  p_AllowsNull_b6ae2df5 := TRUE;
  p_IsPrimaryKey_b6ae2df5 := FALSE;
  p_IsUniqueKey_b6ae2df5 := FALSE;
  p_IsReadOnly_b6ae2df5 := TRUE;
  p_IsRequired_b6ae2df5 := FALSE;
  p_Sequence_b6ae2df5 := 4;
  p_Status_b6ae2df5 := 'Active';
  p_IsCustom_b6ae2df5 := FALSE;
  p_MetadataSource_b6ae2df5 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_b6ae2df5,
    'IntegrationObjectID', p_IntegrationObjectID_b6ae2df5,
    'Name', p_Name_b6ae2df5,
    'DisplayName', p_DisplayName_b6ae2df5,
    'Description', p_Description_b6ae2df5,
    'Category', p_Category_b6ae2df5,
    'Type', p_Type_b6ae2df5,
    'Length', p_Length_b6ae2df5,
    'Precision', p_Precision_b6ae2df5,
    'Scale', p_Scale_b6ae2df5,
    'AllowsNull', p_AllowsNull_b6ae2df5,
    'DefaultValue', p_DefaultValue_b6ae2df5,
    'IsPrimaryKey', p_IsPrimaryKey_b6ae2df5,
    'IsUniqueKey', p_IsUniqueKey_b6ae2df5,
    'IsReadOnly', p_IsReadOnly_b6ae2df5,
    'IsRequired', p_IsRequired_b6ae2df5,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_b6ae2df5,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_b6ae2df5,
    'Sequence', p_Sequence_b6ae2df5,
    'Configuration', p_Configuration_b6ae2df5,
    'Status', p_Status_b6ae2df5,
    'IsCustom', p_IsCustom_b6ae2df5,
    'MetadataSource', p_MetadataSource_b6ae2df5
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_b6ae2df5, p_IntegrationObjectID := p_IntegrationObjectID_b6ae2df5, p_Name := p_Name_b6ae2df5, p_DisplayName := p_DisplayName_b6ae2df5, p_Description := p_Description_b6ae2df5, p_Category := p_Category_b6ae2df5, p_Category_Clear := TRUE, p_Type := p_Type_b6ae2df5, p_Length := p_Length_b6ae2df5, p_Length_Clear := TRUE, p_Precision := p_Precision_b6ae2df5, p_Precision_Clear := TRUE, p_Scale := p_Scale_b6ae2df5, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_b6ae2df5, p_DefaultValue := p_DefaultValue_b6ae2df5, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_b6ae2df5, p_IsUniqueKey := p_IsUniqueKey_b6ae2df5, p_IsReadOnly := p_IsReadOnly_b6ae2df5, p_IsRequired := p_IsRequired_b6ae2df5, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_b6ae2df5, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_b6ae2df5, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_b6ae2df5, p_Configuration := p_Configuration_b6ae2df5, p_Configuration_Clear := TRUE, p_Status := p_Status_b6ae2df5, p_IsCustom := p_IsCustom_b6ae2df5, p_MetadataSource := p_MetadataSource_b6ae2df5);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_93af0e3d UUID;
  p_IntegrationObjectID_93af0e3d UUID;
  p_Name_93af0e3d VARCHAR(255);
  p_DisplayName_93af0e3d VARCHAR(255);
  p_Description_93af0e3d TEXT;
  p_Category_93af0e3d VARCHAR(100);
  p_Type_93af0e3d VARCHAR(100);
  p_Length_93af0e3d INTEGER;
  p_Precision_93af0e3d INTEGER;
  p_Scale_93af0e3d INTEGER;
  p_AllowsNull_93af0e3d BOOLEAN;
  p_DefaultValue_93af0e3d VARCHAR(255);
  p_IsPrimaryKey_93af0e3d BOOLEAN;
  p_IsUniqueKey_93af0e3d BOOLEAN;
  p_IsReadOnly_93af0e3d BOOLEAN;
  p_IsRequired_93af0e3d BOOLEAN;
  p_RelatedIntegrationObjectID_93af0e3d UUID;
  p_RelatedIntegrationObjectFieldName_93af0e3d VARCHAR(255);
  p_Sequence_93af0e3d INTEGER;
  p_Configuration_93af0e3d TEXT;
  p_Status_93af0e3d VARCHAR(25);
  p_IsCustom_93af0e3d BOOLEAN;
  p_MetadataSource_93af0e3d VARCHAR(20);
BEGIN
  p_ID_93af0e3d := '0ECBA1A9-9441-4421-974E-3D279F4AE075';
  p_IntegrationObjectID_93af0e3d := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_93af0e3d := 'id';
  p_DisplayName_93af0e3d := 'ID';
  p_Description_93af0e3d := 'Internal Adaptive time stratum ID.';
  p_Type_93af0e3d := 'TEXT';
  p_Length_93af0e3d := 64;
  p_AllowsNull_93af0e3d := FALSE;
  p_IsPrimaryKey_93af0e3d := TRUE;
  p_IsUniqueKey_93af0e3d := TRUE;
  p_IsReadOnly_93af0e3d := TRUE;
  p_IsRequired_93af0e3d := TRUE;
  p_Sequence_93af0e3d := 1;
  p_Status_93af0e3d := 'Active';
  p_IsCustom_93af0e3d := FALSE;
  p_MetadataSource_93af0e3d := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_93af0e3d,
    'IntegrationObjectID', p_IntegrationObjectID_93af0e3d,
    'Name', p_Name_93af0e3d,
    'DisplayName', p_DisplayName_93af0e3d,
    'Description', p_Description_93af0e3d,
    'Category', p_Category_93af0e3d,
    'Type', p_Type_93af0e3d,
    'Length', p_Length_93af0e3d,
    'Precision', p_Precision_93af0e3d,
    'Scale', p_Scale_93af0e3d,
    'AllowsNull', p_AllowsNull_93af0e3d,
    'DefaultValue', p_DefaultValue_93af0e3d,
    'IsPrimaryKey', p_IsPrimaryKey_93af0e3d,
    'IsUniqueKey', p_IsUniqueKey_93af0e3d,
    'IsReadOnly', p_IsReadOnly_93af0e3d,
    'IsRequired', p_IsRequired_93af0e3d,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_93af0e3d,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_93af0e3d,
    'Sequence', p_Sequence_93af0e3d,
    'Configuration', p_Configuration_93af0e3d,
    'Status', p_Status_93af0e3d,
    'IsCustom', p_IsCustom_93af0e3d,
    'MetadataSource', p_MetadataSource_93af0e3d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_93af0e3d, p_IntegrationObjectID := p_IntegrationObjectID_93af0e3d, p_Name := p_Name_93af0e3d, p_DisplayName := p_DisplayName_93af0e3d, p_Description := p_Description_93af0e3d, p_Category := p_Category_93af0e3d, p_Category_Clear := TRUE, p_Type := p_Type_93af0e3d, p_Length := p_Length_93af0e3d, p_Precision := p_Precision_93af0e3d, p_Precision_Clear := TRUE, p_Scale := p_Scale_93af0e3d, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_93af0e3d, p_DefaultValue := p_DefaultValue_93af0e3d, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_93af0e3d, p_IsUniqueKey := p_IsUniqueKey_93af0e3d, p_IsReadOnly := p_IsReadOnly_93af0e3d, p_IsRequired := p_IsRequired_93af0e3d, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_93af0e3d, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_93af0e3d, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_93af0e3d, p_Configuration := p_Configuration_93af0e3d, p_Configuration_Clear := TRUE, p_Status := p_Status_93af0e3d, p_IsCustom := p_IsCustom_93af0e3d, p_MetadataSource := p_MetadataSource_93af0e3d);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1f51d3a5 UUID;
  p_IntegrationObjectID_1f51d3a5 UUID;
  p_Name_1f51d3a5 VARCHAR(255);
  p_DisplayName_1f51d3a5 VARCHAR(255);
  p_Description_1f51d3a5 TEXT;
  p_Category_1f51d3a5 VARCHAR(100);
  p_Type_1f51d3a5 VARCHAR(100);
  p_Length_1f51d3a5 INTEGER;
  p_Precision_1f51d3a5 INTEGER;
  p_Scale_1f51d3a5 INTEGER;
  p_AllowsNull_1f51d3a5 BOOLEAN;
  p_DefaultValue_1f51d3a5 VARCHAR(255);
  p_IsPrimaryKey_1f51d3a5 BOOLEAN;
  p_IsUniqueKey_1f51d3a5 BOOLEAN;
  p_IsReadOnly_1f51d3a5 BOOLEAN;
  p_IsRequired_1f51d3a5 BOOLEAN;
  p_RelatedIntegrationObjectID_1f51d3a5 UUID;
  p_RelatedIntegrationObjectFieldName_1f51d3a5 VARCHAR(255);
  p_Sequence_1f51d3a5 INTEGER;
  p_Configuration_1f51d3a5 TEXT;
  p_Status_1f51d3a5 VARCHAR(25);
  p_IsCustom_1f51d3a5 BOOLEAN;
  p_MetadataSource_1f51d3a5 VARCHAR(20);
BEGIN
  p_ID_1f51d3a5 := '20C89DD3-8F5F-4FB5-9F86-E37266A3E1C7';
  p_IntegrationObjectID_1f51d3a5 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_1f51d3a5 := 'calendarId';
  p_DisplayName_1f51d3a5 := 'Calendar ID';
  p_Description_1f51d3a5 := 'Owning fiscal calendar ID.';
  p_Type_1f51d3a5 := 'TEXT';
  p_Length_1f51d3a5 := 64;
  p_AllowsNull_1f51d3a5 := TRUE;
  p_IsPrimaryKey_1f51d3a5 := FALSE;
  p_IsUniqueKey_1f51d3a5 := FALSE;
  p_IsReadOnly_1f51d3a5 := TRUE;
  p_IsRequired_1f51d3a5 := FALSE;
  p_RelatedIntegrationObjectID_1f51d3a5 := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_RelatedIntegrationObjectFieldName_1f51d3a5 := 'id';
  p_Sequence_1f51d3a5 := 2;
  p_Status_1f51d3a5 := 'Active';
  p_IsCustom_1f51d3a5 := FALSE;
  p_MetadataSource_1f51d3a5 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1f51d3a5,
    'IntegrationObjectID', p_IntegrationObjectID_1f51d3a5,
    'Name', p_Name_1f51d3a5,
    'DisplayName', p_DisplayName_1f51d3a5,
    'Description', p_Description_1f51d3a5,
    'Category', p_Category_1f51d3a5,
    'Type', p_Type_1f51d3a5,
    'Length', p_Length_1f51d3a5,
    'Precision', p_Precision_1f51d3a5,
    'Scale', p_Scale_1f51d3a5,
    'AllowsNull', p_AllowsNull_1f51d3a5,
    'DefaultValue', p_DefaultValue_1f51d3a5,
    'IsPrimaryKey', p_IsPrimaryKey_1f51d3a5,
    'IsUniqueKey', p_IsUniqueKey_1f51d3a5,
    'IsReadOnly', p_IsReadOnly_1f51d3a5,
    'IsRequired', p_IsRequired_1f51d3a5,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1f51d3a5,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1f51d3a5,
    'Sequence', p_Sequence_1f51d3a5,
    'Configuration', p_Configuration_1f51d3a5,
    'Status', p_Status_1f51d3a5,
    'IsCustom', p_IsCustom_1f51d3a5,
    'MetadataSource', p_MetadataSource_1f51d3a5
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1f51d3a5, p_IntegrationObjectID := p_IntegrationObjectID_1f51d3a5, p_Name := p_Name_1f51d3a5, p_DisplayName := p_DisplayName_1f51d3a5, p_Description := p_Description_1f51d3a5, p_Category := p_Category_1f51d3a5, p_Category_Clear := TRUE, p_Type := p_Type_1f51d3a5, p_Length := p_Length_1f51d3a5, p_Precision := p_Precision_1f51d3a5, p_Precision_Clear := TRUE, p_Scale := p_Scale_1f51d3a5, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1f51d3a5, p_DefaultValue := p_DefaultValue_1f51d3a5, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1f51d3a5, p_IsUniqueKey := p_IsUniqueKey_1f51d3a5, p_IsReadOnly := p_IsReadOnly_1f51d3a5, p_IsRequired := p_IsRequired_1f51d3a5, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1f51d3a5, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1f51d3a5, p_Sequence := p_Sequence_1f51d3a5, p_Configuration := p_Configuration_1f51d3a5, p_Configuration_Clear := TRUE, p_Status := p_Status_1f51d3a5, p_IsCustom := p_IsCustom_1f51d3a5, p_MetadataSource := p_MetadataSource_1f51d3a5);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_45cd4f11 UUID;
  p_IntegrationObjectID_45cd4f11 UUID;
  p_Name_45cd4f11 VARCHAR(255);
  p_DisplayName_45cd4f11 VARCHAR(255);
  p_Description_45cd4f11 TEXT;
  p_Category_45cd4f11 VARCHAR(100);
  p_Type_45cd4f11 VARCHAR(100);
  p_Length_45cd4f11 INTEGER;
  p_Precision_45cd4f11 INTEGER;
  p_Scale_45cd4f11 INTEGER;
  p_AllowsNull_45cd4f11 BOOLEAN;
  p_DefaultValue_45cd4f11 VARCHAR(255);
  p_IsPrimaryKey_45cd4f11 BOOLEAN;
  p_IsUniqueKey_45cd4f11 BOOLEAN;
  p_IsReadOnly_45cd4f11 BOOLEAN;
  p_IsRequired_45cd4f11 BOOLEAN;
  p_RelatedIntegrationObjectID_45cd4f11 UUID;
  p_RelatedIntegrationObjectFieldName_45cd4f11 VARCHAR(255);
  p_Sequence_45cd4f11 INTEGER;
  p_Configuration_45cd4f11 TEXT;
  p_Status_45cd4f11 VARCHAR(25);
  p_IsCustom_45cd4f11 BOOLEAN;
  p_MetadataSource_45cd4f11 VARCHAR(20);
BEGIN
  p_ID_45cd4f11 := '7B6E9560-295F-415B-992F-7EA63B92161A';
  p_IntegrationObjectID_45cd4f11 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_45cd4f11 := 'parentId';
  p_DisplayName_45cd4f11 := 'Parent ID';
  p_Description_45cd4f11 := 'Parent time stratum ID when nested.';
  p_Type_45cd4f11 := 'TEXT';
  p_Length_45cd4f11 := 64;
  p_AllowsNull_45cd4f11 := TRUE;
  p_IsPrimaryKey_45cd4f11 := FALSE;
  p_IsUniqueKey_45cd4f11 := FALSE;
  p_IsReadOnly_45cd4f11 := TRUE;
  p_IsRequired_45cd4f11 := FALSE;
  p_Sequence_45cd4f11 := 3;
  p_Status_45cd4f11 := 'Active';
  p_IsCustom_45cd4f11 := FALSE;
  p_MetadataSource_45cd4f11 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_45cd4f11,
    'IntegrationObjectID', p_IntegrationObjectID_45cd4f11,
    'Name', p_Name_45cd4f11,
    'DisplayName', p_DisplayName_45cd4f11,
    'Description', p_Description_45cd4f11,
    'Category', p_Category_45cd4f11,
    'Type', p_Type_45cd4f11,
    'Length', p_Length_45cd4f11,
    'Precision', p_Precision_45cd4f11,
    'Scale', p_Scale_45cd4f11,
    'AllowsNull', p_AllowsNull_45cd4f11,
    'DefaultValue', p_DefaultValue_45cd4f11,
    'IsPrimaryKey', p_IsPrimaryKey_45cd4f11,
    'IsUniqueKey', p_IsUniqueKey_45cd4f11,
    'IsReadOnly', p_IsReadOnly_45cd4f11,
    'IsRequired', p_IsRequired_45cd4f11,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_45cd4f11,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_45cd4f11,
    'Sequence', p_Sequence_45cd4f11,
    'Configuration', p_Configuration_45cd4f11,
    'Status', p_Status_45cd4f11,
    'IsCustom', p_IsCustom_45cd4f11,
    'MetadataSource', p_MetadataSource_45cd4f11
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_45cd4f11, p_IntegrationObjectID := p_IntegrationObjectID_45cd4f11, p_Name := p_Name_45cd4f11, p_DisplayName := p_DisplayName_45cd4f11, p_Description := p_Description_45cd4f11, p_Category := p_Category_45cd4f11, p_Category_Clear := TRUE, p_Type := p_Type_45cd4f11, p_Length := p_Length_45cd4f11, p_Precision := p_Precision_45cd4f11, p_Precision_Clear := TRUE, p_Scale := p_Scale_45cd4f11, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_45cd4f11, p_DefaultValue := p_DefaultValue_45cd4f11, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_45cd4f11, p_IsUniqueKey := p_IsUniqueKey_45cd4f11, p_IsReadOnly := p_IsReadOnly_45cd4f11, p_IsRequired := p_IsRequired_45cd4f11, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_45cd4f11, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_45cd4f11, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_45cd4f11, p_Configuration := p_Configuration_45cd4f11, p_Configuration_Clear := TRUE, p_Status := p_Status_45cd4f11, p_IsCustom := p_IsCustom_45cd4f11, p_MetadataSource := p_MetadataSource_45cd4f11);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_4ae296d7 UUID;
  p_IntegrationObjectID_4ae296d7 UUID;
  p_Name_4ae296d7 VARCHAR(255);
  p_DisplayName_4ae296d7 VARCHAR(255);
  p_Description_4ae296d7 TEXT;
  p_Category_4ae296d7 VARCHAR(100);
  p_Type_4ae296d7 VARCHAR(100);
  p_Length_4ae296d7 INTEGER;
  p_Precision_4ae296d7 INTEGER;
  p_Scale_4ae296d7 INTEGER;
  p_AllowsNull_4ae296d7 BOOLEAN;
  p_DefaultValue_4ae296d7 VARCHAR(255);
  p_IsPrimaryKey_4ae296d7 BOOLEAN;
  p_IsUniqueKey_4ae296d7 BOOLEAN;
  p_IsReadOnly_4ae296d7 BOOLEAN;
  p_IsRequired_4ae296d7 BOOLEAN;
  p_RelatedIntegrationObjectID_4ae296d7 UUID;
  p_RelatedIntegrationObjectFieldName_4ae296d7 VARCHAR(255);
  p_Sequence_4ae296d7 INTEGER;
  p_Configuration_4ae296d7 TEXT;
  p_Status_4ae296d7 VARCHAR(25);
  p_IsCustom_4ae296d7 BOOLEAN;
  p_MetadataSource_4ae296d7 VARCHAR(20);
BEGIN
  p_ID_4ae296d7 := '1F160BB0-A677-45B4-A14E-124E1D248962';
  p_IntegrationObjectID_4ae296d7 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_4ae296d7 := 'code';
  p_DisplayName_4ae296d7 := 'Code';
  p_Description_4ae296d7 := 'Stratum code (for example, year, qtr, month).';
  p_Type_4ae296d7 := 'TEXT';
  p_Length_4ae296d7 := 64;
  p_AllowsNull_4ae296d7 := TRUE;
  p_IsPrimaryKey_4ae296d7 := FALSE;
  p_IsUniqueKey_4ae296d7 := FALSE;
  p_IsReadOnly_4ae296d7 := TRUE;
  p_IsRequired_4ae296d7 := FALSE;
  p_Sequence_4ae296d7 := 4;
  p_Status_4ae296d7 := 'Active';
  p_IsCustom_4ae296d7 := FALSE;
  p_MetadataSource_4ae296d7 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_4ae296d7,
    'IntegrationObjectID', p_IntegrationObjectID_4ae296d7,
    'Name', p_Name_4ae296d7,
    'DisplayName', p_DisplayName_4ae296d7,
    'Description', p_Description_4ae296d7,
    'Category', p_Category_4ae296d7,
    'Type', p_Type_4ae296d7,
    'Length', p_Length_4ae296d7,
    'Precision', p_Precision_4ae296d7,
    'Scale', p_Scale_4ae296d7,
    'AllowsNull', p_AllowsNull_4ae296d7,
    'DefaultValue', p_DefaultValue_4ae296d7,
    'IsPrimaryKey', p_IsPrimaryKey_4ae296d7,
    'IsUniqueKey', p_IsUniqueKey_4ae296d7,
    'IsReadOnly', p_IsReadOnly_4ae296d7,
    'IsRequired', p_IsRequired_4ae296d7,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_4ae296d7,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_4ae296d7,
    'Sequence', p_Sequence_4ae296d7,
    'Configuration', p_Configuration_4ae296d7,
    'Status', p_Status_4ae296d7,
    'IsCustom', p_IsCustom_4ae296d7,
    'MetadataSource', p_MetadataSource_4ae296d7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_4ae296d7, p_IntegrationObjectID := p_IntegrationObjectID_4ae296d7, p_Name := p_Name_4ae296d7, p_DisplayName := p_DisplayName_4ae296d7, p_Description := p_Description_4ae296d7, p_Category := p_Category_4ae296d7, p_Category_Clear := TRUE, p_Type := p_Type_4ae296d7, p_Length := p_Length_4ae296d7, p_Precision := p_Precision_4ae296d7, p_Precision_Clear := TRUE, p_Scale := p_Scale_4ae296d7, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_4ae296d7, p_DefaultValue := p_DefaultValue_4ae296d7, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_4ae296d7, p_IsUniqueKey := p_IsUniqueKey_4ae296d7, p_IsReadOnly := p_IsReadOnly_4ae296d7, p_IsRequired := p_IsRequired_4ae296d7, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_4ae296d7, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_4ae296d7, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_4ae296d7, p_Configuration := p_Configuration_4ae296d7, p_Configuration_Clear := TRUE, p_Status := p_Status_4ae296d7, p_IsCustom := p_IsCustom_4ae296d7, p_MetadataSource := p_MetadataSource_4ae296d7);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e7152546 UUID;
  p_IntegrationObjectID_e7152546 UUID;
  p_Name_e7152546 VARCHAR(255);
  p_DisplayName_e7152546 VARCHAR(255);
  p_Description_e7152546 TEXT;
  p_Category_e7152546 VARCHAR(100);
  p_Type_e7152546 VARCHAR(100);
  p_Length_e7152546 INTEGER;
  p_Precision_e7152546 INTEGER;
  p_Scale_e7152546 INTEGER;
  p_AllowsNull_e7152546 BOOLEAN;
  p_DefaultValue_e7152546 VARCHAR(255);
  p_IsPrimaryKey_e7152546 BOOLEAN;
  p_IsUniqueKey_e7152546 BOOLEAN;
  p_IsReadOnly_e7152546 BOOLEAN;
  p_IsRequired_e7152546 BOOLEAN;
  p_RelatedIntegrationObjectID_e7152546 UUID;
  p_RelatedIntegrationObjectFieldName_e7152546 VARCHAR(255);
  p_Sequence_e7152546 INTEGER;
  p_Configuration_e7152546 TEXT;
  p_Status_e7152546 VARCHAR(25);
  p_IsCustom_e7152546 BOOLEAN;
  p_MetadataSource_e7152546 VARCHAR(20);
BEGIN
  p_ID_e7152546 := 'C60C6451-A393-4780-A4F0-A767305F60BB';
  p_IntegrationObjectID_e7152546 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_e7152546 := 'label';
  p_DisplayName_e7152546 := 'Label';
  p_Description_e7152546 := 'Display label for the stratum.';
  p_Type_e7152546 := 'TEXT';
  p_Length_e7152546 := 128;
  p_AllowsNull_e7152546 := TRUE;
  p_IsPrimaryKey_e7152546 := FALSE;
  p_IsUniqueKey_e7152546 := FALSE;
  p_IsReadOnly_e7152546 := TRUE;
  p_IsRequired_e7152546 := FALSE;
  p_Sequence_e7152546 := 5;
  p_Status_e7152546 := 'Active';
  p_IsCustom_e7152546 := FALSE;
  p_MetadataSource_e7152546 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e7152546,
    'IntegrationObjectID', p_IntegrationObjectID_e7152546,
    'Name', p_Name_e7152546,
    'DisplayName', p_DisplayName_e7152546,
    'Description', p_Description_e7152546,
    'Category', p_Category_e7152546,
    'Type', p_Type_e7152546,
    'Length', p_Length_e7152546,
    'Precision', p_Precision_e7152546,
    'Scale', p_Scale_e7152546,
    'AllowsNull', p_AllowsNull_e7152546,
    'DefaultValue', p_DefaultValue_e7152546,
    'IsPrimaryKey', p_IsPrimaryKey_e7152546,
    'IsUniqueKey', p_IsUniqueKey_e7152546,
    'IsReadOnly', p_IsReadOnly_e7152546,
    'IsRequired', p_IsRequired_e7152546,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e7152546,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e7152546,
    'Sequence', p_Sequence_e7152546,
    'Configuration', p_Configuration_e7152546,
    'Status', p_Status_e7152546,
    'IsCustom', p_IsCustom_e7152546,
    'MetadataSource', p_MetadataSource_e7152546
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e7152546, p_IntegrationObjectID := p_IntegrationObjectID_e7152546, p_Name := p_Name_e7152546, p_DisplayName := p_DisplayName_e7152546, p_Description := p_Description_e7152546, p_Category := p_Category_e7152546, p_Category_Clear := TRUE, p_Type := p_Type_e7152546, p_Length := p_Length_e7152546, p_Precision := p_Precision_e7152546, p_Precision_Clear := TRUE, p_Scale := p_Scale_e7152546, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e7152546, p_DefaultValue := p_DefaultValue_e7152546, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e7152546, p_IsUniqueKey := p_IsUniqueKey_e7152546, p_IsReadOnly := p_IsReadOnly_e7152546, p_IsRequired := p_IsRequired_e7152546, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e7152546, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e7152546, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e7152546, p_Configuration := p_Configuration_e7152546, p_Configuration_Clear := TRUE, p_Status := p_Status_e7152546, p_IsCustom := p_IsCustom_e7152546, p_MetadataSource := p_MetadataSource_e7152546);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_d32a0d4d UUID;
  p_IntegrationObjectID_d32a0d4d UUID;
  p_Name_d32a0d4d VARCHAR(255);
  p_DisplayName_d32a0d4d VARCHAR(255);
  p_Description_d32a0d4d TEXT;
  p_Category_d32a0d4d VARCHAR(100);
  p_Type_d32a0d4d VARCHAR(100);
  p_Length_d32a0d4d INTEGER;
  p_Precision_d32a0d4d INTEGER;
  p_Scale_d32a0d4d INTEGER;
  p_AllowsNull_d32a0d4d BOOLEAN;
  p_DefaultValue_d32a0d4d VARCHAR(255);
  p_IsPrimaryKey_d32a0d4d BOOLEAN;
  p_IsUniqueKey_d32a0d4d BOOLEAN;
  p_IsReadOnly_d32a0d4d BOOLEAN;
  p_IsRequired_d32a0d4d BOOLEAN;
  p_RelatedIntegrationObjectID_d32a0d4d UUID;
  p_RelatedIntegrationObjectFieldName_d32a0d4d VARCHAR(255);
  p_Sequence_d32a0d4d INTEGER;
  p_Configuration_d32a0d4d TEXT;
  p_Status_d32a0d4d VARCHAR(25);
  p_IsCustom_d32a0d4d BOOLEAN;
  p_MetadataSource_d32a0d4d VARCHAR(20);
BEGIN
  p_ID_d32a0d4d := 'C331C62F-9300-4D4F-BA9B-12E588816B17';
  p_IntegrationObjectID_d32a0d4d := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_d32a0d4d := 'shortName';
  p_DisplayName_d32a0d4d := 'Short Name';
  p_Description_d32a0d4d := 'Abbreviated stratum name.';
  p_Type_d32a0d4d := 'TEXT';
  p_Length_d32a0d4d := 64;
  p_AllowsNull_d32a0d4d := TRUE;
  p_IsPrimaryKey_d32a0d4d := FALSE;
  p_IsUniqueKey_d32a0d4d := FALSE;
  p_IsReadOnly_d32a0d4d := TRUE;
  p_IsRequired_d32a0d4d := FALSE;
  p_Sequence_d32a0d4d := 6;
  p_Status_d32a0d4d := 'Active';
  p_IsCustom_d32a0d4d := FALSE;
  p_MetadataSource_d32a0d4d := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_d32a0d4d,
    'IntegrationObjectID', p_IntegrationObjectID_d32a0d4d,
    'Name', p_Name_d32a0d4d,
    'DisplayName', p_DisplayName_d32a0d4d,
    'Description', p_Description_d32a0d4d,
    'Category', p_Category_d32a0d4d,
    'Type', p_Type_d32a0d4d,
    'Length', p_Length_d32a0d4d,
    'Precision', p_Precision_d32a0d4d,
    'Scale', p_Scale_d32a0d4d,
    'AllowsNull', p_AllowsNull_d32a0d4d,
    'DefaultValue', p_DefaultValue_d32a0d4d,
    'IsPrimaryKey', p_IsPrimaryKey_d32a0d4d,
    'IsUniqueKey', p_IsUniqueKey_d32a0d4d,
    'IsReadOnly', p_IsReadOnly_d32a0d4d,
    'IsRequired', p_IsRequired_d32a0d4d,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_d32a0d4d,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_d32a0d4d,
    'Sequence', p_Sequence_d32a0d4d,
    'Configuration', p_Configuration_d32a0d4d,
    'Status', p_Status_d32a0d4d,
    'IsCustom', p_IsCustom_d32a0d4d,
    'MetadataSource', p_MetadataSource_d32a0d4d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_d32a0d4d, p_IntegrationObjectID := p_IntegrationObjectID_d32a0d4d, p_Name := p_Name_d32a0d4d, p_DisplayName := p_DisplayName_d32a0d4d, p_Description := p_Description_d32a0d4d, p_Category := p_Category_d32a0d4d, p_Category_Clear := TRUE, p_Type := p_Type_d32a0d4d, p_Length := p_Length_d32a0d4d, p_Precision := p_Precision_d32a0d4d, p_Precision_Clear := TRUE, p_Scale := p_Scale_d32a0d4d, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_d32a0d4d, p_DefaultValue := p_DefaultValue_d32a0d4d, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_d32a0d4d, p_IsUniqueKey := p_IsUniqueKey_d32a0d4d, p_IsReadOnly := p_IsReadOnly_d32a0d4d, p_IsRequired := p_IsRequired_d32a0d4d, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_d32a0d4d, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_d32a0d4d, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_d32a0d4d, p_Configuration := p_Configuration_d32a0d4d, p_Configuration_Clear := TRUE, p_Status := p_Status_d32a0d4d, p_IsCustom := p_IsCustom_d32a0d4d, p_MetadataSource := p_MetadataSource_d32a0d4d);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a49d5cb0 UUID;
  p_IntegrationObjectID_a49d5cb0 UUID;
  p_Name_a49d5cb0 VARCHAR(255);
  p_DisplayName_a49d5cb0 VARCHAR(255);
  p_Description_a49d5cb0 TEXT;
  p_Category_a49d5cb0 VARCHAR(100);
  p_Type_a49d5cb0 VARCHAR(100);
  p_Length_a49d5cb0 INTEGER;
  p_Precision_a49d5cb0 INTEGER;
  p_Scale_a49d5cb0 INTEGER;
  p_AllowsNull_a49d5cb0 BOOLEAN;
  p_DefaultValue_a49d5cb0 VARCHAR(255);
  p_IsPrimaryKey_a49d5cb0 BOOLEAN;
  p_IsUniqueKey_a49d5cb0 BOOLEAN;
  p_IsReadOnly_a49d5cb0 BOOLEAN;
  p_IsRequired_a49d5cb0 BOOLEAN;
  p_RelatedIntegrationObjectID_a49d5cb0 UUID;
  p_RelatedIntegrationObjectFieldName_a49d5cb0 VARCHAR(255);
  p_Sequence_a49d5cb0 INTEGER;
  p_Configuration_a49d5cb0 TEXT;
  p_Status_a49d5cb0 VARCHAR(25);
  p_IsCustom_a49d5cb0 BOOLEAN;
  p_MetadataSource_a49d5cb0 VARCHAR(20);
BEGIN
  p_ID_a49d5cb0 := 'A687A8BE-2296-45CC-94D9-64E299D82884';
  p_IntegrationObjectID_a49d5cb0 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_a49d5cb0 := 'isDefault';
  p_DisplayName_a49d5cb0 := 'Is Default';
  p_Description_a49d5cb0 := 'Whether this is the default planning stratum.';
  p_Type_a49d5cb0 := 'boolean';
  p_AllowsNull_a49d5cb0 := TRUE;
  p_IsPrimaryKey_a49d5cb0 := FALSE;
  p_IsUniqueKey_a49d5cb0 := FALSE;
  p_IsReadOnly_a49d5cb0 := TRUE;
  p_IsRequired_a49d5cb0 := FALSE;
  p_Sequence_a49d5cb0 := 7;
  p_Status_a49d5cb0 := 'Active';
  p_IsCustom_a49d5cb0 := FALSE;
  p_MetadataSource_a49d5cb0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a49d5cb0,
    'IntegrationObjectID', p_IntegrationObjectID_a49d5cb0,
    'Name', p_Name_a49d5cb0,
    'DisplayName', p_DisplayName_a49d5cb0,
    'Description', p_Description_a49d5cb0,
    'Category', p_Category_a49d5cb0,
    'Type', p_Type_a49d5cb0,
    'Length', p_Length_a49d5cb0,
    'Precision', p_Precision_a49d5cb0,
    'Scale', p_Scale_a49d5cb0,
    'AllowsNull', p_AllowsNull_a49d5cb0,
    'DefaultValue', p_DefaultValue_a49d5cb0,
    'IsPrimaryKey', p_IsPrimaryKey_a49d5cb0,
    'IsUniqueKey', p_IsUniqueKey_a49d5cb0,
    'IsReadOnly', p_IsReadOnly_a49d5cb0,
    'IsRequired', p_IsRequired_a49d5cb0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a49d5cb0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a49d5cb0,
    'Sequence', p_Sequence_a49d5cb0,
    'Configuration', p_Configuration_a49d5cb0,
    'Status', p_Status_a49d5cb0,
    'IsCustom', p_IsCustom_a49d5cb0,
    'MetadataSource', p_MetadataSource_a49d5cb0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a49d5cb0, p_IntegrationObjectID := p_IntegrationObjectID_a49d5cb0, p_Name := p_Name_a49d5cb0, p_DisplayName := p_DisplayName_a49d5cb0, p_Description := p_Description_a49d5cb0, p_Category := p_Category_a49d5cb0, p_Category_Clear := TRUE, p_Type := p_Type_a49d5cb0, p_Length := p_Length_a49d5cb0, p_Length_Clear := TRUE, p_Precision := p_Precision_a49d5cb0, p_Precision_Clear := TRUE, p_Scale := p_Scale_a49d5cb0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a49d5cb0, p_DefaultValue := p_DefaultValue_a49d5cb0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a49d5cb0, p_IsUniqueKey := p_IsUniqueKey_a49d5cb0, p_IsReadOnly := p_IsReadOnly_a49d5cb0, p_IsRequired := p_IsRequired_a49d5cb0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a49d5cb0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a49d5cb0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a49d5cb0, p_Configuration := p_Configuration_a49d5cb0, p_Configuration_Clear := TRUE, p_Status := p_Status_a49d5cb0, p_IsCustom := p_IsCustom_a49d5cb0, p_MetadataSource := p_MetadataSource_a49d5cb0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f213efaa UUID;
  p_IntegrationObjectID_f213efaa UUID;
  p_Name_f213efaa VARCHAR(255);
  p_DisplayName_f213efaa VARCHAR(255);
  p_Description_f213efaa TEXT;
  p_Category_f213efaa VARCHAR(100);
  p_Type_f213efaa VARCHAR(100);
  p_Length_f213efaa INTEGER;
  p_Precision_f213efaa INTEGER;
  p_Scale_f213efaa INTEGER;
  p_AllowsNull_f213efaa BOOLEAN;
  p_DefaultValue_f213efaa VARCHAR(255);
  p_IsPrimaryKey_f213efaa BOOLEAN;
  p_IsUniqueKey_f213efaa BOOLEAN;
  p_IsReadOnly_f213efaa BOOLEAN;
  p_IsRequired_f213efaa BOOLEAN;
  p_RelatedIntegrationObjectID_f213efaa UUID;
  p_RelatedIntegrationObjectFieldName_f213efaa VARCHAR(255);
  p_Sequence_f213efaa INTEGER;
  p_Configuration_f213efaa TEXT;
  p_Status_f213efaa VARCHAR(25);
  p_IsCustom_f213efaa BOOLEAN;
  p_MetadataSource_f213efaa VARCHAR(20);
BEGIN
  p_ID_f213efaa := '49848A44-DAF1-4F80-8ED4-4CB0B06EBAE0';
  p_IntegrationObjectID_f213efaa := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_Name_f213efaa := 'inUse';
  p_DisplayName_f213efaa := 'In Use';
  p_Description_f213efaa := 'Whether this stratum is actively used.';
  p_Type_f213efaa := 'boolean';
  p_AllowsNull_f213efaa := TRUE;
  p_IsPrimaryKey_f213efaa := FALSE;
  p_IsUniqueKey_f213efaa := FALSE;
  p_IsReadOnly_f213efaa := TRUE;
  p_IsRequired_f213efaa := FALSE;
  p_Sequence_f213efaa := 8;
  p_Status_f213efaa := 'Active';
  p_IsCustom_f213efaa := FALSE;
  p_MetadataSource_f213efaa := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f213efaa,
    'IntegrationObjectID', p_IntegrationObjectID_f213efaa,
    'Name', p_Name_f213efaa,
    'DisplayName', p_DisplayName_f213efaa,
    'Description', p_Description_f213efaa,
    'Category', p_Category_f213efaa,
    'Type', p_Type_f213efaa,
    'Length', p_Length_f213efaa,
    'Precision', p_Precision_f213efaa,
    'Scale', p_Scale_f213efaa,
    'AllowsNull', p_AllowsNull_f213efaa,
    'DefaultValue', p_DefaultValue_f213efaa,
    'IsPrimaryKey', p_IsPrimaryKey_f213efaa,
    'IsUniqueKey', p_IsUniqueKey_f213efaa,
    'IsReadOnly', p_IsReadOnly_f213efaa,
    'IsRequired', p_IsRequired_f213efaa,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f213efaa,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f213efaa,
    'Sequence', p_Sequence_f213efaa,
    'Configuration', p_Configuration_f213efaa,
    'Status', p_Status_f213efaa,
    'IsCustom', p_IsCustom_f213efaa,
    'MetadataSource', p_MetadataSource_f213efaa
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f213efaa, p_IntegrationObjectID := p_IntegrationObjectID_f213efaa, p_Name := p_Name_f213efaa, p_DisplayName := p_DisplayName_f213efaa, p_Description := p_Description_f213efaa, p_Category := p_Category_f213efaa, p_Category_Clear := TRUE, p_Type := p_Type_f213efaa, p_Length := p_Length_f213efaa, p_Length_Clear := TRUE, p_Precision := p_Precision_f213efaa, p_Precision_Clear := TRUE, p_Scale := p_Scale_f213efaa, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f213efaa, p_DefaultValue := p_DefaultValue_f213efaa, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f213efaa, p_IsUniqueKey := p_IsUniqueKey_f213efaa, p_IsReadOnly := p_IsReadOnly_f213efaa, p_IsRequired := p_IsRequired_f213efaa, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f213efaa, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f213efaa, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f213efaa, p_Configuration := p_Configuration_f213efaa, p_Configuration_Clear := TRUE, p_Status := p_Status_f213efaa, p_IsCustom := p_IsCustom_f213efaa, p_MetadataSource := p_MetadataSource_f213efaa);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_5cb0ffb3 UUID;
  p_IntegrationObjectID_5cb0ffb3 UUID;
  p_Name_5cb0ffb3 VARCHAR(255);
  p_DisplayName_5cb0ffb3 VARCHAR(255);
  p_Description_5cb0ffb3 TEXT;
  p_Category_5cb0ffb3 VARCHAR(100);
  p_Type_5cb0ffb3 VARCHAR(100);
  p_Length_5cb0ffb3 INTEGER;
  p_Precision_5cb0ffb3 INTEGER;
  p_Scale_5cb0ffb3 INTEGER;
  p_AllowsNull_5cb0ffb3 BOOLEAN;
  p_DefaultValue_5cb0ffb3 VARCHAR(255);
  p_IsPrimaryKey_5cb0ffb3 BOOLEAN;
  p_IsUniqueKey_5cb0ffb3 BOOLEAN;
  p_IsReadOnly_5cb0ffb3 BOOLEAN;
  p_IsRequired_5cb0ffb3 BOOLEAN;
  p_RelatedIntegrationObjectID_5cb0ffb3 UUID;
  p_RelatedIntegrationObjectFieldName_5cb0ffb3 VARCHAR(255);
  p_Sequence_5cb0ffb3 INTEGER;
  p_Configuration_5cb0ffb3 TEXT;
  p_Status_5cb0ffb3 VARCHAR(25);
  p_IsCustom_5cb0ffb3 BOOLEAN;
  p_MetadataSource_5cb0ffb3 VARCHAR(20);
BEGIN
  p_ID_5cb0ffb3 := '7D07546F-0E7B-4543-A760-1A3603D3A833';
  p_IntegrationObjectID_5cb0ffb3 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_5cb0ffb3 := 'id';
  p_DisplayName_5cb0ffb3 := 'ID';
  p_Description_5cb0ffb3 := 'Internal Adaptive time period ID.';
  p_Type_5cb0ffb3 := 'TEXT';
  p_Length_5cb0ffb3 := 64;
  p_AllowsNull_5cb0ffb3 := FALSE;
  p_IsPrimaryKey_5cb0ffb3 := TRUE;
  p_IsUniqueKey_5cb0ffb3 := TRUE;
  p_IsReadOnly_5cb0ffb3 := TRUE;
  p_IsRequired_5cb0ffb3 := TRUE;
  p_Sequence_5cb0ffb3 := 1;
  p_Status_5cb0ffb3 := 'Active';
  p_IsCustom_5cb0ffb3 := FALSE;
  p_MetadataSource_5cb0ffb3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_5cb0ffb3,
    'IntegrationObjectID', p_IntegrationObjectID_5cb0ffb3,
    'Name', p_Name_5cb0ffb3,
    'DisplayName', p_DisplayName_5cb0ffb3,
    'Description', p_Description_5cb0ffb3,
    'Category', p_Category_5cb0ffb3,
    'Type', p_Type_5cb0ffb3,
    'Length', p_Length_5cb0ffb3,
    'Precision', p_Precision_5cb0ffb3,
    'Scale', p_Scale_5cb0ffb3,
    'AllowsNull', p_AllowsNull_5cb0ffb3,
    'DefaultValue', p_DefaultValue_5cb0ffb3,
    'IsPrimaryKey', p_IsPrimaryKey_5cb0ffb3,
    'IsUniqueKey', p_IsUniqueKey_5cb0ffb3,
    'IsReadOnly', p_IsReadOnly_5cb0ffb3,
    'IsRequired', p_IsRequired_5cb0ffb3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_5cb0ffb3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_5cb0ffb3,
    'Sequence', p_Sequence_5cb0ffb3,
    'Configuration', p_Configuration_5cb0ffb3,
    'Status', p_Status_5cb0ffb3,
    'IsCustom', p_IsCustom_5cb0ffb3,
    'MetadataSource', p_MetadataSource_5cb0ffb3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_5cb0ffb3, p_IntegrationObjectID := p_IntegrationObjectID_5cb0ffb3, p_Name := p_Name_5cb0ffb3, p_DisplayName := p_DisplayName_5cb0ffb3, p_Description := p_Description_5cb0ffb3, p_Category := p_Category_5cb0ffb3, p_Category_Clear := TRUE, p_Type := p_Type_5cb0ffb3, p_Length := p_Length_5cb0ffb3, p_Precision := p_Precision_5cb0ffb3, p_Precision_Clear := TRUE, p_Scale := p_Scale_5cb0ffb3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_5cb0ffb3, p_DefaultValue := p_DefaultValue_5cb0ffb3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_5cb0ffb3, p_IsUniqueKey := p_IsUniqueKey_5cb0ffb3, p_IsReadOnly := p_IsReadOnly_5cb0ffb3, p_IsRequired := p_IsRequired_5cb0ffb3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_5cb0ffb3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_5cb0ffb3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_5cb0ffb3, p_Configuration := p_Configuration_5cb0ffb3, p_Configuration_Clear := TRUE, p_Status := p_Status_5cb0ffb3, p_IsCustom := p_IsCustom_5cb0ffb3, p_MetadataSource := p_MetadataSource_5cb0ffb3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_90933f4f UUID;
  p_IntegrationObjectID_90933f4f UUID;
  p_Name_90933f4f VARCHAR(255);
  p_DisplayName_90933f4f VARCHAR(255);
  p_Description_90933f4f TEXT;
  p_Category_90933f4f VARCHAR(100);
  p_Type_90933f4f VARCHAR(100);
  p_Length_90933f4f INTEGER;
  p_Precision_90933f4f INTEGER;
  p_Scale_90933f4f INTEGER;
  p_AllowsNull_90933f4f BOOLEAN;
  p_DefaultValue_90933f4f VARCHAR(255);
  p_IsPrimaryKey_90933f4f BOOLEAN;
  p_IsUniqueKey_90933f4f BOOLEAN;
  p_IsReadOnly_90933f4f BOOLEAN;
  p_IsRequired_90933f4f BOOLEAN;
  p_RelatedIntegrationObjectID_90933f4f UUID;
  p_RelatedIntegrationObjectFieldName_90933f4f VARCHAR(255);
  p_Sequence_90933f4f INTEGER;
  p_Configuration_90933f4f TEXT;
  p_Status_90933f4f VARCHAR(25);
  p_IsCustom_90933f4f BOOLEAN;
  p_MetadataSource_90933f4f VARCHAR(20);
BEGIN
  p_ID_90933f4f := 'E752942C-86CE-4657-A51B-85DF574D010F';
  p_IntegrationObjectID_90933f4f := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_90933f4f := 'calendarId';
  p_DisplayName_90933f4f := 'Calendar ID';
  p_Description_90933f4f := 'Owning fiscal calendar ID.';
  p_Type_90933f4f := 'TEXT';
  p_Length_90933f4f := 64;
  p_AllowsNull_90933f4f := TRUE;
  p_IsPrimaryKey_90933f4f := FALSE;
  p_IsUniqueKey_90933f4f := FALSE;
  p_IsReadOnly_90933f4f := TRUE;
  p_IsRequired_90933f4f := FALSE;
  p_RelatedIntegrationObjectID_90933f4f := 'BC570068-8708-497B-A4A6-380B7F26BE1F';
  p_RelatedIntegrationObjectFieldName_90933f4f := 'id';
  p_Sequence_90933f4f := 2;
  p_Status_90933f4f := 'Active';
  p_IsCustom_90933f4f := FALSE;
  p_MetadataSource_90933f4f := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_90933f4f,
    'IntegrationObjectID', p_IntegrationObjectID_90933f4f,
    'Name', p_Name_90933f4f,
    'DisplayName', p_DisplayName_90933f4f,
    'Description', p_Description_90933f4f,
    'Category', p_Category_90933f4f,
    'Type', p_Type_90933f4f,
    'Length', p_Length_90933f4f,
    'Precision', p_Precision_90933f4f,
    'Scale', p_Scale_90933f4f,
    'AllowsNull', p_AllowsNull_90933f4f,
    'DefaultValue', p_DefaultValue_90933f4f,
    'IsPrimaryKey', p_IsPrimaryKey_90933f4f,
    'IsUniqueKey', p_IsUniqueKey_90933f4f,
    'IsReadOnly', p_IsReadOnly_90933f4f,
    'IsRequired', p_IsRequired_90933f4f,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_90933f4f,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_90933f4f,
    'Sequence', p_Sequence_90933f4f,
    'Configuration', p_Configuration_90933f4f,
    'Status', p_Status_90933f4f,
    'IsCustom', p_IsCustom_90933f4f,
    'MetadataSource', p_MetadataSource_90933f4f
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_90933f4f, p_IntegrationObjectID := p_IntegrationObjectID_90933f4f, p_Name := p_Name_90933f4f, p_DisplayName := p_DisplayName_90933f4f, p_Description := p_Description_90933f4f, p_Category := p_Category_90933f4f, p_Category_Clear := TRUE, p_Type := p_Type_90933f4f, p_Length := p_Length_90933f4f, p_Precision := p_Precision_90933f4f, p_Precision_Clear := TRUE, p_Scale := p_Scale_90933f4f, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_90933f4f, p_DefaultValue := p_DefaultValue_90933f4f, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_90933f4f, p_IsUniqueKey := p_IsUniqueKey_90933f4f, p_IsReadOnly := p_IsReadOnly_90933f4f, p_IsRequired := p_IsRequired_90933f4f, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_90933f4f, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_90933f4f, p_Sequence := p_Sequence_90933f4f, p_Configuration := p_Configuration_90933f4f, p_Configuration_Clear := TRUE, p_Status := p_Status_90933f4f, p_IsCustom := p_IsCustom_90933f4f, p_MetadataSource := p_MetadataSource_90933f4f);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_6f274d77 UUID;
  p_IntegrationObjectID_6f274d77 UUID;
  p_Name_6f274d77 VARCHAR(255);
  p_DisplayName_6f274d77 VARCHAR(255);
  p_Description_6f274d77 TEXT;
  p_Category_6f274d77 VARCHAR(100);
  p_Type_6f274d77 VARCHAR(100);
  p_Length_6f274d77 INTEGER;
  p_Precision_6f274d77 INTEGER;
  p_Scale_6f274d77 INTEGER;
  p_AllowsNull_6f274d77 BOOLEAN;
  p_DefaultValue_6f274d77 VARCHAR(255);
  p_IsPrimaryKey_6f274d77 BOOLEAN;
  p_IsUniqueKey_6f274d77 BOOLEAN;
  p_IsReadOnly_6f274d77 BOOLEAN;
  p_IsRequired_6f274d77 BOOLEAN;
  p_RelatedIntegrationObjectID_6f274d77 UUID;
  p_RelatedIntegrationObjectFieldName_6f274d77 VARCHAR(255);
  p_Sequence_6f274d77 INTEGER;
  p_Configuration_6f274d77 TEXT;
  p_Status_6f274d77 VARCHAR(25);
  p_IsCustom_6f274d77 BOOLEAN;
  p_MetadataSource_6f274d77 VARCHAR(20);
BEGIN
  p_ID_6f274d77 := 'D9368B16-EAA3-433A-842F-CB4E13F92FD0';
  p_IntegrationObjectID_6f274d77 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_6f274d77 := 'stratumId';
  p_DisplayName_6f274d77 := 'Stratum ID';
  p_Description_6f274d77 := 'Time stratum ID (Year, Quarter, Month).';
  p_Type_6f274d77 := 'TEXT';
  p_Length_6f274d77 := 64;
  p_AllowsNull_6f274d77 := TRUE;
  p_IsPrimaryKey_6f274d77 := FALSE;
  p_IsUniqueKey_6f274d77 := FALSE;
  p_IsReadOnly_6f274d77 := TRUE;
  p_IsRequired_6f274d77 := FALSE;
  p_RelatedIntegrationObjectID_6f274d77 := '12E4C549-C9B6-468F-9357-630C04B18A59';
  p_RelatedIntegrationObjectFieldName_6f274d77 := 'id';
  p_Sequence_6f274d77 := 3;
  p_Status_6f274d77 := 'Active';
  p_IsCustom_6f274d77 := FALSE;
  p_MetadataSource_6f274d77 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_6f274d77,
    'IntegrationObjectID', p_IntegrationObjectID_6f274d77,
    'Name', p_Name_6f274d77,
    'DisplayName', p_DisplayName_6f274d77,
    'Description', p_Description_6f274d77,
    'Category', p_Category_6f274d77,
    'Type', p_Type_6f274d77,
    'Length', p_Length_6f274d77,
    'Precision', p_Precision_6f274d77,
    'Scale', p_Scale_6f274d77,
    'AllowsNull', p_AllowsNull_6f274d77,
    'DefaultValue', p_DefaultValue_6f274d77,
    'IsPrimaryKey', p_IsPrimaryKey_6f274d77,
    'IsUniqueKey', p_IsUniqueKey_6f274d77,
    'IsReadOnly', p_IsReadOnly_6f274d77,
    'IsRequired', p_IsRequired_6f274d77,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_6f274d77,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_6f274d77,
    'Sequence', p_Sequence_6f274d77,
    'Configuration', p_Configuration_6f274d77,
    'Status', p_Status_6f274d77,
    'IsCustom', p_IsCustom_6f274d77,
    'MetadataSource', p_MetadataSource_6f274d77
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_6f274d77, p_IntegrationObjectID := p_IntegrationObjectID_6f274d77, p_Name := p_Name_6f274d77, p_DisplayName := p_DisplayName_6f274d77, p_Description := p_Description_6f274d77, p_Category := p_Category_6f274d77, p_Category_Clear := TRUE, p_Type := p_Type_6f274d77, p_Length := p_Length_6f274d77, p_Precision := p_Precision_6f274d77, p_Precision_Clear := TRUE, p_Scale := p_Scale_6f274d77, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_6f274d77, p_DefaultValue := p_DefaultValue_6f274d77, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_6f274d77, p_IsUniqueKey := p_IsUniqueKey_6f274d77, p_IsReadOnly := p_IsReadOnly_6f274d77, p_IsRequired := p_IsRequired_6f274d77, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_6f274d77, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_6f274d77, p_Sequence := p_Sequence_6f274d77, p_Configuration := p_Configuration_6f274d77, p_Configuration_Clear := TRUE, p_Status := p_Status_6f274d77, p_IsCustom := p_IsCustom_6f274d77, p_MetadataSource := p_MetadataSource_6f274d77);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_83bc441d UUID;
  p_IntegrationObjectID_83bc441d UUID;
  p_Name_83bc441d VARCHAR(255);
  p_DisplayName_83bc441d VARCHAR(255);
  p_Description_83bc441d TEXT;
  p_Category_83bc441d VARCHAR(100);
  p_Type_83bc441d VARCHAR(100);
  p_Length_83bc441d INTEGER;
  p_Precision_83bc441d INTEGER;
  p_Scale_83bc441d INTEGER;
  p_AllowsNull_83bc441d BOOLEAN;
  p_DefaultValue_83bc441d VARCHAR(255);
  p_IsPrimaryKey_83bc441d BOOLEAN;
  p_IsUniqueKey_83bc441d BOOLEAN;
  p_IsReadOnly_83bc441d BOOLEAN;
  p_IsRequired_83bc441d BOOLEAN;
  p_RelatedIntegrationObjectID_83bc441d UUID;
  p_RelatedIntegrationObjectFieldName_83bc441d VARCHAR(255);
  p_Sequence_83bc441d INTEGER;
  p_Configuration_83bc441d TEXT;
  p_Status_83bc441d VARCHAR(25);
  p_IsCustom_83bc441d BOOLEAN;
  p_MetadataSource_83bc441d VARCHAR(20);
BEGIN
  p_ID_83bc441d := '38C34E90-8B79-462F-A3EC-B7C451E76970';
  p_IntegrationObjectID_83bc441d := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_83bc441d := 'parentId';
  p_DisplayName_83bc441d := 'Parent ID';
  p_Description_83bc441d := 'Parent period ID (for example, quarter or year).';
  p_Type_83bc441d := 'TEXT';
  p_Length_83bc441d := 64;
  p_AllowsNull_83bc441d := TRUE;
  p_IsPrimaryKey_83bc441d := FALSE;
  p_IsUniqueKey_83bc441d := FALSE;
  p_IsReadOnly_83bc441d := TRUE;
  p_IsRequired_83bc441d := FALSE;
  p_Sequence_83bc441d := 4;
  p_Status_83bc441d := 'Active';
  p_IsCustom_83bc441d := FALSE;
  p_MetadataSource_83bc441d := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_83bc441d,
    'IntegrationObjectID', p_IntegrationObjectID_83bc441d,
    'Name', p_Name_83bc441d,
    'DisplayName', p_DisplayName_83bc441d,
    'Description', p_Description_83bc441d,
    'Category', p_Category_83bc441d,
    'Type', p_Type_83bc441d,
    'Length', p_Length_83bc441d,
    'Precision', p_Precision_83bc441d,
    'Scale', p_Scale_83bc441d,
    'AllowsNull', p_AllowsNull_83bc441d,
    'DefaultValue', p_DefaultValue_83bc441d,
    'IsPrimaryKey', p_IsPrimaryKey_83bc441d,
    'IsUniqueKey', p_IsUniqueKey_83bc441d,
    'IsReadOnly', p_IsReadOnly_83bc441d,
    'IsRequired', p_IsRequired_83bc441d,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_83bc441d,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_83bc441d,
    'Sequence', p_Sequence_83bc441d,
    'Configuration', p_Configuration_83bc441d,
    'Status', p_Status_83bc441d,
    'IsCustom', p_IsCustom_83bc441d,
    'MetadataSource', p_MetadataSource_83bc441d
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_83bc441d, p_IntegrationObjectID := p_IntegrationObjectID_83bc441d, p_Name := p_Name_83bc441d, p_DisplayName := p_DisplayName_83bc441d, p_Description := p_Description_83bc441d, p_Category := p_Category_83bc441d, p_Category_Clear := TRUE, p_Type := p_Type_83bc441d, p_Length := p_Length_83bc441d, p_Precision := p_Precision_83bc441d, p_Precision_Clear := TRUE, p_Scale := p_Scale_83bc441d, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_83bc441d, p_DefaultValue := p_DefaultValue_83bc441d, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_83bc441d, p_IsUniqueKey := p_IsUniqueKey_83bc441d, p_IsReadOnly := p_IsReadOnly_83bc441d, p_IsRequired := p_IsRequired_83bc441d, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_83bc441d, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_83bc441d, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_83bc441d, p_Configuration := p_Configuration_83bc441d, p_Configuration_Clear := TRUE, p_Status := p_Status_83bc441d, p_IsCustom := p_IsCustom_83bc441d, p_MetadataSource := p_MetadataSource_83bc441d);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_b29c5f09 UUID;
  p_IntegrationObjectID_b29c5f09 UUID;
  p_Name_b29c5f09 VARCHAR(255);
  p_DisplayName_b29c5f09 VARCHAR(255);
  p_Description_b29c5f09 TEXT;
  p_Category_b29c5f09 VARCHAR(100);
  p_Type_b29c5f09 VARCHAR(100);
  p_Length_b29c5f09 INTEGER;
  p_Precision_b29c5f09 INTEGER;
  p_Scale_b29c5f09 INTEGER;
  p_AllowsNull_b29c5f09 BOOLEAN;
  p_DefaultValue_b29c5f09 VARCHAR(255);
  p_IsPrimaryKey_b29c5f09 BOOLEAN;
  p_IsUniqueKey_b29c5f09 BOOLEAN;
  p_IsReadOnly_b29c5f09 BOOLEAN;
  p_IsRequired_b29c5f09 BOOLEAN;
  p_RelatedIntegrationObjectID_b29c5f09 UUID;
  p_RelatedIntegrationObjectFieldName_b29c5f09 VARCHAR(255);
  p_Sequence_b29c5f09 INTEGER;
  p_Configuration_b29c5f09 TEXT;
  p_Status_b29c5f09 VARCHAR(25);
  p_IsCustom_b29c5f09 BOOLEAN;
  p_MetadataSource_b29c5f09 VARCHAR(20);
BEGIN
  p_ID_b29c5f09 := '89175E34-1921-4CB0-9214-9CF7CCF3AF12';
  p_IntegrationObjectID_b29c5f09 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_b29c5f09 := 'code';
  p_DisplayName_b29c5f09 := 'Code';
  p_Description_b29c5f09 := 'Period code (for example, 04/2021).';
  p_Type_b29c5f09 := 'TEXT';
  p_Length_b29c5f09 := 64;
  p_AllowsNull_b29c5f09 := TRUE;
  p_IsPrimaryKey_b29c5f09 := FALSE;
  p_IsUniqueKey_b29c5f09 := FALSE;
  p_IsReadOnly_b29c5f09 := TRUE;
  p_IsRequired_b29c5f09 := FALSE;
  p_Sequence_b29c5f09 := 5;
  p_Status_b29c5f09 := 'Active';
  p_IsCustom_b29c5f09 := FALSE;
  p_MetadataSource_b29c5f09 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_b29c5f09,
    'IntegrationObjectID', p_IntegrationObjectID_b29c5f09,
    'Name', p_Name_b29c5f09,
    'DisplayName', p_DisplayName_b29c5f09,
    'Description', p_Description_b29c5f09,
    'Category', p_Category_b29c5f09,
    'Type', p_Type_b29c5f09,
    'Length', p_Length_b29c5f09,
    'Precision', p_Precision_b29c5f09,
    'Scale', p_Scale_b29c5f09,
    'AllowsNull', p_AllowsNull_b29c5f09,
    'DefaultValue', p_DefaultValue_b29c5f09,
    'IsPrimaryKey', p_IsPrimaryKey_b29c5f09,
    'IsUniqueKey', p_IsUniqueKey_b29c5f09,
    'IsReadOnly', p_IsReadOnly_b29c5f09,
    'IsRequired', p_IsRequired_b29c5f09,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_b29c5f09,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_b29c5f09,
    'Sequence', p_Sequence_b29c5f09,
    'Configuration', p_Configuration_b29c5f09,
    'Status', p_Status_b29c5f09,
    'IsCustom', p_IsCustom_b29c5f09,
    'MetadataSource', p_MetadataSource_b29c5f09
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_b29c5f09, p_IntegrationObjectID := p_IntegrationObjectID_b29c5f09, p_Name := p_Name_b29c5f09, p_DisplayName := p_DisplayName_b29c5f09, p_Description := p_Description_b29c5f09, p_Category := p_Category_b29c5f09, p_Category_Clear := TRUE, p_Type := p_Type_b29c5f09, p_Length := p_Length_b29c5f09, p_Precision := p_Precision_b29c5f09, p_Precision_Clear := TRUE, p_Scale := p_Scale_b29c5f09, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_b29c5f09, p_DefaultValue := p_DefaultValue_b29c5f09, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_b29c5f09, p_IsUniqueKey := p_IsUniqueKey_b29c5f09, p_IsReadOnly := p_IsReadOnly_b29c5f09, p_IsRequired := p_IsRequired_b29c5f09, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_b29c5f09, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_b29c5f09, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_b29c5f09, p_Configuration := p_Configuration_b29c5f09, p_Configuration_Clear := TRUE, p_Status := p_Status_b29c5f09, p_IsCustom := p_IsCustom_b29c5f09, p_MetadataSource := p_MetadataSource_b29c5f09);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f74c5c69 UUID;
  p_IntegrationObjectID_f74c5c69 UUID;
  p_Name_f74c5c69 VARCHAR(255);
  p_DisplayName_f74c5c69 VARCHAR(255);
  p_Description_f74c5c69 TEXT;
  p_Category_f74c5c69 VARCHAR(100);
  p_Type_f74c5c69 VARCHAR(100);
  p_Length_f74c5c69 INTEGER;
  p_Precision_f74c5c69 INTEGER;
  p_Scale_f74c5c69 INTEGER;
  p_AllowsNull_f74c5c69 BOOLEAN;
  p_DefaultValue_f74c5c69 VARCHAR(255);
  p_IsPrimaryKey_f74c5c69 BOOLEAN;
  p_IsUniqueKey_f74c5c69 BOOLEAN;
  p_IsReadOnly_f74c5c69 BOOLEAN;
  p_IsRequired_f74c5c69 BOOLEAN;
  p_RelatedIntegrationObjectID_f74c5c69 UUID;
  p_RelatedIntegrationObjectFieldName_f74c5c69 VARCHAR(255);
  p_Sequence_f74c5c69 INTEGER;
  p_Configuration_f74c5c69 TEXT;
  p_Status_f74c5c69 VARCHAR(25);
  p_IsCustom_f74c5c69 BOOLEAN;
  p_MetadataSource_f74c5c69 VARCHAR(20);
BEGIN
  p_ID_f74c5c69 := 'F624B2A4-3B35-4FD0-A18C-22C5A8F6D06A';
  p_IntegrationObjectID_f74c5c69 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_f74c5c69 := 'label';
  p_DisplayName_f74c5c69 := 'Label';
  p_Description_f74c5c69 := 'Display label for the period.';
  p_Type_f74c5c69 := 'TEXT';
  p_Length_f74c5c69 := 128;
  p_AllowsNull_f74c5c69 := TRUE;
  p_IsPrimaryKey_f74c5c69 := FALSE;
  p_IsUniqueKey_f74c5c69 := FALSE;
  p_IsReadOnly_f74c5c69 := TRUE;
  p_IsRequired_f74c5c69 := FALSE;
  p_Sequence_f74c5c69 := 6;
  p_Status_f74c5c69 := 'Active';
  p_IsCustom_f74c5c69 := FALSE;
  p_MetadataSource_f74c5c69 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f74c5c69,
    'IntegrationObjectID', p_IntegrationObjectID_f74c5c69,
    'Name', p_Name_f74c5c69,
    'DisplayName', p_DisplayName_f74c5c69,
    'Description', p_Description_f74c5c69,
    'Category', p_Category_f74c5c69,
    'Type', p_Type_f74c5c69,
    'Length', p_Length_f74c5c69,
    'Precision', p_Precision_f74c5c69,
    'Scale', p_Scale_f74c5c69,
    'AllowsNull', p_AllowsNull_f74c5c69,
    'DefaultValue', p_DefaultValue_f74c5c69,
    'IsPrimaryKey', p_IsPrimaryKey_f74c5c69,
    'IsUniqueKey', p_IsUniqueKey_f74c5c69,
    'IsReadOnly', p_IsReadOnly_f74c5c69,
    'IsRequired', p_IsRequired_f74c5c69,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f74c5c69,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f74c5c69,
    'Sequence', p_Sequence_f74c5c69,
    'Configuration', p_Configuration_f74c5c69,
    'Status', p_Status_f74c5c69,
    'IsCustom', p_IsCustom_f74c5c69,
    'MetadataSource', p_MetadataSource_f74c5c69
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f74c5c69, p_IntegrationObjectID := p_IntegrationObjectID_f74c5c69, p_Name := p_Name_f74c5c69, p_DisplayName := p_DisplayName_f74c5c69, p_Description := p_Description_f74c5c69, p_Category := p_Category_f74c5c69, p_Category_Clear := TRUE, p_Type := p_Type_f74c5c69, p_Length := p_Length_f74c5c69, p_Precision := p_Precision_f74c5c69, p_Precision_Clear := TRUE, p_Scale := p_Scale_f74c5c69, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f74c5c69, p_DefaultValue := p_DefaultValue_f74c5c69, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f74c5c69, p_IsUniqueKey := p_IsUniqueKey_f74c5c69, p_IsReadOnly := p_IsReadOnly_f74c5c69, p_IsRequired := p_IsRequired_f74c5c69, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f74c5c69, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f74c5c69, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f74c5c69, p_Configuration := p_Configuration_f74c5c69, p_Configuration_Clear := TRUE, p_Status := p_Status_f74c5c69, p_IsCustom := p_IsCustom_f74c5c69, p_MetadataSource := p_MetadataSource_f74c5c69);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_037e5ea3 UUID;
  p_IntegrationObjectID_037e5ea3 UUID;
  p_Name_037e5ea3 VARCHAR(255);
  p_DisplayName_037e5ea3 VARCHAR(255);
  p_Description_037e5ea3 TEXT;
  p_Category_037e5ea3 VARCHAR(100);
  p_Type_037e5ea3 VARCHAR(100);
  p_Length_037e5ea3 INTEGER;
  p_Precision_037e5ea3 INTEGER;
  p_Scale_037e5ea3 INTEGER;
  p_AllowsNull_037e5ea3 BOOLEAN;
  p_DefaultValue_037e5ea3 VARCHAR(255);
  p_IsPrimaryKey_037e5ea3 BOOLEAN;
  p_IsUniqueKey_037e5ea3 BOOLEAN;
  p_IsReadOnly_037e5ea3 BOOLEAN;
  p_IsRequired_037e5ea3 BOOLEAN;
  p_RelatedIntegrationObjectID_037e5ea3 UUID;
  p_RelatedIntegrationObjectFieldName_037e5ea3 VARCHAR(255);
  p_Sequence_037e5ea3 INTEGER;
  p_Configuration_037e5ea3 TEXT;
  p_Status_037e5ea3 VARCHAR(25);
  p_IsCustom_037e5ea3 BOOLEAN;
  p_MetadataSource_037e5ea3 VARCHAR(20);
BEGIN
  p_ID_037e5ea3 := '03CC9942-B3CE-4865-B545-70A2912B299B';
  p_IntegrationObjectID_037e5ea3 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_037e5ea3 := 'shortName';
  p_DisplayName_037e5ea3 := 'Short Name';
  p_Description_037e5ea3 := 'Abbreviated period label.';
  p_Type_037e5ea3 := 'TEXT';
  p_Length_037e5ea3 := 64;
  p_AllowsNull_037e5ea3 := TRUE;
  p_IsPrimaryKey_037e5ea3 := FALSE;
  p_IsUniqueKey_037e5ea3 := FALSE;
  p_IsReadOnly_037e5ea3 := TRUE;
  p_IsRequired_037e5ea3 := FALSE;
  p_Sequence_037e5ea3 := 7;
  p_Status_037e5ea3 := 'Active';
  p_IsCustom_037e5ea3 := FALSE;
  p_MetadataSource_037e5ea3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_037e5ea3,
    'IntegrationObjectID', p_IntegrationObjectID_037e5ea3,
    'Name', p_Name_037e5ea3,
    'DisplayName', p_DisplayName_037e5ea3,
    'Description', p_Description_037e5ea3,
    'Category', p_Category_037e5ea3,
    'Type', p_Type_037e5ea3,
    'Length', p_Length_037e5ea3,
    'Precision', p_Precision_037e5ea3,
    'Scale', p_Scale_037e5ea3,
    'AllowsNull', p_AllowsNull_037e5ea3,
    'DefaultValue', p_DefaultValue_037e5ea3,
    'IsPrimaryKey', p_IsPrimaryKey_037e5ea3,
    'IsUniqueKey', p_IsUniqueKey_037e5ea3,
    'IsReadOnly', p_IsReadOnly_037e5ea3,
    'IsRequired', p_IsRequired_037e5ea3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_037e5ea3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_037e5ea3,
    'Sequence', p_Sequence_037e5ea3,
    'Configuration', p_Configuration_037e5ea3,
    'Status', p_Status_037e5ea3,
    'IsCustom', p_IsCustom_037e5ea3,
    'MetadataSource', p_MetadataSource_037e5ea3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_037e5ea3, p_IntegrationObjectID := p_IntegrationObjectID_037e5ea3, p_Name := p_Name_037e5ea3, p_DisplayName := p_DisplayName_037e5ea3, p_Description := p_Description_037e5ea3, p_Category := p_Category_037e5ea3, p_Category_Clear := TRUE, p_Type := p_Type_037e5ea3, p_Length := p_Length_037e5ea3, p_Precision := p_Precision_037e5ea3, p_Precision_Clear := TRUE, p_Scale := p_Scale_037e5ea3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_037e5ea3, p_DefaultValue := p_DefaultValue_037e5ea3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_037e5ea3, p_IsUniqueKey := p_IsUniqueKey_037e5ea3, p_IsReadOnly := p_IsReadOnly_037e5ea3, p_IsRequired := p_IsRequired_037e5ea3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_037e5ea3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_037e5ea3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_037e5ea3, p_Configuration := p_Configuration_037e5ea3, p_Configuration_Clear := TRUE, p_Status := p_Status_037e5ea3, p_IsCustom := p_IsCustom_037e5ea3, p_MetadataSource := p_MetadataSource_037e5ea3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_4fe64d08 UUID;
  p_IntegrationObjectID_4fe64d08 UUID;
  p_Name_4fe64d08 VARCHAR(255);
  p_DisplayName_4fe64d08 VARCHAR(255);
  p_Description_4fe64d08 TEXT;
  p_Category_4fe64d08 VARCHAR(100);
  p_Type_4fe64d08 VARCHAR(100);
  p_Length_4fe64d08 INTEGER;
  p_Precision_4fe64d08 INTEGER;
  p_Scale_4fe64d08 INTEGER;
  p_AllowsNull_4fe64d08 BOOLEAN;
  p_DefaultValue_4fe64d08 VARCHAR(255);
  p_IsPrimaryKey_4fe64d08 BOOLEAN;
  p_IsUniqueKey_4fe64d08 BOOLEAN;
  p_IsReadOnly_4fe64d08 BOOLEAN;
  p_IsRequired_4fe64d08 BOOLEAN;
  p_RelatedIntegrationObjectID_4fe64d08 UUID;
  p_RelatedIntegrationObjectFieldName_4fe64d08 VARCHAR(255);
  p_Sequence_4fe64d08 INTEGER;
  p_Configuration_4fe64d08 TEXT;
  p_Status_4fe64d08 VARCHAR(25);
  p_IsCustom_4fe64d08 BOOLEAN;
  p_MetadataSource_4fe64d08 VARCHAR(20);
BEGIN
  p_ID_4fe64d08 := '57003ADA-CF52-4FBF-8749-536D1B2F0909';
  p_IntegrationObjectID_4fe64d08 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_4fe64d08 := 'timeslot';
  p_DisplayName_4fe64d08 := 'Timeslot';
  p_Description_4fe64d08 := 'Internal numeric timeslot index.';
  p_Type_4fe64d08 := 'TEXT';
  p_Length_4fe64d08 := 64;
  p_AllowsNull_4fe64d08 := TRUE;
  p_IsPrimaryKey_4fe64d08 := FALSE;
  p_IsUniqueKey_4fe64d08 := FALSE;
  p_IsReadOnly_4fe64d08 := TRUE;
  p_IsRequired_4fe64d08 := FALSE;
  p_Sequence_4fe64d08 := 8;
  p_Status_4fe64d08 := 'Active';
  p_IsCustom_4fe64d08 := FALSE;
  p_MetadataSource_4fe64d08 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_4fe64d08,
    'IntegrationObjectID', p_IntegrationObjectID_4fe64d08,
    'Name', p_Name_4fe64d08,
    'DisplayName', p_DisplayName_4fe64d08,
    'Description', p_Description_4fe64d08,
    'Category', p_Category_4fe64d08,
    'Type', p_Type_4fe64d08,
    'Length', p_Length_4fe64d08,
    'Precision', p_Precision_4fe64d08,
    'Scale', p_Scale_4fe64d08,
    'AllowsNull', p_AllowsNull_4fe64d08,
    'DefaultValue', p_DefaultValue_4fe64d08,
    'IsPrimaryKey', p_IsPrimaryKey_4fe64d08,
    'IsUniqueKey', p_IsUniqueKey_4fe64d08,
    'IsReadOnly', p_IsReadOnly_4fe64d08,
    'IsRequired', p_IsRequired_4fe64d08,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_4fe64d08,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_4fe64d08,
    'Sequence', p_Sequence_4fe64d08,
    'Configuration', p_Configuration_4fe64d08,
    'Status', p_Status_4fe64d08,
    'IsCustom', p_IsCustom_4fe64d08,
    'MetadataSource', p_MetadataSource_4fe64d08
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_4fe64d08, p_IntegrationObjectID := p_IntegrationObjectID_4fe64d08, p_Name := p_Name_4fe64d08, p_DisplayName := p_DisplayName_4fe64d08, p_Description := p_Description_4fe64d08, p_Category := p_Category_4fe64d08, p_Category_Clear := TRUE, p_Type := p_Type_4fe64d08, p_Length := p_Length_4fe64d08, p_Precision := p_Precision_4fe64d08, p_Precision_Clear := TRUE, p_Scale := p_Scale_4fe64d08, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_4fe64d08, p_DefaultValue := p_DefaultValue_4fe64d08, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_4fe64d08, p_IsUniqueKey := p_IsUniqueKey_4fe64d08, p_IsReadOnly := p_IsReadOnly_4fe64d08, p_IsRequired := p_IsRequired_4fe64d08, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_4fe64d08, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_4fe64d08, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_4fe64d08, p_Configuration := p_Configuration_4fe64d08, p_Configuration_Clear := TRUE, p_Status := p_Status_4fe64d08, p_IsCustom := p_IsCustom_4fe64d08, p_MetadataSource := p_MetadataSource_4fe64d08);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a5cfa536 UUID;
  p_IntegrationObjectID_a5cfa536 UUID;
  p_Name_a5cfa536 VARCHAR(255);
  p_DisplayName_a5cfa536 VARCHAR(255);
  p_Description_a5cfa536 TEXT;
  p_Category_a5cfa536 VARCHAR(100);
  p_Type_a5cfa536 VARCHAR(100);
  p_Length_a5cfa536 INTEGER;
  p_Precision_a5cfa536 INTEGER;
  p_Scale_a5cfa536 INTEGER;
  p_AllowsNull_a5cfa536 BOOLEAN;
  p_DefaultValue_a5cfa536 VARCHAR(255);
  p_IsPrimaryKey_a5cfa536 BOOLEAN;
  p_IsUniqueKey_a5cfa536 BOOLEAN;
  p_IsReadOnly_a5cfa536 BOOLEAN;
  p_IsRequired_a5cfa536 BOOLEAN;
  p_RelatedIntegrationObjectID_a5cfa536 UUID;
  p_RelatedIntegrationObjectFieldName_a5cfa536 VARCHAR(255);
  p_Sequence_a5cfa536 INTEGER;
  p_Configuration_a5cfa536 TEXT;
  p_Status_a5cfa536 VARCHAR(25);
  p_IsCustom_a5cfa536 BOOLEAN;
  p_MetadataSource_a5cfa536 VARCHAR(20);
BEGIN
  p_ID_a5cfa536 := '1DAF0474-EFF8-4120-946D-346F068B0DE3';
  p_IntegrationObjectID_a5cfa536 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_a5cfa536 := 'encodedTimePeriod';
  p_DisplayName_a5cfa536 := 'Encoded Time Period';
  p_Description_a5cfa536 := 'Adaptive encoded period token.';
  p_Type_a5cfa536 := 'TEXT';
  p_Length_a5cfa536 := 64;
  p_AllowsNull_a5cfa536 := TRUE;
  p_IsPrimaryKey_a5cfa536 := FALSE;
  p_IsUniqueKey_a5cfa536 := FALSE;
  p_IsReadOnly_a5cfa536 := TRUE;
  p_IsRequired_a5cfa536 := FALSE;
  p_Sequence_a5cfa536 := 9;
  p_Status_a5cfa536 := 'Active';
  p_IsCustom_a5cfa536 := FALSE;
  p_MetadataSource_a5cfa536 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a5cfa536,
    'IntegrationObjectID', p_IntegrationObjectID_a5cfa536,
    'Name', p_Name_a5cfa536,
    'DisplayName', p_DisplayName_a5cfa536,
    'Description', p_Description_a5cfa536,
    'Category', p_Category_a5cfa536,
    'Type', p_Type_a5cfa536,
    'Length', p_Length_a5cfa536,
    'Precision', p_Precision_a5cfa536,
    'Scale', p_Scale_a5cfa536,
    'AllowsNull', p_AllowsNull_a5cfa536,
    'DefaultValue', p_DefaultValue_a5cfa536,
    'IsPrimaryKey', p_IsPrimaryKey_a5cfa536,
    'IsUniqueKey', p_IsUniqueKey_a5cfa536,
    'IsReadOnly', p_IsReadOnly_a5cfa536,
    'IsRequired', p_IsRequired_a5cfa536,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a5cfa536,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a5cfa536,
    'Sequence', p_Sequence_a5cfa536,
    'Configuration', p_Configuration_a5cfa536,
    'Status', p_Status_a5cfa536,
    'IsCustom', p_IsCustom_a5cfa536,
    'MetadataSource', p_MetadataSource_a5cfa536
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a5cfa536, p_IntegrationObjectID := p_IntegrationObjectID_a5cfa536, p_Name := p_Name_a5cfa536, p_DisplayName := p_DisplayName_a5cfa536, p_Description := p_Description_a5cfa536, p_Category := p_Category_a5cfa536, p_Category_Clear := TRUE, p_Type := p_Type_a5cfa536, p_Length := p_Length_a5cfa536, p_Precision := p_Precision_a5cfa536, p_Precision_Clear := TRUE, p_Scale := p_Scale_a5cfa536, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a5cfa536, p_DefaultValue := p_DefaultValue_a5cfa536, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a5cfa536, p_IsUniqueKey := p_IsUniqueKey_a5cfa536, p_IsReadOnly := p_IsReadOnly_a5cfa536, p_IsRequired := p_IsRequired_a5cfa536, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a5cfa536, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a5cfa536, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a5cfa536, p_Configuration := p_Configuration_a5cfa536, p_Configuration_Clear := TRUE, p_Status := p_Status_a5cfa536, p_IsCustom := p_IsCustom_a5cfa536, p_MetadataSource := p_MetadataSource_a5cfa536);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_2024ff8b UUID;
  p_IntegrationObjectID_2024ff8b UUID;
  p_Name_2024ff8b VARCHAR(255);
  p_DisplayName_2024ff8b VARCHAR(255);
  p_Description_2024ff8b TEXT;
  p_Category_2024ff8b VARCHAR(100);
  p_Type_2024ff8b VARCHAR(100);
  p_Length_2024ff8b INTEGER;
  p_Precision_2024ff8b INTEGER;
  p_Scale_2024ff8b INTEGER;
  p_AllowsNull_2024ff8b BOOLEAN;
  p_DefaultValue_2024ff8b VARCHAR(255);
  p_IsPrimaryKey_2024ff8b BOOLEAN;
  p_IsUniqueKey_2024ff8b BOOLEAN;
  p_IsReadOnly_2024ff8b BOOLEAN;
  p_IsRequired_2024ff8b BOOLEAN;
  p_RelatedIntegrationObjectID_2024ff8b UUID;
  p_RelatedIntegrationObjectFieldName_2024ff8b VARCHAR(255);
  p_Sequence_2024ff8b INTEGER;
  p_Configuration_2024ff8b TEXT;
  p_Status_2024ff8b VARCHAR(25);
  p_IsCustom_2024ff8b BOOLEAN;
  p_MetadataSource_2024ff8b VARCHAR(20);
BEGIN
  p_ID_2024ff8b := '4B2FDC5C-5577-4231-956F-A38BDFD0DEE4';
  p_IntegrationObjectID_2024ff8b := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_2024ff8b := 'start';
  p_DisplayName_2024ff8b := 'Start Date';
  p_Description_2024ff8b := 'Inclusive period start date (YYYY-MM-DD).';
  p_Type_2024ff8b := 'TEXT';
  p_Length_2024ff8b := 32;
  p_AllowsNull_2024ff8b := TRUE;
  p_IsPrimaryKey_2024ff8b := FALSE;
  p_IsUniqueKey_2024ff8b := FALSE;
  p_IsReadOnly_2024ff8b := TRUE;
  p_IsRequired_2024ff8b := FALSE;
  p_Sequence_2024ff8b := 10;
  p_Status_2024ff8b := 'Active';
  p_IsCustom_2024ff8b := FALSE;
  p_MetadataSource_2024ff8b := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_2024ff8b,
    'IntegrationObjectID', p_IntegrationObjectID_2024ff8b,
    'Name', p_Name_2024ff8b,
    'DisplayName', p_DisplayName_2024ff8b,
    'Description', p_Description_2024ff8b,
    'Category', p_Category_2024ff8b,
    'Type', p_Type_2024ff8b,
    'Length', p_Length_2024ff8b,
    'Precision', p_Precision_2024ff8b,
    'Scale', p_Scale_2024ff8b,
    'AllowsNull', p_AllowsNull_2024ff8b,
    'DefaultValue', p_DefaultValue_2024ff8b,
    'IsPrimaryKey', p_IsPrimaryKey_2024ff8b,
    'IsUniqueKey', p_IsUniqueKey_2024ff8b,
    'IsReadOnly', p_IsReadOnly_2024ff8b,
    'IsRequired', p_IsRequired_2024ff8b,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_2024ff8b,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_2024ff8b,
    'Sequence', p_Sequence_2024ff8b,
    'Configuration', p_Configuration_2024ff8b,
    'Status', p_Status_2024ff8b,
    'IsCustom', p_IsCustom_2024ff8b,
    'MetadataSource', p_MetadataSource_2024ff8b
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_2024ff8b, p_IntegrationObjectID := p_IntegrationObjectID_2024ff8b, p_Name := p_Name_2024ff8b, p_DisplayName := p_DisplayName_2024ff8b, p_Description := p_Description_2024ff8b, p_Category := p_Category_2024ff8b, p_Category_Clear := TRUE, p_Type := p_Type_2024ff8b, p_Length := p_Length_2024ff8b, p_Precision := p_Precision_2024ff8b, p_Precision_Clear := TRUE, p_Scale := p_Scale_2024ff8b, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_2024ff8b, p_DefaultValue := p_DefaultValue_2024ff8b, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_2024ff8b, p_IsUniqueKey := p_IsUniqueKey_2024ff8b, p_IsReadOnly := p_IsReadOnly_2024ff8b, p_IsRequired := p_IsRequired_2024ff8b, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_2024ff8b, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_2024ff8b, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_2024ff8b, p_Configuration := p_Configuration_2024ff8b, p_Configuration_Clear := TRUE, p_Status := p_Status_2024ff8b, p_IsCustom := p_IsCustom_2024ff8b, p_MetadataSource := p_MetadataSource_2024ff8b);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_d1105e26 UUID;
  p_IntegrationObjectID_d1105e26 UUID;
  p_Name_d1105e26 VARCHAR(255);
  p_DisplayName_d1105e26 VARCHAR(255);
  p_Description_d1105e26 TEXT;
  p_Category_d1105e26 VARCHAR(100);
  p_Type_d1105e26 VARCHAR(100);
  p_Length_d1105e26 INTEGER;
  p_Precision_d1105e26 INTEGER;
  p_Scale_d1105e26 INTEGER;
  p_AllowsNull_d1105e26 BOOLEAN;
  p_DefaultValue_d1105e26 VARCHAR(255);
  p_IsPrimaryKey_d1105e26 BOOLEAN;
  p_IsUniqueKey_d1105e26 BOOLEAN;
  p_IsReadOnly_d1105e26 BOOLEAN;
  p_IsRequired_d1105e26 BOOLEAN;
  p_RelatedIntegrationObjectID_d1105e26 UUID;
  p_RelatedIntegrationObjectFieldName_d1105e26 VARCHAR(255);
  p_Sequence_d1105e26 INTEGER;
  p_Configuration_d1105e26 TEXT;
  p_Status_d1105e26 VARCHAR(25);
  p_IsCustom_d1105e26 BOOLEAN;
  p_MetadataSource_d1105e26 VARCHAR(20);
BEGIN
  p_ID_d1105e26 := 'C95EED43-94AB-4ECC-8F0A-7EA3C12082FD';
  p_IntegrationObjectID_d1105e26 := 'F7FEEAC5-FFB8-4951-8AD1-893CE53D4CA7';
  p_Name_d1105e26 := 'end';
  p_DisplayName_d1105e26 := 'End Date';
  p_Description_d1105e26 := 'Inclusive period end date (YYYY-MM-DD).';
  p_Type_d1105e26 := 'TEXT';
  p_Length_d1105e26 := 32;
  p_AllowsNull_d1105e26 := TRUE;
  p_IsPrimaryKey_d1105e26 := FALSE;
  p_IsUniqueKey_d1105e26 := FALSE;
  p_IsReadOnly_d1105e26 := TRUE;
  p_IsRequired_d1105e26 := FALSE;
  p_Sequence_d1105e26 := 11;
  p_Status_d1105e26 := 'Active';
  p_IsCustom_d1105e26 := FALSE;
  p_MetadataSource_d1105e26 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_d1105e26,
    'IntegrationObjectID', p_IntegrationObjectID_d1105e26,
    'Name', p_Name_d1105e26,
    'DisplayName', p_DisplayName_d1105e26,
    'Description', p_Description_d1105e26,
    'Category', p_Category_d1105e26,
    'Type', p_Type_d1105e26,
    'Length', p_Length_d1105e26,
    'Precision', p_Precision_d1105e26,
    'Scale', p_Scale_d1105e26,
    'AllowsNull', p_AllowsNull_d1105e26,
    'DefaultValue', p_DefaultValue_d1105e26,
    'IsPrimaryKey', p_IsPrimaryKey_d1105e26,
    'IsUniqueKey', p_IsUniqueKey_d1105e26,
    'IsReadOnly', p_IsReadOnly_d1105e26,
    'IsRequired', p_IsRequired_d1105e26,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_d1105e26,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_d1105e26,
    'Sequence', p_Sequence_d1105e26,
    'Configuration', p_Configuration_d1105e26,
    'Status', p_Status_d1105e26,
    'IsCustom', p_IsCustom_d1105e26,
    'MetadataSource', p_MetadataSource_d1105e26
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_d1105e26, p_IntegrationObjectID := p_IntegrationObjectID_d1105e26, p_Name := p_Name_d1105e26, p_DisplayName := p_DisplayName_d1105e26, p_Description := p_Description_d1105e26, p_Category := p_Category_d1105e26, p_Category_Clear := TRUE, p_Type := p_Type_d1105e26, p_Length := p_Length_d1105e26, p_Precision := p_Precision_d1105e26, p_Precision_Clear := TRUE, p_Scale := p_Scale_d1105e26, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_d1105e26, p_DefaultValue := p_DefaultValue_d1105e26, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_d1105e26, p_IsUniqueKey := p_IsUniqueKey_d1105e26, p_IsReadOnly := p_IsReadOnly_d1105e26, p_IsRequired := p_IsRequired_d1105e26, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_d1105e26, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_d1105e26, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_d1105e26, p_Configuration := p_Configuration_d1105e26, p_Configuration_Clear := TRUE, p_Status := p_Status_d1105e26, p_IsCustom := p_IsCustom_d1105e26, p_MetadataSource := p_MetadataSource_d1105e26);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_99350e6e UUID;
  p_IntegrationObjectID_99350e6e UUID;
  p_Name_99350e6e VARCHAR(255);
  p_DisplayName_99350e6e VARCHAR(255);
  p_Description_99350e6e TEXT;
  p_Category_99350e6e VARCHAR(100);
  p_Type_99350e6e VARCHAR(100);
  p_Length_99350e6e INTEGER;
  p_Precision_99350e6e INTEGER;
  p_Scale_99350e6e INTEGER;
  p_AllowsNull_99350e6e BOOLEAN;
  p_DefaultValue_99350e6e VARCHAR(255);
  p_IsPrimaryKey_99350e6e BOOLEAN;
  p_IsUniqueKey_99350e6e BOOLEAN;
  p_IsReadOnly_99350e6e BOOLEAN;
  p_IsRequired_99350e6e BOOLEAN;
  p_RelatedIntegrationObjectID_99350e6e UUID;
  p_RelatedIntegrationObjectFieldName_99350e6e VARCHAR(255);
  p_Sequence_99350e6e INTEGER;
  p_Configuration_99350e6e TEXT;
  p_Status_99350e6e VARCHAR(25);
  p_IsCustom_99350e6e BOOLEAN;
  p_MetadataSource_99350e6e VARCHAR(20);
BEGIN
  p_ID_99350e6e := '97A9D5BC-6AA1-4D7D-822D-7712147F11C5';
  p_IntegrationObjectID_99350e6e := '64AD0B9F-086C-48E4-BADE-A17B8D947CFC';
  p_Name_99350e6e := 'code';
  p_DisplayName_99350e6e := 'Code';
  p_Description_99350e6e := 'Locale identifier code (for example, en_US).';
  p_Type_99350e6e := 'TEXT';
  p_Length_99350e6e := 64;
  p_AllowsNull_99350e6e := FALSE;
  p_IsPrimaryKey_99350e6e := TRUE;
  p_IsUniqueKey_99350e6e := TRUE;
  p_IsReadOnly_99350e6e := TRUE;
  p_IsRequired_99350e6e := TRUE;
  p_Sequence_99350e6e := 1;
  p_Status_99350e6e := 'Active';
  p_IsCustom_99350e6e := FALSE;
  p_MetadataSource_99350e6e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_99350e6e,
    'IntegrationObjectID', p_IntegrationObjectID_99350e6e,
    'Name', p_Name_99350e6e,
    'DisplayName', p_DisplayName_99350e6e,
    'Description', p_Description_99350e6e,
    'Category', p_Category_99350e6e,
    'Type', p_Type_99350e6e,
    'Length', p_Length_99350e6e,
    'Precision', p_Precision_99350e6e,
    'Scale', p_Scale_99350e6e,
    'AllowsNull', p_AllowsNull_99350e6e,
    'DefaultValue', p_DefaultValue_99350e6e,
    'IsPrimaryKey', p_IsPrimaryKey_99350e6e,
    'IsUniqueKey', p_IsUniqueKey_99350e6e,
    'IsReadOnly', p_IsReadOnly_99350e6e,
    'IsRequired', p_IsRequired_99350e6e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_99350e6e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_99350e6e,
    'Sequence', p_Sequence_99350e6e,
    'Configuration', p_Configuration_99350e6e,
    'Status', p_Status_99350e6e,
    'IsCustom', p_IsCustom_99350e6e,
    'MetadataSource', p_MetadataSource_99350e6e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_99350e6e, p_IntegrationObjectID := p_IntegrationObjectID_99350e6e, p_Name := p_Name_99350e6e, p_DisplayName := p_DisplayName_99350e6e, p_Description := p_Description_99350e6e, p_Category := p_Category_99350e6e, p_Category_Clear := TRUE, p_Type := p_Type_99350e6e, p_Length := p_Length_99350e6e, p_Precision := p_Precision_99350e6e, p_Precision_Clear := TRUE, p_Scale := p_Scale_99350e6e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_99350e6e, p_DefaultValue := p_DefaultValue_99350e6e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_99350e6e, p_IsUniqueKey := p_IsUniqueKey_99350e6e, p_IsReadOnly := p_IsReadOnly_99350e6e, p_IsRequired := p_IsRequired_99350e6e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_99350e6e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_99350e6e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_99350e6e, p_Configuration := p_Configuration_99350e6e, p_Configuration_Clear := TRUE, p_Status := p_Status_99350e6e, p_IsCustom := p_IsCustom_99350e6e, p_MetadataSource := p_MetadataSource_99350e6e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a65431b0 UUID;
  p_IntegrationObjectID_a65431b0 UUID;
  p_Name_a65431b0 VARCHAR(255);
  p_DisplayName_a65431b0 VARCHAR(255);
  p_Description_a65431b0 TEXT;
  p_Category_a65431b0 VARCHAR(100);
  p_Type_a65431b0 VARCHAR(100);
  p_Length_a65431b0 INTEGER;
  p_Precision_a65431b0 INTEGER;
  p_Scale_a65431b0 INTEGER;
  p_AllowsNull_a65431b0 BOOLEAN;
  p_DefaultValue_a65431b0 VARCHAR(255);
  p_IsPrimaryKey_a65431b0 BOOLEAN;
  p_IsUniqueKey_a65431b0 BOOLEAN;
  p_IsReadOnly_a65431b0 BOOLEAN;
  p_IsRequired_a65431b0 BOOLEAN;
  p_RelatedIntegrationObjectID_a65431b0 UUID;
  p_RelatedIntegrationObjectFieldName_a65431b0 VARCHAR(255);
  p_Sequence_a65431b0 INTEGER;
  p_Configuration_a65431b0 TEXT;
  p_Status_a65431b0 VARCHAR(25);
  p_IsCustom_a65431b0 BOOLEAN;
  p_MetadataSource_a65431b0 VARCHAR(20);
BEGIN
  p_ID_a65431b0 := 'A347C4DE-0582-4C39-A22F-987C6CA47CC3';
  p_IntegrationObjectID_a65431b0 := '64AD0B9F-086C-48E4-BADE-A17B8D947CFC';
  p_Name_a65431b0 := 'name';
  p_DisplayName_a65431b0 := 'Name';
  p_Description_a65431b0 := 'Display name of the locale.';
  p_Type_a65431b0 := 'TEXT';
  p_Length_a65431b0 := 255;
  p_AllowsNull_a65431b0 := TRUE;
  p_IsPrimaryKey_a65431b0 := FALSE;
  p_IsUniqueKey_a65431b0 := FALSE;
  p_IsReadOnly_a65431b0 := TRUE;
  p_IsRequired_a65431b0 := FALSE;
  p_Sequence_a65431b0 := 2;
  p_Status_a65431b0 := 'Active';
  p_IsCustom_a65431b0 := FALSE;
  p_MetadataSource_a65431b0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a65431b0,
    'IntegrationObjectID', p_IntegrationObjectID_a65431b0,
    'Name', p_Name_a65431b0,
    'DisplayName', p_DisplayName_a65431b0,
    'Description', p_Description_a65431b0,
    'Category', p_Category_a65431b0,
    'Type', p_Type_a65431b0,
    'Length', p_Length_a65431b0,
    'Precision', p_Precision_a65431b0,
    'Scale', p_Scale_a65431b0,
    'AllowsNull', p_AllowsNull_a65431b0,
    'DefaultValue', p_DefaultValue_a65431b0,
    'IsPrimaryKey', p_IsPrimaryKey_a65431b0,
    'IsUniqueKey', p_IsUniqueKey_a65431b0,
    'IsReadOnly', p_IsReadOnly_a65431b0,
    'IsRequired', p_IsRequired_a65431b0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a65431b0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a65431b0,
    'Sequence', p_Sequence_a65431b0,
    'Configuration', p_Configuration_a65431b0,
    'Status', p_Status_a65431b0,
    'IsCustom', p_IsCustom_a65431b0,
    'MetadataSource', p_MetadataSource_a65431b0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a65431b0, p_IntegrationObjectID := p_IntegrationObjectID_a65431b0, p_Name := p_Name_a65431b0, p_DisplayName := p_DisplayName_a65431b0, p_Description := p_Description_a65431b0, p_Category := p_Category_a65431b0, p_Category_Clear := TRUE, p_Type := p_Type_a65431b0, p_Length := p_Length_a65431b0, p_Precision := p_Precision_a65431b0, p_Precision_Clear := TRUE, p_Scale := p_Scale_a65431b0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a65431b0, p_DefaultValue := p_DefaultValue_a65431b0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a65431b0, p_IsUniqueKey := p_IsUniqueKey_a65431b0, p_IsReadOnly := p_IsReadOnly_a65431b0, p_IsRequired := p_IsRequired_a65431b0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a65431b0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a65431b0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a65431b0, p_Configuration := p_Configuration_a65431b0, p_Configuration_Clear := TRUE, p_Status := p_Status_a65431b0, p_IsCustom := p_IsCustom_a65431b0, p_MetadataSource := p_MetadataSource_a65431b0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_6d59d52e UUID;
  p_IntegrationObjectID_6d59d52e UUID;
  p_Name_6d59d52e VARCHAR(255);
  p_DisplayName_6d59d52e VARCHAR(255);
  p_Description_6d59d52e TEXT;
  p_Category_6d59d52e VARCHAR(100);
  p_Type_6d59d52e VARCHAR(100);
  p_Length_6d59d52e INTEGER;
  p_Precision_6d59d52e INTEGER;
  p_Scale_6d59d52e INTEGER;
  p_AllowsNull_6d59d52e BOOLEAN;
  p_DefaultValue_6d59d52e VARCHAR(255);
  p_IsPrimaryKey_6d59d52e BOOLEAN;
  p_IsUniqueKey_6d59d52e BOOLEAN;
  p_IsReadOnly_6d59d52e BOOLEAN;
  p_IsRequired_6d59d52e BOOLEAN;
  p_RelatedIntegrationObjectID_6d59d52e UUID;
  p_RelatedIntegrationObjectFieldName_6d59d52e VARCHAR(255);
  p_Sequence_6d59d52e INTEGER;
  p_Configuration_6d59d52e TEXT;
  p_Status_6d59d52e VARCHAR(25);
  p_IsCustom_6d59d52e BOOLEAN;
  p_MetadataSource_6d59d52e VARCHAR(20);
BEGIN
  p_ID_6d59d52e := '8443F66F-9C86-47F7-AAD7-9EED75C1A342';
  p_IntegrationObjectID_6d59d52e := '64AD0B9F-086C-48E4-BADE-A17B8D947CFC';
  p_Name_6d59d52e := 'isDefault';
  p_DisplayName_6d59d52e := 'Is Default';
  p_Description_6d59d52e := 'Whether this is the default instance locale.';
  p_Type_6d59d52e := 'boolean';
  p_AllowsNull_6d59d52e := TRUE;
  p_IsPrimaryKey_6d59d52e := FALSE;
  p_IsUniqueKey_6d59d52e := FALSE;
  p_IsReadOnly_6d59d52e := TRUE;
  p_IsRequired_6d59d52e := FALSE;
  p_Sequence_6d59d52e := 3;
  p_Status_6d59d52e := 'Active';
  p_IsCustom_6d59d52e := FALSE;
  p_MetadataSource_6d59d52e := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_6d59d52e,
    'IntegrationObjectID', p_IntegrationObjectID_6d59d52e,
    'Name', p_Name_6d59d52e,
    'DisplayName', p_DisplayName_6d59d52e,
    'Description', p_Description_6d59d52e,
    'Category', p_Category_6d59d52e,
    'Type', p_Type_6d59d52e,
    'Length', p_Length_6d59d52e,
    'Precision', p_Precision_6d59d52e,
    'Scale', p_Scale_6d59d52e,
    'AllowsNull', p_AllowsNull_6d59d52e,
    'DefaultValue', p_DefaultValue_6d59d52e,
    'IsPrimaryKey', p_IsPrimaryKey_6d59d52e,
    'IsUniqueKey', p_IsUniqueKey_6d59d52e,
    'IsReadOnly', p_IsReadOnly_6d59d52e,
    'IsRequired', p_IsRequired_6d59d52e,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_6d59d52e,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_6d59d52e,
    'Sequence', p_Sequence_6d59d52e,
    'Configuration', p_Configuration_6d59d52e,
    'Status', p_Status_6d59d52e,
    'IsCustom', p_IsCustom_6d59d52e,
    'MetadataSource', p_MetadataSource_6d59d52e
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_6d59d52e, p_IntegrationObjectID := p_IntegrationObjectID_6d59d52e, p_Name := p_Name_6d59d52e, p_DisplayName := p_DisplayName_6d59d52e, p_Description := p_Description_6d59d52e, p_Category := p_Category_6d59d52e, p_Category_Clear := TRUE, p_Type := p_Type_6d59d52e, p_Length := p_Length_6d59d52e, p_Length_Clear := TRUE, p_Precision := p_Precision_6d59d52e, p_Precision_Clear := TRUE, p_Scale := p_Scale_6d59d52e, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_6d59d52e, p_DefaultValue := p_DefaultValue_6d59d52e, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_6d59d52e, p_IsUniqueKey := p_IsUniqueKey_6d59d52e, p_IsReadOnly := p_IsReadOnly_6d59d52e, p_IsRequired := p_IsRequired_6d59d52e, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_6d59d52e, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_6d59d52e, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_6d59d52e, p_Configuration := p_Configuration_6d59d52e, p_Configuration_Clear := TRUE, p_Status := p_Status_6d59d52e, p_IsCustom := p_IsCustom_6d59d52e, p_MetadataSource := p_MetadataSource_6d59d52e);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_a3b15fa8 UUID;
  p_IntegrationObjectID_a3b15fa8 UUID;
  p_Name_a3b15fa8 VARCHAR(255);
  p_DisplayName_a3b15fa8 VARCHAR(255);
  p_Description_a3b15fa8 TEXT;
  p_Category_a3b15fa8 VARCHAR(100);
  p_Type_a3b15fa8 VARCHAR(100);
  p_Length_a3b15fa8 INTEGER;
  p_Precision_a3b15fa8 INTEGER;
  p_Scale_a3b15fa8 INTEGER;
  p_AllowsNull_a3b15fa8 BOOLEAN;
  p_DefaultValue_a3b15fa8 VARCHAR(255);
  p_IsPrimaryKey_a3b15fa8 BOOLEAN;
  p_IsUniqueKey_a3b15fa8 BOOLEAN;
  p_IsReadOnly_a3b15fa8 BOOLEAN;
  p_IsRequired_a3b15fa8 BOOLEAN;
  p_RelatedIntegrationObjectID_a3b15fa8 UUID;
  p_RelatedIntegrationObjectFieldName_a3b15fa8 VARCHAR(255);
  p_Sequence_a3b15fa8 INTEGER;
  p_Configuration_a3b15fa8 TEXT;
  p_Status_a3b15fa8 VARCHAR(25);
  p_IsCustom_a3b15fa8 BOOLEAN;
  p_MetadataSource_a3b15fa8 VARCHAR(20);
BEGIN
  p_ID_a3b15fa8 := 'BB0DECC2-391F-4AA7-AFC8-19AC9D4959BC';
  p_IntegrationObjectID_a3b15fa8 := '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF';
  p_Name_a3b15fa8 := 'id';
  p_DisplayName_a3b15fa8 := 'ID';
  p_Description_a3b15fa8 := 'Internal Adaptive role ID.';
  p_Type_a3b15fa8 := 'TEXT';
  p_Length_a3b15fa8 := 64;
  p_AllowsNull_a3b15fa8 := FALSE;
  p_IsPrimaryKey_a3b15fa8 := TRUE;
  p_IsUniqueKey_a3b15fa8 := TRUE;
  p_IsReadOnly_a3b15fa8 := TRUE;
  p_IsRequired_a3b15fa8 := TRUE;
  p_Sequence_a3b15fa8 := 1;
  p_Status_a3b15fa8 := 'Active';
  p_IsCustom_a3b15fa8 := FALSE;
  p_MetadataSource_a3b15fa8 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_a3b15fa8,
    'IntegrationObjectID', p_IntegrationObjectID_a3b15fa8,
    'Name', p_Name_a3b15fa8,
    'DisplayName', p_DisplayName_a3b15fa8,
    'Description', p_Description_a3b15fa8,
    'Category', p_Category_a3b15fa8,
    'Type', p_Type_a3b15fa8,
    'Length', p_Length_a3b15fa8,
    'Precision', p_Precision_a3b15fa8,
    'Scale', p_Scale_a3b15fa8,
    'AllowsNull', p_AllowsNull_a3b15fa8,
    'DefaultValue', p_DefaultValue_a3b15fa8,
    'IsPrimaryKey', p_IsPrimaryKey_a3b15fa8,
    'IsUniqueKey', p_IsUniqueKey_a3b15fa8,
    'IsReadOnly', p_IsReadOnly_a3b15fa8,
    'IsRequired', p_IsRequired_a3b15fa8,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_a3b15fa8,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_a3b15fa8,
    'Sequence', p_Sequence_a3b15fa8,
    'Configuration', p_Configuration_a3b15fa8,
    'Status', p_Status_a3b15fa8,
    'IsCustom', p_IsCustom_a3b15fa8,
    'MetadataSource', p_MetadataSource_a3b15fa8
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_a3b15fa8, p_IntegrationObjectID := p_IntegrationObjectID_a3b15fa8, p_Name := p_Name_a3b15fa8, p_DisplayName := p_DisplayName_a3b15fa8, p_Description := p_Description_a3b15fa8, p_Category := p_Category_a3b15fa8, p_Category_Clear := TRUE, p_Type := p_Type_a3b15fa8, p_Length := p_Length_a3b15fa8, p_Precision := p_Precision_a3b15fa8, p_Precision_Clear := TRUE, p_Scale := p_Scale_a3b15fa8, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_a3b15fa8, p_DefaultValue := p_DefaultValue_a3b15fa8, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_a3b15fa8, p_IsUniqueKey := p_IsUniqueKey_a3b15fa8, p_IsReadOnly := p_IsReadOnly_a3b15fa8, p_IsRequired := p_IsRequired_a3b15fa8, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_a3b15fa8, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_a3b15fa8, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_a3b15fa8, p_Configuration := p_Configuration_a3b15fa8, p_Configuration_Clear := TRUE, p_Status := p_Status_a3b15fa8, p_IsCustom := p_IsCustom_a3b15fa8, p_MetadataSource := p_MetadataSource_a3b15fa8);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e23c60cd UUID;
  p_IntegrationObjectID_e23c60cd UUID;
  p_Name_e23c60cd VARCHAR(255);
  p_DisplayName_e23c60cd VARCHAR(255);
  p_Description_e23c60cd TEXT;
  p_Category_e23c60cd VARCHAR(100);
  p_Type_e23c60cd VARCHAR(100);
  p_Length_e23c60cd INTEGER;
  p_Precision_e23c60cd INTEGER;
  p_Scale_e23c60cd INTEGER;
  p_AllowsNull_e23c60cd BOOLEAN;
  p_DefaultValue_e23c60cd VARCHAR(255);
  p_IsPrimaryKey_e23c60cd BOOLEAN;
  p_IsUniqueKey_e23c60cd BOOLEAN;
  p_IsReadOnly_e23c60cd BOOLEAN;
  p_IsRequired_e23c60cd BOOLEAN;
  p_RelatedIntegrationObjectID_e23c60cd UUID;
  p_RelatedIntegrationObjectFieldName_e23c60cd VARCHAR(255);
  p_Sequence_e23c60cd INTEGER;
  p_Configuration_e23c60cd TEXT;
  p_Status_e23c60cd VARCHAR(25);
  p_IsCustom_e23c60cd BOOLEAN;
  p_MetadataSource_e23c60cd VARCHAR(20);
BEGIN
  p_ID_e23c60cd := 'F9FC5488-34F3-4F61-A18B-6B507FFAB340';
  p_IntegrationObjectID_e23c60cd := '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF';
  p_Name_e23c60cd := 'name';
  p_DisplayName_e23c60cd := 'Name';
  p_Description_e23c60cd := 'Security role display name.';
  p_Type_e23c60cd := 'TEXT';
  p_Length_e23c60cd := 255;
  p_AllowsNull_e23c60cd := TRUE;
  p_IsPrimaryKey_e23c60cd := FALSE;
  p_IsUniqueKey_e23c60cd := FALSE;
  p_IsReadOnly_e23c60cd := TRUE;
  p_IsRequired_e23c60cd := FALSE;
  p_Sequence_e23c60cd := 2;
  p_Status_e23c60cd := 'Active';
  p_IsCustom_e23c60cd := FALSE;
  p_MetadataSource_e23c60cd := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e23c60cd,
    'IntegrationObjectID', p_IntegrationObjectID_e23c60cd,
    'Name', p_Name_e23c60cd,
    'DisplayName', p_DisplayName_e23c60cd,
    'Description', p_Description_e23c60cd,
    'Category', p_Category_e23c60cd,
    'Type', p_Type_e23c60cd,
    'Length', p_Length_e23c60cd,
    'Precision', p_Precision_e23c60cd,
    'Scale', p_Scale_e23c60cd,
    'AllowsNull', p_AllowsNull_e23c60cd,
    'DefaultValue', p_DefaultValue_e23c60cd,
    'IsPrimaryKey', p_IsPrimaryKey_e23c60cd,
    'IsUniqueKey', p_IsUniqueKey_e23c60cd,
    'IsReadOnly', p_IsReadOnly_e23c60cd,
    'IsRequired', p_IsRequired_e23c60cd,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e23c60cd,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e23c60cd,
    'Sequence', p_Sequence_e23c60cd,
    'Configuration', p_Configuration_e23c60cd,
    'Status', p_Status_e23c60cd,
    'IsCustom', p_IsCustom_e23c60cd,
    'MetadataSource', p_MetadataSource_e23c60cd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e23c60cd, p_IntegrationObjectID := p_IntegrationObjectID_e23c60cd, p_Name := p_Name_e23c60cd, p_DisplayName := p_DisplayName_e23c60cd, p_Description := p_Description_e23c60cd, p_Category := p_Category_e23c60cd, p_Category_Clear := TRUE, p_Type := p_Type_e23c60cd, p_Length := p_Length_e23c60cd, p_Precision := p_Precision_e23c60cd, p_Precision_Clear := TRUE, p_Scale := p_Scale_e23c60cd, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e23c60cd, p_DefaultValue := p_DefaultValue_e23c60cd, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e23c60cd, p_IsUniqueKey := p_IsUniqueKey_e23c60cd, p_IsReadOnly := p_IsReadOnly_e23c60cd, p_IsRequired := p_IsRequired_e23c60cd, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e23c60cd, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e23c60cd, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e23c60cd, p_Configuration := p_Configuration_e23c60cd, p_Configuration_Clear := TRUE, p_Status := p_Status_e23c60cd, p_IsCustom := p_IsCustom_e23c60cd, p_MetadataSource := p_MetadataSource_e23c60cd);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e6df8ca7 UUID;
  p_IntegrationObjectID_e6df8ca7 UUID;
  p_Name_e6df8ca7 VARCHAR(255);
  p_DisplayName_e6df8ca7 VARCHAR(255);
  p_Description_e6df8ca7 TEXT;
  p_Category_e6df8ca7 VARCHAR(100);
  p_Type_e6df8ca7 VARCHAR(100);
  p_Length_e6df8ca7 INTEGER;
  p_Precision_e6df8ca7 INTEGER;
  p_Scale_e6df8ca7 INTEGER;
  p_AllowsNull_e6df8ca7 BOOLEAN;
  p_DefaultValue_e6df8ca7 VARCHAR(255);
  p_IsPrimaryKey_e6df8ca7 BOOLEAN;
  p_IsUniqueKey_e6df8ca7 BOOLEAN;
  p_IsReadOnly_e6df8ca7 BOOLEAN;
  p_IsRequired_e6df8ca7 BOOLEAN;
  p_RelatedIntegrationObjectID_e6df8ca7 UUID;
  p_RelatedIntegrationObjectFieldName_e6df8ca7 VARCHAR(255);
  p_Sequence_e6df8ca7 INTEGER;
  p_Configuration_e6df8ca7 TEXT;
  p_Status_e6df8ca7 VARCHAR(25);
  p_IsCustom_e6df8ca7 BOOLEAN;
  p_MetadataSource_e6df8ca7 VARCHAR(20);
BEGIN
  p_ID_e6df8ca7 := 'C00E8E7D-A119-4C62-8D49-C6978E345602';
  p_IntegrationObjectID_e6df8ca7 := '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF';
  p_Name_e6df8ca7 := 'permissions';
  p_DisplayName_e6df8ca7 := 'Permissions';
  p_Description_e6df8ca7 := 'Comma-separated permission codes granted to the role.';
  p_Type_e6df8ca7 := 'TEXT';
  p_Length_e6df8ca7 := 4000;
  p_AllowsNull_e6df8ca7 := TRUE;
  p_IsPrimaryKey_e6df8ca7 := FALSE;
  p_IsUniqueKey_e6df8ca7 := FALSE;
  p_IsReadOnly_e6df8ca7 := TRUE;
  p_IsRequired_e6df8ca7 := FALSE;
  p_Sequence_e6df8ca7 := 3;
  p_Status_e6df8ca7 := 'Active';
  p_IsCustom_e6df8ca7 := FALSE;
  p_MetadataSource_e6df8ca7 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e6df8ca7,
    'IntegrationObjectID', p_IntegrationObjectID_e6df8ca7,
    'Name', p_Name_e6df8ca7,
    'DisplayName', p_DisplayName_e6df8ca7,
    'Description', p_Description_e6df8ca7,
    'Category', p_Category_e6df8ca7,
    'Type', p_Type_e6df8ca7,
    'Length', p_Length_e6df8ca7,
    'Precision', p_Precision_e6df8ca7,
    'Scale', p_Scale_e6df8ca7,
    'AllowsNull', p_AllowsNull_e6df8ca7,
    'DefaultValue', p_DefaultValue_e6df8ca7,
    'IsPrimaryKey', p_IsPrimaryKey_e6df8ca7,
    'IsUniqueKey', p_IsUniqueKey_e6df8ca7,
    'IsReadOnly', p_IsReadOnly_e6df8ca7,
    'IsRequired', p_IsRequired_e6df8ca7,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e6df8ca7,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e6df8ca7,
    'Sequence', p_Sequence_e6df8ca7,
    'Configuration', p_Configuration_e6df8ca7,
    'Status', p_Status_e6df8ca7,
    'IsCustom', p_IsCustom_e6df8ca7,
    'MetadataSource', p_MetadataSource_e6df8ca7
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e6df8ca7, p_IntegrationObjectID := p_IntegrationObjectID_e6df8ca7, p_Name := p_Name_e6df8ca7, p_DisplayName := p_DisplayName_e6df8ca7, p_Description := p_Description_e6df8ca7, p_Category := p_Category_e6df8ca7, p_Category_Clear := TRUE, p_Type := p_Type_e6df8ca7, p_Length := p_Length_e6df8ca7, p_Precision := p_Precision_e6df8ca7, p_Precision_Clear := TRUE, p_Scale := p_Scale_e6df8ca7, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e6df8ca7, p_DefaultValue := p_DefaultValue_e6df8ca7, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e6df8ca7, p_IsUniqueKey := p_IsUniqueKey_e6df8ca7, p_IsReadOnly := p_IsReadOnly_e6df8ca7, p_IsRequired := p_IsRequired_e6df8ca7, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e6df8ca7, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e6df8ca7, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e6df8ca7, p_Configuration := p_Configuration_e6df8ca7, p_Configuration_Clear := TRUE, p_Status := p_Status_e6df8ca7, p_IsCustom := p_IsCustom_e6df8ca7, p_MetadataSource := p_MetadataSource_e6df8ca7);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1c106183 UUID;
  p_IntegrationObjectID_1c106183 UUID;
  p_Name_1c106183 VARCHAR(255);
  p_DisplayName_1c106183 VARCHAR(255);
  p_Description_1c106183 TEXT;
  p_Category_1c106183 VARCHAR(100);
  p_Type_1c106183 VARCHAR(100);
  p_Length_1c106183 INTEGER;
  p_Precision_1c106183 INTEGER;
  p_Scale_1c106183 INTEGER;
  p_AllowsNull_1c106183 BOOLEAN;
  p_DefaultValue_1c106183 VARCHAR(255);
  p_IsPrimaryKey_1c106183 BOOLEAN;
  p_IsUniqueKey_1c106183 BOOLEAN;
  p_IsReadOnly_1c106183 BOOLEAN;
  p_IsRequired_1c106183 BOOLEAN;
  p_RelatedIntegrationObjectID_1c106183 UUID;
  p_RelatedIntegrationObjectFieldName_1c106183 VARCHAR(255);
  p_Sequence_1c106183 INTEGER;
  p_Configuration_1c106183 TEXT;
  p_Status_1c106183 VARCHAR(25);
  p_IsCustom_1c106183 BOOLEAN;
  p_MetadataSource_1c106183 VARCHAR(20);
BEGIN
  p_ID_1c106183 := 'E9EBA7BE-9DBC-400B-A00A-7CA915308D55';
  p_IntegrationObjectID_1c106183 := '926A420A-9DB5-46C1-9375-BC27876DF88E';
  p_Name_1c106183 := 'id';
  p_DisplayName_1c106183 := 'ID';
  p_Description_1c106183 := 'Internal Adaptive group ID.';
  p_Type_1c106183 := 'TEXT';
  p_Length_1c106183 := 64;
  p_AllowsNull_1c106183 := FALSE;
  p_IsPrimaryKey_1c106183 := TRUE;
  p_IsUniqueKey_1c106183 := TRUE;
  p_IsReadOnly_1c106183 := TRUE;
  p_IsRequired_1c106183 := TRUE;
  p_Sequence_1c106183 := 1;
  p_Status_1c106183 := 'Active';
  p_IsCustom_1c106183 := FALSE;
  p_MetadataSource_1c106183 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1c106183,
    'IntegrationObjectID', p_IntegrationObjectID_1c106183,
    'Name', p_Name_1c106183,
    'DisplayName', p_DisplayName_1c106183,
    'Description', p_Description_1c106183,
    'Category', p_Category_1c106183,
    'Type', p_Type_1c106183,
    'Length', p_Length_1c106183,
    'Precision', p_Precision_1c106183,
    'Scale', p_Scale_1c106183,
    'AllowsNull', p_AllowsNull_1c106183,
    'DefaultValue', p_DefaultValue_1c106183,
    'IsPrimaryKey', p_IsPrimaryKey_1c106183,
    'IsUniqueKey', p_IsUniqueKey_1c106183,
    'IsReadOnly', p_IsReadOnly_1c106183,
    'IsRequired', p_IsRequired_1c106183,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1c106183,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1c106183,
    'Sequence', p_Sequence_1c106183,
    'Configuration', p_Configuration_1c106183,
    'Status', p_Status_1c106183,
    'IsCustom', p_IsCustom_1c106183,
    'MetadataSource', p_MetadataSource_1c106183
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1c106183, p_IntegrationObjectID := p_IntegrationObjectID_1c106183, p_Name := p_Name_1c106183, p_DisplayName := p_DisplayName_1c106183, p_Description := p_Description_1c106183, p_Category := p_Category_1c106183, p_Category_Clear := TRUE, p_Type := p_Type_1c106183, p_Length := p_Length_1c106183, p_Precision := p_Precision_1c106183, p_Precision_Clear := TRUE, p_Scale := p_Scale_1c106183, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1c106183, p_DefaultValue := p_DefaultValue_1c106183, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1c106183, p_IsUniqueKey := p_IsUniqueKey_1c106183, p_IsReadOnly := p_IsReadOnly_1c106183, p_IsRequired := p_IsRequired_1c106183, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1c106183, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1c106183, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_1c106183, p_Configuration := p_Configuration_1c106183, p_Configuration_Clear := TRUE, p_Status := p_Status_1c106183, p_IsCustom := p_IsCustom_1c106183, p_MetadataSource := p_MetadataSource_1c106183);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_23c8accb UUID;
  p_IntegrationObjectID_23c8accb UUID;
  p_Name_23c8accb VARCHAR(255);
  p_DisplayName_23c8accb VARCHAR(255);
  p_Description_23c8accb TEXT;
  p_Category_23c8accb VARCHAR(100);
  p_Type_23c8accb VARCHAR(100);
  p_Length_23c8accb INTEGER;
  p_Precision_23c8accb INTEGER;
  p_Scale_23c8accb INTEGER;
  p_AllowsNull_23c8accb BOOLEAN;
  p_DefaultValue_23c8accb VARCHAR(255);
  p_IsPrimaryKey_23c8accb BOOLEAN;
  p_IsUniqueKey_23c8accb BOOLEAN;
  p_IsReadOnly_23c8accb BOOLEAN;
  p_IsRequired_23c8accb BOOLEAN;
  p_RelatedIntegrationObjectID_23c8accb UUID;
  p_RelatedIntegrationObjectFieldName_23c8accb VARCHAR(255);
  p_Sequence_23c8accb INTEGER;
  p_Configuration_23c8accb TEXT;
  p_Status_23c8accb VARCHAR(25);
  p_IsCustom_23c8accb BOOLEAN;
  p_MetadataSource_23c8accb VARCHAR(20);
BEGIN
  p_ID_23c8accb := 'AD8FD7CB-3F49-40B4-B01C-D0C1BBDD401F';
  p_IntegrationObjectID_23c8accb := '926A420A-9DB5-46C1-9375-BC27876DF88E';
  p_Name_23c8accb := 'name';
  p_DisplayName_23c8accb := 'Name';
  p_Description_23c8accb := 'User group name.';
  p_Type_23c8accb := 'TEXT';
  p_Length_23c8accb := 255;
  p_AllowsNull_23c8accb := TRUE;
  p_IsPrimaryKey_23c8accb := FALSE;
  p_IsUniqueKey_23c8accb := FALSE;
  p_IsReadOnly_23c8accb := TRUE;
  p_IsRequired_23c8accb := FALSE;
  p_Sequence_23c8accb := 2;
  p_Status_23c8accb := 'Active';
  p_IsCustom_23c8accb := FALSE;
  p_MetadataSource_23c8accb := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_23c8accb,
    'IntegrationObjectID', p_IntegrationObjectID_23c8accb,
    'Name', p_Name_23c8accb,
    'DisplayName', p_DisplayName_23c8accb,
    'Description', p_Description_23c8accb,
    'Category', p_Category_23c8accb,
    'Type', p_Type_23c8accb,
    'Length', p_Length_23c8accb,
    'Precision', p_Precision_23c8accb,
    'Scale', p_Scale_23c8accb,
    'AllowsNull', p_AllowsNull_23c8accb,
    'DefaultValue', p_DefaultValue_23c8accb,
    'IsPrimaryKey', p_IsPrimaryKey_23c8accb,
    'IsUniqueKey', p_IsUniqueKey_23c8accb,
    'IsReadOnly', p_IsReadOnly_23c8accb,
    'IsRequired', p_IsRequired_23c8accb,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_23c8accb,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_23c8accb,
    'Sequence', p_Sequence_23c8accb,
    'Configuration', p_Configuration_23c8accb,
    'Status', p_Status_23c8accb,
    'IsCustom', p_IsCustom_23c8accb,
    'MetadataSource', p_MetadataSource_23c8accb
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_23c8accb, p_IntegrationObjectID := p_IntegrationObjectID_23c8accb, p_Name := p_Name_23c8accb, p_DisplayName := p_DisplayName_23c8accb, p_Description := p_Description_23c8accb, p_Category := p_Category_23c8accb, p_Category_Clear := TRUE, p_Type := p_Type_23c8accb, p_Length := p_Length_23c8accb, p_Precision := p_Precision_23c8accb, p_Precision_Clear := TRUE, p_Scale := p_Scale_23c8accb, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_23c8accb, p_DefaultValue := p_DefaultValue_23c8accb, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_23c8accb, p_IsUniqueKey := p_IsUniqueKey_23c8accb, p_IsReadOnly := p_IsReadOnly_23c8accb, p_IsRequired := p_IsRequired_23c8accb, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_23c8accb, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_23c8accb, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_23c8accb, p_Configuration := p_Configuration_23c8accb, p_Configuration_Clear := TRUE, p_Status := p_Status_23c8accb, p_IsCustom := p_IsCustom_23c8accb, p_MetadataSource := p_MetadataSource_23c8accb);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_7bd48d69 UUID;
  p_IntegrationObjectID_7bd48d69 UUID;
  p_Name_7bd48d69 VARCHAR(255);
  p_DisplayName_7bd48d69 VARCHAR(255);
  p_Description_7bd48d69 TEXT;
  p_Category_7bd48d69 VARCHAR(100);
  p_Type_7bd48d69 VARCHAR(100);
  p_Length_7bd48d69 INTEGER;
  p_Precision_7bd48d69 INTEGER;
  p_Scale_7bd48d69 INTEGER;
  p_AllowsNull_7bd48d69 BOOLEAN;
  p_DefaultValue_7bd48d69 VARCHAR(255);
  p_IsPrimaryKey_7bd48d69 BOOLEAN;
  p_IsUniqueKey_7bd48d69 BOOLEAN;
  p_IsReadOnly_7bd48d69 BOOLEAN;
  p_IsRequired_7bd48d69 BOOLEAN;
  p_RelatedIntegrationObjectID_7bd48d69 UUID;
  p_RelatedIntegrationObjectFieldName_7bd48d69 VARCHAR(255);
  p_Sequence_7bd48d69 INTEGER;
  p_Configuration_7bd48d69 TEXT;
  p_Status_7bd48d69 VARCHAR(25);
  p_IsCustom_7bd48d69 BOOLEAN;
  p_MetadataSource_7bd48d69 VARCHAR(20);
BEGIN
  p_ID_7bd48d69 := '1FFEF14B-0626-4967-A95C-21687B5E0E03';
  p_IntegrationObjectID_7bd48d69 := '926A420A-9DB5-46C1-9375-BC27876DF88E';
  p_Name_7bd48d69 := 'isGlobal';
  p_DisplayName_7bd48d69 := 'Is Global';
  p_Description_7bd48d69 := 'Whether the group applies globally across instances.';
  p_Type_7bd48d69 := 'boolean';
  p_AllowsNull_7bd48d69 := TRUE;
  p_IsPrimaryKey_7bd48d69 := FALSE;
  p_IsUniqueKey_7bd48d69 := FALSE;
  p_IsReadOnly_7bd48d69 := TRUE;
  p_IsRequired_7bd48d69 := FALSE;
  p_Sequence_7bd48d69 := 3;
  p_Status_7bd48d69 := 'Active';
  p_IsCustom_7bd48d69 := FALSE;
  p_MetadataSource_7bd48d69 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_7bd48d69,
    'IntegrationObjectID', p_IntegrationObjectID_7bd48d69,
    'Name', p_Name_7bd48d69,
    'DisplayName', p_DisplayName_7bd48d69,
    'Description', p_Description_7bd48d69,
    'Category', p_Category_7bd48d69,
    'Type', p_Type_7bd48d69,
    'Length', p_Length_7bd48d69,
    'Precision', p_Precision_7bd48d69,
    'Scale', p_Scale_7bd48d69,
    'AllowsNull', p_AllowsNull_7bd48d69,
    'DefaultValue', p_DefaultValue_7bd48d69,
    'IsPrimaryKey', p_IsPrimaryKey_7bd48d69,
    'IsUniqueKey', p_IsUniqueKey_7bd48d69,
    'IsReadOnly', p_IsReadOnly_7bd48d69,
    'IsRequired', p_IsRequired_7bd48d69,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_7bd48d69,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_7bd48d69,
    'Sequence', p_Sequence_7bd48d69,
    'Configuration', p_Configuration_7bd48d69,
    'Status', p_Status_7bd48d69,
    'IsCustom', p_IsCustom_7bd48d69,
    'MetadataSource', p_MetadataSource_7bd48d69
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_7bd48d69, p_IntegrationObjectID := p_IntegrationObjectID_7bd48d69, p_Name := p_Name_7bd48d69, p_DisplayName := p_DisplayName_7bd48d69, p_Description := p_Description_7bd48d69, p_Category := p_Category_7bd48d69, p_Category_Clear := TRUE, p_Type := p_Type_7bd48d69, p_Length := p_Length_7bd48d69, p_Length_Clear := TRUE, p_Precision := p_Precision_7bd48d69, p_Precision_Clear := TRUE, p_Scale := p_Scale_7bd48d69, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_7bd48d69, p_DefaultValue := p_DefaultValue_7bd48d69, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_7bd48d69, p_IsUniqueKey := p_IsUniqueKey_7bd48d69, p_IsReadOnly := p_IsReadOnly_7bd48d69, p_IsRequired := p_IsRequired_7bd48d69, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_7bd48d69, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_7bd48d69, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_7bd48d69, p_Configuration := p_Configuration_7bd48d69, p_Configuration_Clear := TRUE, p_Status := p_Status_7bd48d69, p_IsCustom := p_IsCustom_7bd48d69, p_MetadataSource := p_MetadataSource_7bd48d69);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_890fc461 UUID;
  p_IntegrationObjectID_890fc461 UUID;
  p_Name_890fc461 VARCHAR(255);
  p_DisplayName_890fc461 VARCHAR(255);
  p_Description_890fc461 TEXT;
  p_Category_890fc461 VARCHAR(100);
  p_Type_890fc461 VARCHAR(100);
  p_Length_890fc461 INTEGER;
  p_Precision_890fc461 INTEGER;
  p_Scale_890fc461 INTEGER;
  p_AllowsNull_890fc461 BOOLEAN;
  p_DefaultValue_890fc461 VARCHAR(255);
  p_IsPrimaryKey_890fc461 BOOLEAN;
  p_IsUniqueKey_890fc461 BOOLEAN;
  p_IsReadOnly_890fc461 BOOLEAN;
  p_IsRequired_890fc461 BOOLEAN;
  p_RelatedIntegrationObjectID_890fc461 UUID;
  p_RelatedIntegrationObjectFieldName_890fc461 VARCHAR(255);
  p_Sequence_890fc461 INTEGER;
  p_Configuration_890fc461 TEXT;
  p_Status_890fc461 VARCHAR(25);
  p_IsCustom_890fc461 BOOLEAN;
  p_MetadataSource_890fc461 VARCHAR(20);
BEGIN
  p_ID_890fc461 := 'ED64944D-45B4-46E9-90F8-489DE69A2FFA';
  p_IntegrationObjectID_890fc461 := '37FA01C7-C3EC-4651-9BCF-C91B8B196993';
  p_Name_890fc461 := 'id';
  p_DisplayName_890fc461 := 'ID';
  p_Description_890fc461 := 'Internal Adaptive permission set ID.';
  p_Type_890fc461 := 'TEXT';
  p_Length_890fc461 := 64;
  p_AllowsNull_890fc461 := FALSE;
  p_IsPrimaryKey_890fc461 := TRUE;
  p_IsUniqueKey_890fc461 := TRUE;
  p_IsReadOnly_890fc461 := TRUE;
  p_IsRequired_890fc461 := TRUE;
  p_Sequence_890fc461 := 1;
  p_Status_890fc461 := 'Active';
  p_IsCustom_890fc461 := FALSE;
  p_MetadataSource_890fc461 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_890fc461,
    'IntegrationObjectID', p_IntegrationObjectID_890fc461,
    'Name', p_Name_890fc461,
    'DisplayName', p_DisplayName_890fc461,
    'Description', p_Description_890fc461,
    'Category', p_Category_890fc461,
    'Type', p_Type_890fc461,
    'Length', p_Length_890fc461,
    'Precision', p_Precision_890fc461,
    'Scale', p_Scale_890fc461,
    'AllowsNull', p_AllowsNull_890fc461,
    'DefaultValue', p_DefaultValue_890fc461,
    'IsPrimaryKey', p_IsPrimaryKey_890fc461,
    'IsUniqueKey', p_IsUniqueKey_890fc461,
    'IsReadOnly', p_IsReadOnly_890fc461,
    'IsRequired', p_IsRequired_890fc461,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_890fc461,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_890fc461,
    'Sequence', p_Sequence_890fc461,
    'Configuration', p_Configuration_890fc461,
    'Status', p_Status_890fc461,
    'IsCustom', p_IsCustom_890fc461,
    'MetadataSource', p_MetadataSource_890fc461
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_890fc461, p_IntegrationObjectID := p_IntegrationObjectID_890fc461, p_Name := p_Name_890fc461, p_DisplayName := p_DisplayName_890fc461, p_Description := p_Description_890fc461, p_Category := p_Category_890fc461, p_Category_Clear := TRUE, p_Type := p_Type_890fc461, p_Length := p_Length_890fc461, p_Precision := p_Precision_890fc461, p_Precision_Clear := TRUE, p_Scale := p_Scale_890fc461, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_890fc461, p_DefaultValue := p_DefaultValue_890fc461, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_890fc461, p_IsUniqueKey := p_IsUniqueKey_890fc461, p_IsReadOnly := p_IsReadOnly_890fc461, p_IsRequired := p_IsRequired_890fc461, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_890fc461, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_890fc461, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_890fc461, p_Configuration := p_Configuration_890fc461, p_Configuration_Clear := TRUE, p_Status := p_Status_890fc461, p_IsCustom := p_IsCustom_890fc461, p_MetadataSource := p_MetadataSource_890fc461);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_fb96ed95 UUID;
  p_IntegrationObjectID_fb96ed95 UUID;
  p_Name_fb96ed95 VARCHAR(255);
  p_DisplayName_fb96ed95 VARCHAR(255);
  p_Description_fb96ed95 TEXT;
  p_Category_fb96ed95 VARCHAR(100);
  p_Type_fb96ed95 VARCHAR(100);
  p_Length_fb96ed95 INTEGER;
  p_Precision_fb96ed95 INTEGER;
  p_Scale_fb96ed95 INTEGER;
  p_AllowsNull_fb96ed95 BOOLEAN;
  p_DefaultValue_fb96ed95 VARCHAR(255);
  p_IsPrimaryKey_fb96ed95 BOOLEAN;
  p_IsUniqueKey_fb96ed95 BOOLEAN;
  p_IsReadOnly_fb96ed95 BOOLEAN;
  p_IsRequired_fb96ed95 BOOLEAN;
  p_RelatedIntegrationObjectID_fb96ed95 UUID;
  p_RelatedIntegrationObjectFieldName_fb96ed95 VARCHAR(255);
  p_Sequence_fb96ed95 INTEGER;
  p_Configuration_fb96ed95 TEXT;
  p_Status_fb96ed95 VARCHAR(25);
  p_IsCustom_fb96ed95 BOOLEAN;
  p_MetadataSource_fb96ed95 VARCHAR(20);
BEGIN
  p_ID_fb96ed95 := 'C5C50CAD-7F89-4BC9-91EE-E859405BD94D';
  p_IntegrationObjectID_fb96ed95 := '37FA01C7-C3EC-4651-9BCF-C91B8B196993';
  p_Name_fb96ed95 := 'name';
  p_DisplayName_fb96ed95 := 'Name';
  p_Description_fb96ed95 := 'Permission set display name.';
  p_Type_fb96ed95 := 'TEXT';
  p_Length_fb96ed95 := 255;
  p_AllowsNull_fb96ed95 := TRUE;
  p_IsPrimaryKey_fb96ed95 := FALSE;
  p_IsUniqueKey_fb96ed95 := FALSE;
  p_IsReadOnly_fb96ed95 := TRUE;
  p_IsRequired_fb96ed95 := FALSE;
  p_Sequence_fb96ed95 := 2;
  p_Status_fb96ed95 := 'Active';
  p_IsCustom_fb96ed95 := FALSE;
  p_MetadataSource_fb96ed95 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_fb96ed95,
    'IntegrationObjectID', p_IntegrationObjectID_fb96ed95,
    'Name', p_Name_fb96ed95,
    'DisplayName', p_DisplayName_fb96ed95,
    'Description', p_Description_fb96ed95,
    'Category', p_Category_fb96ed95,
    'Type', p_Type_fb96ed95,
    'Length', p_Length_fb96ed95,
    'Precision', p_Precision_fb96ed95,
    'Scale', p_Scale_fb96ed95,
    'AllowsNull', p_AllowsNull_fb96ed95,
    'DefaultValue', p_DefaultValue_fb96ed95,
    'IsPrimaryKey', p_IsPrimaryKey_fb96ed95,
    'IsUniqueKey', p_IsUniqueKey_fb96ed95,
    'IsReadOnly', p_IsReadOnly_fb96ed95,
    'IsRequired', p_IsRequired_fb96ed95,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_fb96ed95,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_fb96ed95,
    'Sequence', p_Sequence_fb96ed95,
    'Configuration', p_Configuration_fb96ed95,
    'Status', p_Status_fb96ed95,
    'IsCustom', p_IsCustom_fb96ed95,
    'MetadataSource', p_MetadataSource_fb96ed95
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_fb96ed95, p_IntegrationObjectID := p_IntegrationObjectID_fb96ed95, p_Name := p_Name_fb96ed95, p_DisplayName := p_DisplayName_fb96ed95, p_Description := p_Description_fb96ed95, p_Category := p_Category_fb96ed95, p_Category_Clear := TRUE, p_Type := p_Type_fb96ed95, p_Length := p_Length_fb96ed95, p_Precision := p_Precision_fb96ed95, p_Precision_Clear := TRUE, p_Scale := p_Scale_fb96ed95, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_fb96ed95, p_DefaultValue := p_DefaultValue_fb96ed95, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_fb96ed95, p_IsUniqueKey := p_IsUniqueKey_fb96ed95, p_IsReadOnly := p_IsReadOnly_fb96ed95, p_IsRequired := p_IsRequired_fb96ed95, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_fb96ed95, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_fb96ed95, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_fb96ed95, p_Configuration := p_Configuration_fb96ed95, p_Configuration_Clear := TRUE, p_Status := p_Status_fb96ed95, p_IsCustom := p_IsCustom_fb96ed95, p_MetadataSource := p_MetadataSource_fb96ed95);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_eab4fe51 UUID;
  p_IntegrationObjectID_eab4fe51 UUID;
  p_Name_eab4fe51 VARCHAR(255);
  p_DisplayName_eab4fe51 VARCHAR(255);
  p_Description_eab4fe51 TEXT;
  p_Category_eab4fe51 VARCHAR(100);
  p_Type_eab4fe51 VARCHAR(100);
  p_Length_eab4fe51 INTEGER;
  p_Precision_eab4fe51 INTEGER;
  p_Scale_eab4fe51 INTEGER;
  p_AllowsNull_eab4fe51 BOOLEAN;
  p_DefaultValue_eab4fe51 VARCHAR(255);
  p_IsPrimaryKey_eab4fe51 BOOLEAN;
  p_IsUniqueKey_eab4fe51 BOOLEAN;
  p_IsReadOnly_eab4fe51 BOOLEAN;
  p_IsRequired_eab4fe51 BOOLEAN;
  p_RelatedIntegrationObjectID_eab4fe51 UUID;
  p_RelatedIntegrationObjectFieldName_eab4fe51 VARCHAR(255);
  p_Sequence_eab4fe51 INTEGER;
  p_Configuration_eab4fe51 TEXT;
  p_Status_eab4fe51 VARCHAR(25);
  p_IsCustom_eab4fe51 BOOLEAN;
  p_MetadataSource_eab4fe51 VARCHAR(20);
BEGIN
  p_ID_eab4fe51 := '83E3C98B-8FB3-4343-8589-19269E120BE3';
  p_IntegrationObjectID_eab4fe51 := '37FA01C7-C3EC-4651-9BCF-C91B8B196993';
  p_Name_eab4fe51 := 'permissions';
  p_DisplayName_eab4fe51 := 'Permissions';
  p_Description_eab4fe51 := 'Comma-separated permission codes in the permission set.';
  p_Type_eab4fe51 := 'TEXT';
  p_Length_eab4fe51 := 4000;
  p_AllowsNull_eab4fe51 := TRUE;
  p_IsPrimaryKey_eab4fe51 := FALSE;
  p_IsUniqueKey_eab4fe51 := FALSE;
  p_IsReadOnly_eab4fe51 := TRUE;
  p_IsRequired_eab4fe51 := FALSE;
  p_Sequence_eab4fe51 := 3;
  p_Status_eab4fe51 := 'Active';
  p_IsCustom_eab4fe51 := FALSE;
  p_MetadataSource_eab4fe51 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_eab4fe51,
    'IntegrationObjectID', p_IntegrationObjectID_eab4fe51,
    'Name', p_Name_eab4fe51,
    'DisplayName', p_DisplayName_eab4fe51,
    'Description', p_Description_eab4fe51,
    'Category', p_Category_eab4fe51,
    'Type', p_Type_eab4fe51,
    'Length', p_Length_eab4fe51,
    'Precision', p_Precision_eab4fe51,
    'Scale', p_Scale_eab4fe51,
    'AllowsNull', p_AllowsNull_eab4fe51,
    'DefaultValue', p_DefaultValue_eab4fe51,
    'IsPrimaryKey', p_IsPrimaryKey_eab4fe51,
    'IsUniqueKey', p_IsUniqueKey_eab4fe51,
    'IsReadOnly', p_IsReadOnly_eab4fe51,
    'IsRequired', p_IsRequired_eab4fe51,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_eab4fe51,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_eab4fe51,
    'Sequence', p_Sequence_eab4fe51,
    'Configuration', p_Configuration_eab4fe51,
    'Status', p_Status_eab4fe51,
    'IsCustom', p_IsCustom_eab4fe51,
    'MetadataSource', p_MetadataSource_eab4fe51
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_eab4fe51, p_IntegrationObjectID := p_IntegrationObjectID_eab4fe51, p_Name := p_Name_eab4fe51, p_DisplayName := p_DisplayName_eab4fe51, p_Description := p_Description_eab4fe51, p_Category := p_Category_eab4fe51, p_Category_Clear := TRUE, p_Type := p_Type_eab4fe51, p_Length := p_Length_eab4fe51, p_Precision := p_Precision_eab4fe51, p_Precision_Clear := TRUE, p_Scale := p_Scale_eab4fe51, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_eab4fe51, p_DefaultValue := p_DefaultValue_eab4fe51, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_eab4fe51, p_IsUniqueKey := p_IsUniqueKey_eab4fe51, p_IsReadOnly := p_IsReadOnly_eab4fe51, p_IsRequired := p_IsRequired_eab4fe51, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_eab4fe51, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_eab4fe51, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_eab4fe51, p_Configuration := p_Configuration_eab4fe51, p_Configuration_Clear := TRUE, p_Status := p_Status_eab4fe51, p_IsCustom := p_IsCustom_eab4fe51, p_MetadataSource := p_MetadataSource_eab4fe51);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_155a34ae UUID;
  p_IntegrationObjectID_155a34ae UUID;
  p_Name_155a34ae VARCHAR(255);
  p_DisplayName_155a34ae VARCHAR(255);
  p_Description_155a34ae TEXT;
  p_Category_155a34ae VARCHAR(100);
  p_Type_155a34ae VARCHAR(100);
  p_Length_155a34ae INTEGER;
  p_Precision_155a34ae INTEGER;
  p_Scale_155a34ae INTEGER;
  p_AllowsNull_155a34ae BOOLEAN;
  p_DefaultValue_155a34ae VARCHAR(255);
  p_IsPrimaryKey_155a34ae BOOLEAN;
  p_IsUniqueKey_155a34ae BOOLEAN;
  p_IsReadOnly_155a34ae BOOLEAN;
  p_IsRequired_155a34ae BOOLEAN;
  p_RelatedIntegrationObjectID_155a34ae UUID;
  p_RelatedIntegrationObjectFieldName_155a34ae VARCHAR(255);
  p_Sequence_155a34ae INTEGER;
  p_Configuration_155a34ae TEXT;
  p_Status_155a34ae VARCHAR(25);
  p_IsCustom_155a34ae BOOLEAN;
  p_MetadataSource_155a34ae VARCHAR(20);
BEGIN
  p_ID_155a34ae := 'D25C5363-A182-41F0-BB5F-24BBA4D566FF';
  p_IntegrationObjectID_155a34ae := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_155a34ae := 'id';
  p_DisplayName_155a34ae := 'ID';
  p_Description_155a34ae := 'Internal Adaptive user ID.';
  p_Type_155a34ae := 'TEXT';
  p_Length_155a34ae := 64;
  p_AllowsNull_155a34ae := FALSE;
  p_IsPrimaryKey_155a34ae := TRUE;
  p_IsUniqueKey_155a34ae := TRUE;
  p_IsReadOnly_155a34ae := TRUE;
  p_IsRequired_155a34ae := TRUE;
  p_Sequence_155a34ae := 1;
  p_Status_155a34ae := 'Active';
  p_IsCustom_155a34ae := FALSE;
  p_MetadataSource_155a34ae := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_155a34ae,
    'IntegrationObjectID', p_IntegrationObjectID_155a34ae,
    'Name', p_Name_155a34ae,
    'DisplayName', p_DisplayName_155a34ae,
    'Description', p_Description_155a34ae,
    'Category', p_Category_155a34ae,
    'Type', p_Type_155a34ae,
    'Length', p_Length_155a34ae,
    'Precision', p_Precision_155a34ae,
    'Scale', p_Scale_155a34ae,
    'AllowsNull', p_AllowsNull_155a34ae,
    'DefaultValue', p_DefaultValue_155a34ae,
    'IsPrimaryKey', p_IsPrimaryKey_155a34ae,
    'IsUniqueKey', p_IsUniqueKey_155a34ae,
    'IsReadOnly', p_IsReadOnly_155a34ae,
    'IsRequired', p_IsRequired_155a34ae,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_155a34ae,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_155a34ae,
    'Sequence', p_Sequence_155a34ae,
    'Configuration', p_Configuration_155a34ae,
    'Status', p_Status_155a34ae,
    'IsCustom', p_IsCustom_155a34ae,
    'MetadataSource', p_MetadataSource_155a34ae
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_155a34ae, p_IntegrationObjectID := p_IntegrationObjectID_155a34ae, p_Name := p_Name_155a34ae, p_DisplayName := p_DisplayName_155a34ae, p_Description := p_Description_155a34ae, p_Category := p_Category_155a34ae, p_Category_Clear := TRUE, p_Type := p_Type_155a34ae, p_Length := p_Length_155a34ae, p_Precision := p_Precision_155a34ae, p_Precision_Clear := TRUE, p_Scale := p_Scale_155a34ae, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_155a34ae, p_DefaultValue := p_DefaultValue_155a34ae, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_155a34ae, p_IsUniqueKey := p_IsUniqueKey_155a34ae, p_IsReadOnly := p_IsReadOnly_155a34ae, p_IsRequired := p_IsRequired_155a34ae, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_155a34ae, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_155a34ae, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_155a34ae, p_Configuration := p_Configuration_155a34ae, p_Configuration_Clear := TRUE, p_Status := p_Status_155a34ae, p_IsCustom := p_IsCustom_155a34ae, p_MetadataSource := p_MetadataSource_155a34ae);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_27321a26 UUID;
  p_IntegrationObjectID_27321a26 UUID;
  p_Name_27321a26 VARCHAR(255);
  p_DisplayName_27321a26 VARCHAR(255);
  p_Description_27321a26 TEXT;
  p_Category_27321a26 VARCHAR(100);
  p_Type_27321a26 VARCHAR(100);
  p_Length_27321a26 INTEGER;
  p_Precision_27321a26 INTEGER;
  p_Scale_27321a26 INTEGER;
  p_AllowsNull_27321a26 BOOLEAN;
  p_DefaultValue_27321a26 VARCHAR(255);
  p_IsPrimaryKey_27321a26 BOOLEAN;
  p_IsUniqueKey_27321a26 BOOLEAN;
  p_IsReadOnly_27321a26 BOOLEAN;
  p_IsRequired_27321a26 BOOLEAN;
  p_RelatedIntegrationObjectID_27321a26 UUID;
  p_RelatedIntegrationObjectFieldName_27321a26 VARCHAR(255);
  p_Sequence_27321a26 INTEGER;
  p_Configuration_27321a26 TEXT;
  p_Status_27321a26 VARCHAR(25);
  p_IsCustom_27321a26 BOOLEAN;
  p_MetadataSource_27321a26 VARCHAR(20);
BEGIN
  p_ID_27321a26 := '700B483D-EDDA-4AF5-8C7E-F90B73A490B4';
  p_IntegrationObjectID_27321a26 := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_27321a26 := 'guid';
  p_DisplayName_27321a26 := 'GUID';
  p_Description_27321a26 := 'Unique user GUID.';
  p_Type_27321a26 := 'TEXT';
  p_Length_27321a26 := 128;
  p_AllowsNull_27321a26 := TRUE;
  p_IsPrimaryKey_27321a26 := FALSE;
  p_IsUniqueKey_27321a26 := FALSE;
  p_IsReadOnly_27321a26 := TRUE;
  p_IsRequired_27321a26 := FALSE;
  p_Sequence_27321a26 := 2;
  p_Status_27321a26 := 'Active';
  p_IsCustom_27321a26 := FALSE;
  p_MetadataSource_27321a26 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_27321a26,
    'IntegrationObjectID', p_IntegrationObjectID_27321a26,
    'Name', p_Name_27321a26,
    'DisplayName', p_DisplayName_27321a26,
    'Description', p_Description_27321a26,
    'Category', p_Category_27321a26,
    'Type', p_Type_27321a26,
    'Length', p_Length_27321a26,
    'Precision', p_Precision_27321a26,
    'Scale', p_Scale_27321a26,
    'AllowsNull', p_AllowsNull_27321a26,
    'DefaultValue', p_DefaultValue_27321a26,
    'IsPrimaryKey', p_IsPrimaryKey_27321a26,
    'IsUniqueKey', p_IsUniqueKey_27321a26,
    'IsReadOnly', p_IsReadOnly_27321a26,
    'IsRequired', p_IsRequired_27321a26,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_27321a26,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_27321a26,
    'Sequence', p_Sequence_27321a26,
    'Configuration', p_Configuration_27321a26,
    'Status', p_Status_27321a26,
    'IsCustom', p_IsCustom_27321a26,
    'MetadataSource', p_MetadataSource_27321a26
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_27321a26, p_IntegrationObjectID := p_IntegrationObjectID_27321a26, p_Name := p_Name_27321a26, p_DisplayName := p_DisplayName_27321a26, p_Description := p_Description_27321a26, p_Category := p_Category_27321a26, p_Category_Clear := TRUE, p_Type := p_Type_27321a26, p_Length := p_Length_27321a26, p_Precision := p_Precision_27321a26, p_Precision_Clear := TRUE, p_Scale := p_Scale_27321a26, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_27321a26, p_DefaultValue := p_DefaultValue_27321a26, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_27321a26, p_IsUniqueKey := p_IsUniqueKey_27321a26, p_IsReadOnly := p_IsReadOnly_27321a26, p_IsRequired := p_IsRequired_27321a26, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_27321a26, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_27321a26, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_27321a26, p_Configuration := p_Configuration_27321a26, p_Configuration_Clear := TRUE, p_Status := p_Status_27321a26, p_IsCustom := p_IsCustom_27321a26, p_MetadataSource := p_MetadataSource_27321a26);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_767b9121 UUID;
  p_IntegrationObjectID_767b9121 UUID;
  p_Name_767b9121 VARCHAR(255);
  p_DisplayName_767b9121 VARCHAR(255);
  p_Description_767b9121 TEXT;
  p_Category_767b9121 VARCHAR(100);
  p_Type_767b9121 VARCHAR(100);
  p_Length_767b9121 INTEGER;
  p_Precision_767b9121 INTEGER;
  p_Scale_767b9121 INTEGER;
  p_AllowsNull_767b9121 BOOLEAN;
  p_DefaultValue_767b9121 VARCHAR(255);
  p_IsPrimaryKey_767b9121 BOOLEAN;
  p_IsUniqueKey_767b9121 BOOLEAN;
  p_IsReadOnly_767b9121 BOOLEAN;
  p_IsRequired_767b9121 BOOLEAN;
  p_RelatedIntegrationObjectID_767b9121 UUID;
  p_RelatedIntegrationObjectFieldName_767b9121 VARCHAR(255);
  p_Sequence_767b9121 INTEGER;
  p_Configuration_767b9121 TEXT;
  p_Status_767b9121 VARCHAR(25);
  p_IsCustom_767b9121 BOOLEAN;
  p_MetadataSource_767b9121 VARCHAR(20);
BEGIN
  p_ID_767b9121 := '1A932B90-3FAF-4314-BCC8-F0928EEB06A9';
  p_IntegrationObjectID_767b9121 := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_767b9121 := 'login';
  p_DisplayName_767b9121 := 'Login';
  p_Description_767b9121 := 'User login email or username.';
  p_Type_767b9121 := 'TEXT';
  p_Length_767b9121 := 320;
  p_AllowsNull_767b9121 := TRUE;
  p_IsPrimaryKey_767b9121 := FALSE;
  p_IsUniqueKey_767b9121 := FALSE;
  p_IsReadOnly_767b9121 := TRUE;
  p_IsRequired_767b9121 := FALSE;
  p_Sequence_767b9121 := 3;
  p_Status_767b9121 := 'Active';
  p_IsCustom_767b9121 := FALSE;
  p_MetadataSource_767b9121 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_767b9121,
    'IntegrationObjectID', p_IntegrationObjectID_767b9121,
    'Name', p_Name_767b9121,
    'DisplayName', p_DisplayName_767b9121,
    'Description', p_Description_767b9121,
    'Category', p_Category_767b9121,
    'Type', p_Type_767b9121,
    'Length', p_Length_767b9121,
    'Precision', p_Precision_767b9121,
    'Scale', p_Scale_767b9121,
    'AllowsNull', p_AllowsNull_767b9121,
    'DefaultValue', p_DefaultValue_767b9121,
    'IsPrimaryKey', p_IsPrimaryKey_767b9121,
    'IsUniqueKey', p_IsUniqueKey_767b9121,
    'IsReadOnly', p_IsReadOnly_767b9121,
    'IsRequired', p_IsRequired_767b9121,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_767b9121,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_767b9121,
    'Sequence', p_Sequence_767b9121,
    'Configuration', p_Configuration_767b9121,
    'Status', p_Status_767b9121,
    'IsCustom', p_IsCustom_767b9121,
    'MetadataSource', p_MetadataSource_767b9121
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_767b9121, p_IntegrationObjectID := p_IntegrationObjectID_767b9121, p_Name := p_Name_767b9121, p_DisplayName := p_DisplayName_767b9121, p_Description := p_Description_767b9121, p_Category := p_Category_767b9121, p_Category_Clear := TRUE, p_Type := p_Type_767b9121, p_Length := p_Length_767b9121, p_Precision := p_Precision_767b9121, p_Precision_Clear := TRUE, p_Scale := p_Scale_767b9121, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_767b9121, p_DefaultValue := p_DefaultValue_767b9121, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_767b9121, p_IsUniqueKey := p_IsUniqueKey_767b9121, p_IsReadOnly := p_IsReadOnly_767b9121, p_IsRequired := p_IsRequired_767b9121, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_767b9121, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_767b9121, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_767b9121, p_Configuration := p_Configuration_767b9121, p_Configuration_Clear := TRUE, p_Status := p_Status_767b9121, p_IsCustom := p_IsCustom_767b9121, p_MetadataSource := p_MetadataSource_767b9121);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_1b77bf75 UUID;
  p_IntegrationObjectID_1b77bf75 UUID;
  p_Name_1b77bf75 VARCHAR(255);
  p_DisplayName_1b77bf75 VARCHAR(255);
  p_Description_1b77bf75 TEXT;
  p_Category_1b77bf75 VARCHAR(100);
  p_Type_1b77bf75 VARCHAR(100);
  p_Length_1b77bf75 INTEGER;
  p_Precision_1b77bf75 INTEGER;
  p_Scale_1b77bf75 INTEGER;
  p_AllowsNull_1b77bf75 BOOLEAN;
  p_DefaultValue_1b77bf75 VARCHAR(255);
  p_IsPrimaryKey_1b77bf75 BOOLEAN;
  p_IsUniqueKey_1b77bf75 BOOLEAN;
  p_IsReadOnly_1b77bf75 BOOLEAN;
  p_IsRequired_1b77bf75 BOOLEAN;
  p_RelatedIntegrationObjectID_1b77bf75 UUID;
  p_RelatedIntegrationObjectFieldName_1b77bf75 VARCHAR(255);
  p_Sequence_1b77bf75 INTEGER;
  p_Configuration_1b77bf75 TEXT;
  p_Status_1b77bf75 VARCHAR(25);
  p_IsCustom_1b77bf75 BOOLEAN;
  p_MetadataSource_1b77bf75 VARCHAR(20);
BEGIN
  p_ID_1b77bf75 := '3F6A0AC0-A118-46D7-96FC-75B43CFE5726';
  p_IntegrationObjectID_1b77bf75 := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_1b77bf75 := 'name';
  p_DisplayName_1b77bf75 := 'Name';
  p_Description_1b77bf75 := 'User full display name.';
  p_Type_1b77bf75 := 'TEXT';
  p_Length_1b77bf75 := 255;
  p_AllowsNull_1b77bf75 := TRUE;
  p_IsPrimaryKey_1b77bf75 := FALSE;
  p_IsUniqueKey_1b77bf75 := FALSE;
  p_IsReadOnly_1b77bf75 := TRUE;
  p_IsRequired_1b77bf75 := FALSE;
  p_Sequence_1b77bf75 := 4;
  p_Status_1b77bf75 := 'Active';
  p_IsCustom_1b77bf75 := FALSE;
  p_MetadataSource_1b77bf75 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_1b77bf75,
    'IntegrationObjectID', p_IntegrationObjectID_1b77bf75,
    'Name', p_Name_1b77bf75,
    'DisplayName', p_DisplayName_1b77bf75,
    'Description', p_Description_1b77bf75,
    'Category', p_Category_1b77bf75,
    'Type', p_Type_1b77bf75,
    'Length', p_Length_1b77bf75,
    'Precision', p_Precision_1b77bf75,
    'Scale', p_Scale_1b77bf75,
    'AllowsNull', p_AllowsNull_1b77bf75,
    'DefaultValue', p_DefaultValue_1b77bf75,
    'IsPrimaryKey', p_IsPrimaryKey_1b77bf75,
    'IsUniqueKey', p_IsUniqueKey_1b77bf75,
    'IsReadOnly', p_IsReadOnly_1b77bf75,
    'IsRequired', p_IsRequired_1b77bf75,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_1b77bf75,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_1b77bf75,
    'Sequence', p_Sequence_1b77bf75,
    'Configuration', p_Configuration_1b77bf75,
    'Status', p_Status_1b77bf75,
    'IsCustom', p_IsCustom_1b77bf75,
    'MetadataSource', p_MetadataSource_1b77bf75
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_1b77bf75, p_IntegrationObjectID := p_IntegrationObjectID_1b77bf75, p_Name := p_Name_1b77bf75, p_DisplayName := p_DisplayName_1b77bf75, p_Description := p_Description_1b77bf75, p_Category := p_Category_1b77bf75, p_Category_Clear := TRUE, p_Type := p_Type_1b77bf75, p_Length := p_Length_1b77bf75, p_Precision := p_Precision_1b77bf75, p_Precision_Clear := TRUE, p_Scale := p_Scale_1b77bf75, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_1b77bf75, p_DefaultValue := p_DefaultValue_1b77bf75, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_1b77bf75, p_IsUniqueKey := p_IsUniqueKey_1b77bf75, p_IsReadOnly := p_IsReadOnly_1b77bf75, p_IsRequired := p_IsRequired_1b77bf75, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_1b77bf75, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_1b77bf75, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_1b77bf75, p_Configuration := p_Configuration_1b77bf75, p_Configuration_Clear := TRUE, p_Status := p_Status_1b77bf75, p_IsCustom := p_IsCustom_1b77bf75, p_MetadataSource := p_MetadataSource_1b77bf75);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_bdde5d30 UUID;
  p_IntegrationObjectID_bdde5d30 UUID;
  p_Name_bdde5d30 VARCHAR(255);
  p_DisplayName_bdde5d30 VARCHAR(255);
  p_Description_bdde5d30 TEXT;
  p_Category_bdde5d30 VARCHAR(100);
  p_Type_bdde5d30 VARCHAR(100);
  p_Length_bdde5d30 INTEGER;
  p_Precision_bdde5d30 INTEGER;
  p_Scale_bdde5d30 INTEGER;
  p_AllowsNull_bdde5d30 BOOLEAN;
  p_DefaultValue_bdde5d30 VARCHAR(255);
  p_IsPrimaryKey_bdde5d30 BOOLEAN;
  p_IsUniqueKey_bdde5d30 BOOLEAN;
  p_IsReadOnly_bdde5d30 BOOLEAN;
  p_IsRequired_bdde5d30 BOOLEAN;
  p_RelatedIntegrationObjectID_bdde5d30 UUID;
  p_RelatedIntegrationObjectFieldName_bdde5d30 VARCHAR(255);
  p_Sequence_bdde5d30 INTEGER;
  p_Configuration_bdde5d30 TEXT;
  p_Status_bdde5d30 VARCHAR(25);
  p_IsCustom_bdde5d30 BOOLEAN;
  p_MetadataSource_bdde5d30 VARCHAR(20);
BEGIN
  p_ID_bdde5d30 := 'E5E08986-0536-4EC1-9F5D-FBC0BF5E3A30';
  p_IntegrationObjectID_bdde5d30 := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_bdde5d30 := 'email';
  p_DisplayName_bdde5d30 := 'Email';
  p_Description_bdde5d30 := 'User email address.';
  p_Type_bdde5d30 := 'TEXT';
  p_Length_bdde5d30 := 320;
  p_AllowsNull_bdde5d30 := TRUE;
  p_IsPrimaryKey_bdde5d30 := FALSE;
  p_IsUniqueKey_bdde5d30 := FALSE;
  p_IsReadOnly_bdde5d30 := TRUE;
  p_IsRequired_bdde5d30 := FALSE;
  p_Sequence_bdde5d30 := 5;
  p_Status_bdde5d30 := 'Active';
  p_IsCustom_bdde5d30 := FALSE;
  p_MetadataSource_bdde5d30 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_bdde5d30,
    'IntegrationObjectID', p_IntegrationObjectID_bdde5d30,
    'Name', p_Name_bdde5d30,
    'DisplayName', p_DisplayName_bdde5d30,
    'Description', p_Description_bdde5d30,
    'Category', p_Category_bdde5d30,
    'Type', p_Type_bdde5d30,
    'Length', p_Length_bdde5d30,
    'Precision', p_Precision_bdde5d30,
    'Scale', p_Scale_bdde5d30,
    'AllowsNull', p_AllowsNull_bdde5d30,
    'DefaultValue', p_DefaultValue_bdde5d30,
    'IsPrimaryKey', p_IsPrimaryKey_bdde5d30,
    'IsUniqueKey', p_IsUniqueKey_bdde5d30,
    'IsReadOnly', p_IsReadOnly_bdde5d30,
    'IsRequired', p_IsRequired_bdde5d30,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_bdde5d30,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_bdde5d30,
    'Sequence', p_Sequence_bdde5d30,
    'Configuration', p_Configuration_bdde5d30,
    'Status', p_Status_bdde5d30,
    'IsCustom', p_IsCustom_bdde5d30,
    'MetadataSource', p_MetadataSource_bdde5d30
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_bdde5d30, p_IntegrationObjectID := p_IntegrationObjectID_bdde5d30, p_Name := p_Name_bdde5d30, p_DisplayName := p_DisplayName_bdde5d30, p_Description := p_Description_bdde5d30, p_Category := p_Category_bdde5d30, p_Category_Clear := TRUE, p_Type := p_Type_bdde5d30, p_Length := p_Length_bdde5d30, p_Precision := p_Precision_bdde5d30, p_Precision_Clear := TRUE, p_Scale := p_Scale_bdde5d30, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_bdde5d30, p_DefaultValue := p_DefaultValue_bdde5d30, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_bdde5d30, p_IsUniqueKey := p_IsUniqueKey_bdde5d30, p_IsReadOnly := p_IsReadOnly_bdde5d30, p_IsRequired := p_IsRequired_bdde5d30, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_bdde5d30, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_bdde5d30, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_bdde5d30, p_Configuration := p_Configuration_bdde5d30, p_Configuration_Clear := TRUE, p_Status := p_Status_bdde5d30, p_IsCustom := p_IsCustom_bdde5d30, p_MetadataSource := p_MetadataSource_bdde5d30);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_61eeee32 UUID;
  p_IntegrationObjectID_61eeee32 UUID;
  p_Name_61eeee32 VARCHAR(255);
  p_DisplayName_61eeee32 VARCHAR(255);
  p_Description_61eeee32 TEXT;
  p_Category_61eeee32 VARCHAR(100);
  p_Type_61eeee32 VARCHAR(100);
  p_Length_61eeee32 INTEGER;
  p_Precision_61eeee32 INTEGER;
  p_Scale_61eeee32 INTEGER;
  p_AllowsNull_61eeee32 BOOLEAN;
  p_DefaultValue_61eeee32 VARCHAR(255);
  p_IsPrimaryKey_61eeee32 BOOLEAN;
  p_IsUniqueKey_61eeee32 BOOLEAN;
  p_IsReadOnly_61eeee32 BOOLEAN;
  p_IsRequired_61eeee32 BOOLEAN;
  p_RelatedIntegrationObjectID_61eeee32 UUID;
  p_RelatedIntegrationObjectFieldName_61eeee32 VARCHAR(255);
  p_Sequence_61eeee32 INTEGER;
  p_Configuration_61eeee32 TEXT;
  p_Status_61eeee32 VARCHAR(25);
  p_IsCustom_61eeee32 BOOLEAN;
  p_MetadataSource_61eeee32 VARCHAR(20);
BEGIN
  p_ID_61eeee32 := '19318FAA-7BBF-4CBC-800F-235E6E25CC4C';
  p_IntegrationObjectID_61eeee32 := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_61eeee32 := 'roleId';
  p_DisplayName_61eeee32 := 'Role ID';
  p_Description_61eeee32 := 'Assigned security role ID.';
  p_Type_61eeee32 := 'TEXT';
  p_Length_61eeee32 := 64;
  p_AllowsNull_61eeee32 := TRUE;
  p_IsPrimaryKey_61eeee32 := FALSE;
  p_IsUniqueKey_61eeee32 := FALSE;
  p_IsReadOnly_61eeee32 := TRUE;
  p_IsRequired_61eeee32 := FALSE;
  p_RelatedIntegrationObjectID_61eeee32 := '4FA4C29A-C7DF-4545-B483-0F6F8A6644EF';
  p_RelatedIntegrationObjectFieldName_61eeee32 := 'id';
  p_Sequence_61eeee32 := 6;
  p_Status_61eeee32 := 'Active';
  p_IsCustom_61eeee32 := FALSE;
  p_MetadataSource_61eeee32 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_61eeee32,
    'IntegrationObjectID', p_IntegrationObjectID_61eeee32,
    'Name', p_Name_61eeee32,
    'DisplayName', p_DisplayName_61eeee32,
    'Description', p_Description_61eeee32,
    'Category', p_Category_61eeee32,
    'Type', p_Type_61eeee32,
    'Length', p_Length_61eeee32,
    'Precision', p_Precision_61eeee32,
    'Scale', p_Scale_61eeee32,
    'AllowsNull', p_AllowsNull_61eeee32,
    'DefaultValue', p_DefaultValue_61eeee32,
    'IsPrimaryKey', p_IsPrimaryKey_61eeee32,
    'IsUniqueKey', p_IsUniqueKey_61eeee32,
    'IsReadOnly', p_IsReadOnly_61eeee32,
    'IsRequired', p_IsRequired_61eeee32,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_61eeee32,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_61eeee32,
    'Sequence', p_Sequence_61eeee32,
    'Configuration', p_Configuration_61eeee32,
    'Status', p_Status_61eeee32,
    'IsCustom', p_IsCustom_61eeee32,
    'MetadataSource', p_MetadataSource_61eeee32
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_61eeee32, p_IntegrationObjectID := p_IntegrationObjectID_61eeee32, p_Name := p_Name_61eeee32, p_DisplayName := p_DisplayName_61eeee32, p_Description := p_Description_61eeee32, p_Category := p_Category_61eeee32, p_Category_Clear := TRUE, p_Type := p_Type_61eeee32, p_Length := p_Length_61eeee32, p_Precision := p_Precision_61eeee32, p_Precision_Clear := TRUE, p_Scale := p_Scale_61eeee32, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_61eeee32, p_DefaultValue := p_DefaultValue_61eeee32, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_61eeee32, p_IsUniqueKey := p_IsUniqueKey_61eeee32, p_IsReadOnly := p_IsReadOnly_61eeee32, p_IsRequired := p_IsRequired_61eeee32, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_61eeee32, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_61eeee32, p_Sequence := p_Sequence_61eeee32, p_Configuration := p_Configuration_61eeee32, p_Configuration_Clear := TRUE, p_Status := p_Status_61eeee32, p_IsCustom := p_IsCustom_61eeee32, p_MetadataSource := p_MetadataSource_61eeee32);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_59e97cdf UUID;
  p_IntegrationObjectID_59e97cdf UUID;
  p_Name_59e97cdf VARCHAR(255);
  p_DisplayName_59e97cdf VARCHAR(255);
  p_Description_59e97cdf TEXT;
  p_Category_59e97cdf VARCHAR(100);
  p_Type_59e97cdf VARCHAR(100);
  p_Length_59e97cdf INTEGER;
  p_Precision_59e97cdf INTEGER;
  p_Scale_59e97cdf INTEGER;
  p_AllowsNull_59e97cdf BOOLEAN;
  p_DefaultValue_59e97cdf VARCHAR(255);
  p_IsPrimaryKey_59e97cdf BOOLEAN;
  p_IsUniqueKey_59e97cdf BOOLEAN;
  p_IsReadOnly_59e97cdf BOOLEAN;
  p_IsRequired_59e97cdf BOOLEAN;
  p_RelatedIntegrationObjectID_59e97cdf UUID;
  p_RelatedIntegrationObjectFieldName_59e97cdf VARCHAR(255);
  p_Sequence_59e97cdf INTEGER;
  p_Configuration_59e97cdf TEXT;
  p_Status_59e97cdf VARCHAR(25);
  p_IsCustom_59e97cdf BOOLEAN;
  p_MetadataSource_59e97cdf VARCHAR(20);
BEGIN
  p_ID_59e97cdf := 'A5E73B14-D60C-49DD-ADD7-461E4E7FD569';
  p_IntegrationObjectID_59e97cdf := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_59e97cdf := 'groupIds';
  p_DisplayName_59e97cdf := 'Group IDs';
  p_Description_59e97cdf := 'Comma-separated assigned user group IDs.';
  p_Type_59e97cdf := 'TEXT';
  p_Length_59e97cdf := 1024;
  p_AllowsNull_59e97cdf := TRUE;
  p_IsPrimaryKey_59e97cdf := FALSE;
  p_IsUniqueKey_59e97cdf := FALSE;
  p_IsReadOnly_59e97cdf := TRUE;
  p_IsRequired_59e97cdf := FALSE;
  p_Sequence_59e97cdf := 7;
  p_Status_59e97cdf := 'Active';
  p_IsCustom_59e97cdf := FALSE;
  p_MetadataSource_59e97cdf := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_59e97cdf,
    'IntegrationObjectID', p_IntegrationObjectID_59e97cdf,
    'Name', p_Name_59e97cdf,
    'DisplayName', p_DisplayName_59e97cdf,
    'Description', p_Description_59e97cdf,
    'Category', p_Category_59e97cdf,
    'Type', p_Type_59e97cdf,
    'Length', p_Length_59e97cdf,
    'Precision', p_Precision_59e97cdf,
    'Scale', p_Scale_59e97cdf,
    'AllowsNull', p_AllowsNull_59e97cdf,
    'DefaultValue', p_DefaultValue_59e97cdf,
    'IsPrimaryKey', p_IsPrimaryKey_59e97cdf,
    'IsUniqueKey', p_IsUniqueKey_59e97cdf,
    'IsReadOnly', p_IsReadOnly_59e97cdf,
    'IsRequired', p_IsRequired_59e97cdf,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_59e97cdf,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_59e97cdf,
    'Sequence', p_Sequence_59e97cdf,
    'Configuration', p_Configuration_59e97cdf,
    'Status', p_Status_59e97cdf,
    'IsCustom', p_IsCustom_59e97cdf,
    'MetadataSource', p_MetadataSource_59e97cdf
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_59e97cdf, p_IntegrationObjectID := p_IntegrationObjectID_59e97cdf, p_Name := p_Name_59e97cdf, p_DisplayName := p_DisplayName_59e97cdf, p_Description := p_Description_59e97cdf, p_Category := p_Category_59e97cdf, p_Category_Clear := TRUE, p_Type := p_Type_59e97cdf, p_Length := p_Length_59e97cdf, p_Precision := p_Precision_59e97cdf, p_Precision_Clear := TRUE, p_Scale := p_Scale_59e97cdf, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_59e97cdf, p_DefaultValue := p_DefaultValue_59e97cdf, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_59e97cdf, p_IsUniqueKey := p_IsUniqueKey_59e97cdf, p_IsReadOnly := p_IsReadOnly_59e97cdf, p_IsRequired := p_IsRequired_59e97cdf, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_59e97cdf, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_59e97cdf, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_59e97cdf, p_Configuration := p_Configuration_59e97cdf, p_Configuration_Clear := TRUE, p_Status := p_Status_59e97cdf, p_IsCustom := p_IsCustom_59e97cdf, p_MetadataSource := p_MetadataSource_59e97cdf);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_0af8e0ac UUID;
  p_IntegrationObjectID_0af8e0ac UUID;
  p_Name_0af8e0ac VARCHAR(255);
  p_DisplayName_0af8e0ac VARCHAR(255);
  p_Description_0af8e0ac TEXT;
  p_Category_0af8e0ac VARCHAR(100);
  p_Type_0af8e0ac VARCHAR(100);
  p_Length_0af8e0ac INTEGER;
  p_Precision_0af8e0ac INTEGER;
  p_Scale_0af8e0ac INTEGER;
  p_AllowsNull_0af8e0ac BOOLEAN;
  p_DefaultValue_0af8e0ac VARCHAR(255);
  p_IsPrimaryKey_0af8e0ac BOOLEAN;
  p_IsUniqueKey_0af8e0ac BOOLEAN;
  p_IsReadOnly_0af8e0ac BOOLEAN;
  p_IsRequired_0af8e0ac BOOLEAN;
  p_RelatedIntegrationObjectID_0af8e0ac UUID;
  p_RelatedIntegrationObjectFieldName_0af8e0ac VARCHAR(255);
  p_Sequence_0af8e0ac INTEGER;
  p_Configuration_0af8e0ac TEXT;
  p_Status_0af8e0ac VARCHAR(25);
  p_IsCustom_0af8e0ac BOOLEAN;
  p_MetadataSource_0af8e0ac VARCHAR(20);
BEGIN
  p_ID_0af8e0ac := '2717B05C-A379-4E1E-820D-3A9210328B18';
  p_IntegrationObjectID_0af8e0ac := '2CD00694-C136-4402-B780-7E7796F15538';
  p_Name_0af8e0ac := 'enabled';
  p_DisplayName_0af8e0ac := 'Enabled';
  p_Description_0af8e0ac := 'Whether the user account is active.';
  p_Type_0af8e0ac := 'boolean';
  p_AllowsNull_0af8e0ac := TRUE;
  p_IsPrimaryKey_0af8e0ac := FALSE;
  p_IsUniqueKey_0af8e0ac := FALSE;
  p_IsReadOnly_0af8e0ac := TRUE;
  p_IsRequired_0af8e0ac := FALSE;
  p_Sequence_0af8e0ac := 8;
  p_Status_0af8e0ac := 'Active';
  p_IsCustom_0af8e0ac := FALSE;
  p_MetadataSource_0af8e0ac := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_0af8e0ac,
    'IntegrationObjectID', p_IntegrationObjectID_0af8e0ac,
    'Name', p_Name_0af8e0ac,
    'DisplayName', p_DisplayName_0af8e0ac,
    'Description', p_Description_0af8e0ac,
    'Category', p_Category_0af8e0ac,
    'Type', p_Type_0af8e0ac,
    'Length', p_Length_0af8e0ac,
    'Precision', p_Precision_0af8e0ac,
    'Scale', p_Scale_0af8e0ac,
    'AllowsNull', p_AllowsNull_0af8e0ac,
    'DefaultValue', p_DefaultValue_0af8e0ac,
    'IsPrimaryKey', p_IsPrimaryKey_0af8e0ac,
    'IsUniqueKey', p_IsUniqueKey_0af8e0ac,
    'IsReadOnly', p_IsReadOnly_0af8e0ac,
    'IsRequired', p_IsRequired_0af8e0ac,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_0af8e0ac,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_0af8e0ac,
    'Sequence', p_Sequence_0af8e0ac,
    'Configuration', p_Configuration_0af8e0ac,
    'Status', p_Status_0af8e0ac,
    'IsCustom', p_IsCustom_0af8e0ac,
    'MetadataSource', p_MetadataSource_0af8e0ac
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_0af8e0ac, p_IntegrationObjectID := p_IntegrationObjectID_0af8e0ac, p_Name := p_Name_0af8e0ac, p_DisplayName := p_DisplayName_0af8e0ac, p_Description := p_Description_0af8e0ac, p_Category := p_Category_0af8e0ac, p_Category_Clear := TRUE, p_Type := p_Type_0af8e0ac, p_Length := p_Length_0af8e0ac, p_Length_Clear := TRUE, p_Precision := p_Precision_0af8e0ac, p_Precision_Clear := TRUE, p_Scale := p_Scale_0af8e0ac, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_0af8e0ac, p_DefaultValue := p_DefaultValue_0af8e0ac, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_0af8e0ac, p_IsUniqueKey := p_IsUniqueKey_0af8e0ac, p_IsReadOnly := p_IsReadOnly_0af8e0ac, p_IsRequired := p_IsRequired_0af8e0ac, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_0af8e0ac, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_0af8e0ac, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_0af8e0ac, p_Configuration := p_Configuration_0af8e0ac, p_Configuration_Clear := TRUE, p_Status := p_Status_0af8e0ac, p_IsCustom := p_IsCustom_0af8e0ac, p_MetadataSource := p_MetadataSource_0af8e0ac);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_3ec1fd1a UUID;
  p_IntegrationObjectID_3ec1fd1a UUID;
  p_Name_3ec1fd1a VARCHAR(255);
  p_DisplayName_3ec1fd1a VARCHAR(255);
  p_Description_3ec1fd1a TEXT;
  p_Category_3ec1fd1a VARCHAR(100);
  p_Type_3ec1fd1a VARCHAR(100);
  p_Length_3ec1fd1a INTEGER;
  p_Precision_3ec1fd1a INTEGER;
  p_Scale_3ec1fd1a INTEGER;
  p_AllowsNull_3ec1fd1a BOOLEAN;
  p_DefaultValue_3ec1fd1a VARCHAR(255);
  p_IsPrimaryKey_3ec1fd1a BOOLEAN;
  p_IsUniqueKey_3ec1fd1a BOOLEAN;
  p_IsReadOnly_3ec1fd1a BOOLEAN;
  p_IsRequired_3ec1fd1a BOOLEAN;
  p_RelatedIntegrationObjectID_3ec1fd1a UUID;
  p_RelatedIntegrationObjectFieldName_3ec1fd1a VARCHAR(255);
  p_Sequence_3ec1fd1a INTEGER;
  p_Configuration_3ec1fd1a TEXT;
  p_Status_3ec1fd1a VARCHAR(25);
  p_IsCustom_3ec1fd1a BOOLEAN;
  p_MetadataSource_3ec1fd1a VARCHAR(20);
BEGIN
  p_ID_3ec1fd1a := '061A7797-A1CD-4EC6-A533-B43060FE029D';
  p_IntegrationObjectID_3ec1fd1a := '6DFCF332-90FD-4BB6-82AD-D315EFC50B28';
  p_Name_3ec1fd1a := 'id';
  p_DisplayName_3ec1fd1a := 'ID';
  p_Description_3ec1fd1a := 'Internal Adaptive sheet ID.';
  p_Type_3ec1fd1a := 'TEXT';
  p_Length_3ec1fd1a := 64;
  p_AllowsNull_3ec1fd1a := FALSE;
  p_IsPrimaryKey_3ec1fd1a := TRUE;
  p_IsUniqueKey_3ec1fd1a := TRUE;
  p_IsReadOnly_3ec1fd1a := TRUE;
  p_IsRequired_3ec1fd1a := TRUE;
  p_Sequence_3ec1fd1a := 1;
  p_Status_3ec1fd1a := 'Active';
  p_IsCustom_3ec1fd1a := FALSE;
  p_MetadataSource_3ec1fd1a := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_3ec1fd1a,
    'IntegrationObjectID', p_IntegrationObjectID_3ec1fd1a,
    'Name', p_Name_3ec1fd1a,
    'DisplayName', p_DisplayName_3ec1fd1a,
    'Description', p_Description_3ec1fd1a,
    'Category', p_Category_3ec1fd1a,
    'Type', p_Type_3ec1fd1a,
    'Length', p_Length_3ec1fd1a,
    'Precision', p_Precision_3ec1fd1a,
    'Scale', p_Scale_3ec1fd1a,
    'AllowsNull', p_AllowsNull_3ec1fd1a,
    'DefaultValue', p_DefaultValue_3ec1fd1a,
    'IsPrimaryKey', p_IsPrimaryKey_3ec1fd1a,
    'IsUniqueKey', p_IsUniqueKey_3ec1fd1a,
    'IsReadOnly', p_IsReadOnly_3ec1fd1a,
    'IsRequired', p_IsRequired_3ec1fd1a,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_3ec1fd1a,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_3ec1fd1a,
    'Sequence', p_Sequence_3ec1fd1a,
    'Configuration', p_Configuration_3ec1fd1a,
    'Status', p_Status_3ec1fd1a,
    'IsCustom', p_IsCustom_3ec1fd1a,
    'MetadataSource', p_MetadataSource_3ec1fd1a
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_3ec1fd1a, p_IntegrationObjectID := p_IntegrationObjectID_3ec1fd1a, p_Name := p_Name_3ec1fd1a, p_DisplayName := p_DisplayName_3ec1fd1a, p_Description := p_Description_3ec1fd1a, p_Category := p_Category_3ec1fd1a, p_Category_Clear := TRUE, p_Type := p_Type_3ec1fd1a, p_Length := p_Length_3ec1fd1a, p_Precision := p_Precision_3ec1fd1a, p_Precision_Clear := TRUE, p_Scale := p_Scale_3ec1fd1a, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_3ec1fd1a, p_DefaultValue := p_DefaultValue_3ec1fd1a, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_3ec1fd1a, p_IsUniqueKey := p_IsUniqueKey_3ec1fd1a, p_IsReadOnly := p_IsReadOnly_3ec1fd1a, p_IsRequired := p_IsRequired_3ec1fd1a, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_3ec1fd1a, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_3ec1fd1a, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_3ec1fd1a, p_Configuration := p_Configuration_3ec1fd1a, p_Configuration_Clear := TRUE, p_Status := p_Status_3ec1fd1a, p_IsCustom := p_IsCustom_3ec1fd1a, p_MetadataSource := p_MetadataSource_3ec1fd1a);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_ce2c7329 UUID;
  p_IntegrationObjectID_ce2c7329 UUID;
  p_Name_ce2c7329 VARCHAR(255);
  p_DisplayName_ce2c7329 VARCHAR(255);
  p_Description_ce2c7329 TEXT;
  p_Category_ce2c7329 VARCHAR(100);
  p_Type_ce2c7329 VARCHAR(100);
  p_Length_ce2c7329 INTEGER;
  p_Precision_ce2c7329 INTEGER;
  p_Scale_ce2c7329 INTEGER;
  p_AllowsNull_ce2c7329 BOOLEAN;
  p_DefaultValue_ce2c7329 VARCHAR(255);
  p_IsPrimaryKey_ce2c7329 BOOLEAN;
  p_IsUniqueKey_ce2c7329 BOOLEAN;
  p_IsReadOnly_ce2c7329 BOOLEAN;
  p_IsRequired_ce2c7329 BOOLEAN;
  p_RelatedIntegrationObjectID_ce2c7329 UUID;
  p_RelatedIntegrationObjectFieldName_ce2c7329 VARCHAR(255);
  p_Sequence_ce2c7329 INTEGER;
  p_Configuration_ce2c7329 TEXT;
  p_Status_ce2c7329 VARCHAR(25);
  p_IsCustom_ce2c7329 BOOLEAN;
  p_MetadataSource_ce2c7329 VARCHAR(20);
BEGIN
  p_ID_ce2c7329 := 'C1BA05F3-ED71-4295-BA65-EE8B6B52524F';
  p_IntegrationObjectID_ce2c7329 := '6DFCF332-90FD-4BB6-82AD-D315EFC50B28';
  p_Name_ce2c7329 := 'name';
  p_DisplayName_ce2c7329 := 'Name';
  p_Description_ce2c7329 := 'Sheet display name.';
  p_Type_ce2c7329 := 'TEXT';
  p_Length_ce2c7329 := 255;
  p_AllowsNull_ce2c7329 := TRUE;
  p_IsPrimaryKey_ce2c7329 := FALSE;
  p_IsUniqueKey_ce2c7329 := FALSE;
  p_IsReadOnly_ce2c7329 := TRUE;
  p_IsRequired_ce2c7329 := FALSE;
  p_Sequence_ce2c7329 := 2;
  p_Status_ce2c7329 := 'Active';
  p_IsCustom_ce2c7329 := FALSE;
  p_MetadataSource_ce2c7329 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_ce2c7329,
    'IntegrationObjectID', p_IntegrationObjectID_ce2c7329,
    'Name', p_Name_ce2c7329,
    'DisplayName', p_DisplayName_ce2c7329,
    'Description', p_Description_ce2c7329,
    'Category', p_Category_ce2c7329,
    'Type', p_Type_ce2c7329,
    'Length', p_Length_ce2c7329,
    'Precision', p_Precision_ce2c7329,
    'Scale', p_Scale_ce2c7329,
    'AllowsNull', p_AllowsNull_ce2c7329,
    'DefaultValue', p_DefaultValue_ce2c7329,
    'IsPrimaryKey', p_IsPrimaryKey_ce2c7329,
    'IsUniqueKey', p_IsUniqueKey_ce2c7329,
    'IsReadOnly', p_IsReadOnly_ce2c7329,
    'IsRequired', p_IsRequired_ce2c7329,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_ce2c7329,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_ce2c7329,
    'Sequence', p_Sequence_ce2c7329,
    'Configuration', p_Configuration_ce2c7329,
    'Status', p_Status_ce2c7329,
    'IsCustom', p_IsCustom_ce2c7329,
    'MetadataSource', p_MetadataSource_ce2c7329
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_ce2c7329, p_IntegrationObjectID := p_IntegrationObjectID_ce2c7329, p_Name := p_Name_ce2c7329, p_DisplayName := p_DisplayName_ce2c7329, p_Description := p_Description_ce2c7329, p_Category := p_Category_ce2c7329, p_Category_Clear := TRUE, p_Type := p_Type_ce2c7329, p_Length := p_Length_ce2c7329, p_Precision := p_Precision_ce2c7329, p_Precision_Clear := TRUE, p_Scale := p_Scale_ce2c7329, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_ce2c7329, p_DefaultValue := p_DefaultValue_ce2c7329, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_ce2c7329, p_IsUniqueKey := p_IsUniqueKey_ce2c7329, p_IsReadOnly := p_IsReadOnly_ce2c7329, p_IsRequired := p_IsRequired_ce2c7329, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_ce2c7329, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_ce2c7329, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_ce2c7329, p_Configuration := p_Configuration_ce2c7329, p_Configuration_Clear := TRUE, p_Status := p_Status_ce2c7329, p_IsCustom := p_IsCustom_ce2c7329, p_MetadataSource := p_MetadataSource_ce2c7329);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_dc127650 UUID;
  p_IntegrationObjectID_dc127650 UUID;
  p_Name_dc127650 VARCHAR(255);
  p_DisplayName_dc127650 VARCHAR(255);
  p_Description_dc127650 TEXT;
  p_Category_dc127650 VARCHAR(100);
  p_Type_dc127650 VARCHAR(100);
  p_Length_dc127650 INTEGER;
  p_Precision_dc127650 INTEGER;
  p_Scale_dc127650 INTEGER;
  p_AllowsNull_dc127650 BOOLEAN;
  p_DefaultValue_dc127650 VARCHAR(255);
  p_IsPrimaryKey_dc127650 BOOLEAN;
  p_IsUniqueKey_dc127650 BOOLEAN;
  p_IsReadOnly_dc127650 BOOLEAN;
  p_IsRequired_dc127650 BOOLEAN;
  p_RelatedIntegrationObjectID_dc127650 UUID;
  p_RelatedIntegrationObjectFieldName_dc127650 VARCHAR(255);
  p_Sequence_dc127650 INTEGER;
  p_Configuration_dc127650 TEXT;
  p_Status_dc127650 VARCHAR(25);
  p_IsCustom_dc127650 BOOLEAN;
  p_MetadataSource_dc127650 VARCHAR(20);
BEGIN
  p_ID_dc127650 := 'EB775FE9-3223-40D2-A6C3-B569DE71DC19';
  p_IntegrationObjectID_dc127650 := '6DFCF332-90FD-4BB6-82AD-D315EFC50B28';
  p_Name_dc127650 := 'type';
  p_DisplayName_dc127650 := 'Type';
  p_Description_dc127650 := 'Sheet type (STANDARD, CUBE, MODELED, or HTML).';
  p_Type_dc127650 := 'TEXT';
  p_Length_dc127650 := 64;
  p_AllowsNull_dc127650 := TRUE;
  p_IsPrimaryKey_dc127650 := FALSE;
  p_IsUniqueKey_dc127650 := FALSE;
  p_IsReadOnly_dc127650 := TRUE;
  p_IsRequired_dc127650 := FALSE;
  p_Sequence_dc127650 := 3;
  p_Status_dc127650 := 'Active';
  p_IsCustom_dc127650 := FALSE;
  p_MetadataSource_dc127650 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_dc127650,
    'IntegrationObjectID', p_IntegrationObjectID_dc127650,
    'Name', p_Name_dc127650,
    'DisplayName', p_DisplayName_dc127650,
    'Description', p_Description_dc127650,
    'Category', p_Category_dc127650,
    'Type', p_Type_dc127650,
    'Length', p_Length_dc127650,
    'Precision', p_Precision_dc127650,
    'Scale', p_Scale_dc127650,
    'AllowsNull', p_AllowsNull_dc127650,
    'DefaultValue', p_DefaultValue_dc127650,
    'IsPrimaryKey', p_IsPrimaryKey_dc127650,
    'IsUniqueKey', p_IsUniqueKey_dc127650,
    'IsReadOnly', p_IsReadOnly_dc127650,
    'IsRequired', p_IsRequired_dc127650,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_dc127650,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_dc127650,
    'Sequence', p_Sequence_dc127650,
    'Configuration', p_Configuration_dc127650,
    'Status', p_Status_dc127650,
    'IsCustom', p_IsCustom_dc127650,
    'MetadataSource', p_MetadataSource_dc127650
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_dc127650, p_IntegrationObjectID := p_IntegrationObjectID_dc127650, p_Name := p_Name_dc127650, p_DisplayName := p_DisplayName_dc127650, p_Description := p_Description_dc127650, p_Category := p_Category_dc127650, p_Category_Clear := TRUE, p_Type := p_Type_dc127650, p_Length := p_Length_dc127650, p_Precision := p_Precision_dc127650, p_Precision_Clear := TRUE, p_Scale := p_Scale_dc127650, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_dc127650, p_DefaultValue := p_DefaultValue_dc127650, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_dc127650, p_IsUniqueKey := p_IsUniqueKey_dc127650, p_IsReadOnly := p_IsReadOnly_dc127650, p_IsRequired := p_IsRequired_dc127650, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_dc127650, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_dc127650, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_dc127650, p_Configuration := p_Configuration_dc127650, p_Configuration_Clear := TRUE, p_Status := p_Status_dc127650, p_IsCustom := p_IsCustom_dc127650, p_MetadataSource := p_MetadataSource_dc127650);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_e4dd3f50 UUID;
  p_IntegrationObjectID_e4dd3f50 UUID;
  p_Name_e4dd3f50 VARCHAR(255);
  p_DisplayName_e4dd3f50 VARCHAR(255);
  p_Description_e4dd3f50 TEXT;
  p_Category_e4dd3f50 VARCHAR(100);
  p_Type_e4dd3f50 VARCHAR(100);
  p_Length_e4dd3f50 INTEGER;
  p_Precision_e4dd3f50 INTEGER;
  p_Scale_e4dd3f50 INTEGER;
  p_AllowsNull_e4dd3f50 BOOLEAN;
  p_DefaultValue_e4dd3f50 VARCHAR(255);
  p_IsPrimaryKey_e4dd3f50 BOOLEAN;
  p_IsUniqueKey_e4dd3f50 BOOLEAN;
  p_IsReadOnly_e4dd3f50 BOOLEAN;
  p_IsRequired_e4dd3f50 BOOLEAN;
  p_RelatedIntegrationObjectID_e4dd3f50 UUID;
  p_RelatedIntegrationObjectFieldName_e4dd3f50 VARCHAR(255);
  p_Sequence_e4dd3f50 INTEGER;
  p_Configuration_e4dd3f50 TEXT;
  p_Status_e4dd3f50 VARCHAR(25);
  p_IsCustom_e4dd3f50 BOOLEAN;
  p_MetadataSource_e4dd3f50 VARCHAR(20);
BEGIN
  p_ID_e4dd3f50 := '7F7A4126-10C0-4203-B379-FDB6668F2287';
  p_IntegrationObjectID_e4dd3f50 := '6DFCF332-90FD-4BB6-82AD-D315EFC50B28';
  p_Name_e4dd3f50 := 'description';
  p_DisplayName_e4dd3f50 := 'Description';
  p_Description_e4dd3f50 := 'Sheet description text.';
  p_Type_e4dd3f50 := 'TEXT';
  p_Length_e4dd3f50 := 4000;
  p_AllowsNull_e4dd3f50 := TRUE;
  p_IsPrimaryKey_e4dd3f50 := FALSE;
  p_IsUniqueKey_e4dd3f50 := FALSE;
  p_IsReadOnly_e4dd3f50 := TRUE;
  p_IsRequired_e4dd3f50 := FALSE;
  p_Sequence_e4dd3f50 := 4;
  p_Status_e4dd3f50 := 'Active';
  p_IsCustom_e4dd3f50 := FALSE;
  p_MetadataSource_e4dd3f50 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_e4dd3f50,
    'IntegrationObjectID', p_IntegrationObjectID_e4dd3f50,
    'Name', p_Name_e4dd3f50,
    'DisplayName', p_DisplayName_e4dd3f50,
    'Description', p_Description_e4dd3f50,
    'Category', p_Category_e4dd3f50,
    'Type', p_Type_e4dd3f50,
    'Length', p_Length_e4dd3f50,
    'Precision', p_Precision_e4dd3f50,
    'Scale', p_Scale_e4dd3f50,
    'AllowsNull', p_AllowsNull_e4dd3f50,
    'DefaultValue', p_DefaultValue_e4dd3f50,
    'IsPrimaryKey', p_IsPrimaryKey_e4dd3f50,
    'IsUniqueKey', p_IsUniqueKey_e4dd3f50,
    'IsReadOnly', p_IsReadOnly_e4dd3f50,
    'IsRequired', p_IsRequired_e4dd3f50,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_e4dd3f50,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_e4dd3f50,
    'Sequence', p_Sequence_e4dd3f50,
    'Configuration', p_Configuration_e4dd3f50,
    'Status', p_Status_e4dd3f50,
    'IsCustom', p_IsCustom_e4dd3f50,
    'MetadataSource', p_MetadataSource_e4dd3f50
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_e4dd3f50, p_IntegrationObjectID := p_IntegrationObjectID_e4dd3f50, p_Name := p_Name_e4dd3f50, p_DisplayName := p_DisplayName_e4dd3f50, p_Description := p_Description_e4dd3f50, p_Category := p_Category_e4dd3f50, p_Category_Clear := TRUE, p_Type := p_Type_e4dd3f50, p_Length := p_Length_e4dd3f50, p_Precision := p_Precision_e4dd3f50, p_Precision_Clear := TRUE, p_Scale := p_Scale_e4dd3f50, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_e4dd3f50, p_DefaultValue := p_DefaultValue_e4dd3f50, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_e4dd3f50, p_IsUniqueKey := p_IsUniqueKey_e4dd3f50, p_IsReadOnly := p_IsReadOnly_e4dd3f50, p_IsRequired := p_IsRequired_e4dd3f50, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_e4dd3f50, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_e4dd3f50, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_e4dd3f50, p_Configuration := p_Configuration_e4dd3f50, p_Configuration_Clear := TRUE, p_Status := p_Status_e4dd3f50, p_IsCustom := p_IsCustom_e4dd3f50, p_MetadataSource := p_MetadataSource_e4dd3f50);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_0725d20a UUID;
  p_IntegrationObjectID_0725d20a UUID;
  p_Name_0725d20a VARCHAR(255);
  p_DisplayName_0725d20a VARCHAR(255);
  p_Description_0725d20a TEXT;
  p_Category_0725d20a VARCHAR(100);
  p_Type_0725d20a VARCHAR(100);
  p_Length_0725d20a INTEGER;
  p_Precision_0725d20a INTEGER;
  p_Scale_0725d20a INTEGER;
  p_AllowsNull_0725d20a BOOLEAN;
  p_DefaultValue_0725d20a VARCHAR(255);
  p_IsPrimaryKey_0725d20a BOOLEAN;
  p_IsUniqueKey_0725d20a BOOLEAN;
  p_IsReadOnly_0725d20a BOOLEAN;
  p_IsRequired_0725d20a BOOLEAN;
  p_RelatedIntegrationObjectID_0725d20a UUID;
  p_RelatedIntegrationObjectFieldName_0725d20a VARCHAR(255);
  p_Sequence_0725d20a INTEGER;
  p_Configuration_0725d20a TEXT;
  p_Status_0725d20a VARCHAR(25);
  p_IsCustom_0725d20a BOOLEAN;
  p_MetadataSource_0725d20a VARCHAR(20);
BEGIN
  p_ID_0725d20a := '97F79A05-A1FF-47C4-A519-B7C70E503B65';
  p_IntegrationObjectID_0725d20a := 'FACA78F6-2ECD-404B-8161-9534D4A24676';
  p_Name_0725d20a := 'id';
  p_DisplayName_0725d20a := 'ID';
  p_Description_0725d20a := 'Internal transaction definition ID or name.';
  p_Type_0725d20a := 'TEXT';
  p_Length_0725d20a := 128;
  p_AllowsNull_0725d20a := FALSE;
  p_IsPrimaryKey_0725d20a := TRUE;
  p_IsUniqueKey_0725d20a := TRUE;
  p_IsReadOnly_0725d20a := TRUE;
  p_IsRequired_0725d20a := TRUE;
  p_Sequence_0725d20a := 1;
  p_Status_0725d20a := 'Active';
  p_IsCustom_0725d20a := FALSE;
  p_MetadataSource_0725d20a := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_0725d20a,
    'IntegrationObjectID', p_IntegrationObjectID_0725d20a,
    'Name', p_Name_0725d20a,
    'DisplayName', p_DisplayName_0725d20a,
    'Description', p_Description_0725d20a,
    'Category', p_Category_0725d20a,
    'Type', p_Type_0725d20a,
    'Length', p_Length_0725d20a,
    'Precision', p_Precision_0725d20a,
    'Scale', p_Scale_0725d20a,
    'AllowsNull', p_AllowsNull_0725d20a,
    'DefaultValue', p_DefaultValue_0725d20a,
    'IsPrimaryKey', p_IsPrimaryKey_0725d20a,
    'IsUniqueKey', p_IsUniqueKey_0725d20a,
    'IsReadOnly', p_IsReadOnly_0725d20a,
    'IsRequired', p_IsRequired_0725d20a,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_0725d20a,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_0725d20a,
    'Sequence', p_Sequence_0725d20a,
    'Configuration', p_Configuration_0725d20a,
    'Status', p_Status_0725d20a,
    'IsCustom', p_IsCustom_0725d20a,
    'MetadataSource', p_MetadataSource_0725d20a
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_0725d20a, p_IntegrationObjectID := p_IntegrationObjectID_0725d20a, p_Name := p_Name_0725d20a, p_DisplayName := p_DisplayName_0725d20a, p_Description := p_Description_0725d20a, p_Category := p_Category_0725d20a, p_Category_Clear := TRUE, p_Type := p_Type_0725d20a, p_Length := p_Length_0725d20a, p_Precision := p_Precision_0725d20a, p_Precision_Clear := TRUE, p_Scale := p_Scale_0725d20a, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_0725d20a, p_DefaultValue := p_DefaultValue_0725d20a, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_0725d20a, p_IsUniqueKey := p_IsUniqueKey_0725d20a, p_IsReadOnly := p_IsReadOnly_0725d20a, p_IsRequired := p_IsRequired_0725d20a, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_0725d20a, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_0725d20a, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_0725d20a, p_Configuration := p_Configuration_0725d20a, p_Configuration_Clear := TRUE, p_Status := p_Status_0725d20a, p_IsCustom := p_IsCustom_0725d20a, p_MetadataSource := p_MetadataSource_0725d20a);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_67e20d05 UUID;
  p_IntegrationObjectID_67e20d05 UUID;
  p_Name_67e20d05 VARCHAR(255);
  p_DisplayName_67e20d05 VARCHAR(255);
  p_Description_67e20d05 TEXT;
  p_Category_67e20d05 VARCHAR(100);
  p_Type_67e20d05 VARCHAR(100);
  p_Length_67e20d05 INTEGER;
  p_Precision_67e20d05 INTEGER;
  p_Scale_67e20d05 INTEGER;
  p_AllowsNull_67e20d05 BOOLEAN;
  p_DefaultValue_67e20d05 VARCHAR(255);
  p_IsPrimaryKey_67e20d05 BOOLEAN;
  p_IsUniqueKey_67e20d05 BOOLEAN;
  p_IsReadOnly_67e20d05 BOOLEAN;
  p_IsRequired_67e20d05 BOOLEAN;
  p_RelatedIntegrationObjectID_67e20d05 UUID;
  p_RelatedIntegrationObjectFieldName_67e20d05 VARCHAR(255);
  p_Sequence_67e20d05 INTEGER;
  p_Configuration_67e20d05 TEXT;
  p_Status_67e20d05 VARCHAR(25);
  p_IsCustom_67e20d05 BOOLEAN;
  p_MetadataSource_67e20d05 VARCHAR(20);
BEGIN
  p_ID_67e20d05 := 'DBD73075-CC44-4E7D-B924-EA2A1987D8F3';
  p_IntegrationObjectID_67e20d05 := 'FACA78F6-2ECD-404B-8161-9534D4A24676';
  p_Name_67e20d05 := 'name';
  p_DisplayName_67e20d05 := 'Name';
  p_Description_67e20d05 := 'Transaction definition name.';
  p_Type_67e20d05 := 'TEXT';
  p_Length_67e20d05 := 255;
  p_AllowsNull_67e20d05 := TRUE;
  p_IsPrimaryKey_67e20d05 := FALSE;
  p_IsUniqueKey_67e20d05 := FALSE;
  p_IsReadOnly_67e20d05 := TRUE;
  p_IsRequired_67e20d05 := FALSE;
  p_Sequence_67e20d05 := 2;
  p_Status_67e20d05 := 'Active';
  p_IsCustom_67e20d05 := FALSE;
  p_MetadataSource_67e20d05 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_67e20d05,
    'IntegrationObjectID', p_IntegrationObjectID_67e20d05,
    'Name', p_Name_67e20d05,
    'DisplayName', p_DisplayName_67e20d05,
    'Description', p_Description_67e20d05,
    'Category', p_Category_67e20d05,
    'Type', p_Type_67e20d05,
    'Length', p_Length_67e20d05,
    'Precision', p_Precision_67e20d05,
    'Scale', p_Scale_67e20d05,
    'AllowsNull', p_AllowsNull_67e20d05,
    'DefaultValue', p_DefaultValue_67e20d05,
    'IsPrimaryKey', p_IsPrimaryKey_67e20d05,
    'IsUniqueKey', p_IsUniqueKey_67e20d05,
    'IsReadOnly', p_IsReadOnly_67e20d05,
    'IsRequired', p_IsRequired_67e20d05,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_67e20d05,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_67e20d05,
    'Sequence', p_Sequence_67e20d05,
    'Configuration', p_Configuration_67e20d05,
    'Status', p_Status_67e20d05,
    'IsCustom', p_IsCustom_67e20d05,
    'MetadataSource', p_MetadataSource_67e20d05
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_67e20d05, p_IntegrationObjectID := p_IntegrationObjectID_67e20d05, p_Name := p_Name_67e20d05, p_DisplayName := p_DisplayName_67e20d05, p_Description := p_Description_67e20d05, p_Category := p_Category_67e20d05, p_Category_Clear := TRUE, p_Type := p_Type_67e20d05, p_Length := p_Length_67e20d05, p_Precision := p_Precision_67e20d05, p_Precision_Clear := TRUE, p_Scale := p_Scale_67e20d05, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_67e20d05, p_DefaultValue := p_DefaultValue_67e20d05, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_67e20d05, p_IsUniqueKey := p_IsUniqueKey_67e20d05, p_IsReadOnly := p_IsReadOnly_67e20d05, p_IsRequired := p_IsRequired_67e20d05, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_67e20d05, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_67e20d05, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_67e20d05, p_Configuration := p_Configuration_67e20d05, p_Configuration_Clear := TRUE, p_Status := p_Status_67e20d05, p_IsCustom := p_IsCustom_67e20d05, p_MetadataSource := p_MetadataSource_67e20d05);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_f1f5dfdd UUID;
  p_IntegrationObjectID_f1f5dfdd UUID;
  p_Name_f1f5dfdd VARCHAR(255);
  p_DisplayName_f1f5dfdd VARCHAR(255);
  p_Description_f1f5dfdd TEXT;
  p_Category_f1f5dfdd VARCHAR(100);
  p_Type_f1f5dfdd VARCHAR(100);
  p_Length_f1f5dfdd INTEGER;
  p_Precision_f1f5dfdd INTEGER;
  p_Scale_f1f5dfdd INTEGER;
  p_AllowsNull_f1f5dfdd BOOLEAN;
  p_DefaultValue_f1f5dfdd VARCHAR(255);
  p_IsPrimaryKey_f1f5dfdd BOOLEAN;
  p_IsUniqueKey_f1f5dfdd BOOLEAN;
  p_IsReadOnly_f1f5dfdd BOOLEAN;
  p_IsRequired_f1f5dfdd BOOLEAN;
  p_RelatedIntegrationObjectID_f1f5dfdd UUID;
  p_RelatedIntegrationObjectFieldName_f1f5dfdd VARCHAR(255);
  p_Sequence_f1f5dfdd INTEGER;
  p_Configuration_f1f5dfdd TEXT;
  p_Status_f1f5dfdd VARCHAR(25);
  p_IsCustom_f1f5dfdd BOOLEAN;
  p_MetadataSource_f1f5dfdd VARCHAR(20);
BEGIN
  p_ID_f1f5dfdd := 'DF4CF648-0EDB-4734-B139-85098F9976CE';
  p_IntegrationObjectID_f1f5dfdd := 'FACA78F6-2ECD-404B-8161-9534D4A24676';
  p_Name_f1f5dfdd := 'code';
  p_DisplayName_f1f5dfdd := 'Code';
  p_Description_f1f5dfdd := 'Transaction definition code.';
  p_Type_f1f5dfdd := 'TEXT';
  p_Length_f1f5dfdd := 128;
  p_AllowsNull_f1f5dfdd := TRUE;
  p_IsPrimaryKey_f1f5dfdd := FALSE;
  p_IsUniqueKey_f1f5dfdd := FALSE;
  p_IsReadOnly_f1f5dfdd := TRUE;
  p_IsRequired_f1f5dfdd := FALSE;
  p_Sequence_f1f5dfdd := 3;
  p_Status_f1f5dfdd := 'Active';
  p_IsCustom_f1f5dfdd := FALSE;
  p_MetadataSource_f1f5dfdd := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_f1f5dfdd,
    'IntegrationObjectID', p_IntegrationObjectID_f1f5dfdd,
    'Name', p_Name_f1f5dfdd,
    'DisplayName', p_DisplayName_f1f5dfdd,
    'Description', p_Description_f1f5dfdd,
    'Category', p_Category_f1f5dfdd,
    'Type', p_Type_f1f5dfdd,
    'Length', p_Length_f1f5dfdd,
    'Precision', p_Precision_f1f5dfdd,
    'Scale', p_Scale_f1f5dfdd,
    'AllowsNull', p_AllowsNull_f1f5dfdd,
    'DefaultValue', p_DefaultValue_f1f5dfdd,
    'IsPrimaryKey', p_IsPrimaryKey_f1f5dfdd,
    'IsUniqueKey', p_IsUniqueKey_f1f5dfdd,
    'IsReadOnly', p_IsReadOnly_f1f5dfdd,
    'IsRequired', p_IsRequired_f1f5dfdd,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_f1f5dfdd,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_f1f5dfdd,
    'Sequence', p_Sequence_f1f5dfdd,
    'Configuration', p_Configuration_f1f5dfdd,
    'Status', p_Status_f1f5dfdd,
    'IsCustom', p_IsCustom_f1f5dfdd,
    'MetadataSource', p_MetadataSource_f1f5dfdd
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_f1f5dfdd, p_IntegrationObjectID := p_IntegrationObjectID_f1f5dfdd, p_Name := p_Name_f1f5dfdd, p_DisplayName := p_DisplayName_f1f5dfdd, p_Description := p_Description_f1f5dfdd, p_Category := p_Category_f1f5dfdd, p_Category_Clear := TRUE, p_Type := p_Type_f1f5dfdd, p_Length := p_Length_f1f5dfdd, p_Precision := p_Precision_f1f5dfdd, p_Precision_Clear := TRUE, p_Scale := p_Scale_f1f5dfdd, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_f1f5dfdd, p_DefaultValue := p_DefaultValue_f1f5dfdd, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_f1f5dfdd, p_IsUniqueKey := p_IsUniqueKey_f1f5dfdd, p_IsReadOnly := p_IsReadOnly_f1f5dfdd, p_IsRequired := p_IsRequired_f1f5dfdd, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_f1f5dfdd, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_f1f5dfdd, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_f1f5dfdd, p_Configuration := p_Configuration_f1f5dfdd, p_Configuration_Clear := TRUE, p_Status := p_Status_f1f5dfdd, p_IsCustom := p_IsCustom_f1f5dfdd, p_MetadataSource := p_MetadataSource_f1f5dfdd);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_215046b3 UUID;
  p_IntegrationObjectID_215046b3 UUID;
  p_Name_215046b3 VARCHAR(255);
  p_DisplayName_215046b3 VARCHAR(255);
  p_Description_215046b3 TEXT;
  p_Category_215046b3 VARCHAR(100);
  p_Type_215046b3 VARCHAR(100);
  p_Length_215046b3 INTEGER;
  p_Precision_215046b3 INTEGER;
  p_Scale_215046b3 INTEGER;
  p_AllowsNull_215046b3 BOOLEAN;
  p_DefaultValue_215046b3 VARCHAR(255);
  p_IsPrimaryKey_215046b3 BOOLEAN;
  p_IsUniqueKey_215046b3 BOOLEAN;
  p_IsReadOnly_215046b3 BOOLEAN;
  p_IsRequired_215046b3 BOOLEAN;
  p_RelatedIntegrationObjectID_215046b3 UUID;
  p_RelatedIntegrationObjectFieldName_215046b3 VARCHAR(255);
  p_Sequence_215046b3 INTEGER;
  p_Configuration_215046b3 TEXT;
  p_Status_215046b3 VARCHAR(25);
  p_IsCustom_215046b3 BOOLEAN;
  p_MetadataSource_215046b3 VARCHAR(20);
BEGIN
  p_ID_215046b3 := '7D8FBA15-BAEC-47FD-BAAD-FBB77A53CF02';
  p_IntegrationObjectID_215046b3 := 'FACA78F6-2ECD-404B-8161-9534D4A24676';
  p_Name_215046b3 := 'description';
  p_DisplayName_215046b3 := 'Description';
  p_Description_215046b3 := 'Transaction definition description.';
  p_Type_215046b3 := 'TEXT';
  p_Length_215046b3 := 4000;
  p_AllowsNull_215046b3 := TRUE;
  p_IsPrimaryKey_215046b3 := FALSE;
  p_IsUniqueKey_215046b3 := FALSE;
  p_IsReadOnly_215046b3 := TRUE;
  p_IsRequired_215046b3 := FALSE;
  p_Sequence_215046b3 := 4;
  p_Status_215046b3 := 'Active';
  p_IsCustom_215046b3 := FALSE;
  p_MetadataSource_215046b3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_215046b3,
    'IntegrationObjectID', p_IntegrationObjectID_215046b3,
    'Name', p_Name_215046b3,
    'DisplayName', p_DisplayName_215046b3,
    'Description', p_Description_215046b3,
    'Category', p_Category_215046b3,
    'Type', p_Type_215046b3,
    'Length', p_Length_215046b3,
    'Precision', p_Precision_215046b3,
    'Scale', p_Scale_215046b3,
    'AllowsNull', p_AllowsNull_215046b3,
    'DefaultValue', p_DefaultValue_215046b3,
    'IsPrimaryKey', p_IsPrimaryKey_215046b3,
    'IsUniqueKey', p_IsUniqueKey_215046b3,
    'IsReadOnly', p_IsReadOnly_215046b3,
    'IsRequired', p_IsRequired_215046b3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_215046b3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_215046b3,
    'Sequence', p_Sequence_215046b3,
    'Configuration', p_Configuration_215046b3,
    'Status', p_Status_215046b3,
    'IsCustom', p_IsCustom_215046b3,
    'MetadataSource', p_MetadataSource_215046b3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_215046b3, p_IntegrationObjectID := p_IntegrationObjectID_215046b3, p_Name := p_Name_215046b3, p_DisplayName := p_DisplayName_215046b3, p_Description := p_Description_215046b3, p_Category := p_Category_215046b3, p_Category_Clear := TRUE, p_Type := p_Type_215046b3, p_Length := p_Length_215046b3, p_Precision := p_Precision_215046b3, p_Precision_Clear := TRUE, p_Scale := p_Scale_215046b3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_215046b3, p_DefaultValue := p_DefaultValue_215046b3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_215046b3, p_IsUniqueKey := p_IsUniqueKey_215046b3, p_IsReadOnly := p_IsReadOnly_215046b3, p_IsRequired := p_IsRequired_215046b3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_215046b3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_215046b3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_215046b3, p_Configuration := p_Configuration_215046b3, p_Configuration_Clear := TRUE, p_Status := p_Status_215046b3, p_IsCustom := p_IsCustom_215046b3, p_MetadataSource := p_MetadataSource_215046b3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_ee682ebc UUID;
  p_IntegrationObjectID_ee682ebc UUID;
  p_Name_ee682ebc VARCHAR(255);
  p_DisplayName_ee682ebc VARCHAR(255);
  p_Description_ee682ebc TEXT;
  p_Category_ee682ebc VARCHAR(100);
  p_Type_ee682ebc VARCHAR(100);
  p_Length_ee682ebc INTEGER;
  p_Precision_ee682ebc INTEGER;
  p_Scale_ee682ebc INTEGER;
  p_AllowsNull_ee682ebc BOOLEAN;
  p_DefaultValue_ee682ebc VARCHAR(255);
  p_IsPrimaryKey_ee682ebc BOOLEAN;
  p_IsUniqueKey_ee682ebc BOOLEAN;
  p_IsReadOnly_ee682ebc BOOLEAN;
  p_IsRequired_ee682ebc BOOLEAN;
  p_RelatedIntegrationObjectID_ee682ebc UUID;
  p_RelatedIntegrationObjectFieldName_ee682ebc VARCHAR(255);
  p_Sequence_ee682ebc INTEGER;
  p_Configuration_ee682ebc TEXT;
  p_Status_ee682ebc VARCHAR(25);
  p_IsCustom_ee682ebc BOOLEAN;
  p_MetadataSource_ee682ebc VARCHAR(20);
BEGIN
  p_ID_ee682ebc := 'DF8345A2-BE0A-43E2-99A5-C244F5FBF9D9';
  p_IntegrationObjectID_ee682ebc := 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F';
  p_Name_ee682ebc := 'RowKey';
  p_DisplayName_ee682ebc := 'Row Key';
  p_Description_ee682ebc := 'Deterministic composite key (Version|Account Code|Level Name|dimensions).';
  p_Type_ee682ebc := 'TEXT';
  p_Length_ee682ebc := 700;
  p_AllowsNull_ee682ebc := FALSE;
  p_IsPrimaryKey_ee682ebc := TRUE;
  p_IsUniqueKey_ee682ebc := TRUE;
  p_IsReadOnly_ee682ebc := TRUE;
  p_IsRequired_ee682ebc := TRUE;
  p_Sequence_ee682ebc := 1;
  p_Status_ee682ebc := 'Active';
  p_IsCustom_ee682ebc := FALSE;
  p_MetadataSource_ee682ebc := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_ee682ebc,
    'IntegrationObjectID', p_IntegrationObjectID_ee682ebc,
    'Name', p_Name_ee682ebc,
    'DisplayName', p_DisplayName_ee682ebc,
    'Description', p_Description_ee682ebc,
    'Category', p_Category_ee682ebc,
    'Type', p_Type_ee682ebc,
    'Length', p_Length_ee682ebc,
    'Precision', p_Precision_ee682ebc,
    'Scale', p_Scale_ee682ebc,
    'AllowsNull', p_AllowsNull_ee682ebc,
    'DefaultValue', p_DefaultValue_ee682ebc,
    'IsPrimaryKey', p_IsPrimaryKey_ee682ebc,
    'IsUniqueKey', p_IsUniqueKey_ee682ebc,
    'IsReadOnly', p_IsReadOnly_ee682ebc,
    'IsRequired', p_IsRequired_ee682ebc,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_ee682ebc,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_ee682ebc,
    'Sequence', p_Sequence_ee682ebc,
    'Configuration', p_Configuration_ee682ebc,
    'Status', p_Status_ee682ebc,
    'IsCustom', p_IsCustom_ee682ebc,
    'MetadataSource', p_MetadataSource_ee682ebc
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_ee682ebc, p_IntegrationObjectID := p_IntegrationObjectID_ee682ebc, p_Name := p_Name_ee682ebc, p_DisplayName := p_DisplayName_ee682ebc, p_Description := p_Description_ee682ebc, p_Category := p_Category_ee682ebc, p_Category_Clear := TRUE, p_Type := p_Type_ee682ebc, p_Length := p_Length_ee682ebc, p_Precision := p_Precision_ee682ebc, p_Precision_Clear := TRUE, p_Scale := p_Scale_ee682ebc, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_ee682ebc, p_DefaultValue := p_DefaultValue_ee682ebc, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_ee682ebc, p_IsUniqueKey := p_IsUniqueKey_ee682ebc, p_IsReadOnly := p_IsReadOnly_ee682ebc, p_IsRequired := p_IsRequired_ee682ebc, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_ee682ebc, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_ee682ebc, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_ee682ebc, p_Configuration := p_Configuration_ee682ebc, p_Configuration_Clear := TRUE, p_Status := p_Status_ee682ebc, p_IsCustom := p_IsCustom_ee682ebc, p_MetadataSource := p_MetadataSource_ee682ebc);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_4f306ca3 UUID;
  p_IntegrationObjectID_4f306ca3 UUID;
  p_Name_4f306ca3 VARCHAR(255);
  p_DisplayName_4f306ca3 VARCHAR(255);
  p_Description_4f306ca3 TEXT;
  p_Category_4f306ca3 VARCHAR(100);
  p_Type_4f306ca3 VARCHAR(100);
  p_Length_4f306ca3 INTEGER;
  p_Precision_4f306ca3 INTEGER;
  p_Scale_4f306ca3 INTEGER;
  p_AllowsNull_4f306ca3 BOOLEAN;
  p_DefaultValue_4f306ca3 VARCHAR(255);
  p_IsPrimaryKey_4f306ca3 BOOLEAN;
  p_IsUniqueKey_4f306ca3 BOOLEAN;
  p_IsReadOnly_4f306ca3 BOOLEAN;
  p_IsRequired_4f306ca3 BOOLEAN;
  p_RelatedIntegrationObjectID_4f306ca3 UUID;
  p_RelatedIntegrationObjectFieldName_4f306ca3 VARCHAR(255);
  p_Sequence_4f306ca3 INTEGER;
  p_Configuration_4f306ca3 TEXT;
  p_Status_4f306ca3 VARCHAR(25);
  p_IsCustom_4f306ca3 BOOLEAN;
  p_MetadataSource_4f306ca3 VARCHAR(20);
BEGIN
  p_ID_4f306ca3 := 'E5243E37-3840-4029-82F8-602BF69598D6';
  p_IntegrationObjectID_4f306ca3 := 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F';
  p_Name_4f306ca3 := 'Version';
  p_DisplayName_4f306ca3 := 'Version';
  p_Description_4f306ca3 := 'Adaptive version name exported for this row.';
  p_Type_4f306ca3 := 'TEXT';
  p_Length_4f306ca3 := 255;
  p_AllowsNull_4f306ca3 := TRUE;
  p_IsPrimaryKey_4f306ca3 := FALSE;
  p_IsUniqueKey_4f306ca3 := FALSE;
  p_IsReadOnly_4f306ca3 := TRUE;
  p_IsRequired_4f306ca3 := FALSE;
  p_Sequence_4f306ca3 := 2;
  p_Status_4f306ca3 := 'Active';
  p_IsCustom_4f306ca3 := FALSE;
  p_MetadataSource_4f306ca3 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_4f306ca3,
    'IntegrationObjectID', p_IntegrationObjectID_4f306ca3,
    'Name', p_Name_4f306ca3,
    'DisplayName', p_DisplayName_4f306ca3,
    'Description', p_Description_4f306ca3,
    'Category', p_Category_4f306ca3,
    'Type', p_Type_4f306ca3,
    'Length', p_Length_4f306ca3,
    'Precision', p_Precision_4f306ca3,
    'Scale', p_Scale_4f306ca3,
    'AllowsNull', p_AllowsNull_4f306ca3,
    'DefaultValue', p_DefaultValue_4f306ca3,
    'IsPrimaryKey', p_IsPrimaryKey_4f306ca3,
    'IsUniqueKey', p_IsUniqueKey_4f306ca3,
    'IsReadOnly', p_IsReadOnly_4f306ca3,
    'IsRequired', p_IsRequired_4f306ca3,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_4f306ca3,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_4f306ca3,
    'Sequence', p_Sequence_4f306ca3,
    'Configuration', p_Configuration_4f306ca3,
    'Status', p_Status_4f306ca3,
    'IsCustom', p_IsCustom_4f306ca3,
    'MetadataSource', p_MetadataSource_4f306ca3
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_4f306ca3, p_IntegrationObjectID := p_IntegrationObjectID_4f306ca3, p_Name := p_Name_4f306ca3, p_DisplayName := p_DisplayName_4f306ca3, p_Description := p_Description_4f306ca3, p_Category := p_Category_4f306ca3, p_Category_Clear := TRUE, p_Type := p_Type_4f306ca3, p_Length := p_Length_4f306ca3, p_Precision := p_Precision_4f306ca3, p_Precision_Clear := TRUE, p_Scale := p_Scale_4f306ca3, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_4f306ca3, p_DefaultValue := p_DefaultValue_4f306ca3, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_4f306ca3, p_IsUniqueKey := p_IsUniqueKey_4f306ca3, p_IsReadOnly := p_IsReadOnly_4f306ca3, p_IsRequired := p_IsRequired_4f306ca3, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_4f306ca3, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_4f306ca3, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_4f306ca3, p_Configuration := p_Configuration_4f306ca3, p_Configuration_Clear := TRUE, p_Status := p_Status_4f306ca3, p_IsCustom := p_IsCustom_4f306ca3, p_MetadataSource := p_MetadataSource_4f306ca3);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_acd6a2f0 UUID;
  p_IntegrationObjectID_acd6a2f0 UUID;
  p_Name_acd6a2f0 VARCHAR(255);
  p_DisplayName_acd6a2f0 VARCHAR(255);
  p_Description_acd6a2f0 TEXT;
  p_Category_acd6a2f0 VARCHAR(100);
  p_Type_acd6a2f0 VARCHAR(100);
  p_Length_acd6a2f0 INTEGER;
  p_Precision_acd6a2f0 INTEGER;
  p_Scale_acd6a2f0 INTEGER;
  p_AllowsNull_acd6a2f0 BOOLEAN;
  p_DefaultValue_acd6a2f0 VARCHAR(255);
  p_IsPrimaryKey_acd6a2f0 BOOLEAN;
  p_IsUniqueKey_acd6a2f0 BOOLEAN;
  p_IsReadOnly_acd6a2f0 BOOLEAN;
  p_IsRequired_acd6a2f0 BOOLEAN;
  p_RelatedIntegrationObjectID_acd6a2f0 UUID;
  p_RelatedIntegrationObjectFieldName_acd6a2f0 VARCHAR(255);
  p_Sequence_acd6a2f0 INTEGER;
  p_Configuration_acd6a2f0 TEXT;
  p_Status_acd6a2f0 VARCHAR(25);
  p_IsCustom_acd6a2f0 BOOLEAN;
  p_MetadataSource_acd6a2f0 VARCHAR(20);
BEGIN
  p_ID_acd6a2f0 := 'FDBA3B2F-E325-47F8-926F-1D67283C269B';
  p_IntegrationObjectID_acd6a2f0 := 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F';
  p_Name_acd6a2f0 := 'Account Name';
  p_DisplayName_acd6a2f0 := 'Account Name';
  p_Description_acd6a2f0 := 'Account display name from exportData CSV.';
  p_Type_acd6a2f0 := 'TEXT';
  p_Length_acd6a2f0 := 255;
  p_AllowsNull_acd6a2f0 := TRUE;
  p_IsPrimaryKey_acd6a2f0 := FALSE;
  p_IsUniqueKey_acd6a2f0 := FALSE;
  p_IsReadOnly_acd6a2f0 := TRUE;
  p_IsRequired_acd6a2f0 := FALSE;
  p_Sequence_acd6a2f0 := 3;
  p_Status_acd6a2f0 := 'Active';
  p_IsCustom_acd6a2f0 := FALSE;
  p_MetadataSource_acd6a2f0 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_acd6a2f0,
    'IntegrationObjectID', p_IntegrationObjectID_acd6a2f0,
    'Name', p_Name_acd6a2f0,
    'DisplayName', p_DisplayName_acd6a2f0,
    'Description', p_Description_acd6a2f0,
    'Category', p_Category_acd6a2f0,
    'Type', p_Type_acd6a2f0,
    'Length', p_Length_acd6a2f0,
    'Precision', p_Precision_acd6a2f0,
    'Scale', p_Scale_acd6a2f0,
    'AllowsNull', p_AllowsNull_acd6a2f0,
    'DefaultValue', p_DefaultValue_acd6a2f0,
    'IsPrimaryKey', p_IsPrimaryKey_acd6a2f0,
    'IsUniqueKey', p_IsUniqueKey_acd6a2f0,
    'IsReadOnly', p_IsReadOnly_acd6a2f0,
    'IsRequired', p_IsRequired_acd6a2f0,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_acd6a2f0,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_acd6a2f0,
    'Sequence', p_Sequence_acd6a2f0,
    'Configuration', p_Configuration_acd6a2f0,
    'Status', p_Status_acd6a2f0,
    'IsCustom', p_IsCustom_acd6a2f0,
    'MetadataSource', p_MetadataSource_acd6a2f0
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_acd6a2f0, p_IntegrationObjectID := p_IntegrationObjectID_acd6a2f0, p_Name := p_Name_acd6a2f0, p_DisplayName := p_DisplayName_acd6a2f0, p_Description := p_Description_acd6a2f0, p_Category := p_Category_acd6a2f0, p_Category_Clear := TRUE, p_Type := p_Type_acd6a2f0, p_Length := p_Length_acd6a2f0, p_Precision := p_Precision_acd6a2f0, p_Precision_Clear := TRUE, p_Scale := p_Scale_acd6a2f0, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_acd6a2f0, p_DefaultValue := p_DefaultValue_acd6a2f0, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_acd6a2f0, p_IsUniqueKey := p_IsUniqueKey_acd6a2f0, p_IsReadOnly := p_IsReadOnly_acd6a2f0, p_IsRequired := p_IsRequired_acd6a2f0, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_acd6a2f0, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_acd6a2f0, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_acd6a2f0, p_Configuration := p_Configuration_acd6a2f0, p_Configuration_Clear := TRUE, p_Status := p_Status_acd6a2f0, p_IsCustom := p_IsCustom_acd6a2f0, p_MetadataSource := p_MetadataSource_acd6a2f0);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_cdff5944 UUID;
  p_IntegrationObjectID_cdff5944 UUID;
  p_Name_cdff5944 VARCHAR(255);
  p_DisplayName_cdff5944 VARCHAR(255);
  p_Description_cdff5944 TEXT;
  p_Category_cdff5944 VARCHAR(100);
  p_Type_cdff5944 VARCHAR(100);
  p_Length_cdff5944 INTEGER;
  p_Precision_cdff5944 INTEGER;
  p_Scale_cdff5944 INTEGER;
  p_AllowsNull_cdff5944 BOOLEAN;
  p_DefaultValue_cdff5944 VARCHAR(255);
  p_IsPrimaryKey_cdff5944 BOOLEAN;
  p_IsUniqueKey_cdff5944 BOOLEAN;
  p_IsReadOnly_cdff5944 BOOLEAN;
  p_IsRequired_cdff5944 BOOLEAN;
  p_RelatedIntegrationObjectID_cdff5944 UUID;
  p_RelatedIntegrationObjectFieldName_cdff5944 VARCHAR(255);
  p_Sequence_cdff5944 INTEGER;
  p_Configuration_cdff5944 TEXT;
  p_Status_cdff5944 VARCHAR(25);
  p_IsCustom_cdff5944 BOOLEAN;
  p_MetadataSource_cdff5944 VARCHAR(20);
BEGIN
  p_ID_cdff5944 := 'F33120D4-B046-4785-B9B5-F25A27BC25D4';
  p_IntegrationObjectID_cdff5944 := 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F';
  p_Name_cdff5944 := 'Account Code';
  p_DisplayName_cdff5944 := 'Account Code';
  p_Description_cdff5944 := 'Account code from exportData CSV.';
  p_Type_cdff5944 := 'TEXT';
  p_Length_cdff5944 := 128;
  p_AllowsNull_cdff5944 := TRUE;
  p_IsPrimaryKey_cdff5944 := FALSE;
  p_IsUniqueKey_cdff5944 := FALSE;
  p_IsReadOnly_cdff5944 := TRUE;
  p_IsRequired_cdff5944 := FALSE;
  p_Sequence_cdff5944 := 4;
  p_Status_cdff5944 := 'Active';
  p_IsCustom_cdff5944 := FALSE;
  p_MetadataSource_cdff5944 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_cdff5944,
    'IntegrationObjectID', p_IntegrationObjectID_cdff5944,
    'Name', p_Name_cdff5944,
    'DisplayName', p_DisplayName_cdff5944,
    'Description', p_Description_cdff5944,
    'Category', p_Category_cdff5944,
    'Type', p_Type_cdff5944,
    'Length', p_Length_cdff5944,
    'Precision', p_Precision_cdff5944,
    'Scale', p_Scale_cdff5944,
    'AllowsNull', p_AllowsNull_cdff5944,
    'DefaultValue', p_DefaultValue_cdff5944,
    'IsPrimaryKey', p_IsPrimaryKey_cdff5944,
    'IsUniqueKey', p_IsUniqueKey_cdff5944,
    'IsReadOnly', p_IsReadOnly_cdff5944,
    'IsRequired', p_IsRequired_cdff5944,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_cdff5944,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_cdff5944,
    'Sequence', p_Sequence_cdff5944,
    'Configuration', p_Configuration_cdff5944,
    'Status', p_Status_cdff5944,
    'IsCustom', p_IsCustom_cdff5944,
    'MetadataSource', p_MetadataSource_cdff5944
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_cdff5944, p_IntegrationObjectID := p_IntegrationObjectID_cdff5944, p_Name := p_Name_cdff5944, p_DisplayName := p_DisplayName_cdff5944, p_Description := p_Description_cdff5944, p_Category := p_Category_cdff5944, p_Category_Clear := TRUE, p_Type := p_Type_cdff5944, p_Length := p_Length_cdff5944, p_Precision := p_Precision_cdff5944, p_Precision_Clear := TRUE, p_Scale := p_Scale_cdff5944, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_cdff5944, p_DefaultValue := p_DefaultValue_cdff5944, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_cdff5944, p_IsUniqueKey := p_IsUniqueKey_cdff5944, p_IsReadOnly := p_IsReadOnly_cdff5944, p_IsRequired := p_IsRequired_cdff5944, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_cdff5944, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_cdff5944, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_cdff5944, p_Configuration := p_Configuration_cdff5944, p_Configuration_Clear := TRUE, p_Status := p_Status_cdff5944, p_IsCustom := p_IsCustom_cdff5944, p_MetadataSource := p_MetadataSource_cdff5944);
  END IF;
END $mj$;

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_54b141f2 UUID;
  p_IntegrationObjectID_54b141f2 UUID;
  p_Name_54b141f2 VARCHAR(255);
  p_DisplayName_54b141f2 VARCHAR(255);
  p_Description_54b141f2 TEXT;
  p_Category_54b141f2 VARCHAR(100);
  p_Type_54b141f2 VARCHAR(100);
  p_Length_54b141f2 INTEGER;
  p_Precision_54b141f2 INTEGER;
  p_Scale_54b141f2 INTEGER;
  p_AllowsNull_54b141f2 BOOLEAN;
  p_DefaultValue_54b141f2 VARCHAR(255);
  p_IsPrimaryKey_54b141f2 BOOLEAN;
  p_IsUniqueKey_54b141f2 BOOLEAN;
  p_IsReadOnly_54b141f2 BOOLEAN;
  p_IsRequired_54b141f2 BOOLEAN;
  p_RelatedIntegrationObjectID_54b141f2 UUID;
  p_RelatedIntegrationObjectFieldName_54b141f2 VARCHAR(255);
  p_Sequence_54b141f2 INTEGER;
  p_Configuration_54b141f2 TEXT;
  p_Status_54b141f2 VARCHAR(25);
  p_IsCustom_54b141f2 BOOLEAN;
  p_MetadataSource_54b141f2 VARCHAR(20);
BEGIN
  p_ID_54b141f2 := 'BA3B19E5-D325-47A9-A3C1-6496519AEFF1';
  p_IntegrationObjectID_54b141f2 := 'FCB8554B-8B18-4AE0-88B2-C6EF6507C64F';
  p_Name_54b141f2 := 'Level Name';
  p_DisplayName_54b141f2 := 'Level Name';
  p_Description_54b141f2 := 'Organization level name from exportData CSV.';
  p_Type_54b141f2 := 'TEXT';
  p_Length_54b141f2 := 255;
  p_AllowsNull_54b141f2 := TRUE;
  p_IsPrimaryKey_54b141f2 := FALSE;
  p_IsUniqueKey_54b141f2 := FALSE;
  p_IsReadOnly_54b141f2 := TRUE;
  p_IsRequired_54b141f2 := FALSE;
  p_Sequence_54b141f2 := 5;
  p_Status_54b141f2 := 'Active';
  p_IsCustom_54b141f2 := FALSE;
  p_MetadataSource_54b141f2 := 'Declared';
  IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace WHERE n.nspname = '__mj' AND p.proname = 'spCreateIntegrationObjectField' AND p.pronargs = 1 AND p.proargtypes[0] = 'jsonb'::regtype) THEN
    PERFORM __mj."spCreateIntegrationObjectField"(p_data := jsonb_build_object(
    'ID', p_ID_54b141f2,
    'IntegrationObjectID', p_IntegrationObjectID_54b141f2,
    'Name', p_Name_54b141f2,
    'DisplayName', p_DisplayName_54b141f2,
    'Description', p_Description_54b141f2,
    'Category', p_Category_54b141f2,
    'Type', p_Type_54b141f2,
    'Length', p_Length_54b141f2,
    'Precision', p_Precision_54b141f2,
    'Scale', p_Scale_54b141f2,
    'AllowsNull', p_AllowsNull_54b141f2,
    'DefaultValue', p_DefaultValue_54b141f2,
    'IsPrimaryKey', p_IsPrimaryKey_54b141f2,
    'IsUniqueKey', p_IsUniqueKey_54b141f2,
    'IsReadOnly', p_IsReadOnly_54b141f2,
    'IsRequired', p_IsRequired_54b141f2,
    'RelatedIntegrationObjectID', p_RelatedIntegrationObjectID_54b141f2,
    'RelatedIntegrationObjectFieldName', p_RelatedIntegrationObjectFieldName_54b141f2,
    'Sequence', p_Sequence_54b141f2,
    'Configuration', p_Configuration_54b141f2,
    'Status', p_Status_54b141f2,
    'IsCustom', p_IsCustom_54b141f2,
    'MetadataSource', p_MetadataSource_54b141f2
  ));
  ELSE
    PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_54b141f2, p_IntegrationObjectID := p_IntegrationObjectID_54b141f2, p_Name := p_Name_54b141f2, p_DisplayName := p_DisplayName_54b141f2, p_Description := p_Description_54b141f2, p_Category := p_Category_54b141f2, p_Category_Clear := TRUE, p_Type := p_Type_54b141f2, p_Length := p_Length_54b141f2, p_Precision := p_Precision_54b141f2, p_Precision_Clear := TRUE, p_Scale := p_Scale_54b141f2, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_54b141f2, p_DefaultValue := p_DefaultValue_54b141f2, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_54b141f2, p_IsUniqueKey := p_IsUniqueKey_54b141f2, p_IsReadOnly := p_IsReadOnly_54b141f2, p_IsRequired := p_IsRequired_54b141f2, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_54b141f2, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_54b141f2, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_54b141f2, p_Configuration := p_Configuration_54b141f2, p_Configuration_Clear := TRUE, p_Status := p_Status_54b141f2, p_IsCustom := p_IsCustom_54b141f2, p_MetadataSource := p_MetadataSource_54b141f2);
  END IF;
END $mj$;
