#!/usr/bin/env python3
"""
UI/UX Design Consistency Auditor & Auto-Fixer
Performs mechanical verification across:
  1. Prototype screens (docs/design/screens/) and component showcases (docs/design/components/)
  2. Application source trees (--mode app) for accessibility, old/new AI visual slop,
     motion discipline, copy/truthfulness, performance leads, and mobile native fit.

Usage:
  python3 scripts/design/uiux_audit.py docs/design/screens/
  python3 scripts/design/uiux_audit.py docs/design/components/ --mode components
  python3 scripts/design/uiux_audit.py src/ --mode app --platform web --fail-on noticeable
  python3 scripts/design/uiux_audit.py --list-rules
  python3 scripts/design/uiux_audit.py docs/design/screens/ --fix
  python3 scripts/design/uiux_audit.py docs/design/screens/ --report docs/specs/DESIGN_SYSTEM_AUDIT.md
"""

import os
import sys
import re
import json
import fnmatch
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

        # 8b. Unsolicited Indigo/Purple Gradient & Fake Pulsing Pill Detection
        purple_grad = re.findall(r"(?:from|via|to)-(?:purple|indigo|violet)-\d+|#(?:6366f1|8b5cf6|a855f7)\b", clean_content, re.IGNORECASE)
        if purple_grad:
            self.warnings.append(f"Generic AI-slop indigo/purple gradient/hex detected ({', '.join(set(purple_grad))}); use domain-calibrated DESIGN.md tokens.")
        if re.search(r"animate-pulse[^\"'\n]{0,80}(?:online|live|beta|v\d)", clean_content, re.IGNORECASE):
            self.warnings.append("Fake pulsing status pill ('animate-pulse' with online/live/beta) detected; remove unrequested decorative status badges.")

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

            # 10. Role Separation / RBAC Structure Check
            role_dir = self.file_path.parent.name.lower()
            if role_dir in {"public", "user", "tenant", "customer", "staff", "operator", "manager", "admin", "owner"} or 'data-roles=' in self.content:
                self.passed.append(f"Role-isolated screen structure verified ({role_dir}/)")
            else:
                self.warnings.append("Organize screens under dedicated screens/<role>/ subfolders (avoid flat dumps or #role-switcher)")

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

        groups = {}
        for audit in self.screen_audits:
            groups.setdefault(audit.file_path.parent, []).append(audit)

        for _, group_audits in groups.items():
            if len(group_audits) < 2:
                continue
            baseline = group_audits[0]
            baseline_nav = set(baseline.nav_items)
            baseline_brand = baseline.brand_title

            for other in group_audits[1:]:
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


SEVERITY_ORDER = {"critical": 3, "noticeable": 2, "minor": 1}

APP_SOURCE_EXTS = {
    ".tsx", ".jsx", ".ts", ".js", ".mjs", ".cjs",
    ".vue", ".svelte", ".astro", ".html", ".css", ".scss",
    ".dart", ".swift", ".kt", ".xml",
}

DEFAULT_IGNORE_DIRS = {
    "node_modules", ".next", ".nuxt", ".svelte-kit", "dist", "build",
    "out", ".git", ".venv", "venv", "__pycache__", "coverage", "ios/Pods",
}

