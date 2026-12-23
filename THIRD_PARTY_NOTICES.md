# Third-Party Notices

Rufshift does not bundle the third-party tools listed below. Users install and run them separately. Their licenses remain separate from the MIT license covering original Rufshift code and assets.

## Clink

- Project: https://github.com/chrisant996/clink
- Documentation: https://chrisant996.github.io/clink/
- License: GNU General Public License v3.0 (GPL-3.0)
- Role: optional CMD line-editing, input-coloring, theme, and Lua extension host.
- Distribution: Rufshift does not include Clink binaries or Clink source code. The setup wizard may offer to install the official WinGet package only after user approval.

## PSReadLine

- Project: https://github.com/PowerShell/PSReadLine
- Documentation: https://learn.microsoft.com/powershell/module/psreadline/set-psreadlineoption
- License: BSD-2-Clause ([project license information](https://github.com/PowerShell/PSReadLine))
- Role: PowerShell interactive line editing and syntax-token coloring.
- Distribution: Rufshift does not bundle PSReadLine. It uses the module available in the user's PowerShell installation.

## Windows Terminal

- Project: https://github.com/microsoft/terminal
- Documentation: https://learn.microsoft.com/windows/terminal/
- Role: recommended terminal host. Rufshift provides optional color-scheme JSON examples, not Windows Terminal binaries or source code.

## Reference project

- Catppuccin-PowerShell: https://github.com/AlexIn-Tech/Catppuccin-PowerShell
- Role: project inspiration for distributing a cohesive terminal palette.
- No source code, fonts, or images from this project are included in Rufshift.

All Rufshift SVG artwork, theme palettes, scripts, documentation, and configuration authored in this repository are original project materials released under MIT unless a file states otherwise.

## Developer CLI names referenced by matchers

- [Rojo](https://github.com/rojo-rbx/rojo)
- [Wally](https://github.com/UpliftGames/wally)
- [Lune](https://github.com/lune-org/lune)

Rufshift does not bundle these tools or include their implementation code. Their names are referenced only to describe command matchers that color known subcommands and flags. Each tool remains governed by its own license and trademarks.
