[CmdletBinding()]
param(
    [ValidateSet('PowerShell', 'CMD', 'Both')]
    [string]$Shell,

    [ValidateSet('ShiftRed', 'Obsidian', 'Ember', 'Abyss')]
    [string]$Theme
)

# Rufshift installer - current-user scope only.
# No execution-policy changes and no administrator elevation are requested.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:RepoRoot = $PSScriptRoot
$script:InstallRoot = Join-Path $env:LOCALAPPDATA 'Rufshift'
$script:BackupRoot = Join-Path $script:InstallRoot 'Backups'
$script:StatePath = Join-Path $script:InstallRoot 'state.json'
$script:ProfileStart = '# >>> Rufshift managed block >>>'
$script:ProfileEnd = '# <<< Rufshift managed block <<<'

function Write-Title {
    Clear-Host
    Write-Host ''
    Write-Host '  R U F S H I F T' -ForegroundColor Red
    Write-Host '  Less friction. More creation.' -ForegroundColor DarkGray
    Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkRed
    Write-Host ''
}

function Read-MenuChoice {
    param(
        [Parameter(Mandatory)][string]$Prompt,
        [Parameter(Mandatory)][string[]]$Allowed
    )
    while ($true) {
        $value = (Read-Host $Prompt).Trim()
        if ($Allowed -contains $value) { return $value }
        Write-Host "Choose one of: $($Allowed -join ', ')" -ForegroundColor Yellow
    }
}

function Get-Selection {
    if (-not $script:Shell) {
        Write-Host '  STEP 1 / 3  //  SHELL INTEGRATION' -ForegroundColor Red
        Write-Host '  Choose which command environment Rufshift should configure.' -ForegroundColor DarkGray
        Write-Host '  [1] PowerShell only'
        Write-Host '  [2] CMD only (requires Clink)'
        Write-Host '  [3] Both PowerShell and CMD'
        Write-Host '  [4] Cancel'
        $choice = Read-MenuChoice -Prompt '  Selection' -Allowed @('1', '2', '3', '4')
        switch ($choice) {
            '1' { $script:Shell = 'PowerShell' }
            '2' { $script:Shell = 'CMD' }
            '3' { $script:Shell = 'Both' }
            '4' { Write-Host 'Installation cancelled.' -ForegroundColor Yellow; exit 0 }
        }
    }

    if (-not $script:Theme) {
        Write-Host ''
        Write-Host '  STEP 2 / 3  //  COLOR PALETTE' -ForegroundColor Red
        Write-Host '  Choose one palette for the selected shell integrations.' -ForegroundColor DarkGray
        Write-Host '  [1] Shift Red  - original Rufshift palette'
        Write-Host '  [2] Obsidian   - muted charcoal'
        Write-Host '  [3] Ember      - warm orange'
        Write-Host '  [4] Abyss      - cool blue'
        $choice = Read-MenuChoice -Prompt '  Theme' -Allowed @('1', '2', '3', '4')
        $script:Theme = (@{
            '1' = 'ShiftRed'
            '2' = 'Obsidian'
            '3' = 'Ember'
            '4' = 'Abyss'
        })[$choice]
    }
}

function Show-WizardReview {
    Write-Host ''
    Write-Host '  STEP 3 / 3  //  REVIEW' -ForegroundColor Red
    Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkRed
    Write-Host "  Shell selection : $script:Shell" -ForegroundColor White
    Write-Host "  Theme           : $script:Theme" -ForegroundColor White
    Write-Host '  Install scope   : Current Windows user' -ForegroundColor DarkGray
    Write-Host '  PowerShell      : PSReadLine profile integration' -ForegroundColor DarkGray
    Write-Host '  CMD             : Clink integration (optional WinGet install)' -ForegroundColor DarkGray
    Write-Host '  Existing profiles are backed up before Rufshift edits them.' -ForegroundColor DarkGray
    Write-Host ''
    $answer = Read-MenuChoice -Prompt '  Continue with installation? [Y/N]' -Allowed @('Y', 'N', 'y', 'n')
    if ($answer -notin @('Y', 'y')) {
        Write-Host '  Installation cancelled. No integration was changed.' -ForegroundColor Yellow
        exit 0
    }
}

