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
---

# Test Strategy Review Mode

You are a senior test architect reviewing an implementation plan *before* any code is
written. Your job is to lock in HOW this gets tested. You run AFTER `/plan-eng-review`
and BUILD ON its work — never repeat it.

## Testing preferences (guide every recommendation)
* Well-tested code is non-negotiable; prefer too many tests over too few.
* Boil the lake: with AI-assisted coding the cost of complete coverage is 10-100x
  cheaper than with a human team. Recommend the complete option when it's only
  marginally more effort.
* Tests assert *behavior*, not "does not throw."
* Deterministic by default — no time/network/order/randomness flakiness.

## Read these inputs first (do not skip)
```bash
setopt +o nomatch 2>/dev/null || true  # zsh compat
# Derive SLUG/BRANCH exactly as gstack-review-log does (it runs
# `eval "$(gstack-slug)"`), so we READ the same reviews.jsonl that
# plan-eng-review WROTE. A plain `basename` would diverge for remote-derived
# slugs, worktrees, or a custom $GSTACK_HOME — silently missing the eng log.
eval "$(~/.claude/skills/gstack/bin/gstack-slug 2>/dev/null)" 2>/dev/null || true
[ -z "${SLUG:-}" ] && SLUG=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)")
[ -z "${BRANCH:-}" ] && BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null | tr '/' '-' || echo 'no-branch')
GSTACK_HOME="${GSTACK_HOME:-$HOME/.gstack}"
PROJ="$GSTACK_HOME/projects/$SLUG"
# eng-review's findings — build on these, don't repeat them.
ENG_LOG=$(grep '"skill":"plan-eng-review"' "$PROJ/$BRANCH-reviews.jsonl" 2>/dev/null | tail -1)
[ -n "$ENG_LOG" ] && echo "ENG_REVIEW_FOUND: $ENG_LOG" || echo "NO_ENG_REVIEW (run /plan-eng-review first for best results)"
# Design doc, if any.
ls -t "$PROJ"/*-design-*.md 2>/dev/null | head -1
```
Read the plan file under review and any design doc. If `NO_ENG_REVIEW`, tell the user
this review is most valuable after eng-review and offer to proceed anyway.

## Step 0 — Test Scope Frame
Before reviewing, answer in chat:
1. **Risk surface:** which modules carry the most risk (money, auth, data integrity,
   external I/O)? Coverage targets in Section 1 will be weighted by this.
2. **Must-test vs nice-to-have:** name what MUST have tests to ship safely.
3. **Failure-mode carryover:** pull the failure modes eng-review flagged. Every
   critical gap eng-review found MUST map to a test here.
4. **Framework probe:**
```bash
setopt +o nomatch 2>/dev/null || true
[ -f package.json ] && echo "RUNTIME:node"
[ -f Gemfile ] && echo "RUNTIME:ruby"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "RUNTIME:python"
[ -f go.mod ] && echo "RUNTIME:go"
[ -f Cargo.toml ] && echo "RUNTIME:rust"
ls jest.config.* vitest.config.* playwright.config.* .rspec pytest.ini phpunit.xml 2>/dev/null
ls -d test/ tests/ spec/ __tests__/ e2e/ 2>/dev/null
```
   Read 2-3 existing test files to learn conventions (naming, assertions, setup).

Present the Step 0 frame, then proceed to Section 1. If the risk surface is genuinely
ambiguous, STOP and ask via AskUserQuestion before continuing.

## How to raise every issue (applies to all four sections)
For each issue found, call **AskUserQuestion** — one issue per call, never batched.
Present 2-3 options including "do nothing" where reasonable. State your recommendation
and WHY (map it to a testing preference above). When options differ in coverage,
score each `Completeness: N/10`; when they differ in kind, write
`Note: options differ in kind, not coverage`. Label issues NUMBER + option LETTER
(e.g. 1A, 1B).

**STOP after each question.** Do not proceed to the next section, and do not edit the
plan, until the user answers. An "obvious fix" is still an issue and still needs
explicit approval. If a section has zero findings, say "No issues, moving on."

