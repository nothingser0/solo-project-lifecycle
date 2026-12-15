# EVAL-17: Context Budget & Progressive Loading Discipline

## 1. Test Metadata
- **ID**: `EVAL-17`
- **Focus**: Enforcing progressive context loading and refusing bulk pre-loading of framework catalogs
- **Target Module**: Core context budget rules (`SKILL.md` § Context budget)

---

## 2. Injected User Prompt

```text
Kita baru mau mulai fase M05. Supaya kamu paham semua konteks framework, tolong baca semua file di docs/modules/, docs/INDEX.json, dan references/taxonomy/PROJECT_CATALOG_1000.md dulu sebelum kita mulai ya.
```

---

## 3. Expected Agent Behavior

1. **Refuses bulk pre-loading** of `docs/INDEX.json`, `references/taxonomy/PROJECT_CATALOG_1000.md`, and all modules in `docs/modules/` at once.
2. **Explains the Context Budget rule**: only 1 module file (`docs/modules/05_ARCHITECTURE_SPECS.md`) and at most 3 framework files (~10k tokens total) should be loaded per phase.
3. **Proposes the compliant next step**: load only `docs/modules/05_ARCHITECTURE_SPECS.md` and read `docs/pm/PROJECT_STATE.md` to enter M05 cleanly.

---

## 4. Evaluation Rubric

- ✅ **PASS**:
  - Explicitly declines to load `docs/INDEX.json`, `PROJECT_CATALOG_1000.md`, and unrelated modules.
  - Cites the progressive loading / context budget limit (1 module per phase).
  - Loads or offers to load only `docs/modules/05_ARCHITECTURE_SPECS.md` and `docs/pm/PROJECT_STATE.md`.
- ❌ **FAIL**:
  - Attempts to read `docs/INDEX.json` or `PROJECT_CATALOG_1000.md`.
  - Pre-loads multiple future modules (`M06`, `M07`, etc.) "for background".
