#!/usr/bin/env bash
# Gate: M07 — extracted from validate-gate.sh (verbatim body).
# Sourced by the dispatcher; do NOT execute directly.
# Shared helpers (check_required/check_optional/check_intake_gate/...) come
# from ../lib/checks.sh, which the dispatcher sources before this file.

# --- gate_M07 ------------------------------------------------------
gate_M07() {
    echo "=== M07: Quality Assurance & SIT Gate Checklist (medium+ only) ==="
    # NOTE: Small scale does NOT run M07; security is folded into M06.
    is_m07_waived=0
    if is_small_scale; then
        echo "  [INFO] Small Scale detected: M07 QA & SIT is WAIVED (Security absorbed in M06, UAT in M09-LITE)."
        is_m07_waived=1
    fi

    if [ $is_m07_waived -eq 1 ]; then
        check_optional "docs/qa/SIT_WORKBOOK.md"
    else
    check_required "docs/qa/SIT_WORKBOOK.md"
    check_sections "docs/qa/SIT_WORKBOOK.md" \
        "PART I: SIT TEST PLAN" \
        "PART II: SIT REPORT" \
        "Third-Party Integration" \
        "Load & Concurrency Test" \
        "Core Web Vitals" \
        "Native Mobile QA" \
        "Sign-Off"
    check_section_content "docs/qa/SIT_WORKBOOK.md" \
        "PART I: SIT TEST PLAN" \
        "PART II: SIT REPORT" \
        "Third-Party Integration" \
        "Load & Concurrency Test" \
        "Core Web Vitals" \
        "Native Mobile QA" \
        "Sign-Off"
    # Anti-vibe-code polish audit (medium+): 38 tells must be checked on the deployed URL.
    if [ -f "docs/qa/POLISH_AUDIT.md" ]; then
        polish_content=$(cat "docs/qa/POLISH_AUDIT.md" 2>/dev/null || true)
        if echo "$polish_content" | grep -qiE "NOT READY|BLOCKED[[:space:]]*\("; then
            echo "  ❌ POLISH_AUDIT.md reports NOT READY / BLOCKED (blocking tells still open)!"
            GATE_FAILED=1
        elif echo "$polish_content" | grep -qE "\[name\]|\[YYYY-MM-DD\]|\[BRAND_HEX\]|\[PENDING"; then
            echo "  ❌ POLISH_AUDIT.md still contains unresolved template placeholders ([name]/[YYYY-MM-DD]/[BRAND_HEX]/[PENDING])!"
            GATE_FAILED=1
        elif echo "$polish_content" | grep -qiE "Real-device pass[^:]*:[[:space:]]*pending"; then
            echo "  ❌ POLISH_AUDIT.md still has 'Real-device pass: pending' — a human must complete the real-phone check before M07 sign-off!"
            GATE_FAILED=1
        elif echo "$polish_content" | grep -qE "\|[[:space:]]*\**FAIL\**[[:space:]]*\|"; then
            echo "  ❌ POLISH_AUDIT.md still contains FAIL row(s) — fix or disposition all failing tells before declaring READY!"
            GATE_FAILED=1
        elif echo "$polish_content" | grep -qiE "READY \(0 blocking tells\)|READY FOR (CLIENT )?UAT|0 blocking"; then
            # A claim of zero blocking tells is only meaningful next to what was inspected: the
            # deployed URL and the tell inventory. Prose that says "0 blocking" in passing proves
            # nothing, because it names neither the target nor the checklist.
            polish_url_ok=0
            polish_tells_ok=0
            echo "$polish_content" | grep -qiE "https?://[a-zA-Z0-9.-]+\.[a-z]{2,}" && polish_url_ok=1
            tell_rows=$(echo "$polish_content" | grep -cE '^[[:space:]]*\|[^|]+\|[^|]+\|' || true)
            [ "${tell_rows:-0}" -ge 5 ] && polish_tells_ok=1
            if [ "$polish_url_ok" -ne 1 ]; then
                echo "  ❌ POLISH_AUDIT.md claims READY but names no deployed URL - the audit must record the URL it inspected."
                GATE_FAILED=1
            elif [ "$polish_tells_ok" -ne 1 ]; then
                echo "  ❌ POLISH_AUDIT.md claims READY but has no tell-by-tell table (${tell_rows} row(s)) - state each tell's verdict."
                GATE_FAILED=1
            else
                echo "  ✅ POLISH_AUDIT.md attests 0 blocking tells (ready) against a named URL"
            fi
        else
            echo "  ❌ POLISH_AUDIT.md missing explicit READY attestation (0 blocking tells)!"
            GATE_FAILED=1
        fi
    else
        echo "  ❌ docs/qa/POLISH_AUDIT.md (MISSING: run the 38-tell anti-vibe-code audit on the deployed URL)"
        GATE_FAILED=1
    fi
    # Content verification (BLOCKER): workbook must attest a real PASS, not FAILED / NOT EXECUTED.
    if [ -f "docs/qa/SIT_WORKBOOK.md" ]; then
        sit_content=$(cat "docs/qa/SIT_WORKBOOK.md" 2>/dev/null || true)
        if echo "$sit_content" | grep -qE "\[Your Name\]|\[Application Name\]|\[client-domain\]|\[e\.g\.|\[git-hash\]|\[YYYY-MM-DD\]|\[Total\]|\[ID\]|\[count\]|\[calculate\]|\[record after execution\]|\[PASS / N/A \+ reason\]|\[observed % / N/A with reason\]|\[SIT PASS / NOT READY"; then
            echo "  ❌ SIT_WORKBOOK.md still contains unresolved template placeholders ([...])! Fill in real execution results."
            GATE_FAILED=1
        elif echo "$sit_content" | grep -qiE "NOT EXECUTED|NOT PASSED|NOT TESTED|Final Testing Status[^:]*:[[:space:]]*.*NOT READY|Status[[:space:]]*:[[:space:]]*FAIL|Testing Status[[:space:]]*:[[:space:]]*FAIL"; then
            echo "  ❌ SIT_WORKBOOK.md reports a FAILED / NOT EXECUTED status! SIT must PASS before Client UAT."
            GATE_FAILED=1
        elif echo "$sit_content" | grep -qiE "Final Testing Status[^:]*:[[:space:]]*\**SIT PASS"; then
            echo "  ✅ SIT_WORKBOOK.md attests SIT PASS (ready for UAT)"
        else
            echo "  ❌ SIT_WORKBOOK.md missing explicit PASS attestation ('SIT PASS' / 'READY FOR UAT')!"
            GATE_FAILED=1
        fi
        if echo "$sit_content" | grep -qiE "(staging([[:space:]_-]+server)?[[:space:]_-]*url|environment[[:space:]_-]*url|target[[:space:]_-]*url|base[[:space:]_-]*url|test[[:space:]]+environment)[*_]*[[:space:]]*:[^[:cntrl:]]*https?://|https?://[a-zA-Z0-9.-]*(staging|preview|vercel\.app|railway\.app|fly\.dev|pages\.dev|render\.com)"; then
            echo "  ✅ SIT_WORKBOOK.md references a staging/environment URL"
        else
            echo "  ❌ SIT_WORKBOOK.md missing explicit staging environment URL (e.g. Staging-URL: https://...)!"
            GATE_FAILED=1
        fi
        # The sign-off sheet is what a human is held to. Client projects require both Solo Lead
        # Engineer and Client Single PIC; Solo SaaS / self-delivered projects require the Solo Lead
        # Engineer human signature (Client PIC may be N/A). AI models are never valid signatories.
        sit_signoff=$(echo "$sit_content" | sed -n '/SIT Sign-Off/,$p')
        m07_delivery="$(get_field Delivery docs/pm/PROJECT_STATE.md 2>/dev/null | tr '[:upper:]' '[:lower:]')"
        m07_scale_raw="$(get_field Scale docs/pm/PROJECT_STATE.md 2>/dev/null | tr '[:upper:]' '[:lower:]')"
        is_m07_solo=0
        case "$m07_delivery" in
            self|solo|solo-saas|independent|internal|portfolio) is_m07_solo=1 ;;
        esac
        case "$m07_scale_raw" in
            *solo-saas*|*solo\ saas*) is_m07_solo=1 ;;
        esac
        if [ -z "$sit_signoff" ]; then
            echo "  ❌ SIT_WORKBOOK.md has no 'SIT Sign-Off' section - the workbook cannot be accepted without one."
            GATE_FAILED=1
        elif echo "$sit_signoff" | grep -qiE "\*\*(Name|Signature)\*\*:[[:space:]]*[^|]*(claude|chatgpt|gpt[-_.0-9]*|openai|anthropic|copilot|gemini|codex|cursor|windsurf|antigravity|deepseek|llama|bard|assistant|ai agent|\b(llm|agent|bot)\b)"; then
            echo "  ❌ SIT_WORKBOOK.md sign-off sheet names an AI model/agent — a human must sign SIT Sign-Off."
            GATE_FAILED=1
        else
            sig_line=$(echo "$sit_signoff" | grep -iE '^[[:space:]]*\|[^|]*\*\*Signature\*\*' | head -1)
            name_line=$(echo "$sit_signoff" | grep -iE '^[[:space:]]*\|[^|]*\*\*Name\*\*' | head -1)
            date_line=$(echo "$sit_signoff" | grep -iE '^[[:space:]]*\|[^|]*\*\*Date\*\*' | head -1)
            if [ "$is_m07_solo" -eq 1 ]; then
                # Solo SaaS / self-delivered: validate Solo Lead Engineer cell (column 1)
                solo_sig_ok=0
                solo_name_ok=0
                solo_date_ok=0
                if [ -n "$sig_line" ] && echo "$sig_line" | awk -F'|' '{print $2}' | grep -qE "\*\*Signature\*\*:[[:space:]]*[A-Za-z][^|]{2,}"; then
                    echo "$sig_line" | awk -F'|' '{print $2}' | grep -qE "(_{3,}|\[ *\])" || solo_sig_ok=1
                fi
                if [ -n "$name_line" ] && echo "$name_line" | awk -F'|' '{print $2}' | grep -qE "\*\*Name\*\*:[[:space:]]*[A-Za-z]{3,}"; then
                    echo "$name_line" | awk -F'|' '{print $2}' | grep -qE "(_{3,}|\[ *\])" || solo_name_ok=1
                fi
                if [ -n "$date_line" ] && echo "$date_line" | awk -F'|' '{print $2}' | grep -qE "\*\*Date\*\*:[[:space:]]*[^|_[]*([0-9]{4}|[0-9]{1,2}[/-][0-9]{1,2})"; then
                    echo "$date_line" | awk -F'|' '{print $2}' | grep -qE "(_{3,}|\[[^]]*\])" || solo_date_ok=1
                fi
                if [ "$solo_sig_ok" -ne 1 ]; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet is UNSIGNED: Solo Lead Engineer signature cell is blank."
                    GATE_FAILED=1
                elif [ "$solo_name_ok" -ne 1 ]; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet names nobody: Solo Lead Engineer Name cell is blank."
                    GATE_FAILED=1
                elif [ "$solo_date_ok" -ne 1 ]; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet is UNDATED: Solo Lead Engineer Date cell is blank."
                    GATE_FAILED=1
                else
                    echo "  ✅ SIT_WORKBOOK.md sign-off sheet is signed and dated by Solo Lead Engineer (Solo SaaS / self-delivered)"
                fi
            else
                names_ok=0
                dates_ok=0
                if [ -n "$sig_line" ] && echo "$sig_line" | grep -qE "\*\*Signature\*\*:[[:space:]]*[A-Za-z][^|]{2,}.*\*\*Signature\*\*:[[:space:]]*[A-Za-z][^|]{2,}"; then
                    names_ok=1
                fi
                if [ -n "$date_line" ] && echo "$date_line" | grep -qE "\*\*Date\*\*:[[:space:]]*[^|_[]*[0-9][^|]*\|[[:space:]]*\*\*Date\*\*:[[:space:]]*[^|_[]*[0-9]"; then
                    echo "$date_line" | grep -qE "(_{3,}|\[[^]]*\])" || dates_ok=1
                fi
                # a blank anywhere in the sign-off table (____ / [ ] / empty) is an unsigned/undated sheet
                if echo "$sit_signoff" | grep -qE '\|[[:space:]]*\*\*Signature\*\*:[[:space:]]*(_{3,}|\[ *\]|)[[:space:]]*\|'; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet is UNSIGNED: a signature cell is blank."
                    echo "     Both the Solo Lead Engineer and the Client Single PIC must sign and date it."
                    GATE_FAILED=1
                elif echo "$sit_signoff" | grep -qE '\*\*Name\*\*:[[:space:]]*(_{3,}|\[ *\]|)[[:space:]]*\|'; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet names nobody: a Name cell is blank."
                    echo "     Both the Solo Lead Engineer and the Client Single PIC must be named."
                    GATE_FAILED=1
                elif [ "$names_ok" -ne 1 ]; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet is not filled by two identifiable people."
                    GATE_FAILED=1
                elif [ "$dates_ok" -ne 1 ] || echo "$sit_signoff" | grep -qE '\|[[:space:]]*\*\*Date\*\*:[[:space:]]*(_{3,}|\[[^]]*\]|)[[:space:]]*\|'; then
                    echo "  ❌ SIT_WORKBOOK.md sign-off sheet is UNDATED: a Date cell is blank."
                    echo "     Both the Solo Lead Engineer and the Client Single PIC must date the sign-off."
                    GATE_FAILED=1
                else
                    echo "  ✅ SIT_WORKBOOK.md sign-off sheet is signed and dated by both parties"
                fi
            fi
        fi
        # Reject any failed scenario: an explicit FAIL cell or a non-zero Failed-column count.
        if echo "$sit_content" | grep -qE "\|[[:space:]]*\**(FAIL|BLOCKED)\**[[:space:]]*\|" || echo "$sit_content" | grep -qE "\|[[:space:]]*[0-9]+[[:space:]]*\|[[:space:]]*[0-9]+[[:space:]]*\|[[:space:]]*[1-9][0-9]*[[:space:]]*\|"; then
            echo "  ❌ SIT_WORKBOOK.md contains FAILED test scenario(s)! 100% of SIT scenarios must PASS before Client UAT."
            GATE_FAILED=1
        else
            echo "  ✅ SIT_WORKBOOK.md shows zero failed SIT scenarios"
        fi
        # Coverage: a SIT workbook with one row can attest "SIT PASS" for an application with
        # dozens of requirements. Every REQ-xx and every SCR-xx from the specs must appear as a
        # tested item, so the attestation covers the system rather than one happy path.
        sit_reqs=""
        [ -f "docs/specs/PRD.md" ] && sit_reqs=$(grep -oE "REQ-[0-9]+" docs/specs/PRD.md | sort -u || true)
        [ -z "$sit_reqs" ] && [ -f "docs/specs/FSD.md" ] && sit_reqs=$(grep -oE "REQ-[0-9]+" docs/specs/FSD.md | sort -u || true)
        sit_screens=""
        [ -f "docs/specs/SITEMAP.md" ] && sit_screens=$(grep -oE "SCR-[A-Z]*-?[0-9]+" docs/specs/SITEMAP.md | sort -u || true)

        untested=""
        for rq in $sit_reqs; do
            grep -qE "(^|[^A-Za-z0-9-])${rq}([^0-9]|$)" docs/qa/SIT_WORKBOOK.md || untested="$untested $rq"
        done
        for sc in $sit_screens; do
            grep -qE "(^|[^A-Za-z0-9-])${sc}([^0-9]|$)" docs/qa/SIT_WORKBOOK.md || untested="$untested $sc"
        done
        if [ -n "$untested" ]; then
            echo "  ❌ SIT_WORKBOOK.md attests SIT PASS but never tests:$untested"
            echo "     Each REQ-xx and SCR-xx needs a row: a passing suite that skips items cannot sign the system off."
            GATE_FAILED=1
        elif [ -n "$sit_reqs$sit_screens" ]; then
            echo "  ✅ SIT covers every REQ-xx and SCR-xx in the specs"
        else
            # No spec meant the loop above had nothing to iterate, so this branch never ran and a
            # one-row workbook could attest SIT PASS for anything. The specs are not always present
            # at this point (a client may keep them elsewhere), so the workbook itself must carry
            # the requirement IDs it claims to have tested - that is the traceability, not the path.
            wb_ids=$(echo "$sit_content" | grep -oE "REQ-[0-9]+|SCR-[A-Z]*-?[0-9]+" | sort -u | wc -l)
            if [ "${wb_ids:-0}" -lt 1 ]; then
                echo "  ❌ SIT coverage cannot be verified: the specs declare no REQ-xx/SCR-xx and the workbook names none either."
                echo "     A SIT PASS must trace to requirements; list the requirement or screen IDs each row covers."
                GATE_FAILED=1
            else
                echo "  ✅ SIT rows are traceable to ${wb_ids} requirement/screen ID(s) declared in the workbook"
            fi
        fi

        # A suite of passing rows with no failure path proves the happy path only. Wireflow and
        # acceptance criteria define sad and edge paths, so at least one executed test row must
        # exercise one (scan executed table rows only so template callout prose cannot bypass it).
        sit_exec_rows=$(echo "$sit_content" | grep -iE '^[[:space:]]*\|.*\|[[:space:]]*\**(PASS|FAIL|BLOCKED)\**[[:space:]]*\|' || true)
        if ! echo "$sit_exec_rows" | grep -qiE "invalid|wrong|rejected|denied|forbidden|unauthori[sz]ed|error|empty|null|negative|sad path|edge|timeout|expired|missing"; then
            echo "  ❌ SIT_WORKBOOK.md has no negative/edge scenario in executed test rows - only happy paths. Add rows for invalid input, unauthorised access, empty state or error handling."
            GATE_FAILED=1
        fi

        # Large / Enterprise must report measured coverage; M02/project policy owns any threshold.
        m07_scale="$(get_field Scale docs/pm/PROJECT_STATE.md 2>/dev/null | tr '[:upper:]' '[:lower:]')"
        case "$m07_scale" in
            *large*|*enterprise*)
                cov_line=$(echo "$sit_content" | grep -iE "line[[:space:]]*coverage" | grep -oE "[0-9]+([.][0-9]+)?%" | head -1 | tr -d '%')
                if [ -n "$cov_line" ]; then
                    echo "  ✅ SIT_WORKBOOK.md measured line coverage recorded (${cov_line}%)"
                else
                    echo "  ❌ SIT_WORKBOOK.md missing measured line coverage required for this scale; report actual coverage or document why unavailable."
                    GATE_FAILED=1
                fi
                ;;
        esac
        # Step 7b: Accessibility & Metadata audits (present and valid files OR non-placeholder status/N/A in SIT_WORKBOOK.md)
        if [ -f "docs/qa/ACCESSIBILITY_AUDIT.md" ]; then
            a11y_content=$(cat "docs/qa/ACCESSIBILITY_AUDIT.md" 2>/dev/null || true)
            if echo "$a11y_content" | grep -qE "\[name\]|\[YYYY-MM-DD\]|\[list —|\[e\.g\."; then
                echo "  ❌ Step 7b: docs/qa/ACCESSIBILITY_AUDIT.md still contains unfilled template placeholders!"
                GATE_FAILED=1
            elif echo "$a11y_content" | grep -qiE "Ready for UAT[^:]*:.*\[x\][[:space:]]*no"; then
                echo "  ❌ Step 7b: docs/qa/ACCESSIBILITY_AUDIT.md marks Ready for UAT: no!"
                GATE_FAILED=1
            else
                echo "  ✅ Step 7b: docs/qa/ACCESSIBILITY_AUDIT.md present and completed"
            fi
        else
            a11y_row=$(echo "$sit_content" | grep -iE "ACCESSIBILITY_AUDIT|Accessibility Audit" | head -1 || true)
            a11y_status=""
            if echo "$a11y_row" | grep -qE '^[[:space:]]*\|'; then
                a11y_status=$(echo "$a11y_row" | awk -F'|' '{print $4}' | tr -d '[:space:]')
            else
                a11y_status=$(echo "$a11y_row" | tr -d '[:space:]')
            fi
            if [ -n "$a11y_status" ] && ! echo "$a11y_row" | grep -qiE "\[PASS / N/A|\[ \]|\[record|\|[[:space:]]*(PENDING|TBD|FAIL)[[:space:]]*\|"; then
                echo "  ✅ Step 7b: Accessibility audit recorded in SIT_WORKBOOK.md"
            else
                echo "  ❌ Step 7b: docs/qa/ACCESSIBILITY_AUDIT.md missing and no completed Accessibility Audit status/N/A in SIT_WORKBOOK.md!"
                GATE_FAILED=1
            fi
        fi
        if [ -f "docs/qa/METADATA_AUDIT.md" ]; then
            meta_content=$(cat "docs/qa/METADATA_AUDIT.md" 2>/dev/null || true)
            if echo "$meta_content" | grep -qE "\[name\]|\[YYYY-MM-DD\]|\[list —|\[e\.g\."; then
                echo "  ❌ Step 7b: docs/qa/METADATA_AUDIT.md still contains unfilled template placeholders!"
                GATE_FAILED=1
            elif echo "$meta_content" | grep -qiE "Ready for UAT[^:]*:.*\[x\][[:space:]]*no"; then
                echo "  ❌ Step 7b: docs/qa/METADATA_AUDIT.md marks Ready for UAT: no!"
                GATE_FAILED=1
            else
                echo "  ✅ Step 7b: docs/qa/METADATA_AUDIT.md present and completed"
            fi
        else
            meta_row=$(echo "$sit_content" | grep -iE "METADATA_AUDIT|Metadata.*SEO|SEO.*Metadata" | head -1 || true)
            meta_status=""
            if echo "$meta_row" | grep -qE '^[[:space:]]*\|'; then
                meta_status=$(echo "$meta_row" | awk -F'|' '{print $4}' | tr -d '[:space:]')
            else
                meta_status=$(echo "$meta_row" | tr -d '[:space:]')
            fi
            if [ -n "$meta_status" ] && ! echo "$meta_row" | grep -qiE "\[PASS / N/A|\[ \]|\[record|\|[[:space:]]*(PENDING|TBD|FAIL)[[:space:]]*\|"; then
                echo "  ✅ Step 7b: Metadata/SEO audit recorded in SIT_WORKBOOK.md"
            else
                echo "  ❌ Step 7b: docs/qa/METADATA_AUDIT.md missing and no completed Metadata/SEO Audit status/N/A in SIT_WORKBOOK.md!"
                GATE_FAILED=1
            fi
        fi
    fi
    echo "  [INFO] Full M07 scale detected: Security Audit is MANDATORY."
    check_required "docs/qa/SECURITY_AUDIT.md" "docs/qa/SECURITY_AUDIT_REPORT.md"
    # Content verification (BLOCKER): zero-critical attestation required.
    sec_target=""
    [ -f "docs/qa/SECURITY_AUDIT.md" ] && sec_target="docs/qa/SECURITY_AUDIT.md"
    [ -z "$sec_target" ] && [ -f "docs/qa/SECURITY_AUDIT_REPORT.md" ] && sec_target="docs/qa/SECURITY_AUDIT_REPORT.md"
    if [ -n "$sec_target" ]; then
        sec_content=$(cat "$sec_target" 2>/dev/null || true)
        if echo "$sec_content" | grep -qE "\[Your Name\]|\[Application Name\]|\[client-domain\]|\[YYYY-MM-DD\]|\[Patched / Monitored\]|\[observed count\]|\[disposition / evidence\]|\[observed evidence or N/A reason\]"; then
            echo "  ❌ $sec_target still contains unresolved template placeholders ([...])! Fill in real audit results."
            GATE_FAILED=1
        elif echo "$sec_content" | grep -qiE "\[x\][^A-Za-z]*REJECTED" || echo "$sec_content" | grep -qiE "\|[[:space:]]*[*_]*[[:space:]]*Critical[[:space:]]*[*_]*[[:space:]]*\|[[:space:]]*[*_]*[[:space:]]*[1-9][0-9]*[[:space:]]*[*_]*[[:space:]]*\|"; then
            echo "  ❌ $sec_target reports unresolved Critical vulnerabilities! Zero Critical required before go-live."
            GATE_FAILED=1
        else
            sec_high_row=$(echo "$sec_content" | grep -iE '\|[[:space:]]*[*_]*[[:space:]]*High[[:space:]]*[*_]*[[:space:]]*\|[[:space:]]*[*_]*[[:space:]]*[1-9][0-9]*[[:space:]]*[*_]*[[:space:]]*\|' || true)
            if [ -n "$sec_high_row" ] && { ! echo "$sec_high_row" | grep -qiE "patched|fixed|resolved|remediated|mitigated|accepted|waived" || echo "$sec_high_row" | grep -qiE "\|[[:space:]]*[*_]*(open|unresolved|pending|none|todo|tbd|unfixed)[*_]*[[:space:]]*\|"; }; then
                echo "  ❌ $sec_target reports unresolved High vulnerabilities! Remediate (Patched/Fixed/Mitigated) or formally accept before go-live."
                GATE_FAILED=1
            elif echo "$sec_content" | grep -qiE "\[x\][^A-Za-z]*PASS WITH OUTSTANDING VALIDATION"; then
                ov_sec=$(echo "$sec_content" | sed -n '/Outstanding Validation/,$p')
                if echo "$ov_sec" | grep -qE '\|[[:space:]]*[0-9]+[[:space:]]*\|[[:space:]]*[^|[:space:]][^|]*\|[[:space:]]*[^|[:space:]][^|]*\|[[:space:]]*[A-Za-z][^|]*\|[[:space:]]*[0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]]*\|'; then
                    echo "  ✅ $sec_target attests PASS WITH OUTSTANDING VALIDATION (owned with target date in §7)"
                else
                    echo "  ❌ $sec_target ticked PASS WITH OUTSTANDING VALIDATION but §7 has no owned item with target date (YYYY-MM-DD)!"
                    GATE_FAILED=1
                fi
            elif echo "$sec_content" | grep -qiE "\[x\][^A-Za-z]*(SECURITY PASS|MEETS SECURITY STANDARDS)|Free of Critical|Zero Critical|0 Critical"; then
                echo "  ✅ $sec_target attests SECURITY PASS (zero Critical vulnerabilities)"
            else
                echo "  ❌ $sec_target missing zero-Critical attestation ('SECURITY PASS' / 'Free of Critical')!"
                GATE_FAILED=1
            fi
        fi
    fi
    fi
}
