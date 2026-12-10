---
description: Resume a story or an epic - reload it, its notes and its dependencies
argument-hint: <KEY>
---

Resume story $ARGUMENTS.

1. Find the folder `stories/$ARGUMENTS-*/`, `epics/$ARGUMENTS-*/` or `bugs/$ARGUMENTS-*/`. Read `CONTEXT.md` (unless
   already read this session), its `story.md`, `epic.md` or `bug.md`, its `notes.md` and open entries of `questions.md`
   if any, and Part 1 only of each ticket in its `Depends on` cell (up to `## For developers`; the rest on demand).
2. Check the current branch; propose to switch to `story/$ARGUMENTS-…` and to bring in new
   commits from `main`.
3. Summarise in ≤ 5 lines: goal, status, where we are, open questions.
4. Propose the next step.
