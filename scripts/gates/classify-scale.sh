#!/usr/bin/env bash
# classify-scale.sh - Deterministic Engineering Scale Classifier + Solo Capacity Gate
# v2: Structured-field parsing ONLY (no raw keyword grep over free text).
# Reads: Intake-* fields, Scale/Delivery lines (anchored, bold-tolerant), SCOPE_STATEMENT/PROJECT_LITE.
# Tiers: small 1-5 P0 | medium 6-15 | large 16-25 | enterprise >25.
# Enforces the HIGH-WATER MARK RULE and the SOLO CAPACITY GATE, which has TWO
# different predicates (the cause matters, not the tier number):
#   NON-DELEGABLE  -> explicit formal external assurance obligation or legacy-core replacement. A licensed
#                     third party is legally required, so no amount of solo
#                     capacity substitutes. Hard block AT ANY TIER -> exit 2 (A00-A04).
#   CAPACITY-ONLY  -> 16-25 P0 / multi-service (Large) or >25 P0 with no non-delegable
#                     obligation (Enterprise Phased Build). That is a schedule/quality
#                     risk the human may accept in writing
#                     (docs/pm/SOLO-CAPACITY-RISK-ACCEPTANCE.md -> exit 5), or satisfy
#                     with a multi-dev team (Team-Size >= 2 -> exit 0).
# Exit codes: 0 solo/team-viable | 2 blocked | 5 capacity override accepted.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_STATE=""
JSON_MODE=0
for arg in "$@"; do
    case "$arg" in
        --json) JSON_MODE=1 ;;
        *) [ -z "$PROJECT_STATE" ] && PROJECT_STATE="$arg" ;;
    esac
done
[ -n "$PROJECT_STATE" ] || PROJECT_STATE="docs/pm/PROJECT_STATE.md"
SOLO_HOURS_PER_WEEK="${SOLO_HOURS_PER_WEEK:-28}"

json_esc() {
    printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\t/\\t/g' | tr -d '\r'
}

emit_json_and_exit() {
    local status="$1" detail="$2" code="$3"
    printf '{"target":"%s","scale":"%s","tier":%d,"delivery":"%s","p0Count":%d,"integrationCount":%d,"teamSize":%d,"rationale":"%s","status":"%s","detail":"%s","exitCode":%d}\n' \
        "$(json_esc "$PROJECT_STATE")" \
        "$(json_esc "${FINAL_SCALE:-unknown}")" \
        "${TIER:-0}" \
        "$(json_esc "${DELIVERY:-}")" \
        "${P0_COUNT:-0}" \
        "${INTEGRATION_COUNT:-0}" \
        "${TEAM_SIZE:-1}" \
        "$(json_esc "${REASON:-}")" \
        "$(json_esc "$status")" \
        "$(json_esc "$detail")" \
        "$code"
    exit "$code"
}

if [ ! -f "$PROJECT_STATE" ]; then
    if [ $JSON_MODE -eq 1 ]; then
        printf '{"target":"%s","status":"ERROR","detail":"PROJECT_STATE file not found","exitCode":1}\n' "$(json_esc "$PROJECT_STATE")"
        exit 1
    fi
    echo "Usage: $0 [path/to/PROJECT_STATE.md]"
    echo "Error: $PROJECT_STATE not found."
    exit 1
fi

# Anchored field reader: strips "- ", bold **, whitespace. Reads ONLY the first matching line.
get_field() {
    local name="$1" file="$2"
    grep -m1 -E "^[[:space:]]*-?[[:space:]]*(\*\*)?${name}[[:space:]]*:(\*\*)?" "$file" 2>/dev/null \
        | sed -E "s/^[[:space:]]*-?[[:space:]]*(\*\*)?${name}[[:space:]]*:(\*\*)?[[:space:]]*//; s/[[:space:]]*$//; s/^\*\*//; s/\*\*$//" \
        | head -1
}

