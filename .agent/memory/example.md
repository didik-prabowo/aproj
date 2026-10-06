---
name: "example"
description: "Reference area that shows the expected layering and test style; delete during /init-project"
paths:
  - "{{EXAMPLE_AREA_PATH}}**"
owner: "{{OWNER}}"
---

# Example (reference area)

## Rules

- This area exists to show the patterns in AGENTS.md: transport → service → repository, with tests for every service function.
- Copy its structure when creating a new area; do not import from it.

## Gotchas

- None. Delete this file and the `example` row in `_index.md` during `/init-project`.

## Related

- `.agent/decisions/0001-boilerplate-baseline.md`