function Read-ExistingState {
    if (Test-Path -LiteralPath $script:StatePath) {
        try { return Get-Content -LiteralPath $script:StatePath -Raw | ConvertFrom-Json }
        catch { Write-Host 'Existing Rufshift state could not be read. A new state will be created.' -ForegroundColor Yellow }
    }
    return $null
}

function Save-State {
    param([Parameter(Mandatory)]$State)
    New-Item -ItemType Directory -Path $script:InstallRoot -Force | Out-Null
    $json = $State | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($script:StatePath, $json, [System.Text.UTF8Encoding]::new($false))
}

function Backup-File {
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    New-Item -ItemType Directory -Path $script:BackupRoot -Force | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    $safeName = ($Path -replace '[:\\/ ]', '_')
    $destination = Join-Path $script:BackupRoot "$safeName.$stamp.bak"
    Copy-Item -LiteralPath $Path -Destination $destination -Force
    return $destination
}

function Add-ManagedProfileBlock {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$LoaderPath
    )

    $wasPresent = Test-Path -LiteralPath $Path -PathType Leaf
    $backup = Backup-File -Path $Path
    $directory = Split-Path -Parent $Path
    New-Item -ItemType Directory -Path $directory -Force | Out-Null

    $content = if ($wasPresent) { [System.IO.File]::ReadAllText($Path) } else { '' }
    $pattern = '(?ms)^[ \t]*# >>> Rufshift managed block >>>\r?\n.*?^[ \t]*# <<< Rufshift managed block <<<[ \t]*\r?\n?'
    $content = [regex]::Replace($content, $pattern, '')
    $loaderLiteral = "'" + $LoaderPath.Replace("'", "''") + "'"
    $block = @(
        $script:ProfileStart
        ". $loaderLiteral"
        $script:ProfileEnd
    ) -join "`r`n"

    if ($content.Length -gt 0 -and -not $content.EndsWith("`n")) { $content += "`r`n" }
    if ($content.Length -gt 0) { $content += "`r`n" }
    $content += $block + "`r`n"
    [System.IO.File]::WriteAllText($Path, $content, [System.Text.UTF8Encoding]::new($false))

    return [pscustomobject]@{
        Path = $Path
        ExistedBefore = $wasPresent
        Backup = $backup
    }
}

function Get-PowerShellProfileTargets {
    $documents = [Environment]::GetFolderPath([Environment+SpecialFolder]::MyDocuments)
    if ([string]::IsNullOrWhiteSpace($documents)) { $documents = Join-Path $HOME 'Documents' }

    $targets = @()
    if ($PSVersionTable.PSVersion.Major -ge 7 -or (Get-Command pwsh.exe -ErrorAction SilentlyContinue)) {
        $targets += Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1'
    }
    if (Get-Command powershell.exe -ErrorAction SilentlyContinue) {
        $targets += Join-Path $documents 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1'
    }
    if ($targets.Count -eq 0) {
        $targets += Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1'
    }
    return $targets | Select-Object -Unique
}

function Install-PowerShellIntegration {
    param($ExistingState)
    Write-Host '  Installing PowerShell integration...' -ForegroundColor Cyan
    $destination = Join-Path $script:InstallRoot 'PowerShell'
    $themeDestination = Join-Path $script:InstallRoot 'themes\powershell'
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
    New-Item -ItemType Directory -Path $themeDestination -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $script:RepoRoot 'src\PowerShell\Rufshift.Profile.ps1') -Destination (Join-Path $destination 'Rufshift.Profile.ps1') -Force
    Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot 'themes\powershell') -Filter '*.json' -File | Copy-Item -Destination $themeDestination -Force

    $loader = Join-Path $destination 'Rufshift.Profile.ps1'
    $profiles = @()
    foreach ($profilePath in Get-PowerShellProfileTargets) {
        $profileInfo = Add-ManagedProfileBlock -Path $profilePath -LoaderPath $loader
        if ($ExistingState -and $ExistingState.PowerShell -and $ExistingState.PowerShell.Profiles) {
            $prior = @($ExistingState.PowerShell.Profiles | Where-Object { $_.Path -eq $profilePath } | Select-Object -First 1)
            if ($prior.Count -gt 0) {
                $profileInfo.ExistedBefore = [bool]$prior[0].ExistedBefore
                if ($prior[0].Backup) { $profileInfo.Backup = $prior[0].Backup }
            }
        }
        $profiles += $profileInfo
    }
    return $profiles
}