APP_RULE_CATALOG = {
    "spec-leak": ("critical", "craft", "universal", "Internal spec/task ID (SCR-/M06-FE-/REQ-/FSD-) leaked in UI code.", "Replace internal identifiers with customer-facing domain copy."),
    "placeholder-slop": ("critical", "craft", "universal", "Lorem ipsum or placeholder persona/domain left in UI.", "Replace with realistic domain data or mark gaps explicitly during drafting."),
    "dead-href": ("noticeable", "craft", "web", "Anchor uses dead href='#' placeholder.", "Wire to a real route or use a <button type='button'> for in-page actions."),
    "unstyled-select": ("noticeable", "craft", "web", "Unstyled native <select> without design-system wrapper.", "Use custom popover select or approved .form-select primitive."),
    "clickable-div": ("noticeable", "accessibility", "web", "Click handler on non-interactive element (div/span/article/section).", "Use <button> for actions or <a href> for navigation so keyboard and screen readers work."),
    "focus-removed": ("noticeable", "accessibility", "web", "Focus outline removed without a :focus-visible replacement.", "Keep a visible 2px focus-visible ring/outline with offset using theme tokens."),
    "zoom-disabled": ("noticeable", "accessibility", "web", "Pinch-zoom disabled via user-scalable=no or maximum-scale=1.", "Remove zoom locks; set input font-size >= 16px to prevent iOS focus zoom."),
    "img-no-alt": ("noticeable", "accessibility", "web", "Image element missing alt attribute.", "Add descriptive alt text or alt='' for purely decorative images."),
    "placeholder-label": ("noticeable", "accessibility", "web", "Input relies on placeholder as its only label.", "Associate a real <label htmlFor>, wrap in <label>, or add aria-label."),
    "slop-gradient": ("noticeable", "looks-generated", "universal", "Purple/indigo/pink default AI gradient surface.", "Use a flat surface from DESIGN.md unless brand identity explicitly waives it."),
    "gradient-text": ("noticeable", "looks-generated", "web", "Gradient-clipped headline text (bg-clip-text + gradient).", "Use weight/size hierarchy in a solid contrast token from DESIGN.md."),
    "nested-cards": ("noticeable", "looks-generated", "universal", "Card container nested inside another card container.", "Keep one container level; separate inner items with spacing or a hairline divider."),
    "icon-tile": ("minor", "looks-generated", "universal", "Icon placed inside a tinted rounded square tile.", "Use inline icon in text color or drop decorative icon tiles when shape adds no meaning."),
    "tracked-caps-label": ("minor", "looks-generated", "universal", "Tracked uppercase micro-eyebrow label above sections/cards.", "Use sentence case one step down or let the section heading carry the section."),
    "decorative-status-dot": ("minor", "looks-generated", "universal", "Decorative tiny colored dot next to label without status context.", "Attach an explicit status label/shape users can act on, or remove it."),
    "glass-everywhere": ("minor", "looks-generated", "universal", "Heavy backdrop-blur glass applied across 3+ surfaces in one file.", "Keep blur/glass reserved for overlays and bars; make content cards opaque."),
    "sparkle-icon": ("minor", "looks-generated", "universal", "Sparkle glyph/icon used as AI decoration.", "Name the actual capability or action; avoid decorative AI badges."),
    "default-lucide": ("minor", "looks-generated", "web", "Generic mood icons (Rocket/Sparkles/Zap/ShieldCheck/Wand2) imported from lucide-react.", "Choose action-specific icons and apply your global house stroke/size token."),
    "emoji-icon": ("minor", "looks-generated", "universal", "Raw OS emoji in UI text/markup.", "Use the single SVG icon family locked in DESIGN.md (e.g. Lucide)."),
    "zinc-boilerplate": ("minor", "looks-generated", "web", "Raw Tailwind zinc/slate boilerplate classes used instead of DESIGN.md semantic tokens.", "Replace bg-zinc-*/border-zinc-*/bg-slate-* with calibrated var(--card)/var(--muted)/var(--border) tokens."),
    "system-font-default": ("minor", "looks-generated", "web", "Primary font-family starts with bare Inter/Segoe UI/Arial without loaded webfont declaration.", "Import style-authentic webfonts via <link>/@import/@font-face or document an explicit Inter waiver in DESIGN.md §0.1."),
    "three-orb-aurora": ("noticeable", "looks-generated", "web", "3+ stacked radial-gradient orbs used as shortcut background without visual media/texture.", "Use layered domain artwork, photographic scrim, or noise-grain texture behind surfaces."),
    "placeholder-avatar-svg": ("noticeable", "looks-generated", "web", "Stick-figure user silhouette SVG used inside an avatar container.", "Use a real portrait photograph or bespoke illustrated avatar asset."),
    "meta-ui-copy": ("noticeable", "truthfulness", "universal", "Self-referential CSS/anti-slop meta-commentary leaked into user-facing copy.", "Replace design-system self-talk with 100% authentic domain product copy."),
    "transition-all": ("minor", "motion", "web", "transition-all animates layout/paint properties indiscriminately.", "Specify transition-colors or transition-[transform,opacity]; never animate layout boxes."),
    "hover-scale": ("minor", "motion", "web", "Card/container scales up on hover.", "Indicate hover with subtle surface/border shift; reserve scale for button active press."),
    "decorative-pulse": ("minor", "motion", "web", "Pulsing/pinging animation on non-skeleton UI element.", "Animate only active loading skeletons or genuinely live indicators."),
    "entrance-everywhere": ("minor", "motion", "web", "3+ entrance fade/slide animations mounted in a single view.", "Let primary content render immediately; reserve entrances for dialogs/toasts/menus."),
    "reduced-motion": ("minor", "motion", "web", "CSS keyframes/animations declared without prefers-reduced-motion fallback.", "Add @media (prefers-reduced-motion: reduce) or motion-reduce: guards."),
    "oops-error": ("noticeable", "copy", "universal", "Vague 'Oops' or 'Something went wrong' error without cause or next step.", "State what failed in domain words and give a concrete recovery action (retry/check/support)."),
    "vague-button": ("minor", "copy", "universal", "Button label is generic ('Submit', 'OK', 'Click here', 'Learn more').", "Use verb + object copy (e.g. 'Save invoice', 'Simpan alamat')."),
    "welcome-back": ("minor", "copy", "universal", "'Welcome back' greeting consuming primary screen real estate.", "Lead with the returning user's top task or status summary."),
    "unverified-claim": ("noticeable", "truthfulness", "universal", "Unverified social proof or superlative marketing claim hardcoded in UI.", "Replace with a sourced metric/entity or mark [NEED: proof] until verified."),
    "invented-stat": ("minor", "truthfulness", "universal", "Hardcoded KPI percentage or stat literal inside metric markup.", "Bind metric tiles to real queries/state or mark explicitly as sample seed data."),
    "unvirtualized-list": ("noticeable", "performance", "universal", ".map() rendered directly inside a plain scroll container.", "Use virtualized lists (FlatList/FlashList/ListView.builder/@tanstack/virtual) for unbounded lists."),
    "drawer-nav": ("noticeable", "native-fit", "mobile", "Hamburger/drawer navigation hiding primary mobile destinations.", "Use native bottom tabs for 3-5 peer destinations unless many routes justify a drawer."),
    "back-gesture": ("noticeable", "native-fit", "mobile", "Deprecated WillPopScope or disabled native swipe-back gesture.", "Preserve edge-swipe/predictive back; guard only unsaved data loss (PopScope/usePreventRemove)."),
    "keyboard-cover": ("minor", "interaction", "mobile", "TextInput rendered without keyboard avoidance handling.", "Wrap screen in KeyboardAvoidingView / KeyboardAwareScrollView and check small viewports."),
    "fixed-text-size": ("minor", "accessibility", "mobile", "Font scaling disabled or clamped (allowFontScaling={false} / textScaleFactor).", "Honor OS dynamic type/font scaling and fix wrapping instead of locking scale."),
}

