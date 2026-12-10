# NEOSAM-8000 — Transmission templates for broadcast operators

| Status | Priority | Appetite | Deadline | Feature lead | PM | Questions |
|--------|----------|----------|----------|--------------|----|-----------|
| Framing | 1, before the reporting epic | 2 sprints at 50 % | 2027-03-31 — season start | Alex | Nico | [questions](questions.md) |

## Problem and why now

Broadcast operators re-type recurring transmissions (weekly matches, daily news): 15 minutes each (time study, Oct 2026).

## Direction

Operators create a recurring transmission from a template, typing only what changes.
We believe templates for broadcast operators will cut creation time by two thirds. We will know it when the median creation time of a recurring transmission is under 5 minutes.

## Scope frame

- **In:** J1 create a transmission, from a template.
- **No-gos:** single sign-on, the customer portal, automatic provisioning.

## Constraints

- **Deadline / freeze windows:** 2027-03-31; freeze 15–31 December.
- **Must not change:** D-004 planner approval; the synopsis XML sent to partners.

## Impacts on scope

| Impact | Source | Effect on the epic | Proposed handling |
|--------|--------|--------------------|-------------------|
| Form redesign in flight | NEOSAM-7001 | orders | dependency |

## Acceptance criteria (outcomes — the epic is done when)

- **AC-1** An operator creates a recurring transmission from a template, typing only what differs.
- **AC-2** Every transmission created from a template still waits for a planner's approval before provisioning.

## Test focus (Definition of Done — what must be proven before Done)

- J1 in QUAL with last season's recurring transmissions: an operator creates one from a template.
- Non-regression: planner approval (D-004) and the synopsis XML to partners are unchanged.

## Proposed directions (PO, non-binding — the developer decides)

- None.

## Expected from the feature lead

- Detailed impact analysis, solution, breakdown into stories, order and estimates against the appetite.

## Questions for the developer

1. Which transmission fields change between two occurrences?

## Decisions the PM will take

- Scope cuts if the estimate exceeds the appetite.
