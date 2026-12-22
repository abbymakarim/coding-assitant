#!/usr/bin/env bash
# Regression tests: only disposable local fixtures; no network.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
check="$root/skills/sdd/assets/check.sh"
map="$root/skills/coding/scripts/map-check"
snapshot="$root/skills/sdd/assets/snapshot.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/sdd-regression.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
ok() { "$@" >"$tmp/out" 2>&1 || { cat "$tmp/out"; return 1; }; }
bad() { if "$@" >"$tmp/out" 2>&1; then cat "$tmp/out"; echo "Expected rejection"; return 1; fi; grep -q 'FAIL' "$tmp/out"; }
cp -R "$root/examples/renewal/feature" "$tmp/feature"
f="$tmp/feature"
for stage in spec plan done; do ok bash "$check" "$f" "$stage"; done
echo "PASS valid example"
cp "$f/spec.md" "$tmp/spec"
cp "$root/skills/sdd/assets/spec-template.md" "$f/spec.md"
bad bash "$check" "$f" spec
echo "PASS reject spec template"
cp "$tmp/spec" "$f/spec.md"
sed 's/AC-4/AC-4a/' "$tmp/spec" > "$f/spec.md"
bad bash "$check" "$f" plan
echo "PASS exact AC suffix coverage"
cp "$tmp/spec" "$f/spec.md"
sed 's/| VERIFIED |/| FALSE |/' "$tmp/spec" > "$f/spec.md"
bad bash "$check" "$f" spec
bad bash "$check" "$f" done
echo "PASS reject unresolved false claim"
cp "$tmp/spec" "$f/spec.md"
cp "$f/plan.md" "$tmp/plan"
sed 's/| DONE |$/| BLOCKED: dependency |/' "$tmp/plan" > "$f/plan.md"
bad bash "$check" "$f" done
sed 's/Run status:\*\* DONE/Run status:** PARTIAL/' "$f/plan.md" > "$tmp/partial"
cp "$tmp/partial" "$f/plan.md"
ok bash "$check" "$f" done
echo "PASS DONE rejects blocked, PARTIAL permits reason"
sed 's/| BLOCKED: dependency |$/| TODO |/' "$tmp/partial" > "$f/plan.md"
bad bash "$check" "$f" done
echo "PASS PARTIAL rejects unfinished work"
sed 's/| DONE |$/| DONE \/ TODO |/' "$tmp/plan" > "$f/plan.md"
bad bash "$check" "$f" done
echo "PASS reject ambiguous terminal status"
repo="$tmp/repo"
git init -q "$repo"
cd "$repo"
git config user.name "Fixture"
git config user.email "fixture@example.invalid"
printf 'base\n' > tracked.txt
git add tracked.txt
git commit -qm baseline
git worktree add -qb feature "$tmp/worktree"
cd "$tmp/worktree"
printf '## Areas\n- `.:tracked.txt` — fixture. [%s]\n' "$(date +%Y-%m-%d)" > MAP.md
ok bash "$map" --strict .
echo "PASS map-check in linked worktree"
before=$(bash "$snapshot")
printf 'ticket one\n' >> tracked.txt
printf 'new test\n' > first_test.txt
one=$(bash "$snapshot")
git diff --name-only "$before" "$one" | grep -qx first_test.txt
printf 'ticket two\n' > second_test.txt
two=$(bash "$snapshot")
[ "$(git diff --name-only "$one" "$two")" = second_test.txt ]
[ -z "$(git diff --cached --name-only)" ]
[ "$(git log -1 --format=%s)" = baseline ]
echo "PASS ticket isolation and untracked files; index and HEAD unchanged"
cd "$root/examples/renewal"
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest -v test_renewal.py
