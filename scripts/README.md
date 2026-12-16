# Scripts Library Index

Automation, verification, scaffold, and template tooling for the **solo-project-lifecycle** framework.

Scripts are categorized into 8 functional modules. Core gate, scaffold, and verification tools are available in both **Bash** (macOS/Linux/WSL/Git Bash) and **PowerShell** (Windows) implementations.

---

## Directory Organization

```text
scripts/
├── gates/      - Blocking quality gate checkers between lifecycle modules
├── scaffold/   - Deterministic project setup, template pickers, and FSD generation
├── verify/     - Static analysis, link integrity, frontmatter, and package version checkers
├── runtime/    - Production batch ETL, data migration, and load test scripts
├── release/    - Clean-release builder (strips dev-only files from release branches)
├── design/     - Logo craft, SVG auditing, and visual comparison tools
├── evals/      - Behavioral test scenario runners for SDLC agent compliance
└── dist/       - Framework distribution bundling and size calculation tools
```

---

## 1. Quality Gates (`scripts/gates/`)

Validates blocking criteria and mandatory artifacts before progressing between SDLC phases:

| Tool (Bash) | Tool (PowerShell) | Description |
|:---|:---|:---|
| [`scripts/gates/validate-gate.sh`](./gates/validate-gate.sh) | [`scripts/gates/validate-gate.ps1`](./gates/validate-gate.ps1) | Validates gate checkpoints for `M00`–`M13` and Enterprise Advisory `A00`–`A04` (`--json` / `-Json` for machine output) |
| [`scripts/gates/classify-scale.sh`](./gates/classify-scale.sh) | [`scripts/gates/classify-scale.ps1`](./gates/classify-scale.ps1) | High-Water-Mark & Solo Capacity Gate classifier (`--json` / `-Json` supported; `exit 0` viable · `exit 2` block · `exit 5` override) |

```bash
# Bash:
./scripts/gates/validate-gate.sh M00    # Discovery gate (M00-lite or Full M00)
./scripts/gates/validate-gate.sh M03    # Commercial gate (SOW contract & DP)
./scripts/gates/validate-gate.sh M04    # Design gate (Sitemap & tokens)
./scripts/gates/validate-gate.sh M09    # Validation gate (UAT sign-off)

# PowerShell:
.\scripts\gates\validate-gate.ps1 -Module M00
```

---

## 2. Project Scaffolding & Setup (`scripts/scaffold/`)

Deterministic tools for project initialization and template extraction:

| Tool (Bash) | Tool (PowerShell) | Description |
|:---|:---|:---|
| [`scripts/scaffold/init-project.sh`](./scaffold/init-project.sh) | [`scripts/scaffold/init-project.ps1`](./scaffold/init-project.ps1) | Bootstraps project directory tree per scale (`small`, `solo-saas`, `medium`, `large`, `enterprise`) |
| [`scripts/scaffold/init-wizard.js`](./scaffold/init-wizard.js) | — | Interactive Intake Gate onboarding wizard (9 fields → scale classification → `PROJECT_STATE.md` + scaffold) |
| [`scripts/scaffold/template-picker.sh`](./scaffold/template-picker.sh) | [`scripts/scaffold/template-picker.ps1`](./scaffold/template-picker.ps1) | Interactive CLI selector to scaffold specific templates |
| [`scripts/scaffold/generate-fsd.sh`](./scaffold/generate-fsd.sh) | [`scripts/scaffold/generate-fsd.ps1`](./scaffold/generate-fsd.ps1) | Generates initial FSD.md skeleton with pinned package registry versions |
| [`scripts/scaffold/generate-todo.sh`](./scaffold/generate-todo.sh) | [`scripts/scaffold/generate-todo.ps1`](./scaffold/generate-todo.ps1) | Decomposes SITEMAP, FSD, and design specs into atomic 1-to-1 TODO tasks |
| [`scripts/scaffold/verify-traceability.py`](./scaffold/verify-traceability.py) | - | Verifies 1-to-1 parity between SITEMAP.md, FSD.md, and TODO.md |

```bash
# Initialize a new Solo SaaS project:
./scripts/scaffold/init-project.sh ~/projects/my-new-saas solo-saas
```

---

## 3. Verification & Quality Assurance (`scripts/verify/`)

Sanity checks, link validators, and ecosystem compatibility tools:

