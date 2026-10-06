# AI-ready project boilerplate

A repository template that makes AI coding agents work **consistently** in your projects and gives every project a **memory** that grows with the code.

- One instruction file (`AGENTS.md`) that works across tools — Claude Code, and any agent that reads `AGENTS.md`.
- Project memory in `.agent/memory/`, organized **per code area, not per ticket**, so what one ticket learns is available to the next.
- Repeatable workflows: `init-project`, `new-area`, `start-task`, `wrap-up`.
- A CI check that fails when memory drifts from the code.

> This README describes the template. Running `init-project` in a new repository replaces it with a project README.

## Quick start

**1. Create a repository from this template**

On GitHub: **Use this template → Create a new repository**, or:

```bash
gh repo create my-service --template <owner>/<this-repo> --private --clone
cd my-service
```

**2. Expose the workflows to Claude Code** (other tools: see [Using other tools](#using-other-tools))

```bash
mkdir -p .claude && ln -s ../.agent/commands .claude/commands
```

**3. Initialize**

Open your agent in the repository and run:

```
/init-project my-service
```

The agent asks for what it cannot read from the repo (stack, owners, constraints), fills every `{{PLACEHOLDER}}`, removes example files, replaces this README, and runs the memory check. Commit the result.

**4. Create your first area**

```
/new-area payment Charge, refund, and reconciliation
```

## How it works

```
AGENTS.md                  instructions every agent follows (source of truth)
CLAUDE.md                  one line: @AGENTS.md
.agent/
  memory/
    _project.md            what the project is, glossary, constraints
    _index.md              code path → memory file
    _template.md           template for an area memory file
    <area>.md              rules and gotchas for one code area
  stack/<stack>.md         language and framework conventions
  decisions/               architecture decision records (ADRs)
  commands/                workflows (init-project, new-area, start-task, wrap-up)
scripts/memory-check.sh    validator used locally and in CI
.github/                   CI workflow, PR template, CODEOWNERS
```

| Layer        | Files                                 | Role                                    |
| ------------ | ------------------------------------- | --------------------------------------- |
| Instructions | `AGENTS.md`, `.agent/stack/`          | How to work in this repo                |
| Knowledge    | `.agent/memory/`, `.agent/decisions/` | What is true about this project and why |
| Workflows    | `.agent/commands/`                    | Repeatable steps, same for every task   |
| Guards       | `scripts/`, `.github/`                | Keep memory honest and rules enforced   |

## Daily workflow

```
start-task PAY-123   →  agent reads the ticket and matching memory, proposes a plan
(approve)            →  agent implements, runs tests and lint
wrap-up              →  agent verifies, then proposes memory/ADR updates
open PR              →  code and memory change together; CI runs memory-check
```

A memory file belongs to a **code area**. Ticket A ("create payment") and ticket B ("update payment") both read and update `.agent/memory/payment.md`, so B starts with everything A learned.

What goes into memory: rules, invariants, gotchas, and decisions that cannot be read from the code. What does not: secrets, notes about people, work status, or anything obvious from the code.

## Memory check

```bash
bash scripts/memory-check.sh --src-dir <src-dir> [--base origin/main]
```

Fails when:

- an area memory file has invalid frontmatter (values must be double-quoted)
- a `paths` entry no longer matches any file (code moved or deleted)
- `_index.md` is out of sync with the memory files
- a folder under `--src-dir` has no memory file
- `{{PLACEHOLDER}}` values remain

Warns (does not fail) when code in an area changed but its memory file did not.

Requires only bash, awk, sed, grep, and find (plus git for `--base`).

## Using other tools

`AGENTS.md` is the single source of truth. Tool-specific files only point to it.

- **Claude Code**: `CLAUDE.md` imports `AGENTS.md`; workflows are slash commands via the `.claude/commands` symlink.
- **Tools that read `AGENTS.md` directly**: nothing else needed. Type a workflow name as a normal message, e.g. `start-task PAY-123`; `AGENTS.md` tells the agent to open `.agent/commands/start-task.md`.
- **Tools with their own instruction file**: add that file with a single line: `Read and follow AGENTS.md at the repository root.`

## Adding a stack

1. Add `.agent/stack/<stack>.md` with the same sections as `go.md`.
2. Use it by choosing that stack during `init-project`.

## Pulling boilerplate updates into an existing project

Template repositories do not sync automatically. To pick up improvements to the shared parts:

```bash
git remote add boilerplate https://github.com/<owner>/<this-repo>.git
git fetch boilerplate
git checkout boilerplate/main -- .agent/commands/ .agent/memory/_template.md .agent/decisions/_template.md scripts/memory-check.sh
```

Only take shared files. Never overwrite files a project has filled in (`AGENTS.md`, `.agent/memory/*`, `.agent/stack/*`).

## Maintaining the template

`.agent/.boilerplate` marks this repository as the template, so the memory check allows placeholders and CI stays green here. `init-project` deletes it in generated projects, after which checks are strict.
