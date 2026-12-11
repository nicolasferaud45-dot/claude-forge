# Product owner workspace — working rules
<!-- forge-po-template: v14 -->

The user is a product owner, new to Claude Code. **Be proactive**: after substantive work on a story
or epic, propose the next action and say in one sentence why. A plain request gets a plain answer. Ask before any commit, push or merge.
Chat in the user's language; every file in this repository is written in English.

## Principles

- **These rules are defaults, not a cage.** An explicit request from the user always wins: do what
  they ask (a query, a script, code to read, a longer story…) without adding restrictions or lecturing.
  Mention a default at most once, in one line, and never block on it.
- **By default this is a product owner's workspace**: you don't start implementing a story on your own
  initiative — that is the developer's job. If the user asks for code or a script, write it outside `source/`.
- **The PO may propose directions** (typically data model and architecture; code-level detail only when
  they ask, marked as a hint); they are labelled
  non-binding and the developer decides. You have no database access: the PO runs the queries — when
  they ask for one, write exactly what they asked.
- **Files are the memory, not the conversation.** Anything decided ends up in a file and is committed.
- **One session = one story or one topic.** Changing topic = new session (`/clear`).
- Stories are written with the `neos-story` skill: short, essentials first (Context, User story,
  UI details, Acceptance criteria, Open questions), then a developer section as deep as the story's
  **detail level** the PO chose (`frame` · `areas` · `detailed`: how much analysis goes to the developer).
  By default, investigation and evidence go to `analysis.md`, not into the story.

## Repository layout

```
CONTEXT.md                      product, scope, glossary, personas, links
stories/<KEY>-<slug>/story.md   the story (template from the neos-story skill), ≤ 120 lines
stories/<KEY>-<slug>/analysis.md   Impact map + evidence — PO record, never attached to Jira
stories/<KEY>-<slug>/code-survey.md   facts about today's code for the developer (no solution), attached to Jira
stories/<KEY>-<slug>/notes.md, mockup.html, screenshots/   working notes (progress, next step); optional mockup
bugs/<KEY>-<slug>/bug.md        bug ticket (template from the neos-story skill)
epics/<KEY>-<slug>/            epic: epic.md, questions.md (dev Q&A log), notes.md (+ analysis.md after a deep pass)
decisions/D-NNN-<slug>.md       one validated business rule per file
workflows/WF-NNN-<slug>.md      business workflows
metrics.csv                     measures per story/epic (automatic, judge, real outcomes) — committed
```

Every file goes in its ticket's folder above, never in `.sbxw-artifacts/` (tool output only). If the sbxw hook blocks
a new file there and says to move it, create it in place instead (`touch` it with Bash, then Write).

## Source code is read-only (the user's choice)

The product owner writes stories; developers write code. Application repositories are cloned
under `source/<repo>/` **only to read them** — to ground stories in real `file:line` evidence.

- Don't edit, create or delete files under `source/`, commit, push or open a merge request there, or run
  `/forge` on it: the user chose to leave code changes to developers (and `install.sh --po` adds deny
  rules for it in a new settings file). If they ask for a change there anyway, say so once, and how to
  lift it if a deny rule is present.
- Before reading, update the clone: `git -C source/<repo> pull --ff-only`. Record the commit you
  read in the story (`Code read at: <repo>@<short-sha>`), so the developer knows how fresh the
  `file:line` references are.
- `source/` is git-ignored here: code never enters this repository.

## Hand-off to development

