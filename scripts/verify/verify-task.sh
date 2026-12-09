#!/usr/bin/env bash
# verify-task.sh — Per-task mechanical anti-slop, change-fence, and category gate.
#
# Why this exists: validate-gate.sh M06 only runs at the end of all sprints.
# Running this script immediately after EACH TODO task catches slop, hallucinations,
# change-fence drift, and category-specific defects before they spread to later tasks.
#
# Usage:
#   ./scripts/verify/verify-task.sh --audit-todo [path/to/TODO.md]
#   ./scripts/verify/verify-task.sh <TASK_ID> [--files f1,f2,...] [--allow-extra]
#
# Examples:
#   ./scripts/verify/verify-task.sh --audit-todo
#   ./scripts/verify/verify-task.sh M06-FE-02
#   ./scripts/verify/verify-task.sh M06-DB-01 --files prisma/migrations/001.sql
#
# Exit codes:
#   0 = PASS (zero blocking findings)
#   1 = FAIL (blocking anti-slop, change-fence, or category violation found)
#   2 = Usage error

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

TASK_ID=""
EXPLICIT_FILES=""
ALLOW_EXTRA=0
AUDIT_TODO=0
AUDIT_TODO_FILE="TODO.md"

while [ $# -gt 0 ]; do
    case "$1" in
        --audit-todo)
            AUDIT_TODO=1
            if [ -n "${2:-}" ] && [ "${2#-}" = "$2" ]; then
                shift
                AUDIT_TODO_FILE="$1"
            fi
            ;;
        --files)
            shift
            EXPLICIT_FILES="${1:-}"
            ;;
        --files=*)
            EXPLICIT_FILES="${1#*=}"
            ;;
        --allow-extra)
            ALLOW_EXTRA=1
            ;;
        -h|--help)
            echo "Usage: verify-task.sh --audit-todo [TODO.md]"
            echo "       verify-task.sh <TASK_ID> [--files f1,f2,...] [--allow-extra]"
            echo "Categories: M06-SETUP | M06-DB | M06-AUTH | M06-BE | M06-UI | M06-FE | M06-INT | M06-TEST | M06-GATE"
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            exit 2
            ;;
        *)
            if [ -z "$TASK_ID" ]; then
                TASK_ID="$1"
            else
                echo "Unexpected argument: $1" >&2
                exit 2
            fi
            ;;
    esac
    shift
done

FAILURES=0
WARNINGS=0

pass_msg() { printf "  ${GREEN}✓${NC} %s\n" "$1"; }
warn_msg() { printf "  ${YELLOW}⚠${NC} %s\n" "$1"; WARNINGS=$((WARNINGS + 1)); }
fail_msg() { printf "  ${RED}✗${NC} %s\n" "$1"; FAILURES=$((FAILURES + 1)); }

