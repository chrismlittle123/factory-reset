#!/usr/bin/env zsh

# Development Tools Installation Script
# This script installs development tools and global packages

set -e  # Exit on any error

echo "🛠️  Development Tools Installation"
echo "This script installs development tools and global packages"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

info() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Ensure Node.js is available
if ! command -v node &> /dev/null; then
    error "Node.js not found. Please run ./scripts/zsh/install-apps.sh first"
    exit 1
fi

info "Step 1: Installing Claude Code CLI..."
brew install --cask claude-code

info "Step 2: Installing Python 3.13..."
brew install python@3.13

info "Step 3: Installing UV..."
brew install uv

info "Step 4: Installing GitHub CLI..."
brew install gh

info "Step 5: Installing fzf (fuzzy finder)..."
brew install fzf

info "Step 6: Installing jq (JSON processor)..."
brew install jq

info "Step 7: Installing OpenTofu..."
brew install opentofu

info "Step 8: Installing pnpm (builds standards-kit for pedantic reviews)..."
brew install pnpm

info "Step 9: Installing 1Password CLI..."
brew install --cask 1password-cli

info "Step 10: Configuring Claude Code statusline..."
# Resolve repo root from this script's location (zsh: :A absolute, :h dirname)
REPO_ROOT="${0:A:h}/../.."
CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"

mkdir -p "$CLAUDE_DIR"
cp "$REPO_ROOT/statusline.sh" "$CLAUDE_DIR/statusline.sh"
chmod +x "$CLAUDE_DIR/statusline.sh"

if [ -f "$SETTINGS" ]; then
    # Merge the statusLine key into any existing settings without clobbering
    tmp=$(mktemp)
    jq '.statusLine = {"type": "command", "command": "~/.claude/statusline.sh"}' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
else
    cat > "$SETTINGS" << 'EOF'
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh"
  }
}
EOF
fi
log "Claude Code statusline configured"

log "Development tools installation completed!"
