# PO kit

The product-owner kit lets a product owner write NEOS stories with Claude and resume them across sessions. It is installed only with `--po` (see [[install#PO flag]]) and is independent of the [[pipeline]]: it writes stories, not code. A ready story can then be handed to `/forge`.

## Story skill

`.claude/skills/neos-story/SKILL.md` writes a story in English, essentials first: Context, User story, UI details and Acceptance criteria, then additional context for developers and QA after a rule.

The order is the PO's requirement: a reader who stops after part 1 must know what to build and how to check it. The template is `.claude/skills/neos-story/story-template.md`.

## Short story, separate analysis

A story targets about 90 lines, and past ~120 Claude suggests moving content to an `analysis.md` beside it, unless the PO wants it in the story.

The PO found earlier stories too heavy: one ran to 700 lines mixing measurements, git archaeology and a migration plan with the requirement. The skill now moves evidence, inventories and long code blocks to the analysis file, keeps acceptance criteria to one line each (Given/When/Then only when the starting state matters), and opens the developer section with the main risk. Two stories at the target length sit in `.claude/skills/neos-story/examples/`. Claude also warns, once, when a story should be split: it is still past ~120 lines, has 10 or more ACs, has ACs that could be accepted separately, or spans several screens or areas; the PO decides.

## Playbooks

Two NEOS playbooks feed the skill, and each one wins on its own ground.

The skill wins on story structure and file locations, the UX playbook on UI patterns for new components, and the story-and-mockup playbook on reproducing existing screen chrome from source tokens.

`.claude/skills/neos-story/references/ux-playbook.md` is a condensed agent version of the HTML playbook in `docs/playbooks/`, which stays the human source of truth. The condensed file exists because the HTML is about 117 KB of markup and live components, far too expensive to load on every story.

## Memory in files

Conversation is disposable and files are the memory: each story has a `notes.md` beside it, `decisions/` holds validated rules, and `main` is the validated reference.

One session handles one story. A story that depends on another lists it in its `Depends on` cell, and a new session reads the final version from `main` instead of carrying an old conversation. The project `CLAUDE.md` from `templates/po-project/CLAUDE.md` makes Claude propose the end-of-story and change-of-topic routines itself, because the user is new to Claude Code. It never commits, pushes or merges without approval.

Every file lives in its ticket's folder (`stories/`, `bugs/`, `epics/`, `decisions/`, `workflows/`), never in `.sbxw-artifacts/`, which keeps tool output only. sbxw installs a user-level Write hook that blocks any new `.md` or `.html` outside `.sbxw-artifacts/` and tells Claude to move it there; Claude obeyed and story files landed in the wrong place. A project cannot turn off a user-level hook, so the project `CLAUDE.md` tells Claude to create the file in place instead, and `scripts/check.sh` fails if that rule disappears.

## Read-only code and hand-off

The product owner reads application code but never changes it; the developer's agent turns the story into code.

Code is cloned under `source/<repo>/`, git-ignored in the PO repository, and `install.sh --po` denies Edit and Write on it (see [[install#PO flag]]). The PO decided this because they cannot review AI-written code, so a merge request from them would make the developer redo the work. The real guarantee is a GitLab token limited to `read_repository`; the deny rules and the `CLAUDE.md` rule are a second layer. Each story records the commit its `file:line` references were read at.

A Ready story is the developer's brief: `/forge <story.md>` keeps its acceptance criteria verbatim as the judge's contract (see [[agents#Roles and tools]]).

## Story detail level

Each story records how much analysis the PO hands to the developer: `frame`, `areas` or `detailed`, chosen at `/new-story` and changeable at any time.

The PO wanted to choose, story by story, whether to go into the code or delegate it. `frame` reads no code and writes no `analysis.md`; `areas` runs one `neos-code-scout` call at medium and names modules and the main risk without `file:line`; `detailed` is the full Impact map below. ACs and test cases do not change with the level. The level sits in the metadata table's `Detail` cell, [[.claude/skills/neos-story/scripts/story_metrics.py]] records it as `detail_level` and flags a `detailed` story without an Impact map, the judge does not mark a `frame` story down for missing code, and `/metrics-review` compares developer questions, first-pass ACs and recette bugs by level, so the PO learns from data how much delegation costs. On the forge side a story without a code survey makes the scout map from scratch.

## Impact map

When code was read, `analysis.md` opens with an Impact map (place, change, AC, confidence). It is the PO's record, never attached to Jira: the developer gets a facts-only code survey.

The map feeds the story critic, the measures (predicted vs found impacts) and resuming a story. Confidence is verified, inferred or NOT checked.

The developer gets `code-survey.md` (template `.claude/skills/neos-story/code-survey-template.md`): what the code does today where the need touches it, similar features, measured data, pitfalls and what was not explored — no change and no AC per row. A developer criticised the Impact map, the PO directions and the suggested test levels for narrowing the solution even when labelled non-binding (anchoring). The survey keeps the saving, the exploration done once, without handing over a solution. The forge scout seeds its context pack from it, diffs the listed files since `Code read at`, explores the *Not explored* items and the gaps, and reports per row whether it still holds. An older story with only an `analysis.md` still works: the scout uses its locations and facts and ignores the *Change* column.

## Story review

`/story-review` is the devil's advocate before Ready: an agent that did not write the ticket looks for what contradicts NEOS scope, decisions, other tickets, itself or the UX playbook.

The agent is `neos-story-critic`. It also checks personas, the glossary and hidden cost.

The PO asked for a check that a story does not contradict NEOS scope or its ergonomics. The previous `/story-review` covered UX only. It ran in the session that wrote the story, so it reviewed its own work, and it loaded the whole playbook into the conversation. `/measure-story` only scored consistency. The critic runs in its own context on Opus at high, gets paths only, cites a source for every finding and returns at most 10 rows. Its questions become the story's next **Qn**, and a finding the PO rejects is logged in `notes.md` so it is not raised again. `/end-story` proposes it when it has not run since the story last changed.

The first version never converged: the PO reached 77 questions on one story, because the critic was told to assume a problem, re-read everything each pass, re-raised settled answers and turned every minor into a question. Evaluator loops need a quality bar and a round budget (Self-Refine, CRITIC; Google's "improves code health, not perfect"), so the bar is now Ready, not perfect. Settled points (answered Qn, rejected findings, dated PO choices, decisions) are not re-raised unless they make the ticket unbuildable. Round 1 covers everything, round 2 only the delta and majors up, round 3 blockers only. Each row goes to a question, a fix to apply (the answer already exists), a side note under `Known uncertainties (non-blocking)`, or a dependency on another ticket. Each question carries a recommended answer. A recommendation that rests on a code fact is checked by `neos-code-scout` before the PO sees it, and the PO can answer "OK" to take them all.

The same playbook reaches the developer side: `install.sh --neos` installs only the playbook (not the PO skills, whose descriptions would load into every developer session), the orchestrator copies it into the run, and `forge-ux` applies it ahead of generic design guidance, so the code is reviewed against the rules the story was written with.

## Epics

The PM frames an epic and the developer analyses it: `neos-epic` writes direction, priority, appetite, constraints, scope with no-gos, the impacts that may change it, and outcome ACs.

The first version, made for a Java 8 to 21 migration, ran a code impact pass of four Opus scouts at high effort and filled an Impact map with `file:line` rows. Moving from PO to product manager, the user found that too detailed: their role is direction, constraints and priority, and the developer (feature lead) does the detailed analysis. The template now follows Shape Up's pitch (appetite as a time budget, no-gos, rabbit holes left to the team) and the epic hypothesis statement (we believe … we will know it when …). The impact radar looks for what changes scope, not code: validated decisions, tickets in flight, `CONTEXT.md` scope, playbook journeys and personas, contracts, and one area-level `neos-code-scout` call at medium as a size signal. The code pass by family survives as a deep impact pass run only when the PM asks. A *Keep the altitude* rule moves detail to directions, questions or notes, once, and [[.claude/skills/neos-story/scripts/story_metrics.py]] counts code-level lines outside the PM's directions so the save hook flags a drift. When the feature lead's plan exceeds the appetite, the PM cuts scope, moves the date or raises the appetite. The epic also carries a *Test focus*: two to five lines saying, at high level, what must be proven before the epic is Done (the journeys behind the ACs, non-regression of *Must not change*, where: TEST, QUAL, which data). The PM asked for it so that testing enters the developer's Definition of Done and estimate rather than being discovered at recette; it names what to prove, never test cases or tools, to keep the altitude. `frame_missing` flags it when empty, and `neos-proposal-check` rates each line `planned`, `partial` or `missing` against the developer's test plan; a missing line means Rework. Framing also widens the solution space. The PM asked to be challenged when their idea of a solution is too narrow (e.g. tuning queries and adding a cache to a slow API, when splitting the API or adding steps might serve the outcome better), to look for features that could be grouped under one concept, and to learn functional impacts before development. So when the PM brings a solution, `neos-epic` restates the need, offers two or three directions tagged optimise, restructure, rethink or generalise, each with what it solves and its functional impacts, and turns the impacts of every kept direction into rows of *Impacts on scope*. The epic invites the developer to propose another approach. The how stays with the developer: `neos-story-critic` flags a solution-shaped problem or one-level directions, `neos-proposal-check` records whether the plan weighed an approach of its own (information, not a Rework reason), and on the developer side `forge-architect` drafts its own options before reading the PO's directions and lists the chosen option's functional impacts, while `forge-critic` challenges a plan too narrow for the outcome. The PM then asked for the challenge to cover every request, not only a solution they bring: a new feature may belong inside an existing one, should merge with another ticket or share one concept, or go against NEOS scope, decisions or the UX playbook. `neos-epic` step 4 and `neos-story` (*Challenge the request*) check this fit once, with sources, and the PM decides; `neos-story-critic` adds a *Fit* row for every ticket. The PM wanted the same guideline handed to developers, so `forge-analyst` writes a *Fit* section in the brief (blocking question when it would change what gets built), `forge-architect` makes extending the named feature one of its options, `forge-critic` asks whether the plan fits the product, and the report lists the fit challenges. The human version of the rule is in the PO/dev handoff epic, *What the PO expects*. `/dev-question` logs each developer question in `questions.md`, classifies it as PM decision, fact or developer decision, and drafts an answer the PM approves.

## Measuring epics

An epic is measured twice: its frame when it is written, and the developer's proposal against that frame.

The PM asked how to tell a good epic from a bad one, and how to judge the developer's answer. The frame is measured like a story: [[.claude/skills/neos-story/scripts/story_metrics.py]] records the frame parts still empty (problem, direction and its signal, no-gos, constraints, impacts on scope) and code-level lines outside the PM's directions, and `/measure-story` scores an epic on its own rubric, with an altitude score for detail left to the developer. `/check-proposal` saves the developer's plan in `proposal.md` and has `neos-proposal-check`, an Opus agent that wrote neither, check it: ACs covered, no-gos and constraints kept, the estimate over the appetite as a ratio, PM directions adopted or rejected with a reason, and the impacts the frame missed. It recommends Go, Rework, Hold or Stop, the four outcomes of the team's governance framework, and the PM's decision is recorded under the round with rationale, conditions and actions. Frame misses go to `impacts_missed`, so `/metrics-review` can check whether the frame scores predict proposal outcomes, as it does for stories and recette.

## PO expertise and directions

The PO knows the data model well and must be able to challenge Claude, test hypotheses with data and propose leads, without the kit getting in the way.

An earlier version banned any solution from PO documents; the PO found that too strict, citing a data-model refactoring where challenging Claude and running queries for it had been decisive. Both skills now share one rule: when the PO contradicts an Impact map row, Claude re-checks and records the outcome; facts that need data become hypotheses with read-only SQL the PO runs, recorded as measured in the analysis; and PO directions sit typically at data model and architecture level, code-level only when the PO asks and then as a hint, always labelled non-binding. On the developer side the analyst copies them into the brief; the architect drafts its own options before reading them, then adopts or rejects each with a technical reason. `scripts/check.sh` guards these invariants.

## Defaults, not a cage

Every PO rule is a default for when the user leaves it to Claude; an explicit request always wins, and the kit must never make Claude less capable than without it.

The PO asked for this after seeing rules such as an automatic `LIMIT` on queries they requested: forge must not become a straitjacket. Both skills and the project `CLAUDE.md` open with the same principle, proposals are made once and dropped if declined, and the only hard limit left is the one the PO chose, read-only `source/`, which Claude explains how to lift when asked. `scripts/check.sh` fails if the principle disappears or restrictive wording such as a hard line limit comes back.

## Measures

PO deliverables are measured on three levels — automatic, an independent judge, and real outcomes — and the measures inform without ever blocking.

The PO asked how to measure the quality of a story or a query. [[.claude/skills/neos-story/scripts/story_metrics.py]] computes the deterministic measures (length, ACs, solution-shaped ACs, Impact map coverage, paths that exist at the `Code read at` commit, commits since, cross-checked hypotheses, corrections logged in `notes.md`, developer questions, ACs changed since the Ready snapshot) and upserts them into the project's `metrics.csv`. A PostToolUse hook, [[.claude/hooks/story-metrics.sh]], runs it whenever a story or analysis is saved and tells Claude only what needs attention, so the automatic layer costs no tokens. `/measure-story` forks a separate Opus agent that never saw the writing conversation to score testability, comprehension, coverage, consistency and UX; `/end-story` runs it at Ready and snapshots the ACs. `/story-outcome` records first-pass ACs, missed impacts and recette bugs from a missing AC, and `/metrics-review` checks monthly whether the judge's scores predict those outcomes. `scripts/check.sh` requires the kit's own examples to pass the measures and the hook to write the journal. `metrics.csv` is committed with git's union merge driver, set in the project's `.gitattributes`, so two story branches never conflict on it; the script folds duplicate rows a union merge can leave.

## Bugs

A bug ticket follows the PO's own five sections plus three the playbook requires before development: environment and test data, impact, and since when.

`/new-bug` writes `bugs/<KEY>-<slug>/bug.md` from the neos-story bug template; the version range in *Since when* lets the code scout list the commits between a good and a bad release. The same measures script handles bugs, and on the developer side forge treats a bug file as a story input: the expected result and test cases become the ACs, and the probable-causes table seeds the scout like a code survey.

## Question numbering

Questions waiting for the PO are always `**Q1**`, `**Q2**`, never items of a numbered list, and keep their number for the whole story in chat, `story.md` and `notes.md`.

The PO found replies mixing a numbered list with Q-labels inside it, then answered "4." and "Q2" in the same message. One scheme per kind of item fixes it: Q-numbers for questions, A, B, C for options, 1, 2, 3 for steps, bullets for everything else. The story template's Open questions use the same labels, and [[.claude/skills/neos-story/scripts/story_metrics.py#is_question]] counts them while ignoring placeholders. `scripts/check.sh` fails if the rule leaves either skill or the project `CLAUDE.md`.

## Light technical story

`/new-story <title> technical` is the fast path for technical work the PO hands over whole: need, requirements and outcome ACs in about 40 lines; the developer owns the analysis, design and code.

The PO asked for it because the full story and the epic both make the PO do a first impact pass. Here the template has no Impact map, no `analysis.md` and no PO directions, and the command does no code search unless asked. Industry practice for technical and enabler stories says the same: state the need with its value, write ACs as pass/fail outcomes, never as a solution, and when no AC can be pass/fail, make it a timeboxed spike. It lives in `stories/` and uses the story kind, so measures, `INDEX.md` and `/forge <story.md>` work unchanged; `scripts/check.sh` caps the template at 45 lines.

It was a separate `/tech-story` command until the PO found the `/` menu too long: it is now a kind of `/new-story`, chosen by a word in the arguments or by a plainly technical title, and asked when unsure. The installer removes the old command files, and a parked `(tech-story)` item is recalled as `/new-story "<title>" technical`. For the same reason the `neos-story` and `neos-epic` skills are `user-invocable: false`: Claude still loads them, but the menu shows only the commands that start or follow the work.

## Delivery check

`/check-delivery` checks a delivered branch against the story's ACs and plans the recette by risk, so the PO spends test time where the change is risky, whether or not the developer used `/forge`.

Risk is computed, not judged: [[.claude/skills/forge/change_risk.py#assess]] scores each changed file from git and the code (size, fan-in, past fixes, churn, migration, security, interface, config, tests touched, and changed-line coverage when a JaCoCo report already exists; it never builds) into low, medium or high with the reasons. The thresholds are defaults to calibrate: `/story-outcome` notes the risk level of the area each recette bug came from. `neos-delivery-check`, an Opus agent that saw no development, maps each AC to the code and a proving test and writes `verification.md`: confidence, per-AC recette (must test or spot check, never skip) and regression by journey with a depth. It reuses the forge judge's *Recette plan* when the developer attaches `verdict.md`; `scripts/check.sh` keeps both formats identical. Test levels and ids: [[po-kit#Automated tests]].

## Automated tests

The QA engineer left the team, so the developer now writes every automated test, Playwright E2E included, and the PO checks they exist.

The team's QA Strategy (a pyramid of unit, integration and E2E tests) was kept where it fits NEOS; its JavaScript tools, folders and CI gates were not.

A test case in a story or bug is a scenario and an expected result, with no level: an earlier suggested-level column was dropped because it steered the developer's choice. The levels (unit with JUnit or Jasmine, API with Bruno, E2E with Playwright in the separate `neos-playwright` repo, manual) and naming are in the UX playbook §9. `forge-architect` picks the lowest level that proves each AC, and never uses E2E to replace a unit test.

`forge-tester` names each test with the ticket key and the TC id. An E2E test whose repository is not in the workspace is reported as `OTHER_REPO`, and the forge report lists it for the developer.

`neos-delivery-check` finds tests by id with `git grep` in the delivered repository and in the E2E repository. It shows the chosen level next to the suggested one. Without CI reports it says the tests were not run, unless the PO pastes a test run.

## Languages and guide

The PO commands exist in French, English and Spanish, but a workspace installs one language only, so the `/` menu stays short and every proposal names a command that exists.

The English command files in `.claude/commands/` are the source; `.claude/i18n/commands.tsv` gives each one a French and a Spanish name, hint and description. `install.sh --lang` (see [[install#Command language]]) writes the localized files and rewrites every `/<id>` mention in the installed kit. Command bodies stay English: they are instructions for Claude, who chats in the user's language. Names avoid Claude Code built-ins, which is why English has `/resume-story`, not `/resume`. Version 9 mixed both languages (`/technical-story` among French names); it is now `/story-technique` in French.

The PO is new to Claude Code and got lost after `/clear`. `.claude/hooks/po-guide.py`, run by the story-metrics SessionStart hook after `INDEX.md` is rebuilt, shows the user (as a `systemMessage`) the stories, bugs and epics not `Done` with the exact resume command for each, and the start commands. It runs on startup, `/clear` and resume, never on compaction. It also gives Claude the command names, the not-Done list and the set-aside list, so a session no longer reads `INDEX.md` to start. `/guide` prints the full guide by step. The project `CLAUDE.md` must name, for each command, the signal on which Claude proposes it, with its arguments filled in. `scripts/check.sh` fails if one is missing, if a language has no name for a command, or if a French install leaks an English name.

## Set-aside reminders

Work found on the way that is out of the current story is set aside, not started. It is one line under `## Future consideration` in the story's `notes.md`, `- [ ] <title> (story|tech-story|bug|epic): <why>`, and the conversation stays on its topic.

The PO wanted these recalled when the current story ends, with the command to continue each one. `/end-story` lists the unchecked items with the command ready to type, and `po-guide.py` shows them in the session guide too. An item is ticked `[x] → <KEY>` once started, and the guide then drops it.

## Technical story or epic

Size separates them: one deliverable in one area, about eight ACs or fewer, is a light technical story; several deliveries, areas or repositories, or a migration, is an epic framed by the PM.

Both leave the solution to the developer.

The PO noticed that the two were told apart only by whether the PO reads the code, so a whole project could end up as a 40-line story. Both skills and the project `CLAUDE.md` now carry the same size rule, and Claude proposes the switch once in either direction.
