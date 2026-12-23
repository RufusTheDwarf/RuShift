Describe 'Rufshift repository smoke checks' {
    It 'contains the PowerShell profile integration function' {
        $profile = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\src\PowerShell\Rufshift.Profile.ps1') -Raw
        $profile | Should -Match 'Set-RufshiftTheme'
        $profile | Should -Match 'Set-PSReadLineOption'
    }

    It 'contains all four Clink themes' {
        foreach ($name in @('ShiftRed', 'Obsidian', 'Ember', 'Abyss')) {
            Test-Path -LiteralPath (Join-Path $PSScriptRoot "..\themes\clink\$name.clinktheme") | Should -BeTrue
        }
    }

    It 'contains all four PowerShell theme files' {
        foreach ($name in @('ShiftRed', 'Obsidian', 'Ember', 'Abyss')) {
            Test-Path -LiteralPath (Join-Path $PSScriptRoot "..\themes\powershell\$name.json") | Should -BeTrue
        }
    }
}
