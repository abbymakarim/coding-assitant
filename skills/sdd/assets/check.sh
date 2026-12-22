#!/usr/bin/env bash
# SDD feature-folder check. Enforces the file, size, status and traceability
# rules in SKILL.md so they don't depend on anyone remembering them.
#
# Usage: check.sh <feature-folder> <stage>
#   stage: brief | spec | plan | done
# Exit 0 when there is no FAIL. WARN lines are judgment calls to mention.

set -u

dir="${1:-}"
stage="${2:-}"
if [ -z "$dir" ] || [ -z "$stage" ] || [ ! -d "$dir" ]; then
  echo "usage: check.sh <feature-folder> <brief|spec|plan|done>" >&2
  exit 2
fi
case "$stage" in brief|spec|plan|done) ;; *)
  echo "unknown stage: $stage (brief|spec|plan|done)" >&2; exit 2 ;;
esac

fails=0
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }
warn() { echo "WARN: $*"; }

SPEC_CAP=18432
PLAN_CAP=10240
TICKET_CAP=12288
LEGACY_SPEC_CAP=10240
LEGACY_PLAN_CAP=15360

# Legacy layout (design in plan.md, no tickets/): plan.md carries a Claims ledger.
legacy=0
[ -f "$dir/plan.md" ] && grep -q -E '^## Claims ledger' "$dir/plan.md" && legacy=1

# --- files in the folder -----------------------------------------------------
for f in "$dir"/* "$dir"/.[!.]*; do
  [ -e "$f" ] || continue
  name=$(basename "$f")
  case "$name" in
    brief.md|spec.md|plan.md|qa-impl.md) ;;
    tickets) [ -d "$f" ] || fail "tickets must be a folder of TK-<n>-<slug>.md files" ;;
    tasks.md|technical-overview.md) warn "legacy file $name (fine for an older feature; new features keep tasks in plan.md)" ;;
    impl-*.diff)
      if [ "$stage" = done ]; then fail "$name left behind: delete it once qa-impl.md is reconciled"
      else warn "$name present: delete it once qa-impl.md is reconciled"; fi ;;
    .DS_Store) ;;
    *) fail "side file $name: amend spec.md/plan.md in place, or start a new dated folder for a new scope" ;;
  esac
done

# --- helpers -------------------------------------------------------------------
size_of() { wc -c < "$1" | tr -d ' '; }

status_of() { # first word after the first **Status:** (a date or note may follow it)
  grep -m1 -E '\*\*Status:\*\*' "$1" 2>/dev/null \
    | sed -E 's/.*\*\*Status:\*\*[[:space:]]*//' | awk '{print $1}' | tr -d ',;'
}

covered_acs() { # AC IDs named in task rows on stdin, with ranges (AC-1…AC-4, AC-1–4, AC-1..4) expanded
  local rows; rows=$(cat)
  echo "$rows" | grep -oE 'AC-[0-9]+[a-z]?'
  echo "$rows" | grep -oE 'AC-[0-9]+[[:space:]]*(…|–|—|-|\.\.)[[:space:]]*(AC-)?[0-9]+' \
    | while read -r r; do
        a=$(echo "$r" | grep -oE '[0-9]+' | head -1)
        b=$(echo "$r" | grep -oE '[0-9]+' | tail -1)
        [ "$a" -lt "$b" ] 2>/dev/null && seq "$a" "$b" | sed 's/^/AC-/'
      done
}

check_status() { # file allowed-values...
  local file="$1"; shift
  local st; st=$(status_of "$file")
  if [ -z "$st" ]; then fail "$(basename "$file"): no **Status:** line"; return; fi
  local ok=1 v
  for v in "$@"; do [ "$st" = "$v" ] && ok=0; done
  [ $ok -eq 0 ] || fail "$(basename "$file"): Status is '$st', expected one of: $*"
}

require_section() { # file heading
  grep -q -E "^## $2" "$1" || fail "$(basename "$1"): missing '## $2' section"
}

