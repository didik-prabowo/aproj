---
description: "Finish a task — full check, review, real verification, then memory/ADR updates for the same PR"
argument-hint: "[optional notes about what was learned]"
---

# Wrap up

Extra notes from me: $ARGUMENTS

The order matters: memory is written LAST, after review and verification, so what gets recorded is what survived them.
If a saved plan exists (`.agent/plans/<KEY>.md`), use it throughout and check its Review, Verification, and Memory steps as they finish.

## 1. Full check

- Run format, lint, the full test suite (plus integration tests if data access changed), and the memory check — commands in `AGENTS.md`. Quote each result.
- If anything fails, stop and report. Do not continue on a red build.
- Compare the changes with the plan (saved file, or the plan approved in this session):
  - steps not done
  - files changed that the plan did not list
  - acceptance criteria not met
    Report these before going on.

## 2. Review this work's own commits

- Scope: only this task's commits — `git diff <base>..HEAD`, where `<base>` is the branch this work was cut from. Never review the whole branch history or the base branch's changes. Skip generated files.
- Look for: correctness, missing edge cases, error handling, security (input validation, authorization, secrets in logs), and violations of the rules in the memory files read for this task.
- **Verify each finding before acting**: open the cited code and confirm the problem is real and reachable. A finding is a claim, not a verdict.
- For each finding: **fix**, or **reject with the reason recorded**.
- A fix for a guard, ordering, or concurrency bug needs a test that fails without the fix.
- Findings that would change an approved decision (D-numbered, or agreed in this session) are my call: surface them, do not switch silently.
- Re-run the full check, and commit review fixes separately from the feature commits.

List findings as: finding → fixed / rejected (reason).

## 3. Verify for real

Automated tests do not exercise the real wiring (routing, auth middleware, serialization).

- Start the service locally and make one real request per new or changed operation (command in `AGENTS.md`).
- Check: the response body has the expected shape, refusals (auth/validation) behave as specified, errors are usable and leak no internal details, each acceptance criterion is observable.
- Save one request/response per operation for the PR's **Demo** section.
- If the change has no runtime surface (pure refactor, docs, tooling), say so and skip this step.
- If you cannot run the service (missing credentials, external dependency), say what was not verified instead of claiming it works.

## 4. Decide on memory updates

Gather candidates from: the plan's Decisions and Revision log, review findings (especially rejected ones), errors hit and wrong assumptions in this session, and my notes above.

The test for every candidate: **would this have saved time on a DIFFERENT ticket?** If not, drop it — it belongs in the PR description, not in memory.

Propose ONLY:

- **Gotcha** → `.agent/memory/<area>.md` → Gotchas, as `YYYY-MM-DD | insight | why it matters`
- **Wrong or outdated rule** → fix or delete it in the memory file
- **Decision with trade-offs** → new ADR from `.agent/decisions/_template.md`, including the rejected options and rejected review findings that someone would otherwise re-propose
- **New stable convention** for the area → Rules in the memory file
- **New area** created → memory file from `.agent/memory/_template.md` + a line in `.github/CODEOWNERS`, then `bash scripts/memory-check.sh --write-index`
- **Description of an area changed** (what it covers, owner) → update its frontmatter, then `--write-index`
- **Convention for the whole repo** → `AGENTS.md`, only if it should govern every future ticket

Reject: anything readable from the code, the feature narrative, work status/TODOs, notes about people, secrets.

Before adding a gotcha, check the target file for an existing line on the same topic and update it instead of adding a rival one.

## 5. Output

If nothing qualifies, write exactly: **"No memory update."**

Otherwise, show each change as a diff against the target file, with one line explaining why it passes the test above. Then ask whether to apply.

After approval:

- Apply the changes so they ship in the SAME PR as the code. Commit them separately from the code: `docs(memory): <what changed> (<KEY>)`.
- If a plan file exists, set `status: "done"` and check the Memory & ADR and Self-review steps.

## 6. PR description

Draft the PR description using `.github/pull_request_template.md`: what and why, how it was tested (quoted results), the Demo from step 3, review findings rejected with reasons, the plan link if saved, and the memory/ADR changes or "No memory update."
Do not push or open the PR unless I ask.
