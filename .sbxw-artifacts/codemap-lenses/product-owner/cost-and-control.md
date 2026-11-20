# Cost and control

Spending is steered by routing each role to the cheapest adequate model and by hard caps that stop loops and hand the decision to you.

## Where the money goes

Most cost in a multi-agent run is agents re-reading the same code. The kit counters this with one shared task map written once, short messages that point to files, and review of only what changed.

Long command output stays in files and agents read only the end of it. Lockfiles, build output, minified files and secrets are blocked from reading in installed projects.

## Models, matched to the job

Cheaper models scout, test and review screens; stronger ones analyse, critique, build and review code and security; the top model only designs and judges medium and large work.

You asked for better results even at some extra cost, but not the top model on five-line changes, so small tasks get a lighter judge. Your own session is advised to run on a mid-tier model, since the orchestrator only routes.

## When the top model is unavailable

If the top model is missing from the plan or out of quota, the run says so once and continues on the next one at extra-high effort for the rest of that run.

The cost is independence: design and critique then run on the same model, in separate contexts. The exact error text that triggers this is unverified.

## Caps: the pipeline asks you, it does not retry

Design gets at most 2 revisions, build and test 3, review 3 and judge rework 1. A malformed answer is retried once. After that, you are asked.

If two review rounds raise the same blocking findings, that counts as no progress and escalates at once. A finding the builder rejects twice becomes a decision for the orchestrator, or for you if it is a product question.

## Claims are checked

Before reporting green, the orchestrator reads the real command output instead of trusting an agent's statement.