APP_CLICKABLE_NON_INTERACTIVE_RE = re.compile(
    r"<(?:div|span|article|section|li)\b(?=[^>]*\b(?:onClick|@click|onclick)\s*=)(?![^>]*\brole\s*=\s*[\"'](?:button|link|menuitem|option|tab)[\"'])(?![^>]*\btabIndex\b)[^>]*>",
    re.IGNORECASE,
)
APP_FOCUS_REMOVED_RE = re.compile(r"(?:\boutline-none\b|outline\s*:\s*(?:none|0)\b)", re.IGNORECASE)
APP_FOCUS_GUARD_RE = re.compile(r"(?:focus-visible:|focus:ring|ring-|:focus-visible)", re.IGNORECASE)
APP_ZOOM_DISABLED_RE = re.compile(r"(?:user-scalable\s*=\s*[\"']?(?:no|0)|maximum-scale\s*=\s*[\"']?1(?:\.0+)?\b)", re.IGNORECASE)
APP_IMG_TAG_RE = re.compile(r"<(?:img|Image)\b[^>]*>", re.IGNORECASE)
APP_INPUT_PLACEHOLDER_RE = re.compile(r"<(?:input|Input)\b(?=[^>]*\bplaceholder\s*=)[^>]*>", re.IGNORECASE)
APP_SLOP_GRADIENT_RE = re.compile(
    r"(?:from-(?:purple|indigo|violet|fuchsia)-\d+\b[^\"'`\n]{0,80}\b(?:to|via)-(?:pink|purple|indigo|violet|fuchsia)-\d+|linear-gradient\([^)]*(?:#(?:7c3aed|8b5cf6|a855f7|ec4899)|purple|violet))",
    re.IGNORECASE,
)
APP_GRADIENT_TEXT_RE = re.compile(r"(?=[^\"'\n]*\bbg-clip-text\b)(?=[^\"'\n]*\btext-transparent\b)[^\"'\n]*\bbg-gradient-", re.IGNORECASE)
APP_ICON_TILE_RE = re.compile(
    r"(?=[^\"'\n]*\b(?:w-(?:8|9|10|11|12)|size-(?:8|9|10|11|12))\b)(?=[^\"'\n]*\b(?:h-(?:8|9|10|11|12)|size-(?:8|9|10|11|12))\b)(?=[^\"'\n]*\brounded-(?:md|lg|xl|2xl)\b)[^\"'\n]*\bbg-[a-z0-9-]+(?:/\d+|-(?:50|100))\b",
    re.IGNORECASE,
)
APP_TRACKED_CAPS_RE = re.compile(
    r"(?=[^\"'\n]*\btext-(?:xs|\[10px\]|\[11px\])\b)(?=[^\"'\n]*\buppercase\b)[^\"'\n]*\btracking-(?:wide|wider|widest)\b",
    re.IGNORECASE,
)
APP_STATUS_DOT_RE = re.compile(r"<(?:span|div)\b[^>]*\b(?:w-2\s+h-2|h-2\s+w-2|size-2)\b[^>]*\brounded-full\b[^>]*>", re.IGNORECASE)
APP_TRANSITION_ALL_RE = re.compile(r"(?:\btransition-all\b|transition\s*:\s*all\b)", re.IGNORECASE)
APP_HOVER_SCALE_RE = re.compile(r"\b(?:group-)?hover:scale-(?:105|110|125)\b", re.IGNORECASE)
APP_DECORATIVE_PULSE_RE = re.compile(r"\banimate-(?:pulse|ping)\b", re.IGNORECASE)
APP_OOPS_ERROR_RE = re.compile(r"[\"'>\s](?:Oops[!,.]?|Something went wrong[!.]?|Terjadi kesalahan[!.]?)(?:[\"'\s<]|$)", re.IGNORECASE)
APP_OOPS_RECOVERY_RE = re.compile(r"(?:retry|try again|coba lagi|check|periksa|refresh|muat ulang|support|hubungi)", re.IGNORECASE)
APP_VAGUE_BUTTON_RE = re.compile(r"<(?:button|Button)\b[^>]*>\s*(?:Submit|Click here|Learn more|Get started|OK|Go)\s*</(?:button|Button)>", re.IGNORECASE)
APP_WELCOME_BACK_RE = re.compile(r"\b(?:Welcome back|Selamat datang kembali)\b", re.IGNORECASE)
APP_UNVERIFIED_CLAIM_RE = re.compile(
    r"\b(?:10,000\+\s*(?:users|teams|customers)|99\.9%\s*uptime|trusted by thousands|industry[- ]leading|#1\s+(?:platform|solution))\b",
    re.IGNORECASE,
)
APP_DEFAULT_LUCIDE_RE = re.compile(r"import\s*\{[^}]*\b(?:Rocket|Sparkles|Zap|ShieldCheck|Wand2)\b[^}]*\}\s*from\s*[\"']lucide-react[\"']")
APP_UNVIRTUALIZED_SCROLL_RE = re.compile(r"(?:<ScrollView\b|overflow-y-auto|SingleChildScrollView\b)", re.IGNORECASE)
APP_REDUCED_MOTION_RE = re.compile(r"@media\s*\(\s*prefers-reduced-motion", re.IGNORECASE)
APP_KEYFRAMES_RE = re.compile(r"(?:@keyframes\b|animation\s*:)", re.IGNORECASE)
APP_ZINC_BOILERPLATE_RE = re.compile(r"\b(?:bg|text|border)-(?:zinc|slate)-(?:50|100|200|300|400|500|600|700|800|900|950)\b")
APP_BARE_SYSTEM_FONT_RE = re.compile(r"(?:--font-(?:sans|display)|font-family)\s*:\s*[\"']?(?:Inter|Segoe UI|Arial)\b", re.IGNORECASE)
APP_WEBFONT_DECL_RE = re.compile(r"(?:fonts\.googleapis\.com|api\.fontshare\.com|@font-face|@import\s+url\()", re.IGNORECASE)
APP_STICK_AVATAR_RE = re.compile(r'class=["\'][^"\']*\bavatar\b[^"\']*["\'][^>]*>[\s\S]{0,260}?<circle[^>]*cx=["\']12["\'][^>]*cy=["\']8["\'][^>]*r=["\']4["\']', re.IGNORECASE)
APP_META_UI_COPY_RE = re.compile(
    r"(?:tanpa\s+(?:kotak\s+kartu\s+saas|latar\s+ungu|animasi\s+mengambang)|without\s+purple\s+gradient|frosted\s+glass\s+without|card\s+slop\b)",
    re.IGNORECASE,
)
APP_IGNORE_COMMENT_RE = re.compile(r"(?:uiux-audit-ignore|unslop-ignore)\s*:\s*([a-z0-9_,\s-]+)|(?:uiux-audit-ignore|unslop-ignore)\s+([a-z0-9_,-]+)", re.IGNORECASE)


