---
"@memberjunction/connector-rasa-io": patch
---

rasa.io: Newsletter Contact Topic and Newsletter Contact Category came back empty.

- rasa.io now names the topic cloud's contact key `contact_id` instead of `person_id`. The catalog now reads `contact_id`, and a nested collection whose parent lacks the declared key falls back to a parent field named like the child's key column (and to `person_id`, its former name), so an install on either catalog gets its rows. When no parent on a page has the key, the sync raises `NESTED_PARENT_KEY_MISSING` (once per object and sync) instead of returning nothing silently.
- A paginated nested collection (topics, categories, contact identifiers) is now paged by its parents, one page per call; a nested object without pagination is still read once. The base ended the feed at the first page of parents that held no children, and gathering a batch of sparse children (categories) ran past the engine's fetch timeout.
