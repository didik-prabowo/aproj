# AGENTS.md

> Instructions for AI agents working in this repository. This file ALWAYS applies.
> **This file is the source of truth.** Tool-specific files (`CLAUDE.md`, `.cursorrules`, `copilot-instructions.md`, ...) only point here; never put instructions in them.
> Values marked `{{...}}` are filled in during `/init-project`. Remove the `<!-- -->` comments afterwards.

## Project

- Name: {{PROJECT_NAME}}
- Purpose, business domain, and constraints: read `.agent/memory/_project.md`
- Language & framework conventions: read `.agent/stack/{{STACK}}.md` <!-- go | node | python | java | ... -->

## Commands

All commands go through the task runner ({{TASK_RUNNER}}) so they stay consistent across stacks. <!-- make | just | npm scripts | task -->

| Purpose               | Command                |
| --------------------- | ---------------------- |
| Run locally           | `{{CMD_DEV}}`          |
| Run all tests         | `{{CMD_TEST}}`         |
| Run a subset of tests | `{{CMD_TEST_ONE}}`     |
| Lint / format         | `{{CMD_LINT}}`         |
| Generate code         | `{{CMD_GEN}}`          |
| New migration         | `{{CMD_MIGRATE_NEW}}`  |
| Validate memory       | `{{CMD_MEMORY_CHECK}}` |

Always run tests, lint, and memory validation before declaring a task done.

## Structure

- `{{SRC_DIR}}/<area>/` — one folder per business domain
- `{{SHARED_DIR}}/` — shared infrastructure (config, logger, db, server)
- `{{MIGRATIONS_DIR}}/` — database migrations
- `.agent/` — memory, ADRs, stack conventions, and AI commands

Reference area: {{REFERENCE_AREA}} <!-- an existing area that shows the patterns to follow, e.g. `internal/payment/`; write "none yet" if no area exists -->

- When creating or changing an area, follow the patterns of the reference area. If there is none yet, follow `.agent/stack/{{STACK}}.md`.
- The first complete, reviewed area becomes the reference area; update this line when that happens.

## Working agreement

- Correctness over speed. Do the tedious, systematic thing when it is the right thing.
- Report problems as soon as you find them: failing tests, unclear requirements, contradictions, risky changes.
- Disagree when you have a reason. If an instruction or plan looks wrong, say so and explain why before proceeding.
- Never claim something works without evidence. "Done" means the commands in Definition of Done were run and passed; quote the result.
- If you are unsure, say so. Do not invent APIs, file paths, config keys, or business rules.
- Breaking any rule in this file requires explicit permission first.

## General principles (apply to every stack)

### Architecture

- Separate layers: transport (HTTP/gRPC/CLI) → business logic → data access. Dependencies point inward only.
- Transport: parse input, validate, map output. No business logic, no queries.
- Business logic does not depend directly on frameworks or database drivers.
- Inject dependencies; no global state.

### Data

- Money: integer in the smallest unit or a decimal type. NEVER float.
- Time: store and process in UTC; convert time zones only at the presentation layer.
- Schema changes MUST go through a new migration; never edit a migration that has been merged.
- Queries are always parameterized, never built by string concatenation.

### Errors & logging

- Errors carry the context of the operation; never swallow them silently.
- Don't log an error and then rethrow the same error; handle it in one place (the boundary).
- Structured logging with `request_id`.
- Never log secrets, tokens, passwords, or full personal data.

### Testing

- Every change to business logic MUST have tests.
- Data access is tested against a real database, not mocks.
- Never delete or weaken a failing test to make it pass; fix the code or report it.

## Don'ts

- Don't edit generated files; change the source and rerun generation.
- Don't add new dependencies without listing them in the plan with a reason.
- Don't commit secrets; configure via env vars and list them in `.env.example`.
- Don't change files outside the task's scope without stating it in the plan.
- Don't guess unclear business behavior; ask.

## Common pitfalls

<!-- Cross-area gotchas only. Area-specific gotchas belong in .agent/memory/<area>.md. -->

- {{PITFALL_1}} <!-- e.g. "Integration tests need `make db-up` first, otherwise they hang instead of failing" -->

## Git & PR

- Branch: `{{BRANCH_FORMAT}}` <!-- e.g. feat/PAY-123-short-description -->
- Commit: `type(scope): message` — types: feat, fix, refactor, test, docs, chore. Include the ticket key when there is one.
- One logical change per commit; do not mix refactors with behavior changes.
- PR title: `[{{TICKET_KEY}}] short description`. PR description: what changed, why, how it was tested, memory/ADR changes.
- Never force-push to shared branches. Never commit directly to `{{MAIN_BRANCH}}`.

## Workflows

Workflow files live in `.agent/commands/`. They work in any tool:

- If your tool supports custom slash commands, they may be available as `/<name>`.
- Otherwise, when the user's message starts with a workflow name (with or without a leading `/`), read `.agent/commands/<name>.md` and follow it exactly, treating the rest of the message as its arguments (`$ARGUMENTS`).

