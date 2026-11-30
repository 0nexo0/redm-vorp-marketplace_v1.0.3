#!/usr/bin/env bash
# Stop hook: if .lua/.sql/fxmanifest files changed in the git working tree but CHANGELOG.md did not,
# block Claude from finishing and tell it to update the changelog.
input="$(cat)"
# Avoid infinite loops: if we already blocked once this turn, let it stop.
echo "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

changed="$(git status --porcelain 2>/dev/null | awk '{print $NF}')"
code_changed="$(echo "$changed" | grep -E '\.(lua|sql|js|html)$|fxmanifest\.lua$' | head -20)"
[ -z "$code_changed" ] && exit 0

if ! echo "$changed" | grep -qE '(^|/)CHANGELOG\.md$'; then
  {
    echo "CHANGELOG guard: code changed but CHANGELOG.md was not updated."
    echo "Changed files:"; echo "$code_changed" | sed 's/^/  - /'
    echo "Add entries under '## [Unreleased]' (Added/Changed/Fixed/Removed/Security/Database), prefixed with the resource name, then finish."
  } >&2
  exit 2
fi
exit 0
