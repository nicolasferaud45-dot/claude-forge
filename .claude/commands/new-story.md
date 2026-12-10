---
description: Create a new NEOS story (folder, story.md from the template, branch)
argument-hint: <title or Jira key>
---

Create a new story for: $ARGUMENTS

1. Load the `neos-story` skill.
2. Key: the Jira key if given, otherwise the next free `US-NNN` under `stories/`.
3. Ask me at most 4 questions, in one go, to fill the essentials: context, persona and goal,
   screen/UI touched, which stories or decisions it depends on — and the detail level (`frame`, `areas`,
   `detailed`: how much analysis I hand to the developer), with your recommendation and why.
4. Create `stories/<KEY>-<slug>/story.md` from the template (status `Draft`) and `notes.md`.
5. Propose to create the branch `story/<KEY>-<slug>` from an up-to-date `main`.
6. End with what is missing for Ready and one next action.
