# Global instructions for Claude Code

Linked to `~/.claude/CLAUDE.md` by factory-reset's `setup-claude.sh`; edit it
in the factory-reset repo.

## Branches: check for stale ones before creating a new one

Hard rule: before creating any new git branch (`git checkout -b`, `git switch
-c`, `git branch <name>`, `git worktree add -b`), review the repo's existing
branches first.

1. Fetch with prune, then list every local and GitHub branch other than the
   default branch: merged or not, how far ahead, and when it last changed.
2. Delete local branches that are already merged (`git branch -d`).
3. For anything unmerged, and any branch still on GitHub, show the person the
   list and ask whether to merge, keep or delete each one. Never merge or
   delete unmerged work on your own judgement.
4. Only then create the new branch.

The `stale-branch-check.sh` hook enforces this: it refuses a branch-creating
command while stale branches exist, and lists them. After the review, re-run
the command prefixed with `BRANCHES_REVIEWED=1`.

When work on a branch is finished, ask "merge into main and push?"; on a yes,
merge, push, and delete the branch locally and on GitHub.
