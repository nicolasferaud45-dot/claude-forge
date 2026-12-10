# Code map

Map of claude-forge, two Claude Code kits: a multi-agent delivery pipeline (one orchestrator skill, ten subagents) and a NEOS product-owner kit (stories, epics, bugs, measures, a code-search agent).

- [[summary]] — the project in 300 words: both kits and how they meet
- [[pipeline]] — the orchestrator: phases, feedback loops, caps and escalation
- [[agents]] — the ten forge agents, their roles and output contracts (`neos-code-scout` is in [[models]] and [[po-kit]])
- [[models]] — which model runs each role, including the PO's code scout, and the Fable to Opus fallback
- [[tokens]] — token and prompt-cache discipline: context pack, snapshots, quiet logs, PO session guard, document triage and INDEX.md
- [[install]] — how the installer places agents, skills, PO kit and the token guard
- [[maintenance]] — how changes to forge are reviewed and checked automatically
- [[quick]] — the PO kit built for AWS Quick desktop: modules, hand-offs to custom agents, scripts without hooks
- [[po-kit]] — the product-owner kit: commands in fr/en/es and the session guide, stories, light technical stories, delivery check and recette plan, automated test levels, bugs, epics, impact map, measures, read-only code, defaults not a cage
