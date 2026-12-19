# Global instructions for Claude Code

Linked to `~/.claude/CLAUDE.md` by factory-reset's `setup-claude.sh`. This file
lives in the factory-reset repo, at `~/GitHub/personal/factory-reset/claude/CLAUDE.md`
on this Mac (https://github.com/chrismlittle123/factory-reset): edit it there,
never through the `~/.claude/CLAUDE.md` link alone, and commit the change.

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

## Estimating software work: divide by 20

Claude is very bad at estimating how long software engineering work takes, and
always far too high. Hard rule, for software engineering work only (not outside
waits such as reviews, approvals, deliveries or other people's replies):

- **Time for a piece of work:** if it seems to take X, it takes 5% of X (an
  estimate of two weeks is about half a day).
- **Work in a time window:** if some work seems too much for a time X, plan as
  if there were 20 times X (what seems a week's work fits in about two hours).

Apply this before calling a plan unrealistic, sizing a task, setting a
deadline or cutting scope, and give the adjusted figure, not the raw one.
