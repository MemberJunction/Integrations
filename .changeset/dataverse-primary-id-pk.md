---
"@memberjunction/connector-microsoft-dynamics-365-dataverse": patch
---

Cache `PrimaryIdAttribute` from Dataverse `EntityDefinitions` and stamp it as the authoritative primary key on `DiscoverFieldsViaFetch` results (demoting any other sampled column), preventing sampled tables from receiving arbitrary unique columns as their primary key.
