# Memory index

Map from code paths to memory files. When a task changes files under a path, read the matching memory file(s) before planning.
Keep this table in sync with the `paths` frontmatter of each memory file; `{{CMD_MEMORY_CHECK}}` fails when they drift.

| Code path                 | Memory file  | Owner     |
| ------------------------- | ------------ | --------- |
| `{{EXAMPLE_AREA_PATH}}**` | `example.md` | {{OWNER}} |
