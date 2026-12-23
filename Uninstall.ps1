[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$installRoot = Join-Path $env:LOCALAPPDATA 'Rufshift'
$statePath = Join-Path $installRoot 'state.json'
$startMarker = '# >>> Rufshift managed block >>>'
$endMarker = '# <<< Rufshift managed block <<<'

function Restore-UserEnvironmentVariable {
    param([string]$Name, [AllowNull()][string]$Expected, [AllowNull()][string]$Previous)
    $current = [Environment]::GetEnvironmentVariable($Name, 'User')
    $matches = ($current -eq $Expected)
    if ($Name -eq 'CLINK_COLORTHEME' -and $Expected -and $current) {
        $expectedPrefix = [System.IO.Path]::GetFullPath($Expected).TrimEnd('\') + '\'
        try { $currentFull = [System.IO.Path]::GetFullPath($current) } catch { $currentFull = $current }
        $matches = $matches -or $currentFull.StartsWith($expectedPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    }
    if ($matches) {
        [Environment]::SetEnvironmentVariable($Name, $Previous, 'User')
        if ($Name -eq 'CLINK_COLORTHEME') { $env:CLINK_COLORTHEME = $Previous }
        Write-Host "Restored user environment variable $Name." -ForegroundColor Green
    }
    elseif ($current -ne $Previous) {
        Write-Host "Left $Name unchanged because it has changed since Rufshift was installed." -ForegroundColor Yellow
    }
}


function Restore-ClinkInputColorization {
    param($CmdState)
    $propertyNames = @($CmdState.PSObject.Properties | ForEach-Object { $_.Name })
    if ($propertyNames -notcontains 'InputColorizeBefore' -or $null -eq $CmdState.InputColorizeBefore) { return }
    if (-not $CmdState.ClinkPath -or -not (Test-Path -LiteralPath $CmdState.ClinkPath -PathType Leaf)) { return }
    $output = (& $CmdState.ClinkPath set 2>&1 | Out-String)
    if ($output -match '(?im)^\s*clink\.colorize_input\s+(true|false)\b') {
        $current = ([string]$Matches[1] -ieq 'true')
        if ($null -ne $CmdState.InputColorizeAfter -and $current -eq [bool]$CmdState.InputColorizeAfter) {
            $restoreValue = ([bool]$CmdState.InputColorizeBefore).ToString().ToLowerInvariant()
            & $CmdState.ClinkPath set clink.colorize_input $restoreValue
            if ($LASTEXITCODE -eq 0) { Write-Host 'Restored the previous Clink input-coloring setting.' -ForegroundColor Green }
            else { Write-Host 'Could not restore the previous Clink input-coloring setting.' -ForegroundColor Yellow }
        }
        elseif ($current -ne [bool]$CmdState.InputColorizeBefore) {
            Write-Host 'Left Clink input coloring unchanged because it has changed since Rufshift was installed.' -ForegroundColor Yellow
        }
    }
}

function Restore-CmdAutoRun {
    param($CmdState)
    if (-not $CmdState.AutoRunInstalled -or -not $CmdState.AutoRunAfter) { return }
    $key = 'HKCU:\Software\Microsoft\Command Processor'
    $current = $null
    if (Test-Path $key) {
        $value = Get-ItemProperty -LiteralPath $key -Name AutoRun -ErrorAction SilentlyContinue
        if ($value) { $current = [string]$value.AutoRun }
    }
    if ($current -ne [string]$CmdState.AutoRunAfter.Value) {
        Write-Host 'Left CMD AutoRun unchanged because it has changed since Rufshift was installed.' -ForegroundColor Yellow
        return
    }
    if ($CmdState.AutoRunBefore.Exists) {
        New-Item -Path $key -Force | Out-Null
        Set-ItemProperty -LiteralPath $key -Name AutoRun -Value ([string]$CmdState.AutoRunBefore.Value)
    }
    else {
        Remove-ItemProperty -LiteralPath $key -Name AutoRun -ErrorAction SilentlyContinue
    }
    Write-Host 'Restored the previous CMD AutoRun value.' -ForegroundColor Green
}

if (-not (Test-Path -LiteralPath $statePath)) {
    Write-Host 'No Rufshift installation state was found.' -ForegroundColor Yellow
    exit 0
}

try {
    $state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
    Write-Host ''
    Write-Host '  R U F S H I F T - Uninstaller' -ForegroundColor Red
    Write-Host '  This removes Rufshift integrations for the current user.' -ForegroundColor DarkGray
    $answer = Read-Host 'Continue? [Y/N]'
    if ($answer -notin @('Y', 'y')) { Write-Host 'Uninstall cancelled.'; exit 0 }

    foreach ($profile in @($state.PowerShell.Profiles)) {
        if (-not $profile.Path -or -not (Test-Path -LiteralPath $profile.Path -PathType Leaf)) { continue }
        $content = [System.IO.File]::ReadAllText($profile.Path)
        $pattern = '(?ms)^[ \t]*' + [regex]::Escape($startMarker) + '\r?\n.*?^[ \t]*' + [regex]::Escape($endMarker) + '[ \t]*\r?\n?'
        $updated = [regex]::Replace($content, $pattern, '')
        if ($updated -ne $content) {
            if (-not $profile.ExistedBefore -and [string]::IsNullOrWhiteSpace($updated)) {
                Remove-Item -LiteralPath $profile.Path -Force
            }
            else {
                [System.IO.File]::WriteAllText($profile.Path, $updated, [System.Text.UTF8Encoding]::new($false))
            }
            Write-Host "Removed Rufshift profile block: $($profile.Path)" -ForegroundColor Green
        }
    }

    if ($state.CMD.Installed) {
        if ($state.CMD.ScriptsRegistered -and $state.CMD.ClinkPath -and $state.CMD.ScriptsPath) {
            & $state.CMD.ClinkPath uninstallscripts $state.CMD.ScriptsPath
        }
        Restore-UserEnvironmentVariable -Name 'CLINK_COLORTHEME' -Expected ([string]$state.CMD.ThemeDirectory) -Previous $state.CMD.PreviousColorTheme
        Restore-ClinkInputColorization -CmdState $state.CMD
        Restore-CmdAutoRun -CmdState $state.CMD
    }

    $backupRoot = Join-Path $installRoot 'Backups'
    $preserveBackups = Test-Path -LiteralPath $backupRoot
    Get-ChildItem -LiteralPath $installRoot -Force | Where-Object { $_.FullName -ne $backupRoot } | Remove-Item -Recurse -Force
    if ($preserveBackups) {
        Write-Host "Profile backups were preserved at: $backupRoot" -ForegroundColor Cyan
    }
    else {
        Remove-Item -LiteralPath $installRoot -Force -ErrorAction SilentlyContinue
    }

    Write-Host 'Rufshift integrations were removed. Clink itself was not uninstalled.' -ForegroundColor Green
    Write-Host 'Open a new terminal session to complete the cleanup.' -ForegroundColor DarkGray
}
catch {
    Write-Host "Uninstall failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
