#!/bin/bash

# Claude Code global setup: run after ./scripts/zsh/install-dev-tools.sh
# (which installs Claude Code and jq).
#
#   1. links claude/CLAUDE.md to ~/.claude/CLAUDE.md: instructions for every session
#   2. links the stale-branch check hook into ~/.claude/hooks/ and registers it
#      in ~/.claude/settings.json, so Claude reviews stale branches before
#      creating a new one
#   3. installs Claude Code plugins: impeccable (frontend design) from the
#      pbakaus/impeccable marketplace
#
# Safe to run again: links are refreshed and the hook is registered once.
# An existing ~/.claude/CLAUDE.md that isn't this link is kept as CLAUDE.md.bak.

set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"
HOOK="$CLAUDE_DIR/hooks/stale-branch-check.sh"

command -v jq >/dev/null || { echo "✗ jq isn't installed: run ./scripts/zsh/install-dev-tools.sh first"; exit 1; }
mkdir -p "$CLAUDE_DIR/hooks"

echo "[1/3] global CLAUDE.md..."
if [ -e "$CLAUDE_DIR/CLAUDE.md" ] && [ ! -L "$CLAUDE_DIR/CLAUDE.md" ]; then
    mv "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak"
    echo "  ! kept the old one as $CLAUDE_DIR/CLAUDE.md.bak"
fi
ln -sfn "$HERE/claude/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
echo "  ✓ $CLAUDE_DIR/CLAUDE.md → $HERE/claude/CLAUDE.md"

echo "[2/3] stale-branch check hook..."
ln -sfn "$HERE/claude/hooks/stale-branch-check.sh" "$HOOK"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
tmp=$(mktemp)
jq --arg cmd "$HOOK" '
  if any(.hooks.PreToolUse[]?.hooks[]?; .command == $cmd) then .
  else .hooks.PreToolUse = ((.hooks.PreToolUse // []) + [{matcher: "Bash", hooks: [{type: "command", command: $cmd, timeout: 30}]}])
  end' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  ✓ registered in $SETTINGS"

echo "[3/3] plugins..."
# marketplace name|GitHub repo|plugin
PLUGINS=(
    "impeccable|pbakaus/impeccable|impeccable"
)
for entry in "${PLUGINS[@]}"; do
    IFS='|' read -r market repo plugin <<< "$entry"
    claude plugin marketplace list 2>/dev/null | grep -q "$market" \
        || claude plugin marketplace add "$repo" >/dev/null
    claude plugin install "$plugin@$market" >/dev/null
    echo "  ✓ $plugin@$market"
done

echo ""
echo "Claude Code is set up: restart open sessions (or open /hooks) to load the hook and plugins."
