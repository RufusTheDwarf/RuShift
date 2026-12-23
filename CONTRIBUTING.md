# Contributing

Contributions are welcome. Keep changes focused, documented, and compatible with the project's current support scope.

## Before opening a pull request

1. Explain the problem or use case.
2. Keep original code and assets under the MIT license.
3. Do not copy third-party implementation code or themes without checking their license and preserving required notices.
4. Keep installation changes reversible and current-user scoped whenever possible.
5. Update the README, changelog, documentation, and smoke checks when behavior changes.
6. Run `./Test.ps1` on Windows PowerShell 5.1 or PowerShell 7 where applicable.
7. Run the Pester suite with `Invoke-Pester -Path ./tests`.
8. Run PSScriptAnalyzer against changed PowerShell files.

## Adding a theme

A theme should have matching files in `themes/powershell/` and `themes/clink/`. Keep semantic categories consistent between shells. Use sufficient contrast on dark backgrounds and avoid relying on color alone to convey errors.

Add the new theme name to the validated selections in `Install.ps1` and `Rufshift.Profile.ps1`, extend `Test.ps1`, and add a Windows Terminal scheme if the palette includes a complete 16-color mapping.

## Adding a CMD matcher

Clink uses Lua 5.2. Matchers should only describe flags, subcommands, and argument shapes that exist in the target tool. Do not run external processes or network requests from the matcher script. Avoid overly broad matchers that conflict with Clink's built-in parsers.

## Style

- PowerShell: approved verbs, clear parameter names, `-LiteralPath` for filesystem operations, and explicit error handling.
- Lua: small static matchers with comments and no side effects.
- JSON: valid UTF-8 JSON with two-space indentation.
- Documentation: state compatibility limits instead of promising behavior that has not been tested.