STYLE_FAMILY_WAIVERS = {
    "default": set(),
    "swiss-editorial": {"tracked-caps-label"},
    "brutalist-expressive": {"tracked-caps-label", "hover-scale", "slop-gradient", "gradient-text"},
    "atmospheric-dark": {"glass-everywhere", "slop-gradient", "gradient-text", "tracked-caps-label"},
    "tactile-craft": {"tracked-caps-label", "icon-tile", "decorative-status-dot"},
    "retro-speculative": {"tracked-caps-label", "glass-everywhere", "slop-gradient", "gradient-text", "decorative-pulse"},
    "minimal-organic": set(),
}

STYLE_ALIASES = {
    "swiss-grid": "swiss-editorial",
    "editorial": "swiss-editorial",
    "bauhaus": "swiss-editorial",
    "constructivism": "swiss-editorial",
    "art-deco": "swiss-editorial",
    "neo-brutalism": "brutalist-expressive",
    "anti-design": "brutalist-expressive",
    "acid-graphics": "brutalist-expressive",
    "kinetic-brutalism": "brutalist-expressive",
    "pop-art": "brutalist-expressive",
    "memphis": "brutalist-expressive",
    "zine": "brutalist-expressive",
    "glassmorphism": "atmospheric-dark",
    "frost-ui": "atmospheric-dark",
    "frutiger-aero": "atmospheric-dark",
    "aurora-ui": "atmospheric-dark",
    "holographic": "atmospheric-dark",
    "dark-luxury": "atmospheric-dark",
    "chiaroscuro": "atmospheric-dark",
    "grainy-gradient": "atmospheric-dark",
    "liquid": "atmospheric-dark",
    "tactile-industrial": "tactile-craft",
    "skeuomorphism": "tactile-craft",
    "neumorphism": "tactile-craft",
    "claymorphism": "tactile-craft",
    "cad-blueprint": "tactile-craft",
    "blueprint": "tactile-craft",
    "papercraft": "tactile-craft",
    "origami": "tactile-craft",
    "hud-fui": "retro-speculative",
    "cyberpunk": "retro-speculative",
    "cyber-minimalism": "retro-speculative",
    "pixel-art": "retro-speculative",
    "retro-y2k": "retro-speculative",
    "vaporwave": "retro-speculative",
    "glitch": "retro-speculative",
    "steampunk": "retro-speculative",
    "groovy-70s": "retro-speculative",
    "japandi": "minimal-organic",
    "wabi-sabi": "minimal-organic",
    "monochrome": "minimal-organic",
    "biophilic": "minimal-organic",
    "solarpunk": "minimal-organic",
    "cottagecore": "minimal-organic",
    "bento-grid": "minimal-organic",
    "minimal-bento": "minimal-organic",
    "minimalis": "minimal-organic",
    "corporate-clean": "minimal-organic",
    "flat-design": "minimal-organic",
}


