#!/usr/bin/env python3
"""
Royalty-Free Font Matcher & Asset License Guide for M04 UI/UX Prototyping.

Helps convert screenshot font observations or proprietary/commercial font names into
verified 100% royalty-free (SIL OFL 1.1 / Apache 2.0 / ITF-FTL) Google Fonts & Fontshare
alternatives, and lists approved royalty-free sources for Fonts, Images, Icons, and Audio/Music.

Usage:
  python scripts/design/match_fonts.py --like "Neue Haas Grotesk"
  python scripts/design/match_fonts.py --style swiss-editorial
  python scripts/design/match_fonts.py --traits "condensed technical mono"
  python scripts/design/match_fonts.py --image docs/design/inspiration/ref-01.png
  python scripts/design/match_fonts.py --list-sources
"""

import argparse
import colorsys
import json
import sys
from pathlib import Path

# Curated database of royalty-free font families (verified weights + licenses)
ROYALTY_FREE_FONTS = {
    "IBM Plex Sans": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "neo-grotesque",
        "weights": [400, 500, 600, 700],
        "traits": ["clean", "neutral", "technical", "swiss", "corporate", "editorial", "readable"],
        "gf_spec": "IBM+Plex+Sans:wght@400;500;600;700",
    },
    "Instrument Sans": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "geometric-grotesque",
        "weights": [400, 500, 600, 700],
        "traits": ["modern", "precision", "minimal", "bento", "ui", "clean", "product"],
        "gf_spec": "Instrument+Sans:wght@400;500;600;700",
    },
    "Plus Jakarta Sans": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "geometric-humanist",
        "weights": [400, 500, 600, 700],
        "traits": ["saas", "warm", "friendly", "indonesian", "operational", "ui", "geometric"],
        "gf_spec": "Plus+Jakarta+Sans:wght@400;500;600;700",
    },
    "DM Sans": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "geometric-sans",
        "weights": [400, 500, 700],
        "traits": ["geometric", "clean", "poster", "zine", "neo-brutalism", "minimal"],
        "gf_spec": "DM+Sans:wght@400;500;700",
    },
    "Space Grotesk": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "proportional-tech-sans",
        "weights": [400, 500, 600, 700],
        "traits": ["quirky", "technical", "brutalist", "cad", "fintech", "ai", "display"],
        "gf_spec": "Space+Grotesk:wght@400;500;600;700",
    },
    "Syne": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "expressive-display",
        "weights": [700, 800],
        "traits": ["wide", "swiss", "art", "editorial", "poster", "bold", "display"],
        "gf_spec": "Syne:wght@700;800",
    },
    "Archivo Black": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "heavy-grotesque-display",
        "weights": [400],
        "traits": ["heavy", "brutalist", "poster", "impact", "headline", "display"],
        "gf_spec": "Archivo+Black",
    },
    "Archivo": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "grotesque",
        "weights": [400, 500, 600, 700],
        "traits": ["grotesque", "helvetica", "swiss", "compact", "editorial", "ui"],
        "gf_spec": "Archivo:wght@400;500;600;700",
    },
    "Manrope": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "modern-sans",
        "weights": [400, 500, 600, 700],
        "traits": ["luxury", "quiet", "refined", "geometric", "clean", "dark-mode"],
        "gf_spec": "Manrope:wght@400;500;600;700",
    },
    "Outfit": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "geometric-sans",
        "weights": [400, 500, 600, 700],
        "traits": ["open", "glassmorphism", "spatial", "futura", "clean", "rounded-geometric"],
        "gf_spec": "Outfit:wght@400;500;600;700",
    },
    "Barlow": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "industrial-grotesque",
        "weights": [400, 500, 600, 700],
        "traits": ["industrial", "hardware", "din", "condensed-feel", "tactile", "cad"],
        "gf_spec": "Barlow:wght@400;500;600;700",
    },
    "Chakra Petch": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "chamfered-tech-display",
        "weights": [600, 700],
        "traits": ["hud", "synth", "hardware", "sci-fi", "industrial", "chamfered", "display"],
        "gf_spec": "Chakra+Petch:wght@600;700",
    },
    "Bricolage Grotesque": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "expressive-grotesque",
        "weights": [400, 500, 600, 700],
        "traits": ["editorial", "warm", "expressive", "brand", "humanist", "modern"],
        "gf_spec": "Bricolage+Grotesque:wght@400;500;600;700",
    },
    "Cormorant Garamond": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "high-contrast-serif",
        "weights": [400, 500, 600],
        "traits": ["luxury", "serif", "garamond", "editorial", "horology", "high-contrast", "display"],
        "gf_spec": "Cormorant+Garamond:ital,wght@0,400;0,500;0,600;1,400",
    },
    "Newsreader": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "editorial-serif",
        "weights": [400, 500],
        "traits": ["serif", "editorial", "article", "newspaper", "book", "italic"],
        "gf_spec": "Newsreader:ital,wght@0,400;0,500;1,400",
    },
    "Playfair Display": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "didone-serif",
        "weights": [400, 500, 600, 700],
        "traits": ["didot", "bodoni", "fashion", "luxury", "high-contrast", "serif", "display"],
        "gf_spec": "Playfair+Display:ital,wght@0,400;0,600;0,700;1,400",
    },
    "Fraunces": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "soft-serif",
        "weights": [400, 600, 700],
        "traits": ["cooper", "soft-serif", "craft", "warm", "vintage", "display"],
        "gf_spec": "Fraunces:opsz,wght@9..144,400;9..144,600;9..144,700",
    },
    "Satoshi": {
        "source": "Fontshare",
        "license": "ITF Free Font License (Commercial OK)",
        "category": "modern-geometric-sans",
        "weights": [400, 500, 700],
        "traits": ["bento", "industrial", "minimal", "braun", "clean", "product"],
        "fontshare_spec": "satoshi@400,500,700",
    },
    "IBM Plex Mono": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "technical-mono",
        "weights": [400, 500, 600, 700],
        "traits": ["mono", "tabular", "swiss", "bento", "code", "ledger"],
        "gf_spec": "IBM+Plex+Mono:wght@400;500;600;700",
    },
    "Azeret Mono": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "instrument-mono",
        "weights": [400, 500, 700],
        "traits": ["mono", "hardware", "oscilloscope", "lab", "industrial", "cad"],
        "gf_spec": "Azeret+Mono:wght@400;500;700",
    },
    "Space Mono": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "editorial-mono",
        "weights": [400, 700],
        "traits": ["mono", "brutalist", "zine", "stamp", "poster", "retro"],
        "gf_spec": "Space+Mono:wght@400;700",
    },
    "JetBrains Mono": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "code-mono",
        "weights": [400, 500, 600, 700],
        "traits": ["mono", "code", "devtools", "spatial", "glassmorphism", "tabular"],
        "gf_spec": "JetBrains+Mono:wght@400;500;600;700",
    },
    "Share Tech Mono": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "hud-mono",
        "weights": [400],
        "traits": ["mono", "hud", "telemetry", "sci-fi", "terminal"],
        "gf_spec": "Share+Tech+Mono",
    },
    "Silkscreen": {
        "source": "Google Fonts",
        "license": "SIL OFL 1.1",
        "category": "pixel-display",
        "weights": [400, 700],
        "traits": ["pixel", "8-bit", "retro", "bitmap", "arcade"],
        "gf_spec": "Silkscreen:wght@400;700",
    },
}

