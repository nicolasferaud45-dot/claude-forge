# <KEY> — <Title>

| Status | Journey | Labels | Detail | Depends on | Mockup / Code survey |
|--------|---------|--------|--------|------------|-------------------|
| Draft · Ready · In dev · Done | J_ <name> | ui-change / backend-logic / api-change | frame / areas / detailed | <KEY> — ships first? | [mockup](mockup.html) · [code survey](code-survey.md) |

<!-- PART 1 — ESSENTIALS. Target ≤ 45 lines. A reader who stops here knows what to build and how to check it. -->

## Context

<Today → the problem → what this story changes. 3–5 lines. One key number if it is the reason.>

## User story

**As a** <persona>
**I want to** <action>
**So that** <outcome>

## UI details

Pattern: <A–I / existing field type / custom (justified below) / No UI change + any visible side effect>

| Element | Specification |
|---------|---------------|
| <control, column, field, state> | <one line> |

## Acceptance criteria

- **AC-1** <one observable behaviour, one line>
- **AC-2** <…>

<!-- ≤ 8. Add Given/When/Then only when the starting state changes the outcome. -->

## Open questions (block Ready)

- **Q1** <question — current situation in a few words>

<!-- Or "## Decisions to sign off" for accepted losses / risks. Delete the section when empty. -->

---

## For developers

Code read at: `<repo>@<short-sha>` (<date>)

**⚠️ Main risk:** <the one thing most likely to break or cost the most, with `file:line`>

- **<topic>:** <what is there today and why it matters, `file:line`>
- **<topic>:** <…>

<!-- ≤ 6 bullets, facts not instructions. Evidence and inventories go to analysis.md (PO only), facts to code-survey.md. -->

### Proposed directions (PO, non-binding — the developer decides)
- <data-model / architecture level, ≤ 5 lines, with evidence — delete the section if none>

### Test cases

| # | Scenario | Expected |
|---|----------|----------|
| TC01 | <happy path> | |

### Scope

- **Out:** <…>
- **Not verified:** <what the analysis did not check — delete if nothing>

### Known uncertainties (non-blocking)
- <side note from the devil's advocate review: what is left open and the default the developer can take — ≤ 3, delete if none>
