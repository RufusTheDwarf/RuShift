# Security Policy

## Supported versions

Security fixes are intended for the latest supported release. This project is currently an early `0.1.x` scaffold.

## Reporting a vulnerability

Do not publish exploit details, credentials, access tokens, or personal paths in a public issue. Use GitHub's private vulnerability reporting for this repository if it is enabled. Otherwise contact the repository owner through the contact method listed on the GitHub profile.

## Security design

- The installer is current-user scoped and does not request administrator elevation. WinGet or the Clink package may apply separate installer requirements.
- It does not change PowerShell execution policy.
- Clink is installed only after an explicit user confirmation through WinGet.
- The PSReadLine profile loader reads local JSON theme files and applies a color map.
- The bundled Clink Lua script registers static argument matchers; it does not spawn commands or access the network.
- Profile edits are made inside a marked block after a timestamped backup.
- The installer writes the current user's `CLINK_COLORTHEME` environment variable, Clink's `clink.colorize_input` preference, and the current user's CMD AutoRun registry value when CMD integration is selected.
- Uninstall restores environment, Clink settings, and registry settings only when current values still match the values Rufshift installed.
