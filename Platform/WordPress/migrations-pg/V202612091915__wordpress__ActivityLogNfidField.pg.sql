-- ============================================================================
-- MemberJunction PostgreSQL Migration
-- Converted from SQL Server using TypeScript conversion pipeline
-- ============================================================================

-- Extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Schema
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

-- WordPress Connector — ActivityLogEvent: promote meta.nfid to its own field (additive delta)
--
-- Adds one IntegrationObjectField row, nfid, to the ActivityLogEvent object seeded by V202608300005. A site
-- can log logged-out visitors who arrive through a link carrying an nfid URL parameter (a member ID that an
-- email newsletter adds to its links); the ID lands in meta.nfid, separate from meta.ams_id, which stays the
-- logged-in member's ID. Additive ONLY — it creates 1 row and touches nothing an earlier migration seeded.
-- The meta field itself is unchanged and still carries every key.
--
-- Configuration.promoteFrom names the meta key; the connector reads that declaration at fetch time (see
-- V202610151853), so no connector code changes.
--
-- Written in the exact statement shape `mj sync push` emits for these records (see V202608300005).

-- Save MJ: Integration Object Fields (core SP call only)
DO $mj$
DECLARE
  p_ID_c3f8b01a UUID;
  p_IntegrationObjectID_c3f8b01a UUID;
  p_Name_c3f8b01a VARCHAR(255);
  p_DisplayName_c3f8b01a VARCHAR(255);
  p_Description_c3f8b01a TEXT;
  p_Category_c3f8b01a VARCHAR(100);
  p_Type_c3f8b01a VARCHAR(100);
  p_Length_c3f8b01a INTEGER;
  p_Precision_c3f8b01a INTEGER;
  p_Scale_c3f8b01a INTEGER;
  p_AllowsNull_c3f8b01a BOOLEAN;
  p_DefaultValue_c3f8b01a VARCHAR(255);
  p_IsPrimaryKey_c3f8b01a BOOLEAN;
  p_IsUniqueKey_c3f8b01a BOOLEAN;
  p_IsReadOnly_c3f8b01a BOOLEAN;
  p_IsRequired_c3f8b01a BOOLEAN;
  p_RelatedIntegrationObjectID_c3f8b01a UUID;
  p_RelatedIntegrationObjectFieldName_c3f8b01a VARCHAR(255);
  p_Sequence_c3f8b01a INTEGER;
  p_Configuration_c3f8b01a TEXT;
  p_Status_c3f8b01a VARCHAR(25);
  p_IsCustom_c3f8b01a BOOLEAN;
  p_MetadataSource_c3f8b01a VARCHAR(20);
BEGIN
  p_ID_c3f8b01a := '3D0BFC87-296E-42E6-B364-0E49739314DA';
  p_IntegrationObjectID_c3f8b01a := '1B6AAA3C-002C-4E1A-8C82-0900D33FE02A';
  p_Name_c3f8b01a := 'nfid';
  p_DisplayName_c3f8b01a := 'NFID';
  p_Description_c3f8b01a := 'The ID passed in a link''s nfid URL parameter (for example a member ID an email newsletter adds to its links), promoted from meta.nfid. Present only when the site''s own logging records it for logged-out visitors who arrive through such a link; null otherwise. Logged-in members are identified by ams_id instead.';
  p_Type_c3f8b01a := 'String';
  p_Length_c3f8b01a := 100;
  p_AllowsNull_c3f8b01a := TRUE;
  p_IsPrimaryKey_c3f8b01a := FALSE;
  p_IsUniqueKey_c3f8b01a := FALSE;
  p_IsReadOnly_c3f8b01a := TRUE;
  p_IsRequired_c3f8b01a := FALSE;
  p_Sequence_c3f8b01a := 26;
  p_Configuration_c3f8b01a := '{
  "contexts": [
    "view"
  ],
  "promoteFrom": "meta.nfid"
}';
  p_Status_c3f8b01a := 'Active';
  p_IsCustom_c3f8b01a := FALSE;
  p_MetadataSource_c3f8b01a := 'Declared';
  PERFORM __mj."spCreateIntegrationObjectField"(p_ID := p_ID_c3f8b01a, p_IntegrationObjectID := p_IntegrationObjectID_c3f8b01a, p_Name := p_Name_c3f8b01a, p_DisplayName := p_DisplayName_c3f8b01a, p_Description := p_Description_c3f8b01a, p_Category := p_Category_c3f8b01a, p_Category_Clear := TRUE, p_Type := p_Type_c3f8b01a, p_Length := p_Length_c3f8b01a, p_Precision := p_Precision_c3f8b01a, p_Precision_Clear := TRUE, p_Scale := p_Scale_c3f8b01a, p_Scale_Clear := TRUE, p_AllowsNull := p_AllowsNull_c3f8b01a, p_DefaultValue := p_DefaultValue_c3f8b01a, p_DefaultValue_Clear := TRUE, p_IsPrimaryKey := p_IsPrimaryKey_c3f8b01a, p_IsUniqueKey := p_IsUniqueKey_c3f8b01a, p_IsReadOnly := p_IsReadOnly_c3f8b01a, p_IsRequired := p_IsRequired_c3f8b01a, p_RelatedIntegrationObjectID := p_RelatedIntegrationObjectID_c3f8b01a, p_RelatedIntegrationObjectID_Clear := TRUE, p_RelatedIntegrationObjectFieldName := p_RelatedIntegrationObjectFieldName_c3f8b01a, p_RelatedIntegrationObjectFieldName_Clear := TRUE, p_Sequence := p_Sequence_c3f8b01a, p_Configuration := p_Configuration_c3f8b01a, p_Status := p_Status_c3f8b01a, p_IsCustom := p_IsCustom_c3f8b01a, p_MetadataSource := p_MetadataSource_c3f8b01a);
END $mj$;
