<div align="center">
  <img src="assets/banner.svg" alt="Rufshift - Less friction. More creation." width="100%">
  <br>
  <img src="https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=flat&logo=powershell&logoColor=white" alt="PowerShell 5.1+">
  <img src="https://img.shields.io/badge/CMD-Clink%201.7%2B-ED4148?style=flat&logo=windows-terminal&logoColor=white" alt="CMD with Clink 1.7 or newer">
  <img src="https://img.shields.io/badge/License-MIT-8CCF85?style=flat" alt="MIT License">
  <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11-78C8D0?style=flat&logo=windows&logoColor=white" alt="Windows">
</div>

# Rufshift

**Less friction. More creation.**

Rufshift is a small, modular Windows terminal theme and setup toolkit. It brings automatic syntax highlighting and a consistent color identity to the two command environments many Windows developers already use: PowerShell and Command Prompt (CMD).

Rufshift does not replace either shell. It configures the existing input-highlighting engines, installs its own original color palettes, and provides a guided setup wizard so users can choose PowerShell, CMD, or both.

> **Project status:** early development scaffold. The installer, theme assets, profile integration, Clink integration, and validation scripts are included. Windows end-to-end execution has not been performed in this build environment. Review the limitations and test on a non-critical Windows account before relying on it.

## What it does

- **PowerShell:** configures PSReadLine token colors so commands, parameters, strings, variables, operators, numbers, types, comments, and errors are easier to distinguish while typing.
- **CMD:** integrates with Clink to color command words, recognized executables, aliases, flags, arguments, separators, redirections, suggestions, and unknown commands where Clink has enough context. Clink's `clink.colorize_input` feature is enabled by default; users who have disabled it can turn it back on as documented below.
- **Setup Wizard:** select PowerShell only, CMD only, or both. Choose a theme and optionally install Clink through WinGet when CMD integration is selected and Clink is not already available.
- **Theme set:** Shift Red, Obsidian, Ember, and Abyss.
- **Safe profile handling:** backs up existing PowerShell profiles before adding a clearly marked Rufshift block. Existing profile content is not replaced.
- **Per-user installation:** uses `%LOCALAPPDATA%`; administrator rights are not required for the normal installation path.
- **Reversible integration:** the uninstaller removes only Rufshift's marked profile block and restores environment/autorun values when they still match what Rufshift installed.
- **Developer-oriented CMD parsing:** includes small Clink argument matchers for common tools such as Cargo, dotnet, CMake, npm, GitHub CLI, Godot, Rojo, Wally, and Lune.

## Repository identity

| Field | Value |
|---|---|
| Repository | `RufusTheDwarf/Rufshift` |
| Product name | Rufshift |
| Planned command | `rufshift` |
| Main language | PowerShell |
| License | MIT for original project code and assets |
| Main platform | Windows 10/11 |
| Shell integrations | PowerShell / PSReadLine and CMD / Clink |
| GitHub description | A customizable Windows terminal environment with automatic syntax highlighting for PowerShell and CMD, modular themes, and a guided setup wizard. Open source under the MIT license. |

The name Rufshift combines a subtle reference to Rufus with the idea of shifting workflows into a faster, more readable development environment. The name has not been legally cleared or trademark-searched exhaustively. The proposed repository description and 20 GitHub topics are collected in [REPOSITORY_METADATA.md](REPOSITORY_METADATA.md).

## Setup Wizard

Run the installer from an extracted release or repository directory:

```powershell
Unblock-File .\Install.ps1
.\Install.ps1
```

The wizard presents these installation choices:

| Choice | Result |
|---|---|
| PowerShell | Installs the Rufshift profile loader and PSReadLine palette |
| CMD | Requires Clink 1.7.0 or newer; configures its input-color theme and developer matchers |
| Both | Configures both integrations independently |

You can also preselect the shell and theme; the wizard still asks for final confirmation:

```powershell
.\Install.ps1 -Shell PowerShell -Theme ShiftRed
.\Install.ps1 -Shell CMD -Theme Obsidian
.\Install.ps1 -Shell Both -Theme Ember
```

### CMD dependency

Rufshift does not bundle Clink. If Clink is not detected, the wizard offers to install it with the official WinGet package:

```powershell
winget install --id chrisant996.Clink -e
```

The installer asks before starting WinGet. It does not silently download or install third-party software. Clink is an independent GPL-3.0 project and remains separately licensed; Rufshift's original code and themes remain MIT-licensed.

After Clink is available, Rufshift:

1. Copies its `.clinktheme` file and Lua matcher script into `%LOCALAPPDATA%\Rufshift`.
2. Registers the script directory with `clink installscripts`.
3. Sets the per-user `CLINK_COLORTHEME` variable to the selected theme.
4. Explicitly enables `clink.colorize_input` so live CMD input coloring is active even if it had previously been disabled. Its prior value is stored and restored on uninstall, unless it has changed since Rufshift was installed.
5. Enables Clink's CMD autorun so the CMD integration is loaded automatically in new sessions.

Clink enables input-line coloring by default. If it was manually disabled, re-enable it with:

```cmd
clink set clink.colorize_input true
```

