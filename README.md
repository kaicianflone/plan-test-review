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
Standalone skill — no gstack edits required:
```
git clone https://github.com/kaicianflone/plan-test-review ~/.claude/skills/plan-test-review
```
If gstack is installed, the skill writes a best-effort review-log entry via
`gstack-review-log` in gstack's standard location and format (no-op if gstack is
absent). It does not modify gstack or require it to run.
