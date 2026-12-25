# Cache Cleaner

**Find and remove the cache and temp files that are quietly eating your C: drive.**

[![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0E7C66)](https://github.com/ethxmnhz/cache-cleaner/releases)
[![Version](https://img.shields.io/github/v/release/ethxmnhz/cache-cleaner?color=0E7C66&label=version)](https://github.com/ethxmnhz/cache-cleaner/releases)
[![License](https://img.shields.io/badge/license-MIT-0E7C66)](LICENSE)
[![Made by Minhaz Shaikh](https://img.shields.io/badge/made%20by-Minhaz%20Shaikh-0E7C66)](https://www.linkedin.com/in/minhazshaikh/)

A lightweight, native Windows utility (PowerShell + WinForms, ~90 KB) that scans 20 common cache, temp and log locations on C:, shows exactly how much space each one uses, and removes **only what you choose**. No installers, no telemetry, no accounts, no "PC optimizer" nonsense.

![Cache Cleaner screenshot](docs/screenshot.png)

![About dialog](docs/about.png)

**Made by [Minhaz Shaikh](https://www.linkedin.com/in/minhazshaikh/) · [LinkedIn](https://www.linkedin.com/in/minhazshaikh/) · [GitHub](https://github.com/ethxmnhz)**

---

## Highlights

- **See what's really taking space** — each location shows its size, a plain-English description and a safety tag.
- **Safety tags**
  - `Safe` — regenerable caches (pre-selected): browser caches, temp files, package-manager caches, shader caches, crash dumps, Recycle Bin, logs.
  - `Admin` — needs elevation (Windows Temp, Windows Update cache). Becomes `Safe` automatically when you run as administrator.
  - `Review` — think first (Playwright browsers, OpenCode temp, Explorer thumbnail cache, your own custom folders).
- **Your logins stay put** — browser cleaning touches only cache folders (`Cache`, `Code Cache`, `GPUCache`, `Service Worker` caches). Saved passwords, cookies, history and profiles are never touched.
- **Project-safe temp cleaning** — the user temp cleaner skips `%LOCALAPPDATA%\Temp\opencode` so in-progress work assets are protected.
- **Files in use are skipped automatically** — locked files never abort a cleanup; they are counted and reported.
- **Before / after free space** — live C: free-space card with a usage bar, refreshed after every clean.
- **Custom folders** — add any folder you want to track; right-click its row to remove it again. Drive roots and system/profile roots are refused.
- **Export CSV** — save the full scan report (name, category, safety, size, selection, paths).
- **Tooltips** — hover any row to see the exact paths that will be cleaned.
- **Settings remembered** — window size and custom folders are stored in `%APPDATA%\CacheCleaner\settings.json`.
- **History log** — every cleanup is appended to `%APPDATA%\CacheCleaner\history.log`.
- **CLI / Task Scheduler mode** — `-AutoClean` cleans all `Safe` items headlessly; add `-DryRun` to preview.
- **High-DPI aware, keyboard-friendly, single self-contained exe.**

## Scan targets

| Group | Locations |
|---|---|
| System & temp | User temp (`%LOCALAPPDATA%\Temp`, skips `opencode`), Recycle Bin, Crash dumps, DirectX shader cache, NVIDIA shader cache, Explorer thumbnail cache, Windows temp *(admin)*, Windows Update download cache *(admin)* |
| Developer caches | npm, pip, Gradle, Go build cache, NuGet, VS Code caches/logs, Unity Hub download cache, Codex runtimes, Docker Desktop logs, Yarn, pnpm, Playwright browsers *(review)* |
| Browser caches | Google Chrome, Microsoft Edge, Brave, Firefox (cache folders only — all profiles) |
| App caches | Discord, Slack, Spotify, Postman |
| Custom folders | Any folder you add |
| Review first | OpenCode temp (project assets) |

Only locations that exist on your machine are shown.

## Download & run

### Option A — release exe (recommended)

1. Download `CacheCleaner-1.0.0-win-x64.zip` from [Releases](https://github.com/ethxmnhz/cache-cleaner/releases).
2. Extract and run `CacheCleaner.exe`.
3. Optionally right-click → *Run as administrator* to unlock the two `Admin` items.

### Option B — run the script directly

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\CacheCleaner.ps1
```

### Option C — winget (after manifest is accepted)

```powershell
winget install MinhazShaikh.CacheCleaner
```

## How to use

1. **Launch** — the app scans automatically (20 locations, ~2–5 seconds).
2. **Pick items** — click a row to toggle it, or press **Select safe** to tick every `Safe` item.
3. **Clean** — the green button shows what you're about to remove (e.g. `Clean selected - 7.0 GB`). Confirm, and locked files are skipped automatically.
4. **Check the result** — a summary shows how much was freed and how many files were skipped; the free-space card updates.
5. **Export** — save the current scan as CSV any time.

### Toolbar

| Button | What it does |
|---|---|
| **Select safe** | Ticks every `Safe` item, unticks the rest |
| **Clear** | Unticks everything |
| **Rescan** | Re-measures all locations |
| **Add folder** | Adds a custom folder to the list (`Review`, unticked) |
| **Run as admin** | Relaunches elevated so `Admin` items become cleanable |
| **About** | Version, author links, license |
| **Export CSV** | Saves the scan report |
| **Clean selected** | Confirms, deletes, rescans, reports |

## Command line

```powershell
# Preview what a scheduled clean would remove (deletes nothing)
powershell -NoProfile -ExecutionPolicy Bypass -File .\CacheCleaner.ps1 -AutoClean -DryRun

# Clean all Safe items headlessly (skips anything needing admin unless elevated)
powershell -NoProfile -ExecutionPolicy Bypass -File .\CacheCleaner.ps1 -AutoClean
```

- When run as the compiled `CacheCleaner.exe`, `-AutoClean` output goes to `%APPDATA%\CacheCleaner\autoclean.log` and history to `history.log`.
- Example Task Scheduler action: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Tools\CacheCleaner\CacheCleaner.ps1" -AutoClean` weekly.

## Safety & privacy

- 100% offline. No network calls, no telemetry, no analytics, no update pings.
- Never touches saved passwords, cookies, browser profiles, documents or personal files.
- Only deletes the **contents** of the listed cache/temp folders (the folders themselves stay).
- Refuses to add drive roots or system/profile root folders as custom folders.
- Files that are open/locked are skipped and counted.
- See [PRIVACY.md](PRIVACY.md).

## Build from source

```powershell
# requires the ps2exe module (Install-Module ps2exe -Scope CurrentUser)
.\build.ps1
```

`build.ps1` compiles `CacheCleaner.ps1` into `release\CacheCleaner.exe`, embeds the icon and version metadata, and creates the release zip with SHA-256.

## Project layout

```
CacheCleaner.ps1        main application (PowerShell + WinForms, C# helpers)
CacheCleaner.ico        app icon (also embedded in the script as base64)
build.ps1               build script (ps2exe -> release exe + zip + sha256)
release\                compiled CacheCleaner.exe + ico
docs\screenshot.png     app screenshot
winget\                 Windows Package Manager manifests
.github\workflows\      CI release workflow template
README.md  LICENSE  PRIVACY.md  CHANGELOG.md  RELEASE-GUIDE.md
```

## License

[MIT](LICENSE) © 2026 Minhaz Shaikh

## Author

**Minhaz Shaikh**
- LinkedIn: <https://www.linkedin.com/in/minhazshaikh/>
- GitHub: <https://github.com/ethxmnhz>
