#!/bin/bash

# Claude Code global setup: run after ./scripts/zsh/install-dev-tools.sh
# (which installs Claude Code and jq).
#
#   1. links claude/CLAUDE.md to ~/.claude/CLAUDE.md: instructions for every session
#   2. links the stale-branch check hook into ~/.claude/hooks/ and registers it
#      in ~/.claude/settings.json, so Claude reviews stale branches before
#      creating a new one
#   3. links each skill in claude/skills/ into ~/.claude/skills/: grilling (and
#      /grill-me) and diagnosing-bugs, copied from mattpocock/skills, and
#      verification-before-completion, copied from obra/superpowers
#   4. installs Claude Code plugins: impeccable (frontend design) from the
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

echo "[1/4] global CLAUDE.md..."
if [ -e "$CLAUDE_DIR/CLAUDE.md" ] && [ ! -L "$CLAUDE_DIR/CLAUDE.md" ]; then
    mv "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak"
    echo "  ! kept the old one as $CLAUDE_DIR/CLAUDE.md.bak"
fi
ln -sfn "$HERE/claude/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
echo "  ✓ $CLAUDE_DIR/CLAUDE.md → $HERE/claude/CLAUDE.md"

echo "[2/4] stale-branch check hook..."
ln -sfn "$HERE/claude/hooks/stale-branch-check.sh" "$HOOK"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
tmp=$(mktemp)
jq --arg cmd "$HOOK" '
  if any(.hooks.PreToolUse[]?.hooks[]?; .command == $cmd) then .
  else .hooks.PreToolUse = ((.hooks.PreToolUse // []) + [{matcher: "Bash", hooks: [{type: "command", command: $cmd, timeout: 30}]}])
  end' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "  ✓ registered in $SETTINGS"

echo "[3/4] skills..."
mkdir -p "$CLAUDE_DIR/skills"
for dir in "$HERE"/claude/skills/*/; do
    name=$(basename "$dir")
    ln -sfn "${dir%/}" "$CLAUDE_DIR/skills/$name"
    echo "  ✓ $CLAUDE_DIR/skills/$name"
done

echo "[4/4] plugins..."
# Both commands are no-ops when the marketplace or plugin is already there.
claude plugin marketplace add pbakaus/impeccable >/dev/null
claude plugin install impeccable@impeccable >/dev/null
echo "  ✓ impeccable@impeccable"

echo ""
echo "Claude Code is set up: restart open sessions (or open /hooks) to load the hook, skills and plugins."