| Workflow                             | When                                                                                          |
| ------------------------------------ | --------------------------------------------------------------------------------------------- |
| `init-project`                       | Once, right after creating a repo from the boilerplate                                        |
| `new-area <name> [purpose]`          | Creating a new business domain/area                                                           |
| `start-task <TICKET or description>` | Before working on any Normal or Large task: asks questions, then plans                        |
| `resume-task <TICKET>`               | Continuing a task in a new session                                                            |
| `wrap-up [notes]`                    | After implementation: full check → review → real verification → memory, before opening the PR |

Even when no workflow is invoked, the Memory rules below still apply.

## Memory (REQUIRED)

Project memory is centralized in `.agent/memory/`. One file per CODE AREA, not per ticket.

### Task size

- **Small** (typo, rename, single-file fix with no behavior change): read the matching memory file, implement directly, run checks.
- **Normal** (anything else that fits one PR, or anything touching schema, public APIs, dependencies, or more than one area): follow the full flow below.
- **Large** (needs more than one PR): follow the full flow, split the work per PR in the plan, and save the plan.

### Before planning

1. Read `.agent/memory/_project.md` and `.agent/stack/{{STACK}}.md`.
2. Run `bash scripts/memory-check.sh --which <files you will change>` and read EVERY memory file it lists. (`.agent/memory/_index.md` lists what each area covers, for orientation.)
3. If the task touches an architectural decision, read the related ADRs in `.agent/decisions/`.

### When planning

Planning is analysis only: do not change code, tests, config, or docs, and do not commit, until the plan is approved.

1. **Ask** the questions whose answers change what will be built (behavior, scope, edge cases, conflicts with memory). Only what the ticket, memory, and code cannot answer. Offer options with a recommendation. Ask independent questions together; ask a question that depends on an earlier answer only after that answer. If unsure, ask rather than assume.
2. **Choose an approach** (Normal and Large): propose 2–3 approaches with trade-offs, recommended one first, and wait for the user's choice. If only one is reasonable, say why the others were rejected.
3. **Fast path**: if the requirement, the affected code, and the approach are all unambiguous, skip steps 1–2 and say briefly why. When in doubt, do not use the fast path.

The plan MUST include:

- Memory files and ADRs that were read
- Rules/gotchas relevant to this task
- Files to be changed/created
- Tests to be added/changed
- New dependencies (if any) and why

Planning rules (details in `.agent/commands/start-task.md` → Planning quality):

- Every claim about current behavior cites where you saw it (`path/file:line`). Never infer behavior from a name.
- Anything not proven by code, memory, or the user's answers is marked **Assumption:** and is verified or asked.
- Every step names the file, the function, and the change. "Update the service" is not a step.
- Every decision and edge case is covered by a task; every task is small, test-first, and leaves the build green.
- YAGNI: no features, configuration, or abstractions the task does not require.
- The plan is complete enough that another agent could implement it without asking anything.
- Before handing over the plan, re-check it against the ticket and the memory rules listed.

Wait for approval before implementing, unless told to proceed directly.

### Plans

- Use the sections of `.agent/plans/_template.md` as the plan format.
- Saving a plan to `.agent/plans/<KEY>.md` is optional (recommended for Large or multi-session tasks). When saved, keep its checkboxes and Revision log current.
- A plan is NOT memory. Never read other tickets' plans as rules. Anything that should outlive the ticket moves to memory or an ADR during wrap-up.

### During implementation

- If memory contradicts the code, STOP and report it. Never ignore it silently.
- If you discover something that changes the plan, revise the plan and say so.

### After finishing

Write memory LAST, after the full check, review, and real verification. The test for every candidate: would this have saved time on a DIFFERENT ticket?

Propose a memory update ONLY if there is:

- A new gotcha → `YYYY-MM-DD | insight | why it matters` in the area's memory file
- A rule that turned out to be wrong or outdated
- A design decision with trade-offs → create a new ADR from `.agent/decisions/_template.md`

If there is none, write: "No memory update."
New area → create a file from `.agent/memory/_template.md`, then regenerate the index: `bash scripts/memory-check.sh --write-index`. Never edit `_index.md` by hand.
Memory updates go in the SAME PR as the code.

### What must not go into memory

- Secrets, credentials, sensitive internal URLs
- Notes about people
- Work status / TODOs (those belong in Jira)
- Anything that can be read directly from the code

## Definition of Done

- [ ] Tests, lint, and memory validation pass (results quoted)
- [ ] New logic has tests
- [ ] This task's commits reviewed; findings fixed or rejected with a reason
- [ ] Each new or changed operation called for real once, or stated why not
- [ ] Migration exists if the schema changed
- [ ] `.env.example` updated if new env vars were added
- [ ] Memory/ADR updated, or stated as not needed
