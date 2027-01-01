# factory-reset

A comprehensive macOS setup automation tool for configuring a fresh Mac with development tools and applications.

## Quick Start

If you're on a completely fresh Mac, download this repository first to your Downloads:

- https://github.com/chrismlittle123/factory-reset

In macOS Terminal run:

```bash
./run_bash.sh
```

After the foundation setup completes, switch to iTerm2 and run:

```bash
./run_zsh.sh
```

Then complete the Chrome prerequisites and run GitHub setup (see Step 3 below).

## Scripts (Run in Order)

### Step 1: Foundation (run in macOS Terminal)

```bash
./run_bash.sh
```

Installs Homebrew, git, iTerm2, oh-my-zsh, and applies custom `.zshrc`.

**Switch to iTerm2 for the remaining steps.**

### Step 2: Everything else (run in iTerm2)

```bash
./run_zsh.sh
```

Runs, in order:

- **Applications** (`install-apps.sh`) — Google Chrome, 1Password, Node.js, Docker (Colima), AWS CLI, Google Cloud CLI, VS Code, Sublime Text, Slack, Telegram, and zsh plugins.
- **AWS CLI config** (`configure-aws.sh`) — copies `files/aws-config` to `~/.aws/config`: an SSO session for the personal AWS access portal and the profiles `personal-dev` and `personal-prod` (AdministratorAccess, eu-west-2). Backs up any different existing config first. No access keys are written.
- **Development tools** (`install-dev-tools.sh`) — Claude Code CLI, Python 3.13, UV, GitHub CLI, fzf, jq, OpenTofu, pnpm, and 1Password CLI (`op`). Also installs the Claude Code statusline (`statusline.sh` → `~/.claude/`) and registers it in `~/.claude/settings.json`.
- **macOS system settings** (`macos-setup.sh`) — scroll direction, startup sound, notifications (Calendar, Chrome), screenshots location, and Chrome extensions (1Password, AdBlock, Adblock for YouTube, Unhook, Hide Google AI Overviews). Chrome blocks command-line installs, so the script opens each missing extension's Web Store page for a one-click "Add to Chrome". Each setting is verified; some steps require sudo.
- **Dock** (`configure-dock.sh`) — removes all dock apps and adds: Chrome, iTerm, Sublime Text, Slack, Telegram, VS Code, 1Password.

### Step 3: GitHub Setup (run separately, after Chrome is ready)

First complete these manual prerequisites:

1. Set Google Chrome as the default browser
2. Add the 1Password extension to Chrome and sign in
3. Log into GitHub in Chrome

Then run:

```bash
./setup-github.sh
```

Configures git user, generates an SSH key, authenticates with GitHub CLI, and uploads the SSH key.
It also creates the folders that hold cloned repos, one per GitHub owner: `~/GitHub/personal` for
the personal account and `~/GitHub/inhouse` for the inhouse organisation. A repo is cloned to
`~/GitHub/<folder>/<repo>`.

Then set up pedantic reviews:

```bash
./setup-pedantic.sh
```