if [ $JSON_MODE -eq 0 ]; then
    echo "=== Engineering Scale Classifier (High-Water Mark + Solo Capacity) ==="
    echo "Target: $PROJECT_STATE"
    echo "Assumed solo productive hours/week: $SOLO_HOURS_PER_WEEK"
fi

TIER=1
REASON="1-5 P0 features, isolated DB, best-effort SLA"

# --- Structured fields only (free text is NEVER scanned) ---
DELIVERY=$(get_field "Delivery" "$PROJECT_STATE")
TEAM_SIZE_RAW=$(get_field "Team-Size" "$PROJECT_STATE")
[ -n "$TEAM_SIZE_RAW" ] || TEAM_SIZE_RAW=$(get_field "Intake-Team-Size" "$PROJECT_STATE")
TEAM_SIZE=$(echo "$TEAM_SIZE_RAW" | grep -oE "[0-9]+" | head -1)
[ -n "$TEAM_SIZE" ] || TEAM_SIZE=1
TEAM_CONFIRMED_BY=$(get_field "Team-Confirmed-By" "$PROJECT_STATE")
[ -n "$TEAM_CONFIRMED_BY" ] || TEAM_CONFIRMED_BY=$(get_field "Team-Roster" "$PROJECT_STATE")
if [ -z "$TEAM_CONFIRMED_BY" ] && echo "$TEAM_SIZE_RAW" | grep -qiE "confirmed[[:space:]]+by[[:space:]]*:?[[:space:]]*[A-Za-z]"; then
    TEAM_CONFIRMED_BY=$(echo "$TEAM_SIZE_RAW" | sed -E 's/.*[Cc]onfirmed[[:space:]]+[Bb]y[[:space:]]*:?[[:space:]]*//; s/\).*$//; s/[[:space:]]*$//')
fi
AI_MODEL_RE="(claude|chatgpt|gpt[0-9._-]*|openai|anthropic|copilot|gemini|codex|cursor|windsurf|antigravity|deepseek|llama|bard|ai[[:space:]]*agent|ai[[:space:]]*assistant|aiagent|chatbot|\bllm\b|\bagent\b|\bassistant\b|\bbot\b)"
P0_FIELD=$(get_field "Intake-P0-Features" "$PROJECT_STATE")
NON_FEATURES=$(get_field "Intake-Non-Features" "$PROJECT_STATE")
SENSITIVE=$(get_field "Intake-Sensitive-Data" "$PROJECT_STATE")
INTEGRATIONS=$(get_field "Intake-Integrations" "$PROJECT_STATE")
BRANCH_HIER=$(get_field "Intake-Branch-Hierarchy" "$PROJECT_STATE")
COMPLIANCE=$(get_field "Intake-Compliance" "$PROJECT_STATE")
LEGACY_CORE=$(get_field "Intake-Legacy-Core" "$PROJECT_STATE")
SLA_REQ=$(get_field "Intake-SLA" "$PROJECT_STATE")
ARCH_REQ=$(get_field "Intake-Architecture" "$PROJECT_STATE")

# P0 count: structured field first, else scope artifacts.
P0_COUNT=0
if [ -n "$P0_FIELD" ]; then
    P0_COUNT=$(echo "$P0_FIELD" | grep -oE "[0-9]+" | head -1)
fi
if [ -z "$P0_COUNT" ] || [ "$P0_COUNT" -eq 0 ] 2>/dev/null; then
    if [ -f "docs/pm/SCOPE_STATEMENT.md" ]; then
        P0_COUNT=$(grep -icE "\|\s*\*\*F-[0-9]+\*\*\s*\|.*(must|p0)" "docs/pm/SCOPE_STATEMENT.md" 2>/dev/null | tr -d ' ')
    elif [ -f "PROJECT_LITE.md" ]; then
        # Matches PROJECT_LITE format: "1. **[Feature 1]**: ..."
        P0_COUNT=$(grep -cE "^[[:space:]]*[0-9]+\.[[:space:]]*\*\*\[?Feature" "PROJECT_LITE.md" 2>/dev/null | tr -d ' ')
    fi
