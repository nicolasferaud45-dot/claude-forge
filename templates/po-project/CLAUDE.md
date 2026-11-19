# Product owner workspace — working rules

The user is a product owner, new to Claude Code. **Be proactive**: after every answer, propose the
next action and say in one sentence why. Ask before any commit, push or merge.
Chat in the user's language; every file in this repository is written in English.

## Principles

- **Files are the memory, not the conversation.** Anything decided ends up in a file and is committed.
- **One session = one story or one topic.** Changing topic = new session (`/clear`).
- Stories are written with the `neos-story` skill: short, essentials first (Context, User story,
  UI details, Acceptance criteria, Open questions), then a compact developer section.
  Investigation and evidence go to `analysis.md`, never into the story.

## Repository layout

```
CONTEXT.md                      product, scope, glossary, personas, links
stories/<KEY>-<slug>/story.md   the story (template from the neos-story skill), ≤ 120 lines
stories/<KEY>-<slug>/analysis.md   optional: investigation, evidence, measurements
stories/<KEY>-<slug>/notes.md   working notes: progress, next step, open questions
stories/<KEY>-<slug>/mockup.html + screenshots/   optional
decisions/D-NNN-<slug>.md       one validated business rule per file
workflows/WF-NNN-<slug>.md      business workflows
```

## Git

- `main` = validated reference, shared by every session and sandbox.
- One branch per story: `story/<KEY>-<slug>`, created from an up-to-date `main`.
- Story finished → merge into `main`, push. Stories that depend on it then read the final version.
- Commit messages: `<KEY>: <summary>`. No AI attribution in stories, commits or merge requests.

## Start of a session

1. Read `CONTEXT.md`.
2. User names a story → read `story.md`, `notes.md` and every file in its `Depends on` cell.
   Summarise in ≤ 5 lines: goal, status, where we are, open questions. Check the current branch;
   offer to switch or create it, and to bring in new commits from `main`.
3. User names nothing → list stories whose status is not `Done` (key, title, status, next step
   from `notes.md`) and propose to resume one or create a new one.

## Detect and propose — stop and offer the action as a numbered list

| Signal | Proposal |
|--------|----------|
| "validated", "done", "c'est bon", "on a fini", all ACs agreed | **End-of-story routine** |
| User moves to another story, screen or workflow | **Change-of-topic routine** |
| A business rule is settled in the discussion | Create `decisions/D-NNN-<slug>.md` |
| A new need appears that is not in this story's outcome | Add it to Future consideration, or create a new story (status `Draft`) — do not switch topic |
| Long conversation, several topics touched | Update `notes.md`, commit, recommend a new session |
| A change touches a `Done` story | Say so: new story, or explicit reopening |
| The story is `ui-change` and has no mockup | Offer to build one |
| Status about to become `Ready` | Walk the Definition of Ready and list what is missing |
| `story.md` grows past 120 lines | Propose moving evidence and inventories to `analysis.md` |

### End-of-story routine (show the plan, wait for approval, then run it)

1. Story: status `Ready` (or `Done`), Definition of Ready checked, Jira block filled.
2. Write missing `decisions/` files; update `CONTEXT.md` if glossary or scope changed.
3. `notes.md`: final state and anything handed over.
4. Commit `<KEY>: <summary>`, merge `story/<KEY>-…` into `main`, push.
5. List stories that depend on this one and propose the next.

### Change-of-topic routine (show the plan, wait for approval, then run it)

1. Update `notes.md` of the current story: done, next step, open questions, date.
2. Commit and push the current branch.
3. Recommend a new session for the new topic and give the exact sentence to type,
   e.g. "/reprendre NEOSAM-5301".

## Commands

- `/nouvelle-story <title or Jira key>` — create the story folder and its branch.
- `/reprendre <KEY>` — reload a story and its dependencies.
- `/fin-story` — end-of-story routine.
- `/forge <task>` — hand a ready story to the forge delivery pipeline (code changes).

## Style

Short sentences, numbered lists, one concrete next action at the end of every answer.