check_cap() { # file cap
  local s; s=$(size_of "$1")
  [ "$s" -le "$2" ] || fail "$(basename "$1") is $s bytes, cap is $2: cut prose, not facts"
}

# --- brief (LIGHT) ---------------------------------------------------------------
if [ "$stage" = brief ] || { [ "$stage" = done ] && [ -f "$dir/brief.md" ] && [ ! -f "$dir/plan.md" ]; }; then
  b="$dir/brief.md"
  if [ ! -f "$b" ]; then fail "brief.md missing"; else
    if [ "$stage" = done ]; then check_status "$b" APPROVED; else check_status "$b" DRAFT APPROVED; fi
    require_section "$b" "Behavior"
    require_section "$b" "Acceptance"
    grep -q '<' "$b" && grep -q -E '<(title|current behavior|intended behavior|exact|evidence|test that)' "$b" \
      && fail "brief.md still has template placeholders"
  fi
  echo "---"; [ $fails -eq 0 ] && echo "PASS ($stage)" || echo "$fails FAIL ($stage)"
  [ $fails -eq 0 ]; exit $?
fi

# --- spec ---------------------------------------------------------------------------
s="$dir/spec.md"
p="$dir/plan.md"
skipped=0
[ -f "$p" ] && grep -q 'Spec: skipped by owner' "$p" && skipped=1

if [ $skipped -eq 0 ]; then
  if [ ! -f "$s" ]; then fail "spec.md missing"; else
    check_status "$s" APPROVED
    require_section "$s" "Owner summary"
    require_section "$s" "Acceptance criteria"
    require_section "$s" "Decision log"
    if [ $legacy -eq 1 ]; then
      check_cap "$s" $LEGACY_SPEC_CAP
    else
      check_cap "$s" $SPEC_CAP
      require_section "$s" "Design"
      grep -q -E '^### Claims ledger' "$s" || fail "spec.md: Design has no '### Claims ledger'"
      grep -q -E '\|[^|]*ASSUMED[^|]*\|' "$s" && warn "spec claims ledger still has ASSUMED claims: each needs what was checked, and the owner saw it in the decision summary"
    fi
    grep -q -E 'AC-[0-9]+' "$s" || fail "spec.md has no AC-n acceptance criteria"
    oq=$(awk '/^## /{f=($0 ~ /^## Open questions/); next} f && /^[[:space:]]*- /' "$s" | grep -c -v -i -E '^[[:space:]]*- *(none|n/a)\.?[[:space:]]*$')
    [ "$oq" -gt 0 ] && fail "spec.md has $oq open question(s): close them in the interview (Step 2) and log the answers in the Decision log"
  fi
fi

if [ "$stage" = spec ]; then
  echo "---"; [ $fails -eq 0 ] && echo "PASS ($stage)" || echo "$fails FAIL ($stage)"
  [ $fails -eq 0 ]; exit $?
fi

# --- plan ---------------------------------------------------------------------------
if [ ! -f "$p" ]; then
  fail "plan.md missing"