# ----------------------------------------------------------------------------
# MODE 0: --audit-todo (M06 STEP 5 Pre-Approval Structural Audit of TODO.md)
# ----------------------------------------------------------------------------
if [ "$AUDIT_TODO" -eq 1 ]; then
    echo -e "${BLUE}============================================================${NC}"
    echo -e "${BLUE}  TODO.md Pre-Approval Structural Audit (M06 STEP 5)${NC}"
    echo -e "${BLUE}============================================================${NC}"
    if [ ! -s "$AUDIT_TODO_FILE" ]; then
        fail_msg "TODO file missing or empty: ${AUDIT_TODO_FILE}"
        exit 1
    fi

    # 1. Unfilled Command Map / template placeholders
    unfilled="$(grep -nE '<(skill-dir|db-dir|be-dir|ui-dir|fe-dir|dev-cmd|base-url|typecheck-cmd|test-cmd|build-cmd|stack \+ exact version)>' "$AUDIT_TODO_FILE" 2>/dev/null | head -5 || true)"
    if [ -n "$unfilled" ]; then
        fail_msg "Unfilled stack/path placeholders left in ${AUDIT_TODO_FILE}:"
        printf '%s\n' "$unfilled" | sed 's/^/       /'
    else
        pass_msg "Zero unfilled stack/command placeholders in ${AUDIT_TODO_FILE}"
    fi

    # 2. Live Execution Pointer for fresh chat resume
    if grep -qiE 'Next Task\*\*:' "$AUDIT_TODO_FILE" 2>/dev/null; then
        pass_msg "Live Execution Pointer (§0.1 Next Task) present for fresh-chat resume"
    else
        fail_msg "Missing §0.1 Live Execution Pointer (**Next Task**:) — fresh chats will lose track of active task"
    fi

    # 3. Sprint order: DB must appear before AUTH when both exist
    first_db="$(grep -nE '^[[:space:]]*-[[:space:]]*\[[ xX~!]\]\s*\**M06-DB-[0-9]+' "$AUDIT_TODO_FILE" | head -1 | cut -d: -f1 || true)"
    first_auth="$(grep -nE '^[[:space:]]*-[[:space:]]*\[[ xX~!]\]\s*\**M06-AUTH-[0-9]+' "$AUDIT_TODO_FILE" | head -1 | cut -d: -f1 || true)"
    if [ -n "$first_db" ] && [ -n "$first_auth" ]; then
        if [ "$first_db" -lt "$first_auth" ]; then
            pass_msg "Sprint dependency order valid: M06-DB (line ${first_db}) precedes M06-AUTH (line ${first_auth})"
        else
            fail_msg "Broken dependency order: M06-AUTH (line ${first_auth}) appears BEFORE M06-DB (line ${first_db}) — create users/roles tables first!"
        fi
    fi

    # 4. Core categories + M06-SETUP-03 Specs Pre-Read
    for cat in SETUP DB BE FE; do
        if grep -qiE "M06-${cat}-[0-9]+|M06-${cat}:[[:space:]]*N/A" "$AUDIT_TODO_FILE" 2>/dev/null; then
            pass_msg "Category M06-${cat} present"
        else
            fail_msg "Missing category M06-${cat}-xx (or explicit 'M06-${cat}: N/A — <reason>')"
        fi
    done
    if grep -qiE "M06-SETUP-[0-9]+.*(Pre-Read|Specs)" "$AUDIT_TODO_FILE" 2>/dev/null; then
        pass_msg "Mandatory M06-SETUP Specs Pre-Read task present"
    else
        fail_msg "Missing mandatory M06-SETUP-03 Specs Pre-Read task"
    fi

    # 5. Anti-bundling: 1-to-1 SITEMAP SCR-xx parity
    sitemap_f=""
    [ -f "docs/specs/SITEMAP.md" ] && sitemap_f="docs/specs/SITEMAP.md"
    [ -z "$sitemap_f" ] && [ -f "SITEMAP.md" ] && sitemap_f="SITEMAP.md"
    if [ -n "$sitemap_f" ]; then
        scr_cnt="$(grep -oE 'SCR-([A-Z]+-)?[0-9]+' "$sitemap_f" | sort -u | wc -l | tr -d ' ')"
        fe_cnt="$(grep -cE '^[[:space:]]*-[[:space:]]*\[[ xX~!]\]\s*\**M06-FE-[0-9]+' "$AUDIT_TODO_FILE" || true)"
        fe_cnt="$(echo "$fe_cnt" | tr -d ' ')"
        if [ "${scr_cnt:-0}" -ge 1 ] && [ "${fe_cnt:-0}" -lt "${scr_cnt:-0}" ]; then
            fail_msg "Lazy FE bundling detected: SITEMAP defines ${scr_cnt} screens, but TODO only has ${fe_cnt} M06-FE tasks (1-to-1 required)"
        elif [ "${scr_cnt:-0}" -ge 1 ]; then
            pass_msg "1-to-1 SITEMAP parity satisfied (${fe_cnt} M06-FE tasks for ${scr_cnt} SCR-xx screens)"
        fi
    fi

    # 6. Per-task field completeness (Files, Read First, Verify, Expected, Human Check, Exports / Handoff; + API / Data Binding on FE)
    field_issues="$(awk '
        function flush() {
            if (tid == "") return
            miss = ""
            if (!has_files)   miss = miss " Files"
            if (!has_read)    miss = miss " Read-First"
            if (!has_verify)  miss = miss " Verify"
            if (!has_exp)     miss = miss " Expected"
            if (!has_human)   miss = miss " Human-Check"
            if (!has_exports) miss = miss " Exports/Handoff"
            if (is_fe && !has_api) miss = miss " API/Data-Binding"
            if (miss != "") print tid ": missing" miss
        }
        /^[[:space:]]*-[[:space:]]*\[[ xX~!]\][[:space:]]*\**M06-[A-Z]+-[0-9A-Z]+/ {
            flush()
            match($0, /M06-[A-Z]+-[0-9A-Z]+/)
            tid = substr($0, RSTART, RLENGTH)
            is_fe = (index(tid, "M06-FE-") == 1)
            has_files=0; has_read=0; has_verify=0; has_exp=0; has_human=0; has_exports=0; has_api=0
            next
        }
        tid != "" {
            if ($0 ~ /\*\*Files\*\*:/)                has_files=1
            if ($0 ~ /\*\*Read First\*\*:/)           has_read=1
            if ($0 ~ /\*\*Verify\*\*:/)               has_verify=1
            if ($0 ~ /\*\*Expected\*\*:/)             has_exp=1
            if ($0 ~ /\*\*Human Check\*\*:/)          has_human=1
            if ($0 ~ /\*\*Exports \/ Handoff\*\*:/)   has_exports=1
            if ($0 ~ /\*\*API \/ Data Binding\*\*:/)  has_api=1
        }
        END { flush() }
    ' "$AUDIT_TODO_FILE")"
    if [ -n "$field_issues" ]; then
        fail_msg "Task block(s) missing mandatory anti-hallucination fields:"
        printf '%s\n' "$field_issues" | head -10 | sed 's/^/       /'
    else
        pass_msg "All M06 task blocks contain mandatory fields (Files, Read First, Verify, Expected, Human Check, Exports/Handoff, FE API Binding)"
    fi

    echo ""
    echo -e "${BLUE}============================================================${NC}"
    if [ "$FAILURES" -eq 0 ]; then
        echo -e "${GREEN}✅ TODO AUDIT PASSED (${AUDIT_TODO_FILE} is ready for human approval & Sprint 0)${NC}"
        exit 0
    else
        echo -e "${RED}❌ TODO AUDIT FAILED (${FAILURES} structural defect(s) — fix ${AUDIT_TODO_FILE} before coding)${NC}"
        exit 1
    fi
