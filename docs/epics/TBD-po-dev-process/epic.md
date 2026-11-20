# TBD — How the PO and the developers work together

| Status | Owner (solution) | PO | Deadline | Capacity | Questions |
|--------|------------------|----|----------|----------|-----------|
| Framing | TBD (dev lead) | TBD | 2027-01-01 | TBD | [questions](questions.md) |

## Why now

The team has never agreed rules on what the PO hands to developers. Until now the PO gave a very full story **and** a merge request (MR), and this has costs, as experienced by the PO (not measured):

- The developer becomes a reviewer of the PO's code and loses ownership of the solution.
- When the MR is not good enough the developer recodes everything: the work is done twice. The PO does not want to challenge code, so the MR cannot be corrected by discussion.
- Preparing the MR takes the PO a lot of time that is not spent on other tasks.

## Expected outcome

The PO hands over a clear need and the developer owns the solution, with rules both sides have agreed and written down.

## Constraints

- **Deadline:** 2027-01-01 (what fixes it: TBD, the date was chosen by the PO)
- **Must not change:** how developers already deliver and review their own code.
- **Scope:** the PO/developer handoff only, not the developers' internal process.

## Acceptance criteria (outcomes)

- **AC-1** The team has a written rule on what the PO hands over for a story, a bug and a technical epic.
- **AC-2** The rule states that the developer owns the solution and the code; the PO delivers no MR by default.
- **AC-3** A developer can start a handed-over item without asking the PO for missing context, or the rule says how to ask.
- **AC-4** The rule says what the PO expects back from the developer: questions before coding, status, points needing a PO decision.
- **AC-5** The rule says how a developer disagrees with a PO direction, and who decides.

## Workflow (overview)

Diagram: `.sbxw-artifacts/archify/workflow-po-dev-handoff-20261120-071813/po-dev-handoff.html`. The PO writes and readies the item; the developer takes it, asks questions, runs `/forge` and owns the code; the PO accepts against the ACs.

## What the PO gives (to present)

- A short story: context, user story, UI details, one-line acceptance criteria. The AC are outcomes and are the contract the developer's work is judged against.
- An `analysis.md` beside it with an **Impact map** (place, change, AC served, confidence). A starting point to check, not an order.
- For bugs: steps with environment and test data, expected and actual result, impact, since when, probable causes with confidence.
- **Proposed directions**, at data-model or architecture level, always marked non-binding. The developer adopts or rejects each with a technical reason.
- No application code: the PO's access to it is read-only.

## What the PO expects (to discuss)

- Open questions are raised before work starts, and answered by the PO through the question log.
- The developer decides the solution, the breakdown into stories, the order and the estimates.
- The developer says which points need a PO decision, early.
- The work is checked against the acceptance criteria, not against the PO's idea of the code.

## Proposed directions (PO, non-binding — the developer decides)

- None yet. A possible lead for the meeting: try the handoff above on one real story and review it together afterwards. It solves the double work; its trade-off is a first story that may be slower.

## Questions for the developers

1. What is the minimum a developer needs in a story to start without coming back to the PO?
2. Is the Impact map useful as a starting point, or noise? What would make it better?
3. Is there any case where a PO-written MR helps (a typo, a text change), and who would decide?
4. How should a developer reject a PO direction, and where should it be recorded?
5. How fast should the PO answer a developer's question?
6. **Where does the PO commit stories, analyses and bug files?** Open point: the PO's own repository (today a branch per story, merged at the end), the developers' repository, or Jira only? Who can read it, and what does the developer receive?

## Decisions the PO will take

- Whether the PO stops giving MRs by default once the rule is agreed.
- Response time commitment for developer questions.

## Roles

- **Developer / lead:** solution, code, breakdown into stories, order, estimates, technical risks.
- **PO:** the need, priority, constraints, arbitration, acceptance against the ACs.
- **Expected from the developer:** open questions early, the points needing a PO decision, status at each sprint review.

## Stories

- None yet.
