import type { ExternalFieldSchema, IntegrationObjectInfo } from '@memberjunction/integration-engine';

export type AdaptiveCatalogType =
    | 'nvarchar'
    | 'string'
    | 'text'
    | 'integer'
    | 'bigint'
    | 'decimal'
    | 'boolean'
    | 'datetime'
    | 'date'
    | 'uuid'
    | 'json'
    | 'float';

export interface AdaptiveCatalogField {
    Name: string;
    DisplayName: string;
    Description: string;
    Type: AdaptiveCatalogType;
    Length?: number;
    IsPrimaryKey: boolean;
    IsUniqueKey: boolean;
    IsRequired: boolean;
    IsReadOnly: boolean;
    AllowsNull: boolean;
    ForeignKeyTarget?: string;
    ForeignKeyFieldName?: string;
}

export interface AdaptiveCatalogObject {
    Name: string;
    DisplayName: string;
    Description: string;
    Category: string;
    XMLMethod: string;
    APIPath: string;
    SupportsPagination: boolean;
    PaginationType: 'None' | 'Cursor';
    SupportsIncrementalSync: boolean;
    OptionalPermission?: string;
    Fields: AdaptiveCatalogField[];
}

function pk(name: string, displayName: string, description: string, length = 255): AdaptiveCatalogField {
    return {
        Name: name,
        DisplayName: displayName,
        Description: description,
        Type: 'nvarchar',
        Length: length,
        IsPrimaryKey: true,
        IsUniqueKey: true,
        IsRequired: true,
        IsReadOnly: true,
        AllowsNull: false,
    };
}

function str(
    name: string,
    displayName: string,
    description: string,
    length = 255,
    fk?: { target: string; field: string }
): AdaptiveCatalogField {
    return {
        Name: name,
        DisplayName: displayName,
        Description: description,
        Type: 'nvarchar',
        Length: length,
        IsPrimaryKey: false,
        IsUniqueKey: false,
        IsRequired: false,
        IsReadOnly: true,
        AllowsNull: true,
        ForeignKeyTarget: fk?.target,
        ForeignKeyFieldName: fk?.field,
    };
}

function bool(name: string, displayName: string, description: string): AdaptiveCatalogField {
    return {
        Name: name,
        DisplayName: displayName,
        Description: description,
        Type: 'boolean',
        IsPrimaryKey: false,
        IsUniqueKey: false,
        IsRequired: false,
        IsReadOnly: true,
        AllowsNull: true,
    };
}

function int(name: string, displayName: string, description: string): AdaptiveCatalogField {
    return {
        Name: name,
        DisplayName: displayName,
        Description: description,
        Type: 'integer',
        IsPrimaryKey: false,
        IsUniqueKey: false,
        IsRequired: false,
        IsReadOnly: true,
        AllowsNull: true,
    };
}

