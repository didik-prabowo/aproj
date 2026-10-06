---
name: "<area-slug>"
description: "<one line - what this area does and when to read this file>"
paths:
  - "<src-dir>/<area>/**"
owner: "@<team-or-person>"
---

# <Area name>

<!--
Rules for this file:
- Always wrap frontmatter values in double quotes (values containing ": ", "{", "[" or "#" break YAML otherwise).
- Only what cannot be read from the code: rules, invariants, gotchas, decisions.
- Short, imperative bullets. Target < 50 lines; split into a sub-area file if it grows.
- No secrets, no notes about people, no TODOs or work status.
- Update in the same PR as the code that changes the behavior.
-->

## Rules

<!-- Invariants and conventions that MUST hold in this area. -->

- <rule>

## Gotchas

<!--
One line each: YYYY-MM-DD | insight (what happens, what to do instead) | why it matters / what it cost to learn
Only keep it if it would save time on a DIFFERENT ticket. Update an existing line on the same topic instead of adding a rival one.
Example:
2026-09-28 | Gateway rejects amounts below 100000 with a generic INVALID_REQUEST; validate before calling it | cost half a day of debugging (PAY-142)
-->

## Related

<!-- Other memory files and ADRs that matter when working here. -->

- <memory file or ADR>
