---
description: Devil's advocate review of a story, bug or epic before Ready - NEOS scope, consistency with decisions and other stories, contradictions, and UX against the NEOS playbook, by an independent agent
argument-hint: [KEY] (default: the story on the current branch)
---

Review $ARGUMENTS as a devil's advocate would, before Ready. Before my approval, write only two things: the
new **Qn** under Open questions and the review line in `notes.md`. Every fix to the content waits for my answer.

1. Find the ticket folder (`stories/`, `bugs/` or `epics/`; default: the story of the current branch).
   Do not read the story, the playbook or the other tickets yourself: the agent does, in its own context.
2. Call the `neos-story-critic` agent once with paths only: the ticket folder, `CONTEXT.md`, `decisions/`,
   `INDEX.md`, and for a `ui-change` ticket the UX playbook (`references/ux-playbook.md` of the `neos-story`
   skill dir: the first that exists of `.claude/skills/neos-story`, `.claude/neos-story`,
   `~/.claude/skills/neos-story`, `~/.claude/neos-story`).
3. Show me its table as is and its verdict line. Each "Question for the PO" becomes the next free
   **Qn** of the story (never renumber); record them under Open questions.
4. Propose the fixes for blockers and majors, as options when there is a choice, and wait for my answer.
   A finding I reject stays rejected: note it in `notes.md` with my reason, so the next review knows.
   Record the review's date and verdict in `notes.md` (`/end-story` checks it).
