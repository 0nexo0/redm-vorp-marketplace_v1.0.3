---
description: Regenerate CODEBASE_MAP.md (resources, events, exports, callbacks, commands, DB tables, natives)
argument-hint: [resources_dir]
---
Run `bash ${CLAUDE_PLUGIN_ROOT}/scripts/map-codebase.sh ${ARGUMENTS:-./resources} CODEBASE_MAP.md`.
Then summarise: resource count, new/removed vs previous map (use `git diff --stat CODEBASE_MAP.md`), and cross-resource issues you can see from the map only:
- events triggered but never handled anywhere
- exports used but not defined in any resource in the repo (could be external — say so, don't assume broken)
Do not modify code.