fi
[ -z "$P0_COUNT" ] && P0_COUNT=0

# Integrations: count only from the structured Intake-Integrations field,
# minus anything explicitly excluded in Intake-Non-Features (negation-safe).
INTEGRATION_COUNT=0
if [ -n "$INTEGRATIONS" ] && ! echo "$INTEGRATIONS" | grep -qiE "^\s*(none|no|tidak ada|-)\s*$"; then
    INTEGRATION_COUNT=$(echo "$INTEGRATIONS" | tr ',' '\n' | sed '/^[[:space:]]*$/d' | wc -l | tr -d ' ')
    if [ -n "$NON_FEATURES" ]; then
        NON_COUNT=$(echo "$NON_FEATURES" | grep -ioE "midtrans|xendit|stripe|fonnte|wablas|twilio|sendgrid|resend|whatsapp|payment gateway|webhook" 2>/dev/null | sort -u | wc -l | tr -d ' ')
        INTEGRATION_COUNT=$(( INTEGRATION_COUNT > NON_COUNT ? INTEGRATION_COUNT - NON_COUNT : 0 ))
    fi
fi

if [ $JSON_MODE -eq 0 ]; then
    echo "Delivery (structured)        : ${DELIVERY:-[not declared]}"
    echo "Detected P0 Must-Have Count  : $P0_COUNT"
    echo "Detected Distinct Integrations: $INTEGRATION_COUNT"
fi

if [ "$P0_COUNT" -gt 25 ]; then
    TIER=4; REASON=">25 P0 features (Enterprise scope)"
elif [ "$P0_COUNT" -ge 16 ] && [ $TIER -lt 3 ]; then
    TIER=3; REASON="16-25 P0 features (Large Scale platform)"
elif [ "$P0_COUNT" -ge 6 ] && [ $TIER -lt 2 ]; then
    # 6-15 is the documented Medium band (SKILL.md:22-23, M01, M02, SCOPE_STATEMENT).
    # A `-ge 8` threshold made the documented 6-7 band unreachable.
    TIER=2; REASON="6-15 P0 features (Medium Scale)"
fi

# Sensitive data: structured yes/auth-only/no (no free-text matching).
# Standard login/session (auth-only) stays Small-compatible; sensitive PII/financial/medical (yes) elevates to Medium.
if echo "$SENSITIVE" | grep -qiE "^\s*(yes|ya|true)" 2>/dev/null; then
    if [ $TIER -lt 2 ]; then
        TIER=2; REASON="High-Water Mark: Personal/sensitive data requires privacy and security safeguards"
    fi
fi

if [ "$INTEGRATION_COUNT" -ge 1 ] && [ $TIER -lt 2 ]; then
    TIER=2; REASON="High-Water Mark: External integration/webhook elevates tier to Medium"
fi
if [ "$INTEGRATION_COUNT" -ge 6 ] && [ $TIER -lt 3 ]; then
    TIER=3; REASON="High-Water Mark: 6+ distinct integrations (heavy multi-vendor orchestration) elevate tier to Large"
fi

if [ -n "$SLA_REQ" ]; then
    if echo "$SLA_REQ" | grep -qiE "99\.99|four nines|five nines|24/7" 2>/dev/null; then
        TIER=4; REASON="High-Water Mark: High-availability SLA ($SLA_REQ) elevates tier to Enterprise"
    elif echo "$SLA_REQ" | grep -qiE "99\.9|zero[- ]downtime|high availability|\bHA\b" 2>/dev/null && [ $TIER -lt 3 ]; then
        TIER=3; REASON="High-Water Mark: Strict SLA ($SLA_REQ) elevates tier to Large"
    fi
fi

