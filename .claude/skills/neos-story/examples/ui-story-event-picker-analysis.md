# NEOSAM-XXXX — Analysis

Code read at: `neos-web@<sha>` (<date>) · Story: [story](ui-story-event-picker.md)

Paths relative to the repository root. (Example: the `create-edit-transmission` and `dialogs/` folder locations are illustrative.)

## Impact map

| File:lines | Change | AC | Confidence |
|------------|--------|----|------------|
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:217-232` | Rewrite the role lookup that finds the button by icon and force-unwraps it | AC-7 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:751-764` | Remove `autorenew` / `stadium` buttons (network variant) | AC-1 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:871-883` | Remove the same buttons (non-network variant) | AC-1 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:696-707` | Add the Event `autocomplete` entry to `resourceFields` / `resourceMainFields`, `clickActionIcon` like `parent` (`:704-706`) | AC-2 | verified |
| `src/app/pages/create-edit-transmission/create-edit-transmission.component.ts:1010-1020` | Source of the field config to copy | AC-2 | verified |
| `src/app/pages/create-edit-transmission/create-edit-transmission.component.ts:2516-2517` | Search query to reuse: `getFilteredNonParentEvents(query, 20)` | AC-2 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:1238-1241` | Pattern for read-only on live `parent` value | AC-5 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:756`, `:875`, `:361-367` | Permission gate: drop `!this.resource?.event`; add tooltip | AC-4, AC-6 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:1933-1996`, `:97`; `src/app/pages/create-edit-resource/dialogs/change-event-dialog/` | Delete dialog, `_changeEvent`, `_openChangeEventDialog`, import — the event then travels in the normal Save payload | AC-3, AC-8 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.ts:1998-2010` | Keep `_openEvent()` body for the `open_in_new` shortcut | AC-2 | verified |
| `src/app/pages/create-edit-resource/create-edit-resource.component.spec.ts:920`, `:943` | Rewrite the two spec cases calling the removed methods | AC-8 | verified |
| Outside `create-edit-resource/` | Other references to `autorenew`, `stadium`, `_changeEvent`, `_openEvent` | AC-1, AC-8 | NOT checked |

## Evidence

- `[SOURCE] create-edit-resource.component.ts:217-232` — `find(... icon === 'autorenew')` then `changeEventBtn!.disabled = …`; the roles subscription fires whenever `this.resource?.event` is truthy, so removing the button makes every load of such a resource throw.
- `[SOURCE] create-edit-transmission.component.ts:1677-1700` — selecting an event triggers no HTTP call; the value travels in the normal `PUT /transmissions` payload.
- `[SOURCE] projects/dynamic-form/.../button.component.html` — only `field.tooltip` is rendered, so an unauthorised user today sees a grey control with no reason.

## Alternatives considered

| Option | Why rejected |
|--------|--------------|
| Keep the dialog, restyle it | Two ways to do one thing; the transmission already has the field pattern |
| `actions` context menu like the transmission | One shortcut needed; `clickActionIcon` is the single-action pattern already used on this screen |
