# Interactive Prototype Output & Golden Examples

> **Purpose**: Standard M04 output structure, starter shared CSS/JS, and **Golden Reference Examples** so prototypes look like intentional, bespoke products rather than generic admin wireframes.

## 1. Golden Examples (Open & Inspect Before Generating M04)

Open [`examples/`](./examples/) directly in a browser or preview panel to calibrate visual craft, spacing, typography, states, and component composition:

| Artifact | Path | What it proves |
| :--- | :--- | :--- |
| **Style Atlas Gallery** | [`examples/styles/index.html`](./examples/styles/index.html) | **6 distinct visual languages + 1 operational SaaS exemplar** side by side: Pure Swiss Grid, Neo-Brutalism Poster, Tactile Industrial CAD, Dark Luxury Chiaroscuro, Glassmorphism Aurora, Minimal Bento, and Operational SaaS |
| **Shared Stylesheet** | [`examples/shared/css/styles.css`](./examples/shared/css/styles.css) | Warm editorial/operational tokens, 4px spacing scale, custom select popover, `<640px` mobile table card reflow, `prefers-reduced-motion`, zero `transition-all` |
| **Shared Script** | [`examples/shared/js/app.js`](./examples/shared/js/app.js) | Custom `CMP-04` popover keyboard/click control, 5-state pill switcher (zero raw `<select>`), accessible modals, **Undo** toasts, and inline form validation |
| **Component Showcase** | [`examples/components/index.html`](./examples/components/index.html) | Complete interactive `CMP-01..16` + signature organism showcase (`components/index.html`) |
| **Public Website** | [`examples/screens/public/index.html`](./examples/screens/public/index.html) | Non-slop editorial SaaS landing page (specific offer, real typography contrast, above-fold clarity, inline media framing, zero AI eyebrow pills/bento slop) |
| **App Workspace** | [`examples/screens/user/workspace.html`](./examples/screens/user/workspace.html) | Role-dedicated operational workspace (`screens/user/`) with mobile card reflow, 5-state tabs, destructive undo toast, custom filter popover, zero `#role-switcher` |

---

## 2. Target Project Folder Structure

```text
docs/design/
├── brand/
│   ├── logo.svg
│   ├── favicon.svg
│   └── logo-horizontal.svg
├── shared/
│   ├── css/styles.css          # Tokens from DESIGN.md + CMP-01..NN styles
│   └── js/app.js               # Navigation highlight, custom popovers, modals, Undo toasts, 5-state switcher
├── components/
│   └── index.html              # Master interactive Component Showcase (Human ACC BEFORE screens)
└── screens/
    ├── public/                 # Unauthenticated marketing / login / register
    ├── user/                   # Customer / tenant / end-user workspace
    ├── staff/                  # Operator / staff views
    └── admin/                  # Manager / owner views
```

---

## 3. Non-Negotiable Architecture Rules

1. **Zero `#role-switcher` & Zero Raw Native `<select>`**: Separate roles cleanly into `docs/design/screens/<role>/` folders. Never put a `#role-switcher` or raw `<select>` control in a screen header (`CMP-04` `.select-popover` replaces custom selects; state preview uses pill buttons `[data-state-trigger]`).
2. **Zero Inline Styles & Zero `transition-all`**: Link `../../shared/css/styles.css` and `../../shared/js/app.js`. No `<style>` blocks or `style="..."` overrides in screens or components.
3. **Pass the Cover-the-Logo & Container Tests**: Derive canvas surface, palette accent, typography pairing, and 4–6 signature organisms from `docs/design/inspiration/notes.md`. Never nest cards inside cards.
4. **100% SITEMAP Coverage & Domain Copy**: Every route in `docs/specs/SITEMAP.md` has its HTML file with realistic localized copy — zero `"Overview Data"`, `"Add New Item"`, `"Lorem ipsum"`, or `href="#"`.

---

## 4. Automated Audit Commands

```bash
# 1. Component Showcase (CMP-01..NN primitive lock)
python3 scripts/design/uiux_audit.py docs/design/components/ --mode components --controls-only

# 2. Full Role Screens Audit
python3 scripts/design/uiux_audit.py docs/design/screens/ --fix --report docs/specs/DESIGN_SYSTEM_AUDIT.md
```

Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/design/uiux-audit.ps1 -TargetDir docs/design/screens -Fix -Report docs/specs/DESIGN_SYSTEM_AUDIT.md
```
