---
description: "Continue a task in a new session — rebuild where we are from the saved plan or the branch, then carry on"
argument-hint: "<TICKET-KEY>"
---

# Resume task: $ARGUMENTS

Pick up work that started in an earlier session. Do NOT write or change code until I confirm where we are.

## 1. Find the starting point

- **Saved plan exists** (`.agent/plans/<KEY>.md`): read it. It is the source of truth for scope, decisions (D-numbered), edge cases (E-numbered), and steps.
- **No saved plan**: say so. Rebuild context from the ticket (fetch it as in `start-task`), the branch name, and the commits on this branch. If the intent is still unclear, suggest `start-task <KEY>` instead of guessing.

## 2. Re-read memory

Same as `start-task` step 2: `_project.md`, the stack file, every memory file listed by `bash scripts/memory-check.sh --which <files this task touches>`, and related ADRs.
Memory may have changed since the plan was written (other PRs merged). If a rule now conflicts with the plan, stop and report it.

## 3. Reconcile the plan with reality

Compare what the plan says with what the branch actually contains:

```bash
git status
git log --oneline <base>..HEAD
git diff --stat <base>..HEAD
```

Report, briefly:

- **Done**: steps checked in the plan AND visible in commits
- **Checked but not found**: checkboxes marked `[x]` with no matching change → treat as not done
- **Done but not checked**: changes present for unchecked steps → confirm with me, then check them
- **Uncommitted changes**: what they are and which step they belong to
- **Outside the plan**: changed files not listed in the plan
- **Next step**: the first unchecked step

If the base branch moved, say so and ask whether to rebase before continuing.

## 4. Confirm, then continue

Show the summary from step 3 and wait for my confirmation.
After I confirm:

- Run the baseline check (tests) before touching code. If it fails, report it before continuing.
- Continue from the next step, following the plan and `AGENTS.md`.
- Keep the plan file up to date: check steps as they finish, and log any change to the approved plan in the Revision log with the reason.
- If the remaining plan no longer fits (new information, changed requirements), stop and propose a revision instead of improvising.

When all tasks are done, suggest `wrap-up`.