fi

if [ -z "$TASK_ID" ]; then
    echo "Usage: verify-task.sh --audit-todo [TODO.md]" >&2
    echo "       verify-task.sh <TASK_ID> [--files f1,f2,...] [--allow-extra]" >&2
    echo "Example: verify-task.sh M06-FE-02" >&2
    exit 2
fi

TASK_ID_UPPER="$(printf '%s' "$TASK_ID" | tr '[:lower:]' '[:upper:]')"
CATEGORY=""
case "$TASK_ID_UPPER" in
    M06-SETUP-*) CATEGORY="SETUP" ;;
    M06-AUTH-*)  CATEGORY="AUTH" ;;
    M06-DB-*)    CATEGORY="DB" ;;
    M06-BE-*)    CATEGORY="BE" ;;
    M06-UI-*)    CATEGORY="UI" ;;
    M06-FE-*)    CATEGORY="FE" ;;
    M06-INT-*)   CATEGORY="INT" ;;
    M06-TEST-*)  CATEGORY="TEST" ;;
    M06-GATE-*)  CATEGORY="GATE" ;;
    *)           CATEGORY="GENERAL" ;;
esac

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  Per-Task Mechanical Verification: ${TASK_ID_UPPER} (${CATEGORY})${NC}"
echo -e "${BLUE}============================================================${NC}"

# Locate TODO.md (live root primary, legacy fallback)
TODO_FILE=""
if [ -f "TODO.md" ]; then
    TODO_FILE="TODO.md"
elif [ -f "docs/harness-root/TODO.md" ]; then
    TODO_FILE="docs/harness-root/TODO.md"
fi

