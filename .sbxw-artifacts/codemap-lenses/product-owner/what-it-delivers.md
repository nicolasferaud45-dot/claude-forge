# What it delivers

One command, `/forge <task>`, takes a task or a ready story through analysis, design, build, test, review and a final verdict, and reports what now works first.

## What you get back

A report that leads with what works, then a score, a table of acceptance criteria, how many fix loops were needed, the models actually used and the remaining risks.

The kit never commits or pushes unless asked, so nothing reaches your repository without a person choosing it.

## Your criteria are the contract

When the input is a story, its acceptance criteria are copied word for word and the final judge grades the result against them, not against the developer agent's own idea of done.

The agent that writes the tests works from the criteria, not from the code, so a test cannot simply confirm what was built. Technical criteria may be added, but yours are never rewritten.

## Independent checks before you see it

Separate reviewers look at code quality, security and, when there is a screen, UX. Each finding must name a place and a concrete failure, so reviews stay short and actionable.

A final judge who saw none of the earlier discussion decides ship or not. Shipping needs every criterion met, checks passing, no open serious finding and no score under 3 out of 5.

## Work is sized first

Small tasks skip analysis and design; medium and large ones get design options, an adversarial critique of the plan and, for large ones, mandatory security review.

You are shown the chosen design and its risks before building starts, unless the task is small or you asked for it to run unattended.

## It learns, a little

The judge records one to three lessons per run in a short shared file that the next run reads first. This is the only memory between runs, and it is kept small on purpose.

## Questions come to you early

Open questions in a story are raised before any agent starts. Blocking questions from analysis come to you together, in one prompt, not one at a time.
