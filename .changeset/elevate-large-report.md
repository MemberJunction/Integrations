---
"@memberjunction/connector-elevate": patch
---

A report query that returns more than roughly 100,000 rows no longer fails with `Maximum call stack size exceeded` (#543). The rows were spread into `push()`, which passes each one as a function argument.
