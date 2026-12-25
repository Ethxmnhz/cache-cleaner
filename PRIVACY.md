# Privacy Policy — Cache Cleaner

**Last updated: 25 December 2026**

Cache Cleaner is made by Minhaz Shaikh ("the author"). This policy explains what the app does with your data. The short version: **nothing leaves your computer.**

## What the app accesses

To measure and clean cache and temporary files, Cache Cleaner reads folder sizes and file names inside the locations listed in the app (temp folders, browser cache folders, package-manager caches, logs, and any custom folders you add). This happens entirely on your device.

## What the app stores on your device

Cache Cleaner stores two small files in `%APPDATA%\CacheCleaner\`:

| File | Contents | Purpose |
|---|---|---|
| `settings.json` | Window size, list of custom folders you added | Remember your preferences |
| `history.log` | Date/time, amount freed, number of files skipped, number of locations cleaned | Show you what was cleaned |

The app does not store file contents, browsing data, passwords, or any personal information.

## What the app sends over the network

**Nothing.** Cache Cleaner has no network code, no telemetry, no analytics, no crash reporting, and no update checks. It runs fully offline.

## What the app deletes

Only when you press **Clean selected** and confirm:

- The **contents** of the cache/temp folders you selected.
- Browser cleaning deletes only cache subfolders (`Cache`, `Code Cache`, `GPUCache`, `Service Worker` caches). It never touches saved passwords (`Login Data`), cookies, history, bookmarks or profiles.
- Files that are in use are skipped.
- The app refuses to add entire drives or system/profile root folders as custom folders.

## Third parties

Cache Cleaner contains no third-party SDKs, trackers, ads or bundled software. The author does not receive any data about you or your use of the app.

## Links

The About dialog and footer contain links to the author's LinkedIn and GitHub pages. These open in your default browser only when you click them; the app itself makes no network requests.

## Children

The app does not collect any personal data from anyone, including children.

## Changes

Any changes to this policy will be published in this file in the project repository.

## Contact

Minhaz Shaikh — <https://www.linkedin.com/in/minhazshaikh/> · <https://github.com/ethxmnhz>
