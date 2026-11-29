#!/usr/bin/env python3
"""
UI/UX Design Consistency Auditor & Auto-Fixer
Performs mechanical verification across prototype screens (docs/design/screens/)
and component showcases (docs/design/components/).
Verifies token alignment, primitive composition lock (.btn, .input, .textarea,
.select-popover, .card, .badge), animation discipline, zero emoticons, and
cross-screen navigation parity.

Usage:
  python3 scripts/design/uiux_audit.py docs/design/screens/
  python3 scripts/design/uiux_audit.py docs/design/components/ --mode components
  python3 scripts/design/uiux_audit.py docs/design/screens/ --fix
  python3 scripts/design/uiux_audit.py docs/design/screens/ --report docs/specs/DESIGN_SYSTEM_AUDIT.md
"""

import os
import sys
import re
import argparse
from pathlib import Path

# Regex patterns
EMOJI_PATTERN = re.compile(
    r"[\U0001F300-\U0001FAD6\U0001F600-\U0001F64F\U0001F900-\U0001F9FF\u2600-\u26FF\u2700-\u27BF]"
)
SPEC_LEAK_PATTERN = re.compile(r"\b(SCR-\d+|M06-FE-\d+|REQ-\d+|FSD-\d+)\b", re.IGNORECASE)
RAW_NEON_PATTERN = re.compile(r"(#FF5722|#FF0000|#00FF00|bg-orange-500|bg-red-500|#3B82F6)", re.IGNORECASE)
UNSTYLED_SELECT_PATTERN = re.compile(r"<select(?![^>]*class=[\"'][^\"']*(form-select|custom-select)[^\"']*[\"'])", re.IGNORECASE)
PLACEHOLDER_SLOP_PATTERN = re.compile(
    r"\b(Lorem\s+ipsum|John\s+Doe|Jane\s+Doe|example\.com|placeholder\.com)\b", re.IGNORECASE
)
DEAD_HREF_PATTERN = re.compile(r'<a\s+[^>]*href=["\']#(?:["\']|\s)[^>]*>', re.IGNORECASE)

BTN_VARIANTS = {
    "btn-primary",
    "btn-secondary",
    "btn-outline",
    "btn-ghost",
    "btn-destructive",
    "btn-inverse",
}
EXEMPT_BTN_CLASSES = {
    "nav-pill",
    "nav-link",
    "sidebar-link",
    "select-trigger",
    "select-option",
    "select-menu",
    "dropdown-item",
    "tab-btn",
    "toast-close",
    "modal-close",
    "accordion-trigger",
}
SELECT_CONTROL_CLASSES = {"select-trigger", "select-option", "select-menu"}
INPUT_CLASSES = {"input", "form-input", "currency-input", "search-input"}
TEXTAREA_CLASSES = {"textarea", "form-textarea"}
AD_HOC_COLOR_CLASS_RE = re.compile(
    r"^(?:(?:hover|focus|focus-visible|active|disabled):)*(?:bg-(?:slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|muted|secondary|accent|card|background|foreground|primary|destructive|popover)(?:-\d+)?(?:/\d+)?|bg-\[[^\]]+\]|border-(?:slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|muted|secondary|accent|card|background|foreground|primary|destructive|popover|input|border)(?:-\d+)?(?:/\d+)?|border-\[[^\]]+\])$",
    re.IGNORECASE,
)
INLINE_VISUAL_STYLE_RE = re.compile(
    r"(?:^|;)\s*(?:background|background-color|border|border-top|border-right|border-bottom|border-left|border-color|color)\s*:",
    re.IGNORECASE,
)
CMP_MARKER_RE = re.compile(
    r'(?:<(?:section|article|div)\b[^>]*\b(?:id|data-cmp)\s*=\s*["\']cmp-0*(\d+)[^"\']*["\'][^>]*>|<h[1-6]\b[^>]*>(?:(?!</h[1-6]>).)*?\bCMP-0*(\d+)\b)',
    re.IGNORECASE | re.DOTALL,
)


