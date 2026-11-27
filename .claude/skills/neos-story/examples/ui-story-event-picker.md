# NEOSAM-XXXX — Event picker on the Resource form

| Status | Journey | Labels | Depends on | Mockup |
|--------|---------|--------|------------|--------|
| Draft | J4 Resource allocation | ui-change | Backend story *Change the event of a network resource* — **ships first** | — |

## Context

Today a resource manager changes the event of a network resource through a dedicated
*Change event* dialog, opened from an icon button next to the `Code` field. A second icon opens
the event. On a transmission, the same change is a plain **Event** field saved with the form.
This story brings the resource form in line with the transmission. The backend story makes the
save recalculate clashes and codes.

## User story

**As a** resource manager
**I want to** change the event of a network resource from an Event field on the resource form
**So that** it works like on a transmission, with no dialog and no workaround

## UI details

Pattern: existing form field (autocomplete), identical to the transmission's *Event No* field.

| Element | Specification |
|---------|---------------|
| `autorenew` and `stadium` buttons next to `Code` | Removed |
| **Event** field | Type to search (parent events excluded) · clear button · `open_in_new` opens the event in a new tab |
| Position | Next to `Parent` — to confirm (Q2) |
| Resource has a parent | Read-only; `open_in_new` still works |
| User without permission | Read-only, with a tooltip saying why |

## Acceptance criteria

- **AC-1** The `autorenew` and `stadium` buttons no longer appear on the resource form.
- **AC-2** The Event field searches, clears and opens the event in a new tab, like on a transmission.
- **AC-3** Changing the event = edit the field, then Save. No dialog, no confirmation, no separate call.
- **AC-4** The field is editable on a network resource that has no event yet.
- **AC-5** On a resource with a parent the field is read-only — and it switches live when the user
  sets or clears `Parent`, before saving.
- **AC-6** A user without permission sees why the field is read-only.
- **AC-7** Opening a resource that has an event raises no error.
- **AC-8** The *Change event* dialog no longer exists in the application.

## Open questions (block Ready)

- **Q1** Is `RESOURCE_ADMIN` allowed to change the event? Today only `ADMINISTRATORS` and `RESOURCE_MANAGER`.
- **Q2** Where does the field sit: next to `Parent`, or in the subheader like on a transmission?
- **Q3** Network resources only (the backend scope)? Buttons are removed from both variants either way.

---

## For developers

Code read at: `neos-web@<sha>` (<date>) · Impact map: [analysis](ui-story-event-picker-analysis.md)

**⚠️ Main risk — AC-7.** `create-edit-resource.component.ts:217-232` finds the change-event button
by its icon and force-unwraps it. Once the button is gone this throws a `TypeError` on every
resource that has an event. Rewrite it in the same change.

- **No new component.** Add a dynamic-form `autocomplete` entry to `resourceFields` /
  `resourceMainFields`, copied from the transmission (`create-edit-transmission.component.ts:1010-1020`).
  Use `clickActionIcon` (one shortcut), as `parent` does (`create-edit-resource.component.ts:704-706`), not `actions`.
- **Search:** `eventsService.getFilteredNonParentEvents(query, 20)`, as the transmission
  (`create-edit-transmission.component.ts:2516-2517`).
- **Read-only on parent (AC-5):** read the live form value, like `isParentResourceBtnDisabled:1238-1241`.
- **Permission (AC-4, AC-6):** drop `!this.resource?.event` from the gate (`:756`, `:875`), it blocks
  AC-4. Add a `tooltip`: the dynamic-form only renders `field.tooltip`.
- **Delete:** `_changeEvent()` `:1957-1996`, `_openChangeEventDialog()` `:1933-1955`, import `:97`,
  `dialogs/change-event-dialog/`. **Keep** the body of `_openEvent()` `:1998-2010` for the shortcut.
  Rewrite spec cases `create-edit-resource.component.spec.ts:920`, `:943`.

### Test cases

| # | Scenario | Expected | Level (suggested) |
|---|----------|----------|-------------------|
| TC01 | Change the event of a network resource, Save | New event saved; no dialog | E2E |
| TC02 | Resource with no event: pick one, Save | Event saved | unit |
| TC03 | Set `Parent`, then clear it, without saving | Field becomes read-only, then editable | unit |
| TC04 | Log in without the permission | Read-only field with explanatory tooltip | E2E |
| TC05 | Open a resource that has an event | No console error | E2E |

### Scope

- **Out:** backend behaviour (backend story) · changing the event from the search grid or in bulk.
- **Not verified:** references to `autorenew` / `stadium` / `_changeEvent` outside `create-edit-resource/`.
