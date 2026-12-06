#!/bin/bash

# Personal vault setup: run after ./setup-github.sh, which gives git access
# to the private repo.
#
#   1. clones personal-vault
#   2. installs its nightly auto-commit job (a launchd agent, 23:55 daily)
#
# Without step 2 the vault's diary index goes stale and edits made on this Mac
# are only pushed when committed by hand.
#
# Safe to run again: an existing clone is pulled, and the agent is reloaded.

set -euo pipefail

REPOS="$HOME/GitHub/personal"
OWNER="chrismlittle123"
NAME="personal-vault"
LABEL="com.personal-vault.daily-commit"

mkdir -p "$REPOS"

echo "[1/2] $NAME..."
if [ -d "$REPOS/$NAME/.git" ]; then
    echo "  ✓ $NAME is cloned: pulling"
    git -C "$REPOS/$NAME" pull --ff-only --quiet
else
    echo "  → cloning $NAME"
    git clone --quiet "git@github.com:$OWNER/$NAME.git" "$REPOS/$NAME"
fi

echo "[2/2] nightly auto-commit job..."
bash "$REPOS/$NAME/pipeline/install-cron.sh" >/dev/null
launchctl print "gui/$UID/$LABEL" >/dev/null || { echo "✗ $LABEL isn't loaded"; exit 1; }
echo "  ✓ $LABEL is loaded: runs daily at 23:55"

echo ""
echo "The vault is ready. Run the job once now with:"
echo "  launchctl kickstart -kp gui/\$UID/$LABEL"
echo "Its log is ~/Library/Logs/personal-vault-daily-commit.log"