def extract_attr(tag, attr_name):
    m = re.search(rf'\b{attr_name}\s*=\s*(?:"([^"]*)"|\'([^\']*)\')', tag, re.IGNORECASE)
    if not m:
        return ""
    return m.group(1) if m.group(1) is not None else (m.group(2) or "")


def find_ad_hoc_overrides(tag):
    classes = extract_attr(tag, "class").split()
    bad_classes = [c for c in classes if AD_HOC_COLOR_CLASS_RE.match(c)]
    style_val = extract_attr(tag, "style")
    has_inline_visual = bool(style_val and INLINE_VISUAL_STYLE_RE.search(style_val))
    return bad_classes, has_inline_visual


def split_cmp_sections(clean_html, filename):
    matches = list(CMP_MARKER_RE.finditer(clean_html))
    if len(matches) >= 2:
        sections = []
        for idx, m in enumerate(matches):
            num = int(m.group(1) or m.group(2))
            start = m.start()
            end = matches[idx + 1].start() if idx + 1 < len(matches) else len(clean_html)
            sections.append((num, clean_html[start:end]))
        return sections
    if len(matches) == 1:
        num = int(matches[0].group(1) or matches[0].group(2))
        return [(num, clean_html)]
    fm = re.search(r"\bcmp[-_]?0*(\d+)\b", filename, re.IGNORECASE)
    if fm:
        return [(int(fm.group(1)), clean_html)]
    return []

