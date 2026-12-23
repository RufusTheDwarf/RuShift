# Compatibility and limitations

## PowerShell

- Live syntax highlighting is provided by PSReadLine, not by the terminal emulator.
- The exact RGB appearance depends on the terminal host and PSReadLine version. If the installed module rejects RGB values, Rufshift maps each theme color to the nearest standard 16-color console value.
- If PSReadLine is not installed or cannot be imported, Rufshift cannot provide token highlighting in that PowerShell host. The shell remains usable.
- PowerShell 5.1 and PowerShell 7 may use different profile files. Rufshift targets the standard current-user all-host profile locations under Documents.

## CMD

- Stock CMD does not provide semantic live syntax highlighting for the editable input line.
- Rufshift uses Clink, which injects into CMD and supplies the line editor and input-coloring system.
- Clink classifies CMD built-ins, executable names, Doskey aliases, command separators, and redirections. Semantic colors for flags and arguments depend on an argument matcher being available.
- Rufshift adds matchers for selected developer tools only. Unknown commands and tools without matchers use Clink's default or unrecognized colors.
- Clink 1.7.0 or newer is required for `.clinktheme` files and 24-bit theme colors.
- CMD launched without Clink will not receive Rufshift's live input highlighting.

## Terminal output and host colors

PSReadLine and Clink color the command line as it is being edited. They do not globally rewrite output from arbitrary programs. Git, compilers, test runners, and game engines control their own output colors.

Windows Terminal is recommended. Legacy Console Host or programs that disable virtual terminal processing may display fewer colors or approximate RGB values.

## Installation edge cases

- Redirected Documents folders and unusual custom PowerShell profile paths may require manual profile integration.
- Clink's installation location may not be discoverable if it was installed to a custom directory that is not on PATH.
- The installer records and restores the standard current-user CMD AutoRun registry value conservatively. If another application changes the value after Rufshift installs, the uninstaller intentionally leaves it untouched.
- Clink remains installed after Rufshift is removed.