# Mapping proprietary / commercial / classic fonts to royalty-free equivalents
COMMERCIAL_TO_FREE = {
    "helvetica": ["Archivo", "IBM Plex Sans", "Instrument Sans"],
    "helvetica neue": ["Archivo", "Instrument Sans", "IBM Plex Sans"],
    "neue haas grotesk": ["Instrument Sans", "Archivo", "IBM Plex Sans"],
    "arial": ["IBM Plex Sans", "Archivo", "Plus Jakarta Sans"],
    "sf pro": ["Plus Jakarta Sans", "Instrument Sans", "Manrope"],
    "san francisco": ["Plus Jakarta Sans", "Instrument Sans", "Manrope"],
    "inter": ["Instrument Sans", "IBM Plex Sans", "Plus Jakarta Sans"],
    "circular": ["Plus Jakarta Sans", "DM Sans", "Outfit"],
    "gotham": ["Outfit", "DM Sans", "Manrope"],
    "avenir": ["Outfit", "Manrope", "DM Sans"],
    "futura": ["Outfit", "DM Sans", "Space Grotesk"],
    "gilroy": ["Plus Jakarta Sans", "Outfit", "Manrope"],
    "proxima nova": ["Plus Jakarta Sans", "Manrope", "DM Sans"],
    "aeonik": ["Instrument Sans", "Satoshi", "Space Grotesk"],
    "suisse intl": ["IBM Plex Sans", "Instrument Sans", "Archivo"],
    "pp neue montreal": ["Satoshi", "Instrument Sans", "Manrope"],
    "gt america": ["Archivo", "IBM Plex Sans", "Barlow"],
    "soehne": ["IBM Plex Sans", "Instrument Sans", "Archivo"],
    "sohne": ["IBM Plex Sans", "Instrument Sans", "Archivo"],
    "founders grotesk": ["Bricolage Grotesque", "Archivo", "Syne"],
    "apercu": ["DM Sans", "Space Grotesk", "Plus Jakarta Sans"],
    "graphik": ["IBM Plex Sans", "Instrument Sans", "Manrope"],
    "din": ["Barlow", "IBM Plex Sans", "Azeret Mono"],
    "ff din": ["Barlow", "IBM Plex Sans", "Azeret Mono"],
    "eurostile": ["Chakra Petch", "Barlow", "Share Tech Mono"],
    "microgramma": ["Chakra Petch", "Share Tech Mono", "Space Grotesk"],
    "impact": ["Archivo Black", "Syne", "Barlow"],
    "garamond": ["Cormorant Garamond", "Newsreader", "Fraunces"],
    "adobe garamond": ["Cormorant Garamond", "Newsreader"],
    "sabon": ["Newsreader", "Cormorant Garamond"],
    "times new roman": ["Newsreader", "Cormorant Garamond"],
    "didot": ["Playfair Display", "Cormorant Garamond"],
    "bodoni": ["Playfair Display", "Cormorant Garamond"],
    "cooper black": ["Fraunces", "Archivo Black"],
    "canela": ["Cormorant Garamond", "Newsreader"],
    "editorial new": ["Newsreader", "Cormorant Garamond"],
    "berkeley mono": ["Azeret Mono", "IBM Plex Mono", "JetBrains Mono"],
    "operator mono": ["Space Mono", "JetBrains Mono"],
    "fira code": ["JetBrains Mono", "IBM Plex Mono"],
    "consolas": ["IBM Plex Mono", "JetBrains Mono", "Azeret Mono"],
    "monaco": ["JetBrains Mono", "IBM Plex Mono"],
    "courier": ["Space Mono", "IBM Plex Mono"],
}

