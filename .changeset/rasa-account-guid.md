---
"@memberjunction/connector-rasa-io": minor
---

rasa.io: a connection can name the rasa.io account it reads (`accountGuid` in the connection's Configuration), so connections for several accounts can share one client ID that covers them all. The connector sends it as `account_guid` when it mints the token and keeps a separate token per account.
