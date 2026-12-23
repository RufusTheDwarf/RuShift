# Architecture

## Design goal

Rufshift is a configuration layer around existing Windows shell input editors. It does not implement a shell parser, a terminal emulator, or a replacement command interpreter.

## Components

```mermaid
flowchart TD
    W[Install.ps1 setup wizard] --> S{Shell selection}
    S -->|PowerShell| P[PowerShell profile block]
    S -->|CMD| C[Clink integration]
    S -->|Both| P
    S -->|Both| C
    P --> R[PSReadLine]
    R --> PT[PowerShell theme JSON]
    C --> CL[Clink loader]
    CL --> CT[Clink .clinktheme]
    CL --> LUA[Rufshift Lua matchers]
    U[Uninstall.ps1] --> P
    U --> C
```

## PowerShell flow

1. The installer copies the profile loader and theme JSON files to `%LOCALAPPDATA%\Rufshift`.
2. It backs up each target PowerShell profile.
3. It inserts or refreshes a small marked dot-source block.
4. The profile loader reads `config.json`, finds the selected theme, and calls `Set-PSReadLineOption -Colors` when available. If RGB strings are rejected by an older PSReadLine build, it retries using nearest standard console colors.
5. `Set-RufshiftTheme` updates the config and applies the selected palette to the active session.

## CMD flow

1. Clink must be installed separately. The wizard can offer the official WinGet package after confirmation.
2. Rufshift copies `.clinktheme` files and a Lua matcher script into `%LOCALAPPDATA%\Rufshift\Clink`.
3. It registers the matcher folder with `clink installscripts`.
4. It sets the user `CLINK_COLORTHEME` environment variable to the selected `.clinktheme` path.
5. It explicitly enables `clink.colorize_input` and records the prior value.
6. It requests Clink autorun for the current Windows user so new CMD sessions load Clink.

Clink performs input coloring. Rufshift supplies colors and additional static argument metadata for selected developer tools.

## State and rollback

`state.json` records installed profile targets, backup paths, the previous Clink theme environment variable, the Clink script path, the `clink.colorize_input` setting before/after installation, and the CMD autorun value before/after installation. The uninstaller removes the Rufshift profile marker block rather than overwriting a whole profile. It restores the CMD autorun registry value only if it still matches the post-install value recorded by Rufshift.

## Extension boundaries

Theme definitions are data files. The PSReadLine loader and Clink Lua matchers are intentionally small. Future modules such as Git status prompts, workspace profiles, or game engine detection should remain optional and should not be loaded in the minimal theme path.