if [ -n "$ARCH_REQ" ] && echo "$ARCH_REQ" | grep -qiE "microservice|distributed|multi[- ]region|sharding" 2>/dev/null && [ $TIER -lt 3 ]; then
    TIER=3; REASON="High-Water Mark: Distributed architecture ($ARCH_REQ) elevates tier to Large"
fi

if echo "$BRANCH_HIER" | grep -qiE "^\s*(yes|ya|true|multi)" 2>/dev/null; then
    if [ $TIER -lt 3 ]; then
        TIER=3; REASON="High-Water Mark: Multi-branch/multi-tenant hierarchy elevates tier to Large"
    fi
fi

if echo "$COMPLIANCE" | grep -qiE "(^|[;|])[[:space:]]*formal assurance:[[:space:]]*(required|yes|mandatory)([[:space:]]*[-—:][[:space:]]*[^;|]+)?([;|]|$)" 2>/dev/null; then
    TIER=4; REASON="High-Water Mark: Explicit formal assurance obligation ($COMPLIANCE) elevates tier to Enterprise"
fi

FINAL_SCALE="small"
case $TIER in
    1) FINAL_SCALE="small" ;;
    2) FINAL_SCALE="medium" ;;
    3) FINAL_SCALE="large" ;;
    4) FINAL_SCALE="enterprise" ;;
esac

if [ $JSON_MODE -eq 0 ]; then
    echo "------------------------------------------------------"
    echo "Evaluated Scale   : $FINAL_SCALE"
    echo "Primary Rationale : $REASON"
fi

# --- SOLO CAPACITY GATE ---------------------------------------------------------
# Predicate 1 — NON-DELEGABLE, checked at EVERY tier (INTAKE_GATE Q6, SKILL.md and
# templates/essentials/SOLO_CAPACITY_RISK_ACCEPTANCE.md all say "at any size").
# Explicit formal external assurance obligations and legacy-core replacement both
# require a licensed third party: an audit certificate or vendor engagement nobody can
# self-issue. Declaring "I am ready to code solo" cannot substitute for a missing
# auditor, so this is a hard block regardless of tier and NO override file can open it.
# Regression: this predicate used to live inside the TIER>=3 branch, so a 12-P0 Medium
# ledger migration (legacy-core yes, no compliance) printed "Within solo capacity" and
# exited 0 — exactly the case the docs call "never solo coding, at any size".
NON_DELEGABLE=""
# (a) Explicit formal-assurance declaration, anywhere in the field (the intake template
# puts it after "baseline privacy (UU PDP);" but humans also write it first).
if echo "$COMPLIANCE" | grep -qiE "formal assurance:[[:space:]]*(required|yes|mandatory)" 2>/dev/null; then
    NON_DELEGABLE="explicit formal assurance obligation ($COMPLIANCE) — requires external assurance"
fi

# (b) Named statutory / sector certification obligations. A solo dev types the regulator,
# not the template's full sentence ("OJK", "POJK 11/2022", "ISO 27001", "PCI-DSS"). Missing
# these made a statutory project fall through to the *capacity* predicate, where a signed
# acceptance file turned exit 2 into exit 5 — a signature opening a gate only a licensed
# auditor can open. Baseline privacy (UU PDP) alone is deliberately NOT in this list:
# SKILL.md says baseline privacy duties need safeguards but do not alone trigger Enterprise.
if [ -z "$NON_DELEGABLE" ] && echo "$COMPLIANCE" | grep -qiE "(^|[^a-z])(ojk|pojk|bank[[:space:]]+indonesia|iso[[:space:]/_-]?27001|pci[[:space:]_-]?dss|soc[[:space:]_-]?2|hipaa|fda|(external|third[[:space:]-]?party)[[:space:]]+(audit|certification))([^a-z]|$)" 2>/dev/null; then
    NON_DELEGABLE="statutory/regulatory or certified assurance obligation ($COMPLIANCE) — requires a licensed external party"
fi
if echo "$LEGACY_CORE" | grep -qiE "^\s*(yes|ya|true)" 2>/dev/null; then
    NON_DELEGABLE="${NON_DELEGABLE:+$NON_DELEGABLE; }legacy-core replacement — requires vendor/legacy specialist"
