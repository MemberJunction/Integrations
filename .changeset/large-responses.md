---
"@memberjunction/connector-elevate": patch
"@memberjunction/connector-totara": patch
"@memberjunction/connector-adaptive": patch
---

A single response with more than roughly 100,000 rows no longer fails with `Maximum call stack size exceeded` (#543). The rows were spread into `push()`, which passes each one as a function argument. These three connectors read answers that the vendor does not split into pages.
