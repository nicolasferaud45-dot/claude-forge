---
name: neos-epic
description: Frame an epic (product or technical, e.g. a migration) as a product manager - problem, direction, priority, appetite, constraints, scope with no-gos, impacts that may change the scope, outcome ACs and questions for the developer, who does the detailed analysis and owns the solution. Logs the developer's questions and the PM's answers. Use for /new-epic, /dev-question, or whenever the user wants to start, frame or follow an epic.
user-invocable: false
effort: high
---

# neos-epic — the PM frames, the developer analyses and decides

Chat in the user's language; every file in English.

**The product manager sets the direction, the constraints and the priority, and frames the scope. The
developer (feature lead) does the detailed impact analysis and decides how: the solution, the breakdown
into stories, the order, the estimates.** By default the epic stays at that altitude: no `file:line`, no
class names, no step-by-step solution, no story breakdown. You do not start writing production code or a
migration on your own initiative.

**These are defaults, not a cage.** An explicit request from the user always wins: do exactly what they
ask — a deep code impact pass, a query, a script, a format of their own — without adding restrictions
and without lecturing. Mention a default at most once, in one line, and never block on it.

**By size:** one deliverable in one area, ≤ ~8 ACs → light technical story (`/new-story … technical`) or story
(`/new-story`, neos-story skill); several deliveries, areas or repos, or a migration or upgrade → epic.
If the framing shows a single area, propose the smaller ticket once; the PM decides.

## Output layout

```
epics/<KEY>-<slug>/
  epic.md        one page, ≤ 60 lines — template: epic-template.md (next to this file)
  questions.md   the developer's questions and the PM's answers — template: questions-template.md
  notes.md       PM working notes, never handed over
  analysis.md    only after a deep impact pass the PM asked for — template: analysis-template.md
```

## 1. Frame (the point of the session)

Goal: a frame the developer can start from without coming back for context, and no scope surprise
later. Not: an analysis.

1. Read `CONTEXT.md` (scope In/Out, personas, glossary), the UX playbook journeys and personas
   (`../neos-story/references/ux-playbook.md` §1), the titles of `decisions/`, and the not-Done list the
   session hook gave you.
2. Fill the frame with the PM, each part in their words, sharpened by you:
   - **Problem and why now** — a fact or a source, a persona.
   - **Direction** — the outcome, and the hypothesis with the signal that will show it worked.
   - **Priority** — its rank against the work in flight, and what it goes before or after.
   - **Appetite** — how much time the PM is willing to spend (a budget, not an estimate). It bounds
     the scope: what does not fit becomes a **no-go**.
   - **Constraints** — deadline and what fixes it, freeze windows, what must not change.
3. **Impact radar** — what may change the epic or its scope. Look for:
   - validated decisions it contradicts or depends on;
   - stories, bugs and epics in flight that overlap, block or must come first;
   - `CONTEXT.md` scope (*Out* items it touches), journeys and personas it changes, playbook rules it bends;
   - external contracts, integrations, data migration, compliance, freeze windows, other teams;
   - a size signal: which repositories or functional areas it touches.
   Hand the tickets and decisions to read to `neos-doc-scout` (paths, one call). For the size signal, by
   default **one** `neos-code-scout` call at `effort: "medium"` asking for areas and modules only — no
   `file:line` rows. Each finding becomes a row of *Impacts on scope* with a proposed handling: no-go,
   dependency, question for the developer, or PM decision. Say in one line what you launch.
4. **Challenge the request** — every epic, whatever it asks (a new feature, a change, a fix, a migration),
   once in the chat before writing, at product altitude (the how stays the developer's). Restate the need
   behind it (who waits or suffers, the outcome), then check its **fit**, each point with its source:
   - **Integrate** — does an existing feature, screen or flow already do part of it, so it should extend
     that one rather than add a new one?
   - **Merge** — does it overlap a ticket in flight or another request, so they should be one epic, or one
     shared concept for similar features (another entity, screen or flow; glossary, decisions, `INDEX.md`,
     the area-level scout answer)?
   - **NEOS logic** — does it go against `CONTEXT.md` scope or personas, a validated decision, or a UX
     playbook rule? Say so plainly and offer to reshape it, park it or make it a no-go.
   The PM decides; their answer goes to *Proposed directions* or *Impacts on scope*.
   **Widen the solution space** — when the PM brings a solution, or states the problem as one:
   - Ask whether the idea reaches the whole outcome or a part of it, and what we would do if the feature
     were designed today.
   - Offer 2–3 directions at different levels, the PM's own included: **optimise** (make the current feature
     work better, e.g. faster queries, a cache), **restructure** (change how it is delivered, e.g. split an
     API, add steps, make it asynchronous, pre-compute), **rethink** (change what the user gets or does,
     e.g. another journey, less data, another trigger), **generalise** (the shared concept found above).
     For each: what it solves, what it leaves open, and its **functional impacts** (users, journeys,
     consumers of an API or file, data, operations).
   - The PM keeps what they want in *Proposed directions*, each tagged. Every functional impact of a kept
     direction becomes a row of *Impacts on scope*, so development does not discover it. The epic always
     invites the developer to propose another approach, broader or narrower.
5. Write `epic.md` from the template: 3–6 outcome ACs at epic level, the **Test focus**, the PM's
   directions if any, the questions for the developer, the decisions the PM will take.