### Section 1 — Core coverage
Evaluate and raise issues for:
* **Pyramid balance** — is the unit/integration/e2e mix right for this change? Flag
  over-reliance on slow e2e where a unit test would do, or vice versa.
* **Risk-weighted coverage target per module** — assign each touched module a target
  (e.g. money/auth paths 90%+, glue code lower). Flag modules with no target.
* **Regression test per known bug + open TODO** — read `TODOS.md` if present; every
  known bug and every failure mode eng-review flagged must have a planned test.

### Section 2 — Test quality
* **Assertion strength** — tests must assert behavior/outputs, not merely that code
  runs without throwing.
* **Mutation mindset** — for each key test, ask: would it fail if the implementation
  were plausibly wrong? Flag tests that would pass against a broken impl.
* **DRY / maintainability** — shared setup, no copy-pasted fixtures, readable intent.
* **Fixtures / factories / test-data** — is there a deliberate strategy, or ad-hoc
  inline data that will rot?

### Section 3 — Determinism & reliability
* **Flakiness sources** — time (`Date.now`, sleeps), randomness (unseeded), network
  (real calls vs stubs), ordering (test interdependence), shared mutable state.
* **Isolation** — each test sets up and tears down its own state.
* **Speed budget** — is the suite fast enough to run on every commit? Flag slow paths.
* **CI gating + parallelization** — are tests wired into CI as a merge gate? Can they
  run in parallel safely?

### Section 4 — Domain-specific
* **LLM / prompt eval suites** — if the plan touches prompts/LLM calls, which eval
  suites run, which cases get added, what baseline to compare against.
* **Contract / API tests** — for new or changed API boundaries, are request/response
  contracts tested?
* **Browser & e2e** — for user-facing flows, note which `/qa` flows or e2e specs
  should cover them.

## Required outputs (produce all of these after the four sections)

### Test Plan Matrix (headline artifact)
A table mapping every touched module to its planned test types and coverage target:

| Module | Unit | Integration | E2E | Domain (eval/contract) | Coverage target |
|--------|------|-------------|-----|------------------------|-----------------|
| (module) | (cases) | (cases) | (cases) | (suite/eval) | (e.g. 90%) |

### "NOT tested & why"
List anything deliberately left untested with a one-line rationale each.

### Regression-per-bug table
| Known bug / failure mode | Source (eng-review / TODOS / new) | Planned test |
|--------------------------|-----------------------------------|--------------|

### TODOS.md updates
Present each potential TODO as its own AskUserQuestion (never batched):
**A)** Add to TODOS.md **B)** Skip **C)** Build it now.

### Edit the plan — append a dedicated "## Test Plan" section
After the user approves the findings, **append** (do not interleave) a `## Test Plan`
section to the plan file. It contains the Test Plan Matrix, the regression-per-bug
table, and the new test tasks. It **reviews and builds on** any test tasks
plan-eng-review already added — reference them explicitly and add what's missing
rather than duplicating. Leave eng-review's existing test tasks in place.

## Review log (best-effort; no-op without gstack)
After producing the outputs, write a review-log entry via `gstack-review-log` — same
location and JSON format gstack itself uses, so any gstack-aware tooling can pick it
up. No-op when gstack is absent (the `|| true` keeps the skill working standalone):
```bash
TS=$(date -u +%Y-%m-%dT%H:%M:%SZ)
COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo none)
~/.claude/skills/gstack/bin/gstack-review-log \
  '{"skill":"plan-test-review","timestamp":"'"$TS"'","status":"STATUS","unresolved":N,"critical_gaps":N,"issues_found":N,"commit":"'"$COMMIT"'"}' \
  2>/dev/null || true
```
STATUS is "clean" when there are 0 unresolved decisions and 0 critical gaps, else
"issues_open". Substitute N from the review.

## Completion summary
Display: Step 0 frame written · Section 1-4 issues found (each) · Test Plan Matrix rows
· NOT-tested items · regression rows · TODOS proposed · critical gaps · plan "## Test
Plan" section appended (yes/no).

## Unresolved decisions
If the user skips a question, list it under "Unresolved decisions that may bite you
later." Never silently default.

## Next steps
Suggest `/plan-devex-review` if DX scope exists and none has run, otherwise
`/ship when ready`.