# Extract declared `Files:` patterns for this TASK_ID AND for previously completed `[x]` tasks
# (so humans who commit per Sprint instead of per task do not hit false-positive Change Fence errors).
DECLARED_PATTERNS=""
COMPLETED_PATTERNS=""
if [ -n "$TODO_FILE" ]; then
    task_block="$(awk -v id="$TASK_ID_UPPER" '
        BEGIN { found=0 }
        /^[[:space:]]*-[[:space:]]*\[[ xX~!]\]/ {
            if (found) exit
            if (index(toupper($0), id) > 0) { found=1; next }
        }
        found { print }
    ' "$TODO_FILE")"
    if [ -n "$task_block" ]; then
        files_line="$(printf '%s\n' "$task_block" | grep -iE '^[[:space:]]*-[[:space:]]*\*\*Files\*\*:' | head -1 || true)"
        if [ -n "$files_line" ]; then
            # Extract backtick-delimited paths/globs from the Files line
            DECLARED_PATTERNS="$(printf '%s\n' "$files_line" | grep -oE '`[^`]+`' | tr -d '`' | tr '\n' ' ' || true)"
        fi
    else
        warn_msg "Task ${TASK_ID_UPPER} not found in ${TODO_FILE} (skipping TODO Change Fence lookup)"
    fi
    completed_lines="$(awk -v id="$TASK_ID_UPPER" '
        /^[[:space:]]*-[[:space:]]*\[[xX]\]/ { in_done = (index(toupper($0), id) == 0); next }
        /^[[:space:]]*-[[:space:]]*\[[ ~!]\]/ { in_done = 0; next }
        in_done && /^[[:space:]]*-[[:space:]]*\*\*Files\*\*:/ { print }
    ' "$TODO_FILE")"
    if [ -n "$completed_lines" ]; then
        COMPLETED_PATTERNS="$(printf '%s\n' "$completed_lines" | grep -oE '`[^`]+`' | tr -d '`' | tr '\n' ' ' || true)"
    fi
fi

# Collect files to inspect (-uall expands untracked directories so new folders are fully scanned)
CHANGED_FILES=""
if [ -n "$EXPLICIT_FILES" ]; then
    CHANGED_FILES="$(printf '%s' "$EXPLICIT_FILES" | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$' || true)"
elif git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    CHANGED_FILES="$(git status --porcelain -uall 2>/dev/null | sed -E 's/^.. //' | sed -E 's/.* -> //' | tr -d '"' | sort -u || true)"
elif [ -n "$DECLARED_PATTERNS" ]; then
    # Non-git fallback: resolve declared paths/globs on disk
    for pat in $DECLARED_PATTERNS; do
        for match in $pat; do
            if [ -f "$match" ]; then
                CHANGED_FILES="${CHANGED_FILES}${match}"$'\n'
            elif [ -d "$match" ]; then
                found_sub="$(find "$match" -maxdepth 4 -type f 2>/dev/null || true)"
                [ -n "$found_sub" ] && CHANGED_FILES="${CHANGED_FILES}${found_sub}"$'\n'
            fi
        done
    done
    CHANGED_FILES="$(printf '%s' "$CHANGED_FILES" | sed 's|^\./||' | grep -v '^$' | sort -u || true)"
fi

# Normalize leading ./
CHANGED_FILES="$(printf '%s\n' "$CHANGED_FILES" | sed 's|^\./||' | grep -v '^$' | sort -u || true)"

