# redm-vorp — Claude Code plugin

Scoped, no-hallucination RedM development kit for **VORP** and **RSG Core** (framework is auto-detected from your `resources/`).

## What's inside
```
plugins/redm-vorp/
├── .claude-plugin/plugin.json      plugin manifest
├── .mcp.json                       Context7 MCP + Tebex docs MCP (creators & developers)
├── skills/redm-vorp-dev/SKILL.md   the brain: workflow + verification rules
│   └── references/                 tiered sources (repo → VORP src → docs → native DBs → discoveries), VORP patterns, natives lookup, standards, debug/test, changelog,
│                                   tebex.md (store, delivery commands, webhooks, asset escrow),
│                                   rsg-patterns.md (RSG Core / rsg-inventory API)
├── commands/                       /redm-vorp:init, map-codebase, sync-refs, new-resource, debug, verify, tebex
├── agents/vorp-verifier.md         read-only subagent that checks every identifier against the sources
├── hooks/hooks.json                Stop: blocks finishing if Lua changed but CHANGELOG didn't
│                                   PostToolUse: lints every .lua Claude writes
├── scripts/                        map-codebase.sh, lint-lua.sh, changelog-guard.sh,
│                                   sync-refs.sh (local reference cache), lookup-native.sh (exact native/hash lookup)
└── templates/                      CLAUDE.md, AGENTS.md, CHANGELOG.md for your repo root
```

## Install (Claude Code CLI)
```bash
# 1. put this folder somewhere permanent, e.g. ~/claude-plugins/redm-vorp-marketplace
# 2. inside Claude Code:
/plugin marketplace add ~/claude-plugins/redm-vorp-marketplace
/plugin install redm-vorp@redm-vorp-marketplace
# 3. restart Claude Code, then in your server repo:
/redm-vorp:init ./resources
/redm-vorp:sync-refs          # once, then weekly — offline copies of native DBs, femga, enums, VORP source
```
Share with your team: push this folder to a GitHub repo and use `/plugin marketplace add <owner>/<repo>`.

Requirements: `git`, `bash`, `python3` (native lookup), `node`/`npx` (for Context7). Optional: `lua5.4` or `luacheck` for real syntax checks.
Cache location: `~/.cache/redm-vorp-refs` (override with `REDM_REFS_DIR`). `sync-refs --with-decomp` also pulls decompiled game scripts (large).

## Day-to-day
- "make a fishing sell point at Saint Denis" → skill triggers automatically
- `/redm-vorp:tebex package VIP 30 days: 50 gold` · `/redm-vorp:tebex audit` · `/redm-vorp:tebex webhook payment.completed` · `/redm-vorp:tebex escrow my_script`
- `/redm-vorp:new-resource vorp_fishing_sell sell fish to NPC buyer`
- `/redm-vorp:debug "SCRIPT ERROR: @vorp_stables/client/main.lua:88 attempt to index nil"`
- `/redm-vorp:verify resources/[custom]/my_script`
- `bash <plugin>/scripts/lookup-native.sh PROMPT_SET` → exact hash + params from both native DBs

## Customise
- Add a source → `skills/redm-vorp-dev/references/sources.md` (pick a tier) + `agents/vorp-verifier.md`; if it's a GitHub repo, add it to `scripts/sync-refs.sh`
- Change rules → `SKILL.md` (all projects) or your repo's `CLAUDE.md` (one project)
- Disable changelog enforcement → remove the `Stop` block in `hooks/hooks.json`
