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

## <!-- Invariants and conventions that MUST hold in this area. -->

## Gotchas

## <!-- Things that wasted time or caused bugs. Say what happens and what to do instead. -->

## Related

## <!-- Other memory files and ADRs that matter when working here. -->
