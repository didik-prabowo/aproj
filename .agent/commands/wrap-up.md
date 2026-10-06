---
description: "Finish a task — verify, then propose memory/ADR updates for the same PR"
argument-hint: "[optional notes about what was learned]"
---

# Wrap up

Extra notes from me: $ARGUMENTS

## 1. Verify

Run the Definition of Done checks from `AGENTS.md` (tests, lint, memory validation). Quote the result of each command.
If anything fails, stop here and report. Do not propose memory updates on a red build.

## 2. Review what changed

- Run `git diff {{MAIN_BRANCH}}...HEAD --stat` and read the diff.
- Re-read the memory files that match the changed paths (see `.agent/memory/_index.md`).
- Recall what happened in this session: errors hit, wrong assumptions, things that took longer than expected.

## 3. Decide on memory updates

For each candidate, apply this filter. Propose it ONLY if it is one of:

- **New gotcha**: wasted time or caused a bug, and cannot be seen from the code
- **Wrong/outdated rule**: something in memory that is no longer true → fix or delete it
- **Design decision with trade-offs** → new ADR from `.agent/decisions/_template.md`
- **New area** created → new memory file from `.agent/memory/_template.md` + row in `_index.md`

Reject candidates that are: readable from the code, work status/TODOs, notes about people, secrets, or one-off details unlikely to matter again.

## 4. Output

If nothing qualifies, write exactly: **"No memory update."**

Otherwise, show each change as a diff against the target file, with one line explaining why it qualifies. Keep each bullet short and imperative. Then ask whether to apply the changes.

After approval, apply them so they ship in the SAME PR as the code, and suggest a commit message:
`docs(memory): <what changed> (<TICKET-KEY>)`