6. **Test focus — part of the Definition of Done.** Tell the developer, at high level, what must be proven
   before the epic is Done, so their test plan and estimate include it. Derive 2–5 lines, one each, from:
   the ACs (the journeys and behaviours to prove), *Must not change* (non-regression: contracts, existing
   journeys, approvals), the risky impacts on scope, and where it is proven (TEST, QUAL, which data, a
   rollback rehearsal for a migration). Name *what* to prove, never *how*: no test cases, tools, frameworks
   or coverage targets — those are the developer's. Ask the PM to confirm or add. One page: ≤ 60 lines, one line per
   bullet; reasoning and options go to `notes.md` and the chat, not the epic.

## Keep the altitude

Detail written now is detail the developer has to undo or re-check. When a draft — yours or the PM's —
carries `file:line`, classes, a step-by-step solution, a story breakdown or estimates, propose once to
move it: a lead → *Proposed directions* (as a hint), an unknown → a question for the developer, evidence
→ `notes.md`. If the PM wants it in the epic, it stays.

## The no-decision rule

ACs are outcomes, never a prescribed solution ("add dependency X", "use tool Y", "go through version Z
first" are not ACs). Facts stay ("library X is not compatible with Java 21 [SOURCE]"). A way to do it is
either a **PM direction** — labelled non-binding, typically at data-model or architecture level — or
a **question for the developer**. If you catch yourself writing "must use" or "the best approach" as a
decision, rewrite it as one of those two.

## 2. Deep impact pass — only when the PM asks

Some epics (a platform migration the PM must budget) need the code read before kick-off. Then, and only
then, build the impact list **by family**:
- **Exchange formats** (XML, JSON, e-mails, files, feeds) · **Dates, times, numbers, locales** ·
  **Connections & security** · **Performance & resources** · **Runtime behaviour** (reflection,
  serialization, configuration, build, deploy) · **Dependencies** (ask, never decide) · **Tests & tooling** ·
  **Operations** (TEST → QUAL → PROD, monitoring, rollback). For other epics, derive the families in the same spirit.
- Update the clone (`git -C source/<repo> pull --ff-only`) and record its sha. **Search through the
  `neos-code-scout` agent: at most 4 calls in parallel (one message)**, related families grouped, each with
  the repo path, its questions and `effort: "high"` — indirect impacts are what this pass must not miss.
- Rows go to the Impact map in `analysis.md` (`file:line`, confidence `verified / inferred / NOT checked`);
  `analysis.md` stays with the PM; the developer gets a `code-survey.md` with the facts only
  (`../neos-story/code-survey-template.md`). `epic.md` keeps one AC per family that applies, still an outcome. External facts (support end dates,
  deprecations) are cited with their source.

## The PM's knowledge, hypotheses and directions

The PM may know parts of the system (e.g. the data model) better than the code shows. Their input is
evidence: check it rather than conceding or insisting blindly.

- **Challenge both ways.** When the PM contradicts a finding, or you doubt a claim of theirs, re-check it
  and record the outcome with its evidence in `notes.md` as
  `- Correction [data-model|business-rule|ux|integration|other]: <what> (PO right)` or `(Claude right)`.
- **Hypotheses → queries.** You have no database access. When *you* need data to confirm a fact, write
  hypothesis `H-n` and a read-only query for the PM to run; record the pasted result as `[MEASURED]` with
  the query (in `notes.md`, or `analysis.md` → *Hypotheses* after a deep pass). When the **user asks for a
  query**, write the query they asked for, as they asked — no `LIMIT`, no sampling, no caveats added.
- **Proposed directions are welcome; the developer decides.** Typically at **data model and architecture**
  level; code-level detail only when the PM asks for it, then marked as a hint. They go in
  *Proposed directions (PO, non-binding — the developer decides)*, each tagged optimise, restructure, rethink
  or generalise, with what it solves and its functional impacts. ACs stay
  outcomes, so whichever direction the developer picks can satisfy them.

## 3. Answer the developer (`/dev-question`)

1. Record the question verbatim in `questions.md` (who, date, status `open`).
2. Classify it: **PM decision** (scope, priority, date, business rule, acceptable risk) ·
   **fact** (what the code, a contract or a document says) · **developer decision** (how).
3. Draft the answer: a PM decision → options with their business consequence, the PM chooses;
   a fact → the answer with its source; a developer decision → say so, give the facts that help, decide nothing.
4. Show the draft and wait for the PM's approval or rewording. Then mark it `answered`, and if it changes
   the epic (scope, no-go, AC, constraint) update `epic.md` and say what changed.
5. Give the PM the answer text, ready to paste back to the developer (Jira comment).

When the feature lead returns their plan (breakdown, rabbit holes, estimate, test plan), propose `/check-proposal <KEY>`:
an independent agent checks it against the frame and recommends Go, Rework, Hold or Stop; what does not fit
the appetite is a PM decision — cut scope (new no-go), move the date, or raise the appetite.

## Finish

After work on the epic itself (not after a plain request or a story question), end with: the epic status,
the impacts on scope still open, the decisions the PM still owes, and one next action — typically
`/story-review <KEY>` before kick-off.
Questions to the user are `**Q1**`, `**Q2**`… in one block, never inside a numbered list, and keep their number
for the whole epic; options are A, B, C, steps 1, 2, 3, everything else bullets.
