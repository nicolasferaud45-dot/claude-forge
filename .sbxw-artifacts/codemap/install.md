# Install

[[install.sh]] copies the agents and the orchestrator into `~/.claude` for a global install, or into `<project>/.claude` for one project.

## Skill or command

The orchestrator is installed as a skill at `skills/forge/SKILL.md`. If that directory is not writable, the same file is installed as the slash command `commands/forge.md` instead.

Both give the same `/forge` usage. The fallback exists because some sandboxes mount `~/.claude/skills` read-only from a shared store.

## No-fable flag

`./install.sh --no-fable [project]` installs architect and judge on Opus at effort xhigh by rewriting their frontmatter with sed.

Without the flag, Fable stays in the frontmatter and the runtime fallback in [[models#Fable fallback]] covers unavailability.

## PO flag

`--neos` installs only the NEOS UX playbook, at `.claude/forge/ux-playbook.md`, for developers; `--po` implies it and adds the [[po-kit]] skills, the `neos-code-scout` agent and the commands for stories, epics and UX review.

On a project install it adds `CLAUDE.md`, `CONTEXT.md` and empty `stories/`, `decisions/` and `workflows/` folders, never overwriting a file that exists.

It also adds `source/` to the project's `.gitignore` and, in a newly written settings file, denies Edit and Write under `source/`: application code is read-only for the product owner.

The project template carries a version marker on its second line. When a project's `CLAUDE.md` lacks the current marker, the installer warns that it is from an older kit version and gives the sentence to ask Claude for a merge, because the skills are updated on re-install but the project file never is.

Flags can come in any order. When skills are read-only, the skill becomes a command and its supporting files go to `.claude/neos-story/`, outside `commands/`, because every markdown file there would become a command. Its relative paths are rewritten to absolute ones.

## Token guard

A project install writes `.claude/settings.json` with Read deny rules for build output, lockfiles, minified files, source maps and `.env`. It only writes the file when none exists.

With `--po` and an existing file it adds, never removes, the `source/` deny rules, the measures hook (on save and at SessionStart, for `INDEX.md`) and the session guard (see [[tokens#Session guard]]) through a small JSON merge, because PO projects installed earlier would otherwise never get them.

The deny rules make [[tokens#Quiet output]] enforced rather than advisory, and also keep secrets out of agent context. A global install writes no settings.

## Command language

`--lang fr|en|es` picks the language of the PO commands. Without it the installer reuses `.claude/forge/lang` from the previous install, asks when run in a terminal, and defaults to French.

The installer also writes `.claude/forge/commands.tsv`, the installed names that the guide (see [[po-kit#Languages and guide]]) reads. When the language changes, it removes the other languages' commands, but only files the kit wrote: those with a `forge-po-command` marker, or version 9 commands recognised by their content. A user's own command with the same name is left alone.
