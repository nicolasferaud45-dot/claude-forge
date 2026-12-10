# Models

Each role runs on the model and effort that pay for themselves at the task's size: the orchestrator passes both on every Agent call, and the frontmatter is only the default.

## Routing

Haiku scouts, Sonnet tests and reviews UX, Opus analyses, critiques, builds and reviews code and security, Fable designs and judges M and L work.

The size table in the forge skill spends more where quality is the product and less on small or mechanical work: builder and critic go to xhigh on M and L, security to xhigh when it runs on M and L, while an S task gets a Sonnet reviewer and an Opus judge, and the analyst drops to Sonnet when a story already supplies the ACs. The PO asked for better results even at some extra cost, but not for Fable on five-line changes. The critic runs on a different model than the architect so the critique is an independent look. The orchestrator only routes, so the README advises running `/forge` from an Opus or Sonnet main session.

## Fable fallback

Fable may be missing from the user's plan or out of quota, so every Fable role can fall back to Opus 5.5 at effort xhigh. The fallback is decided once per run and always reported.

The orchestrator starts with `fable_ok` true unless `--no-fable` is passed, and records it in `models.txt`. When a Fable call fails on availability, quota or rate limits, it sets `fable_ok` false, tells the user, and re-runs the call with the Agent tool's `model: "opus"` and `effort: "xhigh"` overrides. It does not try Fable again during that run. Installing with `--no-fable` rewrites the frontmatter instead (see [[install]]).

Unverified: the exact error text Claude Code returns for an unavailable model. Verified in the Claude Code docs: subagent `effort:` is honoured, and an Agent call can override `model` (alias only) and `effort`.

With the fallback on, the critic and the architect both run on Opus. They still have separate contexts, but the second-model independence is lost.

## PO side

The PO's main session runs on Opus; the kit keeps it for judgment and moves code search out of it.

`neos-proposal-check` runs on Opus at high: it checks a developer's epic plan against the PM's frame, and a wrong Go commits a budget. `neos-delivery-check` runs on Opus at high: a missed untested AC costs a production bug. `neos-doc-scout` triages a batch of documents on Sonnet at medium: sorting documents by relevance needs no Opus recall, and its rows say which to open in full. `neos-code-scout` searches read-only code in its own context and returns Impact map rows, so the PO's conversation keeps conclusions rather than Java files. It runs on Opus, at medium for a story and for the area-level call that frames an epic, and high for a deep epic impact pass the PM asks for: the PO's goal is that the developer misses no impact, and indirect impacts are where a smaller model falls short. The search volume is small next to a forge run. `neos-story` raises the turn's effort to high and `neos-epic` to high through skill frontmatter, which applies to the current turn only. `neos-story-critic` runs on Opus at high: it must catch a contradiction the author missed. No main-session command switches model, because the prompt cache is per model (see [[tokens#Model switch]]).
