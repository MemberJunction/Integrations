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
DECLARE @ID_c3f8b01a UNIQUEIDENTIFIER,
@IntegrationObjectID_c3f8b01a UNIQUEIDENTIFIER,
@Name_c3f8b01a NVARCHAR(255),
@DisplayName_c3f8b01a NVARCHAR(255),
@Description_c3f8b01a NVARCHAR(MAX),
@Category_c3f8b01a NVARCHAR(100),
@Type_c3f8b01a NVARCHAR(100),
@Length_c3f8b01a INT,
@Precision_c3f8b01a INT,
@Scale_c3f8b01a INT,
@AllowsNull_c3f8b01a BIT,
@DefaultValue_c3f8b01a NVARCHAR(255),
@IsPrimaryKey_c3f8b01a BIT,
@IsUniqueKey_c3f8b01a BIT,
@IsReadOnly_c3f8b01a BIT,
@IsRequired_c3f8b01a BIT,
@RelatedIntegrationObjectID_c3f8b01a UNIQUEIDENTIFIER,
@RelatedIntegrationObjectFieldName_c3f8b01a NVARCHAR(255),
@Sequence_c3f8b01a INT,
@Configuration_c3f8b01a NVARCHAR(MAX),
@Status_c3f8b01a NVARCHAR(25),
@IsCustom_c3f8b01a BIT,
@MetadataSource_c3f8b01a NVARCHAR(20)
SET
  @ID_c3f8b01a = '3D0BFC87-296E-42E6-B364-0E49739314DA'
SET
  @IntegrationObjectID_c3f8b01a = '1B6AAA3C-002C-4E1A-8C82-0900D33FE02A'
SET
  @Name_c3f8b01a = N'nfid'
SET
  @DisplayName_c3f8b01a = N'NFID'
SET
  @Description_c3f8b01a = N'The ID passed in a link''s nfid URL parameter (for example a member ID an email newsletter adds to its links), promoted from meta.nfid. Present only when the site''s own logging records it for logged-out visitors who arrive through such a link; null otherwise. Logged-in members are identified by ams_id instead.'
SET
  @Type_c3f8b01a = N'String'
SET
  @Length_c3f8b01a = 100
SET
  @AllowsNull_c3f8b01a = 1
SET
  @IsPrimaryKey_c3f8b01a = 0
SET
  @IsUniqueKey_c3f8b01a = 0
SET
  @IsReadOnly_c3f8b01a = 1
SET
  @IsRequired_c3f8b01a = 0
SET
  @Sequence_c3f8b01a = 26
SET
  @Configuration_c3f8b01a = N'{
  "contexts": [
    "view"
  ],
  "promoteFrom": "meta.nfid"
}'
SET
  @Status_c3f8b01a = N'Active'
SET
  @IsCustom_c3f8b01a = 0
SET
  @MetadataSource_c3f8b01a = N'Declared' EXEC [__mj].spCreateIntegrationObjectField @ID = @ID_c3f8b01a,
  @IntegrationObjectID = @IntegrationObjectID_c3f8b01a,
  @Name = @Name_c3f8b01a,
  @DisplayName = @DisplayName_c3f8b01a,
  @Description = @Description_c3f8b01a,
  @Category = @Category_c3f8b01a,
  @Category_Clear = 1,
  @Type = @Type_c3f8b01a,
  @Length = @Length_c3f8b01a,
  @Precision = @Precision_c3f8b01a,
  @Precision_Clear = 1,
  @Scale = @Scale_c3f8b01a,
  @Scale_Clear = 1,
  @AllowsNull = @AllowsNull_c3f8b01a,
  @DefaultValue = @DefaultValue_c3f8b01a,
  @DefaultValue_Clear = 1,
  @IsPrimaryKey = @IsPrimaryKey_c3f8b01a,
  @IsUniqueKey = @IsUniqueKey_c3f8b01a,
  @IsReadOnly = @IsReadOnly_c3f8b01a,
  @IsRequired = @IsRequired_c3f8b01a,
  @RelatedIntegrationObjectID = @RelatedIntegrationObjectID_c3f8b01a,
  @RelatedIntegrationObjectID_Clear = 1,
  @RelatedIntegrationObjectFieldName = @RelatedIntegrationObjectFieldName_c3f8b01a,
  @RelatedIntegrationObjectFieldName_Clear = 1,
  @Sequence = @Sequence_c3f8b01a,
  @Configuration = @Configuration_c3f8b01a,
  @Status = @Status_c3f8b01a,
  @IsCustom = @IsCustom_c3f8b01a,
  @MetadataSource = @MetadataSource_c3f8b01a;

GO

