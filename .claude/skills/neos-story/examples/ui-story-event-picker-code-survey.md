# NEOSAM-XXXX — Code survey

Code read at: `neos-web@<sha>` (<date>) · Story: [story](ui-story-event-picker.md)

What the code does today. Facts only: the developer chooses the solution. (Example: folder locations are illustrative.)

## Areas the need touches

| File:lines | What it does today | Confidence |
|------------|--------------------|------------|
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:217-232` | Roles subscription finds the change-event button by its `autorenew` icon and force-unwraps it; runs whenever `this.resource?.event` is set | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:751-764`, `:871-883` | `autorenew` / `stadium` buttons, network and non-network variants | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:696-707` | `resourceFields` / `resourceMainFields`; `parent` uses `clickActionIcon` for its single shortcut (`:704-706`) | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:756`, `:875`, `:361-367` | Permission gate; it also requires `!this.resource?.event` | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:1933-1996`, `:97`; `dialogs/change-event-dialog/` | Change-event dialog: `_openChangeEventDialog`, `_changeEvent` (own HTTP call), import | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:1998-2010` | `_openEvent()`: opens the event, used by the `stadium` button | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.spec.ts:920`, `:943` | Spec cases that call the dialog methods | verified |

## Similar existing features

- Transmission form: event `autocomplete` in the dynamic form (`create-edit-transmission.component.ts:1010-1020`), search `eventsService.getFilteredNonParentEvents(query, 20)` (`:2516-2517`); the event travels in the normal `PUT /transmissions` payload (`:1677-1700`).
- Read-only on the live `parent` value: `isParentResourceBtnDisabled` (`create-edit-resource.component.ts:1238-1241`).

## Constraints and pitfalls

- The dynamic form renders only `field.tooltip` (`projects/dynamic-form/.../button.component.html`): an unauthorised user sees a grey control with no reason.

## Not explored

- References to `autorenew`, `stadium`, `_changeEvent`, `_openEvent` outside `create-edit-resource/`.