STYLE_PAIRINGS = {
    "swiss-editorial": {
        "display": "Syne",
        "body": "IBM Plex Sans",
        "mono": "IBM Plex Mono",
        "rationale": "Broadsheet authority with crisp exposed grid rules.",
    },
    "neo-brutalism": {
        "display": "Archivo Black",
        "body": "DM Sans",
        "mono": "Space Mono",
        "rationale": "Heavy ink-block headlines paired with tactile stamp monospace.",
    },
    "tactile-industrial": {
        "display": "Chakra Petch",
        "body": "Barlow",
        "mono": "Azeret Mono",
        "rationale": "Anodized hardware panel headers with precision lab instrument mono.",
    },
    "dark-luxury": {
        "display": "Cormorant Garamond",
        "body": "Manrope",
        "mono": "IBM Plex Mono",
        "rationale": "Sculpted high-contrast serif monograph over understated obsidian UI.",
    },
    "glassmorphism": {
        "display": "Outfit",
        "body": "Newsreader",
        "mono": "JetBrains Mono",
        "rationale": "Open geometric counters that stay legible above frosted backdrop blur.",
    },
    "minimal-bento": {
        "display": "Satoshi",
        "body": "Satoshi",
        "mono": "IBM Plex Mono",
        "rationale": "Warm precision industrial minimalism (keep CSS weights at 400/500/700).",
    },
    "minimal-organic": {
        "display": "Instrument Sans",
        "body": "Instrument Sans",
        "mono": "JetBrains Mono",
        "rationale": "Single-CDN precision geometric sans with complete 400–700 weight ramp.",
    },
    "hud-fui": {
        "display": "Chakra Petch",
        "body": "Barlow",
        "mono": "Share Tech Mono",
        "rationale": "Cockpit telemetry headers with readable 16px form controls.",
    },
    "pixel-art": {
        "display": "Silkscreen",
        "body": "IBM Plex Mono",
        "mono": "Silkscreen",
        "rationale": "Crisp bitmap display headings with accessible monospace body copy.",
    },
}

