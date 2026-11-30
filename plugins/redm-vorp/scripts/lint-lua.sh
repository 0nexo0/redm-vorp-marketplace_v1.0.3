#!/usr/bin/env bash
# Syntax/lint check for Lua files. Usage: lint-lua.sh <file|dir> [...]
set -uo pipefail
[ $# -eq 0 ] && set -- .
mapfile -t FILES < <(for p in "$@"; do if [ -d "$p" ]; then find "$p" -name '*.lua' -not -path '*/node_modules/*'; else echo "$p"; fi; done)
[ ${#FILES[@]} -eq 0 ] && { echo "No .lua files."; exit 0; }

if command -v luacheck >/dev/null; then
  # RedM globals are not known to luacheck; ignore undefined-global warnings (113) but keep syntax/unused checks.
  luacheck --no-color --std lua54 --ignore 113 111 112 -- "${FILES[@]}"; exit $?
fi
LUAC="$(command -v luac5.4 || command -v luac || true)"
if [ -n "$LUAC" ]; then
  rc=0
  for f in "${FILES[@]}"; do
    # CfX Lua allows backtick hashes (`model`), which stock luac rejects — replace them before checking.
    tmp="$(mktemp --suffix=.lua)"; sed -E 's/`[^`]*`/0/g' "$f" > "$tmp"
    if ! out=$("$LUAC" -p "$tmp" 2>&1); then echo "FAIL $f: ${out//$tmp/$f}"; rc=1; else echo "ok   $f"; fi
    rm -f "$tmp"
  done
  exit $rc
fi
echo "WARNING: neither luacheck nor luac installed — could NOT verify syntax. Install: apt install lua5.4 (or luarocks install luacheck)." >&2
exit 0
