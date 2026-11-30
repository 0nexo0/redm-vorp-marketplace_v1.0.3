---
description: Scaffold a new VORP or RSG Core resource using only verified APIs and existing repo patterns
argument-hint: <resource_name> <what it should do>
---
Use the `redm-vorp-dev` skill. Task: $ARGUMENTS

1. Read CODEBASE_MAP.md; pick the 1–2 most similar existing resources and read their fxmanifest + main files. Mirror their style.
2. Write a short spec (client/server split, events, config keys, DB, items) and list every external API/native/prop/anim/scenario you plan to use with its source tag. Anything without a source → stop and ask, or mark TODO(verify).
3. Look each one up (Context7 / approved sources). Use the `vorp-verifier` agent if more than ~5 lookups.
4. Scaffold: fxmanifest.lua, config.lua (with Config.Debug), client/main.lua, server/main.lua, locale if used.
5. Lint, give the in-game test plan, update CHANGELOG.md, re-run the map.