Clones and builds `standards-kit` (conform, which checks a repo's `standards.toml`), then clones
`pedantic` and links it in as the `/pedantic` skill for every Claude Code session. Safe to run again.

Then set up Claude Code's global rules:

```bash
./setup-claude.sh
```

Links `claude/CLAUDE.md` to `~/.claude/CLAUDE.md` (instructions for every session) and installs a
hook that makes Claude review a repo's stale branches before it creates a new one: merged branches
get deleted, unmerged ones go to you to decide. It links the skills in `claude/skills/` into
`~/.claude/skills/`: `grilling` (with `/grill-me`), which questions you about a plan until nothing
is left assumed, `diagnosing-bugs`, which won't guess a bug's cause before it can reproduce it, and
`verification-before-completion`, which won't say work is done without running the command that
proves it.
It also installs Claude Code plugins: the [impeccable](https://github.com/pbakaus/impeccable)
frontend design plugin. Safe to run again.

Then set up page-kit:

```bash
./setup-page-kit.sh
```

Clones `page-kit` and links it in for every Claude Code and Codex session, so either can make a
page in an approved style and get answers back from it. Safe to run again.

Then set up the personal vault:

```bash
./setup-vault.sh
```

Clones `personal-vault` to `~/GitHub/personal/personal-vault` and installs its nightly auto-commit
job, a launchd agent that runs at 23:55. Without it the vault's diary index goes stale and edits
made on this Mac are only pushed when committed by hand. Safe to run again.

Then connect this Air to the M4 MacBook Pro, with both Macs awake and on the same Wi-Fi:

```bash
./setup-m4.sh
```

Lets each Mac reach the other over SSH, so the Air can be the screen and the M4 the power behind
it. It asks for the M4's password once, then the Air's for sudo. It makes the Air's key for the M4
and adds `m4` and `m4-work` to `~/.ssh/config`. It turns on Remote Login for your user only and
lets the M4's key in, and tells the M4 the Air's new address and identity. Each reset gives the Air
a new key, so the Air's old key on the M4 is swapped for the new one. It checks both directions,
then saves the Air's Amplify profile. `ssh m4-work` opens a session on the M4 that stays open.
`./setup-m4.sh off` closes the Air to the M4 again. If the M4 was reset too, it stops at "Host key
verification failed": see the top of the script. Safe to run again.

## Project Structure

```
factory-reset/
├── run_bash.sh                       # Orchestrator: foundation (macOS Terminal)
├── run_zsh.sh                        # Orchestrator: apps, dev tools, macOS settings, dock (iTerm2)
├── macos-setup.sh                    # macOS system settings with verification
├── setup-github.sh                   # Git + SSH + GitHub auth (run separately)
├── setup-pedantic.sh                 # standards-kit + the /pedantic review skill (after GitHub)
├── setup-claude.sh                   # Global CLAUDE.md, stale-branch check hook, skills, plugins
├── setup-page-kit.sh                 # page-kit: pages in one style, for Claude Code and Codex (after GitHub)
├── setup-vault.sh                    # personal-vault + its nightly auto-commit job (after GitHub)
├── setup-m4.sh                       # SSH both ways between this Air and the M4 (after GitHub)
├── statusline.sh                     # Claude Code terminal statusline
├── claude/
│   ├── CLAUDE.md                     # ~/.claude/CLAUDE.md: global instructions for Claude Code
│   ├── hooks/
│   │   └── stale-branch-check.sh     # Review stale branches before creating a new one
│   └── skills/                       # Skills linked into ~/.claude/skills/ (see its README)
├── iphone-apps.md                    # Manual checklist for restoring an iPhone (apps and settings)
├── files/
│   ├── .zshrc                        # Custom zsh configuration
│   ├── aws-config                    # ~/.aws/config: personal SSO session + profiles
│   └── bookmarks_*.html              # Chrome bookmarks export for manual import
└── scripts/
    ├── bash/
    │   └── install-foundation.sh     # Homebrew, git, iTerm2, oh-my-zsh
    └── zsh/
        ├── install-apps.sh           # Applications and cloud CLIs
        ├── configure-aws.sh          # Installs files/aws-config to ~/.aws/config
        ├── install-dev-tools.sh      # Dev tools and language runtimes
        └── configure-dock.sh         # Dock configuration
```

## Manual Steps After Installation

1. Log into 1Password
2. Turn on the 1Password CLI integration: 1Password → Settings → Developer → "Integrate with 1Password CLI" (lets `op` unlock with the desktop app)
3. Log into Gmail and GitHub in Chrome
4. Import Chrome bookmarks from `files/bookmarks_*.html` (most recent export)
5. Sign into AWS: `aws sso login --sso-session personal` (one login covers `personal-dev` and `personal-prod`; Route 53 domains live in prod)
6. Configure GCloud CLI: `gcloud init`

## Notes

- Scripts are designed to run in sequence: `run_bash.sh` in default Terminal, `run_zsh.sh` in iTerm2, then `setup-github.sh` once Chrome is ready
- All installations use Homebrew for consistency
- The dock configuration removes all existing apps and adds only the specified ones
- GitHub setup configures git with: Christopher Little (63648951+chrismlittle123@users.noreply.github.com, GitHub's noreply address — pushes with the private Gmail are blocked by email privacy)