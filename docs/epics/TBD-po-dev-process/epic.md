# TBD — How the PO and the developers work together

| Status | Owner (solution) | PO | Deadline | Capacity | Questions |
|--------|------------------|----|----------|----------|-----------|
| Framing | TBD (dev lead) | TBD | 2027-01-01 | TBD | [questions](questions.md) |

## Why now

The team has never agreed rules on what the PO hands to developers. Until now the PO gave a very full story **and** a merge request (MR), and this has costs, as experienced by the PO (not measured):

- The developer becomes a reviewer of the PO's code and loses ownership of the solution.
- When the MR is not good enough the developer recodes everything: the work is done twice. The PO does not want to challenge code, so the MR cannot be corrected by discussion.
- Preparing the MR takes the PO a lot of time that is not spent on other tasks.

## Agreed with the developers

- The PO delivers **no MR**. The developer owns the solution and the code.
- **Small bug fix:** the PO documents the code to change in the story. This is the only code detail the PO hands over.
- **HTML mockups** stay a PO deliverable: the developers find them very useful.
- **Splitting:** Claude warns the PO when a story should be split: too long, 10 or more ACs, ACs deliverable separately, or several screens or areas.

## Expected outcome

The PO hands over a clear need and the developer owns the solution, with rules both sides have agreed and written down.

## Constraints

- **Deadline:** 2027-01-01 (what fixes it: TBD, the date was chosen by the PO)
- **Must not change:** how developers already deliver and review their own code.
- **Scope:** the PO/developer handoff only, not the developers' internal process.

## Acceptance criteria (outcomes)

- **AC-1** The team has a written rule on what the PO hands over for a story, a bug and a technical epic.
- **AC-2** The rule states that the developer owns the solution and the code; the PO delivers no MR.
- **AC-3** A developer can start a handed-over item without asking the PO for missing context, or the rule says how to ask.
- **AC-4** The rule says what the PO expects back from the developer: questions before coding, status, points needing a PO decision.
- **AC-5** The rule says how a developer disagrees with a PO direction, and who decides.

## Workflow (overview)

Diagram: `.sbxw-artifacts/archify/workflow-po-dev-handoff-20261120-071813/po-dev-handoff.html`. The PO writes and readies the item; the developer takes it, asks questions, runs `/forge` and owns the code; the PO accepts against the ACs.

## What the PO gives (to present)

- A short story: context, user story, UI details, one-line acceptance criteria. The AC are outcomes and are the contract the developer's work is judged against.
- A `code-survey.md` beside it: what the code does **today** where the need touches it (place, behaviour, confidence), similar features, measured data, pitfalls, what was not explored. Facts only, no change and no AC per row: the developer's agent skips the exploration, not the design. The PO's Impact map (`analysis.md`) stays with the PO.
- For bugs: steps with environment and test data, expected and actual result, impact, since when, probable causes with confidence.
- **Proposed directions**, at data-model or architecture level, always marked non-binding, only when the PO has evidence. The developer's agent drafts its own options before reading them, then adopts or rejects each with a technical reason.
- **Test cases**: scenario and expected result. The test level is the developer's choice.
- **HTML mockups** of the screens, kept as a standing artifact.
- For a small bug fix: the code to change, documented in the story. No MR, no application code written: the PO's access is read-only.

## What the PO expects (to discuss)

- Open questions are raised before work starts, and answered by the PO through the question log.
- The developer decides the solution, the breakdown into stories, the order and the estimates.
- The developer says which points need a PO decision, early.
- **The developer challenges the request too**, as the PO does before handing it over, whatever it asks, with the evidence:
  - it should extend an existing feature, screen or flow rather than add a new one;
  - it overlaps another feature or ticket and should merge with it, or share one concept;
  - it goes against NEOS scope, a validated decision or a UX playbook rule;
  - the PO's direction is too narrow for the outcome (only optimise, when restructure or rethink would serve better).
  Each one goes to the PO as a question, before coding; the PO decides. `/forge` raises them (brief *Fit*, critic) and lists them in its report.
- The work is checked against the acceptance criteria, not against the PO's idea of the code.

## Proposed directions (PO, non-binding — the developer decides)

- None yet.

## Questions for the developers

1. What is the minimum a developer needs in a story to start without coming back to the PO?
2. Is the Impact map useful as a starting point, or noise? What would make it better?
3. What is a "small" bug fix: where is the line between documenting the code and leaving it to the developer?
4. How should a developer reject a PO direction, and where should it be recorded?
5. How fast should the PO answer a developer's question?
6. ~~Where does the PO commit stories, analyses and bug files?~~ Answered 2026-12-11: the developer reads Jira only. Files stay in the PO's repository; `story.md`, `code-survey.md` and mockups are attached to Jira.

## Decisions the PO will take

- Response time commitment for developer questions.

## Roles

- **Developer / lead:** solution, code, breakdown into stories, order, estimates, technical risks.
- **PO:** the need, priority, constraints, arbitration, acceptance against the ACs.
