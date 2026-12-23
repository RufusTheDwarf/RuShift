# Installation and removal

## Install

Use Windows PowerShell 5.1 or PowerShell 7+ from an ordinary user account. Extract the repository or release ZIP, open a terminal in the extracted directory, then run:

```powershell
Unblock-File .\Install.ps1
.\Install.ps1
```

The wizard asks which shell(s) to configure and which palette to install. It does not change execution policy.

To preselect the shell and theme (the wizard still asks for final confirmation):

```powershell
.\Install.ps1 -Shell PowerShell -Theme ShiftRed
```

Valid shell values: `PowerShell`, `CMD`, `Both`.

Valid themes: `ShiftRed`, `Obsidian`, `Ember`, `Abyss`.

## CMD and Clink

CMD highlighting requires Clink 1.7.0 or newer. If it is missing, the wizard offers the official WinGet package. Approval is required. If WinGet is not available or installation fails, CMD integration is skipped and the PowerShell integration (if selected) can still be installed.

Clink's `clink.colorize_input` option is explicitly set to `true` during CMD setup so live input coloring is active. Its previous value is recorded and is restored by the uninstaller only if it has not been changed in the meantime.

## Switch theme

In a PowerShell session where Rufshift is installed:

```powershell
Set-RufshiftTheme -Name Abyss
Get-RufshiftTheme
```

For CMD, the `CLINK_COLORTHEME` user variable points to the selected theme. Change the value with the PowerShell function above, then open a new CMD session.

## Uninstall

Run:

```powershell
.\Uninstall.ps1
```

The uninstaller removes Rufshift's managed block from PowerShell profiles, unregisters its Clink script path, restores the previous theme environment variable and input-coloring setting when they have not been changed since installation, and restores CMD AutoRun if nobody changed it after Rufshift installation. It does not uninstall Clink.

PowerShell profile backups remain under `%LOCALAPPDATA%\Rufshift\Backups` for manual recovery.

## Manual recovery

If you prefer not to run the uninstaller, remove the block between these exact markers from each configured PowerShell profile:

```powershell
# >>> Rufshift managed block >>>
# (dot-source line)
# <<< Rufshift managed block <<<
```

To restore the previous Clink theme variable manually, open Windows Environment Variables and restore the former `CLINK_COLORTHEME` value. To remove only Rufshift's CMD autorun integration, use the Clink command `clink autorun uninstall` only if you are certain no other setup relies on that Clink autorun entry.