/** Single source of truth for Workday Adaptive Planning v40 declared objects and fields. */
export const ADAPTIVE_CATALOG_OBJECTS: AdaptiveCatalogObject[] = [
    {
        Name: 'Instance',
        DisplayName: 'Instance',
        Description: 'Workday Adaptive Planning instances accessible to the API credential.',
        Category: 'System',
        XMLMethod: 'exportInstances',
        APIPath: '/api/v40#exportInstances',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('code', 'Code', 'Unique Adaptive Planning instance code.', 128),
            str('name', 'Name', 'Display name of the instance.', 255),
            int('sessionTimeout', 'Session Timeout', 'Configured UI session timeout in minutes.'),
            str('systemCurrency', 'System Currency', 'Base currency code configured on the instance.', 32),
            str('products', 'Products', 'Enabled product modules on the instance.', 4000),
            str('options', 'Options', 'Enabled instance configuration options.', 4000),
            str('features', 'Features', 'Enabled feature flags on the instance.', 4000),
            str('tenantCode', 'Tenant Code', 'Workday or Adaptive tenant code.', 128),
            str('tenantEnv', 'Tenant Environment', 'Environment classification (for example, prod or sandbox).', 64),
        ],
    },
    {
        Name: 'Version',
        DisplayName: 'Version',
        Description: 'Actuals, budgets, forecasts, and sub-versions defined in Adaptive Planning.',
        Category: 'Planning Structure',
        XMLMethod: 'exportVersions',
        APIPath: '/api/v40#exportVersions',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive version ID.', 64),
            str('parentId', 'Parent ID', 'Parent version ID when nested as a sub-version.', 64),
            str('name', 'Name', 'Full version name.', 255),
            str('shortName', 'Short Name', 'Abbreviated version name.', 128),
            str('type', 'Type', 'Version category such as ACTUALS or PLAN.', 64),
            bool('isVirtual', 'Is Virtual', 'Whether the version is a virtual calculated version.'),
            str('description', 'Description', 'Version description text.', 4000),
            bool('isDefaultVersion', 'Is Default Version', 'Whether this is the default version on the instance.'),
            bool('isLocked', 'Is Locked', 'Whether data edits are locked on this version.'),
            bool('hasAuditTrail', 'Has Audit Trail', 'Whether cell audit trail logging is enabled.'),
            bool('enabledForWorkflow', 'Enabled For Workflow', 'Whether planning workflow is enabled on this version.'),
            bool('isImportable', 'Is Importable', 'Whether data imports are allowed into this version.'),
            bool('isPredictive', 'Is Predictive', 'Whether predictive forecasting is enabled on this version.'),
            str('startVer', 'Start Version Period', 'Start period or year of the version.', 64),
            str('endVer', 'End Version Period', 'End period or year of the version.', 64),
            str('startPlan', 'Start Plan Period', 'First plan period of a forecast or budget version.', 64),
            str('endPlan', 'End Plan Period', 'Last plan period of a forecast or budget version.', 64),
            str('completedValuesThru', 'Completed Values Thru', 'Last actuals period completed in this version.', 64),
            str('startScroll', 'Start Scroll', 'Default initial scroll period in sheets.', 64),
            str('leftScroll', 'Left Scroll', 'Leftmost scroll boundary period.', 64),
            str('lockLeading', 'Lock Leading', 'Leading period lock configuration.', 64),
        ],
    },
    {
        Name: 'Account',
        DisplayName: 'Account',
        Description: 'Chart of accounts hierarchy (GL, custom, cube, modeled, metric, and assumption accounts).',
        Category: 'Planning Structure',
        XMLMethod: 'exportAccounts',
        APIPath: '/api/v40#exportAccounts',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive account ID.', 64),
            str('parentId', 'Parent ID', 'Parent account ID in the account hierarchy.', 64),
            str('code', 'Code', 'Account code identifier.', 128),
            str('name', 'Name', 'Account display name.', 255),
            str('shortName', 'Short Name', 'Abbreviated account name.', 128),
            str('description', 'Description', 'Account description text.', 4000),
            str('accountTypeCode', 'Account Type Code', 'Adaptive account type classification code.', 64),
            str('subType', 'Sub Type', 'Account sub-type classification.', 64),
            str('timeStratum', 'Time Stratum', 'Time granularity stratum configured for the account.', 64),
            str('displayAs', 'Display As', 'Numeric display format setting.', 64),
            int('decimalPrecision', 'Decimal Precision', 'Decimal places displayed for values.'),
            bool('isAssumption', 'Is Assumption', 'Whether this is an assumption account.'),
            bool('suppressZeroes', 'Suppress Zeroes', 'Whether zero values are suppressed in reports.'),
            bool('isDefaultRoot', 'Is Default Root', 'Whether this account is a default root node.'),
            str('balanceType', 'Balance Type', 'Debit or credit balance classification.', 64),
            bool('isLinked', 'Is Linked', 'Whether the account is linked to another sheet or account.'),
            str('owningSheetId', 'Owning Sheet ID', 'Internal ID of the sheet owning this account.', 64),
            bool('isSystem', 'Is System', 'Whether this is a system-managed account.'),
            bool('isIntercompany', 'Is Intercompany', 'Whether intercompany eliminations apply.'),
            str('dataEntryType', 'Data Entry Type', 'Data entry mode for this account.', 64),
            str('planBy', 'Plan By', 'Granularity used for planning values.', 64),
            str('actualsBy', 'Actuals By', 'Granularity used for actuals values.', 64),
            str('timeRollup', 'Time Rollup', 'Time aggregation rule (for example, SUM or END).', 64),
            str('timeWeightAcctId', 'Time Weight Account ID', 'Weighting account ID for weighted time rollups.', 64),
            str('levelDimRollup', 'Level/Dim Rollup', 'Level and dimension aggregation rule.', 64),
            str('levelDimWeightAcctId', 'Level/Dim Weight Account ID', 'Weighting account ID for level/dimension rollups.', 64),
            str('rollupText', 'Rollup Text', 'Custom rollup formula or label text.', 1024),
            bool('startExpanded', 'Start Expanded', 'Whether child accounts start expanded in sheets.'),
            bool('hasSalaryDetail', 'Has Salary Detail', 'Whether personnel salary detail applies.'),
            str('dataPrivacy', 'Data Privacy', 'Data privacy classification.', 64),
            bool('isBreakbackEligible', 'Is Breakback Eligible', 'Whether breakback spreading is enabled.'),
            bool('enableActuals', 'Enable Actuals', 'Whether actuals entry is enabled on this account.'),
            bool('isGroup', 'Is Group', 'Whether this account is a grouping node.'),
            bool('hasFormula', 'Has Formula', 'Whether the account is calculated by a formula.'),
            bool('isContra', 'Is Contra', 'Whether this is a contra account.'),
            str('exchangeRateType', 'Exchange Rate Type', 'Currency translation exchange rate type.', 64),
        ],
    },
    {
        Name: 'Level',
        DisplayName: 'Level',
        Description: 'Organizational hierarchy nodes (companies, business units, departments, cost centers).',
        Category: 'Planning Structure',
        XMLMethod: 'exportLevels',
        APIPath: '/api/v40#exportLevels',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive level ID.', 64),
            str('parentId', 'Parent ID', 'Parent level ID in the organization tree.', 64),
            str('name', 'Name', 'Organization level name.', 255),
            str('shortName', 'Short Name', 'Abbreviated level name.', 128),
            str('currency', 'Currency', 'Local currency code assigned to the level.', 32),
            bool('isElimination', 'Is Elimination', 'Whether the level is an elimination entity.'),
            bool('isLinked', 'Is Linked', 'Whether the level is linked across models.'),
            bool('hasChildren', 'Has Children', 'Whether the level has child organization nodes.'),
        ],
    },
    {
        Name: 'LevelAttribute',
        DisplayName: 'Level Attribute',
        Description: 'Attribute value assignments attached to organizational levels from exportLevels.',
        Category: 'Planning Structure',
        XMLMethod: 'exportLevels',
        APIPath: '/api/v40#exportLevels/LevelAttribute',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Composite key levelId|attributeId|valueId.', 255),
            str('levelId', 'Level ID', 'ID of the organizational level.', 64, { target: 'Level', field: 'id' }),
            str('attributeId', 'Attribute ID', 'ID of the assigned attribute definition.', 64, { target: 'Attribute', field: 'id' }),
            str('name', 'Attribute Name', 'Display name of the assigned attribute.', 255),
            str('valueId', 'Value ID', 'ID of the assigned attribute value.', 64, { target: 'AttributeValue', field: 'id' }),
            str('value', 'Value', 'Display value assigned to the level.', 255),
        ],
    },
    {
        Name: 'Dimension',
        DisplayName: 'Dimension',
        Description: 'Custom analytical dimensions (such as Product, Customer, Project, or Region).',
        Category: 'Planning Structure',
        XMLMethod: 'exportDimensions',
        APIPath: '/api/v40#exportDimensions',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive dimension ID.', 64),
            str('code', 'Code', 'Dimension code identifier.', 128),
            str('name', 'Name', 'Dimension display name.', 255),
            str('shortName', 'Short Name', 'Abbreviated dimension name.', 128),
            bool('autoCreate', 'Auto Create', 'Whether missing dimension values are auto-created on import.'),
            bool('listDimension', 'List Dimension', 'Whether this dimension behaves as a flat list.'),
            bool('keepSorted', 'Keep Sorted', 'Whether values are kept alphabetically sorted.'),
            bool('useOnLevels', 'Use On Levels', 'Whether this dimension is enabled on organization levels.'),
            str('seqNo', 'Sequence Number', 'Dimension display sequence number.', 64),
        ],
    },
    {
        Name: 'DimensionValue',
        DisplayName: 'Dimension Value',
        Description: 'Hierarchical member values belonging to each custom dimension.',
        Category: 'Planning Structure',
        XMLMethod: 'exportDimensions',
        APIPath: '/api/v40#exportDimensions/DimensionValue',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive dimension value ID.', 64),
            str('dimensionId', 'Dimension ID', 'Parent dimension definition ID.', 64, { target: 'Dimension', field: 'id' }),
            str('parentId', 'Parent ID', 'Parent dimension value ID when nested.', 64),
            str('name', 'Name', 'Dimension value name.', 255),
            str('shortName', 'Short Name', 'Abbreviated dimension value name.', 128),
            str('description', 'Description', 'Dimension value description text.', 4000),
        ],
    },
    {
        Name: 'DimensionFamily',
        DisplayName: 'Dimension Family',
        Description: 'Mappings relating groups of accounts to their applicable dimensions.',
        Category: 'Planning Structure',
        XMLMethod: 'exportDimensionFamilies',
        APIPath: '/api/v40#exportDimensionFamilies',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal dimension family ID.', 64),
            str('name', 'Name', 'Dimension family name.', 255),
            str('accounts', 'Accounts', 'Account IDs or codes assigned to this family.', 4000),
            str('dimensions', 'Dimensions', 'Dimension IDs or codes assigned to this family.', 4000),
        ],
    },
    {
        Name: 'Attribute',
        DisplayName: 'Attribute',
        Description: 'Custom attribute definitions attached to levels, accounts, or dimensions.',
        Category: 'Planning Structure',
        XMLMethod: 'exportAttributes',
        APIPath: '/api/v40#exportAttributes',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive attribute ID.', 64),
            str('code', 'Code', 'Attribute code identifier.', 128),
            str('name', 'Name', 'Attribute display name.', 255),
            str('type', 'Type', 'Target object type for this attribute (for example, LEVEL or ACCOUNT).', 64),
            bool('autoCreate', 'Auto Create', 'Whether missing values are auto-created on import.'),
            bool('keepSorted', 'Keep Sorted', 'Whether attribute values are kept sorted.'),
            str('seqNo', 'Sequence Number', 'Attribute display sequence number.', 64),
        ],
    },
    {
        Name: 'AttributeValue',
        DisplayName: 'Attribute Value',
        Description: 'Hierarchical member values belonging to each custom attribute.',
        Category: 'Planning Structure',
        XMLMethod: 'exportAttributes',
        APIPath: '/api/v40#exportAttributes/AttributeValue',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive attribute value ID.', 64),
            str('attributeId', 'Attribute ID', 'Parent attribute definition ID.', 64, { target: 'Attribute', field: 'id' }),
            str('parentId', 'Parent ID', 'Parent attribute value ID when nested.', 64),
            str('name', 'Name', 'Attribute value name.', 255),
        ],
    },
    {
        Name: 'Currency',
        DisplayName: 'Currency',
        Description: 'Active local and reporting currencies configured on the instance.',
        Category: 'Reference',
        XMLMethod: 'exportActiveCurrencies',
        APIPath: '/api/v40#exportActiveCurrencies',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive currency ID.', 64),
            str('code', 'Code', 'ISO currency code (for example, USD).', 32),
            int('precision', 'Precision', 'Decimal precision configured for this currency.'),
            bool('isReportingCurrency', 'Is Reporting Currency', 'Whether enabled as a reporting currency.'),
            bool('isCorporateCurrency', 'Is Corporate Currency', 'Whether this is the corporate base currency.'),
            bool('userDefined', 'User Defined', 'Whether the currency is custom-defined.'),
            str('description', 'Description', 'Currency description text.', 4000),
        ],
    },
    {
        Name: 'Calendar',
        DisplayName: 'Calendar',
        Description: 'Fiscal calendars configured in Adaptive Planning.',
        Category: 'Time',
        XMLMethod: 'exportCalendar',
        APIPath: '/api/v40#exportCalendar',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive calendar ID.', 64),
            str('code', 'Code', 'Calendar code identifier.', 128),
            str('name', 'Name', 'Calendar display name.', 255),
            bool('isDefault', 'Is Default', 'Whether this is the default fiscal calendar.'),
        ],
    },
    {
        Name: 'TimeStratum',
        DisplayName: 'Time Stratum',
        Description: 'Time hierarchy levels (such as Year, Quarter, and Month) from exportTime.',
        Category: 'Time',
        XMLMethod: 'exportTime',
        APIPath: '/api/v40#exportTime/TimeStratum',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive time stratum ID.', 64),
            str('calendarId', 'Calendar ID', 'Owning fiscal calendar ID.', 64, { target: 'Calendar', field: 'id' }),
            str('parentId', 'Parent ID', 'Parent time stratum ID when nested.', 64),
            str('code', 'Code', 'Stratum code (for example, year, qtr, month).', 64),
            str('label', 'Label', 'Display label for the stratum.', 128),
            str('shortName', 'Short Name', 'Abbreviated stratum name.', 64),
            bool('isDefault', 'Is Default', 'Whether this is the default planning stratum.'),
            bool('inUse', 'In Use', 'Whether this stratum is actively used.'),
        ],
    },
    {
        Name: 'TimePeriod',
        DisplayName: 'Time Period',
        Description: 'Fiscal time periods and date boundaries from exportTime.',
        Category: 'Time',
        XMLMethod: 'exportTime',
        APIPath: '/api/v40#exportTime/TimePeriod',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive time period ID.', 64),
            str('calendarId', 'Calendar ID', 'Owning fiscal calendar ID.', 64, { target: 'Calendar', field: 'id' }),
            str('stratumId', 'Stratum ID', 'Time stratum ID (Year, Quarter, Month).', 64, { target: 'TimeStratum', field: 'id' }),
            str('parentId', 'Parent ID', 'Parent period ID (for example, quarter or year).', 64),
            str('code', 'Code', 'Period code (for example, 04/2021).', 64),
            str('label', 'Label', 'Display label for the period.', 128),
            str('shortName', 'Short Name', 'Abbreviated period label.', 64),
            str('timeslot', 'Timeslot', 'Internal numeric timeslot index.', 64),
            str('encodedTimePeriod', 'Encoded Time Period', 'Adaptive encoded period token.', 64),
            str('start', 'Start Date', 'Inclusive period start date (YYYY-MM-DD).', 32),
            str('end', 'End Date', 'Inclusive period end date (YYYY-MM-DD).', 32),
        ],
    },
    {
        Name: 'Locale',
        DisplayName: 'Locale',
        Description: 'Formatting locales enabled on the Adaptive Planning instance.',
        Category: 'Reference',
        XMLMethod: 'exportLocales',
        APIPath: '/api/v40#exportLocales',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('code', 'Code', 'Locale identifier code (for example, en_US).', 64),
            str('name', 'Name', 'Display name of the locale.', 255),
            bool('isDefault', 'Is Default', 'Whether this is the default instance locale.'),
        ],
    },
    {
        Name: 'Role',
        DisplayName: 'Role',
        Description: 'Security roles and assigned permissions configured in Adaptive Planning.',
        Category: 'Security',
        XMLMethod: 'exportRoles',
        APIPath: '/api/v40#exportRoles',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive role ID.', 64),
            str('name', 'Name', 'Security role display name.', 255),
            str('permissions', 'Permissions', 'Comma-separated permission codes granted to the role.', 4000),
        ],
    },
    {
        Name: 'Group',
        DisplayName: 'Group',
        Description: 'User security groups configured in Adaptive Planning.',
        Category: 'Security',
        XMLMethod: 'exportGroups',
        APIPath: '/api/v40#exportGroups',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive group ID.', 64),
            str('name', 'Name', 'User group name.', 255),
            bool('isGlobal', 'Is Global', 'Whether the group applies globally across instances.'),
        ],
    },
    {
        Name: 'PermissionSet',
        DisplayName: 'Permission Set',
        Description: 'Permission sets defined for access control in Adaptive Planning.',
        Category: 'Security',
        XMLMethod: 'exportPermissionSets',
        APIPath: '/api/v40#exportPermissionSets',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        Fields: [
            pk('id', 'ID', 'Internal Adaptive permission set ID.', 64),
            str('name', 'Name', 'Permission set display name.', 255),
            str('permissions', 'Permissions', 'Comma-separated permission codes in the permission set.', 4000),
        ],
    },
    {
        Name: 'User',
        DisplayName: 'User',
        Description: 'Adaptive Planning user accounts (requires User Admin permission).',
        Category: 'Security',
        XMLMethod: 'exportUsers',
        APIPath: '/api/v40#exportUsers',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        OptionalPermission: 'User Admin',
        Fields: [
            pk('id', 'ID', 'Internal Adaptive user ID.', 64),
            str('guid', 'GUID', 'Unique user GUID.', 128),
            str('login', 'Login', 'User login email or username.', 320),
            str('name', 'Name', 'User full display name.', 255),
            str('email', 'Email', 'User email address.', 320),
            str('roleId', 'Role ID', 'Assigned security role ID.', 64, { target: 'Role', field: 'id' }),
            str('groupIds', 'Group IDs', 'Comma-separated assigned user group IDs.', 1024),
            bool('enabled', 'Enabled', 'Whether the user account is active.'),
        ],
    },
    {
        Name: 'Sheet',
        DisplayName: 'Sheet',
        Description: 'Standard, cube, modeled, and HTML sheets (requires sheet export permission).',
        Category: 'Planning Structure',
        XMLMethod: 'exportSheets',
        APIPath: '/api/v40#exportSheets',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        OptionalPermission: 'IMP / MOD',
        Fields: [
            pk('id', 'ID', 'Internal Adaptive sheet ID.', 64),
            str('name', 'Name', 'Sheet display name.', 255),
            str('type', 'Type', 'Sheet type (STANDARD, CUBE, MODELED, or HTML).', 64),
            str('description', 'Description', 'Sheet description text.', 4000),
        ],
    },
    {
        Name: 'TransactionDefinition',
        DisplayName: 'Transaction Definition',
        Description: 'Configured transaction sheet definitions (requires IMP or MANAGE_TX permission).',
        Category: 'Planning Structure',
        XMLMethod: 'exportTransactionDefinition',
        APIPath: '/api/v40#exportTransactionDefinition',
        SupportsPagination: false,
        PaginationType: 'None',
        SupportsIncrementalSync: false,
        OptionalPermission: 'IMP / MANAGE_TX',
        Fields: [
            pk('id', 'ID', 'Internal transaction definition ID or name.', 128),
            str('name', 'Name', 'Transaction definition name.', 255),
            str('code', 'Code', 'Transaction definition code.', 128),
            str('description', 'Description', 'Transaction definition description.', 4000),
        ],
    },
    {
        Name: 'AccountData',
        DisplayName: 'Account Data',
        Description: 'Raw exportData CSV rows across versions (default: all non-virtual versions) with period columns preserved as returned.',
        Category: 'Financial Data',
        XMLMethod: 'exportData',
        APIPath: '/api/v40#exportData',
        SupportsPagination: true,
        PaginationType: 'Cursor',
        SupportsIncrementalSync: false,
        Fields: [
            pk('RowKey', 'Row Key', 'Deterministic composite key (Version|Account Code|Level Name|dimensions).', 700),
            str('Version', 'Version', 'Adaptive version name exported for this row.', 255),
            str('Account Name', 'Account Name', 'Account display name from exportData CSV.', 255),
            str('Account Code', 'Account Code', 'Account code from exportData CSV.', 128),
            str('Level Name', 'Level Name', 'Organization level name from exportData CSV.', 255),
        ],
    },
];