else
  if [ "$stage" = plan ]; then check_status "$p" DRAFT APPROVED READY; else check_status "$p" READY; fi
  require_section "$p" "Owner summary"
  require_section "$p" "Tasks"

  # Tier and design live in spec.md (legacy: plan.md).
  if [ $legacy -eq 1 ]; then dfile="$p"; check_cap "$p" $LEGACY_PLAN_CAP; else dfile="$s"; check_cap "$p" $PLAN_CAP; fi
  tier=$(grep -m1 -oE '\*\*(Tier|Mode):\*\*[[:space:]]*(NORMAL|HIGH_RISK)' "$dfile" 2>/dev/null | grep -oE 'NORMAL|HIGH_RISK')
  if [ -z "$tier" ]; then
    fail "$(basename "$dfile"): no **Tier:** NORMAL|HIGH_RISK line"
  elif [ "$tier" = HIGH_RISK ]; then
    grep -q -E 'Safety fact' "$dfile" || fail "HIGH_RISK $(basename "$dfile") has no 'Safety fact' line"
    grep -q -iE 'rollback' "$dfile" || warn "HIGH_RISK $(basename "$dfile") never mentions rollback"
  fi

  if [ $legacy -eq 1 ]; then
    grep -q -E '\|[^|]*ASSUMED[^|]*\|' "$p" && warn "claims ledger still has ASSUMED claims: verify or list them for the owner"
  else
    # Tickets: index in plan.md, one file per ticket, every task assigned to an existing ticket.
    require_section "$p" "Tickets"
    for tk in $(grep -E '^\|[[:space:]]*T-[0-9]+' "$p" | awk -F'|' '{print $3}' | grep -oE 'TK-[0-9]+' | sort -u); do
      ls "$dir/tickets/$tk"-*.md >/dev/null 2>&1 || fail "task rows name $tk but tickets/$tk-<slug>.md is missing"
    done
    orphan=$(grep -E '^\|[[:space:]]*T-[0-9]+' "$p" | awk -F'|' '$3 !~ /TK-[0-9]+/ {print $2}' | grep -oE 'T-[0-9]+' | tr '\n' ' ')
    [ -z "$orphan" ] || fail "tasks with no ticket (Ticket column): $orphan"
    for tf in "$dir"/tickets/TK-*.md; do
      [ -e "$tf" ] || { fail "tickets/ has no TK-<n>-<slug>.md files"; break; }
      for sec in Why What Where How "Edge cases" "Done when"; do
        grep -q -E "^## $sec" "$tf" || fail "$(basename "$tf"): missing '## $sec' section"
      done
      [ "$(size_of "$tf")" -le $TICKET_CAP ] || warn "$(basename "$tf") is over $TICKET_CAP bytes: consider splitting the ticket"
      grep -q -E '<(title|slug|repo|branch|path|command|test name)>' "$tf" && fail "$(basename "$tf") still has template placeholders"
    done
  fi

  # Every spec AC must be covered by at least one task row (plan.md or legacy tasks.md).
  if [ $skipped -eq 0 ] && [ -f "$s" ]; then
    rows=$(cat "$p" "$dir/tasks.md" 2>/dev/null | grep -E '^\|[[:space:]]*T-[0-9]+')
    if [ -z "$rows" ]; then
      fail "no task rows (| T-n | ...) found"
    else
      covered=$(echo "$rows" | covered_acs | sort -u)
      missing=""
      for ac in $(grep -oE 'AC-[0-9]+[a-z]?' "$s" | sort -u); do
        echo "$covered" | grep -q -x -E "$ac|${ac%[a-z]}" || missing="$missing $ac"
      done
      [ -z "$missing" ] || fail "ACs with no task row:$missing"
    fi
  fi
fi

if [ "$stage" = plan ]; then
  echo "---"; [ $fails -eq 0 ] && echo "PASS ($stage)" || echo "$fails FAIL ($stage)"
  [ $fails -eq 0 ]; exit $?
fi

# --- done ---------------------------------------------------------------------------
if [ -f "$p" ]; then
  grep -q -E 'Run status:\*\*[[:space:]]*(DONE|PARTIAL)' "$p" || fail "plan.md: Run status is not DONE or PARTIAL"
  open=$(cat "$p" "$dir/tasks.md" 2>/dev/null | grep -E '^\|[[:space:]]*T-[0-9]+' \
    | grep -E '\|[[:space:]]*(TODO|IN_PROGRESS)[^|]*\|[[:space:]]*$' | grep -oE 'T-[0-9]+' | tr '\n' ' ')
  [ -z "$open" ] || fail "tasks still TODO/IN_PROGRESS: $open"
  if grep -q -E '\*\*(Tier|Mode):\*\*[[:space:]]*HIGH_RISK' "$p" "$s" 2>/dev/null; then
    [ -f "$dir/qa-impl.md" ] || fail "HIGH_RISK feature has no qa-impl.md"
  fi
fi

echo "---"; [ $fails -eq 0 ] && echo "PASS ($stage)" || echo "$fails FAIL ($stage)"
[ $fails -eq 0 ]