ROYALTY_FREE_ASSET_SOURCES = {
    "fonts": [
        {"name": "Google Fonts", "license": "SIL OFL 1.1 / Apache 2.0", "commercial_ok": True, "note": "Single CDN or download WOFF2/TTF for self-hosting."},
        {"name": "Fontshare", "license": "ITF Free Font License", "commercial_ok": True, "note": "Free commercial use (Satoshi, Cabinet Grotesk, General Sans)."},
        {"name": "Fontsource", "license": "SIL OFL / Apache / MIT", "commercial_ok": True, "note": "Self-hosted npm font packages for offline/strict-CSP apps."},
        {"name": "Bunny Fonts", "license": "SIL OFL / Apache 2.0", "commercial_ok": True, "note": "GDPR-compliant zero-tracking Google Fonts mirror."},
    ],
    "images_and_video": [
        {"name": "Unsplash", "license": "Unsplash License", "commercial_ok": True, "note": "Free commercial photos; do not resell raw photo packs."},
        {"name": "Pexels", "license": "Pexels License", "commercial_ok": True, "note": "Free commercial photos and B-roll videos; no attribution required."},
        {"name": "Wikimedia Commons (CC0 / Public Domain)", "license": "CC0 / PD only", "commercial_ok": True, "note": "Filter strictly for CC0/PD; avoid NC/ND/SA unless compliant."},
        {"name": "Pixabay", "license": "Pixabay Content License", "commercial_ok": True, "note": "Free commercial photos/vectors without attribution."},
    ],
    "icons": [
        {"name": "Lucide Icons", "license": "ISC License", "commercial_ok": True, "note": "Consistent 1.75px/2px stroke SVG icons."},
        {"name": "Tabler Icons", "license": "MIT License", "commercial_ok": True, "note": "5,000+ clean MIT SVG icons."},
        {"name": "Heroicons", "license": "MIT License", "commercial_ok": True, "note": "Outline & solid Tailwind UI SVG set."},
        {"name": "Phosphor Icons", "license": "MIT License", "commercial_ok": True, "note": "Thin/Regular/Bold/Duotone SVG weights."},
        {"name": "Remix Icon", "license": "Apache 2.0", "commercial_ok": True, "note": "Sharp neutral SVG icons."},
    ],
    "music_and_audio": [
        {"name": "Freesound (CC0 filter)", "license": "CC0 1.0 Universal", "commercial_ok": True, "note": "Filter search strictly by Creative Commons 0 (CC0)."},
        {"name": "Kenney Game Audio", "license": "CC0 1.0 Universal", "commercial_ok": True, "note": "Clean UI clicks, chimes, and feedback SFX packs."},
        {"name": "OpenGameArt (CC0 filter)", "license": "CC0 1.0 Universal", "commercial_ok": True, "note": "Filter strictly by CC0 for zero-attribution audio."},
        {"name": "Mixkit Free Audio", "license": "Mixkit Sound Effects / Music Free License", "commercial_ok": True, "note": "Royalty-free background tracks and UI SFX for web/apps."},
    ],
}


def build_cdn_links(font_names):
    gf_specs = []
    fs_specs = []
    for name in font_names:
        info = ROYALTY_FREE_FONTS.get(name)
        if not info:
            continue
        if info["source"] == "Google Fonts" and "gf_spec" in info:
            gf_specs.append(f"family={info['gf_spec']}")
        elif info["source"] == "Fontshare" and "fontshare_spec" in info:
            fs_specs.append(f"f[]={info['fontshare_spec']}")
    links = []
    if gf_specs:
        links.append(
            f'<link href="https://fonts.googleapis.com/css2?{"&".join(sorted(set(gf_specs)))}&display=swap" rel="stylesheet">'
        )
    if fs_specs:
        links.append(
            f'<link href="https://api.fontshare.com/v2/css?{"&".join(sorted(set(fs_specs)))}&display=swap" rel="stylesheet">'
        )
    return links