const CATALOG_BY_NAME = new Map<string, AdaptiveCatalogObject>(
    ADAPTIVE_CATALOG_OBJECTS.map((obj) => [obj.Name, obj])
);

export const MODELED_SHEET_PREFIX = 'ModeledSheet:';

/** Looks up a static catalog object by its ExternalName. */
export function getAdaptiveCatalogObject(name: string): AdaptiveCatalogObject | undefined {
    return CATALOG_BY_NAME.get(name);
}

/** Converts a catalog field definition to ExternalFieldSchema for DiscoverFields. */
export function toExternalFieldSchema(field: AdaptiveCatalogField): ExternalFieldSchema {
    return {
        Name: field.Name,
        Label: field.DisplayName,
        Description: field.Description,
        DataType: field.Type,
        IsRequired: field.IsRequired,
        AllowsNull: field.AllowsNull,
        IsPrimaryKey: field.IsPrimaryKey,
        IsUniqueKey: field.IsUniqueKey,
        IsReadOnly: field.IsReadOnly,
        IsForeignKey: Boolean(field.ForeignKeyTarget),
        ForeignKeyTarget: field.ForeignKeyTarget ?? null,
        MaxLength: field.Length ?? null,
    };
}

/** Converts a catalog object definition to IntegrationObjectInfo for GetIntegrationObjects. */
export function toIntegrationObjectInfo(obj: AdaptiveCatalogObject): IntegrationObjectInfo {
    return {
        Name: obj.Name,
        DisplayName: obj.DisplayName,
        Description: obj.Description,
        SupportsWrite: false,
        Fields: obj.Fields.map((f) => ({
            Name: f.Name,
            DisplayName: f.DisplayName,
            Description: f.Description,
            Type: f.Type,
            IsPrimaryKey: f.IsPrimaryKey,
            IsRequired: f.IsRequired,
            IsReadOnly: f.IsReadOnly,
        })),
    };
}
