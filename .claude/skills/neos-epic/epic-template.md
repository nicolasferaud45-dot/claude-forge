# <KEY> — <Epic title>

| Status | Priority | Appetite | Deadline | Feature lead | PM | Questions |
|--------|----------|----------|----------|--------------|----|-----------|
| Framing · Kick-off · In progress · Done | <rank, and what it goes before / after> | <time budget, e.g. 2 sprints at 30 %> | <date — driven by …, or none> | <developer> | <PM> | [questions](questions.md) |

## Problem and why now

<What hurts, for whom (persona), with a fact or a source; why now rather than later. 3–6 lines.>

## Direction

<The outcome we aim for, in one or two sentences. Not a solution.>
We believe that <this change> for <persona> will result in <outcome>. We will know it when <signal>.

## Scope frame

- **In:** <capabilities or journey steps (J1–J5) the epic covers>
- **No-gos:** <what is deliberately left out to fit the appetite>

## Constraints

- **Deadline / freeze windows:** <date and what fixes it; periods when nothing ships>
- **Must not change:** <external contracts, user-visible behaviour, playbook rules>
- **Other:** <compliance, environments TEST → QUAL → PROD, service interruption allowed or not>

## Impacts on scope

| Impact | Source | Effect on the epic | Proposed handling |
|--------|--------|--------------------|-------------------|
| <overlap, conflict, dependency, size signal> | <D-NNN, KEY, CONTEXT.md, playbook §, area> | <widens / blocks / orders / none> | no-go · dependency · question · PM decision |

## Acceptance criteria (outcomes — the epic is done when)

- **AC-1** <observable outcome, checkable without reading code>
- **AC-2** <…>

## Test focus (Definition of Done — what must be proven before Done)

- <one line each: a journey, behaviour or risk to prove, or what must still work unchanged (a *Must not change*, a contract); where (TEST, QUAL, which data). No test cases: the developer writes them.>

## Proposed directions (PO, non-binding — the developer decides)

- **[optimise · restructure · rethink · generalise]** <lead at product or architecture level> — solves <…>; leaves <…>; functional impacts <…>
- The developer may propose another approach, broader or narrower: the ACs hold whichever is chosen.

## Expected from the feature lead

- Impact analysis, solution (the PM's directions weighed against at least one approach of your own), its functional impacts, stories, order and estimates against the appetite; a test plan covering each *Test focus* line; rabbit holes and PM decisions, early.

## Questions for the developer

1. <a choice or unknown the PM noticed and leaves to the developer>

## Decisions the PM will take

- <scope, dates, trade-offs the PM commits to arbitrate, and how fast>

## Stories (the developer's breakdown — links when they exist)

