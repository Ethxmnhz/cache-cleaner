# Changelog

All notable changes to Cache Cleaner are documented in this file.

## [1.0.0] - 2026-12-25

First public release.

### Added
- Native Windows GUI (PowerShell + WinForms, high-DPI aware) with grouped, sortable-by-size list of cache and temp locations.
- 20 built-in scan targets across System & temp, Developer caches, Browser caches, App caches and Review-first groups.
- Safety tags (`Safe`, `Admin`, `Review`) with `Safe` items pre-selected; `Admin` items become `Safe` when running elevated.
- **Select safe**, **Clear**, **Rescan**, **Run as admin**, **Add folder**, **About**, **Export CSV** and **Clean selected** actions.
- Live C: free-space card with usage bar, refreshed after every clean.
- Custom folders (with guards against drive roots and system/profile roots); right-click to remove.
- Row tooltips showing the exact paths that will be cleaned.
- CSV scan report export.
- Settings persistence (`%APPDATA%\CacheCleaner\settings.json`) for window size and custom folders.
- Cleanup history log (`%APPDATA%\CacheCleaner\history.log`).
- Headless automation: `-AutoClean` (clean all Safe items) and `-DryRun` (preview).
- Compiled, icon-embedded single-file `CacheCleaner.exe` with version metadata (ps2exe build script).
- Author credit and links (Minhaz Shaikh — LinkedIn, GitHub) in the About dialog and footer.
- Documentation: README, MIT LICENSE, PRIVACY.md, RELEASE-GUIDE.md, winget manifest templates, GitHub release workflow.