is_bookkeeping_file() {
    case "$1" in
        TODO.md|VERIFY_LOCAL.md|RUNBOOK_LOCAL.md|AI_REVIEW_LOG.md|DEVELOPMENT_PROGRESS_TRACKER.md|docs/pm/PROJECT_STATE.md|artifacts/*)
            return 0 ;;
        *)
            return 1 ;;
    esac
}

is_code_file() {
    case "$1" in
        *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.vue|*.svelte|*.astro|*.php|*.py|*.go|*.rb|*.rs|*.cs|*.java|*.kt|*.dart|*.html|*.css|*.scss|*.sql)
            return 0 ;;
        *)
            return 1 ;;
    esac
}

is_ui_file() {
    case "$1" in
        *.tsx|*.jsx|*.vue|*.svelte|*.astro|*.blade.php|*.html)
            return 0 ;;
        *)
            return 1 ;;
    esac
}

is_test_file() {
    case "$1" in
        *.test.*|*.spec.*|tests/*|__tests__/*|*/__tests__/*|*/tests/*)
            return 0 ;;
        *)
            return 1 ;;
    esac
}

matches_pattern_list() {
    local file="$1"
    local list="$2"
    local pat=""
    for pat in $list; do
        # Strip leading ./ from pattern
        pat="${pat#./}"
        # Handle directory patterns ending with / or /*
        case "$pat" in
            */)
                case "$file" in
                    "${pat}"*) return 0 ;;
                esac
                ;;
            *'/*'*)
                local prefix="${pat%%\**}"
                case "$file" in
                    "${prefix}"*) return 0 ;;
                esac
                ;;
            *'*'*)
                # shellcheck disable=SC2254
                case "$file" in
                    $pat) return 0 ;;
                esac
                ;;
            *)
                if [ "$file" = "$pat" ] || [ "${file#"${pat}/"}" != "$file" ]; then
                    return 0
                fi
                ;;
        esac
    done
    return 1
}

matches_declared_fence() {
    matches_pattern_list "$1" "$DECLARED_PATTERNS"
}

matches_completed_fence() {
    [ -n "$COMPLETED_PATTERNS" ] && matches_pattern_list "$1" "$COMPLETED_PATTERNS"
}

# ----------------------------------------------------------------------------
# LAYER 1: Change Fence Check
# ----------------------------------------------------------------------------
echo ""
echo "[1/3] Change Fence Check"
PRIOR_DONE_SKIPPED=0
if [ -z "$CHANGED_FILES" ]; then
    warn_msg "No changed or explicit files detected to scan (pass --files f1,f2 if verifying committed code)"
elif [ -z "$DECLARED_PATTERNS" ]; then
    warn_msg "No backticked Files: list found for ${TASK_ID_UPPER} in TODO.md (skipping strict fence match)"
else
    fence_violations=""
    while IFS= read -r f; do
        [ -z "$f" ] && continue
        [ -f "$f" ] || continue
        is_bookkeeping_file "$f" && continue
        if matches_declared_fence "$f"; then
            continue
        elif [ -z "$EXPLICIT_FILES" ] && matches_completed_fence "$f"; then
            PRIOR_DONE_SKIPPED=$((PRIOR_DONE_SKIPPED + 1))
            continue
        else
            fence_violations="${fence_violations} ${f}"
        fi
    done <<< "$CHANGED_FILES"
    if [ "$PRIOR_DONE_SKIPPED" -gt 0 ]; then
        echo "  [INFO] Allowed ${PRIOR_DONE_SKIPPED} uncommitted file(s) already owned by prior [x] task(s)"
    fi
    if [ -n "$fence_violations" ]; then
        if [ "$ALLOW_EXTRA" -eq 1 ]; then
            warn_msg "Files outside ${TASK_ID_UPPER} Files: fence (allowed via --allow-extra):${fence_violations}"
        else
            fail_msg "Change Fence violation — file(s) edited outside ${TASK_ID_UPPER} Files: (${DECLARED_PATTERNS}):${fence_violations}"
        fi
    else
        pass_msg "All touched files stay within ${TASK_ID_UPPER} Change Fence"
    fi
fi

# ----------------------------------------------------------------------------
# LAYER 2: Universal Anti-Slop Scan on Touched Code Files
# ----------------------------------------------------------------------------
echo ""
echo "[2/3] Universal Anti-Slop Scan"
CODE_COUNT=0
SLOP_FOUND=0

scan_pattern() {
    local file="$1"
    local label="$2"
    local regex="$3"
    local hits=""
    hits="$(grep -nE "$regex" "$file" 2>/dev/null | head -3 || true)"
    if [ -n "$hits" ]; then
        fail_msg "${label} in ${file}:"
        printf '%s\n' "$hits" | sed 's/^/       /'
        SLOP_FOUND=1
    fi
}

