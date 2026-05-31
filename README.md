# /plan-test-review

Deep, interactive **test-strategy plan review**. Runs after `/plan-eng-review` and
builds on its tests — auditing the test pyramid, risk-weighted coverage, test quality,
determinism/flakiness, and domain-specific suites (LLM evals, contract, e2e). Appends a
dedicated `## Test Plan` section to your plan file.

## Why
Runtime QA and code review catch bugs but don't grow a deliberate test suite. This
skill forces a test *strategy* at plan time, before implementation.

## Use
```
/plan-test-review
```
Best run right after `/plan-eng-review` (or after `/autoplan`), before `/ship`.

## Routing (recommended)
Add to your project's `CLAUDE.md` under `## Skill routing`:
```
- Test strategy / how to test a plan → invoke /plan-test-review (after eng review)
```

## Relationship to plan-eng-review
Additive. eng-review keeps its quick test pass; this is the deeper layer and reads
eng-review's review-log entry so it builds on those findings instead of repeating them.

## Install
Standalone skill — clone into `~/.claude/skills/plan-test-review/`. No gstack edits
required. Optionally integrates with gstack's `/ship` readiness dashboard via a
best-effort review-log write (no-op if gstack is absent).
