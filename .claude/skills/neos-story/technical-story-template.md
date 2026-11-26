# <KEY> — <What must become true, in one line>

| Status | Journey | Labels | Depends on | Owner (solution) |
|--------|---------|--------|------------|------------------|
| Draft · Ready · In dev · Done | — (technical) | backend-logic / api-change / tech-debt | <KEY> or — | developer |

<!-- LIGHT TECHNICAL STORY. Target ≤ 40 lines. The PO states the need and the checkable outcome;
     the developer owns the analysis, the design and the code. No Impact map, no solution here. -->

## Need

<Today → the problem or constraint → why now, quantified when possible (errors per day, minutes, rows, end of support date). 2–4 lines.>

**So that** <the business or operational benefit>

## Requirements

- <a constraint that must hold: compatibility, no downtime, data kept, deadline, volume — with a number>
- <a non-functional need as a testable statement: "under 2 s for 1 000 rows", not "fast">

## Acceptance criteria

- **AC-1** <observable or measurable outcome, pass/fail, one line — never a tool, library or design>
- **AC-2** <…>

<!-- ≤ 8. If you cannot write a single pass/fail AC, it is a spike: timebox it and ask for an answer, not a change. -->

## Out of scope

- <what this story does not change>

## Open questions (block Ready)

- **Q1** <question>

---

## For the developer

The developer owns the analysis and the solution: impact analysis, design, breakdown and estimate
(e.g. `/forge <this file>`, whose judge grades the code against the ACs above). Questions go to the PO.
