---
description: Write a light technical story fast - need, requirements and acceptance criteria only; the developer owns the analysis and the solution
argument-hint: <title or Jira key>
---

Write a light technical story for: $ARGUMENTS

The PO states **what** must become true and how it is checked; the developer does the analysis, the
design and the code. Keep it fast: these are defaults, and my explicit requests win.

1. Load the `neos-story` skill (section "Light technical story") and its `technical-story-template.md`.
   Do not read the UX playbook or the examples.
2. Ask me, in one go, at most 3 questions, only for what I have not given: the need and why now
   (with a number if possible), constraints that must hold, how we will know it is done.
3. Create `stories/<KEY>-<slug>/story.md` from the template (Jira key, or the next free `US-NNN`),
   status `Draft`, and `notes.md`. Target ≤ 40 lines.
4. Do not search the code: the developer's analysis covers it. If I ask for it, use `neos-code-scout`
   once and keep its result in `notes.md`, not in the story.
5. Check the ACs: pass/fail, measurable, outcomes not solutions. If none can be pass/fail, propose
   a timeboxed spike instead.
6. End with what is missing for Ready, as **Q1**, **Q2**…, and one next action.
