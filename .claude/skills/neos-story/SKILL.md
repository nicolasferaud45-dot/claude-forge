---
name: neos-story
description: Write or update a NEOS user story (and optionally its HTML mockup) in English, essentials first - Context, user story, UI details, acceptance criteria - then additional context for developers and QA. Use when the user asks to write, refine, review or finish a NEOS story, ticket, US, mockup or acceptance criteria.
---

# neos-story — write a NEOS story

Chat with the user in their language. **Every file you write is in English.**

## Read first (only what you need)

1. `references/ux-playbook.md` (next to this file) — journeys, labels, personas, UI patterns A–I,
   scope rules, Ready/Done. Always.
2. `references/story-and-mockup-playbook.md` — read §1 and §5 for every story; §2–§4 only when
   building a mockup or reading NEOS Web source.
3. The project's `CONTEXT.md`, the story's existing files, and every file listed in its
   `Depends on` cell.
4. Any ticket export, screenshots or comments the user gives you.

When the two playbooks differ, this skill wins on **story structure and file locations**; the UX
playbook wins on **UI patterns for new components**; the story-and-mockup playbook wins on
**reproducing existing screen chrome** (tokens read from the app source).

## Output layout

```
stories/<KEY>-<short-slug>/
  story.md          the story — template: story-template.md (next to this file)
  mockup.html       optional, self-contained (playbook §4)
  screenshots/      mockup-NN-<state>.png
  notes.md          working notes: progress, open questions, next step (never pasted to Jira)
```

`<KEY>` is the Jira key (`NEOSAM-5216`). Without one, use the next free `US-NNN`.

## Story structure — essentials first

A reader who stops after Part 1 must understand **what** to build and **how to check it**.

**Part 1 — Essentials** (in this order, nothing before them except the one-line metadata table):
1. **Context** — today, the problem, why now. 3–6 lines.
2. **User story** — As a <persona from the UX playbook> / I want to / So that.
3. **UI details** — UI pattern (A–I or justified custom), screen and how to reach it,
   element → spec table, screenshot table. "No UI change" if there is none.
4. **Acceptance criteria** — numbered `AC-n`, Gherkin, blockquoted, one behaviour each,
   user-observable, no implementation detail.

**Part 2 — Additional context** (after a horizontal rule): scope in/out, journey & user flow,
behaviour rules (every reviewer question answered), ruled-out ACs with reason, scenarios,
test cases `TCnn`, technical notes with `file:line` evidence and the main cost driver, custom UI
justification, future consideration, QA handover, Definition of Done, Jira block.

Leave a Part 2 section out only when it truly does not apply; never pad it.

## Quality rules

- **One behaviour per AC.** "and also" → split.
- **Run the AC checklist** (story-and-mockup playbook §5): nominal · disabled/unavailable ·
  replaces vs combines · empty result · undo/clear/restore · multi-tab · auto-refresh ·
  persistence (preset must usually **not** change) · labels & column order.
- **Reuse before invent.** Check the pattern chooser before describing any UI. Any new button,
  table, modal, status, notification or edit model triggers the new-pattern checklist.
- **Scope discipline.** Ideas that do not serve the outcome go to Future consideration.
- **Mine every comment** into Behaviour rules. Keep ruled-out ACs visible with the reason.
- **Technical notes are evidence**, not design: `file:line` + one sentence.
- **No AI attribution** in the story, mockup, commits or merge requests.
- Before calling the story Ready, walk the Definition of Ready in the UX playbook and list
  what is missing.

## Mockup (only when asked or when the story is `ui-change` and the user agrees)

Follow story-and-mockup playbook §4: one self-contained HTML file, inline SVG icons, tokens
commented with their source file, harness bar with one scenario per visible AC, purple `NEW —`
callouts behind an annotations toggle, real interactivity for the story's flow. Verify it in a
browser and assert one value per checkable AC; regenerate screenshots after every edit.
Paths in the playbook (`/workspace/tmp/doc/`) are replaced by the story folder above.

## Finish

End every turn with: the story status, what is still missing for Ready (if anything), and one
proposed next action. Update `notes.md` whenever something is decided or left open.
