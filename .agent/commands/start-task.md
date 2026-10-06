---
description: "Start a task — read the ticket and memory, ask the questions that matter, then propose a plan"
argument-hint: "<TICKET-KEY or short task description>"
---

# Start task: $ARGUMENTS

Follow the Memory workflow in `AGENTS.md`. Do NOT write or change code in this step.

## 1. Understand the task

- If `$ARGUMENTS` looks like a ticket key (e.g. `PAY-123`), fetch it with the available issue-tracker tool (Jira/Atlassian). Read the description, acceptance criteria, comments, and linked issues.
- If no tool is available or the fetch fails, say so and ask me to paste the ticket content. Do not guess it.
- If `$ARGUMENTS` is a description, use it as the task.
- If `.agent/plans/<KEY>.md` already exists, stop and suggest `resume-task <KEY>` instead.

## 2. Read memory and code

1. `.agent/memory/_project.md`
2. `.agent/stack/<stack>.md` (named in `AGENTS.md`)
3. `.agent/memory/_index.md` → identify the code paths this task will touch → read EVERY memory file whose `paths` match
4. ADRs in `.agent/decisions/` referenced by those memory files, or related to the task
5. The code you expect to change, enough to know how it works today

If a memory file contradicts the current code, stop and report it before going further.

## 3. Classify the task

State whether it is **Small**, **Normal**, or **Large** and why:

- **Small**: typo, rename, single-file fix with no behavior change (`AGENTS.md` → Task size)
- **Normal**: anything else that fits one PR
- **Large**: needs more than one PR, or spans several areas

## 4. Ask before planning

Ask the questions whose answers change what will be built. This is the most important step: a wrong assumption here costs more than any bug later.

Look for gaps in:

- **Behavior**: what the ticket leaves unspecified (current vs expected, who can do it, what happens on failure)
- **Scope**: what is in and out; related work the ticket hints at but does not ask for
- **Edge cases**: empty, duplicate, concurrent, unauthorized, invalid, limits
- **Decisions**: places where two reasonable approaches exist and the choice matters
- **Conflicts**: the ticket disagrees with memory, an ADR, or the code
- **Acceptance**: how we will know it is done

Rules:

- Ask only what the ticket, memory, ADRs, and code cannot answer. Never ask what you could look up.
- Every question offers concrete options and marks your recommendation with the reason. I should be able to answer "1a, 2b, 3 as recommended".
- One round, at most ~5 questions, most important first. Fewer is better.
- Use the tool's multiple-choice question UI if it has one; otherwise a numbered list.
- If nothing is ambiguous, say "No questions" and continue.
- Small tasks: ask only if something is genuinely unclear.

Format:

```
1. <question>
   a) <option> ← recommended: <reason>
   b) <option>
2. ...
```

Wait for my answers. If an answer opens a new gap that changes the plan, ask once more; otherwise continue.

## 5. Plan

Write the plan in chat, built on my answers:

- **Small**: 2–3 lines (what, where, which test), then wait for "go".
- **Normal / Large**: use the sections from `.agent/plans/_template.md` that match the size (tagged [S]/[N]/[L]). Record my answers as decisions (D1, D2, ...) and edge cases (E1, E2, ...). For Large, group tasks per PR.

End with any open questions that remain, then stop and wait for approval.

## 6. Save the plan (optional)

After approval, ask once: "Save this plan to `.agent/plans/<KEY>.md`?"

- Recommend **yes** for Large tasks, tasks likely to span several sessions, or tasks someone else may continue.
- Recommend **no** for Small tasks and short Normal tasks.

If saved: fill the template with status `approved`, and keep its checkboxes and Revision log up to date during implementation. `resume-task` and `wrap-up` use it when it exists.
If not saved: the plan lives in this conversation only; `wrap-up` still works from the diff and the session.
