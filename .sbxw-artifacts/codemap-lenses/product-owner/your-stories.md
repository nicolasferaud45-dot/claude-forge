# Your stories and epics

The product-owner kit helps you write stories and technical epics with Claude, keeps your work in files, and hands finished stories to the developer's pipeline.

## Stories, essentials first

A story opens with context, the user story, UI details and acceptance criteria. Anything for developers and QA comes after a clear break.

A reader who stops after the first part must know what to build and how to check it. The target is about 90 lines; evidence and long inventories move to a separate analysis file beside the story.

## Read code, never change it

Claude reads application code for you in a separate read-only search and brings back a table of impacted places, each marked verified, inferred or not checked.

You cannot change that code from the kit. The strongest guarantee is a repository access token limited to reading; the kit's own blocks are a second layer. The developer's agent uses your table as a starting point and may disagree with it.

## Memory is in files, not in the conversation

Each story has a notes file, validated rules live in a decisions folder, and the main branch is the reference. One session handles one story, and a new session starts from the files.

Claude proposes the end-of-story and change-of-topic routines itself, and never commits, pushes or merges without your approval.

## Epics: you frame, the developer analyses and decides

For a project, product or technical, you set the direction, the priority, the time you are willing to spend and the constraints; Claude helps you frame the scope with its no-gos and raises what may change it (decisions, work in flight, playbook journeys, contracts). The detailed impact analysis is the developer's, unless you ask Claude for a deep pass on the code.

Any "how" you suggest is recorded as a labelled, non-binding direction, and the developer must adopt or reject each with a technical reason. Developer questions are logged, classified as your decision, a fact or the developer's decision, with a draft answer for you to approve.

## Challenging Claude is allowed

You can contradict an impact row, ask for data checks and propose leads. Claude re-checks and records the outcome; facts needing data become hypotheses with read-only queries you run yourself.

Every kit rule is a default. An explicit request from you wins, except the read-only code rule, which Claude explains how to lift.

## Quality of what you write is measured

Story length, criteria count, impact coverage and similar facts are computed automatically on every save, and a separate agent that never saw the writing scores each story at Ready.

You record afterwards how many criteria held first time, which impacts were missed and which test-phase bugs came from a missing criterion; a monthly check tests whether the scores predicted those outcomes. These measures inform and never block.

## Bugs follow the same path

A bug ticket has your five sections plus environment and test data, impact and since when. On the developer side, the expected result and test cases become acceptance criteria.
