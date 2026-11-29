<#
.SYNOPSIS
  Professional UI/UX Consistency Auditor & Auto-Fixer for Prototype Screens
  Verifies token alignment, reusable components, animation discipline, zero emoticons,
  and cross-screen navigation parity across docs/design/screens/

.EXAMPLE
  .\scripts\design\uiux-audit.ps1
  .\scripts\design\uiux-audit.ps1 -Fix
  .\scripts\design\uiux-audit.ps1 -Report "docs\specs\DESIGN_SYSTEM_AUDIT.md"
#>

[CmdletBinding()]
param(
    [string]$TargetDir = "docs/design/screens",
    [ValidateSet("auto", "screens", "components")]
    [string]$Mode = "auto",
    [switch]$ControlsOnly,
    [switch]$Fix,
    [string]$Report
)

$ErrorActionPreference = "Stop"

if ($Mode -eq "auto") {
    $normTarget = $TargetDir.Replace('\', '/').ToLower()
    if ($normTarget -match '(^|/)components(/|$)') {
        $Mode = "components"
    } else {
        $Mode = "screens"
    }
}

if (-not (Test-Path $TargetDir)) {
    Write-Warning "Target directory not found: $TargetDir"
    exit 0
}

$htmlFiles = @(Get-ChildItem -Path $TargetDir -Filter "*.html" -Recurse | Sort-Object FullName)
if ($htmlFiles.Count -eq 0) {
    Write-Warning "No HTML prototype files found in $TargetDir"
    exit 0
}

$divider = "=" * 65

Write-Host ""
Write-Host "[AUDIT] Starting Professional UI/UX Consistency Audit ($Mode) on $($htmlFiles.Count) file(s)..." -ForegroundColor Cyan
Write-Host "[TARGET] Directory: $((Resolve-Path $TargetDir).Path)"
if ($Fix) {
    Write-Host "[AUTO-FIX] Mode: ENABLED" -ForegroundColor Yellow
}
Write-Host $divider

$emojiRegex = "[\uD83C-\uDBFF\uDC00-\uDFFF\u2600-\u26FF\u2700-\u27BF]"
$specLeakRegex = "\b(SCR-\d+|M06-FE-\d+|REQ-\d+|FSD-\d+)\b"
$rawNeonRegex = "(#FF5722|#FF0000|#00FF00|bg-orange-500|bg-red-500|#3B82F6)"
$placeholderSlopRegex = "\b(Lorem\s+ipsum|John\s+Doe|Jane\s+Doe|example\.com|placeholder\.com)\b"
$deadHrefRegex = '<a\s+[^>]*href=["'']#(?:["'']|\s)[^>]*>'

$btnVariants = @("btn-primary", "btn-secondary", "btn-outline", "btn-ghost", "btn-destructive", "btn-inverse")
$exemptBtnClasses = @("nav-pill", "nav-link", "sidebar-link", "select-trigger", "select-option", "select-menu", "dropdown-item", "tab-btn", "toast-close", "modal-close", "accordion-trigger")
$selectControlClasses = @("select-trigger", "select-option", "select-menu")
$inputClasses = @("input", "form-input", "currency-input", "search-input")
$textareaClasses = @("textarea", "form-textarea")
$adHocColorClassRegex = '^(?:(?:hover|focus|focus-visible|active|disabled):)*(?:bg-(?:slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|muted|secondary|accent|card|background|foreground|primary|destructive|popover)(?:-\d+)?(?:/\d+)?|bg-\[[^\]]+\]|border-(?:slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|muted|secondary|accent|card|background|foreground|primary|destructive|popover|input|border)(?:-\d+)?(?:/\d+)?|border-\[[^\]]+\])$'
$inlineVisualStyleRegex = '(?:^|;)\s*(?:background|background-color|border|border-top|border-right|border-bottom|border-left|border-color|color)\s*:'
$cmpMarkerRegex = '(?is)(?:<(?:section|article|div)\b[^>]*\b(?:id|data-cmp)\s*=\s*["'']cmp-0*(\d+)[^"'']*["''][^>]*>|<h[1-6]\b[^>]*>(?:(?!</h[1-6]>).)*?\bCMP-0*(\d+)\b)'

function Get-TagAttr {
    param([string]$Tag, [string]$AttrName)
    $m = [regex]::Match($Tag, "\b$AttrName\s*=\s*(?:`"([^`"]*)`"|'([^']*)')", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if (-not $m.Success) { return "" }
    if ($m.Groups[1].Success) { return $m.Groups[1].Value }
    return $m.Groups[2].Value
}

function Get-AdHocOverrides {
    param([string]$Tag)
    $cls = Get-TagAttr -Tag $Tag -AttrName "class"
    $tokens = @($cls -split '\s+' | Where-Object { $_ -ne '' })
    $badClasses = @($tokens | Where-Object { $_ -match $adHocColorClassRegex })
    $sty = Get-TagAttr -Tag $Tag -AttrName "style"
    $hasInline = ($sty -ne "" -and $sty -match $inlineVisualStyleRegex)
    return [PSCustomObject]@{ BadClasses = $badClasses; HasInlineVisual = $hasInline; Classes = $tokens }
}

function Get-CmpSections {
    param([string]$CleanHtml, [string]$FileName)
    $matches = [regex]::Matches($CleanHtml, $cmpMarkerRegex)
    $sections = @()
    if ($matches.Count -ge 2) {
        for ($i = 0; $i -lt $matches.Count; $i++) {
            $m = $matches[$i]
            $numStr = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
            $start = $m.Index
            $end = if ($i + 1 -lt $matches.Count) { $matches[$i + 1].Index } else { $CleanHtml.Length }
            $sections += [PSCustomObject]@{ Num = [int]$numStr; Html = $CleanHtml.Substring($start, $end - $start) }
        }
        return $sections
    }
    if ($matches.Count -eq 1) {
        $m = $matches[0]
        $numStr = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
        return @([PSCustomObject]@{ Num = [int]$numStr; Html = $CleanHtml })
    }
    $fm = [regex]::Match($FileName, '(?i)\bcmp[-_]?0*(\d+)\b')
    if ($fm.Success) {
        return @([PSCustomObject]@{ Num = [int]$fm.Groups[1].Value; Html = $CleanHtml })
    }
    return @()
}

$totalViolations = 0
$totalWarnings = 0
$totalFixes = 0

$screenAudits = @()
$baselineNav = @()
$baselineBrand = $null
$baselineName = ""
$cmp01Variants = New-Object 'System.Collections.Generic.HashSet[string]'
$perFileCmpSections = @()

foreach ($file in $htmlFiles) {
    $content = Get-Content -Path $file.FullName -Raw -Encoding UTF8
    $violations = @()
    $warnings = @()
    $passed = @()
    $fixes = @()
    $isModified = $false
    $cleanHtml = ($content -replace '(?s)<!--.*?-->', '') -replace '(?s)<script.*?</script>', ''

    if (-not $ControlsOnly) {
        # 1. Viewport Meta & Mobile Readiness
        if ($content -notmatch '<meta\s+name=["'']viewport["'']') {
            if ($Fix) {
                if ($content -match '<head>') {
                    $content = $content -replace '<head>', "<head>`n  <meta name=`"viewport`" content=`"width=device-width, initial-scale=1.0`">"
                    $fixes += "Injected missing mobile viewport meta tag"
                    $isModified = $true
                } else {
                    $violations += "Missing <meta name=`"viewport`"> (required for mobile ergonomics)"
                }
            } else {
                $violations += "Missing <meta name=`"viewport`"> (required for mobile ergonomics)"
            }
        } else {
            $passed += "Mobile viewport meta tag verified"
        }

        # 2. Shared CSS Linkage
        $defaultCss = if ($Mode -eq "components") { "../shared/css/styles.css" } else { "css/styles.css" }
        if ($content -notmatch '<link[^>]+rel=["'']stylesheet["''][^>]+href=["''][^"'']+\.css["'']') {
            if ($Fix) {
                if ($content -match '</head>') {
                    $content = $content -replace '</head>', "  <link rel=`"stylesheet`" href=`"$defaultCss`">`n</head>"
                    $fixes += "Linked shared stylesheet ($defaultCss)"
                    $passed += "Linked shared stylesheet (auto-fixed)"
                    $isModified = $true
                } else {
                    $violations += "Missing shared stylesheet link (<link rel=`"stylesheet`" href=`"$defaultCss`">)"
                }
            } else {
                $violations += "Missing shared stylesheet link (<link rel=`"stylesheet`" href=`"$defaultCss`">)"
            }
        } else {
            $passed += "Shared stylesheet linked"
        }

        # 3. Shared JS Script Linkage
        $defaultJs = if ($Mode -eq "components") { "../shared/js/app.js" } else { "js/app.js" }
        if ($content -notmatch '<script[^>]+src=["''][^"'']+\.js["'']') {
            if ($Fix) {
                if ($content -match '</body>') {
                    $content = $content -replace '</body>', "  <script src=`"$defaultJs`"></script>`n</body>"
                    $fixes += "Linked shared script ($defaultJs)"
                    $passed += "Linked shared script (auto-fixed)"
                    $isModified = $true
                } else {
                    $warnings += "Missing shared script (<script src=`"$defaultJs`"></script>)"
                }
            } else {
                $warnings += "Missing shared script (<script src=`"$defaultJs`"></script>)"
            }
        } else {
            $passed += "Shared script linked"
        }

        # 4. Zero Emoticons / Emojis Audit
        if ($content -match $emojiRegex) {
            $violations += "Raw emoticon/emoji detected! All UI components must use vector SVG icons."
        } else {
            $passed += "Zero emoticons/emojis detected (SVG icons compliant)"
        }
    }

    if ($Mode -eq "components" -and $cleanHtml -match '<style\b') {
        $violations += "Inline <style> block detected in component showcase! Place all component classes in shared/css/styles.css."
    }

    # 5. Primitive Composition & Anti-Style-Drift Audit (.btn, .input, .textarea, .select-popover, .badge)
    $buttonMatches = [regex]::Matches($cleanHtml, '<button\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $anchorBtnMatches = @([regex]::Matches($cleanHtml, '<a\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase) | Where-Object {
        ((Get-TagAttr -Tag $_.Value -AttrName "class") -split '\s+') -contains "btn"
    })
    $allBtnTags = @($buttonMatches | ForEach-Object { $_.Value }) + @($anchorBtnMatches | ForEach-Object { $_.Value })
    $unclassedButtons = 0
    $buttonDriftCount = 0
    foreach ($bTag in $allBtnTags) {
        $ov = Get-AdHocOverrides -Tag $bTag
        $isSelectCtrl = ($ov.Classes | Where-Object { $selectControlClasses -contains $_ }).Count -gt 0
        if ($isSelectCtrl) { continue }
        $hasExempt = ($ov.Classes | Where-Object { $exemptBtnClasses -contains $_ }).Count -gt 0
        if ($ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
            $buttonDriftCount++
            $detail = if ($ov.BadClasses.Count -gt 0) { $ov.BadClasses -join ", " } else { "inline background/border/color style" }
            $violations += "Button overrides CMP-01 primitive styling with ad-hoc $detail! Reuse or define an approved .btn-* variant in CMP-01."
        }
        if ($hasExempt) { continue }
        $hasBtn = $ov.Classes -contains "btn"
        $hasVariant = ($ov.Classes | Where-Object { $btnVariants -contains $_ }).Count -gt 0
        if (-not $hasBtn) {
            $unclassedButtons++
            if ($Mode -eq "components" -or $ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
                $violations += "Button missing canonical '.btn' primitive class (CMP-01); ad-hoc unclassed buttons are forbidden."
            }
        } elseif (-not $hasVariant) {
            if ($Mode -eq "components" -or $ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
                $violations += "Button has '.btn' without an approved CMP-01 variant (.btn-primary/.btn-secondary/.btn-outline/.btn-ghost/.btn-destructive/.btn-inverse)."
            }
        }
    }
    if ($unclassedButtons -gt 0 -and $Mode -ne "components") {
        $warnings += "Found $unclassedButtons button(s) missing standard .btn class"
    } elseif ($allBtnTags.Count -gt 0 -and $buttonDriftCount -eq 0 -and $unclassedButtons -eq 0) {
        $passed += "All $($allBtnTags.Count) buttons conform to .btn primitive variants"
    }

    # 6. Form Controls: Primitive Class Reuse, Anti-Zoom & Unstyled Select
    $inputMatches = [regex]::Matches($cleanHtml, '<input\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($inp in $inputMatches) {
        $itype = (Get-TagAttr -Tag $inp.Value -AttrName "type").ToLower()
        $ov = Get-AdHocOverrides -Tag $inp.Value
        if ($itype -in @("hidden", "checkbox", "radio") -or ($ov.Classes | Where-Object { $_ -in @("checkbox", "switch", "radio") }).Count -gt 0) {
            continue
        }
        if ($ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
            $detail = if ($ov.BadClasses.Count -gt 0) { $ov.BadClasses -join ", " } else { "inline background/border/color style" }
            $violations += "Input overrides CMP-02 primitive styling with ad-hoc $detail! Reuse .input from styles.css."
        }
        if ($Mode -eq "components" -and ($ov.Classes | Where-Object { $inputClasses -contains $_ }).Count -eq 0) {
            $violations += "Input missing canonical '.input' primitive class (CMP-02)!"
        }
    }

    $textareaMatches = [regex]::Matches($cleanHtml, '<textarea\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($ta in $textareaMatches) {
        $ov = Get-AdHocOverrides -Tag $ta.Value
        if ($ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
            $detail = if ($ov.BadClasses.Count -gt 0) { $ov.BadClasses -join ", " } else { "inline background/border/color style" }
            $violations += "Textarea overrides CMP-03 primitive styling with ad-hoc $detail! Reuse .textarea from styles.css."
        }
        if ($Mode -eq "components" -and ($ov.Classes | Where-Object { $textareaClasses -contains $_ }).Count -eq 0) {
            $violations += "Textarea missing canonical '.textarea' primitive class (CMP-03)!"
        }
    }

    $selectControlMatches = [regex]::Matches($cleanHtml, '<(?:div|button|span|select|li|a)\b[^>]*(?:select-trigger|select-popover|select-menu|select-option|form-select|custom-select|role=["'']combobox["''])[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($sc in $selectControlMatches) {
        $ov = Get-AdHocOverrides -Tag $sc.Value
        if ($ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
            $detail = if ($ov.BadClasses.Count -gt 0) { $ov.BadClasses -join ", " } else { "inline background/border/color style" }
            $violations += "Select/Popover control overrides CMP-04 primitive styling with ad-hoc $detail! Reuse .select-popover / .select-trigger."
        }
    }

    $badgeMatches = [regex]::Matches($cleanHtml, '<(?:span|div|a)\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($bm in $badgeMatches) {
        $ov = Get-AdHocOverrides -Tag $bm.Value
        if (-not ($ov.Classes -contains "badge")) { continue }
        if ($ov.BadClasses.Count -gt 0 -or $ov.HasInlineVisual) {
            $detail = if ($ov.BadClasses.Count -gt 0) { $ov.BadClasses -join ", " } else { "inline background/border/color style" }
            $violations += "Badge overrides CMP-05 primitive styling with ad-hoc $detail! Reuse approved .badge-* variants from styles.css."
        }
    }

    if ($cleanHtml -match '<select(?![^>]*class=["''][^"'']*(form-select|custom-select)[^"'']*["''])') {
        $violations += "Unstyled native <select> detected! Must use custom popover or .form-select."
    }
    if ($cleanHtml -match '<input\s+type=["'']number["'']') {
        $warnings += "Found <input type=`"number`">. Use inputmode=`"numeric`" for currency/amounts."
    }

    if ($Mode -eq "components") {
        $secs = Get-CmpSections -CleanHtml $cleanHtml -FileName $file.Name
        $perFileCmpSections += [PSCustomObject]@{ File = $file; Sections = $secs }
        foreach ($s in $secs) {
            if ($s.Num -eq 1) {
                foreach ($b in [regex]::Matches($s.Html, '<(?:button|a)\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
                    $cls = (Get-TagAttr -Tag $b.Value -AttrName "class") -split '\s+' | Where-Object { $_ -ne '' }
                    if ($b.Value -match '^<a\b' -and -not ($cls -contains "btn")) { continue }
                    foreach ($c in $cls) {
                        if ($btnVariants -contains $c) { [void]$cmp01Variants.Add($c) }
                    }
                }
            }
        }
    }

    if (-not $ControlsOnly) {
        # 7. Zero Spec Leaks
        $specMatches = [regex]::Matches($cleanHtml, $specLeakRegex)
        $visibleLeaks = @()
        foreach ($m in $specMatches) {
            if ($content -notmatch "<title>[^<]*$($m.Value)[^<]*</title>") {
                $visibleLeaks += $m.Value
            }
        }
        if ($visibleLeaks.Count -gt 0) {
            $uniqueLeaks = $visibleLeaks | Select-Object -Unique
            $violations += "Internal spec identifier(s) leaked in UI: $($uniqueLeaks -join ', ')"
        } else {
            $passed += "Zero internal spec identifiers leaked in rendered UI"
        }

        # 8. Uncalibrated Neon Palette
        if ($cleanHtml -match $rawNeonRegex) {
            $warnings += "Uncalibrated raw neon colors detected. Use semantic tokens from DESIGN.md."
        }

        if ($Mode -ne "components") {
            # 9. Multi-Role RBAC Simulation Check
            if ($content -match 'id=["'']role-switcher["'']' -or $content -match 'data-roles=' -or $content -match 'data-role-mask=') {
                $passed += "Interactive multi-role RBAC simulation supported (role switcher / role attributes present)"
            } else {
                $warnings += "Screen missing multi-role testing hooks (#role-switcher or data-roles attributes)"
            }
        }

        # 10. Zero Placeholder Slop (Anti-Lorem Ipsum & Generic Fictional Data)
        $placeholderMatches = [regex]::Matches($cleanHtml, $placeholderSlopRegex, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($placeholderMatches.Count -gt 0) {
            $uniquePlaceholders = ($placeholderMatches | ForEach-Object { $_.Value }) | Select-Object -Unique
            $violations += "Placeholder slop detected: $($uniquePlaceholders -join ', ')! Replace with domain-realistic localized copy."
        } else {
            $passed += "Zero placeholder slop detected (domain-realistic data compliant)"
        }

        # 11. Dead Links Detection (href="#")
        $deadLinks = [regex]::Matches($cleanHtml, $deadHrefRegex, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($deadLinks.Count -gt 0) {
            $warnings += "Found $($deadLinks.Count) dead link(s) (href=`"#`"). Wire to authentic action handlers or modals."
        }

        # 12. Avatar Craft: No Raw Monochrome Text Initials
        $initialsMatches = [regex]::Matches($cleanHtml, '<div[^>]+class=["''][^"'']*\bavatar\b[^"'']*["''][^>]*>\s*([A-Za-z]{1,3})\s*</div>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($initialsMatches.Count -gt 0) {
            $violations += "Found $($initialsMatches.Count) raw text-initial avatar(s)! Avatars must use authentic photo assets or SVG icons."
        }

        if ($Mode -ne "components") {
            # 13. Semantic Authentication & Public Screen Integrity
            $fnameLower = $file.Name.ToLower()
            $isLogin = $fnameLower -match 'login' -or $fnameLower -match 'masuk'
            $isPublic = $isLogin -or $fnameLower -match 'landing' -or $fnameLower -match 'register' -or $file.FullName.Replace('\','/').ToLower() -match '/public/'

            if ($isLogin) {
                if ($content -notmatch '<input[^>]+type=["'']password["'']') {
                    $violations += "Login screen '$($file.Name)' has no password field (<input type=`"password`">)! Screen appears to be an invalid/cloned dashboard."
                }
            }
            if ($isPublic) {
                if ($content -match '\b(branch[\s_-]*manager|super[\s_-]*admin|tingkat[\s_-]*okupansi|penerimaan[\s_-]*bulan[\s_-]*berjalan)\b') {
                    $violations += "Public screen '$($file.Name)' leaks internal staff/admin metrics or sidebar navigation!"
                }
            }

            # Extract Nav Items & Brand Title
            $navMatches = [regex]::Matches($content, '<(?:a|button)[^>]+class=["''][^"'']*(?:sidebar-link|nav-link)[^"'']*["''][^>]*>(.*?)</(?:a|button)>', [System.Text.RegularExpressions.RegexOptions]::Singleline)
            $navItems = @()
            foreach ($nm in $navMatches) {
                $cleanText = ($nm.Groups[1].Value -replace '<[^>]+>', '').Trim()
                if ($cleanText) { $navItems += $cleanText }
            }

            $brandTitle = $null
            if ($content -match 'class=["''][^"'']*(?:sidebar-header|navbar-brand)[^"'']*["''][^>]*>.*?<span[^>]*>(.*?)</span>') {
                $brandTitle = ($matches[1] -replace '<[^>]+>', '').Trim()
            }

            if ($baselineNav.Count -eq 0 -and $navItems.Count -gt 0) {
                $baselineNav = $navItems
                $baselineBrand = $brandTitle
                $baselineName = $file.Name
            } elseif ($baselineNav.Count -gt 0 -and $navItems.Count -gt 0) {
                $diff = Compare-Object $baselineNav $navItems
                if ($diff) {
                    $warnings += "Navigation links differ from baseline ($baselineName)"
                } else {
                    $passed += "Navigation menu in 100% parity with $baselineName"
                }
                if ($baselineBrand -and $brandTitle -and $baselineBrand -ne $brandTitle) {
                    $violations += "Brand title inconsistency: '$brandTitle' vs '$baselineBrand' in $baselineName"
                }
            }
        }
    }

    # Save fixes if modified
    if ($isModified -and $Fix) {
        Set-Content -Path $file.FullName -Value $content -Encoding UTF8
    }

    $screenAudits += [PSCustomObject]@{
        Filename = $file.Name
        Passed = $passed
        Warnings = $warnings
        Violations = $violations
        Fixes = $fixes
    }
}

if ($Mode -eq "components" -and $cmp01Variants.Count -gt 0) {
    $allowedStr = (@($cmp01Variants) | Sort-Object) -join ", "
    for ($idx = 0; $idx -lt $perFileCmpSections.Count; $idx++) {
        $entry = $perFileCmpSections[$idx]
        $sa = $screenAudits[$idx]
        foreach ($s in $entry.Sections) {
            if ($s.Num -lt 10) { continue }
            foreach ($b in [regex]::Matches($s.Html, '<(?:button|a)\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
                $cls = (Get-TagAttr -Tag $b.Value -AttrName "class") -split '\s+' | Where-Object { $_ -ne '' }
                if ($b.Value -match '^<a\b' -and -not ($cls -contains "btn")) { continue }
                if (($cls | Where-Object { $exemptBtnClasses -contains $_ }).Count -gt 0) { continue }
                foreach ($v in ($cls | Where-Object { $btnVariants -contains $_ } | Sort-Object)) {
                    if (-not $cmp01Variants.Contains($v)) {
                        $sa.Violations += ("CMP-{0:D2} uses button variant '.{1}' which was NOT defined/ACC'd in CMP-01 (approved: {2}). Reuse CMP-01 variants or add & ACC '.{1}' in CMP-01 first." -f $s.Num, $v, $allowedStr)
                    }
                }
            }
        }
    }
}

foreach ($sa in $screenAudits) {
    $totalViolations += $sa.Violations.Count
    $totalWarnings += $sa.Warnings.Count
    $totalFixes += $sa.Fixes.Count

    $statusText = if ($sa.Violations.Count -gt 0) { "[FAIL]" } elseif ($sa.Warnings.Count -gt 0) { "[WARN]" } else { "[PASS]" }
    $fgColor = if ($sa.Violations.Count -gt 0) { "Red" } elseif ($sa.Warnings.Count -gt 0) { "Yellow" } else { "Green" }
    Write-Host ""
    Write-Host "$statusText File: $($sa.Filename)" -ForegroundColor $fgColor

    foreach ($f in $sa.Fixes) {
        Write-Host "  [FIXED] $f" -ForegroundColor Cyan
    }
    foreach ($p in $sa.Passed) {
        Write-Host "  [PASS] $p" -ForegroundColor Gray
    }
    foreach ($w in $sa.Warnings) {
        Write-Host "  [WARN] $w" -ForegroundColor Yellow
    }
    foreach ($v in $sa.Violations) {
        Write-Host "  [FAIL] $v" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host $divider
Write-Host "[SUMMARY] UI/UX AUDIT SUMMARY" -ForegroundColor Cyan
Write-Host "  Screens Audited   : $($screenAudits.Count)"
Write-Host "  Auto-Fixes Done   : $totalFixes"
Write-Host "  Total Warnings    : $totalWarnings"
Write-Host "  Total Violations  : $totalViolations"
Write-Host $divider

if ($Report) {
    $reportDir = Split-Path -Path $Report -Parent
    if ($reportDir -and -not (Test-Path $reportDir)) {
        New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
    }

    $statusHeader = if ($totalViolations -eq 0) { "PASSED" } else { "ACTION REQUIRED" }
    $lines = @(
        "# Design System and UI/UX Consistency Audit Report",
        "",
        "**Audit Status**: $statusHeader  ",
        "**Target Directory**: $TargetDir  ",
        "**Total Screens**: $($screenAudits.Count)  ",
        "**Auto-Fixes Applied**: $totalFixes  ",
        "**Open Violations**: $totalViolations  ",
        "",
        "---",
        "",
        "## Screen Breakdown",
        ""
    )

    foreach ($sa in $screenAudits) {
        $lines += "### Screen: $($sa.Filename)"
        $lines += ""
        if ($sa.Fixes.Count -gt 0) {
            $lines += "**Auto-Fixes Applied:**"
            foreach ($fx in $sa.Fixes) { $lines += "- [FIXED] $fx" }
            $lines += ""
        }
        if ($sa.Violations.Count -gt 0) {
            $lines += "**Violations (Must Fix):**"
            foreach ($vl in $sa.Violations) { $lines += "- [FAIL] $vl" }
            $lines += ""
        }
        if ($sa.Warnings.Count -gt 0) {
            $lines += "**Advisories / Polish Opportunities:**"
            foreach ($wn in $sa.Warnings) { $lines += "- [WARN] $wn" }
            $lines += ""
        }
        if ($sa.Passed.Count -gt 0) {
            $lines += "**Verified Passes:**"
            foreach ($ps in $sa.Passed) { $lines += "- [PASS] $ps" }
            $lines += ""
        }
    }

    Set-Content -Path $Report -Value ($lines -join "`n") -Encoding UTF8
    Write-Host "[REPORT] Full audit report saved to: $((Resolve-Path $Report).Path)" -ForegroundColor Green
}

if ($totalViolations -gt 0) {
    Write-Host "[VERDICT] FAILED. Address violations above before Design Freeze.`n" -ForegroundColor Red
    exit 1
} else {
    Write-Host "[VERDICT] PASSED. Design system consistency and craftsmanship verified.`n" -ForegroundColor Green
    exit 0
}
