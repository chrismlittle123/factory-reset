# Skills for every Claude Code session

`setup-claude.sh` links each folder here into `~/.claude/skills/`.

| Skill | What it does |
|---|---|
| `grilling` | Questions you about a plan, decision or idea, a round at a time with a recommended answer to each question, until nothing is left assumed. |
| `grill-me` | `/grill-me`: starts `grilling`. |
| `diagnosing-bugs` | A loop for hard bugs: build a command that reproduces the bug before guessing its cause, then hypothesise, instrument, fix with a regression test and clean up. |

All three are copied unchanged from [mattpocock/skills](https://github.com/mattpocock/skills) at
commit `6634aff3416b6cd9cc6ac825ab68349096ff35eb` (19 December 2026), under its MIT licence
(`LICENSE-mattpocock-skills`). They are copies, not the plugin, so they only change when we take a
newer commit on purpose. To update one, fetch the same paths at a newer commit and read the diff.
