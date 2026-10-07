---
description: "Start a task — read the ticket and memory, ask the questions that matter, agree on an approach, then propose a plan"
argument-hint: "<TICKET-KEY or short task description>"
---

# Start task: $ARGUMENTS

Follow the Memory workflow in `AGENTS.md`.

Planning is analysis only. Until the plan is approved: do NOT change code, tests, configuration, or documentation, and do NOT commit. The plan may describe those changes concretely; it does not make them.

Goal: a plan detailed and unambiguous enough that another developer or agent could implement it without asking anything.

## 1. Understand the task

- If `$ARGUMENTS` looks like a ticket key (e.g. `PAY-123`), fetch it with the available issue-tracker tool (Jira/Atlassian). Read the description, acceptance criteria, comments, and linked issues.
- If no tool is available or the fetch fails, say so and ask me to paste the ticket content. Do not guess it.
- If `$ARGUMENTS` is a description, use it as the task.
- If `.agent/plans/<KEY>.md` already exists, stop and suggest `resume-task <KEY>` instead.

## 2. Read memory and code

1. `.agent/memory/_project.md`
2. `.agent/stack/<stack>.md` (named in `AGENTS.md`)
3. Identify the files this task will touch, run `bash scripts/memory-check.sh --which <files>`, and read EVERY memory file it lists. If a file is not covered by any memory file, say so. (`.agent/memory/_index.md` gives an overview of all areas.)
4. ADRs in `.agent/decisions/` referenced by those memory files, or related to the task
5. The code you expect to change, enough to know how it works today, and the components that depend on it

If a memory file contradicts the current code, stop and report it before going further.

## 3. Classify the task

State whether it is **Small**, **Normal**, or **Large** and why:

- **Small**: typo, rename, single-file fix with no behavior change (`AGENTS.md` → Task size)
- **Normal**: anything else that fits one PR
- **Large**: needs more than one PR, or spans several areas

## 4. Fast path

If the requirement, the affected code, and the approach are ALL unambiguous:

- Skip steps 5 and 6.
- State briefly why the task is clear (with the evidence from step 2).
- Go to step 8.

When in doubt, do not use the fast path. Small tasks usually take it.

## 5. Ask before planning

Ask the questions whose answers change what will be built. This is the most important step: a wrong assumption here costs more than any bug later.

Look for gaps in:

- **Behavior**: what the ticket leaves unspecified (current vs expected, who can do it, what happens on failure)
- **Scope**: what is in and out; related work the ticket hints at but does not ask for
- **Edge cases**: empty, duplicate, concurrent, unauthorized, invalid, limits
- **Conflicts**: the ticket disagrees with memory, an ADR, or the code
- **Acceptance**: how we will know it is done

(Choices between implementation approaches belong to step 6, not here.)

Rules:

- Ask only what the ticket, memory, ADRs, and code cannot answer. Never ask what you could look up.
- If unsure, ask rather than assume. Do not invent requirements that the ticket, the code, or the project docs do not support.
- Prefer multiple choice: concrete options, with your recommendation marked and its reason. I should be able to answer "1a, 2b". Use open questions only when the options are not known.
- **Independent questions together**, most important first, at most ~5 per round.
- **A question that depends on an earlier answer waits for that answer.** Ask it in the next round, built on what I said.
- Use the tool's multiple-choice question UI if it has one; otherwise a numbered list.
- If nothing is ambiguous, say "No questions" and continue.

Format:

```
1. <question>
   a) <option> ← recommended: <reason>
   b) <option>
2. ...
```

Wait for my answers. Keep asking, round by round, only while answers open gaps that change what will be built.

## 6. Choose an approach

For Normal and Large tasks, before writing the plan:

- Propose 2–3 viable approaches.
- For each, state the trade-offs: complexity, risk, performance, migration impact, effort.
- Lead with your recommended option and explain why.
- Wait for my choice before continuing.
- If only one approach is reasonable, say so and explain why the alternatives were rejected.

The chosen approach and the rejected ones (with reasons) go into the plan's Approach section.

## 7. Validate the design in sections (Large only)

For Large tasks, present the design in small sections before the full plan, for example: data model, API, business logic, error handling, testing.

- Keep each section short enough to review in one read.
- Confirm each section with me before moving to the next.
- If an answer invalidates an earlier section, revisit that section before continuing.

Normal tasks skip this step.

## 8. Planning quality

These rules apply to every Normal and Large plan. A plan that looks tidy but cannot be checked is worse than a short one that can.

**Evidence, not inference**

- Every claim about how the code works today cites where you saw it: `path/file:42`.
- Never infer behavior from a name. A function called `ValidatePayment` may not validate what its name suggests; read it.
- If you could not find where something happens, say "not found" and how you searched. Do not fill the gap with a plausible guess.

**Assumptions are visible**

- Mark anything not proven by code, memory, ADRs, or my answers as **Assumption:**.
- Each assumption is either verified before the plan is final, or turned into an open question.

**Concrete steps**

- Each step names the file, the function, and the change (signatures, types, queries). Example: "in `Service.Update` (`internal/payment/service.go`), return `ErrInvalidState` when status is not `pending`", not "update the service".
- Each task is small (roughly 2–5 minutes of work), starts with a failing test and its expected failure, and ends with how to verify it (exact command, expected result).
- Order tasks so each one leaves the build green.
- Every decision (D) and edge case (E) is covered by at least one task, and every task states which ones it covers.

**Only what is needed**

- YAGNI: no features, configuration, or abstractions the task does not require.
- Nothing beyond the ticket. Remove it, or list it as out of scope or as a follow-up.

**Check before handing it over**

- Ticket: every requirement is covered by a step or explicitly listed as out of scope.
- Memory: no step breaks a rule listed in "Rules & gotchas that apply".
- Hand-off: another agent could implement this plan without asking anything.

Example of the difference:

```
Weak:   1. Update service to support payment update
        2. Add endpoint
        3. Add tests

Strong: Current: status is checked in Service.Charge (service.go:58); there is no update method.
                 Repository.UpdateAmount exists (repository.go:91) but has no callers.
        Assumption: UpdateAmount is safe without a row lock → open question Q1.
        Task 1 (covers D1, E1): test TestUpdate_RejectsNonPending (expect FAIL: method missing),
                then add Service.Update in service.go returning ErrInvalidState when status != pending.
                Verify: go test ./internal/payment/... -run TestUpdate → PASS.
```

## 9. Plan

Write the plan in chat, built on my answers, the chosen approach, and the rules above:

- **Small**: 2–3 lines (what, where, which test), then wait for "go".
- **Normal / Large**: use the sections from `.agent/plans/_template.md` that match the size (tagged [S]/[N]/[L]). Record my answers as decisions (D1, D2, ...) and edge cases (E1, E2, ...). For Large, group tasks per PR.

End with any open questions that remain, then stop and ask for explicit approval.

## 10. Save the plan (optional)

After approval, ask once: "Save this plan to `.agent/plans/<KEY>.md`?"

- Recommend **yes** for Large tasks, tasks likely to span several sessions, or tasks someone else may continue.
- Recommend **no** for Small tasks and short Normal tasks.

If saved: fill the template with status `approved`, and keep its checkboxes and Revision log up to date during implementation. `resume-task` and `wrap-up` use it when it exists.
If not saved: the plan lives in this conversation only; `wrap-up` still works from the diff and the session.
