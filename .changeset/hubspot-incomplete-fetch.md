---
"@memberjunction/connector-hubspot": patch
---

A HubSpot read that did not get everything no longer looks complete (#543).

**HTTP errors.** Full loads, marketing/CMS objects and parent-child objects answered any HTTP error, and any response they did not recognize, with an empty result and "no more pages". The engine then moved the watermark past the missing records, and on a full sync it archived or deleted every record after the failed page (`SoftDelete` is the default). Every read now goes through one status check that throws. A 403 or 404 on the first request is reported as "this account does not have this object" (`OBJECT_UNAVAILABLE`): one warning, no retry, watermark untouched. Objects that need a Developer App id are reported the same way instead of as empty.

**Deletes.** Incremental syncs looked for deleted records with the search API, and HubSpot never returns archived records from search. They now read the archived listing (`GET /crm/v3/objects/{type}?archived=true`) and keep the records archived since the watermark. **Maps with `SoftDelete` or `HardDelete` will start applying HubSpot deletes on incremental syncs.** That listing has no date filter, so each incremental sync reads every archived record HubSpot still holds for the object. Maps set to `DoNothing` skip it. If it fails, the watermark stays where it was.

**Associations** (the `assoc_*` objects). They were read for the first 1,000 synced parent records only, because MJ's `RunView` stops at an entity's `UserViewMaxRows` (1,000 by default), and for the first page of each parent. The rest were missing, with no error. A failed batch was also skipped without an entry in the run's error log. All parents and all their pages are now read, so **the first sync after this update can add many association rows**.

**More than 10,000 changes.** An incremental sync with more than 10,000 changes failed on every run until someone ran a full sync. Search now pages by record id instead of by offset, which has no such limit and cannot skip a record that is edited during the scan. The id order is checked on every page, and the sync stops with an error if HubSpot does not honour it.

**Watermark.** A finished incremental sync now moves the watermark to five minutes before it started. It used to stop at the latest change it saw, so the same rows were read again on every run until something newer changed.

**Large deletes.** Deleted records are read a page at a time. Before, they were collected into one array and spread into `push()`, which overflows the stack past roughly 100,000 records.
