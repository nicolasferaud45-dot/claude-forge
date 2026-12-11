# NEOS Product & UX Playbook — condensed for agents

Source of truth for humans: `docs/playbooks/neos-product-ux-playbook.html` (open it in a browser;
it has live components and the base stylesheet). This file keeps only what a story writer needs.
If the two disagree, the HTML wins — fix this file.

Core principle: NEOS should feel like **one application**. Five stable journeys, a small set of
reusable UI patterns, clear happy paths, short ACs, explicit scope, custom UI only when justified.

## 1. Journeys (every story names one, plus the steps it changes)

| Id | Journey |
|----|---------|
| J1 | Create & manage a transmission, send synopsis |
| J2 | Video path |
| J3 | Configure and provision SRT Connect |
| J4 | Resource allocation |
| J5 | Order to delivery + EVC View |
| J6 | Reserved — six is the maximum for the whole application |

A story that does not map: decide whether it (a) belongs in an existing journey, (b) is a supporting
capability, or (c) needs a new journey — (c) is rare.

Example:
```
Journey: J1 (Create & manage a transmission, send synopsis)
Steps affected: 4-5 (Configure Destinations, Configure Technical Requirements)
User flow:
1. Operator opens the Transmission
2. Operator selects Destinations
3. Operator adds a destination with System = POP SRT Connect
4. Operator saves
5. System shows the Technical Requirement for the destination
```

## 2. Labels (at least one; a ticket with no label is not ready)

| Label | Meaning | QA expects |
|-------|---------|-----------|
| `ui-change` | Something the user sees or interacts with changes | Pattern used (A–I), where the screen is, how to reach it |
| `backend-logic` | Business logic, no API contract change | Test data, scenarios exercising the rules |
| `api-change` | Endpoint, request or response changes | Example requests/responses (QA writes Bruno tests) |

## 3. Personas (drafts — confirm with the PO)

| Persona | Goal | Journeys | Should see | Does not need |
|---------|------|----------|-----------|---------------|
| Broadcast operator | Configure and deliver transmissions correctly | J1, J2, J3, J5 | Transmission, origin, destinations, tech requirements, synopsis & provisioning status, actionable errors | Prices, fees |
| Planner | Capacity and resources available when needed | J4, J1 (periods), J5 | Networks, periods, requested vs allocated capacity, clashes, warnings, schedule | Low-level provisioning detail |

## 4. Acceptance criteria style

Short, observable, no implementation detail.

- Good: "SRT Capacity shows one row per network period." · "Allocated capacity is read-only." ·
  "Changes are not committed until Save." · "Allocation problems are shown to the user."
- Avoid: "Create a new SRTCapacityAllocationComponent." · "Add a new Redux state structure."

## 5. Scope discipline

Five questions for anything new: what problem? who needs it? necessary for the outcome? what
complexity does it add? can it be a separate story?

| Type | Goes to |
|------|---------|
| Required for the happy path | Current story |
| Required for correctness or safety | Current story, or linked story / bug |
| Important but independent | Separate backlog item |
| Nice to have | Backlog |
| New idea | **Future consideration** — never current scope |

## 6. UI language

**Pattern chooser** — start from what the user needs to do:

| Need | Pattern |
|------|---------|
| Short list, one or two actions per row | **A** Simple table + **C** icon actions |
| Find records and act on several | **B** Filter + Bulk Actions + Add New |
| Edit many simple values row by row | **D** Inline edit (use sparingly; not committed until Save) |
| Edit a row with many related fields | **E** Double-click + modal (+ Edit in row menu / Enter for keyboard) |
| Occasional extra detail for a row | **F** Fold-out row |
| Record that cannot be deleted | **G** Locked record (lock icon, no delete) |
| Parent / child data | **H** Tree table |
| Two related tables, one task | **I** Linked tables |
| None fit | Custom table + written justification (template below) |

**Baseline decisions** (proposed, confirm with PO):
- Toolbar: title + filter left; right side in order: icon utilities, Bulk Actions (secondary,
  outlined), Add New (primary, filled).
- Row actions: ≤ 2 → circular icon buttons; ≥ 3 → `⋯` menu; never mix. Destructive last and red.
- All icon buttons standard blue. One inline-edit style (Pattern D).
- Status: pills for lifecycle, icon + left edge for row validity. Colour is never the only signal.
- Column order: column chooser/lock, identity, context, status, actions last.
- Double-click always has a keyboard equivalent. Section titles uppercase 16 px bold.

