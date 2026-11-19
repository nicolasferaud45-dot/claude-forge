# Code map

Map of claude-forge, a multi-agent delivery pipeline for Claude Code driven by one orchestrator skill and ten subagents.

- [[summary]] — the project in 300 words
- [[pipeline]] — the orchestrator: phases, feedback loops, caps and escalation
- [[agents]] — the ten forge agents, their roles and output contracts
- [[models]] — which model runs each role, and the Fable to Opus fallback
- [[tokens]] — token and prompt-cache discipline: context pack, snapshots, quiet logs
- [[install]] — how the installer places agents, the skill and the token guard
- [[maintenance]] — how changes to forge are reviewed and checked automatically
- [[po-kit]] — the product-owner kit: NEOS story skill, story commands and file-based memory