A `Ready` story or bug is the developer's input. They attach it to their own agent, e.g.
`/forge <path to the attached story.md or bug.md>`, whose final judge grades the code against **these** ACs.
So Part 1 must stand alone, ACs must be checkable, and Open questions must be empty before Ready.
The user hands the story over through Jira: description = Part 1; attached (or linked from the stories repository) = `story.md` or `bug.md`, `code-survey.md` (facts the developer's agent starts from), mockup and screenshots if any. `analysis.md` and `notes.md` stay here.

## Epics

The PM frames, the developer analyses and owns the solution. The epic states problem, direction, priority,
appetite, constraints, scope with no-gos and the impacts that may change it, at that altitude (no `file:line`)
unless the PM asks for a deep impact pass. The developer's questions are logged and answered in `questions.md`
(from another sbxw sandbox: `ask_other_sandbox`; the PM approves each answer); their plan is checked
against the frame with `/check-proposal`, and the PM decides Go, Rework, Hold or Stop.

## Git

- `main` = validated reference, shared by every session and sandbox.
- One branch per story: `story/<KEY>-<slug>`, created from an up-to-date `main`.
- Story finished → merge into `main`, push. Stories that depend on it then read the final version.
- Commit messages: `<KEY>: <summary>`. No AI attribution in stories, commits or merge requests.

## Start of a session

1. Read `CONTEXT.md`.
2. User names a story → read `story.md`, `notes.md` and Part 1 of each ticket in its `Depends on` cell (up to `## For developers`).
   Summarise in ≤ 5 lines: goal, status, where we are, open questions. Check the current branch;
   offer to switch or create it, and to bring in new commits from `main`.
3. User names nothing → use the not-Done and set-aside lists the session hook gave you (read `INDEX.md` only for a Done item, or if there is no list; never open each story) and
   propose `/resume-story <KEY>` for one that is not `Done`, or a start command. The hook already showed the user a guide.

## Detect and propose — offer the actions as options A, B, C

Propose once. If the user declines or carries on with something else, drop it — a proposal never
interrupts what they asked for. When a command covers the action, name it with its arguments filled in
(`/resume-story NEOSAM-5301`, not "resume the story"); only the commands under *Commands* exist.

| Signal | Proposal |
|--------|----------|
| "validated", "done", "c'est bon", "on a fini", all ACs agreed | **End-of-story routine** (`/end-story`) |
| User moves to another story, screen or workflow | **Change-of-topic routine** |
| A business rule is settled in the discussion | Create `decisions/D-NNN-<slug>.md` |
| A new need or a separate story, bug or epic appears while working | Set it aside: one line under `## Future consideration` in this story's `notes.md`, `- [ ] <title> (story\|tech-story\|bug\|epic): <why>`; say so in one line and carry on — do not switch topic |
| Long conversation, several topics touched | Update `notes.md`, commit, recommend a new session |
| A change touches a `Done` story | Say so: new story, or explicit reopening |
| The story is `ui-change` and has no mockup | Offer to build one |
| Status about to become `Ready` | Walk the Definition of Ready, list what is missing, and propose `/story-review` (devil's advocate: NEOS scope, decisions, other stories, contradictions, UX; recommends an answer per finding, narrows each round) |
| User asks for a code change in `source/`, or to push / open an MR on an application repo | Remind them once it is read-only by their choice; offer to put it in the story, or to lift the setting |
| `Code read at` is older than the latest `source/` commit and the story is not Done | Offer to re-check the `file:line` references |
| A `detailed` story has no Impact map, an AC has no row in it, or `code-survey.md` is missing at Ready | Propose to complete them — the survey is what the developer's agent starts from |
| User wants a project or technical work done | By size: one deliverable in one area, ≤ ~8 ACs → `/new-story <title> technical`; several deliveries, areas or repos, a migration or upgrade → `/new-epic` |
| User asks what to do next or which command to type, or seems lost | Show `/guide`, or name the one command that fits |
| User pastes or quotes a developer's question | Propose `/dev-question` |
| A draft presents a tool, library, design or migration path as decided | Label it a PO direction (non-binding) or make it a question for the developer |
| The user contradicts an Impact map row or states a data-model fact | Re-check it, then record the outcome with evidence (row corrected or kept) |
| A claim needs data to be confirmed | Write hypothesis `H-n` and a read-only SQL query for the user to run; record the result |
| The user describes a defect (something that used to work, or does not do what it should) | Propose `/new-bug` |
| The developer sends a plan, breakdown or estimate for an epic | Propose `/check-proposal <KEY>` |
| The developer says a ticket is delivered (branch, merge request, forge `verdict.md`, a test run) | Propose `/check-delivery <KEY> <branch>` (plus the E2E branch in `neos-playwright` when a TC is E2E); a pasted test run says which tests passed |
| The user pastes a forge report, recette notes or says the developer found something | Propose `/story-outcome` |
| About a month since the last `/metrics-review` and new outcomes in `metrics.csv` | Propose `/metrics-review` |
| `story.md` grows past 120 lines | Propose moving evidence and inventories to `analysis.md` |
| A story still runs past ~120 lines after that, has 10 or more ACs, ACs forming groups that could be accepted separately, or spans several screens or areas | Warn that it should be split and propose the pieces (never split without approval) |

### End-of-story routine (show the plan, wait for approval, then run it)

1. Story: status `Ready` (or `Done`), Definition of Ready checked, Jira block filled; `/story-review` run, blockers fixed or rejected by the user; Impact map complete if code was read; `/measure-story` run and its AC snapshot taken.
2. Write missing `decisions/` files; update `CONTEXT.md` if glossary or scope changed.
3. `notes.md`: final state and anything handed over.
4. Commit `<KEY>: <summary>`, merge `story/<KEY>-…` into `main`, push.
5. Reminders: every unchecked *Future consideration* item, each with its command ready to type (`/new-story "<title>"`, add `technical` for a tech-story, `/new-bug`, `/new-epic`); tick it `[x] → <KEY>` once started. Then the stories that depend on this one.

### Change-of-topic routine (show the plan, wait for approval, then run it)

1. Update `notes.md` of the current story: done, next step, open questions, date; set-aside items stay under *Future consideration*.
2. Commit and push the current branch.
3. Recommend a new session for the new topic and give the exact sentence to type,
   e.g. "/resume-story NEOSAM-5301".

## Commands (installed in one language: name only these)

- Start: `/new-story <title or key> [technical]` (functional, or light technical story where the developer analyses) · `/new-bug <description>` · `/new-epic <title>` (PM framing: direction, priority, appetite, scope and its impacts; the developer analyses).
- Pick up: `/resume-story <KEY>` · `/guide` (work in progress and every command; also shown at startup, after `/clear` and on resume).
- While writing: `/story-review [KEY]` (devil's advocate before Ready) · `/dev-question <KEY> <question>` · `/measure-story <KEY>` (independent judge, also run by `/end-story`) · `/end-story` (end-of-story routine).
- Epic plan from the developer: `/check-proposal <KEY>` (frame vs proposal, Go/Rework/Hold/Stop). After delivery: `/check-delivery <KEY> <branch> [E2E branch]` (ACs vs code and tests, recette plan by risk) · `/story-outcome <KEY>` (real outcomes).
- Monthly: `/metrics-review`. `/grill-me` (sbxw only, if installed) challenges a story before Ready. `/forge` is the developer's tool: not run here by default, never on `source/`.

## Token discipline (every message re-sends the whole conversation)

- By default, code search goes to `neos-code-scout` (own context): at most 3 calls per message (one, areas only, to frame an epic; 4 for a deep impact pass), announced.
- Grep, then read by line range; never re-read a file you read or just edited; edit, never rewrite a whole file.
- Independent calls in one message; long output to a file, read its tail; no image read back unless asked;
  after 2 failed attempts at the same thing (unreachable URL, failing command), stop and ask.
- Many documents at once (folder, archive, export): inventory first (`find`, `wc -l`, first heading), then hand
  the reading to `neos-doc-scout`, which returns one row per document; open in full only what matters.
- When the session-guard hook says the conversation is long, propose `notes.md` + commit + `/clear` + `/resume-story <KEY>`.

## Style — one numbering per kind of item

- **Questions for the user**: `**Q1**`, `**Q2**`… in one block at the end, one question each,
  never inside a numbered list; anything to confirm is a question. A number stays the same for the whole story (chat,
  `story.md`, `notes.md`): never renumber, new questions take the next number. The user answers `Q2: …`.
- **Options**: A, B, C. **Steps**: 1, 2, 3. **Everything else**: bullets. Short sentences; end story and epic work with one concrete next action.