def resolve_style_family(style_name):
    key = (style_name or "default").strip().lower()
    if key in STYLE_FAMILY_WAIVERS:
        return key
    return STYLE_ALIASES.get(key, "default")


def load_audit_config(root_dir):
    """Load optional style, ignoreRules, and ignorePaths config from project root."""
    for rel in (".uiux-audit.json", ".solo-lifecycle/uiux-audit.json"):
        cfg_path = root_dir / rel
        if cfg_path.is_file():
            try:
                data = json.loads(cfg_path.read_text(encoding="utf-8"))
                return {
                    "style": data.get("style", "default"),
                    "ignoreRules": set(data.get("ignoreRules", [])),
                    "ignorePaths": list(data.get("ignorePaths", [])),
                }
            except Exception:
                return {"style": "default", "ignoreRules": set(), "ignorePaths": []}
    return {"style": "default", "ignoreRules": set(), "ignorePaths": []}


def detect_platform(root_dir, requested_platform):
    """Infer web vs mobile vs universal from project manifests when platform='auto'."""
    if requested_platform != "auto":
        return requested_platform
    has_web = (root_dir / "next.config.ts").exists() or (root_dir / "next.config.mjs").exists() or (root_dir / "vite.config.ts").exists() or (root_dir / "index.html").exists()
    has_mobile = (root_dir / "pubspec.yaml").exists() or (root_dir / "app.json").exists() or (root_dir / "Package.swift").exists()
    pkg_json = root_dir / "package.json"
    if pkg_json.is_file():
        try:
            pkg_text = pkg_json.read_text(encoding="utf-8", errors="ignore")
            if '"react-native"' in pkg_text or '"expo"' in pkg_text or '"@capacitor/core"' in pkg_text:
                has_mobile = True
            if '"next"' in pkg_text or '"react-dom"' in pkg_text or '"vue"' in pkg_text or '"svelte"' in pkg_text:
                has_web = True
        except Exception:
            pass
    if has_web and has_mobile:
        return "universal"
    if has_mobile:
        return "mobile"
    return "web"


def is_ignored_line(lines, idx, rule_id):
    """Check inline ignore directives on current line or previous line."""
    for check_idx in (idx, idx - 1):
        if 0 <= check_idx < len(lines):
            m = APP_IGNORE_COMMENT_RE.search(lines[check_idx])
            if m:
                raw = m.group(1) or m.group(2) or ""
                tokens = {t.strip().lower() for t in re.split(r"[\s,]+", raw) if t.strip()}
                if "all" in tokens or rule_id in tokens:
                    return True
    return False


def find_project_root(target_dir):
    """Walk up from target_dir to locate config/manifest root, defaulting to cwd."""
    start = target_dir.resolve()
    if start.is_file():
        start = start.parent
    for cand in (start, *start.parents):
        if any((cand / m).exists() for m in (".uiux-audit.json", ".solo-lifecycle/uiux-audit.json", "package.json", "pubspec.yaml")):
            return cand
    return Path.cwd()


