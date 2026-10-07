---
ticket: "<KEY-123>"
title: "<short task title>"
branch: "<branch name, per AGENTS.md → Git & PR>"
size: "<small | normal | large>"
status: "<draft | approved | in-progress | done>"
created: "<YYYY-MM-DD>"
---

# <KEY-123>: <Task title>

<!--
How to use this template
- Saving a plan is optional. start-task offers it after approval (recommended for large or multi-session tasks).
  When saved, it lives at `.agent/plans/<KEY-123>.md` and is committed with the work.
- start-task also uses these sections as the plan format in chat, even when nothing is saved.
- Each section is tagged with the smallest task size that needs it:
  [S] every plan · [N] normal and large · [L] large only.
  Delete sections that do not apply to this task's size. Do not fill a section with filler.
- Number decisions (D1, D2, ...) and edge cases (E1, E2, ...) so tasks, review, and wrap-up can reference them.
- Track progress with `- [ ]` → `- [x]` as you go. resume-task relies on these checkboxes.
- A plan is NOT memory. Anything that should outlive this ticket moves to `.agent/memory/` or an ADR during wrap-up.
-->

## Goal [S]

<One or two sentences: what this delivers and why.>

## Scope [N]

**In scope**

- <item>

**Out of scope**

- <item>

## Current vs Expected [N]

| Aspect | Current | Expected |
| ------ | ------- | -------- |
|        |         |          |

## Context read [S]

<!-- Memory files and ADRs read before planning (AGENTS.md → Memory → Before planning). -->

- `.agent/memory/_project.md`
- `.agent/memory/<area>.md`
- `.agent/decisions/<NNNN>-<title>.md`

## Rules & gotchas that apply [S]

<!-- Quote or paraphrase from the files above, each with its source. -->

- <rule> (`<area>.md`)

## Approach [N]

**Chosen:** <approach> — <why>

| Option | Trade-offs | Decision             |
| ------ | ---------- | -------------------- |
| A      |            | ✅ chosen            |
| B      |            | ❌ <reason rejected> |

### Decisions

<!-- Each decision with the evidence that settles it: a memory rule, an ADR, a file:line, or my answer. -->

- **D1:** <decision> — <evidence>

## Dependencies [L]

| Ticket / system | What we need | Status  |
| --------------- | ------------ | ------- |
|                 |              | ⏳ / ✅ |

## Data & API changes [N]

- **API / schema:** <new or changed endpoints, types, events — or "none">
- **Migrations:** <tables/columns — or "none">
- **Env vars / config:** <new ones, also added to `.env.example` — or "none">
- **Dependencies:** <new libraries and why — or "none">

## Edge cases & error handling [N]

| #   | Case | Expected handling | Covered by test |
| --- | ---- | ----------------- | --------------- |
| E1  |      |                   | `<TestName>`    |

## Acceptance criteria [N]

- [ ] <Observable, testable behavior>
- [ ] Every edge case (E-numbered) is covered by a named test

## Files [S]

| File | Responsibility | Create / Modify |
| ---- | -------------- | --------------- |
|      |                |                 |

## Testing strategy [N]

- **Unit:** <business logic>
- **Integration:** <data access against a real database>
- **Manual:** see Verification

## Risks [N]

- <what could break> → <how it will be checked>

---

## Pre-flight [S]

- [ ] **0.1** Clean working tree on the right branch: `git status && git log --oneline -3`
- [ ] **0.2** Project-specific setup, if any (see `_project.md` / `.agent/stack/<stack>.md`)
- [ ] **0.3** Baseline is green: run the test command from `AGENTS.md`.
      If anything already fails, record it here and stop to ask. Do not start on a red baseline.

## Tasks [S]

<!--
Each task is small, leaves the build green, and ends with a commit.
For a large task, group tasks under "### PR 1", "### PR 2", ... so each PR can be reviewed on its own.
-->

### Task 1: <title>

**Covers:** <D1, E1>
**Files:** <modify / test>

- [ ] **1.1 Write the failing test** — `<TestName>` asserting <behavior>. Run it; expected: FAIL because <reason>.
- [ ] **1.2 Implement** — <exact location and the concrete change: functions, signatures, queries>.
- [ ] **1.3 Verify** — build + run the test; expected: PASS.
- [ ] **1.4 Commit** — per `AGENTS.md` → Git & PR.

### Task N: Full check

- [ ] **N.1** Format and lint (commands in `AGENTS.md`)
- [ ] **N.2** Full test suite, including integration tests if data access changed
- [ ] **N.3** List this plan's commits (do not push yet): `git log --oneline <base>..HEAD`

---

## Review [N]

Run after the code works and before writing memory, so what gets recorded is what survived review.

- [ ] **R.1 Review only this plan's commits** — `git diff <base>..HEAD`. Skip generated files.
- [ ] **R.2 Verify each finding before acting** — open the cited code and confirm the problem is real and reachable. Then fix it, or reject it with the reason recorded below.
- [ ] **R.3 Prove each fix** — a fix for a guard, ordering, or concurrency bug needs a test that fails without the fix.
- [ ] **R.4 Re-run the full check and commit review fixes separately** from the feature commits.

Findings that would change a D-numbered decision are my call: surface them, do not switch silently.

| Finding | Outcome          | Reason |
| ------- | ---------------- | ------ |
|         | fixed / rejected |        |

## Verification [N]

Automated tests do not exercise the real wiring. Run the service and make one real call per new or changed operation.

- [ ] **V.1** Start the service locally (command in `AGENTS.md`)
- [ ] **V.2** Happy path returns the expected shape (read the body, not just the status code)
- [ ] **V.3** Authorization / validation refusals behave as specified
- [ ] **V.4** Errors are usable and leak no internal details (driver messages, hostnames, stack traces)
- [ ] **V.5** Each acceptance criterion observed on a real response
- [ ] **V.6** Save one request/response per operation for the PR's Demo section

## Memory & ADR [S]

Done through `wrap-up`. The test for every candidate: **would this have saved time on a different ticket?**

- [ ] Gotchas → `.agent/memory/<area>.md`
- [ ] Decisions with trade-offs (D-numbered, plus rejected options) → new ADR
- [ ] Rules found wrong or outdated → fixed in memory
- [ ] Or: "No memory update."

## Self-review [S]

- [ ] Acceptance criteria met
- [ ] Claims about existing code cite `file:line`; assumptions were verified or answered
- [ ] Every task started with a failing test
- [ ] Every edge case covered by a named test
- [ ] All rules listed in "Rules & gotchas that apply" respected
- [ ] No changes outside the files listed, or the plan was revised to include them
- [ ] Review findings fixed or rejected with a reason
- [ ] Real request made and captured for the PR
- [ ] Memory/ADR updated or "No memory update."

## Open questions [S]

- [ ] <Question that must be answered before or during implementation>

## Revision log [S]

<!-- Every change to the approved plan: date, what changed, why. -->

| Date | Change | Why |
| ---- | ------ | --- |
|      |        |     |
