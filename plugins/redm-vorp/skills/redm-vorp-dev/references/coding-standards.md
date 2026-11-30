# Coding standards

## Resource layout
```
resource_name/
├── fxmanifest.lua      -- fx_version 'cerulean', game 'rdr3', rdr3_warning line, lua54 'yes'
├── config.lua          -- all tunables; no magic numbers in logic
├── shared/             -- optional, loaded both sides
├── client/main.lua
├── server/main.lua
└── locale/en.lua       -- if the project uses locales
```
Mirror the manifest of an existing resource in the repo (same rdr3_warning line, same deps style).
- `[cfx-docs]` says `lua54` is deprecated (all Lua runs 5.4 since June 2025) — keeping `lua54 'yes'` is harmless; follow the repo.
- `rdr3_warning`: copy the exact line from an existing working resource; if the server prints the "pre-release warning" message for a resource, that resource is missing it.
- DB resources: `server_script '@oxmysql/lib/MySQL.lua'` before your server files + `dependency 'oxmysql'` `[oxmysql]`.

## Lua
- `local` everything. No globals except `Config` (and whatever the repo already uses).
- Names: `camelCase` locals/functions, `PascalCase` for tables/modules, `UPPER_SNAKE` for constants.
- Event names: `resourceName:server:action` / `resourceName:client:action`.
- No `while true do Wait(0)` without a sleep strategy — use distance-based dynamic waits.
- Clean up on `onResourceStop` (delete spawned entities, blips, prompts).
- DB: use the same library the repo uses (usually `oxmysql` via `MySQL.query`/`exports.oxmysql`). Parameterised queries only (`?` placeholders — https://coxdocs.dev/oxmysql/placeholders).
- Sync per-entity/per-player data with state bags rather than spamming events where the repo already does so `[cfx-docs: state-bags]`.

## Paid / Tebex resources
- Escrow: keep `config.lua` + locales in `escrow_ignore`; no NUI in escrowed files (unsupported) `[cfx-escrow]`.
- Tebex delivery commands: console-only (`source == 0`), idempotent on `{transaction}`, amounts from Config — see `references/tebex.md`.

## Security
- Server validates everything (see vorp-patterns checklist).
- Never `TriggerClientEvent(-1, ...)` with private data.
- Log economic actions (money/items) with identifier + charid (+ Tebex transaction id when applicable).
- Secrets (`sv_tebexSecret`, DB strings, webhook secrets) live in a git-ignored cfg, never in the repo.
