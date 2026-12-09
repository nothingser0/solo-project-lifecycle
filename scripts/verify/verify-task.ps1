#!/usr/bin/env pwsh
# verify-task.ps1 - Thin wrapper around verify-task.sh (single source of per-task & TODO audit logic).
#
# Usage:
#   ./scripts/verify/verify-task.ps1 -AuditTodo [-TodoFile TODO.md]
#   ./scripts/verify/verify-task.ps1 <TASK_ID> [-Files f1,f2,...] [-AllowExtra]
#
# Runs from the CALLER's project directory (does not cd to the framework repo root).
# Exit codes pass through from verify-task.sh (0 PASS, 1 FAIL, 2 usage/no bash).

param(
    [Parameter(Position = 0)]
    [string]$TaskId = "",
    [string]$Files = "",
    [switch]$AllowExtra,
    [switch]$AuditTodo,
    [string]$TodoFile = ""
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$resolverPath = Join-Path (Split-Path -Parent $scriptDir) "gates\lib\BashResolver.ps1"
. $resolverPath

if (-not $AuditTodo -and [string]::IsNullOrWhiteSpace($TaskId)) {
    Write-Host "Usage: verify-task.ps1 -AuditTodo [-TodoFile TODO.md]"
    Write-Host "       verify-task.ps1 <TASK_ID> [-Files f1,f2,...] [-AllowExtra]"
    Write-Host "Example: verify-task.ps1 M06-FE-02"
    exit 2
}

$bashScript = Join-Path $scriptDir "verify-task.sh"
if (-not (Test-Path $bashScript)) {
    Write-Host "[ERROR] verify-task.sh not found next to this wrapper: $bashScript"
    exit 1
}

$bashCmd = Resolve-Bash
if (-not $bashCmd) {
    $hint = if ($AuditTodo) { "./scripts/verify/verify-task.sh --audit-todo" } else { "./scripts/verify/verify-task.sh $TaskId" }
    Write-BashMissingHelp -ScriptName "the per-task verifier" -UsageHint $hint
    exit 2
}

$argsList = @()
if ($AuditTodo) {
    $argsList += "--audit-todo"
    if (-not [string]::IsNullOrWhiteSpace($TodoFile)) {
        $argsList += $TodoFile
    }
} else {
    $argsList += $TaskId
    if (-not [string]::IsNullOrWhiteSpace($Files)) {
        $argsList += "--files"
        $argsList += $Files
    }
    if ($AllowExtra) {
        $argsList += "--allow-extra"
    }
}

Invoke-Bash -Bash $bashCmd -Script $bashScript -Arguments $argsList
exit $script:LastBashExitCode
