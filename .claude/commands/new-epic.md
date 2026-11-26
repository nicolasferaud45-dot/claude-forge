---
description: Start a technical epic - first impact pass on the code, outcome ACs, questions for the developer
argument-hint: <title, e.g. "Migrate NEOS from Java 8 to 21"> [Jira key]
---

Start the technical epic: $ARGUMENTS

1. Load the `neos-epic` skill and follow it.
2. Ask me, in one go, at most 4 questions: why now, deadline and what fixes it, freeze periods,
   who owns the solution on the developer side.
3. Create `epics/<KEY>-<slug>/` with `epic.md`, `analysis.md`, `questions.md`, `notes.md`.
4. Run the first impact pass family by family on the read-only code. Tell me which families apply,
   which do not, and which are `NOT checked`, before writing the ACs.
5. Write the epic. No decision anywhere: ACs are outcomes, my leads go in *Proposed directions*
   (non-binding), open choices become questions for the developer. Give me SQL to run when a hypothesis
   needs data.
6. End with what I must still decide, and one next action.
