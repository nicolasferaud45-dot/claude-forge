# AWS Quick build

The [[po-kit]] also runs in AWS Quick desktop, built from the same files so the Claude Code kit stays the single source. Only the PO kit is ported, not the [[pipeline]].

## Build

`scripts/build-quick.py` turns `.claude/` into a Quick plugin folder with one skill, `neos-po`, plus four custom-agent instruction files.

Quick loads Agent Skills but has no slash commands, hooks, subagents or model choice, so each Claude Code mechanism is mapped instead of rewritten: commands become modules whose localized names are typed without `/` and matched by the skill's `patterns`; the two NEOS skills become folders with a `MODULE.md`; the PO project's `CLAUDE.md` becomes `modules/workspace.md`. Command mentions are rewritten to the chosen language with the same rule as [[install]]. The hand-written entry `quick/SKILL.md` holds only what differs: start of chat, the command table, a "module says → in Quick" table, hand-offs, Python and git.

## Independent reviews

The critic, the proposal check, the delivery check and the measure-story judge become Quick custom agents opened in a new chat.

Quick has no subagent with its own context, and the reviewers' value is that they never saw the discussion; a new chat keeps that. The main chat gives the user the paths to paste and continues the command from the agent's pasted answer; if the agent cannot read local folders it writes a `review-bundle.md`. Code and document scouting, which only saves context, stays in the main chat.

## Scripts without hooks

The skill runs `story_metrics.py` and `po-guide.py` itself, from a copy in `.neos-po/` in the working folder.

The AWS sample shows that `run_python` may not reach the skill's own folder, so the scripts are copied once per version (`.neos-po/VERSION`). `po-guide.py --quick <dir>` reads the localized `commands.tsv` from there and prints names without `/`. Every chat runs in Smart mode, the PO's choice, since the mode is the only model lever Quick gives.

## Checks

`scripts/check.sh` builds fr, en and es and checks Quick's limits: name and description length, every module present, no `/command` left, agent instructions within 50,000 characters, and the guide running from `.neos-po/`.

## Acceptance test in Quick

`quick/test/TEST-CASE.md` is the manual test the PO runs in Quick; `quick/test/prepare-test.sh` builds its throwaway workspace.

Quick cannot be driven from here, so the test is a script of prompts plus a pass/fail grid. The workspace is the eval fixture plus a fake read-only code repo, with two planted traps (a story contradicting D-004, the approval check to find). The last prompt makes Quick write `quick-test-report.md` on what it really did; the PO checks it against Quick's visible tool trace, since a self-report can be wrong.
