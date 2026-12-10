---
disable-model-invocation: true
description: Close the current story - final review, decisions, commit, merge into main
---

Run the end-of-story routine from `CLAUDE.md` for the story on the current branch.

If `/story-review` has not run since `story.md` last changed (its date is in `notes.md`), propose it first:
an independent devil's advocate is cheaper before Ready than a developer's question after.

First show me, as bullets (questions as **Q1**, **Q2**…): what is still missing for Ready (Definition of Ready from the
`neos-story` skill), the files you will change, the decisions you will create, the commit message
and the merge into `main`. Wait for my approval before committing, merging or pushing.

When the story becomes `Ready`: run `/measure-story <KEY>` (independent judge — show me its 15 lines; they
inform, they do not block) and snapshot the ACs with `story_metrics.py <folder> --snapshot-ready --csv
metrics.csv`, so later AC changes are counted. Commit `metrics.csv` and `.ready-acs.txt` with the story.

Finish with the reminders: every unchecked item under *Future consideration* in `notes.md` (this story's,
and others' still open), each as the command to type — `/new-story "<title>"`, `/new-story "<title>" technical`,
`/new-bug "<title>"` or `/new-epic "<title>"` — and remind me that each starts best in a fresh session (`/clear`).
