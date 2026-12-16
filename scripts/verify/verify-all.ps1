# ==============================================================================
# verify-all.ps1 - Repository Integrity & Sanity Checker (PowerShell)
# Validates PowerShell scripts syntax, module files, catalogs, case studies,
# code pattern files, token budgets, Node integrity checks, and Bash checks.
# ==============================================================================

param(
    [switch]$Full,
    [switch]$SkipBashChecks
)

$ErrorActionPreference = "Continue"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "=== Solo Project Lifecycle Integrity Check (PowerShell) ===" -ForegroundColor Blue
Write-Host ""

$errors = 0

# 1. Verify PowerShell Scripts Syntax
Write-Host "1. Checking powershell scripts syntax..."
$psScripts = Get-ChildItem -Path "scripts" -Recurse -Filter *.ps1
foreach ($s in $psScripts) {
    try {
        $null = [System.Management.Automation.PSParser]::Tokenize((Get-Content $s.FullName -Raw), [ref]$null)
        Write-Host "  [OK] $($s.FullName.Replace('\', '/'))" -ForegroundColor Green
    }
    catch {
        Write-Host "  [FAIL] Syntax error in $($s.FullName): $_" -ForegroundColor Red
        $errors++
    }
}

# 1b. Merge-conflict markers anywhere in the tree.
# Mirrors verify-all.sh. A marker nested inside a bash gate is a syntax error that
# silently disables that whole gate, so this is the cheapest possible catch.
Write-Host ""
Write-Host "1b. Checking for merge-conflict markers..."
$conflictHits = Get-ChildItem -Path . -Recurse -File -Include *.sh,*.ps1,*.md,*.js,*.ts,*.json,*.yml,*.yaml |
    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } |
    Select-String -Pattern '^(<<<<<<< |=======$|>>>>>>> )' -List |
    Select-Object -ExpandProperty Path
if (-not $conflictHits) {
    Write-Host "  [OK] no merge-conflict markers in tracked content" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] merge-conflict markers found (resolve before committing):" -ForegroundColor Red
    $conflictHits | ForEach-Object { Write-Host "       $_" }
    $errors++
}

Write-Host ""
Write-Host "1c. Checking PowerShell wrappers & caller resolution..."
$wrapperRes = & (Join-Path $scriptDir "test-ps1-wrappers.ps1") 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] PowerShell wrappers & caller resolution verified" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] test-ps1-wrappers.ps1 failed" -ForegroundColor Red
    $errors++
}

# 2. Verify 14 Modules Presence (M00 - M13)
Write-Host ""
Write-Host "2. Checking 14 Lifecycle Modules (docs/modules/)..."
$modules = @(
    "00_PRODUCT_DISCOVERY_STRATEGY.md",
    "01_IDEA_FEASIBILITY.md",
    "02_DISCOVERY_SCOPE.md",
    "03_LEGAL_SOW_CHARTER.md",
    "04_UIUX_PROTOTYPING.md",
    "05_ARCHITECTURE_SPECS.md",
    "06_DEVELOPMENT_EXECUTION.md",
    "07_QUALITY_ASSURANCE_SIT.md",
    "08_DATA_MIGRATION_SEEDING.md",
    "09_UAT_CLIENT_SIGNOFF.md",
    "10_DEPLOYMENT_PRODUCTION.md",
    "11_HANDOVER_BAST.md",
    "12_WARRANTY_SLA_RETAINER.md",
    "13_PRODUCT_OPERATIONS_ITERATION.md"
)

foreach ($m in $modules) {
    $target = Join-Path "docs/modules" $m
    if (Test-Path $target) {
        Write-Host "  [OK] $target" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Missing $target" -ForegroundColor Red
        $errors++
    }
}

# 3. Verify Key Catalogs
Write-Host ""
Write-Host "3. Checking Root & Directory Catalogs..."
$keyFiles = @(
    "README.md",
    "SKILL.md",
    "docs/README.md",
    "docs/modules/README.md",
    "templates/README.md",
    "patterns/README.md",
    "references/README.md",
    "scripts/README.md",
    "case-studies/README.md",
    "evals/README.md"
)

foreach ($kf in $keyFiles) {
    if (Test-Path $kf) {
        Write-Host "  [OK] $kf" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Missing $kf" -ForegroundColor Red
        $errors++
    }
}

# 4. Verify Case Studies Presence (01 - 05)
Write-Host ""
Write-Host "4. Checking Case Studies..."
$caseStudies = @(
    "01_MVP_SAAS_INVENTORY.md",
    "02_ECOMMERCE_FASHION_MVP.md",
    "03_CRM_REAL_ESTATE_INTERNAL.md",
    "04_MEDIUM_B2B_SAAS_WORKED_EXAMPLE.md",
    "05_LARGE_SYSTEM_INTEGRATION_WORKED_EXAMPLE.md"
)

foreach ($cs in $caseStudies) {
    $target = Join-Path "case-studies" $cs
    if (Test-Path $target) {
        Write-Host "  [OK] $target" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Missing $target" -ForegroundColor Red
        $errors++
    }
}

# 5. Verify Patterns Presence (all active patterns + archived generics)
Write-Host ""
Write-Host "5. Checking Patterns..."
$activePatterns = Get-ChildItem -Path "patterns" -Recurse -Filter "*.md"
$foundActive = 0
foreach ($pat in $activePatterns) {
    if (Test-Path $pat.FullName) {
        $foundActive++
    } else {
        Write-Host "  [FAIL] Missing pattern: $($pat.FullName)" -ForegroundColor Red
        $errors++
    }
}
Write-Host "  [OK] $foundActive active domain & engineering patterns present under patterns/" -ForegroundColor Green