class ScreenAudit:
    def __init__(self, file_path):
        self.file_path = Path(file_path)
        self.filename = self.file_path.name
        self.content = ""
        self.violations = []
        self.warnings = []
        self.passed = []
        self.fixes_applied = []
        self.nav_items = []
        self.brand_title = None

    def load(self):
        try:
            with open(self.file_path, "r", encoding="utf-8") as f:
                self.content = f.read()
            return True
        except Exception as e:
            self.violations.append(f"Cannot read file: {e}")
            return False

    def save(self):
        try:
            with open(self.file_path, "w", encoding="utf-8") as f:
                f.write(self.content)
            return True
        except Exception as e:
            self.violations.append(f"Cannot write file: {e}")
            return False

    def audit(self, auto_fix=False, mode="screens", controls_only=False):
        if not self.content:
            return

        clean_content = re.sub(r"<!--.*?-->", "", self.content, flags=re.DOTALL)
        clean_content = re.sub(r"<script.*?</script>", "", clean_content, flags=re.DOTALL)

        if not controls_only:
            # 1. Viewport Meta & Mobile Readiness
            if "<meta name=\"viewport\"" not in self.content and "<meta name='viewport'" not in self.content:
                if auto_fix:
                    head_pos = self.content.find("<head>")
                    if head_pos != -1:
                        insert_idx = head_pos + 6
                        meta_tag = "\n  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">"
                        self.content = self.content[:insert_idx] + meta_tag + self.content[insert_idx:]
                        self.fixes_applied.append("Injected missing mobile viewport meta tag")
                    else:
                        self.violations.append("Missing <meta name=\"viewport\"> (required for mobile ergonomics)")
                else:
                    self.violations.append("Missing <meta name=\"viewport\"> (required for mobile ergonomics)")
            else:
                self.passed.append("Mobile viewport meta tag verified")

            # 2. Shared CSS Linkage (No Inline-Only Prototypes)
            css_match = re.search(r'<link[^>]+rel=["\']stylesheet["\'][^>]+href=["\']([^"\']+\.css)["\']', self.content, re.IGNORECASE)
            if not css_match:
                default_css = "../shared/css/styles.css" if mode == "components" else "css/styles.css"
                if auto_fix:
                    head_end = self.content.find("</head>")
                    if head_end != -1:
                        link_tag = f'  <link rel="stylesheet" href="{default_css}">\n'
                        self.content = self.content[:head_end] + link_tag + self.content[head_end:]
                        self.fixes_applied.append(f"Linked shared stylesheet ({default_css})")
                        self.passed.append("Linked shared stylesheet (auto-fixed)")
                    else:
                        self.violations.append(f"Missing shared stylesheet link (<link rel=\"stylesheet\" href=\"{default_css}\">)")
                else:
                    self.violations.append(f"Missing shared stylesheet link (<link rel=\"stylesheet\" href=\"{default_css}\">)")
            else:
                self.passed.append(f"Shared stylesheet linked ({css_match.group(1)})")

            # 3. Shared JS Script Linkage
            js_match = re.search(r'<script[^>]+src=["\']([^"\']+\.js)["\']', self.content, re.IGNORECASE)
            if not js_match:
                default_js = "../shared/js/app.js" if mode == "components" else "js/app.js"
                if auto_fix:
                    body_end = self.content.find("</body>")
                    if body_end != -1:
                        script_tag = f'  <script src="{default_js}"></script>\n'
                        self.content = self.content[:body_end] + script_tag + self.content[body_end:]
                        self.fixes_applied.append(f"Linked shared script ({default_js})")
                        self.passed.append("Linked shared script (auto-fixed)")
                    else:
                        self.warnings.append(f"Missing shared script (<script src=\"{default_js}\"></script>)")
                else:
                    self.warnings.append(f"Missing shared script (<script src=\"{default_js}\"></script>)")
            else:
                self.passed.append(f"Shared script linked ({js_match.group(1)})")

            # 4. Zero Emoticons / Emojis Audit
            emojis_found = EMOJI_PATTERN.findall(self.content)
            if emojis_found:
                sample_emojis = "".join(set(emojis_found))[:5]
                self.violations.append(f"Found {len(emojis_found)} raw emoticons/emojis ({sample_emojis})! Use SVG icons (e.g. Lucide) instead.")
            else:
                self.passed.append("Zero emoticons/emojis detected (SVG icons compliant)")

        # 4b. Inline <style> prohibition in components mode (screens checked by M04.sh)
        if mode == "components" and re.search(r"<style\b", clean_content, re.IGNORECASE):
            self.violations.append("Inline <style> block detected in component showcase! Place all component classes in shared/css/styles.css.")

        # 5. Primitive Composition & Anti-Style-Drift Audit (.btn, .input, .textarea, .select-popover, .badge)
        buttons = re.findall(r"<button\b[^>]*>", clean_content, re.IGNORECASE)
        btn_links = [
            tag for tag in re.findall(r"<a\b[^>]*>", clean_content, re.IGNORECASE)
            if "btn" in set(extract_attr(tag, "class").split())
        ]
        all_btn_controls = buttons + btn_links
        unclassed_buttons = 0
        button_drift_count = 0
        for b in all_btn_controls:
            classes = set(extract_attr(b, "class").split())
            if classes & SELECT_CONTROL_CLASSES:
                continue
            bad_classes, has_inline_visual = find_ad_hoc_overrides(b)
            if bad_classes or has_inline_visual:
                button_drift_count += 1
                detail = ", ".join(bad_classes) if bad_classes else "inline background/border/color style"
                self.violations.append(
                    f"Button overrides CMP-01 primitive styling with ad-hoc {detail}! Reuse or define an approved .btn-* variant in CMP-01."
                )
            if classes & EXEMPT_BTN_CLASSES:
                continue
            if "btn" not in classes:
                unclassed_buttons += 1
                if mode == "components" or bad_classes or has_inline_visual:
                    self.violations.append(
                        "Button missing canonical '.btn' primitive class (CMP-01); ad-hoc unclassed buttons are forbidden."
                    )
            elif not (classes & BTN_VARIANTS):
                if mode == "components" or bad_classes or has_inline_visual:
                    self.violations.append(
                        "Button has '.btn' without an approved CMP-01 variant (.btn-primary/.btn-secondary/.btn-outline/.btn-ghost/.btn-destructive/.btn-inverse)."
                    )
        if unclassed_buttons > 0 and mode != "components":
            self.warnings.append(f"Found {unclassed_buttons} button(s) missing standard .btn class")
        elif all_btn_controls and button_drift_count == 0 and unclassed_buttons == 0:
            self.passed.append(f"All {len(all_btn_controls)} buttons conform to .btn primitive variants")

        # 6. Form Controls: Strict Primitive Class Reuse, Anti-Zoom & No Unstyled Select
        inputs = re.findall(r"<input\b[^>]*>", clean_content, re.IGNORECASE)
        for inp in inputs:
            itype = extract_attr(inp, "type").lower()
            classes = set(extract_attr(inp, "class").split())
            if itype in ("hidden", "checkbox", "radio") or (classes & {"checkbox", "switch", "radio"}):
                continue
            bad_classes, has_inline_visual = find_ad_hoc_overrides(inp)
            if bad_classes or has_inline_visual:
                detail = ", ".join(bad_classes) if bad_classes else "inline background/border/color style"
                self.violations.append(
                    f"Input overrides CMP-02 primitive styling with ad-hoc {detail}! Reuse .input from styles.css."
                )
            if mode == "components" and not (classes & INPUT_CLASSES):
                self.violations.append("Input missing canonical '.input' primitive class (CMP-02)!")

        textareas = re.findall(r"<textarea\b[^>]*>", clean_content, re.IGNORECASE)
        for ta in textareas:
            classes = set(extract_attr(ta, "class").split())
            bad_classes, has_inline_visual = find_ad_hoc_overrides(ta)
            if bad_classes or has_inline_visual:
                detail = ", ".join(bad_classes) if bad_classes else "inline background/border/color style"
                self.violations.append(
                    f"Textarea overrides CMP-03 primitive styling with ad-hoc {detail}! Reuse .textarea from styles.css."
                )
            if mode == "components" and not (classes & TEXTAREA_CLASSES):
                self.violations.append("Textarea missing canonical '.textarea' primitive class (CMP-03)!")

        select_controls = re.findall(
            r"<(?:div|button|span|select|li|a)\b[^>]*(?:select-trigger|select-popover|select-menu|select-option|form-select|custom-select|role=[\"']combobox[\"'])[^>]*>",
            clean_content,
            re.IGNORECASE,
        )
        for sel_tag in select_controls:
            bad_classes, has_inline_visual = find_ad_hoc_overrides(sel_tag)
            if bad_classes or has_inline_visual:
                detail = ", ".join(bad_classes) if bad_classes else "inline background/border/color style"
                self.violations.append(
                    f"Select/Popover control overrides CMP-04 primitive styling with ad-hoc {detail}! Reuse .select-popover / .select-trigger."
                )

        for badge_tag in re.findall(r"<(?:span|div|a)\b[^>]*>", clean_content, re.IGNORECASE):
            if "badge" not in set(extract_attr(badge_tag, "class").split()):
                continue
            bad_classes, has_inline_visual = find_ad_hoc_overrides(badge_tag)
            if bad_classes or has_inline_visual:
                detail = ", ".join(bad_classes) if bad_classes else "inline background/border/color style"
                self.violations.append(
                    f"Badge overrides CMP-05 primitive styling with ad-hoc {detail}! Reuse approved .badge-* variants from styles.css."
                )

        raw_selects = UNSTYLED_SELECT_PATTERN.findall(clean_content)
        if raw_selects:
            self.violations.append(f"Found {len(raw_selects)} unstyled native <select>! Must use custom popover or .form-select.")

        if '<input type="number"' in clean_content.lower():
            self.warnings.append("Found <input type=\"number\">. For currency/numeric inputs, use inputmode=\"numeric\" + formatted text.")

        if controls_only:
            return

        # 7. Zero Spec Leaks in Visible Text
        spec_leaks = SPEC_LEAK_PATTERN.findall(clean_content)
        # Filter out legitimate doc titles if in <title> tag
        visible_leaks = [m for m in spec_leaks if not re.search(rf'<title>[^<]*{m}[^<]*</title>', self.content)]
        if visible_leaks:
            unique_leaks = list(set(visible_leaks))
            self.violations.append(f"Internal spec identifier(s) leaked in UI: {', '.join(unique_leaks)}")
        else:
            self.passed.append("Zero internal spec identifiers leaked in rendered UI")

        # 8. Uncalibrated Neon Palette Detection
        neon_matches = RAW_NEON_PATTERN.findall(clean_content)
        if neon_matches:
            self.warnings.append(f"Uncalibrated colors/classes detected: {', '.join(set(neon_matches))}")

        if mode != "components":
            # 9. Extract Navigation Links for Cross-Screen Parity
            nav_matches = re.findall(r'<(?:a|button)[^>]+class=["\'][^"\']*(?:sidebar-link|nav-link)[^"\']*["\'][^>]*>(.*?)</(?:a|button)>', self.content, re.IGNORECASE | re.DOTALL)
            for nav in nav_matches:
                # Strip tags and normalize text
                text = re.sub(r'<[^>]+>', '', nav).strip()
                if text:
                    self.nav_items.append(text)

            brand_match = re.search(r'class=["\'][^"\']*(?:sidebar-header|navbar-brand)[^"\']*["\'][^>]*>.*?<span[^>]*>(.*?)</span>', self.content, re.IGNORECASE | re.DOTALL)
            if brand_match:
                self.brand_title = re.sub(r'<[^>]+>', '', brand_match.group(1)).strip()

            # 10. Multi-Role RBAC Simulation Check
            if re.search(r'id=["\']role-switcher["\']', self.content) or 'data-roles=' in self.content or 'data-role-mask=' in self.content:
                self.passed.append("Interactive multi-role RBAC simulation supported (role switcher / role attributes present)")
            else:
                self.warnings.append("Screen missing multi-role testing hooks (#role-switcher or data-roles attributes)")

        # 11. Zero Placeholder Slop (Anti-Lorem Ipsum & Generic Fictional Data)
        placeholders_found = PLACEHOLDER_SLOP_PATTERN.findall(clean_content)
        if placeholders_found:
            self.violations.append(
                f"Found {len(placeholders_found)} placeholder slop occurrences ({', '.join(set(placeholders_found))})! Replace with domain-realistic localized copy."
            )
        else:
            self.passed.append("Zero placeholder slop detected (domain-realistic data compliant)")

        # 12. Dead Links Detection (href="#")
        dead_links = DEAD_HREF_PATTERN.findall(clean_content)
        if dead_links:
            self.warnings.append(f"Found {len(dead_links)} dead link(s) (href=\"#\"). Wire to authentic action handlers or modals.")

        # 13. Avatar Craft: No Raw Monochrome Text Initials Circles
        raw_initials = re.findall(r'<div[^>]+class=["\'][^"\']*\bavatar\b[^"\']*["\'][^>]*>\s*([A-Za-z]{1,3})\s*</div>', clean_content, re.IGNORECASE)
        if raw_initials:
            self.violations.append(f"Found {len(raw_initials)} raw text-initial avatar(s) ({', '.join(set(raw_initials))})! Avatars must use authentic photo assets or SVG icons.")

        if mode == "components":
            return

        # 14. Semantic Authentication & Public Screen Integrity
        fname = self.file_path.name.lower()
        fpath_str = str(self.file_path).replace("\\", "/").lower()
        is_login = "login" in fname or "masuk" in fname
        is_public = is_login or "landing" in fname or "register" in fname or "/public/" in fpath_str or "scr-pub" in fname

        if is_login:
            has_password = bool(re.search(r'<input[^>]+type=["\']password["\']', self.content, re.IGNORECASE))
            if not has_password:
                self.violations.append(f"Login screen '{self.filename}' has no password field (<input type=\"password\">)! Screen appears to be an invalid/cloned dashboard.")

        if is_public:
            leaked_staff = re.findall(r'\b(branch[\s_-]*manager|super[\s_-]*admin|tingkat[\s_-]*okupansi|penerimaan[\s_-]*bulan[\s_-]*berjalan)\b', self.content, re.IGNORECASE)
            if leaked_staff:
                self.violations.append(f"Public screen '{self.filename}' leaks internal staff/admin metrics ({', '.join(set(leaked_staff))})!")