### PowerShell dependency

Rufshift uses PSReadLine, the line editor used by PowerShell. It does not install modules from the PowerShell Gallery or change the execution policy. If PSReadLine is unavailable in a PowerShell installation, the profile loader prints a warning and leaves that shell otherwise usable. If an older PSReadLine build rejects RGB strings, Rufshift falls back to the nearest 16-color console palette.

## Visual identity assets

- `assets/rufshift-mark.svg`: scalable source mark.
- `assets/rufshift.png`: 1024 × 1024 PNG export for profile pages and documentation.
- `assets/rufshift.ico`: multi-resolution Windows icon with 16, 24, 32, 48, 64, 128, and 256 pixel sizes.
- `assets/banner.svg`: GitHub README banner.

The Windows Terminal color schemes in `windows-terminal/schemes.json` are optional. Copy a scheme object into the `schemes` array in Windows Terminal settings if you want the terminal background and general output palette to match. Rufshift does not edit that settings file automatically.

## Themes

| Theme | Character | Main colors |
|---|---|---|
| Shift Red | Default Rufshift identity | `#ED4148`, `#A31621`, `#101012`, `#E9E9ED` |
| Obsidian | Restrained charcoal and red | `#D75B65`, `#9C3944`, `#171719`, `#E4E1E5` |
| Ember | Warm, high-contrast orange | `#FF6B4A`, `#C43B32`, `#17100F`, `#F2E8DF` |
| Abyss | Cool blue with a red accent | `#E05B67`, `#235B8E`, `#0C1520`, `#DBE7F2` |

The PowerShell palettes are JSON data consumed by the profile loader. CMD palettes are native Clink `.clinktheme` files. Windows Terminal palette examples are supplied separately in `windows-terminal/` and are intentionally not injected into the user's `settings.json` automatically.

## PowerShell usage

After installation, close and reopen the PowerShell host. Syntax colors are applied while entering commands.

Use the function provided by the Rufshift profile to change themes in the current PowerShell session:

```powershell
Set-RufshiftTheme -Name Ember
Get-RufshiftTheme
```

Supported names are `ShiftRed`, `Obsidian`, `Ember`, and `Abyss`. The selected theme is saved under `%LOCALAPPDATA%\Rufshift\config.json` and also updates `CLINK_COLORTHEME` for future Clink/CMD sessions when CMD integration is present.

## CMD usage

Open a new CMD window after installation. Clink is injected automatically through its user-level autorun integration. Try:

```cmd
cargo build --release
dotnet test --configuration Release
git status --short
 gh pr list
```

Clink's built-in parsing colors CMD built-ins, recognized executables, aliases, separators, and redirections. Rufshift's matchers add context for a selected group of developer tools, so flags and known subcommands can receive their own colors and completions.

## What is and is not highlighted

Syntax highlighting is not identical in both shells:

- PowerShell has a structured parser. PSReadLine can color token categories such as commands, parameters, strings, variables, operators, and comments as the user types.
- CMD has simpler parsing. Clink classifies commands and applies context-sensitive colors. Flags and positional arguments receive semantic colors when a matching Clink argument parser is available. For commands without a matcher, many arguments remain the default input color.
- Rufshift does not recolor arbitrary output printed by every program. Programs control their own output, and some tools use ANSI colors or their own configuration.
- CMD without Clink cannot provide the same live input-line highlighting. The standard CMD `color` command changes console foreground/background colors; it is not a syntax highlighter.

See [compatibility and limitations](docs/LIMITATIONS.md) for the shell-specific boundaries and known installation edge cases.

## Installation behavior and safety

- No administrator elevation is requested by Rufshift.
- The installer changes only the current user's PowerShell profile files, Clink script registration, user environment variable, and CMD AutoRun registry value when CMD integration is selected.
- Before editing a PowerShell profile, it creates a timestamped backup under `%LOCALAPPDATA%\Rufshift\Backups`.
- The inserted profile block has explicit start/end markers. Re-running the installer replaces that block instead of duplicating it.
- Clink's `CLINK_COLORTHEME` user environment variable and `clink.colorize_input` setting are backed up in the installation state file.
- The CMD autorun registry value is recorded before and after Rufshift installs it. During uninstall, it is restored only if it has not been changed since installation.
- Uninstall removes only the Rufshift block from PowerShell profiles. It does not restore an entire old profile over changes made after installation.
- Clink itself is not uninstalled by Rufshift, including when Rufshift offered to install it. This avoids removing a tool that may be used by other configurations.

## Requirements

| Component | Requirement |
|---|---|
| OS | Windows 10 or Windows 11 |
| Installer | Windows PowerShell 5.1 or PowerShell 7+ |
| PowerShell highlighting | PSReadLine available in that host |
| CMD highlighting | Clink 1.7.0 or newer |
| Optional Clink installation | WinGet available and user approval |
| Terminal host | Windows Terminal recommended; legacy Console Host may have reduced color support |

The Rufshift installer itself runs in the current user context and does not request elevation. WinGet or the Clink package installer may apply its own installation requirements.

## Repository layout

