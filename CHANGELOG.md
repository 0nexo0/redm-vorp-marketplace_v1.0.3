# Changelog — redm-vorp plugin

## [1.3.0] - 2026-11-26
### Added
- RSG Core support: `references/rsg-patterns.md` (core object, player, money types, rsg-inventory exports, callbacks, notify, events — verified against rsgcore.com docs).
- `[rsg-docs]`, `[rsg-src]`, `[repo-rsg]` sources; `rsg-core` + `rsg-inventory` (with `DOCS.md`) in `sync-refs.sh`.
- Framework detection line in CODEBASE_MAP.md; skill picks VORP or RSG patterns from it.
- RSG version of the Tebex delivery pattern.
### Changed
- Verifier flags VORP calls on RSG servers (and vice-versa) as `wrong`. Templates ask for the framework instead of assuming VORP.

## [1.2.1] - 2026-11-26
### Added
- `/redm-vorp:tebex` command with modes `package`, `audit`, `webhook`, `escrow`.

## [1.2.0] - 2026-11-26
### Added
- `references/tebex.md`: Tebex creator + developer doc pages, verified facts (`sv_tebexSecret`, command variables, Game Server API auth,
  webhook signature/IPs/validation/types), Cfx Asset Escrow limits, and a console-only, idempotent VORP delivery pattern.
- `[tebex]` and `[cfx-escrow]` sources; Tebex docs MCP servers in `.mcp.json`.
- Verifier checks for player-callable delivery commands, missing idempotency, committed secrets, unsigned webhooks.

## [1.1.0] - 2026-11-26
### Added
- Tiered source list (repo → installed VORP source → official docs → native DBs → discoveries) with conflict rule.
- New sources: VORP `llms.txt` + per-page `.md` docs, VORPCORE GitHub source, VORPCORE/RDR3natives JSON, alloc8or RDR3 NativeDB,
  CFX docs (manifest, events, state bags, Lua runtime, debugging, NUI), oxmysql (coxdocs), Lua 5.4 manual, decompiled game scripts.
- `scripts/sync-refs.sh` + `/redm-vorp:sync-refs`: local shallow clones of reference repos for exact offline grep.
- `scripts/lookup-native.sh`: native lookup by name or hash across both native DBs (exit 3 = not found).
- Verifier statuses `version-mismatch` and `conflict`.
### Changed
- Citations must include a path / anchor / hash.
- `vorp-patterns.md`: signatures annotated with doc anchors; inventory example now `exports.vorp_inventory:addItem(source, item, amount, metadata, callback, event)`.
- `coding-standards.md`: `lua54` deprecation note, `rdr3_warning` guidance, oxmysql manifest line.
