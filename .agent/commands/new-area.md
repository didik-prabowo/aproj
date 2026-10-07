---
description: "Create a new code area (business domain) together with its memory file"
argument-hint: "<area-name> [one-line purpose]"
---

# New area: $ARGUMENTS

Create the area and its memory file together, so no area exists without memory.

## 1. Check first

- Read `.agent/memory/_index.md` (what each existing area covers). If an area with the same or overlapping responsibility exists, stop and ask whether to extend it instead.
- Read `.agent/stack/<stack>.md` (named in `AGENTS.md`).
- Read the reference area named in `AGENTS.md` → Structure, and its memory file.
- Derive a slug: lowercase, hyphenated (e.g. `payment-refund`). Confirm it with me if the name is ambiguous.

## 2. Decide the pattern to follow

Use the first that applies, and tell me which one you used:

1. **Reference area exists** → mirror its structure: same layers, file names, test layout.
2. **No reference area, but other areas exist** → look at two or three existing areas, describe the common structure you see, and confirm it with me before creating files.
3. **No areas yet** (new project) → follow the Structure and Code sections of `.agent/stack/<stack>.md` and the layering in `AGENTS.md`. Show me the proposed file list before creating it.

## 3. Code skeleton

- Create `<src-dir>/<slug>/` with the layers from step 2 and a test file.
- Leave minimal compiling stubs, no business logic yet. The build and tests must pass.
- Do not import from or copy business logic out of other areas; copy structure only.

## 4. Memory file

Create `.agent/memory/<slug>.md` from `.agent/memory/_template.md`:

- `name`: the slug
- `description`: one line from the purpose I gave (ask if I gave none)
- `paths`: `<src-dir>/<slug>/**`
- `owner`: ask me if not obvious
- Wrap every frontmatter value in double quotes.
- Leave Rules/Gotchas with only what I have actually told you. Do not invent rules.

## 5. Index and owners

- Regenerate the index: `bash scripts/memory-check.sh --write-index`. Do not edit `_index.md` by hand.
- Confirm the mapping: `bash scripts/memory-check.sh --which <a file in the new area>` must list the new memory file.
- Add a line to `.github/CODEOWNERS`: `.agent/memory/<slug>*.md  <owner>`.

## 6. Reference area

If `AGENTS.md` says the reference area is "none yet", do not change it now. Remind me in the report that once this area is complete and reviewed, it can become the reference area.

## 7. Verify

Run build, tests, and memory validation (commands in `AGENTS.md`). Quote results.

## 8. Report

List the files created, which pattern from step 2 was used, and what I should fill in next (purpose, rules, owner).
