# 0001: Boilerplate baseline

- Date: {{INIT_DATE}}
- Status: accepted

## Context

New projects started from scratch drift in structure and conventions, and AI agents working in them repeat the same mistakes because project knowledge lives in people's heads.

## Options considered

1. **Ad-hoc setup per project** — fastest start, but conventions and agent context differ everywhere.
2. **Shared boilerplate with centralized agent memory** — chosen; one structure, one workflow, memory that grows with the code.

## Decision

- `AGENTS.md` is the single source of truth for agent instructions; tool-specific files only point to it.
- Project memory is centralized in `.agent/memory/`, one file per code area (not per ticket), mapped to code by the `paths` frontmatter (the single source of truth, queried with `memory-check.sh --which`); `_index.md` is generated from the frontmatter for orientation.
- Language conventions live in `.agent/stack/<stack>.md`.
- Architectural decisions are recorded as ADRs in `.agent/decisions/`.
- Memory changes ship in the same PR as the code they describe.
- Rules that would cause production bugs if broken are enforced by tests, lint, or CI, not by memory alone.

## Consequences

- (+) Every project starts with the same structure and agent workflow.
- (+) Knowledge from one ticket is available to the next through the shared memory file.
- (-) Memory must be maintained; stale entries are treated as bugs.
- (-) Centralized memory is not auto-loaded per folder, so `AGENTS.md` instructs agents to read it and CI validates `paths`.

## Affected areas

- All
