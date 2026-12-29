---
"@memberjunction/connector-hubspot": patch
---

Route non-CRM HubSpot objects (including `owners` at `/crm/v3/owners`) through their declared `apiPath` in `ListRecords`, `GetRecord`, and `SearchRecords` instead of `/crm/v3/objects/{objectName}`, preserve top-level non-CRM fields in returned records, throw loudly on all non-2xx responses (such as HTTP 403 when `crm.objects.owners.read` is missing), and stop appending the unsupported `updatedAfter` query parameter on incremental `owners` syncs (#524).
