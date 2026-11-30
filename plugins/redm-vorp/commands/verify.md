---
description: Audit Lua files for unverified APIs, natives, hashes, anims, scenarios and security holes
argument-hint: <file or resource dir>
---
Delegate to the `vorp-verifier` agent for: $ARGUMENTS
Return a table: identifier | file:line | status (verified/unverified/wrong) | source | fix.
Then a security list (client-trusted money/items/coords, missing permission checks, SQL injection).
Do not edit files unless the user asks.
