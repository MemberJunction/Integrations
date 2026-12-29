import { RegisterClass } from '@memberjunction/global';
import { Metadata, RunView, type IMetadataProvider, type UserInfo } from '@memberjunction/core';
import type { MJCompanyIntegrationEntity, MJCredentialEntity, MJIntegrationObjectEntity } from '@memberjunction/core-entities';
import {
    BaseIntegrationConnector,
    BaseRESTIntegrationConnector,
    type RESTAuthContext,
    type RESTResponse,
    type PaginationState,
    type PaginationType,
    type ConnectionTestResult,
    type DefaultFieldMapping,
    type DefaultIntegrationConfig,
    type FetchContext,
    type FetchBatchResult,
    type FetchWarning,
    type ExternalRecord,
    type CRUDResult,
    type CreateRecordContext,
    type UpdateRecordContext,
    type UpsertRecordContext,
    type DeleteRecordContext,
    type GetRecordContext,
    type SearchContext,
    type SearchResult,
    type ListContext,
    type ListResult,
    type IntegrationObjectInfo,
    type ActionGeneratorConfig,
    type ExternalObjectSchema,
    type ExternalFieldSchema,
    type SourceSchemaInfo,
    type SourceFieldInfo,
    type SourceObjectInfo,
    type RateLimitPolicy,
} from '@memberjunction/integration-engine';
import { mergeDeclaredWithSampledFields } from '@memberjunction/connector-schema-merge';

// ─── Types ────────────────────────────────────────────────────────────

/** Parsed HubSpot API credentials */
interface HubSpotCredentials {
    AccessToken: string;
    ApiVersion: string;
}

/** Connection configuration parsed from CompanyIntegration.Configuration JSON */
export interface HubSpotConnectionConfig {
    /** HubSpot Private App access token (API Key auth — Bearer header). */
    AccessToken: string;
    /** API version string. Default: 'v3' */
    ApiVersion: string;

    // ── Optional performance overrides (all have defaults) ──────────
    /** Maximum retries for rate-limited or failed requests. Default: 5 */
    MaxRetries?: number;
    /** HTTP request timeout in milliseconds. Default: 30000 */
    RequestTimeoutMs?: number;
    /** Minimum milliseconds between API requests (HubSpot: 100 req/10s for private apps). Default: 100 */
    MinRequestIntervalMs?: number;
}

/** Extended auth context carrying HubSpot credentials and config */
interface HubSpotAuthContext extends RESTAuthContext {
    Credentials: HubSpotCredentials;
    Config: HubSpotConnectionConfig;
}

/** Configuration for a HubSpot non-CRM endpoint that does not live under /crm/v3/objects. */
interface HubSpotNonCRMObjectConfig {
    name: string;
    label: string;
    description: string;
    apiPath: string;
    write: boolean;
    incremental: boolean;
    pkField: string;
    incrementalParam?: string;
    /**
     * Server-side incremental sync query parameter name.
     * When set and a watermark exists, appended as `&{param}={watermark}` to the request URL.
     * This enables server-side date filtering, which is far more efficient than client-side.
     * When set, client-side date filtering is skipped (server already filtered).
     * Common values: 'updatedAfter' (CMS/Marketing/Files endpoints), 'occurredAfter' (Events).
     */
    serverIncrementalParam?: string;
    /**
     * Query parameters natively supported for filtering GET requests to this endpoint
     * (e.g. `['email', 'archived']` for `/crm/v3/owners`). Used by SearchRecords to pass
     * supported filters server-side (filtering other keys client-side) and by ListRecords
     * as its filter allowlist (when omitted, no non-path filter keys are accepted in
     * ListRecords and callers are directed to SearchRecords).
     */
    searchQueryParams?: readonly string[];
    /**
     * Top-level response key wrapping a single-record GET response when the endpoint does not
     * return the record flat (e.g. `'list'` for `GET /crm/v3/lists/{listId}` which returns
     * `ListFetchResponse` `{ list: { listId, name, ... } }`).
     */
    singleRecordKey?: string;
    /**
     * For parameterized endpoints (apiPath contains {placeholder}):
     * the name of the parent NON_CRM_OBJECTS entry whose records provide
     * the substitution values. The placeholder in apiPath is replaced with
     * the parent record's pkField value. When undefined, the apiPath is
     * used as-is (no placeholder substitution).
     */
    parentObject?: string;
}

/** HubSpot property definition (from /crm/v3/properties/{objectType}) */
interface HubSpotPropertyDef {
    name: string;
    label: string;
    type: string;
    fieldType: string;
    groupName: string;
    description: string;
    hasUniqueValue: boolean;
    calculated: boolean;
    externalOptions: boolean;
    hidden?: boolean;
    modificationMetadata?: {
        readOnlyValue: boolean;
    };
}

// ─── Constants ────────────────────────────────────────────────────────

const HUBSPOT_API_BASE = 'https://api.hubapi.com';
const DEFAULT_API_VERSION = 'v3';

/** Standard date-range and archival filter query parameters supported across HubSpot CMS v3 list endpoints. */
const CMS_STANDARD_FILTER_PARAMS = [
    'createdAt', 'createdAfter', 'createdBefore',
    'updatedAt', 'updatedAfter', 'updatedBefore',
    'archived',
] as const;

/** Maximum retries for rate-limited or failed requests */
const MAX_RETRIES = 5;

/** HTTP request timeout in milliseconds */
const REQUEST_TIMEOUT_MS = 30000;

/** Minimum milliseconds between API requests (HubSpot: 100 req/10s for private apps) */
const MIN_REQUEST_INTERVAL_MS = 100;

/**
 * How far before the start of a scan its watermark is placed. HubSpot documents that a changed record
 * "may take a few moments" to appear in search results, so an edit made just before a scan can be
 * invisible to it. Reading this window again on the next run is cheap.
 */
const SEARCH_INDEX_LAG_MS = 5 * 60_000;

/**
 * How long one fetch may keep passing over archived pages that hold nothing new before it hands back
 * an empty batch. Kept well under the engine's 30-second budget for a single fetch.
 */
const ARCHIVED_SCAN_BUDGET_MS = 10_000;

/**
 * Resume state of an incremental CRM scan, serialized into FetchBatchResult.NextCursor.
 *
 * The scan has two phases because HubSpot has two sources: search returns live records and never
 * archived ones, and the list endpoint returns archived records when asked for them.
 */
interface HubSpotScanCursor {
    Phase: 'live' | 'archived';
    /** Live: the highest hs_object_id already read. Archived: the list endpoint's opaque `after`. */
    Position?: string;
    /** The watermark the scan earns when it finishes (ISO): everything changed before this was read. */
    Watermark?: string;
}

/**
 * Longest search request body to send. HubSpot documents HTTP 400 past 3,000 characters
 * (https://developers.hubspot.com/docs/api-reference/search/guide); the difference is headroom.
 */
const MAX_SEARCH_BODY_CHARS = 2_900;

/** Longest list URL to send. HubSpot documents no limit, but servers and proxies refuse long URLs from about here on. */
const MAX_LIST_URL_CHARS = 2_000;

/** HubSpot's limit of records per v3 CRM object batch read. */
const OBJECTS_PER_BATCH_READ = 100;

/** Properties asked for in one v3 CRM object batch read. */
const PROPERTIES_PER_BATCH_READ = 100;

/** Fields `FlattenHubSpotRecord` fills from the record envelope. They are not CRM properties. */
const ENVELOPE_FIELDS = new Set(['hs_object_id', 'createdat', 'updatedat', 'archived']);

/** HubSpot's limit of inputs per v4 association batch read. */
const ASSOCIATION_PARENTS_PER_BATCH = 100;

/** One parent in a v4 association batch read response. */
interface HubSpotAssociationResult {
    from: { id: string };
    to?: Array<{ toObjectId: number; associationTypes: Array<{ label?: string; typeId: number; category: string }> }>;
    paging?: { next?: { after?: string } };
}

/**
 * A sync fetch that HubSpot refused. `code` is the engine's duck-typed signal that this account has no
 * such object: one warning, no retry, watermark untouched. A host too old to know the code treats the
 * error as an incomplete fetch, which is also safe.
 */
class HubSpotFetchError extends Error {
    constructor(message: string, public readonly Status?: number, public readonly code?: 'OBJECT_UNAVAILABLE') {
        super(message);
        this.name = 'HubSpotFetchError';
    }
}

/**
 * Comprehensive HubSpot object metadata — single source of truth for both
 * action generation and API property requests.
 *
 * CRM objects (contacts, companies, deals, tasks, tickets, products) generate
 * CRUD actions. Activity/ancillary objects (calls, emails, notes, meetings,
 * line_items, quotes, feedback_submissions) are included for property lookups
 * but excluded from action generation via IncludeInActionGeneration: false.
 */