**Colours** (new components): primary `#1976d2` · hover `#0d47a1` · table head `#e3f2fd` ·
page `#f5f7f9` · border `#e0e7ef` · success `#2e7d32` · warning `#f57c00` · error `#d32f2f`.
Existing screen chrome is reproduced from the app source tokens (see `story-and-mockup-playbook.md` §3).

**Buttons** — only four kinds: primary, secondary, icon utility (44 px), row action (36 px).

**Statuses** — pills: REQUESTED, PENDING, COMPLETE, SYNCHRONIZED, SENT, FAILED, NOT_SYN. A new status
is a new value in this set: blue open, amber waiting, green done, red failed, grey neutral.

**Alerts** — info / success / warning / error, always icon + message, optional single action.
Errors say what happened and what the user can do. No new toasts, banners or badges.

**Forms & modals** — uppercase small label above the input, help text, error under the field.
Modal: title, fields, Cancel (secondary) left of Save (primary). Read-only values use the read-only
style. Button text says what happens ("Save changes"), success reuses the verb ("Changes saved").

**Icons** — Material Symbols Outlined only; one icon = one meaning: `add` add · `edit` edit ·
`delete` delete · `content_copy` duplicate · `more_horiz` row menu · `filter_list` filter ·
`playlist_add` bulk actions · `add_column_right` column chooser · `ios_share` export ·
`upload_file` upload · `send` send · `attach_file` attachments · `price_change` price ·
`receipt_long` contract · `lock` permanent record · `check_circle` valid · `warning` · `error` ·
`info` · `calendar_month` date · `schedule` time · `unfold_more` expand all ·
`expand_more`/`chevron_right` expanded/collapsed. A new icon is added to the playbook in the same change.

**Accessibility** — never colour alone; everything keyboard-reachable; icon buttons have tooltip +
accessible label; visible focus; targets ≥ 36 px (toolbar 44 px); visible labels, errors next to field.

## 7. New pattern checklist (triggers: new button/table/modal/drawer, filter or navigation mechanism, status indicator, notification, edit/save/bulk model)

Decision tree: existing component solves it → reuse · can be slightly extended → extend (column,
status, action, filter, modal field) · required for the critical journey → document, then build ·
otherwise → Future consideration.
Reasons that do not count: "this feature is different", "more flexible", "technically possible",
"looks nicer".

```
## Custom UI justification
Why the existing pattern cannot be used:
What is different:
What remains standard:
Nearest existing pattern considered and why it was rejected: [A-I]
```

## 8. Definition of Ready / Done

**Ready**: persona · problem · standard format · journey + steps + short flow · happy path · ACs ·
out of scope · existing patterns considered · custom UI justified · key error/edge scenarios ·
labels · a few test cases · QA handover tips · "UX Playbook consulted?" answered.

**Done**: happy path end to end · ACs met · journey intact · existing functionality unchanged ·
existing pattern or justified custom · error states handled · clear success/failure feedback ·
each TC proven by an automated test that passed, or marked manual with why · no unapproved scope ·
tested by someone other than the creator · API changes: Bruno tests pushed.

## 9. Test cases (default set — add rows only for real complexity)

| # | Scenario | Expected result |
|---|----------|-----------------|
| TC01 | Complete happy path | Feature completes successfully |
| TC02 | User changes a required value | Value is saved correctly |
| TC03 | User cancels / does not save | No unintended change is committed |
| TC04 | Invalid input | User receives clear validation |
| TC05 | Business conflict (e.g. insufficient capacity) | System handles it and explains the result |
| TC06 | Existing functionality | Existing workflow remains unchanged |

**Test levels (NEOS).** The story gives scenarios, not levels; the developer chooses and writes the tests,
E2E included. Lowest level that proves the TC, never E2E to make up for a missing unit test:
- **unit** — JUnit (Java back end), Jasmine/Karma (NeosWeb `*.spec.ts`): a rule, a validation, a mapping.
- **API** — Bruno: a request and its response or saved data, no screen.
- **E2E** — Playwright in the `neos-playwright` repository, at 1710×1276: a journey through screens.
- **manual** — what automation cannot judge (layout, wording, exploratory); say why.

Every automated test carries the ticket key and TC id, then the behaviour:
`NEOSAM-5216 TC03 keeps the filter after refresh`. That is how the PO's delivery check finds it.

## 10. Jira block (paste in every ticket)

```
UX Playbook consulted? Yes / No
Playbook: {{LINK}}
Journey: J_ , steps _-_
UI pattern: A-I / custom (justified) / no UI change
Labels: ui-change / backend-logic / api-change
```
