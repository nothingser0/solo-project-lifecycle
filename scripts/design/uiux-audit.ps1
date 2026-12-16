<#
.SYNOPSIS
  PowerShell wrapper for uiux_audit.py (Professional UI/UX Consistency Auditor & Auto-Fixer).
  Delegates all audit logic to scripts/design/uiux_audit.py so Windows and POSIX share one
  canonical rule engine (--mode screens|components|app, --style, --fail-on, --fix, --json).

.EXAMPLE
  .\scripts\design\uiux-audit.ps1
  .\scripts\design\uiux-audit.ps1 -Fix
  .\scripts\design\uiux-audit.ps1 -TargetDir src -Mode app -Style swiss-grid -FailOn noticeable
  .\scripts\design\uiux-audit.ps1 -Report "docs\specs\DESIGN_SYSTEM_AUDIT.md"
#>

[CmdletBinding()]
param(
    [string]$TargetDir = "docs/design/screens",
    [ValidateSet("auto", "screens", "components", "app")]
    [string]$Mode = "auto",
    [switch]$ControlsOnly,
    [switch]$Fix,
    [string]$Report,
    [ValidateSet("auto", "web", "mobile", "universal")]
    [string]$Platform = "auto",
    [string]$Style = "auto",
    [ValidateSet("critical", "noticeable", "minor")]
    [string]$FailOn = "noticeable",
    [switch]$IncludeTests,
    [switch]$Json,
    [switch]$ListRules
)

$ErrorActionPreference = "Stop"

$pyScript = Join-Path $PSScriptRoot "uiux_audit.py"
if (-not (Test-Path $pyScript)) {
    Write-Host "[ERROR] Canonical auditor not found: $pyScript" -ForegroundColor Red
    exit 1
}

$pyCmd = $null
$pyPrefix = @()
foreach ($candidate in @("python", "python3", "py")) {
    $found = Get-Command $candidate -ErrorAction SilentlyContinue
    if ($found) {
        $pyCmd = $found.Source
        if ($candidate -eq "py") { $pyPrefix = @("-3") }
        break
    }
}

if (-not $pyCmd) {
    Write-Host "[ERROR] Python 3 is required to run uiux_audit.py. Install Python 3 and ensure it is on PATH." -ForegroundColor Red
    exit 1
}

$pyArgs = @()
$pyArgs += $pyPrefix
$pyArgs += $pyScript

if ($ListRules) {
    $pyArgs += "--list-rules"
} else {
    $pyArgs += $TargetDir
    $pyArgs += "--mode", $Mode
    if ($ControlsOnly) { $pyArgs += "--controls-only" }
    if ($Fix)          { $pyArgs += "--fix" }
    if ($Report)       { $pyArgs += "--report", $Report }
    if ($Mode -eq "app" -or $Platform -ne "auto") { $pyArgs += "--platform", $Platform }
    if ($Style -ne "auto") { $pyArgs += "--style", $Style }
    if ($FailOn -ne "noticeable") { $pyArgs += "--fail-on", $FailOn }
    if ($IncludeTests) { $pyArgs += "--include-tests" }
    if ($Json)         { $pyArgs += "--json" }
}

$prevEncoding = [Console]::OutputEncoding
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $env:PYTHONUTF8 = "1"
    & $pyCmd @pyArgs
    exit $LASTEXITCODE
} finally {
    [Console]::OutputEncoding = $prevEncoding
}