if [ -n "$CHANGED_FILES" ]; then
    while IFS= read -r f; do
        [ -z "$f" ] && continue
        [ -f "$f" ] || continue
        is_code_file "$f" || continue
        CODE_COUNT=$((CODE_COUNT + 1))

        # Type suppressions (always forbidden)
        scan_pattern "$f" "Type suppression (@ts-ignore/@ts-nocheck/@ts-expect-error)" "@ts-(ignore|nocheck|expect-error)"
        scan_pattern "$f" "Unsafe 'any' escape hatch" "(as[[:space:]]+any([^A-Za-z0-9_]|$)|:[[:space:]]*any([^A-Za-z0-9_]|$))"

        # Empty catch blocks
        scan_pattern "$f" "Empty catch block (silent failure)" "catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}"

        # Hardcoded live credentials / private keys
        scan_pattern "$f" "Potential hardcoded live secret/key" "(sk_live_[A-Za-z0-9]{10,}|pk_live_[A-Za-z0-9]{10,}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----)"

        # Non-test runtime & placeholder slop
        if ! is_test_file "$f"; then
            scan_pattern "$f" "Debug console.log / debugger leftover" "(console\.log\(|^[[:space:]]*debugger;?)"
            scan_pattern "$f" "Native browser dialog (use Toast/Dialog modal)" "window\.(alert|confirm|prompt)\("
            scan_pattern "$f" "Placeholder slop (Lorem ipsum / example.com / John Doe / dead href='#')" "(Lorem ipsum|example\.com|John Doe|Jane Doe|href=[\"']#[\"'])"
            scan_pattern "$f" "Dummy/hardcoded placeholder UUID in production code" "(11111111-1111-1111-1111-111111111111|00000000-0000-0000-0000-000000000000)"
        fi

        # Leaked internal IDs in rendered UI text (comments/attributes allowed for traceability)
        if is_ui_file "$f" && ! is_test_file "$f"; then
            scan_pattern "$f" "Internal ID leaked in user-facing UI text" ">[^<]*\b(SCR-[A-Z0-9-]+|REQ-[0-9]+|M06-[A-Z]+-[0-9]+)\b"
        fi
    done <<< "$CHANGED_FILES"
fi

if [ "$CODE_COUNT" -eq 0 ]; then
    pass_msg "No code files in diff to scan (non-code task or no changes)"
elif [ "$SLOP_FOUND" -eq 0 ]; then
    pass_msg "Zero universal anti-slop defects across ${CODE_COUNT} code file(s)"
fi

# ----------------------------------------------------------------------------
# LAYER 3: Category-Specific Mechanical Checks
# ----------------------------------------------------------------------------
echo ""
echo "[3/3] Category-Specific Checks (${CATEGORY})"

