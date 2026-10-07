---
description: "One-time setup of the agent layer in a new or existing repository — fill every placeholder from the repo itself"
argument-hint: "[project name]"
---

# Init project: $ARGUMENTS

Run once, right after creating a repo from the boilerplate or copying the agent layer into an existing repo.
Goal: zero `{{...}}` placeholders, every value grounded in the actual repository, no template leftovers.

Rules for this workflow:

- Read first, ask second. Never ask for something the repository already answers.
- Never invent values. If something cannot be detected and I do not answer, remove the line instead of guessing.
- Never overwrite existing project files (README, CODEOWNERS, PR template, CI) without showing me the change first.

## 1. Detect what the repository already tells you

Inspect the repo and record each finding with the file it came from.

**Mode**

- **New project**: no application code yet (only boilerplate files).
- **Existing project**: application code, history, or build files already exist.

**Stack and versions**

- Language and version from `go.mod`, `package.json`, `pyproject.toml`, `pom.xml`, `build.gradle`, `.tool-versions`, etc.
- Frameworks and libraries in use (router, DB library, migration tool, logger, test tooling), from dependency files and imports.

**Task runner and commands**

- Task runner: `Makefile`, `justfile`, `Taskfile.yml`, `package.json` scripts, etc.
- List the existing targets/scripts. Map them to the Commands table rows: run locally, test all, test subset, lint/format, generate, new migration.
- A row with no matching target stays empty and is reported; do not invent targets.

**Layout**

- Source root and area folders (e.g. `internal/*`, `src/modules/*`), shared/infrastructure folder, migrations folder.
- Main branch (`git symbolic-ref refs/remotes/origin/HEAD` or the current default), branch naming and commit style from recent history (`git log --oneline -n 30`).
- Ticket key prefix from branch names or commit messages, if present.

**Existing conventions**

- Existing agent/instruction files (`CLAUDE.md`, `.cursorrules`, `.github/copilot-instructions.md`, `CONTRIBUTING.md`, docs). Note rules worth moving into `AGENTS.md` or `.agent/stack/<stack>.md`.
- Existing `README.md`, `CODEOWNERS`, PR template, CI workflows.

## 2. Ask only for the rest

Show me a short summary of what you detected (with sources), then ask in ONE message for what is still missing. Offer detected values or defaults in brackets:

- Project name, purpose (1–2 sentences), main consumers
- Anything detected with low confidence (ask me to confirm)
- Stack specifics still missing from `.agent/stack/<stack>.md`
- Owners/teams for CODEOWNERS
- Reference area [the area with the cleanest, most typical structure, or "none yet"]
- Known constraints and cross-area pitfalls (optional; leave empty rather than invent)

If the chosen stack has no file in `.agent/stack/`, create one from the structure of an existing stack file, filled only with detected or confirmed conventions.

## 3. Fill placeholders

- Replace every `{{...}}` in `AGENTS.md`, `.agent/**`, and `.github/**`.
- Commands table: use the real targets found in step 1. Run each one that is safe to run (tests, lint) to confirm it works; report any that fail.
- Memory check row: `bash scripts/memory-check.sh --src-dir <src-dir>`, or a task-runner target that runs it if one exists or I ask you to add one.
- `.agent/memory/_project.md`: my answers and detected facts only. Remove sections left empty.
- Move rules found in existing instruction files into `AGENTS.md` / `.agent/stack/<stack>.md`, then replace those files with a one-line pointer to `AGENTS.md`. Show me the moved rules before deleting anything.
- Remove all `<!-- -->` hint comments from filled files.

## 4. Memory for existing areas (existing projects)

Every folder under the source root needs a memory file, or the memory check fails.

- List the area folders found and propose one memory file per area (slug, `paths`, owner).
- After I confirm, create each from `.agent/memory/_template.md`, add a line per area to `.github/CODEOWNERS`, then regenerate the index with `bash scripts/memory-check.sh --write-index`.
- Fill **Rules** only with conventions you can point to in that area's code or that I state. Leave **Gotchas** empty unless I give them. Do not invent rules.
- If there are many areas, create the files with frontmatter only and tell me which ones most need content.

## 5. README and GitHub files

- **New project** (root `README.md` is the boilerplate README): replace it with `.agent/templates/README.project.md`, filled from the answers above.
- **Existing project** (root `README.md` describes the project): keep it. Offer to append the "Working with AI agents" section from the template; do not replace anything.
- Existing `CODEOWNERS` / PR template / CI: merge the boilerplate entries into them instead of overwriting; show me the diff.
- Delete the `.agent/templates/` folder afterwards.

## 6. Remove leftovers

- Delete `.agent/.boilerplate`. This switches the memory check from template mode to strict mode.
- Delete `.agent/stack/*.md` files for stacks not used.
- Set the date in `.agent/decisions/0001-boilerplate-baseline.md`.

## 7. Verify

- Search the repo for placeholders matching `{{[A-Z0-9_]+}}` and report any that remain (there should be none). GitHub Actions expressions like `${{ github.base_ref }}` are not placeholders; leave them.
- Run the memory check, plus build, tests, and lint when they exist. Quote results.

## 8. Report

Summarize:

- What was detected (with sources) and what I supplied
- Files created, changed, and deleted
- Commands table rows left empty, and memory files that most need content

Suggest a commit: `chore: add AI agent layer` (existing project) or `chore: init project from boilerplate` (new project). For a new project, suggest `/new-area <first-domain>` next.
