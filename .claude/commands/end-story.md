---
description: Close the current story - final review, decisions, commit, merge into main
---

Run the end-of-story routine from `CLAUDE.md` for the story on the current branch.

First show me, as bullets (questions as **Q1**, **Q2**…): what is still missing for Ready (Definition of Ready from the
`neos-story` skill), the files you will change, the decisions you will create, the commit message
and the merge into `main`. Wait for my approval before committing, merging or pushing.

When the story becomes `Ready`: run `/measure-story <KEY>` (independent judge — show me its 15 lines; they
inform, they do not block) and snapshot the ACs with `story_metrics.py <folder> --snapshot-ready --csv
metrics.csv`, so later AC changes are counted. Commit `metrics.csv` and `.ready-acs.txt` with the story.