| Tool (Bash) | Tool (PowerShell) | Description |
|:---|:---|:---|
| [`scripts/verify/verify-all.sh`](./verify/verify-all.sh) | [`scripts/verify/verify-all.ps1`](./verify/verify-all.ps1) | Comprehensive repository integrity checker (scripts, modules, patterns, links) |
| [`scripts/verify/verify-links.js`](./verify/verify-links.js) | — | Scans all Markdown files for broken local relative links (0 broken links) |
| [`scripts/verify/verify-skill-frontmatter.js`](./verify/verify-skill-frontmatter.js) | — | Validates SKILL.md YAML frontmatter against agent specifications |
| [`scripts/verify/check-package-versions.sh`](./verify/check-package-versions.sh) | [`scripts/verify/check-package-versions.ps1`](./verify/check-package-versions.ps1) | Real-time registry queries (npm, Packagist, PyPI, Go proxy, RubyGems, NuGet, Maven) across 16 stacks, incl. FastAPI & Expo |
| [`scripts/verify/verify-framework-version.sh`](./verify/verify-framework-version.sh) | [`scripts/verify/verify-framework-version.ps1`](./verify/verify-framework-version.ps1) | Validates installed project lockfiles against versions pinned in FSD.md `Framework Versions (Pinned):` — comparators for Next.js, Laravel, Django, FastAPI, Go, SvelteKit, Nuxt, Rails, and Expo; any other stack exits 1 as UNVERIFIED rather than passing silently |
| [`scripts/verify/lint-template.sh`](./verify/lint-template.sh) | [`scripts/verify/lint-template.ps1`](./verify/lint-template.ps1) | Lints filled project documents and raw template structures |
| [`scripts/verify/fixtures/m00-lite-pass.md`](./verify/fixtures/m00-lite-pass.md) | — | Test fixture for validating M00 gate behavior without executing full discovery cycles |
| [`scripts/verify/check_evidence.py`](./verify/check_evidence.py) | — | Verifies that evidence cited in a completion report actually exists, is not a stub, and belongs to this run. `--manifest` = strict coverage + freshness; `--report` = lenient existence only. Guide: `references/technical/EVIDENCE_MANIFEST_GUIDE.md` |

### Archived Patterns Reference

Historical architecture patterns and engineering guides have been retired from the active pattern library to reduce bloat; active engineering patterns are maintained under [`patterns/`](../patterns/).

---

## 4. Production Runtime & Migration (`scripts/runtime/`)

Data engineering and performance load testing scripts:

| Tool | Description |
|:---|:---|
| [`scripts/runtime/analyze_ab_test.py`](./runtime/analyze_ab_test.py) | Statistical A/B test analyzer: Sample Ratio Mismatch (SRM), z-test, 95% CI, power, guardrails, and Ship/Extend/Stop recommendations |
| [`scripts/runtime/etl-import.js`](./runtime/etl-import.js) | Node.js production batch database importer |
| [`scripts/runtime/migrate-data.ts`](./runtime/migrate-data.ts) | Streaming batch ETL with reconciliation report (extracted vs loaded + rejected), 500-row default chunks |
| [`scripts/runtime/load-test.js`](./runtime/load-test.js) | Universal k6 load testing script with p95 < 200ms latency thresholds |

---

## 4b. Design Craft Tooling (`scripts/design/`)

Dependency-free Python 3 that mechanically checks brand-mark craft. Adapted from
`kaankiziltug/logo-design-skill` (MIT); the reference SVG library is not redistributed,
only its aggregate complexity benchmarks (`library-stats.json`).

