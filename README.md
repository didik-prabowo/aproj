# AI-ready project boilerplate

A repository template that makes AI coding agents work **consistently** in your projects and gives every project a **memory** that grows with the code.

- One instruction file (`AGENTS.md`) that works across tools — Claude Code, and any agent that reads `AGENTS.md`.
- Project memory in `.agent/memory/`, organized **per code area, not per ticket**, so what one ticket learns is available to the next.
- Repeatable workflows: `init-project`, `new-area`, `start-task`, `resume-task`, `wrap-up`.
- Agents ask before they plan, and write memory only after review and real verification.
- A CI check that fails when memory drifts from the code.
- No code structure imposed: use it for a new project or add it to an [existing repository](#adding-to-an-existing-repository).

> This README describes the template. Running `init-project` in a new repository replaces it with a project README.

## Quick start

**1. Create a repository from this template**

On GitHub: **Use this template → Create a new repository**, or:

```bash
gh repo create my-service --template didik-prabowo/aproj --private --clone
cd my-service
```

**2. Expose the workflows to Claude Code** (other tools: see [Using other tools](#using-other-tools))

```bash
mkdir -p .claude && ln -sfn ../.agent/commands .claude/commands
```

**3. Initialize**

Open your agent in the repository and run:

```
/init-project my-service
```

The agent asks for what it cannot read from the repo (stack, owners, constraints), fills every `{{PLACEHOLDER}}`, removes template-only files, replaces this README, and runs the memory check. Commit the result.

**4. Create your first area**

```
/new-area payment Charge, refund, and reconciliation
```

## Adding to an existing repository

The agent layer does not depend on any code structure, so it can be added to a repository that already exists.

**1. Copy the agent layer** into the repository root (from a clone of this template):

```bash
cp -r AGENTS.md CLAUDE.md .agent scripts /path/to/your-repo/
mkdir -p /path/to/your-repo/.github/workflows
cp .github/workflows/agent-memory.yml /path/to/your-repo/.github/workflows/
```

Do not copy `README.md`. Copy `.github/CODEOWNERS` and `.github/pull_request_template.md` only if the repository has none; otherwise `init-project` merges the entries for you.

**2. Link the workflows for Claude Code:**

```bash
cd /path/to/your-repo
mkdir -p .claude && ln -sfn ../.agent/commands .claude/commands
```

If the repository already has a `CLAUDE.md` or `.claude/commands/`, keep them for now; `init-project` moves their rules into `AGENTS.md` after showing you.

**3. Initialize:**

```
/init-project
```

In an existing repository, `init-project` reads the stack, task-runner targets, folders, and git history before asking anything. It then proposes one memory file per existing area, which is required for the memory check to pass. Rules are filled only from what the code shows or what you state; gotchas start empty and grow through `wrap-up`.

**4. Review and commit** on a branch, as `chore: add AI agent layer`.

## How it works

```
AGENTS.md                  instructions every agent follows (source of truth)
CLAUDE.md                  one line: @AGENTS.md
.agent/
  memory/
    _project.md            what the project is, glossary, constraints
    _index.md              generated list: memory file → what it covers → owner
    _template.md           template for an area memory file
    <area>.md              rules and gotchas for one code area
  stack/<stack>.md         language and framework conventions
  decisions/               architecture decision records (ADRs)
  plans/
    _template.md           plan format (sections tagged by task size)
    <KEY>.md               saved plan for one ticket (optional)
  commands/                workflows (init-project, new-area, start-task, resume-task, wrap-up)
scripts/memory-check.sh    validator used locally and in CI
.github/                   CI workflow, PR template, CODEOWNERS
```

| Layer            | Files                                 | Role                                         |
| ---------------- | ------------------------------------- | -------------------------------------------- |
| Instructions     | `AGENTS.md`, `.agent/stack/`          | How to work in this repo                     |
| Knowledge        | `.agent/memory/`, `.agent/decisions/` | What is true about this project and why      |
| Work in progress | `.agent/plans/`                       | The plan for one ticket; never read as rules |
| Workflows        | `.agent/commands/`                    | Repeatable steps, same for every task        |
| Guards           | `scripts/`, `.github/`                | Keep memory honest and rules enforced        |

## Daily workflow

```
start-task PAY-123   →  reads the ticket, memory, and code
                        asks the questions that change what gets built (options + recommendation)
                        proposes a plan; after approval, offers to save it to .agent/plans/PAY-123.md
(implement)          →  small TDD steps, one commit each
resume-task PAY-123  →  in a new session: reconciles the plan with the branch, continues from the next step
wrap-up              →  full check → review of this task's commits → one real request per operation
                        → memory/ADR updates → PR description draft
open PR              →  code, memory, and plan together; CI runs memory-check
```

Saving a plan is optional: recommended for large or multi-session tasks, skipped for small ones. A saved plan is committed with the work but is never treated as memory; what should outlive the ticket moves to memory or an ADR during `wrap-up`.

Memory is written last, after review and verification, and only if it passes one test: **would this have saved time on a different ticket?** Gotchas are dated and give a reason:

```
2026-09-28 | Gateway rejects amounts below 100000 with a generic INVALID_REQUEST; validate first | cost half a day (PAY-142)
```

A memory file belongs to a **code area**. Ticket A ("create payment") and ticket B ("update payment") both read and update `.agent/memory/payment.md`, so B starts with everything A learned.

What goes into memory: rules, invariants, gotchas, and decisions that cannot be read from the code. What does not: secrets, notes about people, work status, or anything obvious from the code.

## Memory check

Each area memory file declares the code it covers in its frontmatter, which is the single source of truth:

```yaml
---
name: "payment"
description: "Charge, refund, reconciliation; read before changing payments"
paths:
  - "internal/payment/**"
owner: "@team-payment"
---
```

One script does three jobs:

```bash
# Which memory files must I read before changing these files?
bash scripts/memory-check.sh --which internal/payment/service.go internal/payment/refund/r.go

# Regenerate .agent/memory/_index.md from the frontmatter (never edit it by hand)
bash scripts/memory-check.sh --write-index

# Validate (locally and in CI)
bash scripts/memory-check.sh --src-dir <src-dir> [--base origin/main]
```

The generated index stays readable however many areas there are:

| Memory | What it covers | Owner |
| --- | --- | --- |
| `payment.md` | Charge, refund, reconciliation; read before changing payments | @team-payment |
| `payment-refund.md` | Partial refunds and refund state machine | @team-payment |

Validation fails when:

- an area memory file has invalid frontmatter (values must be double-quoted; no `|` in `description`)
- a `paths` entry no longer matches any file (code moved or deleted)
- `_index.md` is out of date with the memory files (run `--write-index`); re-padding by a markdown formatter is ignored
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
git remote add boilerplate https://github.com/didik-prabowo/aproj.git
git fetch boilerplate
git checkout boilerplate/main -- .agent/commands/ .agent/memory/_template.md .agent/decisions/_template.md scripts/memory-check.sh
```

Only take shared files. Never overwrite files a project has filled in (`AGENTS.md`, `.agent/memory/*`, `.agent/stack/*`).

## Maintaining the template

`.agent/.boilerplate` marks this repository as the template, so the memory check allows placeholders and CI stays green here. `init-project` deletes it in generated projects, after which checks are strict.
