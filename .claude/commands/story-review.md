---
description: Devil's advocate review of a story, bug or epic before Ready - NEOS scope, consistency with decisions and other stories, contradictions, and UX against the NEOS playbook, by an independent agent that recommends an answer for each finding and narrows with each round
argument-hint: [KEY] (default: the story on the current branch)
---

Review $ARGUMENTS as a devil's advocate would, before Ready. The bar is Ready, not perfect. Before my
approval, write only the new **Qn** under Open questions, the side notes under `Known uncertainties`, and
the review line in `notes.md`. Every other change to the content waits for my answer.

1. Find the ticket folder (`stories/`, `bugs/` or `epics/`; default: the story of the current branch).
   Do not read the story, the playbook or the other tickets yourself: the agent does, in its own context.
   The review round n = 1 + the number of review lines under `## Reviews` in `notes.md`.
2. Call the `neos-story-critic` agent once with paths only: the ticket folder, `CONTEXT.md`, `decisions/`,
   `INDEX.md`, the round n and the previous review's date, and for a `ui-change` ticket the UX playbook
   (`references/ux-playbook.md` of the `neos-story` skill dir: the first that exists of
   `.claude/skills/neos-story`, `.claude/neos-story`, `~/.claude/skills/neos-story`, `~/.claude/neos-story`).
3. For each row whose `Needs check` starts with `code:` and that matters to the recommendation, ask
   `neos-code-scout` (the PO kit's cap on calls per message applies; merge questions about the same code).
   If the fact changes the recommendation, say so in the row. A `PO:` check stays a question for me.
4. Show me the table, grouped by where each row goes, then the verdict line:
   - **Questions**: each becomes the next free **Qn** of the ticket (never renumber), recorded under Open
     questions, with the recommended answer and the alternative if there is one.
   - **To apply**: the answer is already known. List each fix in one line, to apply on my OK.
   - **Side notes**: one line each under `## Known uncertainties (non-blocking)` in the ticket's developer
     part (create the section if missing; at most 3 lines, replace older ones that no longer apply).
   - **Dependencies**: one line each under `## Follow-ups` in `notes.md` (another ticket or Jira to fix).
   End with: "Answer **OK** to take every recommendation and apply the fixes, or by question (`Q70: B`)."
5. On my answer, apply what I chose. A finding I reject stays rejected: note it in `notes.md` with my
   reason, so the next review does not raise it again. Record each review under `## Reviews` in `notes.md`:
   `- <date> round <n>: <verdict> — settled: Q<a>–Q<b>; rejected: <# and reason>`.
6. From round 3, if the critic still reports a blocker, say so and offer two ways out: settle it now, or
   move it to `Decisions to sign off` as an accepted risk. Do not offer another review round until the
   ticket changes.