function Get-ClinkPath {
    $command = Get-Command clink.exe -ErrorAction SilentlyContinue
    if (-not $command) { $command = Get-Command clink -ErrorAction SilentlyContinue }
    if ($command) {
        if ($command.Path) { return $command.Path }
        if ($command.Source) { return $command.Source }
    }

    $candidates = @()
    foreach ($basePath in @($env:LOCALAPPDATA, $env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if ([string]::IsNullOrWhiteSpace($basePath)) { continue }
        $candidate = Join-Path $basePath 'Clink\clink.exe'
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $candidates += $candidate }
    }
    if ($env:LOCALAPPDATA) {
        $userProgramCandidate = Join-Path $env:LOCALAPPDATA 'Programs\Clink\clink.exe'
        if (Test-Path -LiteralPath $userProgramCandidate -PathType Leaf) { $candidates += $userProgramCandidate }
    }
    if ($candidates) { return $candidates[0] }
    return $null
}

function Refresh-ProcessPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $pathParts = @($machine, $user) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    $env:Path = $pathParts -join ';'
}

function Test-ClinkVersion {
    param([Parameter(Mandatory)][string]$ClinkPath)
    $versionOutput = (& $ClinkPath --version 2>&1 | Out-String)
    if ($versionOutput -match '(\d+\.\d+\.\d+)') {
        try { return ([version]$Matches[1] -ge [version]'1.7.0') }
        catch { return $false }
    }
    return $false
}

function Get-ClinkInputColorization {
    param([Parameter(Mandatory)][string]$ClinkPath)
    $settingsOutput = (& $ClinkPath set 2>&1 | Out-String)
    if ($settingsOutput -match '(?im)^\s*clink\.colorize_input\s+(true|false)\b') {
        return ([string]$Matches[1] -ieq 'true')
    }
    return $null
}

function Ensure-Clink {
    $clink = Get-ClinkPath
    if ($clink) {
        if (Test-ClinkVersion -ClinkPath $clink) { return $clink }
        Write-Host '  The detected Clink version is older than 1.7.0 or could not be identified. Update Clink before installing CMD themes.' -ForegroundColor Yellow
        return $null
    }

    Write-Host ''
    Write-Host '  Clink was not found. CMD highlighting requires Clink 1.7.0 or newer.' -ForegroundColor Yellow
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) {
        Write-Host '  WinGet is unavailable. Install Clink manually, then rerun Install.ps1.' -ForegroundColor Yellow
        return $null
    }

    $answer = Read-MenuChoice -Prompt '  Install Clink using WinGet now? [Y/N]' -Allowed @('Y', 'N', 'y', 'n')
    if ($answer -notin @('Y', 'y')) { return $null }

    Write-Host '  Starting the official Clink WinGet package...' -ForegroundColor Cyan
    & $winget.Source install --id chrisant996.Clink -e --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  WinGet returned exit code $LASTEXITCODE. CMD integration was skipped." -ForegroundColor Yellow
        return $null
    }

    Refresh-ProcessPath
    $clink = Get-ClinkPath
    if ($clink -and (Test-ClinkVersion -ClinkPath $clink)) { return $clink }
    Write-Host '  Clink was installed or detected, but its version could not be confirmed as 1.7.0 or newer.' -ForegroundColor Yellow
    return $null
}

function Get-UserRegistryAutoRun {
    $key = 'HKCU:\Software\Microsoft\Command Processor'
    if (-not (Test-Path $key)) { return [pscustomobject]@{ Exists = $false; Value = $null } }
    $item = Get-ItemProperty -LiteralPath $key -Name AutoRun -ErrorAction SilentlyContinue
    if ($null -eq $item) { return [pscustomobject]@{ Exists = $false; Value = $null } }
    return [pscustomobject]@{ Exists = $true; Value = [string]$item.AutoRun }
}