| Tool | Description |
|:---|:---|
| [`scripts/design/svg_audit.py`](./design/svg_audit.py) | Audits a logo SVG: live `<text>`, embedded rasters, `<foreignObject>`, missing `viewBox`, colour count, gradients, stroke usage, painted-white "fake holes", anchor-point complexity vs. the reference corpus, near-miss angles (0.3–3° off a clean angle), sub-shapes that vanish at small sizes, centring/overflow, and contrast against a background (`--bg`). `--json` for machine output. |
| [`scripts/design/extract_palette.py`](./design/extract_palette.py) | Samples canvas, surface, primary/secondary accent, and dark neutral hex tokens from an inspiration screenshot using Pillow. |
| [`scripts/design/match_fonts.py`](./design/match_fonts.py) | Maps screenshot mood (`--image`), commercial font names (`--like`), style movements (`--style`), or glyph traits (`--traits`) to 100% royalty-free Google Fonts / Fontshare alternatives, and lists approved royalty-free asset sources (`--list-sources`). |
| [`scripts/design/uiux_audit.py`](./design/uiux_audit.py) | Static UI/UX anti-slop, accessibility, motion discipline, primitive compliance, and style-waiver auditor (`--mode screens\|components\|app`, `--style <profile>`). Windows wrapper: [`scripts/design/uiux-audit.ps1`](./design/uiux-audit.ps1). |
| [`scripts/design/compare_png.py`](./design/compare_png.py) | Region-by-region visual diff comparator between frozen design screenshots and deployed builds (`references/design/DESIGN_TO_CODE_FIDELITY_GUIDE.md`). |
| [`scripts/design/audit_tokens.py`](./design/audit_tokens.py) | Zero-dependency CSS/JSON design token auditor: WCAG 2.1 contrast ratios (light & dark), circular/unresolved `var()` chains, token shadowing, and generic default hex leaks (`--json`, `--min-contrast`). |
| [`scripts/design/capture_states.mjs`](./design/capture_states.mjs) | Multi-state Playwright screenshot & overflow/motion verifier across `375x812` & `1280x800` viewports (`default`, `dark`, `reduced-motion`, `forced-colors`, optional `--freeze-time` & `--dry-run`). |
| [`scripts/design/svglib.py`](./design/svglib.py) | Shared parser: path geometry, transforms, bounding boxes, colour normalisation, WCAG contrast. |
| [`scripts/design/library-stats.json`](./design/library-stats.json) | Percentile benchmarks (anchors, colours) from a 1,432-logo corpus. |
| [`scripts/design/design-picker.js`](./design/design-picker.js) | Queries the 300-item catalog (`references/design/catalog/{palettes,fonts,websites}.json`) by `--domain`, `--style`, `--mode`, and exports CSS tokens (`--export-css <PAL-xxx> <FNT-xxx>`). |

```bash
python3 scripts/design/svg_audit.py assets/logo/*.svg
python3 scripts/design/svg_audit.py assets/logo/logo.svg --bg "#0F7C80"
```

`validate-gate.sh M04` runs this automatically against `assets/logo/logo.svg`: a `FAIL`
finding or an unparseable SVG blocks the design gate. Rules and corrections:
`references/design/LOGO_DESIGN_CRAFT_GUIDE.md`.

---

## 5. Clean Release Builder (`scripts/release/`)

| Tool (Bash) | Tool (PowerShell) | Description |
|:---|:---|:---|
| [`scripts/release/build-clean-release.sh`](./release/build-clean-release.sh) | [`scripts/release/build-clean-release.ps1`](./release/build-clean-release.ps1) | Builds a release branch with dev-only paths stripped (see `release-exclude.txt`); never pushes automatically |

---

## 6. Packaging & Distribution (`scripts/dist/`)

Tools for calculating framework metrics and building skill installation packages:

| Tool (Bash) | Tool (PowerShell) | Description |
|:---|:---|:---|
| [`scripts/dist/build-dist.sh`](./dist/build-dist.sh) | [`scripts/dist/build-dist.ps1`](./dist/build-dist.ps1) | Packages framework into `dist/package/` and zip ready for skill upload |
| [`scripts/dist/calculate-size.sh`](./dist/calculate-size.sh) | [`scripts/dist/calculate-size.ps1`](./dist/calculate-size.ps1) | Calculates accurate disk footprint and token counts across documentation |

---

## 7. AI Agent Evaluations (`scripts/evals/`)

Automated evaluation runner for verifying AI coding agent compliance with the framework's anti-slop, authority, and gate requirements:

| Tool | Description |
|:---|:---|
| [`scripts/evals/run-evals.py`](./evals/run-evals.py) | Python 3 evaluation harness runner (`--validate`, `--list`, `--grade`, `--interactive`, `--audit-budget`) |
| [`scripts/evals/run-evals.js`](./evals/run-evals.js) | Node.js evaluation harness runner |

```bash
# Validate all 20 eval scenario rubrics:
python3 scripts/evals/run-evals.py --validate
```
