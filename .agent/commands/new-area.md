---
description: Create a new code area (business domain) together with its memory file
argument-hint: <area-name> [one-line purpose]
---

# New area: $ARGUMENTS

Create the code skeleton and its memory file together, so no area exists without memory.

## 1. Check first

- Read `.agent/memory/_index.md`. If an area with the same or overlapping responsibility exists, stop and ask whether to extend it instead.
- Read `.agent/stack/<stack>.md` and the reference implementation named in `AGENTS.md`.
- Derive a slug: lowercase, hyphenated (e.g. `payment-refund`). Confirm it with me if the name is ambiguous.

## 2. Code skeleton

- Copy the structure of the reference implementation into `<src-dir>/<slug>/` (layers and a test file).
- Rename types and packages; leave minimal compiling stubs, no business logic yet.
- Do not import from the reference area.

## 3. Memory file

Create `.agent/memory/<slug>.md` from `.agent/memory/_template.md`:

- `name`: the slug
- `description`: one line from the purpose I gave (ask if I gave none)
- `paths`: `<src-dir>/<slug>/**`
- `owner`: ask me if not obvious
- Leave Rules/Gotchas with only what I have actually told you. Do not invent rules.

## 4. Index

- Add a row to `.agent/memory/_index.md`: code path, memory file, owner. The code path must equal the `paths` entry exactly.
- Add a line to `.github/CODEOWNERS`: `.agent/memory/<slug>*.md  <owner>`.

## 5. Verify

Run build, tests, and memory validation (commands in `AGENTS.md`). Quote results.

## 6. Report

List the files created, and what I should fill in next (purpose, rules, owner).
