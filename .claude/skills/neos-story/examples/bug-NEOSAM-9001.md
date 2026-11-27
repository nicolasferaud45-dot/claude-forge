# NEOSAM-9001 — SRT passphrase lost when editing a destination's technical requirement

| Status | Journey | Labels | Severity | Env | Code read at |
|--------|---------|--------|----------|-----|--------------|
| Ready | J3 SRT Connect, step 4 | ui-change, backend-logic | Major | QUAL 5.51.0 | neos-web@a1b2c3d · server@9f8e7d6 |

<!-- Fictional example: data, IDs, paths and commits are invented. -->

## Scenario
Environment: QUAL, NEOS Web 5.51.0, Chrome 131 · User: role RESOURCE_MANAGER
Test data: Transmission 25-364185, destination "Concertgebouw", System = POP SRT Connect

1. Open transmission 25-364185 → Destinations
2. Double-click the "Concertgebouw" row → Technical Requirement modal
3. Change Description to "Main feed", leave Passphrase untouched → Save changes
4. Reopen the modal

## Actual result
Passphrase is empty. The SRT stream fails at the next provisioning ("SRT handshake rejected").
Screenshot: `screenshots/01-empty-passphrase.png`

## Expected result
Passphrase keeps its value when another field of the modal is edited and saved.

## Impact
- Who: every operator editing an SRT Connect destination (≈ 40 edits/day in PROD)
- Frequency: always, as soon as a field other than Passphrase is changed
- Workaround: re-type the passphrase before saving — operators don't know it is needed
- Risk: live transmission without picture; 2 incidents linked (INC-7781, INC-7790)

## Since when
Works in 5.49.2 (PROD). Broken since 5.50.0 (QUAL, 2026-11-04). First reported 2026-11-12.

---

## For developers

### Probable causes / technical details
| # | Cause | Evidence (`file:line`, commit, log) | Confidence |
|---|-------|-------------------------------------|------------|
| 1 | The modal sends only *changed* fields since 5.50.0; the server treats a missing `passphrase` as `null` and overwrites it | `src/app/shared/tech-req-modal/tech-req-modal.component.ts:212`; commit `e4c1a90` (NEOSAM-8810, in 5.49.2..5.50.0) | verified |
| 2 | Passphrase masked in the form and never loaded into the form value | `src/app/shared/tech-req-modal/tech-req-modal.component.html:58` | inferred |

### Proposed directions (PO, non-binding — the developer decides)
- Server: an absent field means "unchanged", not "null" (partial update for this endpoint)
- Or client: always send the passphrase back with the payload

### Test cases
| # | Scenario | Expected | Level (suggested) |
|---|----------|----------|-------------------|
| TC01 | Edit Description only, save, reopen | Passphrase unchanged | API |
| TC02 | Edit Passphrase, save, reopen | New passphrase saved | API |
| TC03 | Clear Passphrase on purpose, save | Validation error "Passphrase must be at least 10 characters" | unit |