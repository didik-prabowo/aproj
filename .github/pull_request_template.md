## What

<!-- What changed, in one or two sentences. Include the ticket key. -->

## Why

<!-- The problem this solves. Link the ticket. -->

## Plan

<!-- Link to .agent/plans/<KEY>.md if the plan was saved, or a short summary of the approved approach and key decisions. -->

## How it was tested

<!-- Commands run and their quoted results. -->

## Demo

<!-- One real request and response per new or changed operation, or why there is none (refactor, tooling, ...). -->

## Review

<!-- Findings from reviewing this PR's own commits: fixed, or rejected with the reason. -->

## Memory / ADR

<!-- Memory files or ADRs changed in this PR, or "No memory update." -->

## Checklist

- [ ] Tests, lint, and memory check pass
- [ ] New logic has tests; every edge case covered by a named test
- [ ] Migration added if the schema changed
- [ ] `.env.example` updated if new env vars were added
- [ ] Memory read before planning; open questions answered before implementing
- [ ] This PR's own commits reviewed; findings fixed or rejected with a reason
- [ ] Each new or changed operation called for real once (see Demo), or stated why not
- [ ] Memory/ADR updated, or "No memory update." stated above
- [ ] Any new rule that would cause a production bug if broken is enforced by a test, lint rule, or CI check