def inspect_image_mood(image_path):
    try:
        from PIL import Image, ImageFilter
    except ImportError:
        return {"error": "Pillow is not installed. Run 'pip install Pillow' to inspect screenshots."}

    p = Path(image_path)
    if not p.is_file():
        return {"error": f"Image not found: {p}"}

    img = Image.open(p).convert("RGB")
    w, h = img.size
    small = img.resize((160, max(1, int(160 * h / w))))
    read_flat = lambda im: list(im.get_flattened_data()) if hasattr(im, "get_flattened_data") else list(im.getdata())
    pixels = read_flat(small)
    avg_luma = sum((0.299 * r + 0.587 * g + 0.114 * b) / 255.0 for r, g, b in pixels) / len(pixels)
    sat_count = sum(1 for r, g, b in pixels if colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)[1] >= 0.35)
    sat_ratio = sat_count / len(pixels)

    edges = small.convert("L").filter(ImageFilter.FIND_EDGES)
    edge_vals = read_flat(edges)
    sharp_ratio = sum(1 for v in edge_vals if v > 60) / len(edge_vals)

    if avg_luma < 0.32:
        suggested_style = "dark-luxury" if sat_ratio < 0.18 else "glassmorphism"
        mood = "dark-atmospheric"
    elif sharp_ratio > 0.19 and sat_ratio > 0.12:
        suggested_style = "neo-brutalism"
        mood = "high-contrast-graphic"
    elif sharp_ratio > 0.16:
        suggested_style = "swiss-editorial"
        mood = "structured-grid"
    else:
        suggested_style = "minimal-organic"
        mood = "calm-minimal"

    return {
        "image": p.name,
        "dimensions": f"{w}x{h}",
        "avg_luminance": round(avg_luma, 3),
        "accent_saturation_ratio": round(sat_ratio, 3),
        "edge_density": round(sharp_ratio, 3),
        "heuristic_mood": mood,
        "suggested_style": suggested_style,
        "note": "Image analysis infers visual mood only; confirm exact glyph traits (serif/sans/mono) or pass --like '<font>' for 1-to-1 OFL matching.",
    }


def match_by_traits(traits_text):
    tokens = {t.strip().lower() for t in traits_text.replace(",", " ").split() if t.strip()}
    scored = []
    for name, info in ROYALTY_FREE_FONTS.items():
        hay = set(info["traits"]) | set(info["category"].split("-")) | {name.lower()}
        score = len(tokens & hay)
        if score > 0:
            scored.append((score, name, info))
    scored.sort(key=lambda x: (-x[0], x[1]))
    return [{"name": n, **i} for _, n, i in scored[:6]]


