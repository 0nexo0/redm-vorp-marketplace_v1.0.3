#!/usr/bin/env bash
# Generates CODEBASE_MAP.md: every resource, its manifest, scripts, events, exports, commands, DB tables.
# Usage: map-codebase.sh [resources_dir] [output_file]
set -uo pipefail

ROOT="${1:-.}"
OUT="${2:-CODEBASE_MAP.md}"

if [ ! -d "$ROOT" ]; then echo "Directory not found: $ROOT" >&2; exit 1; fi

uniq_grep() { # pattern, dir -> unique captured names
  grep -rhoE "$1" --include='*.lua' "$2" 2>/dev/null | sed -E "$3" | sort -u | tr '\n' ' '
}

{
  echo "# CODEBASE MAP"
  echo
  echo "_Generated $(date -u +'%Y-%m-%d %H:%M UTC') by map-codebase.sh — do not edit by hand; re-run after structural changes._"
  echo
  echo "Root: \`$ROOT\`"
  echo
  fw=""
  [ -n "$(find "$ROOT" -type d -name vorp_core -not -path '*/node_modules/*' 2>/dev/null | head -1)" ] && fw="VORP"
  [ -n "$(find "$ROOT" -type d -name rsg-core -not -path '*/node_modules/*' 2>/dev/null | head -1)" ] && fw="${fw:+$fw + }RSG Core"
  echo "**Framework detected:** ${fw:-none (no vorp_core / rsg-core folder found)}"
  echo

  mapfile -t MANIFESTS < <(find "$ROOT" -name fxmanifest.lua -not -path '*/node_modules/*' -not -path '*/.git/*' | sort)
  echo "**Resources found: ${#MANIFESTS[@]}**"
  echo
  echo "| Resource | Path | Depends on | Lua files |"
  echo "|---|---|---|---|"
  for m in "${MANIFESTS[@]}"; do
    d="$(dirname "$m")"; name="$(basename "$d")"
    deps="$(grep -oE "dependenc(y|ies)[^}]*" "$m" 2>/dev/null | grep -oE "'[^']+'|\"[^\"]+\"" | tr -d "'\"" | tr '\n' ' ')"
    n="$(find "$d" -name '*.lua' | wc -l | tr -d ' ')"
    echo "| \`$name\` | \`${d#$ROOT/}\` | ${deps:-—} | $n |"
  done
  echo

  for m in "${MANIFESTS[@]}"; do
    d="$(dirname "$m")"; name="$(basename "$d")"
    echo "## \`$name\`"
    echo
    ver="$(grep -E "^\s*version" "$m" | head -1 | grep -oE "'[^']+'|\"[^\"]+\"" | tr -d "'\"")"
    [ -n "$ver" ] && echo "- **Version:** $ver"
    echo "- **Files:**"
    (cd "$d" && find . -type f \( -name '*.lua' -o -name '*.js' -o -name '*.html' -o -name '*.sql' -o -name '*.json' \) -not -path './node_modules/*' | sort | sed 's|^\./|  - `|; s|$|`|')

    ev_reg="$(uniq_grep "Register(Net|Server)?Event\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    ev_add="$(uniq_grep "AddEventHandler\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    ev_trig_s="$(uniq_grep "TriggerServerEvent\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    ev_trig_c="$(uniq_grep "TriggerClientEvent\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    exp_def="$(uniq_grep "exports\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    exp_use="$(uniq_grep "exports\.[A-Za-z0-9_]+[:.][A-Za-z0-9_]+" "$d" "s/exports\.//")"
    cmds="$(uniq_grep "RegisterCommand\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    cbs="$(uniq_grep "Callback\.Register\(\s*['\"][^'\"]+['\"]" "$d" "s/.*\(\s*['\"]([^'\"]+)['\"].*/\1/")"
    tables="$(grep -rhoiE "(FROM|INTO|UPDATE|JOIN|TABLE( IF NOT EXISTS)?)\s+\`?[a-z_][a-z0-9_]*\`?" --include='*.lua' --include='*.sql' "$d" 2>/dev/null | awk '{print $NF}' | tr -d '`' | grep -viE '^(set|select|where|exists|not|if)$' | sort -u | tr '\n' ' ')"
    natives="$(grep -rhoE "InvokeNative\(\s*0x[0-9A-Fa-f]+" --include='*.lua' "$d" 2>/dev/null | grep -oE "0x[0-9A-Fa-f]+" | sort | uniq -c | sort -rn | head -10 | awk '{print $2"("$1")"}' | tr '\n' ' ')"
    has_cfg=$([ -f "$d/config.lua" ] && echo yes || echo no)

    echo "- **Config file:** $has_cfg"
    [ -n "$ev_reg$ev_add" ] && echo "- **Events handled:** ${ev_reg}${ev_add}"
    [ -n "$ev_trig_s" ] && echo "- **Server events triggered:** $ev_trig_s"
    [ -n "$ev_trig_c" ] && echo "- **Client events triggered:** $ev_trig_c"
    [ -n "$exp_def" ] && echo "- **Exports defined:** $exp_def"
    [ -n "$exp_use" ] && echo "- **Exports used:** $exp_use"
    [ -n "$cbs" ] && echo "- **Callbacks registered:** $cbs"
    [ -n "$cmds" ] && echo "- **Commands:** $cmds"
    [ -n "$tables" ] && echo "- **DB tables referenced:** $tables"
    [ -n "$natives" ] && echo "- **Top raw native hashes (count):** $natives"
    echo
  done
} > "$OUT"

echo "Wrote $OUT (${#MANIFESTS[@]} resources)"
