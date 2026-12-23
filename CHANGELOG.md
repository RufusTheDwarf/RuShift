# Changelog

All notable changes to Rufshift are documented here.

## [0.1.0] - 2026-12-23

### Added

- Initial PowerShell profile integration using PSReadLine token colors, with an RGB-to-console-color fallback for older module builds.
- Initial CMD integration using Clink color themes, explicit input-coloring activation, and developer argument matchers for general and Roblox-focused CLI tools.
- Interactive shell selection for PowerShell, CMD, or both.
- Four original palettes: Shift Red, Obsidian, Ember, and Abyss.
- Per-user installation, PowerShell profile backups, and a reversible uninstaller.
- Windows Terminal color-scheme reference file.
- Repository smoke checks, Pester tests, and Windows CI workflow.

### Limitations

- Windows end-to-end tests have not yet been run in this build environment.
- Clink is an optional external dependency and is not bundled.
- The planned `rufshift` management CLI is not part of this initial scaffold; installation and removal use PowerShell scripts.
