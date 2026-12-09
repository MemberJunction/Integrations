---
"@memberjunction/connector-wordpress": minor
---

WordPress: ActivityLogEvent gets an `nfid` field, promoted from `meta.nfid`. A site can log logged-out visitors who arrive through a link carrying an `nfid` URL parameter (a member ID that an email newsletter adds to its links); the ID is in `meta.nfid`, separate from `meta.ams_id`, which stays the logged-in member's ID. The field is declared in metadata (`promoteFrom`), so no connector code changes; the migration adds one field row and touches nothing else.