```text
Rufshift/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   └── bug_report.yml
│   ├── workflows/
│   │   └── ci.yml
│   └── pull_request_template.md
├── assets/
│   ├── banner.svg
│   ├── rufshift-mark.svg
│   ├── rufshift.ico
│   └── rufshift.png
├── docs/
│   ├── ARCHITECTURE.md
│   ├── COMMAND_MATCHERS.md
│   ├── INSTALLATION.md
│   └── LIMITATIONS.md
├── src/
│   ├── Clink/
│   │   └── scripts/
│   │       └── rufshift.lua
│   └── PowerShell/
│       └── Rufshift.Profile.ps1
├── tests/
│   └── Smoke.Tests.ps1
├── themes/
│   ├── clink/
│   │   ├── Abyss.clinktheme
│   │   ├── Ember.clinktheme
│   │   ├── Obsidian.clinktheme
│   │   └── ShiftRed.clinktheme
│   └── powershell/
│       ├── Abyss.json
│       ├── Ember.json
│       ├── Obsidian.json
│       └── ShiftRed.json
├── windows-terminal/
│   └── schemes.json
├── .editorconfig
├── .gitattributes
├── .gitignore
├── CHANGELOG.md
├── CHECKSUMS.sha256
├── CONTRIBUTING.md
├── Install.ps1
├── LICENSE
├── README.md
├── REPOSITORY_METADATA.md
├── SECURITY.md
├── Test.ps1
├── THIRD_PARTY_NOTICES.md
└── Uninstall.ps1
```

## Development and validation

Run the local smoke checks from the repository root:

```powershell
.\Test.ps1
```

The smoke checks validate theme JSON, required color keys, Clink theme structure, repository metadata, and profile integration markers. They do not install anything. The small Pester suite in `tests/Smoke.Tests.ps1` can be run separately:

```powershell
Install-Module Pester -MinimumVersion 5.0.0 -Scope CurrentUser
Invoke-Pester -Path .\tests
```

For static analysis, install PSScriptAnalyzer and run:

```powershell
Install-Module PSScriptAnalyzer -Scope CurrentUser
Invoke-ScriptAnalyzer -Path .\Install.ps1, .\Uninstall.ps1, .\Test.ps1, .\src\PowerShell\Rufshift.Profile.ps1 -Severity Error
```

The GitHub Actions workflow runs smoke checks and static analysis on Windows. A release should also be manually tested with: PowerShell 5.1, PowerShell 7, CMD with Clink, CMD without Clink, Windows Terminal, and the legacy Console Host where relevant.

## Configuration and extension points

- Add a PowerShell theme by creating a JSON file in `themes/powershell/` with a `name` and a `PowerShell` color map, then add its name to the supported theme list in the installer and profile loader.
- Add a CMD theme by creating a `.clinktheme` file in `themes/clink/` and adding it to the same supported theme list.
- Add a CMD command matcher in `src/Clink/scripts/rufshift.lua`. Keep matchers conservative: only add flags and subcommands that are actually supported by the target command. See [COMMAND_MATCHERS.md](docs/COMMAND_MATCHERS.md) for the current list and reference links.
- Do not copy Clink or PSReadLine implementation code into this repository. Integrate the installed tools through their supported interfaces.
- Do not overwrite a user's Windows Terminal `settings.json`. The supplied palette file is a copy/paste reference.

## Security

Rufshift runs local PowerShell profile code and a Clink Lua script. Review both before installation. The profile loader only reads local theme JSON and configures PSReadLine. The Lua script only registers static argument matchers; it does not execute subprocesses or access the network. The installer contacts WinGet only after the user explicitly approves optional Clink installation.

Report vulnerabilities through the process in [SECURITY.md](SECURITY.md). Do not include credentials, tokens, or private paths in public issue reports.

## License

Original Rufshift code, configuration, and visual assets are released under the [MIT License](LICENSE). Third-party components are not relicensed by Rufshift. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Acknowledgments

- [Catppuccin-PowerShell](https://github.com/AlexIn-Tech/Catppuccin-PowerShell) for serving as a reference for the idea of distributing a cohesive terminal theme. No code, fonts, or visual assets from that repository are included here.
- [PSReadLine](https://github.com/PowerShell/PSReadLine) and the [Microsoft PSReadLine documentation](https://learn.microsoft.com/powershell/module/psreadline/set-psreadlineoption) for PowerShell command-line token coloring.
- [Clink](https://github.com/chrisant996/clink) and its [documentation](https://chrisant996.github.io/clink/) for CMD line editing, context-sensitive input coloring, and color-theme integration.
- [Microsoft Windows Terminal documentation](https://learn.microsoft.com/windows/terminal/customize-settings/color-schemes) for terminal color-scheme configuration.
- [Rojo](https://github.com/rojo-rbx/rojo), [Wally](https://github.com/UpliftGames/wally), and [Lune](https://github.com/lune-org/lune) for publicly documented Roblox development CLI workflows referenced by the optional CMD matchers.

<div align="center">
  <img src="assets/rufshift-mark.svg" alt="Rufshift mark" width="46">
  <br>
  <sub>Build faster. Read commands clearly. Create more.</sub>
</div>
