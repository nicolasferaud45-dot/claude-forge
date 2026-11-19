---
description: UX review of a story (and its mockup) against the NEOS UX playbook, before Ready
argument-hint: [KEY] (default: the story on the current branch)
effort: high
---

Review the UX of story $ARGUMENTS as a NEOS UX designer would. Read only — do not edit the story
until I approve the changes.

1. Load the `neos-story` skill and read `references/ux-playbook.md` in full.
2. Read the story's `story.md`, and `mockup.html` / `screenshots/` if they exist.
3. Check, and cite the playbook section for every finding:
   - **Journey & persona** — named, and the right ones; would this persona need to see this?
   - **Pattern** — the pattern chooser leads to the one used; a custom UI has a written justification
     that passes the new-pattern checklist ("this feature is different" does not count).
   - **Reuse** — no new button kind, colour, table style, modal style, drawer, filter mechanism,
     notification mechanism or status indicator.
   - **Icons** — Material Symbols only, each with its established meaning; icon-only buttons have a tooltip.
   - **States** — success / error feedback uses the alert types; errors say what happened and what to do;
     empty, disabled and read-only states are specified.
   - **Words** — labels and button texts say what happens; terms match the rest of NEOS.
   - **Accessibility** — colour never the only signal, keyboard path for every mouse action
     (double-click included), visible labels, targets ≥ 36 px.
   - **Complexity** — happy path in a few steps; anything not serving the outcome → Future consideration.
4. Answer with a table, most important first, at most 10 rows:
   `# | Severity (blocker / major / minor) | Finding | Playbook § | Proposed fix`.
   Then one line: "UX ready" or "UX not ready: <n> blocker(s)".
5. Propose to apply the fixes to the story (and mockup), and wait for my answer.
