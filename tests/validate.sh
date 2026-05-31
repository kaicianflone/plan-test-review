#!/usr/bin/env bash
# Structural validation for the plan-test-review skill.
# Exits non-zero on the first failed assertion.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL="$ROOT/SKILL.md"
META="$ROOT/metadata.json"
fail() { echo "FAIL: $1"; exit 1; }
pass() { echo "ok: $1"; }

[ -f "$SKILL" ] || fail "SKILL.md missing"; pass "SKILL.md exists"

# Frontmatter: must open and close with --- and carry required keys.
head -1 "$SKILL" | grep -qx -- '---' || fail "frontmatter must start with ---"
awk 'NR>1 && $0=="---"{print NR; exit}' "$SKILL" | grep -q . || fail "frontmatter not closed"
pass "frontmatter delimited"

for key in 'name: plan-test-review' 'version:' 'description:' 'user-invocable: true' 'allowed-tools:'; do
  grep -q "^$key" "$SKILL" || fail "frontmatter missing '$key'"
done
pass "frontmatter keys present"

# Routing phrases live in the description prose (placement = routing-only).
grep -q 'Sits after /plan-eng-review' "$SKILL" || fail "description missing 'Sits after /plan-eng-review'"
grep -q '/plan-test-review' "$SKILL" || fail "description missing /plan-test-review trigger"
pass "routing phrases present"

# Required body sections.
for h in \
  'Test Strategy Review Mode' \
  'Step 0' \
  'Core coverage' \
  'Test quality' \
  'Determinism' \
  'Domain-specific' \
  'Test Plan Matrix' \
  'NOT tested' \
  'Next steps'; do
  grep -q "$h" "$SKILL" || fail "missing section: $h"
done
pass "all body sections present"

# Builds on eng-review: must reference reading its review log.
grep -q 'plan-eng-review' "$SKILL" || fail "must reference plan-eng-review"
grep -q 'reviews.jsonl' "$SKILL" || fail "must read eng-review review log (reviews.jsonl)"
pass "builds on eng-review"

# Appends its own dedicated Test Plan section to the plan file.
grep -q '## Test Plan' "$SKILL" || fail "must append a '## Test Plan' section to the plan"
pass "test-plan append present"

# metadata.json valid JSON.
[ -f "$META" ] || fail "metadata.json missing"
jq -e . "$META" >/dev/null 2>&1 || fail "metadata.json invalid JSON"
pass "metadata.json valid"

echo "ALL CHECKS PASSED"