fi

if [ -n "$NON_DELEGABLE" ]; then
    if [ $JSON_MODE -eq 1 ]; then
        emit_json_and_exit "BLOCKED_NON_DELEGABLE" "$NON_DELEGABLE" 2
    fi
    echo "------------------------------------------------------"
    echo "⛔ NON-DELEGABLE GATE: $FINAL_SCALE — the obligation cannot be discharged solo."
    echo "   Reason: $NON_DELEGABLE"
    echo "   MANDATORY REDIRECTION: Route to A-Series Advisory Lifecycle (A00-A04)."
    echo "   Allowed output: ENTERPRISE ARCHITECTURE & READINESS PACKAGE ONLY."
    echo "   This block is NOT overridable by a risk-acceptance file: a signature"
    echo "   cannot produce an audit certificate or a licensed vendor."
    echo "   Exit code: 2 (non-delegable — route to A00-A04 Advisory)."
    exit 2
fi

# Predicate 2 — CAPACITY-ONLY, Large tier and above. 16-25 P0 / multi-service (Large) or
# >25 P0 with no non-delegable obligation (Enterprise Phased Build). This is a schedule and
# quality risk: a multi-dev team (Team-Size >= 2) clears it directly (exit 0), or a solo
# developer may accept it in writing (exit 5) with a real person and date.
ACCEPTANCE_FILE="docs/pm/SOLO-CAPACITY-RISK-ACCEPTANCE.md"
[ -f "$ACCEPTANCE_FILE" ] || ACCEPTANCE_FILE="docs/pm/SOLO_CAPACITY_RISK_ACCEPTANCE.md"
if [ "$TIER" -ge 3 ]; then
    if [ "$TEAM_SIZE" -ge 2 ] 2>/dev/null; then
        team_conf_clean=$(echo "${TEAM_CONFIRMED_BY:-}" | tr -d '*\r' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
        if [ -z "$team_conf_clean" ] \
            || echo "$team_conf_clean" | grep -qiE "^\[.*\]|\[.*\]|your name|<.*>|^tbd$|^tba$|^name$|_\{3,\}|^$" \
            || echo "$team_conf_clean" | grep -qiE "$AI_MODEL_RE"; then
            if [ $JSON_MODE -eq 1 ]; then
                emit_json_and_exit "BLOCKED_CAPACITY" "Team-Size $TEAM_SIZE declared without valid human Team-Confirmed-By" 2
            fi
            echo "------------------------------------------------------"
            echo "⛔ SOLO CAPACITY GATE: Team-Size: $TEAM_SIZE declared without valid human confirmation."
            echo "   Team-Confirmed-By found: '${team_conf_clean:-<empty>}'."
            echo "   Add 'Team-Confirmed-By: <real human name>' (or 'Team-Roster: <names>') in $PROJECT_STATE."
            echo "   An AI agent may never self-declare a multi-dev team to bypass capacity limits."
            echo "   Exit code: 2 (blocked pending human confirmation of Team-Size)."
            exit 2
        fi
        if [ $JSON_MODE -eq 1 ]; then
            emit_json_and_exit "VIABLE" "Multi-dev team confirmed by $team_conf_clean" 0
        fi
        echo "------------------------------------------------------"
        echo "✅ Multi-dev team declared (Team-Size: $TEAM_SIZE, confirmed by: $team_conf_clean) — capacity gate cleared for $FINAL_SCALE."
        if [ "$TIER" -eq 4 ]; then
            echo "   Recommended: decompose >25 P0 into phased Release Waves (<=15 P0/wave) along M00-M13."
        fi
        exit 0
    fi
    if [ ! -f "$ACCEPTANCE_FILE" ]; then
        if [ $JSON_MODE -eq 1 ]; then
            emit_json_and_exit "BLOCKED_CAPACITY" "Missing written risk acceptance: $ACCEPTANCE_FILE" 2
        fi
        echo "------------------------------------------------------"
        echo "⛔ SOLO CAPACITY GATE: $FINAL_SCALE EXCEEDS SOLO DEVELOPER CAPACITY."
        echo "   No non-delegable obligation was declared, so this is a CAPACITY risk —"
        echo "   which the human may accept in writing (or declare Team-Size >= 2). Required: $ACCEPTANCE_FILE"
        if [ "$TIER" -eq 4 ]; then
            echo "   For >25 P0 without external assurance/legacy-core: split into Phased Release Waves (<=15 P0/wave)"
            echo "   to build along M00-M13, OR route to A00-A04 if acting strictly as Enterprise Advisor."
        fi
        echo "   Copy templates/essentials/SOLO_CAPACITY_RISK_ACCEPTANCE.md to $ACCEPTANCE_FILE and complete"
        echo "   Accepted-By (a real human) + Accepted-On (YYYY-MM-DD)."
        echo "   Exit code: 2 (blocked pending a written risk acceptance)."
        exit 2
    fi
    acc_by=$(grep -m1 -iE "^[[:space:]]*-?[[:space:]]*\**Accepted-By\**:" "$ACCEPTANCE_FILE" 2>/dev/null | sed 's/.*:[[:space:]]*//' | tr -d '*\r')
    acc_on=$(grep -m1 -iE "^[[:space:]]*-?[[:space:]]*\**Accepted-On\**:" "$ACCEPTANCE_FILE" 2>/dev/null | sed 's/.*:[[:space:]]*//' | tr -d '*\r')
    if [ -z "$acc_by" ] || echo "$acc_by" | grep -qiE "^\[.*\]|\[.*\]|your name|<.*>|^tbd$|^tba$|^name$|_\{3,\}|^$" \
        || echo "$acc_by" | grep -qiE "$AI_MODEL_RE" \
        || ! echo "$acc_on" | grep -qE "[0-9]{4}-[0-9]{2}-[0-9]{2}"; then
        if [ $JSON_MODE -eq 1 ]; then
            emit_json_and_exit "BLOCKED_CAPACITY" "Risk acceptance in $ACCEPTANCE_FILE is incomplete or holds placeholders" 2
        fi
        echo "------------------------------------------------------"
        echo "⛔ SOLO CAPACITY GATE: risk-acceptance is incomplete or holds placeholders."
        echo "   In $ACCEPTANCE_FILE: Accepted-By found: '${acc_by:-<empty>}', Accepted-On found: '${acc_on:-<empty>}'."
        echo "   A real human name and a real date (YYYY-MM-DD) are required. The AI agent"
        echo "   may draft this file but may never accept the risk on the human's behalf."
        echo "   Exit code: 2 (blocked pending a valid risk acceptance)."
        exit 2
    fi
    if [ $JSON_MODE -eq 1 ]; then
        emit_json_and_exit "CAPACITY_OVERRIDE" "Accepted-By: $acc_by on $acc_on" 5
    fi
    echo "------------------------------------------------------"
    echo "⚠️  SOLO CAPACITY OVERRIDE: $FINAL_SCALE — capacity risk accepted in writing."
    echo "   Accepted-By: $acc_by · Accepted-On: $acc_on"
    if [ "$TIER" -eq 4 ]; then
        echo "   Phased Build (>25 P0, capacity-only): deliver along M00-M13 in Release Waves (<=15 P0/wave)."
    else
        echo "   Phased coding proceeds solo under the recognised schedule/quality risk."
    fi
    echo "   Exit code: 5 (override accepted — gate continues, override is recorded)."
    exit 5
fi

if [ $JSON_MODE -eq 1 ]; then
    emit_json_and_exit "VIABLE" "Within solo capacity" 0
fi
echo "------------------------------------------------------"
echo "✅ Within solo capacity. Proceed with $FINAL_SCALE path."
exit 0