class AppAuditor:
    """Static UI/UX anti-slop, accessibility, motion, and truthfulness auditor for app source code."""

    def __init__(self, target_dir, platform="auto", fail_on="noticeable", include_tests=False, json_output=False, style="auto"):
        self.target_dir = Path(target_dir)
        self.project_root = find_project_root(self.target_dir)
        self.config = load_audit_config(self.project_root)
        chosen_style = self.config.get("style", "default") if style == "auto" else style
        self.style_name = chosen_style
        self.style_family = resolve_style_family(chosen_style)
        self.style_waivers = STYLE_FAMILY_WAIVERS[self.style_family]
        self.platform = detect_platform(self.project_root, platform)
        self.fail_on = fail_on
        self.include_tests = include_tests
        self.json_output = json_output
        self.findings = []
        self.files_scanned = 0

    def _rule_enabled(self, rule_id):
        if rule_id in self.config["ignoreRules"] or rule_id in self.style_waivers:
            return False
        _, _, rule_platform, _, _ = APP_RULE_CATALOG[rule_id]
        if rule_platform == "universal" or self.platform == "universal":
            return True
        return rule_platform == self.platform

    def _add(self, rule_id, file_path, line_num, lines, snippet=""):
        if not self._rule_enabled(rule_id):
            return
        if is_ignored_line(lines, line_num - 1, rule_id):
            return
        severity, category, _, desc, fix = APP_RULE_CATALOG[rule_id]
        self.findings.append({
            "rule": rule_id,
            "severity": severity,
            "category": category,
            "file": str(file_path).replace("\\", "/"),
            "line": line_num,
            "message": desc,
            "fix": fix,
            "snippet": snippet.strip()[:120],
        })

    def _discover_files(self):
        if self.target_dir.is_file():
            return [self.target_dir]
        if not self.target_dir.exists():
            return []
        files = []
        for path in sorted(self.target_dir.rglob("*")):
            if not path.is_file() or path.suffix.lower() not in APP_SOURCE_EXTS:
                continue
            rel_path = path.relative_to(self.target_dir)
            rel_str = str(rel_path).replace("\\", "/")
            if any(part in DEFAULT_IGNORE_DIRS for part in rel_path.parts):
                continue
            if not self.include_tests and re.search(r"(?:\.(?:test|spec)\.|(?:^|/)__tests__/|(?:^|/)fixtures/)", rel_str, re.IGNORECASE):
                continue
            if any(fnmatch.fnmatch(rel_str, pat) for pat in self.config["ignorePaths"]):
                continue
            files.append(path)
        return files

    def _check_nested_cards(self, file_path, lines):
        depth = 0
        for idx, line in enumerate(lines, 1):
            opens = len(re.findall(r"<Card\b(?![^>]*/>)", line))
            closes = len(re.findall(r"</Card>", line))
            if opens > 0 and depth >= 1:
                self._add("nested-cards", file_path, idx, lines, line)
            depth = max(0, depth + opens - closes)

    def _audit_file(self, file_path, has_global_reduced_motion, has_global_webfont):
        try:
            text = file_path.read_text(encoding="utf-8")
        except Exception:
            return
        self.files_scanned += 1
        lines = text.splitlines()
        ext = file_path.suffix.lower()

        glass_count = 0
        entrance_count = 0
        has_local_reduced_motion = bool(APP_REDUCED_MOTION_RE.search(text)) or "motion-reduce:" in text or "useReducedMotion" in text
        has_local_webfont = has_global_webfont or bool(APP_WEBFONT_DECL_RE.search(text))
        has_scroll_container = bool(APP_UNVIRTUALIZED_SCROLL_RE.search(text))
        has_virtualized_list = bool(re.search(r"\b(?:FlatList|FlashList|ListView\.builder|LazyColumn|useVirtualizer)\b", text))

        if ext in {".tsx", ".jsx"}:
            self._check_nested_cards(file_path, lines)

        if ext in {".html", ".tsx", ".jsx", ".vue", ".svelte"}:
            for m in APP_STICK_AVATAR_RE.finditer(text):
                line_num = text[:m.start()].count("\n") + 1
                self._add("placeholder-avatar-svg", file_path, line_num, lines, m.group(0))

        if ext in {".css", ".scss"}:
            for bg_block in re.finditer(r"background(?:-image)?\s*:([^;{}]+);", text, re.IGNORECASE):
                val = bg_block.group(1)
                if val.lower().count("radial-gradient(") >= 3 and "url(" not in val.lower():
                    line_num = text[:bg_block.start()].count("\n") + 1
                    self._add("three-orb-aurora", file_path, line_num, lines, bg_block.group(0))

        for idx, line in enumerate(lines, 1):
            stripped = line.strip()
            if stripped.startswith("//") or stripped.startswith("/*") or stripped.startswith("*"):
                continue

            if SPEC_LEAK_PATTERN.search(line):
                self._add("spec-leak", file_path, idx, lines, line)
            if PLACEHOLDER_SLOP_PATTERN.search(line):
                self._add("placeholder-slop", file_path, idx, lines, line)
            if DEAD_HREF_PATTERN.search(line):
                self._add("dead-href", file_path, idx, lines, line)
            if UNSTYLED_SELECT_PATTERN.search(line) and ext == ".html":
                self._add("unstyled-select", file_path, idx, lines, line)

            if APP_CLICKABLE_NON_INTERACTIVE_RE.search(line):
                self._add("clickable-div", file_path, idx, lines, line)
            if APP_FOCUS_REMOVED_RE.search(line) and not APP_FOCUS_GUARD_RE.search(line):
                self._add("focus-removed", file_path, idx, lines, line)
            if APP_ZOOM_DISABLED_RE.search(line):
                self._add("zoom-disabled", file_path, idx, lines, line)
            for img_tag in APP_IMG_TAG_RE.findall(line):
                if not re.search(r"\balt\s*=", img_tag, re.IGNORECASE):
                    self._add("img-no-alt", file_path, idx, lines, img_tag)
            for inp_tag in APP_INPUT_PLACEHOLDER_RE.findall(line):
                if not re.search(r"\b(?:aria-label|aria-labelledby|id)\s*=", inp_tag, re.IGNORECASE):
                    context_window = "\n".join(lines[max(0, idx - 3):min(len(lines), idx + 2)])
                    if "<label" not in context_window.lower():
                        self._add("placeholder-label", file_path, idx, lines, inp_tag)

            if APP_SLOP_GRADIENT_RE.search(line):
                self._add("slop-gradient", file_path, idx, lines, line)
            if APP_GRADIENT_TEXT_RE.search(line):
                self._add("gradient-text", file_path, idx, lines, line)
            if APP_ICON_TILE_RE.search(line):
                self._add("icon-tile", file_path, idx, lines, line)
            if APP_TRACKED_CAPS_RE.search(line):
                self._add("tracked-caps-label", file_path, idx, lines, line)
            if APP_STATUS_DOT_RE.search(line) and "animate-spin" not in line and "sr-only" not in line:
                self._add("decorative-status-dot", file_path, idx, lines, line)
            if "backdrop-blur" in line:
                glass_count += 1
                if glass_count == 3:
                    self._add("glass-everywhere", file_path, idx, lines, line)
            if "<Sparkles" in line or "<Sparkle" in line or "lucide-sparkles" in line:
                self._add("sparkle-icon", file_path, idx, lines, line)
            if APP_DEFAULT_LUCIDE_RE.search(line):
                self._add("default-lucide", file_path, idx, lines, line)
            if EMOJI_PATTERN.search(line):
                self._add("emoji-icon", file_path, idx, lines, line)
            if APP_ZINC_BOILERPLATE_RE.search(line):
                self._add("zinc-boilerplate", file_path, idx, lines, line)
            if ext in {".css", ".scss"} and APP_BARE_SYSTEM_FONT_RE.search(line) and not has_local_webfont:
                self._add("system-font-default", file_path, idx, lines, line)
            if APP_META_UI_COPY_RE.search(line):
                self._add("meta-ui-copy", file_path, idx, lines, line)

            if APP_TRANSITION_ALL_RE.search(line):
                self._add("transition-all", file_path, idx, lines, line)
            if APP_HOVER_SCALE_RE.search(line) and "card" in "\n".join(lines[max(0, idx - 2):idx + 1]).lower():
                self._add("hover-scale", file_path, idx, lines, line)
            if APP_DECORATIVE_PULSE_RE.search(line):
                ctx = "\n".join(lines[max(0, idx - 2):min(len(lines), idx + 2)]).lower()
                if not any(k in ctx for k in ("skeleton", "loading", "placeholder", "aria-busy")):
                    self._add("decorative-pulse", file_path, idx, lines, line)
            if "initial={{ opacity: 0" in line or "animate-in fade-in" in line:
                entrance_count += 1
                if entrance_count == 3:
                    self._add("entrance-everywhere", file_path, idx, lines, line)
            if ext in {".css", ".scss"} and APP_KEYFRAMES_RE.search(line) and not (has_local_reduced_motion or has_global_reduced_motion):
                self._add("reduced-motion", file_path, idx, lines, line)

            if APP_OOPS_ERROR_RE.search(line) and not APP_OOPS_RECOVERY_RE.search(line):
                self._add("oops-error", file_path, idx, lines, line)
            if APP_VAGUE_BUTTON_RE.search(line):
                self._add("vague-button", file_path, idx, lines, line)
            if APP_WELCOME_BACK_RE.search(line):
                self._add("welcome-back", file_path, idx, lines, line)
            if APP_UNVERIFIED_CLAIM_RE.search(line):
                self._add("unverified-claim", file_path, idx, lines, line)

            if has_scroll_container and not has_virtualized_list and ".map(" in line:
                self._add("unvirtualized-list", file_path, idx, lines, line)
            if re.search(r"\b(?:createDrawerNavigator|DrawerNavigator|Drawer\()\b", line):
                self._add("drawer-nav", file_path, idx, lines, line)
            if re.search(r"\b(?:WillPopScope|gestureEnabled\s*:\s*false)\b", line):
                self._add("back-gesture", file_path, idx, lines, line)
            if re.search(r"\b(?:allowFontScaling\s*=\s*\{?\s*false|textScaleFactor\s*:)\b", line):
                self._add("fixed-text-size", file_path, idx, lines, line)

        if "<TextInput" in text and not any(k in text for k in ("KeyboardAvoidingView", "KeyboardAwareScrollView", "automaticallyAdjustKeyboardInsets")):
            line_num = next((i for i, l in enumerate(lines, 1) if "<TextInput" in l), 1)
            self._add("keyboard-cover", file_path, line_num, lines, "<TextInput ...>")

    def run(self):
        files = self._discover_files()
        css_files = [f for f in files if f.suffix.lower() in {".css", ".scss"}]
        has_global_reduced_motion = any(
            APP_REDUCED_MOTION_RE.search(f.read_text(encoding="utf-8", errors="ignore"))
            for f in css_files
        )
        has_global_webfont = any(
            APP_WEBFONT_DECL_RE.search(f.read_text(encoding="utf-8", errors="ignore"))
            for f in files
        )
        for f in files:
            self._audit_file(f, has_global_reduced_motion, has_global_webfont)

        threshold = SEVERITY_ORDER[self.fail_on]
        blocking = [f for f in self.findings if SEVERITY_ORDER[f["severity"]] >= threshold]

        if self.json_output:
            print(json.dumps({
                "mode": "app",
                "platform": self.platform,
                "style": self.style_name,
                "styleFamily": self.style_family,
                "filesScanned": self.files_scanned,
                "failOn": self.fail_on,
                "blockingCount": len(blocking),
                "totalFindings": len(self.findings),
                "findings": self.findings,
            }, indent=2))
            return len(blocking) == 0

        print(f"\n🔎 UI/UX App Source Audit (platform={self.platform}, style={self.style_name}->{self.style_family}, fail-on={self.fail_on}) on {self.files_scanned} file(s)")
        print("=" * 65)
        for item in self.findings:
            icon = "❌" if SEVERITY_ORDER[item["severity"]] >= threshold else "⚠️"
            print(f"  {icon} [{item['severity'].upper()}] {item['rule']} — {item['file']}:{item['line']}")
            print(f"     {item['message']}")
            print(f"     Fix: {item['fix']}")
        print("=" * 65)
        print(f"📊 Files: {self.files_scanned} | Total findings: {len(self.findings)} | Blocking (>={self.fail_on}): {len(blocking)}")
        if blocking:
            print("❌ App UI/UX Audit Verdict: FAILED.")
            return False
        print("✅ App UI/UX Audit Verdict: PASSED.")
        return True

    def generate_markdown_report(self, output_path):
        out_p = Path(output_path)
        out_p.parent.mkdir(parents=True, exist_ok=True)
        threshold = SEVERITY_ORDER[self.fail_on]
        blocking = [f for f in self.findings if SEVERITY_ORDER[f["severity"]] >= threshold]
        lines = [
            "# Application UI/UX & Anti-Slop Audit Report",
            "",
            f"**Status**: {'✅ PASSED' if not blocking else '❌ ACTION REQUIRED'}  ",
            f"**Platform**: `{self.platform}`  ",
            f"**Files Scanned**: {self.files_scanned}  ",
            f"**Blocking Findings (>= {self.fail_on})**: {len(blocking)}  ",
            f"**Total Findings**: {len(self.findings)}  ",
            "",
            "| Severity | Rule | Location | Message | Fix |",
            "| :--- | :--- | :--- | :--- | :--- |",
        ]
        for item in self.findings:
            lines.append(
                f"| `{item['severity']}` | `{item['rule']}` | `{item['file']}:{item['line']}` | {item['message']} | {item['fix']} |"
            )
        out_p.write_text("\n".join(lines), encoding="utf-8")