function Install-CmdIntegration {
    $clink = Ensure-Clink
    if (-not $clink) {
        Write-Host '  CMD integration skipped. PowerShell can still be installed.' -ForegroundColor Yellow
        return [pscustomobject]@{ Installed = $false; Reason = 'Clink not available'; ClinkPath = $null }
    }

    Write-Host '  Installing CMD / Clink integration...' -ForegroundColor Cyan
    $themesDir = Join-Path $script:InstallRoot 'Clink\themes'
    $scriptsDir = Join-Path $script:InstallRoot 'Clink\scripts'
    New-Item -ItemType Directory -Path $themesDir -Force | Out-Null
    New-Item -ItemType Directory -Path $scriptsDir -Force | Out-Null
    Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot 'themes\clink') -Filter '*.clinktheme' -File | Copy-Item -Destination $themesDir -Force
    Copy-Item -LiteralPath (Join-Path $script:RepoRoot 'src\Clink\scripts\rufshift.lua') -Destination $scriptsDir -Force

    $themePath = Join-Path $themesDir "$($script:Theme).clinktheme"
    $oldState = Read-ExistingState
    if ($oldState -and $oldState.CMD -and $oldState.CMD.Installed) {
        $previousTheme = $oldState.CMD.PreviousColorTheme
        $previousThemeProcess = $oldState.CMD.PreviousColorThemeProcess
        $autoRunBefore = $oldState.CMD.AutoRunBefore
        if ($oldState.CMD.PSObject.Properties.Name -contains 'InputColorizeBefore') {
            $inputColorizeBefore = $oldState.CMD.InputColorizeBefore
        }
        else {
            $inputColorizeBefore = Get-ClinkInputColorization -ClinkPath $clink
        }
    }
    else {
        $previousTheme = [Environment]::GetEnvironmentVariable('CLINK_COLORTHEME', 'User')
        $previousThemeProcess = $env:CLINK_COLORTHEME
        $autoRunBefore = Get-UserRegistryAutoRun
        $inputColorizeBefore = Get-ClinkInputColorization -ClinkPath $clink
    }
    [Environment]::SetEnvironmentVariable('CLINK_COLORTHEME', $themePath, 'User')
    $env:CLINK_COLORTHEME = $themePath

    $inputColorizeAfter = $null
    & $clink set clink.colorize_input true
    if ($LASTEXITCODE -eq 0) {
        $inputColorizeAfter = $true
    }
    else {
        Write-Host '  Could not explicitly enable Clink input coloring. Its current setting was left unchanged.' -ForegroundColor Yellow
    }

    $scriptInstallExit = 0
    & $clink installscripts $scriptsDir
    if ($LASTEXITCODE -ne 0) { $scriptInstallExit = $LASTEXITCODE }

    $autorunInstalled = $false
    $autoRunAfter = $autoRunBefore
    if ($scriptInstallExit -eq 0) {
        & $clink autorun install
        if ($LASTEXITCODE -eq 0) {
            $autorunInstalled = $true
            $autoRunAfter = Get-UserRegistryAutoRun
        }
    }

    if ($scriptInstallExit -ne 0) {
        Write-Host '  Clink could not register the Rufshift matcher directory. The theme variable was set; check the Clink installation.' -ForegroundColor Yellow
    }
    if (-not $autorunInstalled) {
        Write-Host '  Clink autorun was not installed. Start CMD through Clink manually to use the theme.' -ForegroundColor Yellow
    }

    return [pscustomobject]@{
        Installed = $true
        ClinkPath = $clink
        ThemePath = $themePath
        ThemeDirectory = $themesDir
        PreviousColorTheme = $previousTheme
        PreviousColorThemeProcess = $previousThemeProcess
        InputColorizeBefore = $inputColorizeBefore
        InputColorizeAfter = $inputColorizeAfter
        ScriptsPath = $scriptsDir
        ScriptsRegistered = ($scriptInstallExit -eq 0)
        AutoRunBefore = $autoRunBefore
        AutoRunAfter = $autoRunAfter
        AutoRunInstalled = $autorunInstalled
    }
}

function Write-InstallSummary {
    param($State)
    Write-Host ''
    Write-Host '  Installation summary' -ForegroundColor White
    Write-Host "  Theme: $($State.Theme)"
    if ($State.PowerShell.Installed) { Write-Host '  PowerShell: installed' -ForegroundColor Green }
    else { Write-Host '  PowerShell: not selected' -ForegroundColor DarkGray }
    if ($State.CMD.Installed) { Write-Host '  CMD / Clink: installed' -ForegroundColor Green }
    elseif ($State.CMD.Reason) { Write-Host "  CMD / Clink: skipped ($($State.CMD.Reason))" -ForegroundColor Yellow }
    else { Write-Host '  CMD / Clink: not selected' -ForegroundColor DarkGray }
    Write-Host ''
    Write-Host '  Close and reopen the selected shell(s) to activate Rufshift.' -ForegroundColor Cyan
    Write-Host "  Files installed in: $script:InstallRoot" -ForegroundColor DarkGray
}

