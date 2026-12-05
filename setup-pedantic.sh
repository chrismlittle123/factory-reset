#!/bin/bash

# Pedantic review setup: run after ./setup-github.sh, which gives git access
# to the private repos.
#
#   1. clones standards-kit and builds conform, which checks a repo's standards.toml
#   2. clones pedantic and links it in as the /pedantic skill for every Claude Code session
#
# Safe to run again: an existing clone is pulled, not cloned twice.

set -euo pipefail

REPOS="$HOME/GitHub/personal"
OWNER="chrismlittle123"

# Clone a repo into $REPOS, or bring an existing clone up to date.
clone_or_pull() {
    local name="$1"
    if [ -d "$REPOS/$name/.git" ]; then
        echo "  ✓ $name is cloned: pulling"
        git -C "$REPOS/$name" pull --ff-only --quiet
    else
        echo "  → cloning $name"
        git clone --quiet "git@github.com:$OWNER/$name.git" "$REPOS/$name"
    fi
}

command -v pnpm >/dev/null || { echo "✗ pnpm isn't installed: run ./scripts/zsh/install-dev-tools.sh first"; exit 1; }
mkdir -p "$REPOS"

echo "[1/2] standards-kit (conform)..."
clone_or_pull standards-kit
(cd "$REPOS/standards-kit" && pnpm install --frozen-lockfile --silent && pnpm run --silent build)
echo "  ✓ conform built: $REPOS/standards-kit/dist/cli.js"

echo "[2/2] pedantic..."
clone_or_pull pedantic
"$REPOS/pedantic/install.sh"

echo ""
echo "Pedantic is ready: /pedantic in any Claude Code session."
echo "Pedantic mode (no PR from an unreviewed commit) is off; turn it on with:"
echo "  $REPOS/pedantic/install.sh --gate"
