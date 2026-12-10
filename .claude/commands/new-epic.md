---
description: Frame an epic as a PM - direction, priority, appetite, constraints, scope with no-gos, impacts on scope; the developer does the detailed analysis
argument-hint: <title, e.g. "Migrate NEOS from Java 8 to 21"> [Jira key]
---

Frame the epic: $ARGUMENTS

1. Load the `neos-epic` skill and follow it.
2. Ask me, in one go, at most 4 questions: the problem and why now, its priority against the work in
   flight, the appetite (how much time I want to spend) and the deadline, the feature lead on the
   developer side.
3. Create `epics/<KEY>-<slug>/` with `epic.md`, `questions.md`, `notes.md`.
4. Run the impact radar: decisions, tickets in flight, `CONTEXT.md` scope, playbook journeys and personas,
   contracts, and which areas the epic touches. Show me what may change the scope, each with a proposed
   handling (no-go, dependency, question for the developer, my decision), before writing the ACs.
5. Write the epic at PM altitude: outcome ACs, the *Test focus* (what must be proven before Done, high
   level, for the Definition of Done — no test cases), my leads in *Proposed directions* (non-binding), open
   choices as questions for the developer. No `file:line` or solution detail unless I ask for a deep
   impact pass.
6. End with what I must still decide, and one next action.
