[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$errors = [System.Collections.Generic.List[string]]::new()

function Assert-File {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath (Join-Path $root $Path) -PathType Leaf)) {
        $errors.Add("Missing file: $Path")
    }
}

foreach ($path in @(
    'Install.ps1', 'Uninstall.ps1', 'README.md', 'REPOSITORY_METADATA.md',
    'docs/COMMAND_MATCHERS.md', 'assets/rufshift.ico', 'assets/rufshift.png',
    'src/PowerShell/Rufshift.Profile.ps1',
    'src/Clink/scripts/rufshift.lua', 'themes/clink/ShiftRed.clinktheme',
    'themes/clink/Obsidian.clinktheme', 'themes/clink/Ember.clinktheme',
    'themes/clink/Abyss.clinktheme', 'windows-terminal/schemes.json'
)) { Assert-File $path }

foreach ($name in @('ShiftRed', 'Obsidian', 'Ember', 'Abyss')) {
    $themePath = Join-Path $root "themes\powershell\$name.json"
    if (-not (Test-Path -LiteralPath $themePath)) {
        $errors.Add("Missing PowerShell theme: $name")
        continue
    }
    try {
        $theme = Get-Content -LiteralPath $themePath -Raw | ConvertFrom-Json
        $colorNames = @($theme.PowerShell.PSObject.Properties | ForEach-Object { $_.Name })
        foreach ($key in @('Command', 'Parameter', 'String', 'Variable', 'Operator', 'Number', 'Type', 'Comment', 'Error', 'Default')) {
            if ($colorNames -notcontains $key) { $errors.Add("$name is missing PowerShell color key: $key") }
        }
    }
    catch { $errors.Add("Invalid JSON in $themePath : $($_.Exception.Message)") }

    $clinkPath = Join-Path $root "themes\clink\$name.clinktheme"
    if (Test-Path -LiteralPath $clinkPath) {
        $content = Get-Content -LiteralPath $clinkPath -Raw
        if ($content -notmatch '(?m)^\[set\]$') { $errors.Add("$name Clink theme is missing [set]") }
        foreach ($key in @('color.cmd=', 'color.arg=', 'color.flag=', 'color.input=', 'color.unrecognized=')) {
            if ($content -notmatch [regex]::Escape($key)) { $errors.Add("$name Clink theme is missing $key") }
        }
    }
    else { $errors.Add("Missing Clink theme: $name") }
}

try {
    $metadata = Get-Content -LiteralPath (Join-Path $root 'REPOSITORY_METADATA.md') -Raw
    $topicBlock = [regex]::Match($metadata, '(?s)Exactly 20 GitHub topics.*?```text\s*(.*?)\s*```')
    if (-not $topicBlock.Success) { $errors.Add('Repository metadata topic block was not found.') }
    else {
        $topics = @($topicBlock.Groups[1].Value -split '\s+' | Where-Object { $_ })
        $uniqueTopics = @($topics | Select-Object -Unique)
        if ($topics.Count -ne 20 -or $uniqueTopics.Count -ne 20) {
            $errors.Add('Repository metadata must contain exactly 20 unique GitHub topics.')
        }
    }
}
catch { $errors.Add("Invalid repository metadata: $($_.Exception.Message)") }

try {
    $schemes = Get-Content -LiteralPath (Join-Path $root 'windows-terminal/schemes.json') -Raw | ConvertFrom-Json
    if (@($schemes).Count -ne 4) { $errors.Add('Expected four Windows Terminal color schemes.') }
}
catch { $errors.Add("Invalid Windows Terminal schemes JSON: $($_.Exception.Message)") }

if ($errors.Count -gt 0) {
    Write-Host 'Rufshift smoke checks failed:' -ForegroundColor Red
    foreach ($errorMessage in $errors) { Write-Host " - $errorMessage" -ForegroundColor Red }
    exit 1
}

Write-Host 'Rufshift smoke checks passed.' -ForegroundColor Green
Write-Host 'These checks validate file structure and configuration data only; they do not test Windows shell integration.' -ForegroundColor DarkGray
