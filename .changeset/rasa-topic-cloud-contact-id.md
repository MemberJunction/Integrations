---
"@memberjunction/connector-rasa-io": patch
---

rasa.io: Newsletter Contact Topic and Newsletter Contact Category came back empty.

- rasa.io now names the topic cloud's contact key `contact_id` instead of `person_id`. The catalog now reads `contact_id`, and a nested collection whose parent lacks the declared key falls back to a parent field named like the child's key column, so an install still on the older catalog gets its rows too. When no parent on a page has the key, the fetch raises `NESTED_PARENT_KEY_MISSING` instead of returning nothing silently.
- A nested collection (topics, categories, contact identifiers) is now paged by its parents, one page per call. The base ended the feed at the first page of parents that held no children, and gathering a batch of sparse children (categories) ran past the engine's fetch timeout.
