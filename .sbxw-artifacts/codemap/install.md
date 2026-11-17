# Install

[[install.sh]] copies the agents and the orchestrator into `~/.claude` for a global install, or into `<project>/.claude` for one project.

## Skill or command

The orchestrator is installed as a skill at `skills/forge/SKILL.md`. If that directory is not writable, the same file is installed as the slash command `commands/forge.md` instead.

Both give the same `/forge` usage. The fallback exists because some sandboxes mount `~/.claude/skills` read-only from a shared store.

## No-fable flag

`./install.sh --no-fable [project]` installs architect and judge on Opus at effort xhigh by rewriting their frontmatter with sed. It must be the first argument.

Without the flag, Fable stays in the frontmatter and the runtime fallback in [[models#Fable fallback]] covers unavailability.

## Token guard

A project install writes `.claude/settings.json` with Read deny rules for build output, lockfiles, minified files, source maps and `.env`. It only does this when no settings file exists, and never merges into one.

The deny rules make [[tokens#Quiet output]] enforced rather than advisory, and also keep secrets out of agent context. A global install writes no settings.
