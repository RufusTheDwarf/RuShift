# Rufshift PowerShell profile loader.
# This file is dot-sourced by a small, marked block in the user's profile.

$script:RufshiftHome = Split-Path -Parent $PSScriptRoot
$script:RufshiftConfigPath = Join-Path $script:RufshiftHome 'config.json'
$script:RufshiftThemeNames = @('ShiftRed', 'Obsidian', 'Ember', 'Abyss')

function Get-RufshiftTheme {
    [CmdletBinding()]
    param()

    if (-not (Test-Path -LiteralPath $script:RufshiftConfigPath)) {
        return 'ShiftRed'
    }
    try {
        $config = Get-Content -LiteralPath $script:RufshiftConfigPath -Raw | ConvertFrom-Json
        if ($config.theme -in $script:RufshiftThemeNames) { return [string]$config.theme }
    }
    catch { }
    return 'ShiftRed'
}

function Set-RufshiftTheme {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('ShiftRed', 'Obsidian', 'Ember', 'Abyss')]
        [string]$Name
    )

    $config = [ordered]@{ theme = $Name; version = '0.1.0' }
    [System.IO.File]::WriteAllText($script:RufshiftConfigPath, ($config | ConvertTo-Json), [System.Text.UTF8Encoding]::new($false))
    $themePath = Join-Path $script:RufshiftHome "Clink\themes\$Name.clinktheme"
    if (Test-Path -LiteralPath $themePath) {
        [Environment]::SetEnvironmentVariable('CLINK_COLORTHEME', $themePath, 'User')
        $env:CLINK_COLORTHEME = $themePath
    }
    Invoke-RufshiftTheme -Name $Name
    Write-Host "Rufshift theme set to $Name." -ForegroundColor Green
}

function Invoke-RufshiftTheme {
    [CmdletBinding()]
    param([string]$Name = (Get-RufshiftTheme))

    $themePath = Join-Path $script:RufshiftHome "themes\powershell\$Name.json"
    if (-not (Test-Path -LiteralPath $themePath)) { return }

    $setOption = Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue
    if (-not $setOption) {
        Write-Warning 'PSReadLine is unavailable. Rufshift color highlighting was not applied in this shell.'
        return
    }

    try {
        $theme = Get-Content -LiteralPath $themePath -Raw | ConvertFrom-Json
        $colors = @{}
        foreach ($property in $theme.PowerShell.PSObject.Properties) {
            $colors[$property.Name] = [string]$property.Value
        }

        try {
            # Newer PSReadLine versions accept direct #RRGGBB color values.
            Set-PSReadLineOption -Colors $colors
        }
        catch {
            # Older inbox versions may accept ConsoleColor names but reject RGB.
            $consolePalette = [ordered]@{
                Black       = @(0, 0, 0)
                DarkBlue    = @(0, 0, 128)
                DarkGreen   = @(0, 128, 0)
                DarkCyan    = @(0, 128, 128)
                DarkRed     = @(128, 0, 0)
                DarkMagenta = @(128, 0, 128)
                DarkYellow  = @(128, 128, 0)
                Gray        = @(192, 192, 192)
                DarkGray    = @(128, 128, 128)
                Blue        = @(0, 0, 255)
                Green       = @(0, 255, 0)
                Cyan        = @(0, 255, 255)
                Red         = @(255, 0, 0)
                Magenta     = @(255, 0, 255)
                Yellow      = @(255, 255, 0)
                White       = @(255, 255, 255)
            }

            $legacyColors = @{}
            foreach ($entry in $colors.GetEnumerator()) {
                $hex = [string]$entry.Value
                if ($hex -match '^#?([0-9a-fA-F]{6})$') {
                    $value = $Matches[1]
                    $red = [Convert]::ToInt32($value.Substring(0, 2), 16)
                    $green = [Convert]::ToInt32($value.Substring(2, 2), 16)
                    $blue = [Convert]::ToInt32($value.Substring(4, 2), 16)
                    $nearestName = 'White'
                    $nearestDistance = [double]::MaxValue

                    foreach ($candidate in $consolePalette.GetEnumerator()) {
                        $dr = $red - $candidate.Value[0]
                        $dg = $green - $candidate.Value[1]
                        $db = $blue - $candidate.Value[2]
                        $distance = ($dr * $dr) + ($dg * $dg) + ($db * $db)
                        if ($distance -lt $nearestDistance) {
                            $nearestDistance = $distance
                            $nearestName = $candidate.Key
                        }
                    }
                    $legacyColors[$entry.Key] = $nearestName
                }
                else {
                    $legacyColors[$entry.Key] = $entry.Value
                }
            }

            Set-PSReadLineOption -Colors $legacyColors
            Write-Warning 'This PSReadLine version does not accept Rufshift RGB values. A nearest 16-color console palette was applied instead.'
        }
    }
    catch {
        Write-Warning "Rufshift could not apply its PSReadLine colors: $($_.Exception.Message)"
    }
}

Invoke-RufshiftTheme
