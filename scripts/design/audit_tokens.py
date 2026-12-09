#!/usr/bin/env python3
"""
Design Token & Contrast Auditor (Zero External Dependencies)

Audits CSS custom-property files (*.css) or W3C/nested JSON token files (*.json) for:
  1. WCAG 2.1 contrast ratios on foreground/background pairs (light & dark themes)
  2. Circular or unresolved CSS var(--...) reference chains
  3. Generic unbranded default hex leaks (e.g. raw Tailwind blue/indigo/zinc defaults)
  4. Duplicate token shadowing inside the same theme block

Usage:
  python3 scripts/design/audit_tokens.py path/to/tokens.css
  python3 scripts/design/audit_tokens.py path/to/tokens.json --json
  python3 scripts/design/audit_tokens.py src/app/globals.css --min-contrast 4.5
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple


GENERIC_DEFAULTS = {
    "#3b82f6": "default Tailwind blue-500",
    "#2563eb": "default Tailwind blue-600",
    "#6366f1": "default Tailwind indigo-500",
    "#4f46e5": "default Tailwind indigo-600",
    "#8b5cf6": "default Tailwind violet-500",
    "#a855f7": "default Tailwind purple-500",
    "#71717a": "default Tailwind zinc-500",
}

TEXT_HINT = re.compile(r"(text|foreground|fg|ink|label|heading|body)", re.I)
BG_HINT = re.compile(r"(bg|background|surface|canvas|card|popover|page)", re.I)
MUTED_HINT = re.compile(r"(muted|secondary|subtle|disabled|placeholder)", re.I)
PRIMARY_HINT = re.compile(r"(primary|accent|brand|action)", re.I)


def strip_css_comments(css: str) -> str:
    return re.sub(r"/\*.*?\*/", "", css, flags=re.S)


def parse_hex_color(raw: str) -> Optional[Tuple[int, int, int]]:
    s = raw.strip().lower()
    m = re.fullmatch(r"#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})", s)
    if not m:
        return None
    h = m.group(1)
    if len(h) == 3:
        return (int(h[0] * 2, 16), int(h[1] * 2, 16), int(h[2] * 2, 16))
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def parse_rgb_color(raw: str) -> Optional[Tuple[int, int, int]]:
    m = re.fullmatch(
        r"rgba?\(\s*(\d{1,3})\s*[,\s]\s*(\d{1,3})\s*[,\s]\s*(\d{1,3})(?:\s*[,/]\s*[\d.%]+)?\s*\)",
        raw.strip().lower(),
    )
    if not m:
        return None
    r, g, b = int(m.group(1)), int(m.group(2)), int(m.group(3))
    if max(r, g, b) > 255:
        return None
    return (r, g, b)


def parse_color(raw: str) -> Optional[Tuple[int, int, int]]:
    return parse_hex_color(raw) or parse_rgb_color(raw)


def rel_luminance(rgb: Tuple[int, int, int]) -> float:
    def channel(c: int) -> float:
        s = c / 255.0
        return s / 12.92 if s <= 0.03928 else ((s + 0.055) / 1.055) ** 2.4

    r, g, b = rgb
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)


def contrast_ratio(c1: Tuple[int, int, int], c2: Tuple[int, int, int]) -> float:
    l1 = rel_luminance(c1)
    l2 = rel_luminance(c2)
    hi, lo = max(l1, l2), min(l1, l2)
    return (hi + 0.05) / (lo + 0.05)


def extract_css_blocks(css: str) -> Dict[str, List[Tuple[str, str]]]:
    cleaned = strip_css_comments(css)
    themes: Dict[str, List[Tuple[str, str]]] = {"light": [], "dark": []}

    # Match top-level selector blocks (skip @media nesting by unwrapping dark media queries)
    dark_media = re.findall(
        r"@media\s*\([^)]*prefers-color-scheme\s*:\s*dark[^)]*\)\s*\{((?:[^{}]|\{[^{}]*\})*)\}",
        cleaned,
        flags=re.I | re.S,
    )
    for inner in dark_media:
        for name, val in re.findall(r"(--[A-Za-z0-9_-]+)\s*:\s*([^;{}]+);", inner):
            themes["dark"].append((name.strip(), val.strip()))
    without_dark_media = re.sub(
        r"@media\s*\([^)]*prefers-color-scheme\s*:\s*dark[^)]*\)\s*\{(?:[^{}]|\{[^{}]*\})*\}",
        "",
        cleaned,
        flags=re.I | re.S,
    )

    for sel, body in re.findall(r"([^{}@]+)\{([^{}]+)\}", without_dark_media):
        sel_clean = sel.strip()
        is_dark = bool(re.search(r"(\.dark\b|data-theme\s*=\s*['\"]?dark)", sel_clean, re.I))
        bucket = "dark" if is_dark else "light"
        for name, val in re.findall(r"(--[A-Za-z0-9_-]+)\s*:\s*([^;]+);", body):
            themes[bucket].append((name.strip(), val.strip()))
    return themes


def flatten_json_tokens(obj: object, prefix: str = "") -> List[Tuple[str, str]]:
    out: List[Tuple[str, str]] = []
    if isinstance(obj, dict):
        if "$value" in obj and isinstance(obj["$value"], (str, int, float)):
            out.append((f"--{prefix}", str(obj["$value"])))
            return out
        if "value" in obj and isinstance(obj["value"], (str, int, float)) and len(obj) <= 4:
            out.append((f"--{prefix}", str(obj["value"])))
            return out
        for k, v in obj.items():
            nxt = f"{prefix}-{k}" if prefix else str(k)
            out.extend(flatten_json_tokens(v, nxt))
    elif isinstance(obj, (str, int, float)) and prefix:
        out.append((f"--{prefix}", str(obj)))
    return out


def resolve_var(
    name: str,
    lookup: Dict[str, str],
    chain: Optional[List[str]] = None,
) -> Tuple[Optional[str], Optional[str]]:
    seen = list(chain or [])
    if name in seen:
        return None, f"Circular var() reference: {' -> '.join(seen + [name])}"
    if name not in lookup:
        return None, f"Unresolved var({name})"
    val = lookup[name]
    m = re.fullmatch(r"var\(\s*(--[A-Za-z0-9_-]+)(?:\s*,\s*([^)]+))?\s*\)", val)
    if not m:
        # Also resolve JSON alias style {color.primitive.gray.900}
        jm = re.fullmatch(r"\{([A-Za-z0-9_.-]+)\}", val)
        if jm:
            target = "--" + jm.group(1).replace(".", "-")
            return resolve_var(target, lookup, seen + [name])
        return val, None
    target = m.group(1)
    fallback = m.group(2).strip() if m.group(2) else None
    resolved, err = resolve_var(target, lookup, seen + [name])
    if resolved is None and fallback:
        return fallback, None
    return resolved, err


def audit_theme(
    theme_name: str,
    entries: List[Tuple[str, str]],
    base_lookup: Dict[str, str],
    min_contrast: float,
) -> Tuple[List[dict], List[dict], dict]:
    errors: List[dict] = []
    warnings: List[dict] = []
    seen_keys: Dict[str, str] = {}
    lookup = dict(base_lookup)

    for k, v in entries:
        if k in seen_keys and seen_keys[k] != v:
            warnings.append(
                {
                    "rule": "token-shadowing",
                    "theme": theme_name,
                    "token": k,
                    "detail": f"Redeclared in {theme_name}: '{seen_keys[k]}' -> '{v}'",
                }
            )
        seen_keys[k] = v
        lookup[k] = v

    resolved_colors: Dict[str, Tuple[int, int, int]] = {}
    for k in seen_keys:
        val, err = resolve_var(k, lookup)
        if err:
            errors.append({"rule": "var-chain", "theme": theme_name, "token": k, "detail": err})
            continue
        if val is None:
            continue
        hex_norm = val.strip().lower()
        if hex_norm in GENERIC_DEFAULTS:
            warnings.append(
                {
                    "rule": "generic-default-hex",
                    "theme": theme_name,
                    "token": k,
                    "detail": f"Uses {hex_norm} ({GENERIC_DEFAULTS[hex_norm]}) — verify intentional brand fit",
                }
            )
        rgb = parse_color(val)
        if rgb:
            resolved_colors[k] = rgb

    # Identify primary background / surface tokens and foreground / text tokens
    bg_tokens = {
        k: rgb
        for k, rgb in resolved_colors.items()
        if BG_HINT.search(k) and not TEXT_HINT.search(k)
    }
    fg_tokens = {
        k: rgb
        for k, rgb in resolved_colors.items()
        if TEXT_HINT.search(k) and not re.search(r"disabled|inverse|on-primary", k, re.I)
    }

    # Check primary page background against primary/secondary text tokens
    primary_bgs = [
        (k, rgb)
        for k, rgb in bg_tokens.items()
        if re.search(r"(background$|bg-primary$|canvas$|surface$|card$)", k, re.I)
    ]
    if not primary_bgs and bg_tokens:
        primary_bgs = [next(iter(bg_tokens.items()))]

    checked_pairs = 0
    for bg_k, bg_rgb in primary_bgs:
        for fg_k, fg_rgb in fg_tokens.items():
            # Skip cross-component foregrounds like --primary-foreground against page background
            if PRIMARY_HINT.search(fg_k) or re.search(r"(destructive|warning|success|info)", fg_k, re.I):
                continue
            ratio = contrast_ratio(fg_rgb, bg_rgb)
            checked_pairs += 1
            threshold = 3.0 if MUTED_HINT.search(fg_k) else min_contrast
            if ratio < threshold:
                errors.append(
                    {
                        "rule": "wcag-contrast",
                        "theme": theme_name,
                        "token": f"{fg_k} on {bg_k}",
                        "detail": f"Contrast {ratio:.2f}:1 < {threshold:.1f}:1 minimum",
                    }
                )

    # Check matched X + X-foreground pairs (e.g. --primary and --primary-foreground)
    for k, bg_rgb in resolved_colors.items():
        fg_candidate = f"{k}-foreground"
        if fg_candidate in resolved_colors:
            ratio = contrast_ratio(resolved_colors[fg_candidate], bg_rgb)
            checked_pairs += 1
            if ratio < min_contrast:
                errors.append(
                    {
                        "rule": "wcag-pair-contrast",
                        "theme": theme_name,
                        "token": f"{fg_candidate} on {k}",
                        "detail": f"Contrast {ratio:.2f}:1 < {min_contrast:.1f}:1 minimum",
                    }
                )

    stats = {
        "tokens": len(seen_keys),
        "resolved_colors": len(resolved_colors),
        "contrast_pairs_checked": checked_pairs,
    }
    return errors, warnings, stats


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Audit CSS or JSON design tokens for WCAG contrast, var() cycles, and generic defaults."
    )
    parser.add_argument("files", nargs="+", help="Path(s) to CSS or JSON token files")
    parser.add_argument("--min-contrast", type=float, default=4.5, help="WCAG AA text contrast floor (default: 4.5)")
    parser.add_argument("--json", action="store_true", help="Output machine-readable JSON")
    parser.add_argument(
        "--fail-on",
        choices=["error", "warn"],
        default="error",
        help="Exit non-zero on error (default) or warn",
    )
    args = parser.parse_args()

    all_errors: List[dict] = []
    all_warnings: List[dict] = []
    file_reports: List[dict] = []

    for raw_path in args.files:
        p = Path(raw_path)
        if not p.exists():
            all_errors.append({"rule": "io", "file": raw_path, "detail": "File not found"})
            continue

        content = p.read_text(encoding="utf-8")
        if p.suffix.lower() == ".json":
            try:
                data = json.loads(content)
            except json.JSONDecodeError as exc:
                all_errors.append({"rule": "parse", "file": raw_path, "detail": f"Invalid JSON: {exc}"})
                continue
            themes = {"light": flatten_json_tokens(data), "dark": []}
        else:
            themes = extract_css_blocks(content)

        light_lookup = {k: v for k, v in themes["light"]}
        file_stats = {}
        for tname in ("light", "dark"):
            if not themes[tname]:
                continue
            base = {} if tname == "light" else light_lookup
            errs, warns, stats = audit_theme(tname, themes[tname], base, args.min_contrast)
            for item in errs:
                item["file"] = raw_path
            for item in warns:
                item["file"] = raw_path
            all_errors.extend(errs)
            all_warnings.extend(warns)
            file_stats[tname] = stats

        file_reports.append({"file": raw_path, "themes": file_stats})

    status = "PASS"
    if all_errors or (args.fail_on == "warn" and all_warnings):
        status = "FAIL"

    payload = {
        "status": status,
        "files": file_reports,
        "errors": all_errors,
        "warnings": all_warnings,
    }

    if args.json:
        print(json.dumps(payload, indent=2))
    else:
        print(f"=== Design Token Audit: {status} ===")
        for rep in file_reports:
            print(f"File: {rep['file']}")
            for tname, st in rep["themes"].items():
                print(
                    f"  [{tname}] tokens={st['tokens']} colors={st['resolved_colors']} "
                    f"contrast_pairs={st['contrast_pairs_checked']}"
                )
        for e in all_errors:
            print(f"  FAIL [{e['rule']}] ({e.get('theme', '-')}) {e.get('token', e.get('file'))}: {e['detail']}")
        for w in all_warnings:
            print(f"  WARN [{w['rule']}] ({w.get('theme', '-')}) {w.get('token', w.get('file'))}: {w['detail']}")

    return 0 if status == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
