---
description: Start a task — read the ticket and project memory, then propose a plan
argument-hint: <TICKET-KEY or short task description>
---

# Start task: $ARGUMENTS

Follow the Memory workflow in `AGENTS.md`. Do NOT write or change code in this step.

## 1. Understand the task

- If `$ARGUMENTS` looks like a ticket key (e.g. `PAY-123`), fetch it with the available issue-tracker tool (Jira/Atlassian). Read the description, acceptance criteria, and linked issues.
- If no tool is available or the fetch fails, say so and ask me to paste the ticket content. Do not guess it.
- If `$ARGUMENTS` is a description, use it as the task.
- List anything ambiguous as questions. Do not resolve business ambiguity yourself.

## 2. Read memory

1. `.agent/memory/_project.md`
2. `.agent/stack/<stack>.md` (named in `AGENTS.md`)
3. `.agent/memory/_index.md` → identify the code paths this task will touch → read EVERY memory file whose `paths` match
4. ADRs in `.agent/decisions/` referenced by those memory files, or related to the task

If a memory file contradicts the current code, stop and report it before planning.

## 3. Classify the task

State whether it is **Small** or **Normal** (definitions in `AGENTS.md` → Task size), and why.

- Small: give a 2–3 line plan, then wait for "go".
- Normal: produce the full plan below.

## 4. Plan (Normal tasks)

Use exactly these sections:

**Ticket**: key and one-line summary
**Memory read**: files and ADRs you read
**Relevant rules & gotchas**: bullets quoted or paraphrased from memory, each with its source file
**Approach**: numbered steps
**Files**: to create / to change (paths)
**Tests**: tests to add or change, and what each proves
**Migrations / env vars / dependencies**: new ones and why, or "none"
**Risks**: what could break and how you will check it
**Open questions**: anything that needs my answer before implementing

Then stop and wait for approval.
s