case "$CATEGORY" in
    SETUP)
        if [ -f "AGENTS.md" ]; then
            agents_sz="$(wc -c < "AGENTS.md" | tr -d ' ')"
            if [ "${agents_sz:-0}" -ge 500 ]; then
                pass_msg "Live ./AGENTS.md present at root (${agents_sz}B)"
            else
                fail_msg "./AGENTS.md is too small (${agents_sz}B < 500B) — looks like un-upgraded framework boilerplate"
            fi
        else
            fail_msg "./AGENTS.md missing from project root"
        fi
        if [ -d "_scaffold" ]; then
            fail_msg "Temporary _scaffold/ directory still exists — finish merging into ./ and delete _scaffold/"
        else
            pass_msg "No leftover _scaffold/ directory"
        fi
        ;;

    AUTH)
        auth_checked=0
        if [ -n "$CHANGED_FILES" ]; then
            while IFS= read -r f; do
                [ -z "$f" ] || [ ! -f "$f" ] && continue
                is_code_file "$f" || continue
                auth_checked=$((auth_checked + 1))
                scan_pattern "$f" "Insecure cookie flag (httpOnly: false)" "httpOnly[[:space:]]*:[[:space:]]*false"
                scan_pattern "$f" "Plaintext password equality comparison" "password[[:space:]]*===|===?[[:space:]]*user\.password([^_]|$)"
            done <<< "$CHANGED_FILES"
        fi
        if [ "$auth_checked" -gt 0 ] && [ "$FAILURES" -eq 0 ]; then
            pass_msg "Auth security scan clean across ${auth_checked} file(s)"
        elif [ "$auth_checked" -eq 0 ]; then
            warn_msg "No auth code files in diff; remember to prove 401 (unauth) & 403 (wrong role) in Verify"
        fi
        ;;

    DB)
        # Check for floating-point money columns in touched SQL/schema files
        if [ -n "$CHANGED_FILES" ]; then
            while IFS= read -r f; do
                [ -z "$f" ] || [ ! -f "$f" ] && continue
                case "$f" in
                    *.sql|*.prisma|*migration*|*schema*)
                        scan_pattern "$f" "Floating-point type on money/price/amount column (use BIGINT or NUMERIC/DECIMAL)" "(amount|price|total|balance|salary|tax|cost|fee|subtotal)[A-Za-z0-9_]*[[:space:]]+(FLOAT|DOUBLE|REAL|Float)\b"
                        ;;
                esac
            done <<< "$CHANGED_FILES"
        fi
        # Check real-DB probes in artifacts/final-evidence.md
        if [ -f "artifacts/final-evidence.md" ]; then
            db_missing=""
            grep -qiE 'migrate[^a-z0-9]*down|migration[^a-z0-9]*down|db:rollback|\brollback\b' artifacts/final-evidence.md 2>/dev/null || db_missing="${db_missing} migrate-down"
            grep -qiE 'COUNT\(' artifacts/final-evidence.md 2>/dev/null || db_missing="${db_missing} seeder-COUNT(*)"
            grep -qiE 'EXPLAIN' artifacts/final-evidence.md 2>/dev/null || db_missing="${db_missing} EXPLAIN"
            if [ -n "$db_missing" ]; then
                fail_msg "artifacts/final-evidence.md missing real-DB probe(s):${db_missing}"
            else
                pass_msg "artifacts/final-evidence.md contains real-DB probes (migrate-down, COUNT, EXPLAIN)"
            fi
        else
            fail_msg "artifacts/final-evidence.md missing — M06-DB tasks require real-DB probe output (migrate up->down->up, seed 2x COUNT(*), EXPLAIN)"
        fi
        ;;

    BE|INT)
        be_checked=0
        webhook_touched=0
        webhook_guarded=0
        if [ -n "$CHANGED_FILES" ]; then
            while IFS= read -r f; do
                [ -z "$f" ] || [ ! -f "$f" ] && continue
                is_code_file "$f" || continue
                be_checked=$((be_checked + 1))
                scan_pattern "$f" "Possible raw SQL string interpolation (use parameterized queries)" "(SELECT|INSERT|UPDATE|DELETE)[[:space:]][^\"'\`]*\\\$\{"
                if [ "$CATEGORY" = "INT" ]; then
                    case "$f" in
                        *webhook*|*callback*|*payment*)
                            webhook_touched=1
                            if grep -qiE "(hmac|signature|verifySignature|timingSafeEqual|idempoten|event_id|eventId|x-callback-token|stripe-signature)" "$f" 2>/dev/null; then
                                webhook_guarded=1
                            fi
                            ;;
                    esac
                fi
            done <<< "$CHANGED_FILES"
        fi
        if [ "$CATEGORY" = "INT" ] && [ "$webhook_touched" -eq 1 ] && [ "$webhook_guarded" -eq 0 ]; then
            fail_msg "Webhook/payment handler modified without visible signature/HMAC or idempotency guard"
        fi
        if [ "$be_checked" -gt 0 ] && [ "$FAILURES" -eq 0 ]; then
            pass_msg "${CATEGORY} static checks clean across ${be_checked} file(s)"
        elif [ "$be_checked" -eq 0 ]; then
            warn_msg "No ${CATEGORY} code files in diff to scan"
        fi
        ;;

    UI|FE)
        if [ -f "DESIGN.md" ] || [ -f "docs/harness-root/DESIGN.md" ]; then
            pass_msg "DESIGN.md tokens source present"
        else
            fail_msg "./DESIGN.md missing from project root"
        fi
        ui_count=0
        if [ -n "$CHANGED_FILES" ]; then
            while IFS= read -r f; do
                [ -z "$f" ] || [ ! -f "$f" ] && continue
                is_ui_file "$f" || continue
                ui_count=$((ui_count + 1))
                scan_pattern "$f" "Inline <style> block in UI component/screen (use DESIGN.md tokens & shared styles)" "<style([[:space:]>]|$)"
                if ! is_test_file "$f"; then
                    scan_pattern "$f" "Hardcoded mock/dummy data array in production UI (wire real BE endpoint per API / Data Binding)" "(const|let|var)[[:space:]]+(mock|MOCK_|dummy|DUMMY_|fake|FAKE_)[A-Za-z0-9_]*[[:space:]]*=[[:space:]]*\["
                fi
            done <<< "$CHANGED_FILES"
        fi
        # Run uiux_audit.py --mode app if available and src/ or app/ exists
        AUDIT_SCRIPT="$FRAMEWORK_ROOT/scripts/design/uiux_audit.py"
        PY_BIN=""
        if command -v python3 >/dev/null 2>&1; then
            PY_BIN="python3"
        elif command -v python >/dev/null 2>&1; then
            PY_BIN="python"
        fi
        AUDIT_TARGET=""
        for cand_ui in src app resources/views templates web; do
            if [ -d "$cand_ui" ]; then
                AUDIT_TARGET="$cand_ui"
                break
            fi
        done
        if [ -n "$PY_BIN" ] && [ -f "$AUDIT_SCRIPT" ] && [ -n "$AUDIT_TARGET" ] && [ "$ui_count" -gt 0 ]; then
            audit_out="$("$PY_BIN" "$AUDIT_SCRIPT" "$AUDIT_TARGET" --mode app --fail-on noticeable 2>&1)"
            audit_rc=$?
            if [ "$audit_rc" -eq 0 ]; then
                pass_msg "uiux_audit.py (${AUDIT_TARGET}/ --mode app --fail-on noticeable) passed"
            else
                fail_msg "uiux_audit.py (${AUDIT_TARGET}/ --mode app --fail-on noticeable) reported violations:"
                printf '%s\n' "$audit_out" | tail -n 15 | sed 's/^/       /'
            fi
        elif [ "$ui_count" -eq 0 ]; then
            warn_msg "No UI files in diff to audit"
        fi
        ;;

    TEST|GATE)
        if [ "$CATEGORY" = "GATE" ] && [ -f "artifacts/final-evidence.md" ]; then
            EVID_SCRIPT="$FRAMEWORK_ROOT/scripts/verify/check_evidence.py"
            PY_BIN=""
            command -v python3 >/dev/null 2>&1 && PY_BIN="python3"
            [ -z "$PY_BIN" ] && command -v python >/dev/null 2>&1 && PY_BIN="python"
            if [ -n "$PY_BIN" ] && [ -f "$EVID_SCRIPT" ]; then
                if "$PY_BIN" "$EVID_SCRIPT" . --report artifacts/final-evidence.md >/dev/null 2>&1; then
                    pass_msg "check_evidence.py passed for artifacts/final-evidence.md"
                else
                    fail_msg "check_evidence.py failed — run: ${PY_BIN} scripts/verify/check_evidence.py . --report artifacts/final-evidence.md"
                fi
            fi
        else
            pass_msg "${CATEGORY} baseline checks complete"
        fi
        ;;

    *)
        pass_msg "General task checks complete"
        ;;
esac

echo ""
echo -e "${BLUE}============================================================${NC}"
if [ "$FAILURES" -eq 0 ]; then
    echo -e "${GREEN}✅ VERIFY-TASK PASSED: ${TASK_ID_UPPER} (0 failures, ${WARNINGS} warning(s))${NC}"
    echo "   Next: run the task's functional Verify command, report raw Evidence, and STOP for Human Check."
    exit 0
else
    echo -e "${RED}❌ VERIFY-TASK FAILED: ${TASK_ID_UPPER} (${FAILURES} failure(s), ${WARNINGS} warning(s))${NC}"
    echo "   Fix every failure above before requesting Human Check or marking [x]."
    exit 1
fi
