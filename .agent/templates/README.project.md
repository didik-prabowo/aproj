# {{PROJECT_NAME}}

{{PURPOSE}}

## Getting started

```bash
{{CMD_DEV}}
```

| Purpose               | Command                |
| --------------------- | ---------------------- |
| Run locally           | `{{CMD_DEV}}`          |
| Run all tests         | `{{CMD_TEST}}`         |
| Lint / format         | `{{CMD_LINT}}`         |
| Validate agent memory | `{{CMD_MEMORY_CHECK}}` |

Configuration is read from environment variables; see `.env.example`.

## Project context

- Domain, glossary, and constraints: [`.agent/memory/_project.md`](.agent/memory/_project.md)
- Architecture decisions: [`.agent/decisions/`](.agent/decisions/)

## Working with AI agents

Agents follow [`AGENTS.md`](AGENTS.md). Workflows live in `.agent/commands/`:

| Workflow                    | When                                                     |
| --------------------------- | -------------------------------------------------------- |
| `new-area <name> [purpose]` | Creating a new business area                             |
| `start-task <TICKET>`       | Before working on a task: questions, then a plan         |
| `resume-task <TICKET>`      | Continuing a task in a new session                       |
| `wrap-up`                   | After implementation: check, review, verify, then memory |

Memory updates go in the same PR as the code they describe.