class DesignSystemAuditor:
    def __init__(self, target_dir, auto_fix=False, mode="auto", controls_only=False):
        self.target_dir = Path(target_dir)
        self.auto_fix = auto_fix
        if mode == "auto":
            parts_lower = [p.lower() for p in self.target_dir.parts]
            self.mode = "components" if "components" in parts_lower else "screens"
        else:
            self.mode = mode
        self.controls_only = controls_only
        self.screen_audits = []
        self.css_file = None

    def discover_files(self):
        if not self.target_dir.exists():
            return []

        # Look for HTML files (deduplicated)
        html_files = sorted(set(self.target_dir.rglob("*.html")))

        # Find shared CSS
        css_candidates = list(self.target_dir.glob("css/*.css")) + list(self.target_dir.glob("*.css"))
        if css_candidates:
            self.css_file = css_candidates[0]

        return html_files

    def run(self):
        html_files = self.discover_files()
        if not html_files:
            print(f"⚠️  No HTML prototype files found in {self.target_dir}")
            return True

        label = "component file(s)" if self.mode == "components" else "screen(s)"
        print(f"\n🎨 Starting Professional UI/UX Consistency Audit ({self.mode}) on {len(html_files)} {label}...")
        print(f"📁 Target Directory: {self.target_dir.resolve()}")
        if self.auto_fix:
            print("🔧 Auto-Fix Mode: ENABLED")
        print("=" * 65)

        for f in html_files:
            audit = ScreenAudit(f)
            if audit.load():
                audit.audit(auto_fix=self.auto_fix, mode=self.mode, controls_only=self.controls_only)
                if self.auto_fix and audit.fixes_applied:
                    audit.save()
                self.screen_audits.append(audit)

        if self.mode == "components":
            self.verify_component_variant_consistency()
        elif not self.controls_only:
            # Cross-Screen Parity Check
            self.verify_cross_screen_parity()

            # Screen Uniqueness / Anti-Cloning Check
            self.verify_screen_uniqueness()

        return self.report()

    def verify_component_variant_consistency(self):
        """Ensure CMP-10+ composites only use .btn-* variants registered/rendered in CMP-01."""
        cmp01_variants = set()
        audit_sections = []
        for audit in self.screen_audits:
            clean_html = re.sub(r"<!--.*?-->", "", audit.content, flags=re.DOTALL)
            clean_html = re.sub(r"<script.*?</script>", "", clean_html, flags=re.DOTALL)
            sections = split_cmp_sections(clean_html, audit.filename)
            audit_sections.append((audit, sections))
            for num, chunk in sections:
                if num == 1:
                    for b in re.findall(r"<(?:button|a)\b[^>]*>", chunk, re.IGNORECASE):
                        classes = set(extract_attr(b, "class").split())
                        if b.lower().startswith("<a") and "btn" not in classes:
                            continue
                        cmp01_variants.update(classes & BTN_VARIANTS)

        if not cmp01_variants:
            return

        allowed_list = ", ".join(sorted(cmp01_variants))
        for audit, sections in audit_sections:
            for num, chunk in sections:
                if num < 10:
                    continue
                for b in re.findall(r"<(?:button|a)\b[^>]*>", chunk, re.IGNORECASE):
                    classes = set(extract_attr(b, "class").split())
                    if b.lower().startswith("<a") and "btn" not in classes:
                        continue
                    if classes & EXEMPT_BTN_CLASSES:
                        continue
                    for v in sorted(classes & BTN_VARIANTS):
                        if v not in cmp01_variants:
                            audit.violations.append(
                                f"CMP-{num:02d} uses button variant '.{v}' which was NOT defined/ACC'd in CMP-01 (approved: {allowed_list}). Reuse CMP-01 variants or add & ACC '.{v}' in CMP-01 first."
                            )

    def verify_screen_uniqueness(self):
        """Detect lazy cloning where an agent copied the exact same HTML across multiple screens."""
        if len(self.screen_audits) < 2:
            return

        screen_words = []
        for audit in self.screen_audits:
            body = re.search(r'<body[^>]*>(.*?)</body>', audit.content, re.DOTALL | re.IGNORECASE)
            body_content = body.group(1) if body else audit.content
            # Strip title, heading, and script/style to see core structural content
            core = re.sub(r'<(h[1-6]|title)\b.*?</\1>', '', body_content, flags=re.DOTALL | re.IGNORECASE)
            core = re.sub(r'<(script|style)\b.*?</\1>', '', core, flags=re.DOTALL | re.IGNORECASE)
            words = set(re.findall(r'[A-Za-z0-9]{3,}', core.lower()))
            screen_words.append((audit, words))

        reported_pairs = set()
        for i in range(len(screen_words)):
            for j in range(i + 1, len(screen_words)):
                audit_a, words_a = screen_words[i]
                audit_b, words_b = screen_words[j]
                # Only check screens with substantial content (>= 25 unique words)
                if len(words_a) < 25 or len(words_b) < 25:
                    continue
                intersection = len(words_a & words_b)
                union = len(words_a | words_b)
                similarity = intersection / union if union > 0 else 0
                if similarity >= 0.80:
                    pair_key = tuple(sorted([audit_a.filename, audit_b.filename]))
                    if pair_key not in reported_pairs:
                        reported_pairs.add(pair_key)
                        audit_b.violations.append(
                            f"Screen Clone Detected: '{audit_b.filename}' is {int(similarity * 100)}% identical to '{audit_a.filename}'! Each screen must have unique, role-appropriate domain content."
                        )

    def verify_cross_screen_parity(self):
        if len(self.screen_audits) < 2:
            return

        # Compare navigation structures
        baseline = self.screen_audits[0]
        baseline_nav = set(baseline.nav_items)
        baseline_brand = baseline.brand_title

        for other in self.screen_audits[1:]:
            other_nav = set(other.nav_items)
            if baseline_nav and other_nav:
                missing = baseline_nav - other_nav
                extra = other_nav - baseline_nav
                if missing or extra:
                    diff_desc = []
                    if missing:
                        diff_desc.append(f"missing [{', '.join(missing)}]")
                    if extra:
                        diff_desc.append(f"extra [{', '.join(extra)}]")
                    other.warnings.append(f"Navigation menu drift vs {baseline.filename}: {'; '.join(diff_desc)}")
                else:
                    other.passed.append(f"Navigation menu in 100% parity with {baseline.filename}")

            if baseline_brand and other.brand_title and baseline_brand != other.brand_title:
                other.violations.append(f"Brand title inconsistency: '{other.brand_title}' vs '{baseline_brand}' in {baseline.filename}")

    def report(self):
        total_violations = sum(len(a.violations) for a in self.screen_audits)
        total_warnings = sum(len(a.warnings) for a in self.screen_audits)
        total_fixes = sum(len(a.fixes_applied) for a in self.screen_audits)

        for audit in self.screen_audits:
            status_icon = "❌" if audit.violations else ("⚠️" if audit.warnings else "✅")
            print(f"\n{status_icon} Screen: {audit.filename}")
            
            for fix in audit.fixes_applied:
                print(f"  🔧 FIXED: {fix}")
            for p in audit.passed:
                print(f"  ✅ {p}")
            for w in audit.warnings:
                print(f"  ⚠️  ADVISORY: {w}")
            for v in audit.violations:
                print(f"  ❌ VIOLATION: {v}")

        print("\n" + "=" * 65)
        print("📊 UI/UX AUDIT SUMMARY")
        print(f"  Screens Audited   : {len(self.screen_audits)}")
        print(f"  Auto-Fixes Done   : {total_fixes}")
        print(f"  Total Warnings    : {total_warnings}")
        print(f"  Total Violations  : {total_violations}")
        print("=" * 65)

        if total_violations > 0:
            print("❌ Audit Verdict: FAILED. Address violations above before Design Freeze.\n")
            return False
        else:
            print("✅ Audit Verdict: PASSED. Design system consistency & craftsmanship verified.\n")
            return True

    def generate_markdown_report(self, output_path):
        out_p = Path(output_path)
        out_p.parent.mkdir(parents=True, exist_ok=True)
        
        total_violations = sum(len(a.violations) for a in self.screen_audits)
        total_warnings = sum(len(a.warnings) for a in self.screen_audits)
        total_fixes = sum(len(a.fixes_applied) for a in self.screen_audits)

        lines = [
            "# Design System & UI/UX Consistency Audit Report",
            "",
            f"**Audit Status**: {'✅ PASSED' if total_violations == 0 else '❌ ACTION REQUIRED'}  ",
            f"**Target Directory**: `{self.target_dir}`  ",
            f"**Total Screens**: {len(self.screen_audits)}  ",
            f"**Auto-Fixes Applied**: {total_fixes}  ",
            f"**Open Violations**: {total_violations}  ",
            "",
            "---",
            "",
            "## Screen Breakdown",
            ""
        ]

        for audit in self.screen_audits:
            lines.append(f"### Screen: `{audit.filename}`")
            lines.append("")
            if audit.fixes_applied:
                lines.append("**Auto-Fixes Applied:**")
                for f in audit.fixes_applied:
                    lines.append(f"- 🔧 {f}")
                lines.append("")
            
            if audit.violations:
                lines.append("**Violations (Must Fix):**")
                for v in audit.violations:
                    lines.append(f"- ❌ {v}")
                lines.append("")

            if audit.warnings:
                lines.append("**Advisories / Polish Opportunities:**")
                for w in audit.warnings:
                    lines.append(f"- ⚠️ {w}")
                lines.append("")

            if audit.passed:
                lines.append("**Verified Passes:**")
                for p in audit.passed:
                    lines.append(f"- ✅ {p}")
                lines.append("")

        with open(out_p, "w", encoding="utf-8") as f:
            f.write("\n".join(lines))
        print(f"📝 Full audit report saved to: {out_p.resolve()}")


def main():
    parser = argparse.ArgumentParser(description="Professional UI/UX Consistency Auditor & Auto-Fixer")
    parser.add_argument("target_dir", nargs="?", default="docs/design/screens", help="Path to prototype screens or components folder")
    parser.add_argument("--mode", choices=["auto", "screens", "components"], default="auto", help="Audit mode (auto-detects components/ vs screens/)")
    parser.add_argument("--controls-only", action="store_true", help="Audit only primitive composition, inline styles, and control overrides")
    parser.add_argument("--fix", action="store_true", help="Automatically fix missing links, viewport tags, etc.")
    parser.add_argument("--report", help="Path to save markdown audit report (e.g. docs/specs/DESIGN_SYSTEM_AUDIT.md)")

    args = parser.parse_args()
    auditor = DesignSystemAuditor(args.target_dir, auto_fix=args.fix, mode=args.mode, controls_only=args.controls_only)
    success = auditor.run()

    if args.report:
        auditor.generate_markdown_report(args.report)

    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
