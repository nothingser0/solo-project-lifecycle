# CI/CD Pipeline Starter Template

> **Purpose**: Standard GitHub Actions pipeline for **M06 / M10** (lint, typecheck, unit tests, production build, and optional gate check) so solo projects ship with automated quality guards from day one.

---

## Usage

Copy the workflow below to `.github/workflows/ci.yml` inside your target project repository and adjust the runtime/commands to match your locked stack in `FSD.md`.

## Workflow (`ci.yml`)

```yaml
name: Project CI

on:
  push:
    branches: [main, staging, dev]
  pull_request:
    branches: [main, staging, dev]

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm

      - name: Install dependencies
        run: npm ci

      - name: Lint and Typecheck
        run: npm run lint && npm run typecheck

      - name: Unit & Integration Tests
        run: npm test

      - name: Production Build
        run: npm run build
```

## Release & Migration Guardrails

- Run database migrations as a dedicated pre-deploy step (`--dry-run` / staging check first) rather than inside web request startup.
- Protect `main` so merges require passing `verify` checks and human approval at M09/M10.
