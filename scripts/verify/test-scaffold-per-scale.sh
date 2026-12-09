#!/usr/bin/env bash
# Per-scale scaffold placement.
#
# Why a bash test and not the Node parity guard: Node and MSYS bash disagree about
# what "/tmp" means, and bash cannot read a "C:\..." path at all, so a Node-driven
# per-scale test fails for environmental reasons on Windows. Here the shell owns
# every path, which is the only spelling that works everywhere.
#
# Why it exists: the parity guard compares the SET of template references across the
# whole file, so it cannot see a branch that is missing a file another branch has.
# That is exactly how the nine-file harness gap and the A03/A04 gap survived.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SCAFFOLD="$REPO/scripts/scaffold/init-project.sh"
PASS=0
FAIL=0

# Option A — Live Root Harness: every scale places live ./AGENTS.md directly at project root
# from M00 and NEVER creates a docs/harness-root/ staging directory.
note() { printf '  %s %s\n' "$1" "$2"; }

for scale in small solo-saas medium large enterprise; do
    dir="$(mktemp -d)" || { note "❌" "$scale: mktemp failed"; FAIL=$((FAIL + 1)); continue; }

    if ! ( cd "$REPO" && bash "$SCAFFOLD" "$dir" "$scale" >/dev/null 2>&1 ); then
        note "❌" "$scale: scaffold exited non-zero"
        FAIL=$((FAIL + 1))
        rm -rf "$dir"
        continue
    fi

    if [ -s "$dir/AGENTS.md" ] && [ ! -d "$dir/docs/harness-root" ]; then
        note "✓" "$scale: live ./AGENTS.md at root (no docs/harness-root/ staging)"
        PASS=$((PASS + 1))
    else
        [ -s "$dir/AGENTS.md" ] || note "❌" "$scale: missing live ./AGENTS.md at root"
        [ ! -d "$dir/docs/harness-root" ] || note "❌" "$scale: unexpected docs/harness-root/ directory created"
        FAIL=$((FAIL + 1))
    fi
    rm -rf "$dir"
done

# A03/A04 artifacts: the gates require them and no template produced them until late.
dir="$(mktemp -d)"
if ( cd "$REPO" && bash "$SCAFFOLD" "$dir" enterprise >/dev/null 2>&1 ); then
    missing=""
    for f in docs/procurement/VENDOR_PROCUREMENT_SCHEDULE.md \
             docs/governance/GOVERNANCE_HANDOVER_PACK.md \
             docs/security/THREAT_MODEL_STRIDE.md \
             docs/architecture/ENTERPRISE_ARCHITECTURE_BLUEPRINT.md \
             docs/pm/INCIDENT_RESPONSE.md; do
        [ -f "$dir/$f" ] || missing="$missing $f"
    done
    if [ -z "$missing" ]; then
        note "✓" "enterprise: A02-A04 artifacts staged"
        PASS=$((PASS + 1))
    else
        note "❌" "enterprise: missing artifacts:$missing"
        FAIL=$((FAIL + 1))
    fi
else
    note "❌" "enterprise: scaffold exited non-zero"
    FAIL=$((FAIL + 1))
fi
rm -rf "$dir"

echo ""
if [ "$FAIL" -eq 0 ]; then
    echo "All $PASS per-scale scaffold checks passed."
    exit 0
fi
echo "$FAIL of $((PASS + FAIL)) per-scale scaffold checks FAILED."
exit 1
