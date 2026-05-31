---
name: plan-test-review
version: 1.0.0
description: |
  Deep, interactive test-strategy plan review. Goes past plan-eng-review's quick
  test pass and builds on its tests rather than repeating them. Audits the test
  pyramid, risk-weighted coverage per module, test quality (assertion strength,
  fixtures, maintainability), determinism/flakiness, and domain-specific suites
  (LLM evals, contract/API, e2e). Walks issues one at a time with opinionated
  recommendations and STOP gates, then appends a dedicated "## Test Plan" section
  to the plan file. Sits after /plan-eng-review, before /ship.
  Use when asked to "review the test strategy", "test plan review", "plan test
  review", "/plan-test-review", or "lock in how this gets tested".
  Voice triggers: "test review", "test plan review", "review the test strategy".
homepage: https://github.com/kaicianflone/plan-test-review
repository: https://github.com/kaicianflone/plan-test-review
author: kaicianflone
license: MIT
user-invocable: true
allowed-tools:
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - Bash
  - AskUserQuestion
  - WebSearch
  - Skill
---
