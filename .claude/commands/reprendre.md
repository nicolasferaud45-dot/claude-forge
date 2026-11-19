---
description: Resume a story - reload it, its notes and its dependencies
argument-hint: <KEY>
model: sonnet
---

Resume story $ARGUMENTS.

1. Read `CONTEXT.md`, `stories/$ARGUMENTS-*/story.md`, its `notes.md`, and every file in its
   `Depends on` cell.
2. Check the current branch; propose to switch to `story/$ARGUMENTS-…` and to bring in new
   commits from `main`.
3. Summarise in ≤ 5 lines: goal, status, where we are, open questions.
4. Propose the next step.
