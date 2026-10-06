---
stack: go
---

# Go conventions

> Extends the general principles in `AGENTS.md`. If they conflict, this file wins for Go code.

## Stack

- Go {{GO_VERSION}}, module `{{GO_MODULE}}`
- HTTP: {{ROUTER}} <!-- net/http | chi | echo | gin -->
- DB: {{DB_LIB}} <!-- pgx | sqlc | gorm -->
- Migrations: {{MIGRATION_TOOL}} <!-- goose | golang-migrate | atlas -->
- Logger: {{LOGGER}} <!-- slog | zap | zerolog -->

## Structure

- `cmd/<app>/` — entrypoint, dependency wiring only
- `internal/platform/` — config, logger, db, server
- `internal/<area>/` — `handler.go`, `service.go`, `repository.go`, `*_test.go`

## Code

- `context.Context` is always the first parameter; never store it in a struct.
- Wrap errors with context: `fmt.Errorf("create payment: %w", err)`.
- Domain errors are sentinel or typed errors in the area package; map them to HTTP status codes in the handler.
- Define interfaces on the consumer side (service), not next to the implementation.
- Constructors are `NewXxx(deps...)`; no mutable global state.
- No `panic` outside `main` and initialization.
- Transactions are managed in the service, not in the repository.

## Testing

- Table-driven tests for input variations.
- Run a subset with `go test ./internal/<area>/...`.
- DB integration tests via {{TEST_DB_METHOD}} <!-- testcontainers | docker compose -->

## Tooling

- Format: `gofmt` / `goimports`
- Lint: `golangci-lint` (config in `.golangci.yml`)
- Generated files: `*.gen.go`, `gen/` folder