def main():
    parser = argparse.ArgumentParser(
        description="Match screenshot fonts or styles to 100% royalty-free Google Fonts / Fontshare alternatives."
    )
    parser.add_argument("--like", help="Commercial/reference font name to find royalty-free equivalents (e.g. 'Neue Haas Grotesk').")
    parser.add_argument("--style", help="Style movement profile (e.g. swiss-editorial, neo-brutalism, tactile-industrial, dark-luxury, glassmorphism, minimal-bento, minimal-organic).")
    parser.add_argument("--traits", help="Space/comma-separated visual traits from screenshot (e.g. 'serif luxury editorial', 'geometric minimal', 'mono hardware').")
    parser.add_argument("--image", help="Screenshot path to analyze visual mood + suggest style pairing.")
    parser.add_argument("--list-sources", action="store_true", help="List vetted 100% royalty-free sources for Fonts, Images, Icons, and Music/Audio.")
    parser.add_argument("--json", action="store_true", help="Output structured JSON.")
    args = parser.parse_args()

    result = {}

    if args.list_sources:
        result["royalty_free_sources"] = ROYALTY_FREE_ASSET_SOURCES

    if args.like:
        key = args.like.strip().lower()
        matches = COMMERCIAL_TO_FREE.get(key)
        if not matches:
            # Partial substring match
            for k, v in COMMERCIAL_TO_FREE.items():
                if key in k or k in key:
                    matches = v
                    break
        if matches:
            result["like"] = {
                "query": args.like,
                "alternatives": [{"name": m, **ROYALTY_FREE_FONTS[m]} for m in matches if m in ROYALTY_FREE_FONTS],
                "cdn_links": build_cdn_links(matches),
            }
        else:
            result["like"] = {
                "query": args.like,
                "alternatives": match_by_traits(args.like),
                "note": "Exact proprietary font not in direct lookup table; try --traits or --style.",
            }

    if args.image:
        img_info = inspect_image_mood(args.image)
        result["image_analysis"] = img_info
        if "suggested_style" in img_info and not args.style:
            args.style = img_info["suggested_style"]

    if args.style:
        s_key = args.style.strip().lower()
        pairing = STYLE_PAIRINGS.get(s_key)
        if pairing:
            names = [pairing["display"], pairing["body"], pairing["mono"]]
            result["style_pairing"] = {
                "style": s_key,
                "rationale": pairing["rationale"],
                "display": {"name": pairing["display"], **ROYALTY_FREE_FONTS[pairing["display"]]},
                "body": {"name": pairing["body"], **ROYALTY_FREE_FONTS[pairing["body"]]},
                "mono": {"name": pairing["mono"], **ROYALTY_FREE_FONTS[pairing["mono"]]},
                "cdn_links": build_cdn_links(names),
            }
        else:
            result["style_error"] = f"Unknown style '{args.style}'. Available: {', '.join(sorted(STYLE_PAIRINGS))}"

    if args.traits:
        trait_matches = match_by_traits(args.traits)
        result["trait_matches"] = trait_matches
        result["trait_cdn_links"] = build_cdn_links([m["name"] for m in trait_matches[:3]])

    if not result:
        parser.print_help()
        sys.exit(0)

    if args.json:
        print(json.dumps(result, indent=2))
        return

    if "royalty_free_sources" in result:
        print("\n=== 100% Royalty-Free Asset Sources (Commercial Safe) ===")
        for cat, items in result["royalty_free_sources"].items():
            print(f"\n[{cat.upper()}]")
            for item in items:
                print(f"  - {item['name']} ({item['license']}): {item['note']}")

    if "image_analysis" in result:
        ia = result["image_analysis"]
        print("\n=== Screenshot Visual Mood Analysis (Heuristic) ===")
        if "error" in ia:
            print(f"  Warning: {ia['error']}")
        else:
            print(f"  File       : {ia['image']} ({ia['dimensions']})")
            print(f"  Mood       : {ia['heuristic_mood']} (luma={ia['avg_luminance']}, edge={ia['edge_density']})")
            print(f"  Style fit  : {ia['suggested_style']}")
            print(f"  Note       : {ia['note']}")

    if "like" in result:
        lk = result["like"]
        print(f"\n=== Royalty-Free Alternatives for '{lk['query']}' ===")
        for alt in lk["alternatives"]:
            w_str = ", ".join(str(w) for w in alt["weights"])
            print(f"  - {alt['name']} [{alt['source']} · {alt['license']}] (weights: {w_str})")
        if lk.get("cdn_links"):
            print("\nReady-to-paste HTML <link>:")
            for link in lk["cdn_links"]:
                print(f"  {link}")

    if "style_pairing" in result:
        sp = result["style_pairing"]
        print(f"\n=== Style Pairing: {sp['style']} ===")
        print(f"  Rationale : {sp['rationale']}")
        for role in ("display", "body", "mono"):
            f = sp[role]
            w_str = ", ".join(str(w) for w in f["weights"])
            print(f"  {role.upper():<7}  : {f['name']} [{f['source']} · {f['license']}] (weights: {w_str})")
        print("\nReady-to-paste HTML <link>:")
        for link in sp["cdn_links"]:
            print(f"  {link}")

    if "trait_matches" in result:
        print(f"\n=== Matches for traits: '{args.traits}' ===")
        for m in result["trait_matches"]:
            w_str = ", ".join(str(w) for w in m["weights"])
            print(f"  - {m['name']} ({m['category']}) [{m['source']} · {m['license']}] (weights: {w_str})")
        if result.get("trait_cdn_links"):
            print("\nReady-to-paste HTML <link>:")
            for link in result["trait_cdn_links"]:
                print(f"  {link}")


if __name__ == "__main__":
    main()
