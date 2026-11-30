#!/usr/bin/env bash
# Shallow-clone / update the approved GitHub reference sources into a local cache so Claude can grep exact values.
# Usage: sync-refs.sh [--with-decomp]
#   REDM_REFS_DIR  cache dir (default: ~/.cache/redm-vorp-refs)
# --with-decomp also pulls decompiled game scripts (large: several hundred MB).
set -uo pipefail

DIR="${REDM_REFS_DIR:-$HOME/.cache/redm-vorp-refs}"
mkdir -p "$DIR"
command -v git >/dev/null || { echo "git is required" >&2; exit 1; }

REPOS=(
  # name                         url
  "RDR3natives                   https://github.com/VORPCORE/RDR3natives"
  "rdr3-nativedb-data            https://github.com/alloc8or/rdr3-nativedb-data"
  "rdr3_discoveries              https://github.com/femga/rdr3_discoveries"
  "RDR3-Native-Flags-And-Enums   https://github.com/Halen84/RDR3-Native-Flags-And-Enums"
  "vorp_core                     https://github.com/VORPCORE/vorp_core"
  "vorp_inventory                https://github.com/VORPCORE/vorp_inventory-v2"
  "vorp_character                https://github.com/VORPCORE/vorp_character"
  "vorp_menu                     https://github.com/VORPCORE/vorp_menu"
  "vorp_lib                      https://github.com/VORPCORE/vorp_lib"
  "rsg-core                      https://github.com/Rexshack-RedM/rsg-core"
  "rsg-inventory                 https://github.com/Rexshack-RedM/rsg-inventory"
)
if [ "${1:-}" = "--with-decomp" ]; then
  REPOS+=("rdr2-scripts-decompiled       https://github.com/outsider31000/rdr2-scripts-decompiled")
  REPOS+=("RDR3-Decompiled-Scripts       https://github.com/Halen84/RDR3-Decompiled-Scripts")
fi

ok=0; fail=0
for line in "${REPOS[@]}"; do
  read -r name url <<<"$line"
  dest="$DIR/$name"
  if [ -d "$dest/.git" ]; then
    if git -C "$dest" fetch --depth 1 -q origin && git -C "$dest" reset --hard -q FETCH_HEAD; then
      echo "updated  $name ($(git -C "$dest" log -1 --format=%cs))"; ok=$((ok+1))
    else echo "FAILED   $name (update)" >&2; fail=$((fail+1)); fi
  else
    if git clone --depth 1 -q "$url" "$dest"; then
      echo "cloned   $name ($(git -C "$dest" log -1 --format=%cs))"; ok=$((ok+1))
    else echo "FAILED   $name ($url)" >&2; fail=$((fail+1)); fi
  fi
done

{
  echo "# redm-vorp reference cache"
  echo "synced: $(date -u +'%Y-%m-%d %H:%M UTC')"
  for d in "$DIR"/*/; do
    [ -d "$d/.git" ] && echo "- $(basename "$d"): $(git -C "$d" log -1 --format='%h %cs') $(git -C "$d" remote get-url origin)"
  done
} > "$DIR/SYNCED.md"

echo
echo "Cache: $DIR  ($ok ok, $fail failed) — details in $DIR/SYNCED.md"
echo "Note: the VORP/RSG repos here are the LATEST release. The versions installed on your server (resources/) still win."
[ $fail -eq 0 ]
