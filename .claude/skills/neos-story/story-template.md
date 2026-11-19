# <KEY> — <Title>

| Key | Status | Journey | Labels | Depends on | Mockup |
|-----|--------|---------|--------|------------|--------|
| <KEY> | Draft · Ready · In dev · Done | J_ steps _-_ | ui-change / backend-logic / api-change | <KEY>, decisions/D-xxx | [mockup](mockup.html) |

<!-- ============ PART 1 — ESSENTIALS: enough to understand and build the story ============ -->

## Context

<What exists today, what is wrong or missing, why it matters now. 3–6 lines, no jargon a new
developer would not know.>

## User story

**As a** <persona>
**I want to** <action>
**So that** <business / user outcome>

## UI details

UI pattern: <A–I from the UX playbook / custom (see justification below) / no UI change>
Screen: <where it is and how to reach it>

| Element | Specification |
|---------|---------------|
| <control / column / field> | <label, position, state, behaviour> |

| # | Screenshot | Shows |
|---|------------|-------|
| 01 | `screenshots/mockup-01-<state>.png` | <state> |

## Acceptance criteria

> **AC-1 — <short name>**
> **Given** <starting state>
> **When** <user action>
> **Then** <observable outcome>

> **AC-2 — <short name>**
> **Given** …
> **When** …
> **Then** …

<!-- ============ PART 2 — ADDITIONAL CONTEXT for the developer and QA ============ -->

---

## Additional context

### Scope

- **In scope:**
- **Out of scope:**

### Journey & user flow

Journey: J_ (<name>) — steps affected: _-_

1.
2.
3.

### Behaviour rules (resolved questions)

| # | Question (who) | Answer (who) |
|---|----------------|--------------|
| BR-1 | | |

### Ruled-out acceptance criteria

| Proposed AC | Why not applicable |
|-------------|--------------------|
| | |

### Scenarios

- **Success:**
- **Failure / conflict:**
- **Cancel / do not save:**

### Test cases

| # | Scenario | Expected result |
|---|----------|-----------------|
| TC01 | Complete happy path | |
| TC02 | | |

### Technical notes

| Area | Evidence (`file:line`) | Note |
|------|------------------------|------|
| | | |

**Main cost driver:** <the one constraint that makes this story expensive, or "none identified">

### Custom UI justification

<Only if the UI pattern is custom — otherwise delete this section.>

### Future consideration

-

### QA handover

- Where to find it / how to reach it:
- Test data:
- API requests (if api-change):
- Known limitations / configuration needed:

### Definition of Done

- [ ] Happy path works end to end
- [ ] All ACs met
- [ ] Existing journey and functionality unchanged
- [ ] Existing UI pattern used, or custom one justified
- [ ] Error states handled with clear feedback
- [ ] QA test cases pass, tested by someone other than the creator
- [ ] API changes: Bruno tests pushed

UX Playbook consulted? Yes · Journey: J_ steps _-_ · UI pattern: _ · Labels: _
