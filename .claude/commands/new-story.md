---
description: Create a new NEOS story - functional (folder, story.md from the template, branch) or light technical (need, requirements and ACs only; the developer owns the analysis and the solution)
argument-hint: <title or Jira key> [technical]
---

Create a new story for: $ARGUMENTS

1. **Kind.** Light technical story if I say so ("technical", "tech", "technique"…) or if the title is plainly
   technical work with no user-facing change (upgrade, migration, refactoring, performance, logs,
   dependency). Otherwise a functional story. When unsure, ask it as the first of the questions below.
   Technical work with several deliveries, areas or repos, or a migration or upgrade of NEOS as a whole,
   is an epic: propose `/new-epic` once; I decide.
2. Load the `neos-story` skill: for a technical story, its section "Light technical story" and
   `technical-story-template.md` only (not the UX playbook or the examples). Defaults: my explicit requests win.
3. Key: the Jira key if given, otherwise the next free `US-NNN` under `stories/`.
4. Ask me, in one go, at most 4 questions, only for what I have not given:
   - functional: context, persona and goal, screen/UI touched, which stories or decisions it depends on —
     and the detail level (`frame`, `areas`, `detailed`: how much analysis I hand to the developer), with
     your recommendation and why;
   - technical (always the `frame` level): the need and why now (with a number if possible), constraints
     that must hold, how we will know it is done.
5. Create `stories/<KEY>-<slug>/story.md` from the template (status `Draft`) and `notes.md`.
   Technical: target ≤ 40 lines, and no code search (the developer's analysis covers it). If I ask for it,
   use `neos-code-scout` once and keep its result in `notes.md`, not in the story. Check the ACs: pass/fail,
   measurable, outcomes not solutions; if none can be pass/fail, propose a timeboxed spike instead.
6. Propose to create the branch `story/<KEY>-<slug>` from an up-to-date `main`.
7. End with what is missing for Ready, as **Q1**, **Q2**…, and one next action.