def print_rule_catalog():
    for rule_id, (sev, cat, plat, desc, fix) in APP_RULE_CATALOG.items():
        print(f"{rule_id:<22} {sev:<10} {cat:<16} [{plat}] {desc}")
        print(f"{'':22} Fix: {fix}")


def main():
    parser = argparse.ArgumentParser(description="Professional UI/UX Consistency Auditor & Auto-Fixer")
    parser.add_argument("target_dir", nargs="?", default="docs/design/screens", help="Path to prototype screens, components, or app source folder")
    parser.add_argument("--mode", choices=["auto", "screens", "components", "app"], default="auto", help="Audit mode (auto-detects components/ vs screens/ vs app/)")
    parser.add_argument("--controls-only", action="store_true", help="Audit only primitive composition, inline styles, and control overrides")
    parser.add_argument("--fix", action="store_true", help="Automatically fix missing links, viewport tags, etc. (prototype modes)")
    parser.add_argument("--report", help="Path to save markdown audit report (e.g. docs/specs/DESIGN_SYSTEM_AUDIT.md)")
    parser.add_argument("--platform", choices=["auto", "web", "mobile", "universal"], default="auto", help="Target platform for --mode app")
    parser.add_argument("--style", default="auto", help="Style movement profile (e.g. swiss-grid, neo-brutalism, glassmorphism, dark-luxury, tactile-industrial, hud-fui)")
    parser.add_argument("--fail-on", choices=["critical", "noticeable", "minor"], default="noticeable", help="Severity threshold that exits non-zero in --mode app")
    parser.add_argument("--include-tests", action="store_true", help="Include test/fixture files in --mode app")
    parser.add_argument("--json", action="store_true", help="Emit JSON output in --mode app")
    parser.add_argument("--list-rules", action="store_true", help="List all supported --mode app rules and exit")

    args = parser.parse_args()
    if args.list_rules:
        print_rule_catalog()
        sys.exit(0)

    resolved_mode = args.mode
    if resolved_mode == "auto":
        target_p = Path(args.target_dir)
        norm_target = str(target_p).replace("\\", "/").lower()
        if "design/components" not in norm_target and "design/screens" not in norm_target and target_p.exists():
            has_html = any(target_p.rglob("*.html")) if target_p.is_dir() else target_p.suffix.lower() == ".html"
            has_app_src = any(
                p.suffix.lower() in {".tsx", ".jsx", ".vue", ".svelte", ".dart", ".swift", ".kt"}
                for p in (target_p.rglob("*") if target_p.is_dir() else [target_p])
                if p.is_file()
            )
            if has_app_src and not has_html:
                resolved_mode = "app"

    if resolved_mode == "app":
        auditor = AppAuditor(
            args.target_dir,
            platform=args.platform,
            fail_on=args.fail_on,
            include_tests=args.include_tests,
            json_output=args.json,
            style=args.style,
        )
    else:
        auditor = DesignSystemAuditor(args.target_dir, auto_fix=args.fix, mode=resolved_mode, controls_only=args.controls_only)

    success = auditor.run()
    if args.report:
        auditor.generate_markdown_report(args.report)

    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
