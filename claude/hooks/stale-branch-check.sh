#!/bin/bash
# Claude Code PreToolUse hook (Bash): before Claude creates a new git branch,
# list the repo's stale branches and refuse the command until they've been
# reviewed. A branch is reported when it isn't the default branch or the
# current one: merged ones can go, unmerged ones need the person's decision.
#
# Claude marks the review done by re-running the command prefixed with
# BRANCHES_REVIEWED=1. No stale branches, or a command that doesn't create a
# branch: the command goes ahead untouched.
#
# Installed by setup-claude.sh, which links it to ~/.claude/hooks/.

set -uo pipefail

input=$(cat)
cmd=$(jq -r '.tool_input.command // ""' <<<"$input")
cwd=$(jq -r '.cwd // ""' <<<"$input")

# Commands that create a branch: checkout/switch with a create flag,
# `git branch <name>`, and `git worktree add ... -b <name>`.
creates='git( -C [^ ]+)? (checkout|switch)( [^;&|]*)? (-b|-B|-c|-C|--create|--force-create)( |=|$)'
creates+='|git( -C [^ ]+)? branch +[^- ;&|]'
creates+='|git( -C [^ ]+)? worktree add [^;&|]*(-b|-B) '
grep -Eq "$creates" <<<"$cmd" || exit 0
grep -q 'BRANCHES_REVIEWED=1' <<<"$cmd" && exit 0

# Which repo: the session's folder, moved by every `cd <dir>` before the git
# command (in order, relative ones from where the last left off), or `git -C <dir>`.
dir="$cwd"
before=$(grep -Eo "^.*($creates)" <<<"$cmd" | head -1)
while IFS= read -r target; do
  target="${target/#\~/$HOME}"
  case "$target" in /*) dir="$target" ;; *) dir="$dir/$target" ;; esac
done < <(grep -Eo '(^|[;&|] *)cd +[^ ;&|]+' <<<"$before" | sed -E 's/.*cd +//')
gitc=$(sed -nE 's/.*git -C ([^ ]+) .*/\1/p' <<<"$cmd" | head -1)
if [ -n "$gitc" ]; then
  gitc="${gitc/#\~/$HOME}"
  case "$gitc" in /*) dir="$gitc" ;; *) dir="$dir/$gitc" ;; esac
fi
[ -n "$dir" ] && cd "$dir" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

# Bring origin up to date (pruning deleted branches), at most 10 seconds.
git remote get-url origin >/dev/null 2>&1 && GIT_TERMINAL_PROMPT=0 perl -e 'alarm 10; exec @ARGV' git fetch --prune --quiet origin 2>/dev/null

default=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')
[ -z "$default" ] && for b in main master; do git show-ref --verify --quiet "refs/heads/$b" && default=$b && break; done
[ -z "$default" ] && exit 0
base="$default"
git show-ref --verify --quiet "refs/remotes/origin/$default" && base="origin/$default"
current=$(git branch --show-current)

report=""
while IFS= read -r b; do
  [ "$b" = "$default" ] || [ "$b" = "$current" ] || [ -z "$b" ] && continue
  age=$(git log -1 --format=%cr "$b")
  ahead=$(git rev-list --count "$base..$b")
  if [ "$ahead" = 0 ] || git merge-base --is-ancestor "$b" "$base"; then state="merged into $default: safe to delete (git branch -d $b)"
  else state="NOT merged: $ahead commit(s) ahead of $default"; fi
  gone=$(git for-each-ref --format='%(upstream:track)' "refs/heads/$b")
  [ "$gone" = "[gone]" ] && state+=", its GitHub branch is deleted"
  report+="  - local $b (last commit $age): $state"$'\n'
done < <(git for-each-ref --format='%(refname:short)' refs/heads)

while IFS= read -r r; do
  b=${r#origin/}
  [ "$b" = "$default" ] || [ "$r" = "origin" ] || [ "$r" = "origin/HEAD" ] || [ -z "$r" ] && continue
  git show-ref --verify --quiet "refs/heads/$b" && continue
  age=$(git log -1 --format=%cr "$r")
  if git merge-base --is-ancestor "$r" "$base"; then state="merged into $default"
  else state="NOT merged: $(git rev-list --count "$base..$r") commit(s) ahead"; fi
  report+="  - GitHub $b (last commit $age): $state"$'\n'
done < <(git for-each-ref --format='%(refname:short)' refs/remotes/origin)

[ -z "$report" ] && exit 0

reason="Stale-branch check: before creating a new branch, review the existing ones in $(basename "$(git rev-parse --show-toplevel)").
$report
Delete local branches already merged (git branch -d). For anything not merged, and for any branch on GitHub, show the person this list and ask whether to merge, keep or delete each one. Don't decide for them.
Once reviewed, re-run the same command prefixed with BRANCHES_REVIEWED=1."
jq -n --arg r "$reason" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