try {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
        throw 'Rufshift currently supports Windows only.'
    }
    if ($PSVersionTable.PSVersion -lt [version]'5.1') {
        throw 'Rufshift requires Windows PowerShell 5.1 or PowerShell 7+.'
    }
    if (-not $env:LOCALAPPDATA) { throw 'LOCALAPPDATA is not defined. Run this installer from a normal Windows user session.' }

    Write-Title
    Get-Selection
    Write-Host ''
    Write-Host "  Shell: $script:Shell"
    Write-Host "  Theme: $script:Theme"
    Write-Host '  Scope: current Windows user (Rufshift itself does not request elevation)' -ForegroundColor DarkGray
    Show-WizardReview

    $existingState = Read-ExistingState
    New-Item -ItemType Directory -Path $script:InstallRoot -Force | Out-Null

    $state = [ordered]@{
        Product = 'Rufshift'
        Version = '0.1.0'
        InstalledAt = if ($existingState -and $existingState.InstalledAt) { [string]$existingState.InstalledAt } else { (Get-Date).ToString('o') }
        UpdatedAt = (Get-Date).ToString('o')
        Theme = $script:Theme
        ShellSelection = $script:Shell
        PowerShell = [ordered]@{ Installed = $false; Profiles = @() }
        CMD = [ordered]@{ Installed = $false; Reason = $null }
    }

    # Preserve any previously managed shell integration that was not selected
    # in this run. This keeps later uninstall operations fully reversible.
    if ($existingState -and $existingState.PowerShell -and $existingState.PowerShell.Installed -and $script:Shell -notin @('PowerShell', 'Both')) {
        $state.PowerShell = $existingState.PowerShell
    }
    if ($existingState -and $existingState.CMD -and $existingState.CMD.Installed -and $script:Shell -notin @('CMD', 'Both')) {
        $state.CMD = $existingState.CMD
    }

    if ($script:Shell -in @('PowerShell', 'Both')) {
        $profiles = Install-PowerShellIntegration -ExistingState $existingState
        $state.PowerShell.Installed = $true
        $state.PowerShell.Profiles = @($profiles)
    }

    if ($script:Shell -in @('CMD', 'Both')) {
        $cmdState = Install-CmdIntegration
        if ($cmdState.Installed) {
            foreach ($property in $cmdState.PSObject.Properties) { $state.CMD[$property.Name] = $property.Value }
            if ($existingState -and $existingState.CMD -and $existingState.CMD.Installed) {
                $state.CMD.PreviousColorTheme = $existingState.CMD.PreviousColorTheme
                $state.CMD.PreviousColorThemeProcess = $existingState.CMD.PreviousColorThemeProcess
                $state.CMD.InputColorizeBefore = $existingState.CMD.InputColorizeBefore
                $state.CMD.AutoRunBefore = $existingState.CMD.AutoRunBefore
            }
        }
        elseif (-not ($existingState -and $existingState.CMD -and $existingState.CMD.Installed)) {
            foreach ($property in $cmdState.PSObject.Properties) { $state.CMD[$property.Name] = $property.Value }
        }
        else {
            # A failed CMD reconfiguration must not discard the previous
            # working integration or its uninstall metadata.
            $state.CMD = $existingState.CMD
            Write-Host '  Existing CMD integration metadata was preserved.' -ForegroundColor Yellow
        }
    }

    $config = [ordered]@{ theme = $script:Theme; version = '0.1.0' }
    [System.IO.File]::WriteAllText((Join-Path $script:InstallRoot 'config.json'), ($config | ConvertTo-Json), [System.Text.UTF8Encoding]::new($false))
    Save-State -State $state
    Write-InstallSummary -State ([pscustomobject]$state)
}
catch {
    Write-Host ''
    Write-Host "Rufshift installation failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Review the message above. Existing profile backups, when created, are kept under %LOCALAPPDATA%\Rufshift\Backups.' -ForegroundColor Yellow
    exit 1
}
