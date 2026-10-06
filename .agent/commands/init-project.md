---
description: "One-time setup of a project created from this boilerplate — fill every placeholder"
argument-hint: "[project name]"
---

# Init project: $ARGUMENTS

Run once, right after creating a repo from the boilerplate. Goal: zero `{{...}}` placeholders left and no example leftovers.

## 1. Collect answers

Ask me in ONE message for everything you cannot read from the repo. Offer the default in brackets where there is one:

- Project name, purpose (1–2 sentences), main consumers
- Stack (`go` | `node` | `python` | `java` | ...) — must match a file in `.agent/stack/`
- Task runner [make], main branch [main], branch format [feat/<KEY>-<desc>], ticket key prefix
- Stack specifics listed as placeholders in `.agent/stack/<stack>.md` (e.g. version, router, DB library, migration tool, logger, test DB method)
- Owners/teams for CODEOWNERS
- Known constraints and cross-area pitfalls (optional; leave empty rather than invent)

Read what you can from the repo first (module name, go.mod/package.json versions, Makefile targets) and only ask for the rest.

## 2. Fill placeholders

- Replace every `{{...}}` in `AGENTS.md`, `.agent/**`, `.github/**`, and other boilerplate files.
- Set the memory-check command in the Commands table to `bash scripts/memory-check.sh --src-dir <src-dir>` (or a task-runner target that runs it).
- Fill the Commands table with the real task-runner targets. Verify each target exists.
- Fill `.agent/memory/_project.md` with my answers only. Remove sections I left empty rather than keeping placeholder text.
- Remove all `<!-- -->` hint comments from filled files.

## 3. Replace the README

- Replace the root `README.md` (it describes the template, not this project) with `.agent/templates/README.project.md`, filling its placeholders from the answers above.
- Delete the `.agent/templates/` folder afterwards.

## 4. Remove leftovers

- Delete `.agent/.boilerplate`. This switches the memory check from template mode to strict mode.
- Delete `.agent/stack/*.md` files for stacks not chosen.
- Delete `.agent/memory/example.md`, its row in `_index.md`, and the example code area — unless I say to keep it as a reference.
- Set the date in `.agent/decisions/0001-boilerplate-baseline.md`.

## 5. Verify

- Search the repo for placeholders matching `{{[A-Z0-9_]+}}` and report any that remain (there should be none). GitHub Actions expressions like `${{ github.base_ref }}` are not placeholders; leave them.
- Run build, tests, lint, and memory validation. Quote results.

## 6. Report

Summarize what was filled, what was deleted, and anything you could not fill. Suggest: commit `chore: init project from boilerplate`, then `/new-area <first-domain>`.
tree
