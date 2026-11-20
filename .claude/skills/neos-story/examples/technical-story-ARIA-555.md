# ARIA-555 — Replace the TechnicalBase ↔ TechnicalAudio junction table with a direct foreign key

| Status | Journey | Labels | Analysis | Execution |
|--------|---------|--------|----------|-----------|
| Ready | — (technical) | backend-logic | analysis.md (not included: the original 700-line story, moved as is) | [transition plan](ARIA-555-transition-plan.md) · [gates](ARIA-555-gates.md) |

## Context

An audio channel belongs to exactly one technical base, yet NEOS stores that link in a separate
junction table. Every audio costs **4 rows** (2 live, 2 audit) where 2 would do: 147 M rows today,
~575 k extra audit rows per month. The junction table was never a design choice — it is a JPA
default from 2015. This story moves the link onto `TechnicalAudio` and drops the junction tables,
online, with no API change.

## User story

**As the** NEOS platform team
**I want** an audio to point directly to its technical base
**So that** each new audio writes 2 rows instead of 4 and ~76 M redundant rows are removed

## UI details

No UI change. One accepted side effect: in the transmission **history** screen, revisions older
than release R1 show an empty audio list. Revisions from R1 onward are correct.

## Acceptance criteria

- **AC-1** No membership table remains, live or audit: neither `TechnicalBaseTechnicalAudio_AUD` nor any
  replacement middle audit table exists after the change.
- **AC-2** Every existing audio still belongs to the same technical base after the change — a reconciliation
  against today's data shows 0 mismatches.
- **AC-3** A new audio writes 1 live row and 1 audit row.
- **AC-4** Every audio flow (template, path change, D2F, participation, schedule booking, external API,
  manual edit) gives the same audio list before and after.
- **AC-5** External payloads are byte-identical: ENET/BBS, Elasticsearch, REST v2, synopsis e-mail.
- **AC-6** Cloning an audio does not copy its parent — proven by a test.
- **AC-7** The history screen shows audio differences for revisions from R1 onward.
- **AC-8** `TechnicalBaseTechnicalAudio` and its `_AUD` table are dropped; 0 s of service interruption overall.

## Decisions to sign off

1. **51.5 M rows of membership history are deleted at R4, irreversibly.** Low value (an audio never
   changes base), but a real loss.
2. **Pre-R1 audit revisions show an empty audio list** — accepted, not backfilled.

---

## For developers

**⚠️ Measured constraint (AC-1, AC-3):** a child-side foreign key alone saves **zero** audit rows — Envers
recreates a middle audit table (measured 42 vs 42 vs 24 audit rows — analysis §2.1).

### Proposed directions (PO, non-binding — the developer decides)

The audio holds the foreign key to its
technical base, with a bidirectional association so no middle audit table is generated (measured: 24 audit
rows vs 42). Online migration in dual-write steps (rollout below).

**⚠️ Most likely bug: Dozer deep copy.** Both `TechnicalAudioMapping` classes wildcard-map new
fields. Add `.exclude("technicalBase")` to both, and prove it with gate G-5 as the **first task**.

- **Payload and audit diff unchanged (AC-5, AC-7):** the new parent reference must stay out of the JSON
  payload and the audit diff — existing pattern: `TechnicalRequirement.java:40`.
- **Set the back-reference** in the 4 adders: `addAudios` `TechnicalBase.java:190`, `setAudios` `:139`,
  `addAudio` ×2 `TechnicalRequirement.java:141`, `:145`. Removers need nothing (`orphanRemoval` deletes).
- **Only direct persist:** `TransmissionApplyTemplateServiceImpl.java:381-383` is the only direct persist — it
  goes through `addAudios`, keep it that way.
- **No consumer reads the tables**: every read goes through `TechnicalBase.getAudios()`
  (13 consumers checked — analysis §5).

### Rollout — PO direction, non-binding (details: transition plan; the developer decides)

| Step | What | Reversible |
|------|------|-----------|
| R0 | Add nullable column + index; delete the 32 known orphans | ✅ |
| R1 | Dual-write release (junction + FK), Dozer excludes, back-reference in adders | ✅ |
| R1b–c | Backfill 24.3 M rows out-of-band (30–90 min, paced); soak until drift = 0 | ✅ |
| R2 | *(optional)* FK constraint / `NOT NULL` after a full orphan sweep | ✅ |
| R3 | Switch reads to the new link | ✅ |
| R4 | Drop both junction tables, ≥ 2 weeks after R3 | 🔴 no |
| R5 | Remove dual-write code (ticket raised with R1) | ✅ |

### Test plan

Capture the audio list per flow before and after (count, type, name, description, position, order),
plus edge cases (no audio, duplicate positions, base deletion) and the reconciliation queries —
analysis §8.

### Out of scope

API/DTO/XSD changes · audit scope changes · persisting audio order · purging other audit tables ·
the `TRANS_PARAM` model · deduplicating the two `TechnicalAudioMapping` classes.