const HUBSPOT_OBJECTS: IntegrationObjectInfo[] = [
    // ── CRM Objects (generate actions) ──────────────────────────────────
    {
        Name: 'contacts', DisplayName: 'Contact',
        Description: 'A person or lead in HubSpot CRM', SupportsWrite: true,
        // Contacts upsert by email — the natural unique key. Drives the idempotent Upsert verb,
        // which defines the contact-create collision race (409 Contact already exists) out of existence.
        UpsertKey: 'email',
        Fields: [
            { Name: 'email', DisplayName: 'Email', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contact email address' },
            { Name: 'firstname', DisplayName: 'First Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contact first name' },
            { Name: 'lastname', DisplayName: 'Last Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contact last name' },
            { Name: 'phone', DisplayName: 'Phone', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contact phone number' },
            { Name: 'mobilephone', DisplayName: 'Mobile Phone', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Mobile phone number' },
            { Name: 'company', DisplayName: 'Company', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Associated company name' },
            { Name: 'jobtitle', DisplayName: 'Job Title', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contact job title' },
            { Name: 'lifecyclestage', DisplayName: 'Lifecycle Stage', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Lifecycle stage (subscriber, lead, opportunity, customer, etc.)' },
            { Name: 'hs_lead_status', DisplayName: 'Lead Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Lead qualification status' },
            { Name: 'address', DisplayName: 'Address', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Street address' },
            { Name: 'city', DisplayName: 'City', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'City' },
            { Name: 'state', DisplayName: 'State', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'State or province' },
            { Name: 'zip', DisplayName: 'Zip', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Postal/zip code' },
            { Name: 'country', DisplayName: 'Country', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Country' },
            { Name: 'website', DisplayName: 'Website', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contact website URL' },
            { Name: 'industry', DisplayName: 'Industry', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Industry' },
            { Name: 'annualrevenue', DisplayName: 'Annual Revenue', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Annual revenue' },
            { Name: 'numberofemployees', DisplayName: 'Number of Employees', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Number of employees' },
            { Name: 'associatedcompanyid', DisplayName: 'Associated Company ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'ID of associated company' },
            { Name: 'notes_last_contacted', DisplayName: 'Last Contacted', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last contacted' },
            { Name: 'notes_last_updated', DisplayName: 'Notes Last Updated', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When notes were last updated' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'hs_last_sales_activity_timestamp', DisplayName: 'Last Engagement Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the contact last engaged with a sales activity' },
            { Name: 'hs_email_optout', DisplayName: 'Email Opt-out', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether contact has opted out of email' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the contact was created' },
            { Name: 'lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'companies', DisplayName: 'Company',
        Description: 'A business organization in HubSpot CRM', SupportsWrite: true,
        Fields: [
            { Name: 'name', DisplayName: 'Company Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company name' },
            { Name: 'domain', DisplayName: 'Domain', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company website domain' },
            { Name: 'industry', DisplayName: 'Industry', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company industry' },
            { Name: 'phone', DisplayName: 'Phone', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company phone number' },
            { Name: 'address', DisplayName: 'Address', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Street address' },
            { Name: 'address2', DisplayName: 'Address Line 2', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Address line 2' },
            { Name: 'city', DisplayName: 'City', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'City' },
            { Name: 'state', DisplayName: 'State', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'State or province' },
            { Name: 'zip', DisplayName: 'Zip', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Postal/zip code' },
            { Name: 'country', DisplayName: 'Country', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Country' },
            { Name: 'website', DisplayName: 'Website', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company website URL' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company description' },
            { Name: 'numberofemployees', DisplayName: 'Employees', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Number of employees' },
            { Name: 'annualrevenue', DisplayName: 'Annual Revenue', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Annual revenue' },
            { Name: 'lifecyclestage', DisplayName: 'Lifecycle Stage', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company lifecycle stage' },
            { Name: 'type', DisplayName: 'Type', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Company type' },
            { Name: 'founded_year', DisplayName: 'Founded Year', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Year the company was founded' },
            { Name: 'is_public', DisplayName: 'Is Public', Type: 'boolean', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Whether the company is publicly traded' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the company was created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'deals', DisplayName: 'Deal',
        Description: 'A sales deal/opportunity in HubSpot CRM', SupportsWrite: true,
        Fields: [
            { Name: 'dealname', DisplayName: 'Deal Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Name of the deal' },
            { Name: 'amount', DisplayName: 'Amount', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Deal value/amount' },
            { Name: 'dealstage', DisplayName: 'Deal Stage', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Current stage in the sales pipeline' },
            { Name: 'pipeline', DisplayName: 'Pipeline', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sales pipeline' },
            { Name: 'closedate', DisplayName: 'Close Date', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Expected close date' },
            { Name: 'dealtype', DisplayName: 'Deal Type', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Type of deal' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Deal description' },
            { Name: 'hs_deal_stage_probability', DisplayName: 'Stage Probability', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Probability based on deal stage' },
            { Name: 'hs_projected_amount', DisplayName: 'Projected Amount', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Projected deal amount' },
            { Name: 'hs_priority', DisplayName: 'Priority', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Deal priority level' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'notes_last_contacted', DisplayName: 'Last Contacted', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last contacted' },
            { Name: 'num_associated_contacts', DisplayName: 'Associated Contacts', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Number of associated contacts' },
            { Name: 'hs_primary_associated_company', DisplayName: 'Primary Company', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'HubSpot ID of the primary associated company' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the deal was created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'tasks', DisplayName: 'Task',
        Description: 'A task/to-do item in HubSpot CRM', SupportsWrite: true,
        Fields: [
            { Name: 'hs_task_subject', DisplayName: 'Subject', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Task subject line' },
            { Name: 'hs_task_body', DisplayName: 'Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Task body/description' },
            { Name: 'hs_task_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Task status (NOT_STARTED, IN_PROGRESS, COMPLETED, etc.)' },
            { Name: 'hs_task_priority', DisplayName: 'Priority', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Task priority level' },
            { Name: 'hs_task_type', DisplayName: 'Type', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Task type (TODO, CALL, EMAIL)' },
            { Name: 'hs_timestamp', DisplayName: 'Due Date', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Task due date/timestamp' },
            { Name: 'hs_task_completion_date', DisplayName: 'Completion Date', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'When the task was completed' },
            { Name: 'hs_queue_membership_ids', DisplayName: 'Queue IDs', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Task queue membership IDs' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the task was created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'tickets', DisplayName: 'Ticket',
        Description: 'A support ticket in HubSpot CRM', SupportsWrite: true,
        Fields: [
            { Name: 'subject', DisplayName: 'Subject', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Ticket subject line' },
            { Name: 'content', DisplayName: 'Content', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Ticket body/content' },
            { Name: 'hs_pipeline', DisplayName: 'Pipeline', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Support pipeline' },
            { Name: 'hs_pipeline_stage', DisplayName: 'Pipeline Stage', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Current pipeline stage' },
            { Name: 'hs_ticket_priority', DisplayName: 'Priority', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Ticket priority level' },
            { Name: 'hs_ticket_category', DisplayName: 'Category', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Ticket category' },
            { Name: 'source_type', DisplayName: 'Source', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'How the ticket was created' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'closed_date', DisplayName: 'Closed Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the ticket was closed' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the ticket was created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'products', DisplayName: 'Product',
        Description: 'A product in the HubSpot product catalog', SupportsWrite: true,
        Fields: [
            { Name: 'name', DisplayName: 'Product Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Product name' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Product description' },
            { Name: 'price', DisplayName: 'Price', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Product unit price' },
            { Name: 'hs_cost_of_goods_sold', DisplayName: 'Cost of Goods Sold', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Cost of goods sold' },
            { Name: 'hs_recurring_billing_period', DisplayName: 'Recurring Billing Period', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Recurring billing period' },
            { Name: 'hs_sku', DisplayName: 'SKU', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Stock keeping unit identifier' },
            { Name: 'tax', DisplayName: 'Tax', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Tax amount' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the product was created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Ancillary Objects (property lookups only, no action generation) ──
    {
        Name: 'line_items', DisplayName: 'Line Item',
        Description: 'A line item on a deal or quote', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Line item name' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Line item description' },
            { Name: 'quantity', DisplayName: 'Quantity', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Quantity' },
            { Name: 'price', DisplayName: 'Price', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Unit price' },
            { Name: 'amount', DisplayName: 'Amount', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Total amount' },
            { Name: 'discount', DisplayName: 'Discount', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Discount amount' },
            { Name: 'tax', DisplayName: 'Tax', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Tax amount' },
            { Name: 'hs_product_id', DisplayName: 'Product ID', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Associated product ID' },
            { Name: 'hs_line_item_currency_code', DisplayName: 'Currency', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Currency code' },
            { Name: 'hs_sku', DisplayName: 'SKU', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Stock keeping unit' },
            { Name: 'hs_cost_of_goods_sold', DisplayName: 'Cost of Goods Sold', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Cost of goods sold' },
            { Name: 'hs_recurring_billing_period', DisplayName: 'Recurring Billing Period', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Recurring billing period' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'quotes', DisplayName: 'Quote',
        Description: 'A sales quote in HubSpot', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_title', DisplayName: 'Title', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Quote title' },
            { Name: 'hs_expiration_date', DisplayName: 'Expiration Date', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Quote expiration date' },
            { Name: 'hs_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Quote status' },
            { Name: 'hs_quote_amount', DisplayName: 'Amount', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Quote total amount' },
            { Name: 'hs_currency', DisplayName: 'Currency', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Currency code' },
            { Name: 'hs_sender_firstname', DisplayName: 'Sender First Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sender first name' },
            { Name: 'hs_sender_lastname', DisplayName: 'Sender Last Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sender last name' },
            { Name: 'hs_sender_email', DisplayName: 'Sender Email', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sender email' },
            { Name: 'hs_sender_company_name', DisplayName: 'Sender Company', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sender company name' },
            { Name: 'hs_language', DisplayName: 'Language', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Quote language' },
            { Name: 'hs_locale', DisplayName: 'Locale', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Quote locale' },
            { Name: 'hs_slug', DisplayName: 'Slug', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'URL slug' },
            { Name: 'hs_public_url_key', DisplayName: 'Public URL Key', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Public URL access key' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Activity Objects (property lookups only, no action generation) ───
    {
        Name: 'calls', DisplayName: 'Call',
        Description: 'A call activity in HubSpot', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_call_title', DisplayName: 'Title', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Call title' },
            { Name: 'hs_call_body', DisplayName: 'Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Call notes/body' },
            { Name: 'hs_call_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Call status' },
            { Name: 'hs_call_direction', DisplayName: 'Direction', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Inbound or outbound' },
            { Name: 'hs_call_duration', DisplayName: 'Duration', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Call duration in ms' },
            { Name: 'hs_call_from_number', DisplayName: 'From Number', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Caller phone number' },
            { Name: 'hs_call_to_number', DisplayName: 'To Number', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Recipient phone number' },
            { Name: 'hs_call_disposition', DisplayName: 'Disposition', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Call outcome disposition' },
            { Name: 'hs_call_recording_url', DisplayName: 'Recording URL', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Call recording URL' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Call timestamp' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'emails', DisplayName: 'Email',
        Description: 'An email activity in HubSpot', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_email_subject', DisplayName: 'Subject', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Email subject' },
            { Name: 'hs_email_text', DisplayName: 'Text Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Plain text body' },
            { Name: 'hs_email_html', DisplayName: 'HTML Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HTML body' },
            { Name: 'hs_email_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Email status' },
            { Name: 'hs_email_direction', DisplayName: 'Direction', Type: 'enum', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Inbound or outbound' },
            { Name: 'hs_email_sender_email', DisplayName: 'Sender Email', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Sender email address' },
            { Name: 'hs_email_sender_firstname', DisplayName: 'Sender First Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Sender first name' },
            { Name: 'hs_email_sender_lastname', DisplayName: 'Sender Last Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Sender last name' },
            { Name: 'hs_email_to_email', DisplayName: 'To Email', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Recipient email address' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Email timestamp' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'notes', DisplayName: 'Note',
        Description: 'A note activity in HubSpot', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_note_body', DisplayName: 'Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Note body content' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Note timestamp' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'hs_attachment_ids', DisplayName: 'Attachment IDs', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Attached file IDs' },
            { Name: 'hs_body_preview', DisplayName: 'Body Preview', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Truncated body preview' },
            { Name: 'hs_body_preview_is_truncated', DisplayName: 'Preview Truncated', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether preview is truncated' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'meetings', DisplayName: 'Meeting',
        Description: 'A meeting activity in HubSpot', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_meeting_title', DisplayName: 'Title', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting title' },
            { Name: 'hs_meeting_body', DisplayName: 'Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting description' },
            { Name: 'hs_meeting_start_time', DisplayName: 'Start Time', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting start time' },
            { Name: 'hs_meeting_end_time', DisplayName: 'End Time', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting end time' },
            { Name: 'hs_meeting_outcome', DisplayName: 'Outcome', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting outcome' },
            { Name: 'hs_meeting_location', DisplayName: 'Location', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting location' },
            { Name: 'hs_meeting_external_url', DisplayName: 'External URL', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'External meeting URL' },
            { Name: 'hs_internal_meeting_notes', DisplayName: 'Internal Notes', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Internal meeting notes' },
            { Name: 'hs_activity_type', DisplayName: 'Activity Type', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Activity type' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'HubSpot owner user ID' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Meeting timestamp' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'feedback_submissions', DisplayName: 'Feedback Submission',
        Description: 'A feedback survey submission in HubSpot', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_survey_id', DisplayName: 'Survey ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Survey ID' },
            { Name: 'hs_survey_name', DisplayName: 'Survey Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Survey name' },
            { Name: 'hs_survey_type', DisplayName: 'Survey Type', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Type of survey' },
            { Name: 'hs_submission_name', DisplayName: 'Submission Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Submission name' },
            { Name: 'hs_content', DisplayName: 'Content', Type: 'text', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Submission content' },
            { Name: 'hs_response_group', DisplayName: 'Response Group', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Response group' },
            { Name: 'hs_sentiment', DisplayName: 'Sentiment', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Response sentiment' },
            { Name: 'hs_survey_channel', DisplayName: 'Channel', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Survey channel' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Submission timestamp' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ══════════════════════════════════════════════════════════════════════
    // CRM: Goal Targets (discovered live via Properties API)
    // ══════════════════════════════════════════════════════════════════════
    {
        Name: 'goal_targets', DisplayName: 'Goal Target',
        Description: 'Target milestone or metric threshold for a goal', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_goal_name', DisplayName: 'Goal Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Associated goal name' },
            { Name: 'hs_target_amount', DisplayName: 'Target Amount', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Target value to achieve' },
            { Name: 'hs_goal_target_kpi_type', DisplayName: 'KPI Type', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'KPI metric type' },
            { Name: 'hs_start_date', DisplayName: 'Start Date', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Goal target start date' },
            { Name: 'hs_end_date', DisplayName: 'End Date', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Goal target end date' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ══════════════════════════════════════════════════════════════════════
    // Non-CRM Objects — field definitions for objects without Properties API
    // ══════════════════════════════════════════════════════════════════════

    // ── Pipelines & Stages ───────────────────────────────────────────────
    {
        Name: 'deal_pipelines', DisplayName: 'Deal Pipeline',
        Description: 'Deal pipeline definitions', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Pipeline ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Pipeline unique identifier' },
            { Name: 'label', DisplayName: 'Label', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Pipeline display label' },
            { Name: 'displayOrder', DisplayName: 'Display Order', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sort order' },
            { Name: 'archived', DisplayName: 'Archived', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether pipeline is archived' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'ticket_pipelines', DisplayName: 'Ticket Pipeline',
        Description: 'Ticket pipeline definitions', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Pipeline ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Pipeline unique identifier' },
            { Name: 'label', DisplayName: 'Label', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Pipeline display label' },
            { Name: 'displayOrder', DisplayName: 'Display Order', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sort order' },
            { Name: 'archived', DisplayName: 'Archived', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether pipeline is archived' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'deal_pipeline_stages', DisplayName: 'Deal Pipeline Stage',
        Description: 'Stages within deal pipelines', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Stage ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Stage unique identifier' },
            { Name: 'label', DisplayName: 'Label', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Stage display name' },
            { Name: 'displayOrder', DisplayName: 'Display Order', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sort order within pipeline' },
            { Name: 'metadata', DisplayName: 'Metadata', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Stage metadata JSON (probability, isClosed)' },
            { Name: 'writePermissions', DisplayName: 'Write Permissions', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Write permission setting' },
            { Name: 'archived', DisplayName: 'Archived', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether stage is archived' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'ticket_pipeline_stages', DisplayName: 'Ticket Pipeline Stage',
        Description: 'Stages within ticket pipelines', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Stage ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Stage unique identifier' },
            { Name: 'label', DisplayName: 'Label', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Stage display name' },
            { Name: 'displayOrder', DisplayName: 'Display Order', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sort order within pipeline' },
            { Name: 'metadata', DisplayName: 'Metadata', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Stage metadata JSON (ticketState)' },
            { Name: 'writePermissions', DisplayName: 'Write Permissions', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Write permission setting' },
            { Name: 'archived', DisplayName: 'Archived', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether stage is archived' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Lists Sub-Resources ──────────────────────────────────────────────
    {
        Name: 'list_memberships', DisplayName: 'List Membership',
        Description: 'Records belonging to a contact or company list', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'recordId', DisplayName: 'Record ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'CRM record ID that is a member' },
            { Name: 'listId', DisplayName: 'List ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: false, Description: 'ID of the parent list' },
            { Name: 'membershipTimestamp', DisplayName: 'Membership Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When the record joined the list' },
            { Name: 'listVersion', DisplayName: 'List Version', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'List version when record was added' },
        ],
    },
    {
        Name: 'list_folders', DisplayName: 'List Folder',
        Description: 'Organizational folders for grouping lists', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'folderId', DisplayName: 'Folder ID', Type: 'number', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Folder unique identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Folder name' },
            { Name: 'parentFolderId', DisplayName: 'Parent Folder ID', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Parent folder ID (0 for root)' },
        ],
    },

    // ── CRM Imports & Exports ────────────────────────────────────────────
    {
        Name: 'crm_imports', DisplayName: 'CRM Import',
        Description: 'Import job history and status', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Import ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Import job identifier' },
            { Name: 'state', DisplayName: 'State', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Import state (STARTED, PROCESSING, DONE, FAILED, CANCELED)' },
            { Name: 'optOutImport', DisplayName: 'Opt Out Import', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether import was opt-out type' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When import was initiated' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When import status last changed' },
        ],
    },
    {
        Name: 'crm_exports', DisplayName: 'CRM Export',
        Description: 'Export job history and status', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Export ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Export task identifier' },
            { Name: 'status', DisplayName: 'Status', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Export status (PENDING, PROCESSING, COMPLETE)' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When export started' },
        ],
    },

    // ── Transactional Email ──────────────────────────────────────────────
    {
        Name: 'transactional_smtp_tokens', DisplayName: 'Transactional SMTP Token',
        Description: 'SMTP API tokens for transactional email sending', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Token ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Token unique identifier' },
            { Name: 'emailAddress', DisplayName: 'Email Address', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Sender email address' },
            { Name: 'createdBy', DisplayName: 'Created By', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'User who created the token' },
            { Name: 'emailCampaignId', DisplayName: 'Email Campaign ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Associated email campaign' },
            { Name: 'campaignName', DisplayName: 'Campaign Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Campaign label for grouping' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
        ],
    },

    // ── HubDB Rows ───────────────────────────────────────────────────────
    {
        Name: 'hubdb_rows', DisplayName: 'HubDB Row',
        Description: 'Row data within a HubDB structured table', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Row ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Row unique identifier' },
            { Name: 'path', DisplayName: 'Path', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'URL path for the row' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Row display name' },
            { Name: 'childTableId', DisplayName: 'Child Table ID', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Nested child table reference' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Automation — Custom Coded Actions ─────────────────────────────────
    {
        Name: 'custom_coded_actions', DisplayName: 'Custom Coded Action',
        Description: 'Developer-created workflow extension action definitions', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Action ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Action definition identifier' },
            { Name: 'actionUrl', DisplayName: 'Action URL', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Webhook URL for action execution' },
            { Name: 'published', DisplayName: 'Published', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether action is published' },
            { Name: 'revisionId', DisplayName: 'Revision ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Current revision identifier' },
            { Name: 'archivedAt', DisplayName: 'Archived At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When archived (null if active)' },
        ],
    },

    // ── Files — Folders ──────────────────────────────────────────────────
    {
        Name: 'file_folders', DisplayName: 'File Folder',
        Description: 'File manager folder structure', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Folder ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Folder unique identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Folder name' },
            { Name: 'path', DisplayName: 'Path', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Full path to the folder' },
            { Name: 'parentFolderId', DisplayName: 'Parent Folder ID', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Parent folder for nesting' },
            { Name: 'archived', DisplayName: 'Archived', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether folder is archived' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Account & Settings ───────────────────────────────────────────────
    {
        Name: 'account_info', DisplayName: 'Account Info',
        Description: 'HubSpot portal account details and configuration', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'portalId', DisplayName: 'Portal ID', Type: 'number', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot portal (account) ID' },
            { Name: 'accountType', DisplayName: 'Account Type', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Account/subscription type' },
            { Name: 'timeZone', DisplayName: 'Time Zone', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Portal default time zone' },
            { Name: 'companyCurrency', DisplayName: 'Company Currency', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Default currency code' },
            { Name: 'additionalCurrencies', DisplayName: 'Additional Currencies', Type: 'text', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Enabled additional currencies' },
            { Name: 'utcOffset', DisplayName: 'UTC Offset', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'UTC offset string' },
            { Name: 'utcOffsetMilliseconds', DisplayName: 'UTC Offset (ms)', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'UTC offset in milliseconds' },
            { Name: 'uiDomain', DisplayName: 'UI Domain', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Portal UI domain' },
            { Name: 'dataHostingLocation', DisplayName: 'Data Hosting Location', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Data residency region' },
        ],
    },
    {
        Name: 'api_usage', DisplayName: 'API Usage',
        Description: 'Daily API call usage statistics', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'name', DisplayName: 'App Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Private app name' },
            { Name: 'usageCount', DisplayName: 'Usage Count', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Number of API calls' },
            { Name: 'currentUsage', DisplayName: 'Current Usage', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Current usage for the period' },
            { Name: 'collectedAt', DisplayName: 'Collected At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When data was collected' },
            { Name: 'fetchStatus', DisplayName: 'Fetch Status', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Status of the data fetch' },
            { Name: 'resetsAt', DisplayName: 'Resets At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When usage counter resets' },
        ],
    },
    {
        Name: 'portal_users', DisplayName: 'Portal User',
        Description: 'HubSpot portal users with role and team assignments', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'User ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'User unique identifier' },
            { Name: 'email', DisplayName: 'Email', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'User email address' },
            { Name: 'roleId', DisplayName: 'Role ID', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned role identifier' },
            { Name: 'primaryTeamId', DisplayName: 'Primary Team ID', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Primary team assignment' },
            { Name: 'superAdmin', DisplayName: 'Super Admin', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether user is a super admin' },
        ],
    },
    {
        Name: 'user_roles', DisplayName: 'User Role',
        Description: 'Portal user role definitions', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Role ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Role unique identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: false, Description: 'Role name' },
            { Name: 'requiresBillingWrite', DisplayName: 'Requires Billing Write', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether role requires billing write' },
        ],
    },
    {
        Name: 'business_units', DisplayName: 'Business Unit',
        Description: 'Business unit partitions within a portal', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Business Unit ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Business unit identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: false, Description: 'Business unit name' },
            { Name: 'logoMetadata', DisplayName: 'Logo Metadata', Type: 'text', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Logo configuration JSON' },
        ],
    },
    {
        Name: 'currencies', DisplayName: 'Currency',
        Description: 'Exchange rate and currency settings', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Exchange Rate ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Exchange rate record identifier' },
            { Name: 'fromCurrencyCode', DisplayName: 'From Currency', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Source currency code (ISO 4217)' },
            { Name: 'toCurrencyCode', DisplayName: 'To Currency', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Target currency code (ISO 4217)' },
            { Name: 'conversionRate', DisplayName: 'Conversion Rate', Type: 'number', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Exchange rate value' },
            { Name: 'effectiveTimestamp', DisplayName: 'Effective At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When rate became effective' },
            { Name: 'visible', DisplayName: 'Visible', Type: 'boolean', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Whether currency pair is visible' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Conversations ────────────────────────────────────────────────────
    {
        Name: 'conversation_inboxes', DisplayName: 'Conversation Inbox',
        Description: 'Conversations inbox definitions', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Inbox ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Inbox unique identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: false, Description: 'Inbox name' },
            { Name: 'archived', DisplayName: 'Archived', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether inbox is archived' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'conversation_inbox_channels', DisplayName: 'Conversation Inbox Channel',
        Description: 'Communication channels attached to a conversations inbox', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'channelId', DisplayName: 'Channel ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Channel unique identifier' },
            { Name: 'channelAccountId', DisplayName: 'Channel Account ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Account ID for the channel' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Channel display name' },
            { Name: 'type', DisplayName: 'Type', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Channel type (EMAIL, CHAT, FORM)' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'conversation_custom_channels', DisplayName: 'Conversation Custom Channel',
        Description: 'Developer-registered custom communication channels', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Channel ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Custom channel identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Channel display name' },
            { Name: 'webhookUrl', DisplayName: 'Webhook URL', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Webhook URL for receiving messages' },
            { Name: 'channelAccountConnectUrl', DisplayName: 'Connect URL', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'URL for connecting channel accounts' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Timeline Events ──────────────────────────────────────────────────
    {
        Name: 'timeline_event_templates', DisplayName: 'Timeline Event Template',
        Description: 'Custom timeline event type definitions', SupportsWrite: true, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Template ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Event template identifier' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Template name' },
            { Name: 'objectType', DisplayName: 'Object Type', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'CRM object type this event applies to' },
            { Name: 'headerTemplate', DisplayName: 'Header Template', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Handlebars template for event header' },
            { Name: 'detailTemplate', DisplayName: 'Detail Template', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Handlebars template for event detail' },
            { Name: 'createdAt', DisplayName: 'Created At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'updatedAt', DisplayName: 'Updated At', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Analytics / Legacy ───────────────────────────────────────────────
    {
        Name: 'email_campaigns_legacy', DisplayName: 'Email Campaign (Legacy)',
        Description: 'Email campaign tracking and analytics', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'id', DisplayName: 'Campaign ID', Type: 'string', IsRequired: true, IsReadOnly: true, IsPrimaryKey: true, Description: 'Campaign unique identifier' },
            { Name: 'appId', DisplayName: 'App ID', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'App that created the campaign' },
            { Name: 'appName', DisplayName: 'App Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'App display name' },
            { Name: 'contentId', DisplayName: 'Content ID', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Associated content identifier' },
            { Name: 'subject', DisplayName: 'Subject', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Email subject line' },
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Campaign name' },
            { Name: 'type', DisplayName: 'Type', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Campaign type' },
            { Name: 'numIncluded', DisplayName: 'Num Included', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Number of recipients included' },
            { Name: 'numQueued', DisplayName: 'Num Queued', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Number of emails queued' },
            { Name: 'subType', DisplayName: 'Sub Type', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Campaign sub-type' },
            { Name: 'lastUpdatedTime', DisplayName: 'Last Updated', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last updated' },
        ],
    },

    // ── Missing T1 CRM objects (in STANDARD_OBJECTS but not previously listed here) ─

    {
        Name: 'leads', DisplayName: 'Lead',
        Description: 'A prospective buyer in the lead pipeline (separate from contact lifecycle stage)', SupportsWrite: true,
        Fields: [
            { Name: 'hs_lead_label', DisplayName: 'Lead Label', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Display label for the lead' },
            { Name: 'hs_is_enrolled_in_sequence', DisplayName: 'Enrolled in Sequence', Type: 'boolean', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Whether enrolled in a sequence' },
            { Name: 'hs_lead_status', DisplayName: 'Lead Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Lead qualification status' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Engagement / Activity objects ────────────────────────────────────
    {
        Name: 'communications', DisplayName: 'Communication',
        Description: 'SMS, WhatsApp, and LinkedIn messages logged as CRM engagements', SupportsWrite: true,
        Fields: [
            { Name: 'hs_communication_channel_type', DisplayName: 'Channel Type', Type: 'enum', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Channel (SMS, WHATS_APP, LINKEDIN_MESSAGE)' },
            { Name: 'hs_communication_body', DisplayName: 'Body', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Message body' },
            { Name: 'hs_communication_logged_from', DisplayName: 'Logged From', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Source of the logged communication' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'When the communication occurred' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'postal_mail', DisplayName: 'Postal Mail',
        Description: 'Physical mail logged as a CRM engagement', SupportsWrite: true,
        Fields: [
            { Name: 'hs_body_preview', DisplayName: 'Body Preview', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Preview of the mail content' },
            { Name: 'hs_timestamp', DisplayName: 'Timestamp', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'When the mail was sent' },
            { Name: 'hs_postal_mail_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Delivery status' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Commerce objects ─────────────────────────────────────────────────
    {
        Name: 'invoices', DisplayName: 'Invoice',
        Description: 'Billing invoice records in HubSpot Commerce', SupportsWrite: true,
        Fields: [
            { Name: 'hs_invoice_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Invoice status (DRAFT, OUTSTANDING, PAID, VOIDED)' },
            { Name: 'hs_number', DisplayName: 'Invoice Number', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Invoice number' },
            { Name: 'hs_due_date', DisplayName: 'Due Date', Type: 'date', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Payment due date' },
            { Name: 'hs_currency_code', DisplayName: 'Currency', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'ISO currency code' },
            { Name: 'hs_invoice_total_amount', DisplayName: 'Total Amount', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Total invoice amount' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'subscriptions', DisplayName: 'Commerce Subscription',
        Description: 'Recurring commerce subscriptions', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Subscription status (ACTIVE, CANCELLED, PAST_DUE, etc.)' },
            { Name: 'hs_billing_start_date', DisplayName: 'Billing Start', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When billing started' },
            { Name: 'hs_recurring_billing_period', DisplayName: 'Billing Period', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Billing frequency period' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'discounts', DisplayName: 'Discount',
        Description: 'Discount line items applied to commerce transactions', SupportsWrite: true,
        Fields: [
            { Name: 'hs_label', DisplayName: 'Label', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Discount label' },
            { Name: 'hs_discount_percentage', DisplayName: 'Discount %', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Percentage discount amount' },
            { Name: 'hs_value', DisplayName: 'Value', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Fixed discount value' },
            { Name: 'hs_type', DisplayName: 'Type', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Discount type (PERCENT or FIXED_AMOUNT)' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'fees', DisplayName: 'Fee',
        Description: 'Fee line items applied to commerce transactions', SupportsWrite: true,
        Fields: [
            { Name: 'hs_label', DisplayName: 'Label', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Fee label' },
            { Name: 'hs_value', DisplayName: 'Value', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Fee amount' },
            { Name: 'hs_type', DisplayName: 'Type', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Fee type (PERCENT or FIXED_AMOUNT)' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'taxes', DisplayName: 'Tax',
        Description: 'Tax line items applied to commerce transactions', SupportsWrite: true,
        Fields: [
            { Name: 'hs_label', DisplayName: 'Label', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Tax label' },
            { Name: 'hs_rate', DisplayName: 'Rate', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Tax rate percentage' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'commerce_payments', DisplayName: 'Commerce Payment',
        Description: 'Payment records for commerce transactions', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_payment_amount', DisplayName: 'Amount', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Payment amount' },
            { Name: 'hs_payment_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Payment status' },
            { Name: 'hs_payment_date', DisplayName: 'Payment Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When payment was made' },
            { Name: 'hs_currency_code', DisplayName: 'Currency', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'ISO currency code' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'users', DisplayName: 'CRM User',
        Description: 'HubSpot user records exposed via CRM API (distinct from portal settings users)', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_email', DisplayName: 'Email', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'User email address' },
            { Name: 'hs_given_name', DisplayName: 'First Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'First name' },
            { Name: 'hs_family_name', DisplayName: 'Last Name', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Last name' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'orders', DisplayName: 'Order',
        Description: 'Commerce order records', SupportsWrite: true,
        Fields: [
            { Name: 'hs_order_name', DisplayName: 'Order Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Name of the order' },
            { Name: 'hs_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Order status' },
            { Name: 'hs_fulfillment_status', DisplayName: 'Fulfillment Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Fulfillment status' },
            { Name: 'hs_currency_code', DisplayName: 'Currency', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'ISO currency code' },
            { Name: 'hs_total_price', DisplayName: 'Total Price', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Total order price' },
            { Name: 'hs_source_store', DisplayName: 'Source Store', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Source store/channel' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'carts', DisplayName: 'Cart',
        Description: 'Shopping cart records for commerce', SupportsWrite: true,
        Fields: [
            { Name: 'hs_cart_name', DisplayName: 'Cart Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Cart name or identifier' },
            { Name: 'hs_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Cart status (OPEN, CONVERTED, ABANDONED)' },
            { Name: 'hs_total_price', DisplayName: 'Total Price', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Total cart value' },
            { Name: 'hs_currency_code', DisplayName: 'Currency', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'ISO currency code' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Marketing ────────────────────────────────────────────────────────
    {
        Name: 'marketing_events', DisplayName: 'Marketing Event',
        Description: 'Virtual or in-person events tracked in HubSpot', SupportsWrite: true,
        Fields: [
            { Name: 'eventName', DisplayName: 'Event Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Name of the marketing event' },
            { Name: 'eventType', DisplayName: 'Event Type', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Type of event (WEBINAR, CONFERENCE, etc.)' },
            { Name: 'eventOrganizer', DisplayName: 'Organizer', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Event organizer name' },
            { Name: 'eventUrl', DisplayName: 'Event URL', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Link to the event' },
            { Name: 'startDateTime', DisplayName: 'Start Date/Time', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Event start date and time' },
            { Name: 'endDateTime', DisplayName: 'End Date/Time', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Event end date and time' },
            { Name: 'registrants', DisplayName: 'Registrants', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Number of registered attendees' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── Activatable Objects (Object Library) ─────────────────────────────
    {
        Name: 'services', DisplayName: 'Service',
        Description: 'Service offerings tracked in HubSpot (activatable object)', SupportsWrite: true,
        Fields: [
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Service name' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Service description' },
            { Name: 'price', DisplayName: 'Price', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Service price' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'courses', DisplayName: 'Course',
        Description: 'Educational courses tracked in HubSpot (activatable object)', SupportsWrite: true,
        Fields: [
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Course name' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Course description' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'listings', DisplayName: 'Listing',
        Description: 'Property or product listings (activatable object)', SupportsWrite: true,
        Fields: [
            { Name: 'name', DisplayName: 'Name', Type: 'string', IsRequired: true, IsReadOnly: false, IsPrimaryKey: false, Description: 'Listing name' },
            { Name: 'description', DisplayName: 'Description', Type: 'text', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Listing description' },
            { Name: 'price', DisplayName: 'Price', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Listing price' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'appointments', DisplayName: 'Appointment',
        Description: 'Scheduled appointments (activatable object)', SupportsWrite: true,
        Fields: [
            { Name: 'hs_appointment_name', DisplayName: 'Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Appointment name' },
            { Name: 'hs_appointment_start', DisplayName: 'Start', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Appointment start time' },
            { Name: 'hs_appointment_end', DisplayName: 'End', Type: 'datetime', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Appointment end time' },
            { Name: 'hs_appointment_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Appointment status' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },

    // ── System / Other CRM ───────────────────────────────────────────────
    {
        Name: 'projects', DisplayName: 'Project',
        Description: 'Project records in HubSpot CRM', SupportsWrite: true,
        Fields: [
            { Name: 'hs_project_name', DisplayName: 'Project Name', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Name of the project' },
            { Name: 'hs_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Project status' },
            { Name: 'hs_start_date', DisplayName: 'Start Date', Type: 'date', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Project start date' },
            { Name: 'hs_due_date', DisplayName: 'Due Date', Type: 'date', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Project due date' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'deal_splits', DisplayName: 'Deal Split',
        Description: 'Revenue split allocations across deal owners', SupportsWrite: true,
        Fields: [
            { Name: 'hs_split_percentage', DisplayName: 'Split %', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Percentage of deal revenue attributed to this split' },
            { Name: 'hs_split_amount', DisplayName: 'Split Amount', Type: 'number', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Calculated split amount' },
            { Name: 'hs_deal_id', DisplayName: 'Deal ID', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Associated deal ID' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Owner receiving the split credit' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'transcriptions', DisplayName: 'Transcription',
        Description: 'Call transcription records (auto-generated by HubSpot AI, read-only)', SupportsWrite: false, IncludeInActionGeneration: false,
        Fields: [
            { Name: 'hs_call_id', DisplayName: 'Call ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'ID of the associated call' },
            { Name: 'hs_transcript_text', DisplayName: 'Transcript', Type: 'text', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Full call transcript text' },
            { Name: 'hs_language', DisplayName: 'Language', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'Detected transcript language' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
    {
        Name: 'contracts', DisplayName: 'Contract',
        Description: 'Contract records in HubSpot CRM', SupportsWrite: true,
        Fields: [
            { Name: 'hs_title', DisplayName: 'Title', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contract title' },
            { Name: 'hs_contract_status', DisplayName: 'Status', Type: 'enum', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contract status (DRAFT, SENT, SIGNED, etc.)' },
            { Name: 'hs_effective_date', DisplayName: 'Effective Date', Type: 'date', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Date the contract takes effect' },
            { Name: 'hs_expiration_date', DisplayName: 'Expiration Date', Type: 'date', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Contract expiration date' },
            { Name: 'hs_total_contract_value', DisplayName: 'Total Value', Type: 'number', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Total contract value' },
            { Name: 'hubspot_owner_id', DisplayName: 'Owner', Type: 'string', IsRequired: false, IsReadOnly: false, IsPrimaryKey: false, Description: 'Assigned owner user ID' },
            { Name: 'hs_object_id', DisplayName: 'Object ID', Type: 'string', IsRequired: false, IsReadOnly: true, IsPrimaryKey: true, Description: 'HubSpot internal object ID' },
            { Name: 'createdate', DisplayName: 'Created Date', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When created' },
            { Name: 'hs_lastmodifieddate', DisplayName: 'Last Modified', Type: 'datetime', IsRequired: false, IsReadOnly: true, IsPrimaryKey: false, Description: 'When last modified' },
        ],
    },
];

// ─── Connector ────────────────────────────────────────────────────────

/**
 * Connector for HubSpot CRM via the HubSpot REST API v3.
 *
 * Extends BaseRESTIntegrationConnector to leverage metadata-driven object/field
 * discovery from IntegrationEngineBase cache and generic pagination handling.
 *
 * Uses Bearer token authentication with a HubSpot Private App access token (API Key auth).
 * Supports cursor-based pagination and automatic response flattening.
 *
 * Configuration JSON (on CompanyIntegration) supports optional rate limit overrides:
 * {
 *   "accessToken": "...",
 *   "MaxRetries": 5,              // optional, default: 5
 *   "RequestTimeoutMs": 30000,    // optional, default: 30000
 *   "MinRequestIntervalMs": 100   // optional, default: 100
 * }
 *
 * Supports full CRUD: Get, Create, Update, Delete, Search, and List operations
 * on all HubSpot CRM object types.
 */
// Primary key follows the catalog convention (className == npm package name;
// see scripts/build-connectors-catalog.mjs) — instance discovery reports the
// package name, so the legacy bare key never matched and the catalog card
// never flipped to installed. The legacy alias stays registered so existing
// tenant Integration rows (ClassName='HubSpotConnector') keep resolving until
// their delta migration runs.
@RegisterClass(BaseIntegrationConnector, '@memberjunction/connector-hubspot')
@RegisterClass(BaseIntegrationConnector, 'HubSpotConnector')
export class HubSpotConnector extends BaseRESTIntegrationConnector {

    /** Timestamp of the last API request, used for throttling */
    private lastRequestTime = 0;

    /** Resolved config (populated after first Authenticate call) */
    private _config: HubSpotConnectionConfig | null = null;

    /** Cached auth context — reused within a session to avoid redundant credential loads */
    private _cachedAuth: RESTAuthContext | null = null;

    /** Cache of resolved default association typeIds, keyed by `${fromType}/${toType}`. */
    private _assocTypeIdCache = new Map<string, number>();

    // ── Per-instance config accessors (fall back to module-level defaults) ──
    private get effectiveMaxRetries(): number { return this._config?.MaxRetries ?? MAX_RETRIES; }
    private get effectiveRequestTimeoutMs(): number { return this._config?.RequestTimeoutMs ?? REQUEST_TIMEOUT_MS; }
    private get effectiveMinRequestIntervalMs(): number { return this._config?.MinRequestIntervalMs ?? MIN_REQUEST_INTERVAL_MS; }

    // ─── Capability Getters ──────────────────────────────────────────────

    public override get SupportsCreate(): boolean { return true; }
    public override get SupportsUpdate(): boolean { return true; }
    public override get SupportsUpsert(): boolean { return true; }
    public override get SupportsDelete(): boolean { return true; }
    public override get SupportsSearch(): boolean { return true; }
    public override get SupportsListing(): boolean { return true; }

    public override get IntegrationName(): string { return 'HubSpot'; }

    // ─── §7 sync-efficiency contract (HubSpot = the full reference implementation) ──────────
    // The engine consumes these for adaptive rate limiting, peak parallelization, and precise 429
    // back-off. HubSpot's public limit is ~100-110 requests / 10s per Private App; the connector's
    // MinRequestIntervalMs (default 100ms) is the sustained pace.

    /** ~10 req/s sustained (honors MinRequestIntervalMs config) with a ~100-request burst window. */
    public override get RateLimitPolicy(): RateLimitPolicy {
        const interval = this.effectiveMinRequestIntervalMs;
        return {
            TokensPerSec: Math.max(1, Math.round(1000 / (interval > 0 ? interval : 100))),
            Burst: 100,
            ThrottleBackoffFactor: 0.5,
        };
    }

    /** HubSpot rate-limits on a rolling 10-second window; on a 429 that escaped internal retries, back off ~10s. */
    public override ExtractRetryAfterMs(error: unknown): number | undefined {
        const msg = error instanceof Error ? error.message : String(error);
        return /\b429\b|rate.?limit|too many requests/i.test(msg) ? 10_000 : undefined;
    }

    /** HubSpot tolerates modest object-level parallelism; the engine's AIMD controller ramps toward this, with the token-bucket as the real backstop. */
    public override get MaxConcurrencyHint(): number { return 4; }

    // ─── Action Metadata ─────────────────────────────────────────────────

    public override GetIntegrationObjects(): IntegrationObjectInfo[] {
        return HUBSPOT_OBJECTS;
    }

    public override GetActionGeneratorConfig(): ActionGeneratorConfig | null {
        const config = super.GetActionGeneratorConfig();
        if (!config) return null;
        config.IconClass = 'fa-brands fa-hubspot';
        config.CreateCategory = false; // HubSpot category already exists in metadata/action-categories
        return config;
    }

    // ─── Live API Discovery ─────────────────────────────────────────────

    /** Known standard HubSpot CRM object type IDs → API names. */
    /**
     * All standard CRM object type IDs → names.
     * Fields discovered live via /crm/v3/properties/{objectType}.
     * All support: GET, POST, PATCH, DELETE, search (incremental via hs_lastmodifieddate).
     */
    private static readonly STANDARD_OBJECTS: Record<string, string> = {
        // Core CRM
        '0-1': 'contacts', '0-2': 'companies', '0-3': 'deals', '0-4': 'leads',
        '0-5': 'tickets', '0-7': 'products', '0-8': 'line_items',
        // Activities
        '0-18': 'communications', '0-19': 'feedback_submissions',
        '0-27': 'tasks', '0-46': 'notes', '0-47': 'meetings',
        '0-48': 'calls', '0-49': 'emails', '0-116': 'postal_mail',
        // Commerce
        '0-14': 'quotes', '0-53': 'invoices', '0-69': 'subscriptions',
        '0-74': 'goal_targets', '0-84': 'discounts', '0-85': 'fees',
        '0-86': 'taxes', '0-101': 'commerce_payments', '0-115': 'users',
        '0-123': 'orders', '0-142': 'carts',
        // Marketing (CRM-backed)
        '0-54': 'marketing_events',
        // Activatable (Object Library)
        '0-162': 'services', '0-410': 'courses', '0-420': 'listings',
        '0-421': 'appointments',
        // System / Other CRM
        // NOTE: deal_splits (0-72), transcriptions (0-150), contracts (0-155) objectTypeIds
        // are confirmed from the HubSpot API catalog as of April 2026 but have not been
        // independently verified against a live account. partner_clients, partner_services,
        // and subscription_lifecycle have TBD objectTypeIds — discovered dynamically via schemas API.
        '0-970': 'projects', '0-72': 'deal_splits', '0-150': 'transcriptions',
        '0-155': 'contracts', '0-136': 'goals',
    };

    /**
     * Non-CRM API endpoints that don't follow the /crm/v3/objects pattern.
     * Fields cannot be discovered via /crm/v3/properties — discovered dynamically
     * by fetching one record and inferring fields from the response.
     */
    private static readonly NON_CRM_OBJECTS: readonly HubSpotNonCRMObjectConfig[] = [
        // ── CRM Config ───────────────────────────────────────────────────
        { name: 'owners', label: 'Owners', description: 'HubSpot users who own records', apiPath: '/crm/v3/owners', write: false, incremental: true, pkField: 'id', searchQueryParams: ['email', 'archived'] },
        { name: 'deal_pipelines', label: 'Deal Pipelines', description: 'Deal pipeline definitions and stages', apiPath: '/crm/v3/pipelines/deals', write: true, incremental: false, pkField: 'id' },
        { name: 'ticket_pipelines', label: 'Ticket Pipelines', description: 'Ticket pipeline definitions and stages', apiPath: '/crm/v3/pipelines/tickets', write: true, incremental: false, pkField: 'id' },
        { name: 'forecasts', label: 'Forecasts', description: 'CRM sales forecasts', apiPath: '/crm/v3/forecasts', write: false, incremental: false, pkField: 'id' },
        // Pipeline stages — parameterized; falls back to DB fields
        { name: 'deal_pipeline_stages', label: 'Deal Pipeline Stages', description: 'Stages within deal pipelines', apiPath: '/crm/v3/pipelines/deals/{pipelineId}/stages', write: true, incremental: false, pkField: 'id', parentObject: 'deal_pipelines' },
        { name: 'ticket_pipeline_stages', label: 'Ticket Pipeline Stages', description: 'Stages within ticket pipelines', apiPath: '/crm/v3/pipelines/tickets/{pipelineId}/stages', write: true, incremental: false, pkField: 'id', parentObject: 'ticket_pipelines' },
        // Lists v3 — The legacy v1 Contact Lists API sunsets April 30, 2026.
        // This connector correctly uses the v3 endpoint which is the migration target.
        { name: 'lists', label: 'Lists', description: 'Contact and company lists', apiPath: '/crm/v3/lists', write: true, incremental: true, pkField: 'listId', singleRecordKey: 'list', searchQueryParams: ['listIds'] },
        // List memberships — parameterized; fan-out across all lists
        { name: 'list_memberships', label: 'List Memberships', description: 'Records belonging to a list', apiPath: '/crm/v3/lists/{listId}/memberships', write: true, incremental: false, pkField: 'recordId', parentObject: 'lists' },
        { name: 'list_folders', label: 'List Folders', description: 'Organizational folders for lists', apiPath: '/crm/v3/lists/folders', write: true, incremental: false, pkField: 'id', searchQueryParams: ['folderId'] },
        // CRM Imports & Exports
        { name: 'crm_imports', label: 'CRM Imports', description: 'Import job history and status', apiPath: '/crm/v3/imports', write: false, incremental: true, pkField: 'id' },
        { name: 'crm_exports', label: 'CRM Exports', description: 'Export job history and status', apiPath: '/crm/v3/exports/export/async', write: false, incremental: false, pkField: 'id' },

        // ── Marketing ────────────────────────────────────────────────────
        { name: 'marketing_emails', label: 'Marketing Emails', description: 'Marketing email campaigns', apiPath: '/marketing/v3/emails', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: [...CMS_STANDARD_FILTER_PARAMS, 'type', 'isPublished', 'campaign'] },
        { name: 'campaigns', label: 'Campaigns', description: 'Marketing campaign tracking', apiPath: '/marketing/v3/campaigns', write: false, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: ['name'] },
        // Forms v3 — DEVELOPER_PREVIEW status in HubSpot API catalog. Use for listing/reading;
        // creating forms programmatically may not be supported in all plans.
        { name: 'forms', label: 'Forms', description: 'HubSpot forms for lead capture', apiPath: '/marketing/v3/forms', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: ['archived', 'formTypes'] },
        // Form submissions — legacy v1 endpoint; parameterized (requires formGuid); falls back to DB fields
        { name: 'form_submissions', label: 'Form Submissions', description: 'Submitted form data across all forms', apiPath: '/form-integrations/v1/submissions/forms', write: false, incremental: true, pkField: 'submittedAt' },
        // Transactional email — v3 SMTP tokens for single-send (legacy Transactional Single Send)
        { name: 'transactional_smtp_tokens', label: 'Transactional SMTP Tokens', description: 'SMTP API tokens for transactional email', apiPath: '/marketing/v3/transactional/smtp-tokens', write: true, incremental: false, pkField: 'id', searchQueryParams: ['campaignName', 'emailCampaignId'] },
        // Single-send v4 — separate from the v3 SMTP token endpoint; DEVELOPER_PREVIEW in catalog
        { name: 'single_send_v4', label: 'Single Send (v4)', description: 'Single-send transactional email via Marketing API v4', apiPath: '/marketing/v4/email/single-send', write: true, incremental: false, pkField: 'id' },
        // Ads
        { name: 'ad_campaigns', label: 'Ad Campaigns', description: 'Advertising campaigns across ad networks', apiPath: '/marketing/v3/ads/campaigns', write: false, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter' },
        { name: 'ad_accounts', label: 'Ad Accounts', description: 'Connected advertising accounts', apiPath: '/marketing/v3/ads/accounts', write: false, incremental: false, pkField: 'id' },

        // ── CMS ──────────────────────────────────────────────────────────
        { name: 'site_pages', label: 'Site Pages', description: 'CMS website pages', apiPath: '/cms/v3/pages/site-pages', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'landing_pages', label: 'Landing Pages', description: 'CMS landing pages', apiPath: '/cms/v3/pages/landing-pages', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'blog_posts', label: 'Blog Posts', description: 'CMS blog posts', apiPath: '/cms/v3/blogs/posts', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'blog_authors', label: 'Blog Authors', description: 'CMS blog author profiles', apiPath: '/cms/v3/blogs/authors', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'blog_tags', label: 'Blog Tags', description: 'CMS blog tag taxonomy', apiPath: '/cms/v3/blogs/tags', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'blog_settings', label: 'Blog Settings', description: 'CMS blog configuration', apiPath: '/cms/v3/blogs/settings', write: false, incremental: false, pkField: 'id' },
        { name: 'domains', label: 'Domains', description: 'Connected domains', apiPath: '/cms/v3/domains', write: false, incremental: false, pkField: 'id', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'url_mappings', label: 'URL Mappings', description: 'CMS URL mapping rules', apiPath: '/cms/v3/url-redirects/mapping', write: true, incremental: false, pkField: 'id' },
        { name: 'url_redirects', label: 'URL Redirects', description: 'URL redirect rules', apiPath: '/cms/v3/url-redirects', write: true, incremental: false, pkField: 'id', searchQueryParams: CMS_STANDARD_FILTER_PARAMS },
        { name: 'site_search', label: 'Site Search', description: 'CMS site search index results', apiPath: '/cms/v3/site-search/search', write: false, incremental: false, pkField: 'id', searchQueryParams: ['q', 'type', 'domain', 'pathPrefix', 'matchPrefix', 'language', 'groupId', 'tableId', 'hubdbQuery'] },
        { name: 'source_code', label: 'Source Code', description: 'CMS theme and template source files', apiPath: '/cms/v3/source-code/environment/published', write: true, incremental: false, pkField: 'path' },
        { name: 'media_bridge', label: 'Media Bridge', description: 'External media provider bridge objects', apiPath: '/cms/v3/media-bridge/objects', write: true, incremental: false, pkField: 'id' },
        { name: 'hubdb_tables', label: 'HubDB Tables', description: 'HubDB structured data tables', apiPath: '/cms/v3/hubdb/tables', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: [...CMS_STANDARD_FILTER_PARAMS, 'contentType'] },
        // HubDB rows — parameterized; fan-out across all HubDB tables
        { name: 'hubdb_rows', label: 'HubDB Rows', description: 'Row data within HubDB tables', apiPath: '/cms/v3/hubdb/tables/{tableIdOrName}/rows', write: true, incremental: false, pkField: 'id', parentObject: 'hubdb_tables' },

        // ── Automation ───────────────────────────────────────────────────
        // v3/workflows is the standard listing endpoint
        { name: 'workflows', label: 'Workflows', description: 'Automation workflows', apiPath: '/automation/v3/workflows', write: false, incremental: false, pkField: 'id' },
        // v4/actions — custom coded actions (requires appId); falls back to DB fields
        { name: 'custom_coded_actions', label: 'Custom Coded Actions', description: 'Developer-created workflow extension actions', apiPath: '/automation/v4/actions/{appId}', write: true, incremental: false, pkField: 'id', searchQueryParams: ['archived'] },

        // ── Events ───────────────────────────────────────────────────────
        { name: 'behavioral_events', label: 'Behavioral Events', description: 'Custom behavioral event completions', apiPath: '/events/v3/events', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'occurredAfter', searchQueryParams: ['eventType', 'objectType', 'objectId', 'occurredAfter', 'occurredBefore', 'id'] },
        { name: 'event_definitions', label: 'Event Definitions', description: 'Custom event type definitions', apiPath: '/events/v3/event-definitions', write: true, incremental: false, pkField: 'name', searchQueryParams: ['searchString'] },
        // Event completions — parameterized; fan-out across all event definitions
        { name: 'event_completions', label: 'Event Completions', description: 'Completion records for a specific custom behavioral event type', apiPath: '/events/v3/event-definitions/{eventDefinitionName}/completions', write: false, incremental: true, pkField: 'id', parentObject: 'event_definitions' },

        // ── Files ────────────────────────────────────────────────────────
        { name: 'files', label: 'Files', description: 'File manager files and documents', apiPath: '/files/v3/files', write: true, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter' },
        { name: 'file_folders', label: 'File Folders', description: 'File manager folder structure', apiPath: '/files/v3/folders', write: true, incremental: false, pkField: 'id' },

        // ── Account & Settings ───────────────────────────────────────────
        { name: 'account_info', label: 'Account Info', description: 'HubSpot portal account details', apiPath: '/account-info/v3/details', write: false, incremental: false, pkField: 'portalId' },
        { name: 'api_usage', label: 'API Usage', description: 'Daily API usage statistics', apiPath: '/account-info/v3/api-usage/daily', write: false, incremental: true, pkField: 'date' },
        { name: 'audit_logs', label: 'Audit Logs', description: 'Account activity audit trail', apiPath: '/account-info/v3/audit-logs/activity', write: false, incremental: true, pkField: 'id', searchQueryParams: ['actingUserId', 'occurredAfter', 'occurredBefore'] },
        { name: 'portal_users', label: 'Portal Users', description: 'HubSpot portal users and permissions', apiPath: '/settings/v3/users', write: true, incremental: false, pkField: 'id' },
        { name: 'user_roles', label: 'User Roles', description: 'Portal user role definitions', apiPath: '/settings/v3/users/roles', write: false, incremental: false, pkField: 'id' },
        { name: 'business_units', label: 'Business Units', description: 'Business unit partitions within a portal', apiPath: '/business-units/v3/business-units', write: false, incremental: false, pkField: 'id' },
        { name: 'currencies', label: 'Currencies', description: 'Exchange rate and currency settings', apiPath: '/settings/v3/currencies', write: true, incremental: false, pkField: 'currencyCode' },
        { name: 'tax_rates', label: 'Tax Rates', description: 'Tax rate definitions', apiPath: '/tax-rates/v3/tax-rates', write: true, incremental: false, pkField: 'id', searchQueryParams: ['active'] },

        // ── Communication Preferences ────────────────────────────────────
        { name: 'subscription_definitions', label: 'Subscription Definitions', description: 'Email subscription types', apiPath: '/communication-preferences/v4/definitions', write: true, incremental: false, pkField: 'id', searchQueryParams: ['businessUnitId'] },

        // ── User Provisioning (SCIM) ─────────────────────────────────────
        // Requires Enterprise + SCIM scope. Standard SCIM 2.0 schema.
        { name: 'scim_users', label: 'SCIM Users', description: 'User provisioning via SCIM 2.0', apiPath: '/scim/v2/Users', write: true, incremental: true, pkField: 'id', incrementalParam: 'startIndex', searchQueryParams: ['filter'] },
        { name: 'scim_groups', label: 'SCIM Groups', description: 'Group provisioning via SCIM 2.0', apiPath: '/scim/v2/Groups', write: true, incremental: false, pkField: 'id', incrementalParam: 'startIndex', searchQueryParams: ['filter'] },

        // ── Conversations ────────────────────────────────────────────────
        { name: 'conversation_inboxes', label: 'Conversation Inboxes', description: 'Conversations inbox definitions', apiPath: '/conversations/v3/conversations/inboxes', write: false, incremental: false, pkField: 'id', searchQueryParams: ['archived'] },
        { name: 'conversation_threads', label: 'Conversation Threads', description: 'Conversations inbox threads', apiPath: '/conversations/v3/conversations/threads', write: false, incremental: true, pkField: 'id', serverIncrementalParam: 'updatedAfter', searchQueryParams: ['associatedContactId', 'associatedTicketId', 'inboxId', 'threadStatus', 'latestMessageTimestampAfter', 'archived'] },
        // Conversation messages — parameterized; fan-out across threads. NOTE: can be very large
        // at scale (one fetch per thread). Consider disabling for high-volume portals.
        { name: 'conversation_messages', label: 'Conversation Messages', description: 'Messages within conversation threads', apiPath: '/conversations/v3/conversations/threads/{threadId}/messages', write: false, incremental: false, pkField: 'id', parentObject: 'conversation_threads', searchQueryParams: ['archived'] },
        // Inbox channels — parameterized; fan-out across inboxes
        { name: 'conversation_inbox_channels', label: 'Conversation Inbox Channels', description: 'Communication channels attached to an inbox', apiPath: '/conversations/v3/conversations/inboxes/{inboxId}/channels', write: false, incremental: false, pkField: 'channelId', parentObject: 'conversation_inboxes' },
        // Custom channels (developer-registered channels)
        { name: 'conversation_custom_channels', label: 'Conversation Custom Channels', description: 'Developer-registered custom communication channels', apiPath: '/conversations/custom-channels/v3', write: true, incremental: false, pkField: 'id' },
        // Conversation channels — generic channel listing
        { name: 'conversation_channels', label: 'Conversation Channels', description: 'Communication channels for conversations', apiPath: '/conversations/v3/conversations/channels', write: false, incremental: false, pkField: 'id' },
        // Visitor identification
        { name: 'visitor_identification', label: 'Visitor Identification', description: 'Visitor identification tokens for conversations', apiPath: '/conversations/v3/visitor-identification/tokens/create', write: false, incremental: false, pkField: 'token' },

        // ── Timeline Events ──────────────────────────────────────────────
        // Timeline event templates — parameterized (requires appId); falls back to DB fields
        { name: 'timeline_event_templates', label: 'Timeline Event Templates', description: 'Custom timeline event type definitions', apiPath: '/integrators/timeline/v3/{appId}/event-templates', write: true, incremental: false, pkField: 'id' },

        // ── Automation ───────────────────────────────────────────────────
        { name: 'sequences', label: 'Sequences', description: 'Sales sequences and enrollment rules', apiPath: '/automation/v3/sequences', write: false, incremental: false, pkField: 'id' },

        // ── Scheduler ───────────────────────────────────────────────────
        { name: 'meeting_scheduler', label: 'Meeting Scheduler', description: 'Meeting booking page configurations', apiPath: '/scheduler/v3/meetings/meeting-links', write: false, incremental: false, pkField: 'id', searchQueryParams: ['name', 'type', 'organizerUserId'] },

        // ── Analytics / Reporting (Legacy) ───────────────────────────────
        { name: 'email_campaigns_legacy', label: 'Email Campaigns (Legacy)', description: 'Email campaign tracking and analytics', apiPath: '/email/public/v1/campaigns', write: false, incremental: true, pkField: 'id' },

        // ── Data Studio ─────────────────────────────────────────────────
        { name: 'datasource_ingestion', label: 'Datasource Ingestion', description: 'External data source ingestion (beta)', apiPath: '/data-studio/v3/datasource-ingestion', write: true, incremental: false, pkField: 'id' },
    ];

    /**
     * Association objects use the v4 per-object associations endpoint.
     * Fields are fixed (two FK columns + association_type) — no live discovery API exists.
     */
    private static readonly ASSOCIATION_OBJECTS: Array<{
        name: string; label: string; description: string;
        apiPath: string; pkFields: [string, string];
        /**
         * HubSpot v4 create/delete "from" object type (e.g. 'deals'). The wire direction is
         * DECOUPLED from pkFields order and apiPath order: pkFields drive the
         * stored composite ExternalID, fromType/toType drive only the request body's from/to.
         */
        fromType?: string; toType?: string;
        /** Which pkField supplies the wire 'from.id' / 'to.id'. */
        fromPkField?: string; toPkField?: string;
        /** HUBSPOT_DEFINED for all default associations. */
        associationCategory?: 'HUBSPOT_DEFINED';
        /**
         * HUBSPOT_DEFINED typeId for fromType->toType (portal-independent constant).
         * When omitted, CreateAssociation falls back to a cached /labels lookup.
         * Reference: HubSpot default association type IDs (deal->contact = 3, contact->deal = 4, ...).
         */
        associationTypeId?: number;
    }> = [
        { name: 'assoc_contacts_companies', label: 'Contact ↔ Company', description: 'Associations between contacts and companies', apiPath: '/crm/v4/associations/contacts/companies', pkFields: ['contact_id', 'company_id'] },
        // deal->contact = 3 (HUBSPOT_DEFINED, verified via /labels). Wire from=deal even though stored key is contact|deal.
        { name: 'assoc_contacts_deals', label: 'Contact ↔ Deal', description: 'Associations between contacts and deals', apiPath: '/crm/v4/associations/contacts/deals', pkFields: ['contact_id', 'deal_id'], fromType: 'deals', toType: 'contacts', fromPkField: 'deal_id', toPkField: 'contact_id', associationCategory: 'HUBSPOT_DEFINED', associationTypeId: 3 },
        { name: 'assoc_contacts_tickets', label: 'Contact ↔ Ticket', description: 'Associations between contacts and tickets', apiPath: '/crm/v4/associations/contacts/tickets', pkFields: ['contact_id', 'ticket_id'] },
        { name: 'assoc_contacts_calls', label: 'Contact ↔ Call', description: 'Associations between contacts and calls', apiPath: '/crm/v4/associations/contacts/calls', pkFields: ['contact_id', 'call_id'] },
        { name: 'assoc_contacts_emails', label: 'Contact ↔ Email', description: 'Associations between contacts and emails', apiPath: '/crm/v4/associations/contacts/emails', pkFields: ['contact_id', 'email_id'] },
        { name: 'assoc_contacts_meetings', label: 'Contact ↔ Meeting', description: 'Associations between contacts and meetings', apiPath: '/crm/v4/associations/contacts/meetings', pkFields: ['contact_id', 'meeting_id'] },
        { name: 'assoc_contacts_notes', label: 'Contact ↔ Note', description: 'Associations between contacts and notes', apiPath: '/crm/v4/associations/contacts/notes', pkFields: ['contact_id', 'note_id'] },
        { name: 'assoc_contacts_tasks', label: 'Contact ↔ Task', description: 'Associations between contacts and tasks', apiPath: '/crm/v4/associations/contacts/tasks', pkFields: ['contact_id', 'task_id'] },
        { name: 'assoc_contacts_feedback_submissions', label: 'Contact ↔ Feedback Submission', description: 'Associations between contacts and feedback submissions', apiPath: '/crm/v4/associations/contacts/feedback_submissions', pkFields: ['contact_id', 'feedback_submission_id'] },
        // No hardcoded typeId — resolved at runtime via /labels (deals/companies exposes multiple HUBSPOT_DEFINED defaults).
        { name: 'assoc_companies_deals', label: 'Company ↔ Deal', description: 'Associations between companies and deals', apiPath: '/crm/v4/associations/companies/deals', pkFields: ['company_id', 'deal_id'], fromType: 'companies', toType: 'deals', fromPkField: 'company_id', toPkField: 'deal_id', associationCategory: 'HUBSPOT_DEFINED' },
        { name: 'assoc_companies_tickets', label: 'Company ↔ Ticket', description: 'Associations between companies and tickets', apiPath: '/crm/v4/associations/companies/tickets', pkFields: ['company_id', 'ticket_id'] },
        { name: 'assoc_companies_calls', label: 'Company ↔ Call', description: 'Associations between companies and calls', apiPath: '/crm/v4/associations/companies/calls', pkFields: ['company_id', 'call_id'] },
        { name: 'assoc_companies_emails', label: 'Company ↔ Email', description: 'Associations between companies and emails', apiPath: '/crm/v4/associations/companies/emails', pkFields: ['company_id', 'email_id'] },
        { name: 'assoc_companies_meetings', label: 'Company ↔ Meeting', description: 'Associations between companies and meetings', apiPath: '/crm/v4/associations/companies/meetings', pkFields: ['company_id', 'meeting_id'] },
        { name: 'assoc_companies_notes', label: 'Company ↔ Note', description: 'Associations between companies and notes', apiPath: '/crm/v4/associations/companies/notes', pkFields: ['company_id', 'note_id'] },
        { name: 'assoc_companies_tasks', label: 'Company ↔ Task', description: 'Associations between companies and tasks', apiPath: '/crm/v4/associations/companies/tasks', pkFields: ['company_id', 'task_id'] },
        { name: 'assoc_deals_calls', label: 'Deal ↔ Call', description: 'Associations between deals and calls', apiPath: '/crm/v4/associations/deals/calls', pkFields: ['deal_id', 'call_id'] },
        { name: 'assoc_deals_emails', label: 'Deal ↔ Email', description: 'Associations between deals and emails', apiPath: '/crm/v4/associations/deals/emails', pkFields: ['deal_id', 'email_id'] },
        { name: 'assoc_deals_meetings', label: 'Deal ↔ Meeting', description: 'Associations between deals and meetings', apiPath: '/crm/v4/associations/deals/meetings', pkFields: ['deal_id', 'meeting_id'] },
        { name: 'assoc_deals_notes', label: 'Deal ↔ Note', description: 'Associations between deals and notes', apiPath: '/crm/v4/associations/deals/notes', pkFields: ['deal_id', 'note_id'] },
        { name: 'assoc_deals_tasks', label: 'Deal ↔ Task', description: 'Associations between deals and tasks', apiPath: '/crm/v4/associations/deals/tasks', pkFields: ['deal_id', 'task_id'] },
        { name: 'assoc_deals_quotes', label: 'Deal ↔ Quote', description: 'Associations between deals and quotes', apiPath: '/crm/v4/associations/deals/quotes', pkFields: ['deal_id', 'quote_id'] },
        { name: 'assoc_deals_line_items', label: 'Deal ↔ Line Item', description: 'Associations between deals and line items', apiPath: '/crm/v4/associations/deals/line_items', pkFields: ['deal_id', 'line_item_id'] },
        { name: 'assoc_tickets_calls', label: 'Ticket ↔ Call', description: 'Associations between tickets and calls', apiPath: '/crm/v4/associations/tickets/calls', pkFields: ['ticket_id', 'call_id'] },
        { name: 'assoc_tickets_emails', label: 'Ticket ↔ Email', description: 'Associations between tickets and emails', apiPath: '/crm/v4/associations/tickets/emails', pkFields: ['ticket_id', 'email_id'] },
        { name: 'assoc_tickets_meetings', label: 'Ticket ↔ Meeting', description: 'Associations between tickets and meetings', apiPath: '/crm/v4/associations/tickets/meetings', pkFields: ['ticket_id', 'meeting_id'] },
        { name: 'assoc_tickets_notes', label: 'Ticket ↔ Note', description: 'Associations between tickets and notes', apiPath: '/crm/v4/associations/tickets/notes', pkFields: ['ticket_id', 'note_id'] },
        { name: 'assoc_tickets_tasks', label: 'Ticket ↔ Task', description: 'Associations between tickets and tasks', apiPath: '/crm/v4/associations/tickets/tasks', pkFields: ['ticket_id', 'task_id'] },
        { name: 'assoc_tickets_feedback_submissions', label: 'Ticket ↔ Feedback Submission', description: 'Associations between tickets and feedback submissions', apiPath: '/crm/v4/associations/tickets/feedback_submissions', pkFields: ['ticket_id', 'feedback_submission_id'] },
        { name: 'assoc_quotes_contacts', label: 'Quote ↔ Contact', description: 'Associations between quotes and contacts', apiPath: '/crm/v4/associations/quotes/contacts', pkFields: ['quote_id', 'contact_id'] },
        { name: 'assoc_quotes_line_items', label: 'Quote ↔ Line Item', description: 'Associations between quotes and line items', apiPath: '/crm/v4/associations/quotes/line_items', pkFields: ['quote_id', 'line_item_id'] },
    ];

    /**
     * Discovers all HubSpot objects (standard + custom + non-CRM + associations) via live API and static lists.
     */
    public override async DiscoverObjects(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<ExternalObjectSchema[]> {
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const results: ExternalObjectSchema[] = [];

        // Add all known standard objects
        for (const [typeId, name] of Object.entries(HubSpotConnector.STANDARD_OBJECTS)) {
            results.push({
                Name: name,
                Label: name.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase()),
                Description: `HubSpot ${name} (${typeId})`,
                SupportsIncrementalSync: true,
                SupportsWrite: true,
            });
        }

        // Discover custom CRM objects via /crm/v3/schemas
        try {
            const schemasUrl = `${HUBSPOT_API_BASE}/crm/v3/schemas`;
            const schemasResp = await this.MakeHTTPRequest(auth, schemasUrl, 'GET', headers);
            if (schemasResp.Status === 200) {
                const body = schemasResp.Body as { results?: Array<{ objectTypeId: string; name: string; labels?: { singular?: string } }> };
                for (const s of body.results ?? []) {
                    const name = s.name ?? s.labels?.singular ?? s.objectTypeId;
                    if (!results.some(r => r.Name === name)) {
                        results.push({
                            Name: name,
                            Label: s.labels?.singular ?? name,
                            Description: `HubSpot custom object: ${name}`,
                            SupportsIncrementalSync: true,
                            SupportsWrite: true,
                        });
                    }
                }
            }
        } catch (err) {
            console.warn(`[HubSpot] Custom object discovery failed (non-fatal): ${err instanceof Error ? err.message : err}`);
        }

        // Add non-CRM objects (Marketing, CMS, Automation, etc.)
        for (const obj of HubSpotConnector.NON_CRM_OBJECTS) {
            if (!results.some(r => r.Name === obj.name)) {
                results.push({
                    Name: obj.name,
                    Label: obj.label,
                    Description: obj.description,
                    SupportsIncrementalSync: obj.incremental,
                    SupportsWrite: obj.write,
                });
            }
        }

        // Add association objects (v4 API — fixed schema, no live field discovery)
        for (const assoc of HubSpotConnector.ASSOCIATION_OBJECTS) {
            if (!results.some(r => r.Name === assoc.name)) {
                results.push({
                    Name: assoc.name,
                    Label: assoc.label,
                    Description: assoc.description,
                    SupportsIncrementalSync: false,
                    SupportsWrite: false,
                });
            }
        }

        return results;
    }

    /**
     * Helper to check if an object name is a CRM object (has /crm/v3/properties endpoint).
     */
    private IsCRMObject(objectName: string): boolean {
        const crmNames = new Set(Object.values(HubSpotConnector.STANDARD_OBJECTS));
        // Custom objects also use CRM properties API
        return crmNames.has(objectName) || objectName.startsWith('p_') || objectName.startsWith('2-');
    }

    /**
     * Finds the non-CRM object config by name.
     */
    private GetNonCRMObject(objectName: string): HubSpotNonCRMObjectConfig | undefined {
        return HubSpotConnector.NON_CRM_OBJECTS.find(o => o.name === objectName);
    }

    /**
     * Returns association object config if objectName is an association table, null otherwise.
     */
    private GetAssociationObject(objectName: string): typeof HubSpotConnector.ASSOCIATION_OBJECTS[number] | undefined {
        return HubSpotConnector.ASSOCIATION_OBJECTS.find(a => a.name === objectName);
    }

    /**
     * Discovers all fields on a HubSpot object via the Properties API.
     * Returns field types, constraints, PKs, and read-only flags from live metadata.
     */
    public override async DiscoverFields(
        companyIntegration: MJCompanyIntegrationEntity,
        objectName: string,
        contextUser: UserInfo
    ): Promise<ExternalFieldSchema[]> {
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        // Non-CRM objects have fixed schemas — return static PK field; IntrospectSchema supplements from DB
        if (!this.IsCRMObject(objectName)) {
            return this.DiscoverNonCRMFields(objectName);
        }

        // CRM objects: live field discovery via Properties API
        const url = `${HUBSPOT_API_BASE}/crm/v3/properties/${objectName}`;
        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);

        if (response.Status !== 200) return [];

        const body = response.Body as { results?: HubSpotPropertyDef[] };
        const props = body.results ?? [];

        const fields: ExternalFieldSchema[] = props
            .filter(p => !p.hidden)
            .map(p => ({
                Name: p.name,
                Label: p.label || p.name,
                Description: p.description || undefined,
                DataType: this.MapHubSpotType(p.type, p.fieldType),
                IsRequired: false,
                IsUniqueKey: false, // hasUniqueValue is HubSpot field-level uniqueness, not the record PK; only hs_object_id is the true unique key
                IsReadOnly: p.modificationMetadata?.readOnlyValue === true || p.calculated,
            }));

        // Ensure hs_object_id is the record PK — HubSpot's Properties API sets
        // hasUniqueValue=false for hs_object_id even though it IS the record identifier,
        // AND the API never returns an IsPrimaryKey signal at all (PK lives in the
        // response envelope, not in property metadata).  We must therefore stamp
        // IsPrimaryKey + IsUniqueKey + IsReadOnly on this field explicitly.  Without
        // the IsPrimaryKey stamp, UpsertField's new-field path persists it without a
        // PK flag and the downstream SoftPKClassifier becomes our only safety net.
        const pkField = fields.find(f => f.Name === 'hs_object_id');
        if (pkField) {
            pkField.IsPrimaryKey = true;
            pkField.IsUniqueKey = true;
            pkField.IsReadOnly = true;
        } else {
            fields.push({
                Name: 'hs_object_id',
                Label: 'Object ID',
                Description: 'HubSpot internal object ID',
                DataType: 'string',
                IsRequired: true,
                IsPrimaryKey: true,
                IsUniqueKey: true,
                IsReadOnly: true,
            });
        }

        return fields;
    }

    /**
     * Discovers fields for non-CRM objects by fetching the first page of results
     * and inferring field names/types from the response.
     */
    /**
     * Non-CRM and association objects have fixed, documented schemas.
     * - Association objects: return both composite PK fields from ASSOCIATION_OBJECTS config.
     * - Non-CRM objects: return the PK field from NON_CRM_OBJECTS config.
     * IntrospectSchema's DB-fallback supplements with the full field list from metadata.
     * No live API sampling needed.
     */
    private DiscoverNonCRMFields(objectName: string): ExternalFieldSchema[] {
        const assocConfig = this.GetAssociationObject(objectName);
        if (assocConfig) {
            return assocConfig.pkFields.map(pk => ({
                Name: pk,
                Label: pk,
                Description: `Key field for ${assocConfig.label}`,
                DataType: 'string',
                IsRequired: true,
                IsUniqueKey: true,
                IsReadOnly: true,
            }));
        }

        const objConfig = this.GetNonCRMObject(objectName);
        if (!objConfig) return [];
        return [{
            Name: objConfig.pkField,
            Label: objConfig.pkField,
            Description: `Primary key for ${objConfig.label}`,
            DataType: 'string',
            IsRequired: true,
            IsUniqueKey: true,
            IsReadOnly: true,
        }];
    }

    /**
     * Priority-ordered list of HubSpot "last changed" timestamp field names, used to
     * populate SourceObjectInfo.IncrementalWatermarkField. Every name here is a field
     * the connector ALREADY declares on its objects — CRM objects expose
     * `hs_lastmodifieddate` (contacts use the legacy `lastmodifieddate`), while non-CRM
     * REST objects expose `updatedAt`. Provable-only: the watermark is set on an object
     * solely from that object's own declared field list, never invented.
     */
    private static readonly WATERMARK_FIELD_CANDIDATES: readonly string[] = [
        'hs_lastmodifieddate',
        'lastmodifieddate',
        'updatedAt',
    ];

    /**
     * Promotes an object's own declared "last changed" timestamp field into the
     * IncrementalWatermarkField slot. Returns the first candidate present in the
     * supplied field-name set, or undefined when the object declares none — an honest
     * gap rather than a fabricated watermark. Matching is case-insensitive so a
     * DB-cached field list (which may differ in casing) still resolves.
     */
    private PickIncrementalWatermarkField(fieldNames: string[]): string | undefined {
        const present = new Set(fieldNames.map(n => n.toLowerCase()));
        for (const candidate of HubSpotConnector.WATERMARK_FIELD_CANDIDATES) {
            if (present.has(candidate.toLowerCase())) {
                // Return the actually-declared name (preserve its real casing).
                return fieldNames.find(n => n.toLowerCase() === candidate.toLowerCase());
            }
        }
        return undefined;
    }


    /**
     * Full schema introspection — discovers all objects and their fields from the live API.
     */
    public override async IntrospectSchema(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<SourceSchemaInfo> {
        const objects = await this.DiscoverObjects(companyIntegration, contextUser);
        const result: SourceSchemaInfo = { Objects: [] };

        for (const obj of objects) {
            try {
                const nonCrmConfig = this.GetNonCRMObject(obj.Name);
                const assocConfig = this.GetAssociationObject(obj.Name);
                const pkFieldNames: string[] = assocConfig
                    ? assocConfig.pkFields
                    : [nonCrmConfig ? nonCrmConfig.pkField : 'hs_object_id'];

                let liveFields = await this.DiscoverFields(companyIntegration, obj.Name, contextUser);

                // Fall back to DB-cached Layer 1 static metadata when live discovery is insufficient:
                // - CRM objects: Properties API returned 0 fields (403/404/non-JSON)
                // - Non-CRM objects: endpoint returned only the pkField (parameterized or scope-restricted)
                const liveIsMinimal = liveFields.length === 0 ||
                    (!this.IsCRMObject(obj.Name) && liveFields.length <= 1);
                if (liveIsMinimal) {
                    try {
                        const integrationObj = this.GetCachedObject(companyIntegration.IntegrationID, obj.Name);
                        const dbFields = this.GetCachedFields(integrationObj.ID);
                        if (dbFields.length > liveFields.length) {
                            console.log(`[HubSpot] Live discovery returned ${liveFields.length} field(s) for "${obj.Name}" — using ${dbFields.length} DB-cached fields instead`);
                            liveFields = dbFields.map(f => ({
                                Name: f.Name,
                                Label: f.DisplayName ?? f.Name,
                                Description: f.Description ?? undefined,
                                DataType: f.Type ?? 'string',
                                IsRequired: f.IsRequired ?? false,
                                IsUniqueKey: f.IsPrimaryKey || pkFieldNames.includes(f.Name),
                                IsReadOnly: false,
                            }));
                            // Guarantee PK fields are present — DB records may not include them
                            for (const pkName of pkFieldNames) {
                                if (!liveFields.some(f => f.Name === pkName)) {
                                    liveFields.unshift({
                                        Name: pkName,
                                        Label: pkName,
                                        Description: `Primary key for ${obj.Name}`,
                                        DataType: 'string',
                                        IsRequired: true,
                                        IsUniqueKey: true,
                                        IsReadOnly: true,
                                    });
                                }
                            }
                        }
                    } catch {
                        // No DB record yet — proceed with whatever live returned
                    }
                }

                const sourceFields: SourceFieldInfo[] = liveFields.map(f => ({
                    Name: f.Name,
                    Label: f.Label,
                    Description: f.Description,
                    SourceType: f.DataType,
                    IsRequired: f.IsRequired,
                    IsPrimaryKey: f.IsUniqueKey || pkFieldNames.includes(f.Name),
                    IsForeignKey: false,
                    ForeignKeyTarget: null,
                    MaxLength: null,
                    Precision: null,
                    Scale: null,
                    DefaultValue: null,
                }));

                const pkFields = sourceFields.filter(f => f.IsPrimaryKey);
                result.Objects.push({
                    ExternalName: obj.Name,
                    ExternalLabel: obj.Label ?? obj.Name,
                    Description: obj.Description,
                    Fields: sourceFields,
                    PrimaryKeyFields: pkFields.map(f => f.Name),
                    Relationships: [],
                    IncrementalWatermarkField: this.PickIncrementalWatermarkField(sourceFields.map(f => f.Name)),
                });
            } catch (err) {
                const msg = err instanceof Error ? err.message : String(err);
                console.warn(`[HubSpot] Live discovery threw for "${obj.Name}": ${msg} — trying DB-cached fields`);

                // Unexpected exception path — try DB as last resort
                try {
                    const nonCrmConfig2 = this.GetNonCRMObject(obj.Name);
                    const assocConfig2 = this.GetAssociationObject(obj.Name);
                    const pkFieldNames2: string[] = assocConfig2
                        ? assocConfig2.pkFields
                        : [nonCrmConfig2 ? nonCrmConfig2.pkField : 'hs_object_id'];
                    const integrationObj = this.GetCachedObject(companyIntegration.IntegrationID, obj.Name);
                    const dbFields = this.GetCachedFields(integrationObj.ID);
                    if (dbFields.length > 0) {
                        const sourceFields: SourceFieldInfo[] = dbFields.map(f => ({
                            Name: f.Name,
                            Label: f.DisplayName ?? f.Name,
                            Description: f.Description ?? undefined,
                            SourceType: f.Type ?? 'string',
                            IsRequired: f.IsRequired ?? false,
                            IsPrimaryKey: f.IsPrimaryKey || pkFieldNames2.includes(f.Name),
                            IsForeignKey: false,
                            ForeignKeyTarget: null,
                            MaxLength: null,
                            Precision: null,
                            Scale: null,
                            DefaultValue: null,
                        }));
                        const pkFields = sourceFields.filter(f => f.IsPrimaryKey);
                        result.Objects.push({
                            ExternalName: obj.Name,
                            ExternalLabel: obj.Label ?? obj.Name,
                            Description: obj.Description,
                            Fields: sourceFields,
                            PrimaryKeyFields: pkFields.map(f => f.Name),
                            Relationships: [],
                            IncrementalWatermarkField: this.PickIncrementalWatermarkField(sourceFields.map(f => f.Name)),
                        });
                        console.log(`[HubSpot] Used ${dbFields.length} DB-cached fields for "${obj.Name}" after exception`);
                        continue;
                    }
                } catch {
                    // DB fallback also failed — truly skip this object
                }
                console.warn(`[HubSpot] Skipping "${obj.Name}" — no live or DB fields available`);
            }
        }

        // Sample-union augmentation (connector sample-union standard; see CONNECTOR_DISCOVERY_STANDARD.md):
        // this connector's own IntrospectSchema above builds the Declared/DB catalog with NO measured widths
        // (MaxLength: null). Wire MJ's EXISTING read-path sampler (`DiscoverFieldsViaFetch`) into that result —
        // per object, in parallel, best-effort — and let the shared PURE `mergeDeclaredWithSampledFields` union
        // the two by field name (never-shrink `max()` width; append MJ-discovered custom columns). No merge/PK/
        // type logic here — MJ owns all of it. Per-object failures keep that object's existing fields.
        await runBounded(result.Objects, 8, async (obj: SourceObjectInfo) => {
            try {
                const sampled = await this.DiscoverFieldsViaFetch(companyIntegration, obj.ExternalName, contextUser);
                obj.Fields = mergeDeclaredWithSampledFields(obj.Fields, sampled);
            } catch {
                // Keep this object's declared fields — sampling is best-effort and never breaks introspection.
            }
        });

        return result;
    }

    // ─── CRUD Operations ─────────────────────────────────────────────────

    /**
     * Retrieves a single record by ExternalID (HubSpot object ID), with every saved property of the object.
     *
     * The engine compares the result field by field with what the last pull stored, before it pushes a change. A
     * mapped custom property that is missing here would look like a change made in HubSpot. A push may run on an
     * instance that has not pulled anything, so the names come from the saved fields. When they do not fit in the
     * URL the rest is read by id, as in a pull. Returns null when the record no longer exists.
     */
    public override async GetRecord(ctx: GetRecordContext): Promise<ExternalRecord | null> {
        const nonCrm = this.GetNonCRMObject(ctx.ObjectName);
        if (nonCrm) {
            return this.GetNonCRMRecord(ctx, nonCrm);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const saved = this.GetSavedFieldNames(companyIntegration.IntegrationID, ctx.ObjectName);
        const { URL: url, Deferred: deferred } = this.FitPropertiesInURL(ctx.ObjectName, saved, names =>
            `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}/${ctx.ExternalID}?${this.PropertiesParam(names).replace(/^&/, '')}`);

        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        if (response.Status === 404) return null;
        this.ValidateCRUDResponse(response, 'GetRecord', ctx.ObjectName);

        const { Results: [raw] } = await this.ReadDeferredProperties(auth, ctx.ObjectName, [response.Body as Record<string, unknown>], deferred, false);
        if (!raw) return null; // deleted between the two requests
        const record = this.RawToExternalRecord(raw, ctx.ObjectName);
        this.AliasRequestedFields(record.Fields, saved);
        return record;
    }

    /**
     * Retrieves a single record from a non-CRM HubSpot endpoint (e.g., GET /crm/v3/owners/{id}).
     * Returns null on 404 and throws on all other non-2xx responses.
     */
    private async GetNonCRMRecord(
        ctx: GetRecordContext,
        objConfig: HubSpotNonCRMObjectConfig
    ): Promise<ExternalRecord | null> {
        if (!ctx.ExternalID || ctx.ExternalID.trim() === '') {
            throw new Error(`[HubSpot] GetRecord on ${ctx.ObjectName} requires a non-empty ExternalID`);
        }
        const { Path: resolvedPath } = this.ResolveNonCRMPath(objConfig.apiPath, ctx.ObjectName, 'GetRecord');
        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}${resolvedPath}/${encodeURIComponent(ctx.ExternalID)}`;

        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        if (response.Status === 404) return null;
        this.ValidateCRUDResponse(response, 'GetRecord', ctx.ObjectName);

        if (!this.IsPlainObject(response.Body) || Object.keys(response.Body).length === 0) {
            throw new Error(
                `[HubSpot] GetRecord on ${ctx.ObjectName} returned HTTP ${response.Status} with an empty or non-object body`
            );
        }

        let rawRecord: Record<string, unknown> = response.Body;
        if (objConfig.singleRecordKey) {
            const unwrapped = response.Body[objConfig.singleRecordKey];
            if (!this.IsPlainObject(unwrapped)) {
                throw new Error(
                    `[HubSpot] GetRecord on ${ctx.ObjectName} returned HTTP ${response.Status} without expected '${objConfig.singleRecordKey}' object (keys: ${Object.keys(response.Body).join(', ') || 'none'})`
                );
            }
            rawRecord = unwrapped;
        }

        const record = this.NonCRMRawToExternalRecord(rawRecord, ctx.ObjectName, objConfig.pkField);
        if (record.ExternalID === '') {
            const expectedField = objConfig.pkField === 'id' ? `an 'id'` : `a '${objConfig.pkField}' or 'id'`;
            throw new Error(
                `[HubSpot] GetRecord on ${ctx.ObjectName} returned HTTP ${response.Status} without ${expectedField} value (keys: ${Object.keys(rawRecord).join(', ') || 'none'})`
            );
        }
        return record;
    }

    /**
     * Creates a new record in HubSpot.
     * Routes association objects to the v4 batch/create endpoint instead of v3 objects.
     */
    public override async CreateRecord(ctx: CreateRecordContext): Promise<CRUDResult> {
        const assocConfig = this.GetAssociationObject(ctx.ObjectName);
        if (assocConfig) {
            return this.CreateAssociation(ctx.CompanyIntegration, ctx.ContextUser, ctx.ObjectName, ctx.Attributes, assocConfig);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}`;

        const body = { properties: ctx.Attributes };
        const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);

        if (response.Status >= 200 && response.Status < 300) {
            const created = response.Body as Record<string, unknown>;
            return {
                Success: true,
                ExternalID: String(created['id'] ?? ''),
                StatusCode: response.Status,
            };
        }

        return this.BuildCRUDErrorResult(response, 'CreateRecord', ctx.ObjectName);
    }

    /**
     * Updates an existing record in HubSpot by ExternalID.
     * For association objects, re-creates the association (idempotent in HubSpot).
     */
    public override async UpdateRecord(ctx: UpdateRecordContext): Promise<CRUDResult> {
        const assocConfig = this.GetAssociationObject(ctx.ObjectName);
        if (assocConfig) {
            // Associations have no updatable properties — the IDs ARE the relationship.
            // Re-creating is idempotent: HubSpot ignores duplicates.
            return this.CreateAssociation(ctx.CompanyIntegration, ctx.ContextUser, ctx.ObjectName, ctx.Attributes, assocConfig);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}/${ctx.ExternalID}`;

        const body = { properties: ctx.Attributes };
        const response = await this.MakeHTTPRequest(auth, url, 'PATCH', headers, body);

        if (response.Status >= 200 && response.Status < 300) {
            const updated = response.Body as Record<string, unknown>;
            return {
                Success: true,
                ExternalID: String(updated['id'] ?? ctx.ExternalID),
                StatusCode: response.Status,
            };
        }

        return this.BuildCRUDErrorResult(response, 'UpdateRecord', ctx.ObjectName);
    }

    /**
     * Idempotently creates-or-updates a record keyed by a unique business property
     * (default: the object's `UpsertKey` metadata, e.g. 'email' for contacts).
     *
     * Uses HubSpot's batch/upsert endpoint with a batch of one. This is the ONLY HubSpot
     * single-call idempotent path verified against the live API: the single-record
     * PATCH .../{id}?idProperty=email does NOT create-on-missing (returns 404), while
     * POST .../batch/upsert creates-on-missing and updates-on-existing with a 2xx (no 409).
     * A batch of one sidesteps the documented batch caveats (whole-batch-409 on concurrent
     * batches, no partial upserts) that only bite multi-input batches.
     *
     * This *defines the error out of existence*: a search-then-create sequence has a window in
     * which a concurrent writer can create the same email-keyed contact, yielding
     * `409 Contact already exists`. Rather than catch and special-case that 409, the single keyed
     * upsert removes the window entirely — the collision is no longer a condition the caller (or
     * this code) ever has to handle.
     */
    public override async Upsert(ctx: UpsertRecordContext): Promise<CRUDResult> {
        const idProperty = ctx.IDProperty ?? this.GetUpsertKey(ctx.ObjectName);
        if (!idProperty) {
            return {
                Success: false,
                StatusCode: 400,
                ErrorMessage: `[HubSpot] Upsert on '${ctx.ObjectName}' has no upsert key — set ctx.IDProperty or declare UpsertKey in object metadata`,
            };
        }

        const idValue = ctx.Attributes[idProperty];
        if (idValue == null || String(idValue).length === 0) {
            return {
                Success: false,
                StatusCode: 400,
                ErrorMessage: `[HubSpot] Upsert on '${ctx.ObjectName}' is missing a value for the upsert key '${idProperty}' in Attributes`,
            };
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}/batch/upsert`;

        // Batch of one: id is the upsert-key value; properties carry the full record.
        const body = { inputs: [{ idProperty, id: String(idValue), properties: ctx.Attributes }] };
        const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);

        // Never trust a bare 2xx — the batch envelope can report per-input errors with a 2xx.
        const batchError = this.GetBatchUpsertError(response);
        if (batchError) {
            return {
                Success: false,
                StatusCode: response.Status,
                ErrorMessage: `[HubSpot] Upsert on ${ctx.ObjectName}: ${batchError}`,
            };
        }

        const upserted = (response.Body as { results?: Array<{ id?: unknown }> }).results?.[0];
        return {
            Success: true,
            ExternalID: String(upserted?.id ?? ''),
            StatusCode: response.Status,
        };
    }

    /**
     * Deletes (archives) a record in HubSpot by ExternalID.
     * Routes association objects to the v4 batch/archive endpoint instead of v3 objects.
     */
    public override async DeleteRecord(ctx: DeleteRecordContext): Promise<CRUDResult> {
        const assocConfig = this.GetAssociationObject(ctx.ObjectName);
        if (assocConfig) {
            return this.DeleteAssociation(ctx.CompanyIntegration, ctx.ContextUser, ctx.ObjectName, ctx.ExternalID, assocConfig);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}/${ctx.ExternalID}`;

        const response = await this.MakeHTTPRequest(auth, url, 'DELETE', headers);

        if (response.Status === 204 || (response.Status >= 200 && response.Status < 300)) {
            return {
                Success: true,
                ExternalID: ctx.ExternalID,
                StatusCode: response.Status,
            };
        }

        return this.BuildCRUDErrorResult(response, 'DeleteRecord', ctx.ObjectName);
    }

    /**
     * Creates an association in HubSpot using the v4 batch/create endpoint.
     * ExternalID returned is "{leftID}|{rightID}" matching the pull ExternalID format.
     */
    private async CreateAssociation(
        rawCompanyIntegration: unknown,
        rawContextUser: unknown,
        objectName: string,
        attributes: Record<string, unknown>,
        assocConfig: typeof HubSpotConnector.ASSOCIATION_OBJECTS[number]
    ): Promise<CRUDResult> {
        const companyIntegration = rawCompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = rawContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        const [leftField, rightField] = assocConfig.pkFields;
        const leftID = String(attributes[leftField] ?? '');
        const rightID = String(attributes[rightField] ?? '');

        if (!leftID || !rightID) {
            return {
                Success: false,
                ExternalID: '',
                StatusCode: 400,
                ErrorMessage: `CreateAssociation ${objectName}: missing PK fields '${leftField}' or '${rightField}' in attributes`,
            };
        }

        // Wire direction is explicit config, decoupled from pkFields/apiPath order.
        // attributes are keyed by pkField name, so map from/to via fromPkField/toPkField.
        const { fromType, toType } = this.GetAssociationWireTypes(assocConfig);
        const fromID = assocConfig.fromPkField ? String(attributes[assocConfig.fromPkField] ?? '') : leftID;
        const toID = assocConfig.toPkField ? String(attributes[assocConfig.toPkField] ?? '') : rightID;

        // typeId: hardcoded verified-only fast path; otherwise resolve from /labels.
        const typeId = assocConfig.associationTypeId
            ?? await this.ResolveAssociationTypeId(auth, headers, fromType, toType);
        if (typeId == null) {
            return { Success: false, ExternalID: '', StatusCode: 400, ErrorMessage: `CreateAssociation ${objectName}: could not resolve a HUBSPOT_DEFINED association typeId for ${fromType}->${toType}` };
        }
        const types = [{ associationCategory: assocConfig.associationCategory ?? 'HUBSPOT_DEFINED', associationTypeId: typeId }];

        const url = `${HUBSPOT_API_BASE}/crm/v4/associations/${fromType}/${toType}/batch/create`;
        const body = { inputs: [{ from: { id: fromID }, to: { id: toID }, types }] };
        const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);

        // Never trust a bare 2xx — HubSpot returns 2xx with numErrors/empty results on
        // validation failures and on the old empty-types no-op.
        const batchError = this.GetAssociationBatchError(response);
        if (!batchError) {
            // Stored ExternalID stays in pkFields order (left|right), NOT wire order.
            return { Success: true, ExternalID: `${leftID}|${rightID}`, StatusCode: response.Status };
        }

        return { Success: false, ExternalID: '', StatusCode: response.Status, ErrorMessage: `CreateAssociation ${objectName}: ${batchError}` };
    }

    /**
     * Removes an association in HubSpot using the v4 batch/archive endpoint.
     * ExternalID must be "{leftID}|{rightID}" — the same format stored by pull sync.
     */
    private async DeleteAssociation(
        rawCompanyIntegration: unknown,
        rawContextUser: unknown,
        objectName: string,
        externalID: string,
        assocConfig: typeof HubSpotConnector.ASSOCIATION_OBJECTS[number]
    ): Promise<CRUDResult> {
        const companyIntegration = rawCompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = rawContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        const pipeIndex = externalID.indexOf('|');
        if (pipeIndex < 0) {
            return {
                Success: false,
                ExternalID: externalID,
                StatusCode: 400,
                ErrorMessage: `DeleteAssociation ${objectName}: cannot parse composite ExternalID '${externalID}' — expected 'leftID|rightID'`,
            };
        }
        const leftID = externalID.substring(0, pipeIndex);
        const rightID = externalID.substring(pipeIndex + 1);

        // Stored key is in pkFields order (left=pkFields[0], right=pkFields[1]). Map to the
        // explicit wire direction so archive matches the create direction.
        const { fromType, toType } = this.GetAssociationWireTypes(assocConfig);
        const [leftPkField] = assocConfig.pkFields;
        const idByPkField: Record<string, string> = { [leftPkField]: leftID, [assocConfig.pkFields[1]]: rightID };
        const fromID = assocConfig.fromPkField ? idByPkField[assocConfig.fromPkField] : leftID;
        const toID = assocConfig.toPkField ? idByPkField[assocConfig.toPkField] : rightID;

        const url = `${HUBSPOT_API_BASE}/crm/v4/associations/${fromType}/${toType}/batch/archive`;
        const body = { inputs: [{ from: { id: fromID }, to: { id: toID } }] };
        const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);

        // batch/archive returns 204 No Content on success
        if (response.Status === 204 || (response.Status >= 200 && response.Status < 300)) {
            return { Success: true, ExternalID: externalID, StatusCode: response.Status };
        }

        return this.BuildCRUDErrorResult(response, 'DeleteAssociation', objectName);
    }

    /**
     * Searches HubSpot objects using the CRM search API, or routes non-CRM objects
     * (such as `owners`) through their declared REST endpoint.
     */
    public override async SearchRecords(ctx: SearchContext): Promise<SearchResult> {
        const nonCrm = this.GetNonCRMObject(ctx.ObjectName);
        if (nonCrm) {
            return this.SearchNonCRMRecords(ctx, nonCrm);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}/search`;

        const filters = Object.entries(ctx.Filters).map(([propertyName, value]) => ({
            propertyName,
            operator: 'EQ',
            value,
        }));

        const properties = this.GetObjectFieldNames(ctx.ObjectName);
        const body = {
            filterGroups: [{ filters }],
            properties,
            limit: ctx.PageSize ?? 100,
            after: ctx.Page != null && ctx.Page > 1 ? String((ctx.Page - 1) * (ctx.PageSize ?? 100)) : undefined,
        };

        const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, body);
        this.ValidateCRUDResponse(response, 'SearchRecords', ctx.ObjectName);

        const responseBody = response.Body as { results?: unknown[]; total?: number; paging?: { next?: { after?: string } } };
        const results = responseBody.results ?? [];
        const records = results.map(r => this.RawToExternalRecord(r as Record<string, unknown>, ctx.ObjectName));

        return {
            Records: records,
            TotalCount: responseBody.total ?? records.length,
            HasMore: responseBody.paging?.next?.after != null,
        };
    }

    /**
     * Lists records from a HubSpot object with cursor-based pagination.
     * Non-CRM objects (such as `owners` at `/crm/v3/owners`) are routed through their
     * declared `apiPath` instead of `/crm/v3/objects/{objectName}`.
     */
    public override async ListRecords(ctx: ListContext): Promise<ListResult> {
        const nonCrm = this.GetNonCRMObject(ctx.ObjectName);
        if (nonCrm) {
            return this.ListNonCRMRecords(ctx, nonCrm);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        const pageSize = ctx.PageSize ?? 100;
        const propertiesParam = this.BuildPropertiesParam(ctx.ObjectName);
        let url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}?limit=${pageSize}${propertiesParam}`;

        if (ctx.Cursor) {
            url += `&after=${encodeURIComponent(ctx.Cursor)}`;
        }

        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        this.ValidateCRUDResponse(response, 'ListRecords', ctx.ObjectName);

        const responseBody = response.Body as { results?: unknown[]; total?: number; paging?: { next?: { after?: string } } };
        const results = responseBody.results ?? [];
        const records = results.map(r => this.RawToExternalRecord(r as Record<string, unknown>, ctx.ObjectName));
        const nextCursor = responseBody.paging?.next?.after;

        return {
            Records: records,
            HasMore: nextCursor != null,
            NextCursor: nextCursor ?? undefined,
            TotalCount: responseBody.total,
        };
    }

    /**
     * Lists one page of records from a non-CRM HubSpot endpoint (e.g., GET /crm/v3/owners).
     * Pages with `after` (or `startIndex`/`count` for SCIM), rejects filter keys not declared
     * in `searchQueryParams` (treating an omitted list as empty), and throws on any non-2xx response.
     */
    private async ListNonCRMRecords(
        ctx: ListContext,
        objConfig: HubSpotNonCRMObjectConfig
    ): Promise<ListResult> {
        const { Path: resolvedPath, ConsumedKeys: consumedKeys } = this.ResolveNonCRMPath(
            objConfig.apiPath,
            ctx.ObjectName,
            'ListRecords',
            ctx.Filter
        );

        const pageSize = ctx.PageSize != null && ctx.PageSize > 0 ? ctx.PageSize : 100;
        const reservedParams = objConfig.incrementalParam === 'startIndex'
            ? new Set(['startIndex', 'count'])
            : new Set(['limit', 'after']);
        const declaredQueryParams = objConfig.searchQueryParams ?? [];
        const allowedFilterParams = new Set(declaredQueryParams);
        const queryParams: Array<[string, string]> = [];
        if (ctx.Filter) {
            for (const [key, value] of Object.entries(ctx.Filter)) {
                if (consumedKeys.has(key) || reservedParams.has(key)) continue;
                if (!allowedFilterParams.has(key)) {
                    const supported = declaredQueryParams.length > 0
                        ? declaredQueryParams.join(', ')
                        : 'none';
                    throw new Error(
                        `[HubSpot] ListRecords on ${ctx.ObjectName} does not support filter '${key}' ` +
                        `(supported query filters: ${supported}). Use SearchRecords to filter by '${key}'.`
                    );
                }
                if (value == null || String(value).trim() === '') {
                    throw new Error(
                        `[HubSpot] ListRecords on ${ctx.ObjectName} cannot filter by '${key}' with a blank value`
                    );
                }
                queryParams.push([key, String(value)]);
            }
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        const page = await this.FetchNonCRMPage(
            auth,
            headers,
            resolvedPath,
            objConfig,
            ctx.ObjectName,
            'ListRecords',
            pageSize,
            ctx.Cursor,
            queryParams
        );

        return {
            Records: page.Records,
            HasMore: page.NextCursor != null,
            NextCursor: page.NextCursor,
            TotalCount: page.TotalCount,
        };
    }

    /**
     * Searches a non-CRM HubSpot endpoint via GET. Filters declared in `objConfig.searchQueryParams`
     * (such as `email` and `archived` on `/crm/v3/owners`) are sent as query parameters; any remaining
     * filters are evaluated client-side across pages.
     */
    private async SearchNonCRMRecords(
        ctx: SearchContext,
        objConfig: HubSpotNonCRMObjectConfig
    ): Promise<SearchResult> {
        const { Path: resolvedPath, ConsumedKeys: consumedKeys } = this.ResolveNonCRMPath(
            objConfig.apiPath,
            ctx.ObjectName,
            'SearchRecords',
            ctx.Filters
        );

        const pageSize = ctx.PageSize != null && ctx.PageSize > 0 ? ctx.PageSize : 100;
        const page = Math.max(1, ctx.Page ?? 1);
        const allowedServerParams = new Set(objConfig.searchQueryParams ?? []);
        const serverParams: Array<[string, string]> = [];
        const clientFilters: Array<[string, string]> = [];

        for (const [key, value] of Object.entries(ctx.Filters ?? {})) {
            if (consumedKeys.has(key)) continue;
            if (value == null || String(value).trim() === '') {
                throw new Error(
                    `[HubSpot] SearchRecords on ${ctx.ObjectName} cannot filter by '${key}' with a blank value`
                );
            }
            const stringValue = String(value);
            if (allowedServerParams.has(key)) {
                serverParams.push([key, stringValue]);
            } else {
                clientFilters.push([key, stringValue]);
            }
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        if (clientFilters.length === 0) {
            if (objConfig.incrementalParam === 'startIndex') {
                const startIndex = String((page - 1) * pageSize + 1);
                const batch = await this.FetchNonCRMPage(
                    auth, headers, resolvedPath, objConfig, ctx.ObjectName, 'SearchRecords', pageSize, startIndex, serverParams
                );
                return {
                    Records: batch.Records,
                    TotalCount: batch.TotalCount ?? batch.Records.length,
                    HasMore: batch.NextCursor != null,
                };
            }

            let cursor: string | undefined;
            for (let currentPage = 1; currentPage <= page; currentPage++) {
                const batch = await this.FetchNonCRMPage(
                    auth, headers, resolvedPath, objConfig, ctx.ObjectName, 'SearchRecords', pageSize, cursor, serverParams
                );
                if (currentPage === page) {
                    return {
                        Records: batch.Records,
                        TotalCount: batch.TotalCount ?? batch.Records.length,
                        HasMore: batch.NextCursor != null,
                    };
                }
                if (!batch.NextCursor) {
                    return {
                        Records: [],
                        TotalCount: batch.TotalCount ?? 0,
                        HasMore: false,
                    };
                }
                if (batch.NextCursor === cursor) {
                    throw new Error(
                        `[HubSpot] SearchRecords on ${ctx.ObjectName} returned the same page token twice ('${batch.NextCursor}')`
                    );
                }
                cursor = batch.NextCursor;
            }
            return { Records: [], TotalCount: 0, HasMore: false };
        }

        const needed = page * pageSize;
        const matched: ExternalRecord[] = [];
        let cursor: string | undefined;
        let hasMoreRemote = false;

        do {
            const batch = await this.FetchNonCRMPage(
                auth, headers, resolvedPath, objConfig, ctx.ObjectName, 'SearchRecords', pageSize, cursor, serverParams
            );
            for (const rec of batch.Records) {
                const allMatch = clientFilters.every(([key, expected]) =>
                    String(rec.Fields[key] ?? '') === expected
                );
                if (allMatch) {
                    matched.push(rec);
                }
            }
            hasMoreRemote = batch.NextCursor != null;
            if (batch.NextCursor != null && batch.NextCursor === cursor) {
                throw new Error(
                    `[HubSpot] SearchRecords on ${ctx.ObjectName} returned the same page token twice ('${batch.NextCursor}')`
                );
            }
            cursor = batch.NextCursor;
        } while (cursor != null && matched.length <= needed);

        const startIdx = (page - 1) * pageSize;
        const pageRecords = matched.slice(startIdx, startIdx + pageSize);
        return {
            Records: pageRecords,
            TotalCount: matched.length,
            HasMore: matched.length > needed || hasMoreRemote,
        };
    }

    /**
     * Fetches one page from a non-CRM REST endpoint, validates the HTTP status and response shape,
     * and converts records while preserving top-level non-CRM fields.
     */
    private async FetchNonCRMPage(
        auth: RESTAuthContext,
        headers: Record<string, string>,
        resolvedPath: string,
        objConfig: HubSpotNonCRMObjectConfig,
        objectName: string,
        operation: 'ListRecords' | 'SearchRecords',
        pageSize: number,
        cursor: string | undefined,
        queryParams: ReadonlyArray<readonly [string, string]>
    ): Promise<{ Records: ExternalRecord[]; NextCursor?: string; TotalCount?: number }> {
        const isScimPagination = objConfig.incrementalParam === 'startIndex';
        const currentStartIndex = isScimPagination ? this.ParsePositiveInt(cursor, 1) : 1;

        let url = isScimPagination
            ? `${HUBSPOT_API_BASE}${resolvedPath}?startIndex=${currentStartIndex}&count=${pageSize}`
            : `${HUBSPOT_API_BASE}${resolvedPath}?limit=${pageSize}`;
        if (!isScimPagination && cursor) {
            url += `&after=${encodeURIComponent(cursor)}`;
        }
        for (const [key, value] of queryParams) {
            url += `&${encodeURIComponent(key)}=${encodeURIComponent(value)}`;
        }

        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        this.ValidateCRUDResponse(response, operation, objectName);

        const results = this.RequireNonCRMResults(response, objectName, operation);
        const records = results.map(raw => this.NonCRMRawToExternalRecord(raw, objectName, objConfig.pkField));
        const body = response.Body as Record<string, unknown>;

        if (isScimPagination) {
            const totalResults = typeof body['totalResults'] === 'number' ? body['totalResults'] : undefined;
            const nextStart = currentStartIndex + results.length;
            const nextCursor = results.length > 0 && totalResults != null && nextStart <= totalResults
                ? String(nextStart)
                : undefined;
            return { Records: records, NextCursor: nextCursor, TotalCount: totalResults };
        }

        const total = typeof body['total'] === 'number' ? body['total'] : undefined;
        const nextCursor = results.length > 0 ? this.NextAfter(response) : undefined;
        return { Records: records, NextCursor: nextCursor, TotalCount: total };
    }

    /**
     * Substitutes `{placeholder}` segments in a non-CRM `apiPath` using `params`.
     * Throws loudly if any placeholder cannot be resolved so literal placeholders are never requested.
     */
    private ResolveNonCRMPath(
        apiPath: string,
        objectName: string,
        operation: string,
        params?: Record<string, string>
    ): { Path: string; ConsumedKeys: Set<string> } {
        const consumedKeys = new Set<string>();
        const resolved = apiPath.replace(/\{([^}]+)\}/g, (_match, paramName: string) => {
            const val = params?.[paramName];
            if (val == null || String(val).trim() === '') {
                throw new Error(
                    `[HubSpot] ${operation} on ${objectName} requires path parameter '${paramName}' for endpoint '${apiPath}'`
                );
            }
            consumedKeys.add(paramName);
            return encodeURIComponent(String(val));
        });
        return { Path: resolved, ConsumedKeys: consumedKeys };
    }

    /** Parses a positive integer cursor string (e.g., SCIM `startIndex`), falling back when absent or invalid. */
    private ParsePositiveInt(value: string | undefined, fallback: number): number {
        if (!value) return fallback;
        const parsed = Number.parseInt(value, 10);
        return Number.isNaN(parsed) || parsed < 1 ? fallback : parsed;
    }

    // ─── CRUD Helpers ────────────────────────────────────────────────────

    /** Converts a raw HubSpot API object to an ExternalRecord. */
    private RawToExternalRecord(raw: Record<string, unknown>, objectType: string): ExternalRecord {
        const flat = this.FlattenHubSpotRecord(raw);
        return {
            ExternalID: String(raw['id'] ?? ''),
            ObjectType: objectType,
            Fields: flat,
            ModifiedAt: raw['updatedAt'] ? new Date(raw['updatedAt'] as string) : undefined,
        };
    }

    /**
     * Converts a raw non-CRM HubSpot record (flat JSON like `PublicOwner`, or an object
     * that optionally nests extra keys under `properties`) into an ExternalRecord without
     * discarding top-level fields.
     */
    private NonCRMRawToExternalRecord(
        raw: Record<string, unknown>,
        objectName: string,
        pkField: string
    ): ExternalRecord {
        const id = this.ExtractNonCRMExternalID(raw, pkField);
        const properties = this.IsPlainObject(raw['properties']) ? raw['properties'] : undefined;
        const fields: Record<string, unknown> = properties ? { ...raw, ...properties } : { ...raw };
        const updatedAt = raw['updatedAt'];
        const parsedModified = typeof updatedAt === 'string' || typeof updatedAt === 'number'
            ? new Date(updatedAt)
            : undefined;
        const modifiedAt = parsedModified && !Number.isNaN(parsedModified.getTime()) ? parsedModified : undefined;

        return {
            ExternalID: id,
            ObjectType: objectName,
            Fields: fields,
            ...(modifiedAt ? { ModifiedAt: modifiedAt } : {}),
        };
    }

    /**
     * Resolves a non-CRM record's ExternalID from `pkField` (falling back to `'id'`),
     * accepting only non-blank strings or finite numbers.
     */
    private ExtractNonCRMExternalID(raw: Record<string, unknown>, pkField: string): string {
        for (const candidate of [raw[pkField], raw['id']]) {
            if (typeof candidate === 'string' && candidate.trim() !== '') return candidate;
            if (typeof candidate === 'number' && Number.isFinite(candidate)) return String(candidate);
        }
        return '';
    }

    /** Validates a CRUD response and throws on non-2xx status. */
    private ValidateCRUDResponse(response: RESTResponse, operation: string, objectName: string): void {
        if (response.Status < 200 || response.Status >= 300) {
            const bodyPreview = typeof response.Body === 'string'
                ? response.Body.slice(0, 500)
                : (JSON.stringify(response.Body) ?? '').slice(0, 500);
            throw new Error(`[HubSpot] ${operation} on ${objectName} failed (HTTP ${response.Status}): ${bodyPreview}`);
        }
    }

    /**
     * The one place a sync fetch path interprets an HTTP status: it returns only for a 2xx.
     *
     * A fetch that failed must never reach the engine as an empty or short result. The engine reads
     * `HasMore: false` as "that is all of it", moves the watermark past the missing records and, on a
     * full sync, archives or deletes every record it did not see (#543).
     *
     * 403 or 404 on the first request means this account has no such object (a missing scope or
     * subscription tier), which is reported as unavailable instead of as a failure.
     */
    private AssertFetchSucceeded(response: RESTResponse, objectName: string, isFirstRequest: boolean): void {
        if (response.Status >= 200 && response.Status < 300) return;

        const body = response.Body as Record<string, unknown> | undefined;
        const detail = `HTTP ${response.Status} — ${body?.['message'] ?? body?.['error'] ?? JSON.stringify(body)}`;
        if (isFirstRequest && (response.Status === 403 || response.Status === 404)) {
            throw this.ObjectUnavailable(objectName, detail, response.Status);
        }
        // The engine decides whether to retry from the message text ("timeout" is retryable), the same
        // contract the 429 marker in MakeHTTPRequest relies on.
        const retryHint = response.Status >= 500 || response.Status === 408 ? ' (HubSpot outage or timeout)' : '';
        throw new HubSpotFetchError(`[HubSpot] Fetch for ${objectName} failed: ${detail}${retryHint}`, response.Status);
    }

    /** Builds the error that tells the engine this account cannot serve an object. */
    private ObjectUnavailable(objectName: string, reason: string, status?: number): HubSpotFetchError {
        return new HubSpotFetchError(`HubSpot cannot serve "${objectName}" for this account: ${reason}`, status, 'OBJECT_UNAVAILABLE');
    }

    /**
     * Returns the `results` of a CRM list or search page. Both endpoints always send the array, so its
     * absence means the body was not the page (MakeHTTPRequest yields `{}` for an unreadable one), and
     * treating it as an empty page would end the scan early.
     */
    private RequireResults(response: RESTResponse, objectName: string): Record<string, unknown>[] {
        const results = (response.Body as { results?: unknown } | undefined)?.results;
        if (!Array.isArray(results)) {
            throw new Error(`[HubSpot] Fetch for ${objectName} returned HTTP ${response.Status} without a results array`);
        }
        return results as Record<string, unknown>[];
    }

    /**
     * Returns the records of a non-CRM page. These endpoints do not share one envelope; a body with none
     * of the known ones is an error for the same reason as in {@link RequireResults}.
     */
    private RequireNonCRMResults(response: RESTResponse, objectName: string, operation = 'Fetch'): Record<string, unknown>[] {
        const body = (response.Body ?? {}) as Record<string, unknown>;
        // SCIM uses 'Resources'; standard HubSpot endpoints use 'results', 'objects' or 'messages'.
        const collection = body['Resources'] ?? body['results'] ?? body['objects'] ?? body['messages'];
        if (!Array.isArray(collection)) {
            throw new Error(`[HubSpot] ${operation} for ${objectName} returned HTTP ${response.Status} without a record list this connector knows (keys: ${Object.keys(body).join(', ') || 'none'})`);
        }
        return collection as Record<string, unknown>[];
    }

    /**
     * Resolves the v4 wire from/to object types for an association. Uses explicit fromType/toType
     * config when present; otherwise falls back to apiPath segment order. Both
     * CreateAssociation and DeleteAssociation share this so create and archive always agree.
     */
    private GetAssociationWireTypes(
        assocConfig: typeof HubSpotConnector.ASSOCIATION_OBJECTS[number]
    ): { fromType: string; toType: string } {
        const segments = assocConfig.apiPath.split('/').filter(Boolean);
        return {
            fromType: assocConfig.fromType ?? segments.at(-2)!,
            toType: assocConfig.toType ?? segments.at(-1)!,
        };
    }

    /**
     * Resolves the default HUBSPOT_DEFINED association typeId for a (fromType, toType) pair via
     * GET /crm/v4/associations/{fromType}/{toType}/labels, cached per pair for the connector's life.
     * Picks the unlabeled HUBSPOT_DEFINED entry (label === null) as the plain default; if none is
     * unlabeled, falls back to the sole/first HUBSPOT_DEFINED entry. Returns null on lookup failure
     * or when no HUBSPOT_DEFINED entry exists — callers MUST treat null as a hard error (never
     * silently send empty types).
     */
    private async ResolveAssociationTypeId(
        auth: RESTAuthContext,
        headers: Record<string, string>,
        fromType: string,
        toType: string
    ): Promise<number | null> {
        const cacheKey = `${fromType}/${toType}`;
        const cached = this._assocTypeIdCache.get(cacheKey);
        if (cached != null) return cached;

        const url = `${HUBSPOT_API_BASE}/crm/v4/associations/${fromType}/${toType}/labels`;
        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        if (response.Status < 200 || response.Status >= 300) {
            console.warn(`[HubSpot] /labels lookup failed for ${cacheKey}: HTTP ${response.Status}`);
            return null;
        }

        const body = response.Body as { results?: Array<{ category?: string; typeId?: number; label?: string | null }> } | undefined;
        const defined = (body?.results ?? []).filter(r => r.category === 'HUBSPOT_DEFINED' && r.typeId != null);
        if (defined.length === 0) return null;

        const unlabeled = defined.find(r => r.label == null);
        const chosen = (unlabeled ?? defined[0]).typeId!;
        this._assocTypeIdCache.set(cacheKey, chosen);
        return chosen;
    }

    /**
     * Validates a v4 association batch/create response BODY (not just the HTTP status).
     * HubSpot returns 2xx even when zero associations are created — on the legacy empty-`types`
     * no-op (empty results, no errors) and on validation failures (empty results + numErrors).
     * Returns null when the operation genuinely completed; otherwise a human-readable error.
     * Predicate verified against live HubSpot batch/create responses.
     */
    private GetAssociationBatchError(response: RESTResponse): string | null {
        if (response.Status < 200 || response.Status >= 300) {
            const b = response.Body as Record<string, unknown> | undefined;
            return b?.['message'] ? String(b['message']) : `HTTP ${response.Status}`;
        }
        const body = response.Body as {
            status?: string;
            results?: unknown[];
            errors?: Array<{ message?: string }>;
            numErrors?: number;
        } | undefined;

        if (body?.numErrors || (body?.errors && body.errors.length > 0)) {
            return body.errors?.[0]?.message ?? `HubSpot reported ${body?.numErrors ?? body?.errors?.length} association error(s)`;
        }
        if (body?.status && body.status !== 'COMPLETE') {
            return `association batch status was '${body.status}', expected 'COMPLETE'`;
        }
        if (!body?.results || body.results.length === 0) {
            return `HubSpot returned no association results (2xx but nothing linked)`;
        }
        return null;
    }

    /**
     * Validates a v3 batch/upsert response BODY (not just the HTTP status). HubSpot's batch
     * envelope can return a 2xx while reporting per-input failures via `numErrors`/`errors`,
     * an incomplete `status`, or an empty `results` array. Returns null when the upsert
     * genuinely produced a record; otherwise a human-readable error. Mirrors the
     * GetAssociationBatchError precedent — never trust a bare 2xx on a batch endpoint.
     */
    private GetBatchUpsertError(response: RESTResponse): string | null {
        if (response.Status < 200 || response.Status >= 300) {
            const b = response.Body as Record<string, unknown> | undefined;
            return b?.['message'] ? String(b['message']) : `HTTP ${response.Status}`;
        }
        const body = response.Body as {
            status?: string;
            results?: Array<{ id?: unknown }>;
            errors?: Array<{ message?: string }>;
            numErrors?: number;
        } | undefined;

        if (body?.numErrors || (body?.errors && body.errors.length > 0)) {
            return body.errors?.[0]?.message ?? `HubSpot reported ${body?.numErrors ?? body?.errors?.length} upsert error(s)`;
        }
        if (body?.status && body.status !== 'COMPLETE') {
            return `upsert batch status was '${body.status}', expected 'COMPLETE'`;
        }
        if (!body?.results || body.results.length === 0) {
            return `HubSpot returned no upsert results (2xx but nothing written)`;
        }
        // A 2xx result with no usable id means the write didn't really land — reporting success here
        // would hand the caller an empty ExternalID and silently break any later lookup keyed on it.
        if (body.results[0]?.id == null || String(body.results[0].id).length === 0) {
            return `HubSpot upsert result is missing an object id (2xx but no id to link)`;
        }
        return null;
    }

    /** Builds a CRUDResult for error responses. */
    private BuildCRUDErrorResult(response: RESTResponse, operation: string, objectName: string): CRUDResult {
        const bodyObj = response.Body as Record<string, unknown> | undefined;
        let message: string;
        if (response.Status === 403) {
            message = `[HubSpot] 403 Forbidden — required scope missing for ${operation} on '${objectName}'. ` +
                `Add the required scope to your HubSpot app and reconnect.`;
        } else {
            message = bodyObj?.['message']
                ? String(bodyObj['message'])
                : `[HubSpot] ${operation} on ${objectName} failed (HTTP ${response.Status})`;
        }
        return {
            Success: false,
            ErrorMessage: message,
            StatusCode: response.Status,
        };
    }

    // ─── Abstract method implementations (BaseRESTIntegrationConnector) ──

    protected async Authenticate(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<RESTAuthContext> {
        if (this._cachedAuth) return this._cachedAuth;
        console.log(`[HubSpot] Authenticating...`);
        const credentials = await this.LoadCredentials(companyIntegration, contextUser);
        const config = this.BuildConnectionConfig(credentials, companyIntegration);
        this._config = config;
        // Do NOT log credential-derived info (token length, prefix, etc.) — would leak secret-shape data into MJAPI logs.
        const auth: HubSpotAuthContext = {
            Token: credentials.AccessToken,
            Credentials: credentials,
            Config: config,
        };
        this._cachedAuth = auth;
        return auth;
    }

    protected BuildHeaders(auth: RESTAuthContext): Record<string, string> {
        return {
            'Authorization': `Bearer ${auth.Token}`,
            'Accept': 'application/json',
        };
    }

    protected async MakeHTTPRequest(
        _auth: RESTAuthContext,
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown
    ): Promise<RESTResponse> {
        // Throttle: ensure minimum interval between requests
        const minInterval = this.effectiveMinRequestIntervalMs;
        const elapsed = Date.now() - this.lastRequestTime;
        if (elapsed < minInterval) {
            await this.Sleep(minInterval - elapsed);
        }

        const maxRetries = this.effectiveMaxRetries;
        for (let attempt = 0; attempt <= maxRetries; attempt++) {
            const response = await this.FetchWithTimeout(url, method, headers, body);
            this.lastRequestTime = Date.now();

            if (response.status === 429) {
                const delayMs = this.CalculateRetryDelay(response, attempt);
                console.warn(
                    `[HubSpot] Rate limited (429), retrying in ${delayMs}ms ` +
                    `(attempt ${attempt + 1}/${maxRetries})`
                );
                await this.Sleep(delayMs);
                continue;
            }

            // Handle empty responses (e.g., 204 No Content from DELETE)
            if (response.status === 204) {
                return this.BuildRESTResponse(response, {});
            }

            let responseBody: unknown;
            try {
                responseBody = await response.json();
            } catch {
                // Non-JSON body (e.g. HTML error page) — treat as empty object
                responseBody = {};
            }
            return this.BuildRESTResponse(response, responseBody);
        }

        // The loop only retries on 429 (every other status returns above), so exhausting retries here
        // means sustained 429 rate-limiting. Carry the "429 rate limit" marker so ClassifyError →
        // RATE_LIMIT_EXCEEDED and the engine's adaptive limiter / ExtractRetryAfterMs react correctly.
        throw new Error(`HubSpot 429 rate limit: request failed after ${maxRetries} retries (sustained throttling): ${url}`);
    }

    protected NormalizeResponse(
        rawBody: unknown,
        responseDataKey: string | null
    ): Record<string, unknown>[] {
        const body = rawBody as Record<string, unknown>;

        let records: unknown[];
        if (responseDataKey != null) {
            const data = body[responseDataKey];
            if (!data || !Array.isArray(data)) return [];
            records = data;
        } else if (Array.isArray(rawBody)) {
            records = rawBody;
        } else {
            return [];
        }

        const flattened = records.map(r => this.FlattenHubSpotRecord(r as Record<string, unknown>));
        console.log(`[HubSpot] NormalizeResponse: ${flattened.length} records flattened`);
        return flattened;
    }

    protected ExtractPaginationInfo(
        rawBody: unknown,
        _paginationType: PaginationType,
        _currentPage: number,
        _currentOffset: number,
        _pageSize: number
    ): PaginationState {
        const body = rawBody as Record<string, unknown>;
        const paging = body['paging'] as { next?: { after?: string } } | undefined;
        const nextCursor = paging?.next?.after;

        if (nextCursor) {
            return { HasMore: true, NextCursor: nextCursor };
        }

        return { HasMore: false };
    }

    protected GetBaseURL(_companyIntegration: MJCompanyIntegrationEntity, _auth: RESTAuthContext): string {
        return HUBSPOT_API_BASE;
    }

    // ─── HubSpot-specific pagination ─────────────────────────────────

    /**
     * Overrides base pagination URL building to use HubSpot's parameter names.
     * HubSpot uses `after` for cursor pagination (not `cursor`), and needs
     * `limit` instead of `pageSize`. Also appends `properties` query param.
     */
    protected override BuildPaginatedURL(
        basePath: string,
        obj: MJIntegrationObjectEntity,
        _page: number,
        _offset: number,
        cursor?: string
    ): string {
        const separator = basePath.includes('?') ? '&' : '?';
        const objectName = this.ExtractObjectNameFromPath(basePath);
        const propertiesParam = this.BuildPropertiesParam(objectName);

        if (cursor) {
            return `${basePath}${separator}limit=${obj.DefaultPageSize}&after=${encodeURIComponent(cursor)}${propertiesParam}`;
        }

        return `${basePath}${separator}limit=${obj.DefaultPageSize}${propertiesParam}`;
    }

    // ─── TestConnection ─────────────────────────────────────────────

    /** Tests connectivity by authenticating and fetching 1 contact. */
    public async TestConnection(
        companyIntegration: MJCompanyIntegrationEntity,
        _contextUser: UserInfo
    ): Promise<ConnectionTestResult> {
        try {
            const auth = await this.Authenticate(companyIntegration, _contextUser);
            const headers = this.BuildHeaders(auth);
            const response = await this.MakeHTTPRequest(
                auth,
                `${HUBSPOT_API_BASE}/crm/v3/objects/contacts?limit=1`,
                'GET',
                headers
            );

            if (response.Status >= 200 && response.Status < 300) {
                const hubSpotAuth = auth as HubSpotAuthContext;
                return {
                    Success: true,
                    Message: 'Successfully connected to HubSpot CRM API',
                    ServerVersion: `HubSpot CRM API ${hubSpotAuth.Credentials.ApiVersion}`,
                };
            }

            const bodyPreview = typeof response.Body === 'string'
                ? response.Body.slice(0, 500)
                : JSON.stringify(response.Body).slice(0, 500);
            return {
                Success: false,
                Message: `HubSpot API returned ${response.Status}: ${bodyPreview}`,
            };
        } catch (err: unknown) {
            const message = err instanceof Error ? err.message : String(err);
            return { Success: false, Message: `Connection failed: ${message}` };
        }
    }

    // ─── GetDefaultFieldMappings ──────────────────────────────────

    public override GetDefaultFieldMappings(
        objectName: string,
        _entityName: string
    ): DefaultFieldMapping[] {
        switch (objectName) {
            case 'contacts':
                return [
                    { SourceFieldName: 'email', DestinationFieldName: 'Email', IsKeyField: true },
                    { SourceFieldName: 'firstname', DestinationFieldName: 'FirstName' },
                    { SourceFieldName: 'lastname', DestinationFieldName: 'LastName' },
                    { SourceFieldName: 'phone', DestinationFieldName: 'Phone' },
                    { SourceFieldName: 'company', DestinationFieldName: 'CompanyName' },
                    { SourceFieldName: 'lifecyclestage', DestinationFieldName: 'Status' },
                ];
            case 'companies':
                return [
                    { SourceFieldName: 'name', DestinationFieldName: 'Name', IsKeyField: true },
                    { SourceFieldName: 'domain', DestinationFieldName: 'Website' },
                    { SourceFieldName: 'industry', DestinationFieldName: 'Industry' },
                    { SourceFieldName: 'city', DestinationFieldName: 'City' },
                    { SourceFieldName: 'state', DestinationFieldName: 'State' },
                ];
            case 'deals':
                return [
                    { SourceFieldName: 'dealname', DestinationFieldName: 'Name', IsKeyField: true },
                    { SourceFieldName: 'amount', DestinationFieldName: 'Amount' },
                    { SourceFieldName: 'dealstage', DestinationFieldName: 'Stage' },
                    { SourceFieldName: 'closedate', DestinationFieldName: 'CloseDate' },
                    { SourceFieldName: 'pipeline', DestinationFieldName: 'Pipeline' },
                ];
            default:
                return [];
        }
    }

    // ─── Default Configuration ──────────────────────────────────────

    public override GetDefaultConfiguration(): DefaultIntegrationConfig {
        return {
            DefaultSchemaName: 'HubSpot',
            DefaultObjects: [],  // Objects are auto-discovered from metadata via DiscoverObjects
        };
    }

    // ─── Schema Discovery Helpers ────────────────────────────────────

    /** Converts a HubSpot property definition to ExternalFieldSchema format */
    public MapPropertyToField(prop: HubSpotPropertyDef): {
        Name: string;
        Label: string;
        DataType: string;
        IsRequired: boolean;
        IsUniqueKey: boolean;
        IsReadOnly: boolean;
    } {
        return {
            Name: prop.name,
            Label: prop.label || prop.name,
            DataType: this.MapHubSpotType(prop.type, prop.fieldType),
            IsRequired: false, // HubSpot doesn't expose required via properties API
            IsUniqueKey: prop.hasUniqueValue,
            IsReadOnly: prop.calculated || (prop.modificationMetadata?.readOnlyValue ?? false),
        };
    }

    /** Maps HubSpot type + fieldType to a simplified data type string */
    public MapHubSpotType(type: string, fieldType: string): string {
        switch (type) {
            case 'string':
                if (fieldType === 'textarea') return 'text';
                if (fieldType === 'html') return 'html';
                return 'string';
            case 'number':
                return 'number';
            case 'date':
            case 'datetime':
                return 'datetime';
            case 'bool':
                return 'boolean';
            case 'enumeration':
                return 'enum';
            case 'json':
                // HubSpot json-type properties can be arbitrarily large objects.
                // Map to 'text' so the schema builder creates nvarchar(MAX) columns.
                return 'text';
            case 'phone_number':
                return 'string';
            default:
                return type;
        }
    }

    // ─── Configuration parsing ────────────────────────────────────

    /**
     * Builds a HubSpotConnectionConfig from credentials and optional overrides
     * from the CompanyIntegration Configuration JSON.
     */
    private BuildConnectionConfig(
        credentials: HubSpotCredentials,
        companyIntegration: MJCompanyIntegrationEntity
    ): HubSpotConnectionConfig {
        const config: HubSpotConnectionConfig = {
            AccessToken: credentials.AccessToken,
            ApiVersion: credentials.ApiVersion,
        };

        const configJson = companyIntegration.Configuration;
        if (configJson) {
            this.ApplyConfigOverrides(config, configJson);
        }

        return config;
    }

    /**
     * Parses optional performance overrides from Configuration JSON and applies
     * them to the provided config object. Invalid/missing values are silently ignored.
     */
    private ApplyConfigOverrides(config: HubSpotConnectionConfig, json: string): void {
        try {
            const parsed = JSON.parse(json) as Record<string, unknown>;
            const parseOptionalInt = (key: string): number | undefined => {
                const v = parsed[key];
                if (v == null) return undefined;
                const n = Number(v);
                return isNaN(n) ? undefined : Math.floor(n);
            };

            config.MaxRetries = parseOptionalInt('MaxRetries');
            config.RequestTimeoutMs = parseOptionalInt('RequestTimeoutMs');
            config.MinRequestIntervalMs = parseOptionalInt('MinRequestIntervalMs');
        } catch {
            // Configuration JSON may not be valid JSON or may only contain credentials — ignore
        }
    }

    // ─── Credential management ────────────────────────────────────

    /**
     * Reads credentials from CompanyIntegration.CredentialID -> Credential.Values JSON,
     * or falls back to CompanyIntegration Configuration JSON for backwards compat.
     */
    private async LoadCredentials(
        companyIntegration: MJCompanyIntegrationEntity,
        contextUser: UserInfo
    ): Promise<HubSpotCredentials> {
        // Try loading from linked Credential entity first
        const credentialID = companyIntegration.CredentialID;
        if (credentialID) {
            const creds = await this.LoadFromCredentialEntity(credentialID, contextUser);
            if (creds) return creds;
        }

        // Fallback: read from CompanyIntegration Configuration JSON
        const configJson = companyIntegration.Configuration;
        if (configJson) {
            const creds = this.ParseCredentialJson(configJson);
            if (creds) return creds;
        }

        throw new Error(
            'No HubSpot credentials found. Attach a credential with an accessToken or apiKey, ' +
            'or set Configuration JSON on the CompanyIntegration.'
        );
    }

    /** Loads credentials from a Credential entity by ID. */
    private async LoadFromCredentialEntity(credentialID: string, contextUser: UserInfo, provider?: IMetadataProvider): Promise<HubSpotCredentials | null> {
        const md = provider ?? new Metadata();
        const credential = await md.GetEntityObject<MJCredentialEntity>('MJ: Credentials', contextUser);
        const loaded = await credential.Load(credentialID);
        if (!loaded || !credential.Values) return null;

        return this.ParseCredentialJson(credential.Values);
    }

    /** Parses a JSON string to extract HubSpot credentials. Returns null if no token found. */
    private ParseCredentialJson(json: string): HubSpotCredentials | null {
        try {
            const parsed = JSON.parse(json) as Record<string, string>;
            const token = parsed['accessToken'] ?? parsed['AccessToken'] ?? parsed['apiKey'] ?? parsed['ApiKey'];
            if (token) {
                return {
                    AccessToken: token,
                    ApiVersion: parsed['apiVersion'] ?? DEFAULT_API_VERSION,
                };
            }
            return null;
        } catch {
            return null;
        }
    }

    // ─── Response flattening ─────────────────────────────────────────

    /**
     * Flattens a HubSpot CRM record from the nested format:
     *   { id, properties: { field1, field2 }, createdAt, updatedAt, archived }
     * into a flat record with all properties at the top level,
     * plus system fields (hs_object_id, createdAt, updatedAt, archived).
     */
    private FlattenHubSpotRecord(record: Record<string, unknown>): Record<string, unknown> {
        const properties = record['properties'] as Record<string, string | null> | undefined;
        const result: Record<string, unknown> = {};

        // Add flattened properties — HubSpot uses '' to mean "no value" for all
        // property types, which causes SQL errors on datetime/numeric columns.
        // Normalize empty strings to null so nullable DB columns receive NULL.
        if (properties) {
            for (const [key, value] of Object.entries(properties)) {
                result[key] = value === '' ? null : value;
            }
        }

        // Add system fields (these override any conflicting property names)
        result['hs_object_id'] = record['id'];
        result['createdAt'] = record['createdAt'];
        result['updatedAt'] = record['updatedAt'];
        result['archived'] = record['archived'];

        return result;
    }

    // ─── Association fetch (v4 API) ───────────────────────────────────

    /**
     * Overrides FetchChanges to support three fetch strategies:
     *
     * 1. **Association objects** → v4 per-object associations endpoint
     * 2. **Incremental sync** (watermark set) → HubSpot search API with a server-side
     *    modified-date filter, then the records archived (deleted) since the watermark
     * 3. **Full load** (no watermark / first sync) → standard list API via base class
     */
    public override async FetchChanges(ctx: FetchContext): Promise<FetchBatchResult> {
        const obj = this.GetCachedObject(ctx.CompanyIntegration.IntegrationID, ctx.ObjectName);
        if (obj.Category === 'Association') {
            return this.FetchAssociationChanges(ctx, obj);
        }

        // Non-CRM objects (Marketing, CMS, etc.) don't support the CRM search API.
        // Use the base class list endpoint (reads APIPath from IntegrationObject) with
        // client-side watermark filtering.
        const nonCrm = this.GetNonCRMObject(ctx.ObjectName);
        if (nonCrm) {
            return this.FetchNonCRMChanges(ctx, nonCrm);
        }

        if (ctx.WatermarkValue) {
            return this.FetchIncrementalChanges(ctx, ctx.WatermarkValue);
        }

        // First sync (no watermark): use list API for full load.
        // Cannot use super.FetchChanges here — the base class reads raw HubSpot records
        // without flattening the nested {id, properties: {...}} envelope, so ExternalID
        // would resolve to '' (raw['hs_object_id'] is undefined at the top level).
        return this.FetchCRMFullLoad(ctx);
    }

    /**
     * Full-load path for CRM objects (first sync, no watermark).
     * Uses the CRM list endpoint with property expansion and FlattenHubSpotRecord so that
     * ExternalID is correctly built from hs_object_id (mirroring FetchLiveChanges).
     * The base class FetchChanges cannot be used here because it reads raw[field] without
     * flattening, causing ExternalID="" for every record.
     */
    private async FetchCRMFullLoad(ctx: FetchContext): Promise<FetchBatchResult> {
        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        const limit = Math.min(ctx.BatchSize ?? 100, 100); // HubSpot CRM list API max is 100
        const { URL: url, Deferred: deferred } = this.PlanListRequest(ctx, `limit=${limit}`, ctx.CurrentCursor);

        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        this.AssertFetchSucceeded(response, ctx.ObjectName, !ctx.CurrentCursor);
        const page = await this.ReadDeferredProperties(auth, ctx.ObjectName, this.RequireResults(response, ctx.ObjectName), deferred, false);
        const records = page.Results.map(raw => this.ToSyncRecord(raw, ctx.ObjectName, ctx.RequestedSourceFields));

        const nextCursor = this.NextAfter(response);
        const hasMore = nextCursor != null;

        let newWatermark: string | undefined;
        if (!hasMore) {
            const dateField = this.GetWatermarkField(ctx.ObjectName);
            const latest = this.FindLatestDate(records, dateField);
            if (latest) newWatermark = latest;
        }

        return {
            Records: records,
            HasMore: hasMore,
            NextCursor: nextCursor,
            NewWatermarkValue: newWatermark,
            ...(page.Warnings.length > 0 ? { Warnings: page.Warnings } : {}),
        };
    }

    /** Plans one CRM list request, see {@link FitPropertiesInURL}. */
    private PlanListRequest(ctx: FetchContext, query: string, after: string | undefined): { URL: string; Deferred: string[] } {
        return this.FitPropertiesInURL(ctx.ObjectName, ctx.RequestedSourceFields, names =>
            `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}?${query}${this.PropertiesParam(names)}` +
            (after ? `&after=${encodeURIComponent(after)}` : ''));
    }

    /**
     * Puts an object's usual property list plus `requested` in the URL. When that would make the URL too long,
     * it carries the essential properties only and the rest are `Deferred` to {@link ReadDeferredProperties}.
     */
    private FitPropertiesInURL(objectName: string, requested: string[] | undefined, urlFor: (names: string[]) => string): { URL: string; Deferred: string[] } {
        const properties = this.BuildEffectiveProperties(objectName, requested);
        const full = urlFor(properties);
        if (full.length <= MAX_LIST_URL_CHARS) return { URL: full, Deferred: [] };
        const essential = this.EssentialProperties(objectName);
        return { URL: urlFor(essential), Deferred: properties.filter(p => !essential.includes(p)) };
    }

    /**
     * Adds the properties that did not fit in the request that found these records, reading them by id
     * through the v3 batch endpoint. Makes no request when nothing was deferred.
     *
     * The values the page already carried win over the batch's. The modified date therefore stays the one
     * seen first, so an edit made between the two requests can only be read twice, never skipped.
     *
     * A live record HubSpot reports as not found was deleted since the page was read. It is left out, with
     * a warning: half a record would overwrite the missing fields with nothing. A record missing for any
     * other reason is an error, because leaving it out would lose it silently (#543). An archived record is
     * always kept, because its id is all a delete needs.
     */
    private async ReadDeferredProperties(
        auth: RESTAuthContext,
        objectName: string,
        page: Record<string, unknown>[],
        deferred: string[],
        archived: boolean
    ): Promise<{ Results: Record<string, unknown>[]; Warnings: FetchWarning[] }> {
        if (deferred.length === 0 || page.length === 0) return { Results: page, Warnings: [] };

        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${objectName}/batch/read${archived ? '?archived=true' : ''}`;
        const read = new Map<string, Record<string, unknown>>();
        const gone = new Set<string>();
        for (let p = 0; p < deferred.length; p += PROPERTIES_PER_BATCH_READ) {
            const properties = deferred.slice(p, p + PROPERTIES_PER_BATCH_READ);
            const ids = page.map(raw => String(raw['id'])).filter(id => !gone.has(id));
            for (let i = 0; i < ids.length; i += OBJECTS_PER_BATCH_READ) {
                const batch = ids.slice(i, i + OBJECTS_PER_BATCH_READ);
                const response = await this.MakeHTTPRequest(auth, url, 'POST', this.BuildHeaders(auth), {
                    inputs: batch.map(id => ({ id })), properties, propertiesWithHistory: [],
                });
                this.AssertFetchSucceeded(response, objectName, false);
                const { Found: found, NotFound: notFound } = this.RequireCompleteBatchRead(response, batch, objectName);
                for (const [id, values] of found) read.set(id, { ...read.get(id), ...values });
                if (archived) continue;
                const missing = batch.filter(id => !found.has(id));
                this.AssertReportedNotFound(missing, notFound, objectName);
                for (const id of missing) gone.add(id);
            }
        }

        const results = page.filter(raw => !gone.has(String(raw['id']))).map(raw => ({
            ...raw,
            properties: { ...read.get(String(raw['id'])), ...(raw['properties'] as Record<string, unknown> | undefined) },
        }));
        const warnings: FetchWarning[] = gone.size === 0 ? [] : [{
            Code: 'RECORDS_DELETED_DURING_READ',
            Message: `${gone.size} ${objectName} record(s) were deleted in HubSpot while they were being read, so they are not part of this batch.`,
            Data: { object: objectName, ids: [...gone] },
        }];
        return { Results: results, Warnings: warnings };
    }

    /**
     * The properties a batch read returned per record id, and the ids it reports as not found. A 2xx alone does
     * not mean the read worked, so this throws unless HubSpot says it is `COMPLETE`, every result has an id and
     * properties, and the only errors are not-found reports about requested ids. Anything else could leave
     * properties out, which the sync would then clear.
     */
    private RequireCompleteBatchRead(response: RESTResponse, requested: string[], objectName: string): { Found: Map<string, Record<string, unknown>>; NotFound: Set<string> } {
        const refuse = (reason: string): Error => new Error(
            `[HubSpot] The batch read of ${objectName} (HTTP ${response.Status}) ${reason}; stopping so that no property is lost`
        );
        const results: unknown[] = this.RequireResults(response, objectName);
        const { status, errors: reported, numErrors } = response.Body as { status?: unknown; errors?: unknown; numErrors?: unknown };
        if (status !== 'COMPLETE') throw refuse(`has status ${JSON.stringify(status) ?? 'none'} instead of "COMPLETE"`);
        if (reported != null && !Array.isArray(reported)) throw refuse(`reported errors in an unknown form: ${JSON.stringify(reported).slice(0, 300)}`);

        const errors: unknown[] = reported ?? [];
        const notFound = new Set<string>();
        for (const error of errors) {
            const ids = this.NotFoundIds(error);
            if (!ids || !ids.every(id => requested.includes(id))) throw refuse(`reported an error: ${JSON.stringify(error).slice(0, 300)}`);
            for (const id of ids) notFound.add(id);
        }
        // HubSpot does not document whether numErrors counts the error entries or the ids inside them.
        if (numErrors != null && !(Number(numErrors) <= Math.max(errors.length, notFound.size))) {
            throw refuse(`reported ${JSON.stringify(numErrors)} error(s) but described only ${errors.length}`);
        }

        const found = new Map<string, Record<string, unknown>>();
        for (const result of results) {
            const { id, properties } = this.IsPlainObject(result) ? result : {};
            const key = typeof id === 'string' || typeof id === 'number' ? String(id).trim() : '';
            if (key === '' || !this.IsPlainObject(properties)) throw refuse(`returned a result without an id or properties: ${JSON.stringify(result)?.slice(0, 300)}`);
            if (notFound.has(key)) throw refuse(`returned record ${key} and also reported it as not found`);
            found.set(key, properties);
        }
        return { Found: found, NotFound: notFound };
    }

    /** The ids an `OBJECT_NOT_FOUND` batch error names, or null when the error is anything else or names none. */
    private NotFoundIds(error: unknown): string[] | null {
        if (!this.IsPlainObject(error) || error['category'] !== 'OBJECT_NOT_FOUND' || !this.IsPlainObject(error['context'])) return null;
        const ids = error['context']['ids'];
        return Array.isArray(ids) && ids.length > 0 ? ids.map(id => String(id)) : null;
    }

    private IsPlainObject(value: unknown): value is Record<string, unknown> {
        return typeof value === 'object' && value !== null && !Array.isArray(value);
    }

    /** Throws unless every one of these ids, which a batch read did not return, was reported as not found. */
    private AssertReportedNotFound(missing: string[], notFound: Set<string>, objectName: string): void {
        const unexplained = missing.filter(id => !notFound.has(id));
        if (unexplained.length === 0) return;
        throw new Error(
            `[HubSpot] The batch read of ${objectName} did not return ${unexplained.length} requested record(s) ` +
            `(${unexplained.slice(0, 5).join(', ')}${unexplained.length > 5 ? ', …' : ''}) and did not report them as deleted; stopping so that no record is lost`
        );
    }

    /**
     * Maps a raw CRM record to the flattened shape the sync engine stores. `requested` are the mapped field
     * names of this read, see {@link AliasRequestedFields}.
     */
    private ToSyncRecord(raw: Record<string, unknown>, objectName: string, requested?: string[]): ExternalRecord {
        const flat = this.AliasRequestedFields(this.FlattenHubSpotRecord(raw), requested);
        return { ExternalID: String(flat['hs_object_id'] ?? ''), ObjectType: objectName, Fields: flat };
    }

    /**
     * Adds a mapped field under the mapping's own spelling when HubSpot returned it in another case. HubSpot
     * names are lower case, but the engine looks up a mapping's source field exactly, so `Custom_Tier` would
     * miss `custom_tier` and clear the destination. HubSpot's own key stays. A name that matches several keys
     * is left alone, because picking one would be a guess.
     */
    private AliasRequestedFields(fields: Record<string, unknown>, requested: string[] | undefined): Record<string, unknown> {
        const returned = Object.keys(fields);
        for (const name of (requested ?? []).map(n => n.trim())) {
            if (name === '' || Object.hasOwn(fields, name)) continue;
            const matches = returned.filter(key => key.toLowerCase() === name.toLowerCase());
            if (matches.length === 1) fields[name] = fields[matches[0]];
        }
        return fields;
    }

    /** The `after` token of the next page, or undefined on the last one. */
    private NextAfter(response: RESTResponse): string | undefined {
        return (response.Body as { paging?: { next?: { after?: string } } } | undefined)?.paging?.next?.after;
    }

    /**
     * Fetches all pages from a single non-CRM API endpoint URL, accumulating all records.
     * Used as a building block for both flat and parameterized endpoint fetches.
     */
    private async FetchAllPagesFromURL(
        auth: RESTAuthContext,
        baseUrl: string,
        pkField: string,
        objectName: string
    ): Promise<ExternalRecord[]> {
        const headers = this.BuildHeaders(auth);
        const allRecords: ExternalRecord[] = [];
        let cursor: string | undefined;

        do {
            const url = cursor ? `${baseUrl}&after=${encodeURIComponent(cursor)}` : baseUrl;
            const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
            this.AssertFetchSucceeded(response, objectName, !cursor);

            const results = this.RequireNonCRMResults(response, objectName);
            for (const raw of results) {
                allRecords.push(this.NonCRMRawToExternalRecord(raw, objectName, pkField));
            }

            // Only follow pagination cursor when results were returned (avoid infinite loop)
            cursor = results.length > 0 ? this.NextAfter(response) : undefined;
        } while (cursor);

        return allRecords;
    }

    /**
     * Handles parameterized endpoints (apiPath with {placeholder}) by fan-out:
     * fetches all parent records, then fetches children for each parent ID.
     * All child records are accumulated and returned as a single batch (HasMore: false).
     *
     * A parent that no longer exists (404) is skipped with a warning; any other failure ends the fetch.
     */
    private async FetchParameterizedChanges(
        ctx: FetchContext,
        objConfig: HubSpotNonCRMObjectConfig
    ): Promise<FetchBatchResult> {
        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);

        // Find and validate parent config
        const parentConfig = HubSpotConnector.NON_CRM_OBJECTS.find(o => o.name === objConfig.parentObject);
        if (!parentConfig) {
            throw new Error(`[HubSpot] ${ctx.ObjectName}: parentObject '${objConfig.parentObject}' is not in NON_CRM_OBJECTS`);
        }

        // Fetch all parent records
        const parentUrl = `${HUBSPOT_API_BASE}${parentConfig.apiPath}?limit=100`;
        const parentRecords = await this.FetchAllPagesFromURL(auth, parentUrl, parentConfig.pkField, parentConfig.name);
        if (parentRecords.length === 0) {
            return { Records: [], HasMore: false };
        }

        // Extract the placeholder name from the apiPath (e.g. '{pipelineId}' → 'pipelineId')
        const placeholderMatch = objConfig.apiPath.match(/\{([^}]+)\}/);
        if (!placeholderMatch) {
            throw new Error(`[HubSpot] ${ctx.ObjectName}: apiPath '${objConfig.apiPath}' has a parentObject but no {placeholder}`);
        }

        // Fan-out: fetch children for each parent
        const allChildren: ExternalRecord[] = [];
        const missingParents: string[] = [];
        let objectAnswered = false;
        for (const parent of parentRecords) {
            const parentId = String(parent.Fields[parentConfig.pkField] ?? parent.ExternalID ?? '');
            if (!parentId) continue;

            // Substitute placeholder with actual parent ID
            const childPath = objConfig.apiPath.replace(`{${placeholderMatch[1]}}`, encodeURIComponent(parentId));
            const childUrl = `${HUBSPOT_API_BASE}${childPath}?limit=100`;
            let children: ExternalRecord[];
            try {
                children = await this.FetchAllPagesFromURL(auth, childUrl, objConfig.pkField, ctx.ObjectName);
                objectAnswered = true;
            } catch (err) {
                // A refusal of one parent's first page: 404 means that parent is gone. Anything else says
                // the object is unavailable only as long as no other parent has answered for it.
                const refused = err instanceof HubSpotFetchError && err.code === 'OBJECT_UNAVAILABLE';
                if (refused && err.Status === 404) {
                    missingParents.push(parentId);
                    continue;
                }
                if (refused && objectAnswered) {
                    throw new HubSpotFetchError(`[HubSpot] Fetch for ${ctx.ObjectName} failed for one '${parentConfig.name}' parent: ${err.message}`, err.Status);
                }
                throw err;
            }

            // Tag each child with its parent ID so the record is traceable
            for (const child of children) {
                child.Fields[`_parent_${parentConfig.pkField}`] = parentId;
                allChildren.push(child);
            }
        }

        if (missingParents.length === parentRecords.length) {
            throw this.ObjectUnavailable(ctx.ObjectName, `HubSpot answered HTTP 404 for all ${parentRecords.length} '${parentConfig.name}' parent(s)`);
        }
        const warnings: FetchWarning[] = [];
        if (missingParents.length > 0) {
            warnings.push({
                Code: 'PARENT_NOT_FOUND',
                Message: `${missingParents.length} of ${parentRecords.length} '${parentConfig.name}' parent(s) answered HTTP 404, so their ${ctx.ObjectName} were not read.`,
                Data: { object: ctx.ObjectName, missing: missingParents.length, sample: missingParents.slice(0, 5) },
            });
        }

        // Apply watermark filtering client-side if watermark is set
        let filtered = allChildren;
        if (ctx.WatermarkValue) {
            const watermarkMs = new Date(ctx.WatermarkValue).getTime();
            filtered = allChildren.filter(r => {
                for (const key of ['updatedAt', 'updated', 'createdAt', 'hs_lastmodifieddate']) {
                    const val = r.Fields[key];
                    if (val && typeof val === 'string') {
                        const ms = new Date(val).getTime();
                        if (!isNaN(ms) && ms > watermarkMs) return true;
                    }
                }
                return false;
            });
        }

        const newWatermark = this.FindLatestDateInFields(filtered);
        return {
            Records: filtered,
            HasMore: false,
            NewWatermarkValue: newWatermark,
            Warnings: warnings,
        };
    }

    /**
     * Fetches records from non-CRM HubSpot APIs (Marketing, CMS, Files, etc.).
     * These endpoints use standard REST list pagination, not the CRM search API.
     * Watermark filtering is client-side based on date fields in the response.
     *
     * Dispatches to FetchParameterizedChanges when apiPath contains {placeholder}.
     */
    private async FetchNonCRMChanges(
        ctx: FetchContext,
        objConfig: HubSpotNonCRMObjectConfig
    ): Promise<FetchBatchResult> {
        if (objConfig.apiPath.includes('{appId}')) {
            throw this.ObjectUnavailable(ctx.ObjectName, 'its endpoint needs a HubSpot Developer App id, which this connector has no setting for');
        }

        // Parameterized endpoints (apiPath with {placeholder}) require fan-out across parent IDs.
        // Dispatch to the specialized handler instead of building a URL with a literal placeholder.
        if (objConfig.parentObject) {
            return this.FetchParameterizedChanges(ctx, objConfig);
        }

        const companyIntegration = ctx.CompanyIntegration as MJCompanyIntegrationEntity;
        const contextUser = ctx.ContextUser as UserInfo;
        const auth = await this.Authenticate(companyIntegration, contextUser);
        const headers = this.BuildHeaders(auth);

        // Build URL with pagination — varies by endpoint type
        const limit = ctx.BatchSize || 100;
        let url: string;
        let isScimPagination = false;

        if (objConfig.incrementalParam === 'startIndex') {
            // SCIM 2.0 endpoints (scim_users, scim_groups) use offset-based pagination:
            // startIndex is 1-based, count is page size. CurrentCursor stores next startIndex as string.
            isScimPagination = true;
            const startIndex = ctx.CurrentCursor ? parseInt(ctx.CurrentCursor, 10) : 1;
            url = `${HUBSPOT_API_BASE}${objConfig.apiPath}?startIndex=${startIndex}&count=${limit}`;
        } else {
            url = `${HUBSPOT_API_BASE}${objConfig.apiPath}?limit=${limit}`;
            if (ctx.CurrentCursor) {
                url += `&after=${encodeURIComponent(ctx.CurrentCursor)}`;
            }
        }

        // Server-side incremental filtering (preferred over client-side when the endpoint supports it)
        if (ctx.WatermarkValue && objConfig.serverIncrementalParam) {
            url += `&${objConfig.serverIncrementalParam}=${encodeURIComponent(ctx.WatermarkValue)}`;
        }

        const response = await this.MakeHTTPRequest(auth, url, 'GET', headers);
        this.AssertFetchSucceeded(response, ctx.ObjectName, !ctx.CurrentCursor);

        const results = this.RequireNonCRMResults(response, ctx.ObjectName);
        const body = response.Body as Record<string, unknown>;

        // Build ExternalRecords
        const records: ExternalRecord[] = results.map(raw =>
            this.NonCRMRawToExternalRecord(raw, ctx.ObjectName, objConfig.pkField)
        );

        // Client-side watermark filtering only when no server-side param is available
        const hasServerSideFilter = Boolean(ctx.WatermarkValue && objConfig.serverIncrementalParam);
        let filteredRecords = records;
        if (ctx.WatermarkValue && !hasServerSideFilter) {
            const watermarkMs = new Date(ctx.WatermarkValue).getTime();
            filteredRecords = records.filter(r => {
                // Check common date fields
                for (const key of ['updatedAt', 'updated', 'createdAt', 'hs_lastmodifieddate']) {
                    const val = r.Fields[key];
                    if (val && typeof val === 'string') {
                        const recMs = new Date(val).getTime();
                        if (!isNaN(recMs) && recMs > watermarkMs) return true;
                    }
                }
                return false;
            });
        }

        // Pagination cursor — varies by endpoint type
        let nextCursor: string | undefined;
        if (isScimPagination) {
            // SCIM: totalResults lets us know if there are more pages.
            // Next startIndex = current startIndex + count returned.
            const totalResults = (body['totalResults'] as number | undefined) ?? 0;
            const currentStart = ctx.CurrentCursor ? parseInt(ctx.CurrentCursor, 10) : 1;
            const nextStart = currentStart + results.length;
            nextCursor = results.length > 0 && nextStart <= totalResults ? String(nextStart) : undefined;
        } else {
            // Standard HubSpot cursor pagination — only trust when results were returned.
            // Some endpoints (e.g. conversation_threads) return a next.after cursor even on
            // the last page, causing an infinite loop if followed blindly.
            nextCursor = results.length > 0 ? this.NextAfter(response) : undefined;
        }

        // Set watermark from latest record
        let newWatermark: string | undefined;
        if (!nextCursor && filteredRecords.length > 0) {
            newWatermark = this.FindLatestDateInFields(filteredRecords);
        }

        return {
            Records: filteredRecords,
            HasMore: !!nextCursor,
            NextCursor: nextCursor,
            NewWatermarkValue: newWatermark,
        };
    }

    /**
     * Find the latest date value across common date fields in a set of records.
     */
    private FindLatestDateInFields(records: ExternalRecord[]): string | undefined {
        let latest = 0;
        let latestStr: string | undefined;
        const dateKeys = ['updatedAt', 'updated', 'createdAt', 'hs_lastmodifieddate', 'created', 'publishDate'];
        for (const r of records) {
            for (const key of dateKeys) {
                const val = r.Fields[key];
                if (val && typeof val === 'string') {
                    const ms = new Date(val).getTime();
                    if (!isNaN(ms) && ms > latest) {
                        latest = ms;
                        latestStr = val;
                    }
                }
            }
        }
        return latestStr;
    }

    /**
     * Incremental scan of a CRM object: the live records changed since the watermark, then the records
     * archived since it. Each call returns at most one page of records, so a large window or a mass
     * delete is never held in memory or squeezed into one call.
     *
     * The watermark is reported only with the last page. If any page fails, the error reaches the
     * engine with the watermark still where it was, and the next run reads the whole window again.
     */
    private async FetchIncrementalChanges(ctx: FetchContext, watermark: string): Promise<FetchBatchResult> {
        const cursor = this.ParseScanCursor(ctx.CurrentCursor);
        return cursor.Phase === 'live'
            ? this.FetchLiveChanges(ctx, watermark, cursor)
            : this.FetchArchivedChanges(ctx, watermark, cursor);
    }

    /** Parses the cursor this connector issued for the previous page; no cursor starts a new scan. */
    private ParseScanCursor(raw: string | undefined): HubSpotScanCursor {
        if (!raw) return { Phase: 'live' };
        const parsed = JSON.parse(raw) as HubSpotScanCursor;
        if (parsed.Phase !== 'live' && parsed.Phase !== 'archived') {
            throw new Error(`[HubSpot] Unrecognized scan cursor: ${raw}`);
        }
        return parsed;
    }

    /**
     * Reads one page of live records changed since the watermark, in hs_object_id order.
     *
     * Each page asks for ids greater than the last one read instead of using the API's `after` offset:
     *  - an offset cannot go past 10,000 results, and an id filter has no such limit;
     *  - HubSpot accepts one sort (#424), and ids are unique, so one sort is a complete order;
     *  - a record edited during the scan keeps its id, so it cannot move and push another record
     *    across a page boundary, which is what a modified-date order allows.
     */
    private async FetchLiveChanges(ctx: FetchContext, watermark: string, cursor: HubSpotScanCursor): Promise<FetchBatchResult> {
        const auth = await this.Authenticate(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ContextUser as UserInfo);
        const dateField = this.GetWatermarkField(ctx.ObjectName);
        const filters = [{ propertyName: dateField, operator: 'GTE', value: String(new Date(watermark).getTime()) }];
        if (cursor.Position) filters.push({ propertyName: 'hs_object_id', operator: 'GT', value: cursor.Position });

        const url = `${HUBSPOT_API_BASE}/crm/v3/objects/${ctx.ObjectName}/search`;
        const bodyWith = (properties: string[]): Record<string, unknown> => ({
            filterGroups: [{ filters }],
            sorts: [{ propertyName: 'hs_object_id', direction: 'ASCENDING' }],
            properties,
            limit: Math.min(ctx.BatchSize ?? 100, 100),
        });
        // A wide mapping does not fit in a search body. Search then finds the records, and their remaining
        // properties are read by id.
        const properties = this.BuildEffectiveProperties(ctx.ObjectName, ctx.RequestedSourceFields);
        const essential = this.EssentialProperties(ctx.ObjectName);
        const fits = JSON.stringify(bodyWith(properties)).length <= MAX_SEARCH_BODY_CHARS;
        const deferred = fits ? [] : properties.filter(p => !essential.includes(p));

        const response = await this.MakeHTTPRequest(auth, url, 'POST', this.BuildHeaders(auth), bodyWith(fits ? properties : essential));
        this.AssertFetchSucceeded(response, ctx.ObjectName, !ctx.CurrentCursor);

        // The scan advances on what search returned, before a record deleted since can be left out.
        const found = this.RequireResults(response, ctx.ObjectName);
        const remaining = (response.Body as { total?: number }).total ?? 0;
        if (found.length === 0 && remaining > 0) {
            throw new Error(`[HubSpot] Search for ${ctx.ObjectName} reported ${remaining} more record(s) but returned none, so the scan cannot continue without losing them`);
        }
        const position = this.AssertAscendingIds(found.map(raw => this.ToSyncRecord(raw, ctx.ObjectName)), cursor.Position, ctx.ObjectName);
        const page = await this.ReadDeferredProperties(auth, ctx.ObjectName, found, deferred, false);
        const batch = {
            Records: page.Results.map(raw => this.ToSyncRecord(raw, ctx.ObjectName, ctx.RequestedSourceFields)),
            ...(page.Warnings.length > 0 ? { Warnings: page.Warnings } : {}),
        };

        const progress: HubSpotScanCursor = {
            Phase: 'live',
            Position: position,
            Watermark: cursor.Watermark ?? this.WatermarkOfScan(response),
        };
        // As in FetchNonCRMChanges, a page token on an empty page is not a next page.
        if (found.length > 0 && this.NextAfter(response) != null) {
            return { ...batch, HasMore: true, NextCursor: JSON.stringify(progress) };
        }
        if (await this.AppliesDeletes(ctx)) {
            const next: HubSpotScanCursor = { ...progress, Phase: 'archived', Position: undefined };
            return { ...batch, HasMore: true, NextCursor: JSON.stringify(next) };
        }
        return { ...batch, HasMore: false, NewWatermarkValue: this.FinalWatermark(watermark, progress) };
    }

    /**
     * Reads archived (deleted) records up to the next page that has some archived since the watermark,
     * and returns those flagged `IsDeleted` so the engine applies the map's DeleteBehavior.
     *
     * HubSpot never returns archived records from search, so this reads the list endpoint. That
     * endpoint has no date filter: every archived record HubSpot still holds is paged through, and
     * older ones are dropped here. Pages with nothing new are passed over inside one call, because the
     * engine warns about a possible pagination bug after a few empty batches in a row.
     *
     * An object type with no archived listing (HTTP 400, 404 or 405 for the first page) still syncs its
     * live records. The run then carries a warning that deletes are not detected for it. A 403 is an
     * error instead: it can be fixed in HubSpot, and finishing the scan would lose the deletes until then.
     */
    private async FetchArchivedChanges(ctx: FetchContext, watermark: string, cursor: HubSpotScanCursor): Promise<FetchBatchResult> {
        const auth = await this.Authenticate(ctx.CompanyIntegration as MJCompanyIntegrationEntity, ctx.ContextUser as UserInfo);
        const deadline = Date.now() + ARCHIVED_SCAN_BUDGET_MS;

        let deleted: ExternalRecord[] = [];
        let position = cursor.Position;
        do {
            const { URL: url, Deferred: deferred } = this.PlanListRequest(ctx, 'archived=true&limit=100', position);
            const response = await this.MakeHTTPRequest(auth, url, 'GET', this.BuildHeaders(auth));
            if (!position && [400, 404, 405].includes(response.Status)) {
                return this.WithoutDeleteDetection(ctx.ObjectName, response.Status, this.FinalWatermark(watermark, cursor));
            }
            this.AssertFetchSucceeded(response, ctx.ObjectName, false);

            const recent = this.ArchivedSince(this.RequireResults(response, ctx.ObjectName), watermark);
            const page = await this.ReadDeferredProperties(auth, ctx.ObjectName, recent, deferred, true);
            deleted = page.Results.map(raw => ({ ...this.ToSyncRecord(raw, ctx.ObjectName, ctx.RequestedSourceFields), IsDeleted: true }));
            const next = this.NextAfter(response);
            if (next != null && next === position) {
                throw new Error(`[HubSpot] The archived ${ctx.ObjectName} listing returned the same page token twice ('${next}'), so the scan cannot advance`);
            }
            position = next;
        } while (position != null && deleted.length === 0 && Date.now() < deadline);

        if (position != null) {
            return { Records: deleted, HasMore: true, NextCursor: JSON.stringify({ ...cursor, Position: position }) };
        }
        return { Records: deleted, HasMore: false, NewWatermarkValue: this.FinalWatermark(watermark, cursor) };
    }

    /**
     * The records of an archived page that were deleted since the watermark. `archived` is checked on
     * each record, because a live row must never reach the delete pipeline. A record with no
     * `archivedAt` is kept: applying a delete twice is harmless, and dropping it would lose the delete.
     */
    private ArchivedSince(page: Record<string, unknown>[], watermark: string): Record<string, unknown>[] {
        const since = Date.parse(watermark);
        return page.filter(raw => raw['archived'] === true && (raw['archivedAt'] == null || Date.parse(String(raw['archivedAt'])) >= since));
    }

    /** Ends a scan whose object type has no archived listing: complete, but saying deletes were not read. */
    private WithoutDeleteDetection(objectName: string, status: number, newWatermark: string | undefined): FetchBatchResult {
        return {
            Records: [],
            HasMore: false,
            NewWatermarkValue: newWatermark,
            Warnings: [{
                Code: 'DELETE_DETECTION_UNAVAILABLE',
                Message: `HubSpot would not list archived ${objectName} (HTTP ${status}), so records deleted in HubSpot are not detected by incremental syncs. A full sync still finds them.`,
                Data: { object: objectName, status },
            }],
        };
    }

    /**
     * Checks that a page continues the scan in ascending id order and returns its last id.
     *
     * The next page asks for ids greater than that one, so a page that is out of order (ids compared as
     * text, for example) would make the scan skip records. HubSpot does not document the order, so it
     * is verified on every page instead of assumed.
     */
    private AssertAscendingIds(records: ExternalRecord[], previous: string | undefined, objectName: string): string | undefined {
        let last = previous;
        for (const { ExternalID: id } of records) {
            if (!/^\d+$/.test(id) || (last != null && BigInt(id) <= BigInt(last))) {
                throw new Error(`[HubSpot] Search for ${objectName} returned id '${id}' after '${last ?? ''}', which is not ascending order; stopping so that no record is skipped`);
            }
            last = id;
        }
        return last;
    }

    /** The watermark a scan earns by finishing, taken from HubSpot's own clock when it sends one. */
    private WatermarkOfScan(firstResponse: RESTResponse): string {
        const serverTime = Date.parse(firstResponse.Headers['date'] ?? '');
        return new Date((Number.isNaN(serverTime) ? Date.now() : serverTime) - SEARCH_INDEX_LAG_MS).toISOString();
    }

    /** The watermark to report for a finished scan, or undefined to keep the current one. It never moves back. */
    private FinalWatermark(current: string, scan: HubSpotScanCursor): string | undefined {
        return scan.Watermark && Date.parse(scan.Watermark) > Date.parse(current) ? scan.Watermark : undefined;
    }

    /**
     * Whether any active pull map of this object acts on deletes. When all of them ignore deletes, reading
     * the archived records is wasted requests, and the engine counts each one as a failed record.
     */
    private async AppliesDeletes(ctx: FetchContext): Promise<boolean> {
        const objectName = ctx.ObjectName.replace(/'/g, "''");
        const maps = await new RunView().RunView<{ DeleteBehavior: string }>({
            EntityName: 'MJ: Company Integration Entity Maps',
            ExtraFilter: `ExternalObjectName='${objectName}' AND SyncEnabled=1 AND Status='Active' AND SyncDirection<>'Push' AND CompanyIntegrationID='${ctx.CompanyIntegration.ID}'`,
            Fields: ['DeleteBehavior'],
            ResultType: 'simple',
            // The engine reads its maps live; a cached answer here could disagree with the one it acts on.
            BypassCache: true,
        }, ctx.ContextUser);
        if (!maps.Success) {
            throw new Error(`[HubSpot] Could not read the delete behavior of ${ctx.ObjectName}: ${maps.ErrorMessage}`);
        }
        return maps.Results.some(m => m.DeleteBehavior !== 'DoNothing');
    }

    /** Returns the watermark date field name for a given object type. */
    private GetWatermarkField(objectName: string): string {
        return objectName.toLowerCase() === 'contacts' ? 'lastmodifieddate' : 'hs_lastmodifieddate';
    }

    /** Finds the latest date value across records for a given field name. */
    private FindLatestDate(records: ExternalRecord[], fieldName: string): string | undefined {
        let latest: Date | null = null;
        for (const r of records) {
            const val = r.Fields[fieldName];
            if (val == null) continue;
            const d = new Date(String(val));
            if (!isNaN(d.getTime()) && (!latest || d > latest)) {
                latest = d;
            }
        }
        return latest ? latest.toISOString() : undefined;
    }

    /**
     * Fetches association records with the HubSpot v4 batch/read endpoint, for up to 100 synced parent
     * (from-side) records per call. The cursor is the last parent id read.
     */
    private async FetchAssociationChanges(
        ctx: FetchContext,
        obj: MJIntegrationObjectEntity
    ): Promise<FetchBatchResult> {
        const parsed = this.ParseAssociationPath(obj.APIPath);
        if (!parsed) {
            console.warn(`[HubSpot] Cannot parse association path: ${obj.APIPath}`);
            return {
                Records: [], HasMore: false,
                Warnings: [{
                    Code: 'ASSOCIATION_PATH_UNPARSEABLE',
                    Message: `Association '${obj.Name}' has an unparseable APIPath '${obj.APIPath}' — cannot determine the from/to object types, so 0 associations were fetched (not a real "no data" result).`,
                    Data: { object: obj.Name, apiPath: obj.APIPath },
                }],
            };
        }
        const { fromType, toType } = parsed;

        const auth = await this.Authenticate(ctx.CompanyIntegration, ctx.ContextUser);

        // Derive PK field names from the API path object type names.
        // "companies" → "company_id", "emails" → "email_id", "contacts" → "contact_id"
        const singularize = (t: string) => t.endsWith('ies') ? t.slice(0, -3) + 'y' : t.endsWith('s') ? t.slice(0, -1) : t;
        const leftFieldName = `${singularize(fromType)}_id`;
        const rightFieldName = `${singularize(toType)}_id`;

        const isFirstBatch = !ctx.CurrentCursor;
        const parentIDs = await this.LoadAssociationParentIDs(fromType, ctx);

        // Zero parents on the FIRST page = the silent-empty case for a second-layer object: there is
        // no parent `fromType` data in MJ to read associations from (parent not synced/mapped, or its
        // entity-map disabled, or DAG ordered this before its parent). Surface it as a structured
        // FetchWarning so the engine records it in the run artifact (visible over GraphQL) instead
        // of a quiet zero-record "success". Subsequent pages legitimately exhaust to 0 — not flagged.
        if (isFirstBatch && parentIDs.length === 0) {
            console.warn(`[HubSpot] Association '${obj.Name}': 0 parent ${fromType} records in MJ — nothing to associate.`);
            return {
                Records: [],
                HasMore: false,
                Warnings: [{
                    Code: 'ZERO_PARENTS',
                    Message: `Association '${obj.Name}' has no parent ${fromType} records in MJ to read associations from — '${fromType}' was not synced/mapped this run (or its entity-map is disabled). 0 associations fetched.`,
                    Data: { object: obj.Name, parentType: fromType },
                }],
            };
        }

        if (parentIDs.length === 0) {
            return { Records: [], HasMore: false };
        }

        const records = await this.FetchAssociationBatch(
            auth, fromType, toType, parentIDs, leftFieldName, rightFieldName, ctx.ObjectName, isFirstBatch
        );
        console.log(`[HubSpot] ${obj.Name}: fetched ${records.length} association records for ${parentIDs.length} ${fromType}`);

        const hasMore = parentIDs.length === ASSOCIATION_PARENTS_PER_BATCH;
        return { Records: records, HasMore: hasMore, NextCursor: hasMore ? parentIDs[parentIDs.length - 1] : undefined };
    }

    /**
     * Calls POST /crm/v4/associations/{fromType}/{toType}/batch/read with up to 100 parent IDs.
     * Response format: { results: [{ from: { id }, to: [{ toObjectId, associationTypes }], paging? }] }
     * A parent with many associations has its own `paging`, so those parents are asked again for the rest.
     */
    private async FetchAssociationBatch(
        auth: RESTAuthContext,
        fromType: string,
        toType: string,
        parentIDs: string[],
        leftFieldName: string,
        rightFieldName: string,
        objectName: string,
        isFirstBatch: boolean
    ): Promise<ExternalRecord[]> {
        const headers = this.BuildHeaders(auth);
        const url = `${HUBSPOT_API_BASE}/crm/v4/associations/${fromType}/${toType}/batch/read`;
        const records: ExternalRecord[] = [];
        let inputs: Array<{ id: string; after?: string }> = parentIDs.map(id => ({ id }));
        let isFirstRequest = isFirstBatch;

        while (inputs.length > 0) {
            const response = await this.MakeHTTPRequest(auth, url, 'POST', headers, { inputs });
            this.AssertFetchSucceeded(response, objectName, isFirstRequest);
            isFirstRequest = false;

            const unfinished: typeof inputs = [];
            for (const item of this.RequireResults(response, objectName) as unknown as HubSpotAssociationResult[]) {
                const parentID = item.from.id;
                for (const assoc of item.to ?? []) {
                    const flat = this.FlattenAssociationRecord(
                        { toObjectId: assoc.toObjectId, associationTypes: assoc.associationTypes },
                        leftFieldName,
                        parentID,
                        rightFieldName
                    );
                    records.push({
                        ExternalID: `${flat[leftFieldName]}|${flat[rightFieldName]}`,
                        ObjectType: objectName,
                        Fields: flat,
                    });
                }
                const after = item.paging?.next?.after;
                if (after != null) unfinished.push({ id: parentID, after });
            }

            const stuck = unfinished.find(u => inputs.some(i => i.id === u.id && i.after === u.after));
            if (stuck) {
                throw new Error(`[HubSpot] ${objectName}: the associations of ${fromType} ${stuck.id} returned the same page token twice ('${stuck.after}'), so the scan cannot advance`);
            }
            inputs = unfinished;
        }
        return records;
    }

    /**
     * Converts a HubSpot v4 association result item into a flat record suitable for storage.
     * v4 format: { toObjectId: number, associationTypes: [{ label, typeId, category }] }
     */
    private FlattenAssociationRecord(
        record: Record<string, unknown>,
        leftFieldName: string,
        leftValue: string,
        rightFieldName: string
    ): Record<string, unknown> {
        const assocTypes = record['associationTypes'] as Array<{ label?: string }> | undefined;
        const rightValue = String(record['toObjectId']);
        return {
            [leftFieldName]: leftValue,
            [rightFieldName]: rightValue,
            association_type: assocTypes?.[0]?.label ?? null,
        };
    }

    /**
     * Parses a v4 associations APIPath to extract from/to object type names.
     * E.g., "/crm/v4/associations/contacts/companies" → { fromType: "contacts", toType: "companies" }
     */
    private ParseAssociationPath(apiPath: string): { fromType: string; toType: string } | null {
        const match = /\/crm\/v4\/associations\/([^/?]+)\/([^/?]+)/.exec(apiPath);
        if (!match) return null;
        return { fromType: match[1], toType: match[2] };
    }

    /**
     * Loads the next hs_object_id values, in id order, of the synced records of a HubSpot object type
     * by finding its entity map and querying the local MJ entity. The explicit MaxRows matters: without
     * one, RunView stops at the entity's UserViewMaxRows (1,000 by default) and says nothing about it.
     */
    private async LoadAssociationParentIDs(fromType: string, ctx: FetchContext): Promise<string[]> {
        const rv = new RunView();

        const entityMapResult = await rv.RunView<{ Entity: string }>({
            EntityName: 'MJ: Company Integration Entity Maps',
            ExtraFilter: `ExternalObjectName='${fromType}' AND SyncEnabled=1 AND Status='Active' AND CompanyIntegrationID='${ctx.CompanyIntegration.ID}'`,
            Fields: ['Entity'],
            MaxRows: 1,
            ResultType: 'simple',
            BypassCache: true,
        }, ctx.ContextUser);

        if (!entityMapResult.Success) {
            throw new Error(`[HubSpot] Could not read the entity map of ${fromType}: ${entityMapResult.ErrorMessage}`);
        }
        if (entityMapResult.Results.length === 0) {
            console.warn(`[HubSpot] No entity map found for ${fromType} — skipping association fetch`);
            return [];
        }

        const entityName = entityMapResult.Results[0].Entity;
        const idsResult = await rv.RunView<{ hs_object_id: string }>({
            EntityName: entityName,
            ExtraFilter: ctx.CurrentCursor ? `hs_object_id > '${ctx.CurrentCursor.replace(/'/g, "''")}'` : 'hs_object_id IS NOT NULL',
            OrderBy: 'hs_object_id',
            MaxRows: ASSOCIATION_PARENTS_PER_BATCH,
            Fields: ['hs_object_id'],
            ResultType: 'simple',
            BypassCache: true,
        }, ctx.ContextUser);

        if (!idsResult.Success) {
            throw new Error(`[HubSpot] Could not read the synced ${fromType} ids from '${entityName}': ${idsResult.ErrorMessage}`);
        }
        // Not filtered here: the caller reads a page shorter than MaxRows as the last one.
        return idsResult.Results.map(r => String(r.hs_object_id));
    }

    // ─── URL helpers ─────────────────────────────────────────────────

    /**
     * Extracts the HubSpot object name from an API path.
     * E.g., "/crm/v3/objects/contacts" -> "contacts"
     */
    private ExtractObjectNameFromPath(path: string): string {
        // Remove query string
        const pathOnly = path.split('?')[0];
        // Get the last path segment
        const segments = pathOnly.split('/').filter(s => s.length > 0);
        return segments[segments.length - 1] ?? '';
    }

    /**
     * Returns the known field names for a HubSpot object type, derived from
     * the HUBSPOT_OBJECTS metadata (single source of truth).
     */
    private GetObjectFieldNames(objectName: string): string[] {
        const obj = HUBSPOT_OBJECTS.find(o => o.Name === objectName);
        return obj ? obj.Fields.map(f => f.Name) : [];
    }

    /** The names of the active fields saved for an object, custom ones included. Empty when it is not in the engine cache. */
    private GetSavedFieldNames(integrationID: string, objectName: string): string[] {
        let objectID: string;
        try {
            objectID = this.GetCachedObject(integrationID, objectName).ID;
        } catch {
            return []; // GetCachedObject throws only when the object is not in the cache
        }
        return this.GetCachedFields(objectID).map(f => f.Name);
    }

    /**
     * Returns the configured upsert key (unique business property to match on) for an
     * object from HUBSPOT_OBJECTS metadata, or undefined if the object declares none.
     * Used by Upsert to default the idProperty when the caller doesn't override it.
     */
    private GetUpsertKey(objectName: string): string | undefined {
        return HUBSPOT_OBJECTS.find(o => o.Name === objectName)?.UpsertKey;
    }

    /**
     * Returns the effective property list for a HubSpot CRM request.
     *
     * Always starts from the static HUBSPOT_OBJECTS field list. When `requestedFields` (from
     * FetchContext.RequestedSourceFields) is provided it contains the source fields from active
     * field maps, including any custom properties; those are added on top, never in place of the
     * static list, so unmapped default properties keep arriving (and keep flowing into
     * CustomOverflow) once the engine starts sending mapped fields (Integrations #425).
     *
     * A mapped envelope field (hs_object_id, createdAt, updatedAt, archived) is not added: every HubSpot
     * response carries those at its top level, and FlattenHubSpotRecord injects them regardless of
     * `?properties=`.
     *
     * Names are trimmed, blanks dropped and duplicates removed ignoring case. HubSpot property names are
     * always lower case, so a mapped name is sent that way; a static name keeps its spelling. The record
     * still gets the value under the mapping's spelling, see {@link AliasRequestedFields}.
     */
    private BuildEffectiveProperties(objectName: string, requestedFields?: string[]): string[] {
        const staticFields = this.GetObjectFieldNames(objectName);
        const mapped = (requestedFields ?? [])
            .map(name => name.trim().toLowerCase())
            .filter(name => name.length > 0 && !ENVELOPE_FIELDS.has(name));
        if (mapped.length === 0) return staticFields;

        const merged = new Map<string, string>();
        for (const name of [...staticFields, ...mapped, ...this.EssentialProperties(objectName)]) {
            if (!merged.has(name.toLowerCase())) merged.set(name.toLowerCase(), name);
        }
        return [...merged.values()];
    }

    /**
     * The properties every record page carries, however wide the mapping: the object's modified date
     * ('lastmodifieddate' on contacts, 'hs_lastmodifieddate' elsewhere) and its creation date.
     */
    private EssentialProperties(objectName: string): string[] {
        return [this.GetWatermarkField(objectName), 'createdate'];
    }

    /** The `properties` query parameter for an object's default property list. */
    private BuildPropertiesParam(objectName: string): string {
        return this.PropertiesParam(this.BuildEffectiveProperties(objectName));
    }

    /** The `properties` query parameter for these names, or an empty string when there are none. */
    private PropertiesParam(properties: string[]): string {
        return properties.length > 0 ? `&properties=${properties.map(p => encodeURIComponent(p)).join(',')}` : '';
    }

    // ─── HTTP helpers ────────────────────────────────────────────────

    /** Executes an HTTP request with a timeout and optional JSON body. */
    private async FetchWithTimeout(
        url: string,
        method: string,
        headers: Record<string, string>,
        body?: unknown
    ): Promise<Response> {
        const controller = new AbortController();
        const timeoutMs = this.effectiveRequestTimeoutMs;
        const timeoutId = setTimeout(() => controller.abort(), timeoutMs);
        try {
            const requestInit: RequestInit = { method, headers, signal: controller.signal };
            if (body !== undefined) {
                requestInit.body = JSON.stringify(body);
                (requestInit.headers as Record<string, string>)['Content-Type'] = 'application/json';
            }
            return await fetch(url, requestInit);
        } catch (err) {
            if (err instanceof Error && err.name === 'AbortError') {
                throw new Error(`HubSpot API request timed out after ${timeoutMs / 1000}s: ${url}`);
            }
            throw err;
        } finally {
            clearTimeout(timeoutId);
        }
    }

    /** Calculates retry delay from Retry-After header or exponential backoff. */
    private CalculateRetryDelay(response: Response, attempt: number): number {
        const retryAfter = parseInt(response.headers.get('Retry-After') ?? '0', 10);
        return retryAfter > 0 ? retryAfter * 1000 : Math.min(1000 * Math.pow(2, attempt), 30000);
    }

    /** Converts a fetch Response + parsed body into a RESTResponse. */
    private BuildRESTResponse(response: Response, body: unknown): RESTResponse {
        const headers: Record<string, string> = {};
        response.headers.forEach((v, k) => { headers[k.toLowerCase()] = v; });
        return { Status: response.status, Body: body, Headers: headers };
    }

    /** Returns a promise that resolves after the specified number of milliseconds. */
    private Sleep(ms: number): Promise<void> {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
}

/**
 * Minimal bounded promise-pool: runs `worker` over `items` with at most `limit` in flight.
 * (The sample-union augmentation brings its own tiny pool — local plumbing, NOT a shared framework artifact.)
 */
async function runBounded<T>(items: T[], limit: number, worker: (item: T) => Promise<void>): Promise<void> {
    const queue = [...items];
    const size = Math.max(1, Math.min(limit, queue.length));
    const runners = Array.from({ length: size }, async () => {
        for (let next = queue.shift(); next !== undefined; next = queue.shift()) {
            await worker(next);
        }
    });
    await Promise.all(runners);
}
