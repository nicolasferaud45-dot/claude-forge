# Models

Each role runs on the cheapest model that does it well, set by the `model:` and `effort:` frontmatter of each agent file. Fable is reserved for the two roles where depth pays most.

## Routing

Haiku scouts, Sonnet tests and reviews UX, Opus analyses, critiques, builds and reviews code and security, Fable designs and judges.

Tester and UX run at effort medium, scout at low, the rest at high. The critic runs on a different model than the architect so the critique is an independent look. The orchestrator only routes, so the README advises running `/forge` from an Opus or Sonnet main session.

## Fable fallback

Fable may be missing from the user's plan or out of quota, so every Fable role can fall back to Opus 5.5 at effort xhigh. The fallback is decided once per run and always reported.

The orchestrator starts with `fable_ok` true unless `--no-fable` is passed, and records it in `models.txt`. When a Fable call fails on availability, quota or rate limits, it sets `fable_ok` false, tells the user, and re-runs the call with the Agent tool's `model: "opus"` and `effort: "xhigh"` overrides. It does not try Fable again during that run. Installing with `--no-fable` rewrites the frontmatter instead (see [[install]]).

Unverified: the exact error text Claude Code returns for an unavailable model, and whether subagent `effort:` frontmatter is honoured. The runtime fallback passes effort on the call, so it does not depend on the second.

With the fallback on, the critic and the architect both run on Opus. They still have separate contexts, but the second-model independence is lost.