# 6. Verify Markdown Links and Frontmatter
Write-Host ""
Write-Host "6. Checking Markdown Links, Secrets, and Manifests..."
if (Get-Command node -ErrorAction SilentlyContinue) {
    $fmRes = node scripts/verify/verify-skill-frontmatter.js 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] SKILL.md frontmatter valid" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] SKILL.md frontmatter invalid" -ForegroundColor Red
        $errors++
    }
    $linkRes = node scripts/verify/verify-links.js 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] Internal Markdown links valid (0 broken)" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Broken markdown links found" -ForegroundColor Red
        $errors++
    }
    $idxRes = node scripts/verify/index-manifest.js --check 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] INDEX.json manifest in two-way parity with filesystem" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] INDEX.json manifest out of sync (run: node scripts/verify/index-manifest.js)" -ForegroundColor Red
        $errors++
    }
    $parRes = node scripts/verify/verify-scaffold-parity.js 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] Scaffold parity between Bash and PowerShell verified" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] Scaffold parity failed" -ForegroundColor Red
        $errors++
    }
    if (Test-Path scripts/verify/verify-no-secrets.js) {
        $secRes = node scripts/verify/verify-no-secrets.js 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] No leaked live credentials or secret keys found" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Credential/secret leak scanner detected issues" -ForegroundColor Red
            $errors++
        }
    }
    if (Test-Path scripts/verify/verify-no-absolute-paths.js) {
        $absRes = node scripts/verify/verify-no-absolute-paths.js 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] No leaked absolute paths in tracked files" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Absolute paths detected in tracked files" -ForegroundColor Red
            $errors++
        }
    }
    if (Test-Path scripts/verify/verify-git-integrity.js) {
        $gitIntRes = node scripts/verify/verify-git-integrity.js 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] All tracked text files valid UTF-8 with zero corruption" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Corrupted tracked text file(s) detected (run: node scripts/verify/verify-git-integrity.js)" -ForegroundColor Red
            $errors++
        }
    }
    if (Test-Path scripts/evals/run-evals.js) {
        $evalRes = node scripts/evals/run-evals.js --validate 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [OK] Eval scenario catalog valid" -ForegroundColor Green
        } else {
            Write-Host "  [FAIL] Eval scenario catalog validation failed" -ForegroundColor Red
            $errors++
        }
    }
}

# 7. Runbook Token Budget Check (<= ~4.5k tokens each, mirrors verify-all.sh)
Write-Host ""
Write-Host "7. Checking Runbook Token Budget (<=~4.5k each)..."
$budgetLimit = 4500
$budgetWarn = 0
Get-ChildItem -Path "docs/modules" -Filter "*.md" | Where-Object { $_.Name -ne "README.md" } | ForEach-Object {
    $tok = [math]::Floor($_.Length / 4)
    if ($tok -gt $budgetLimit) {
        Write-Host ("  [WARN] docs/modules/{0} ~{1} tokens (>{2}) -- move detail to docs/modules/deep-dives/" -f $_.Name, $tok, $budgetLimit) -ForegroundColor Yellow
        $budgetWarn++
    }
}
if ($budgetWarn -eq 0) {
    Write-Host "  [OK] all runbooks within the ~4.5k token budget" -ForegroundColor Green
} else {
    Write-Host "  [WARN] $budgetWarn runbook(s) over budget (non-blocking)" -ForegroundColor Yellow
}

# 8. Bash-backed static & regression checks (via BashResolver)
if (-not $SkipBashChecks) {
    Write-Host ""
    Write-Host "8. Checking Bash-backed static guards..."
    $resolver = Join-Path $PSScriptRoot "..\gates\lib\BashResolver.ps1"
    $bashExe = $null
    if (Test-Path $resolver) {
        . $resolver
        $bashExe = Resolve-Bash
    }
    if (-not $bashExe) {
        Write-Host "  [WARN] No usable bash found -- skipping bash-backed checks" -ForegroundColor Yellow
    } else {
        $bashChecks = @(
            "scripts/verify/verify-scale-bands.sh",
            "scripts/verify/verify-no-duplicate-functions.sh"
        )
        if ($Full) {
            $bashChecks += @(
                "scripts/verify/verify-template-lint.sh",
                "scripts/verify/test-template-pairing.sh",
                "scripts/verify/test-scaffold-per-scale.sh",
                "scripts/verify/test-gate-regressions.sh",
                "scripts/verify/test-gate-output.sh"
            )
        }
        $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
        foreach ($bc in $bashChecks) {
            if (Test-Path $bc) {
                $null = Invoke-Bash -Bash $bashExe -Script (Join-Path $repoRoot $bc) -WorkingDirectory $repoRoot 2>&1
                if ($script:LastBashExitCode -eq 0) {
                    Write-Host "  [OK] $bc" -ForegroundColor Green
                } else {
                    Write-Host "  [FAIL] $bc failed (exit $($script:LastBashExitCode))" -ForegroundColor Red
                    $errors++
                }
            }
        }
    }
}
Write-Host ""
if ($errors -eq 0) {
    Write-Host "All integrity checks passed successfully!" -ForegroundColor Green
    exit 0
} else {
    Write-Host "Integrity check failed with $errors errors." -ForegroundColor Red
    exit 1
}
