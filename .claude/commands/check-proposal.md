---
description: Check the developer's proposal for an epic against your frame - ACs covered, no-gos, appetite, directions, what the frame missed - and get a Go, Rework, Hold or Stop recommendation
argument-hint: <KEY> [paste the proposal, or its path or link]
---

Check the developer's proposal for epic $ARGUMENTS.

1. Find `epics/<KEY>-*/`. Save the proposal I pasted or pointed to, verbatim, as the folder's `proposal.md`
   (a later round replaces it; git keeps the history). If I gave nothing, ask me for it.
2. Call the `neos-proposal-check` agent once with paths only: `epic.md`, `proposal.md`, `questions.md`,
   `CONTEXT.md`, `decisions/`, and `proposal-review.md` if it exists, with the round number (1 + the rounds
   already in `proposal-review.md`). Append its answer to `proposal-review.md`, newest round first.
3. Save the measures: `python3 -I <neos-story skill dir>/scripts/story_metrics.py <folder> --root .
   --csv metrics.csv --set proposal_rounds=<n> --set proposal_acs_covered=<x/y> --set
   proposal_appetite_ratio=<x.x|n/a> --set proposal_nogo_breaches=<n> --set impacts_missed=<frame misses>
   --set notes="<kinds of the frame misses>"` (skill dir: the first of `.claude/skills/neos-story`,
   `.claude/neos-story`, `~/.claude/skills/neos-story`, `~/.claude/neos-story`).
4. Tell me in ≤ 10 lines: the recommendation and why, the ratio to the appetite, ACs not covered, breaches,
   what the frame missed, and the PM decisions asked as **Q1**, **Q2**… with options A, B — when the ratio is
   over 1.0, the options are: cut scope (new no-go), move the date, raise the appetite.
5. The decision is mine. When I give it: write it under the round in `proposal-review.md` as
   `PM decision: <Go|Rework|Hold|Stop> — <date> — rationale; conditions; actions, owner, when`, save
   `--set proposal_decision=<it>`, update `epic.md` (status `Kick-off` on Go, new no-gos, answered questions)
   and give me the reply to paste to the developer. Each frame miss is a lesson: propose one line for
   `notes.md`, and one for `CONTEXT.md` when the same kind was missed before.
