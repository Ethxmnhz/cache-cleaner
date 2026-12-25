# Release Guide — Cache Cleaner 1.0.0

Everything in this folder is ready to publish. Follow these steps once and the app is live.

## 0. What you need

- A GitHub account: <https://github.com/ethxmnhz>
- Git installed (it is on this PC)
- A GitHub repo named `cache-cleaner` (public)

## 1. Publish to GitHub (5 minutes)

```powershell
cd C:\Users\shaik\Tools\CacheCleaner

git init
git add .
git commit -m "Cache Cleaner 1.0.0 - initial public release"
git branch -M main
git remote add origin https://github.com/ethxmnhz/cache-cleaner.git
git push -u origin main
```

> Create the empty repository on GitHub first (no README, no .gitignore), then run the push above.
> If `gh` (GitHub CLI) is installed you can do it in one go:
> `gh repo create ethxmnhz/cache-cleaner --public --source . --push`

## 2. Create the v1.0.0 release

The release assets are already built in `release\`:

- `CacheCleaner.exe` (91 KB, icon + version metadata embedded)
- `CacheCleaner-1.0.0-win-x64.zip` (exe + icon + README + LICENSE + PRIVACY)
- `CacheCleaner.ico`

**Option A — GitHub CLI (fastest):**

```powershell
gh release create v1.0.0 release\CacheCleaner-1.0.0-win-x64.zip release\CacheCleaner.exe release\CacheCleaner.ico --title "Cache Cleaner 1.0.0" --notes "First public release. See CHANGELOG.md."
```

**Option B — website:** repo → *Releases* → *Draft a new release* → tag `v1.0.0` → title *Cache Cleaner 1.0.0* → drag the three files from `release\` → *Publish release*.

**Option C — automated:** push a tag (`git tag v1.0.0 && git push origin v1.0.0`). The included workflow `.github/workflows/release.yml` rebuilds the exe and creates the release on GitHub's runners.

After publishing, the zip URL will be:
`https://github.com/ethxmnhz/cache-cleaner/releases/download/v1.0.0/CacheCleaner-1.0.0-win-x64.zip`

## 3. Publish to winget (10 minutes + review)

The manifest is in `winget\manifests\m\MinhazShaikh\CacheCleaner\1.0.0\`. The installer manifest already contains the SHA-256 of the zip (printed by `build.ps1`). Double-check the hash matches the uploaded zip:

```powershell
(Get-FileHash release\CacheCleaner-1.0.0-win-x64.zip -Algorithm SHA256).Hash
```

Then submit to the community repo:

1. Fork <https://github.com/microsoft/winget-pkgs> (GitHub CLI: `gh repo fork microsoft/winget-pkgs --clone=false`).
2. Copy the folder `winget\manifests\m\MinhazShaikh\CacheCleaner` into your fork at `manifests\m\MinhazShaikh\CacheCleaner`.
3. Commit and open a pull request to `microsoft/winget-pkgs`.
4. The validation pipeline checks URL + SHA-256; a moderator merges it (usually 1–5 days).
5. Once merged: `winget install MinhazShaikh.CacheCleaner` works for everyone.

## 4. Optional — Microsoft Store

1. Create a Partner Center account (individual, $19 one-time): <https://partner.microsoft.com/dashboard>
2. Reserve the app name (e.g. *Cache Cleaner by Minhaz*).
3. Package `release\CacheCleaner.exe` as MSIX with the **MSIX Packaging Tool** (or a *Windows Application Packaging Project* in Visual Studio), using the identity values Partner Center gives you.
4. Sign the package with a code-signing certificate (Azure Trusted Signing ~$10/month is the easiest for individuals).
5. Upload the MSIX, fill the listing:
   - Category: **Utilities & tools**
   - Screenshots: use `docs\screenshot.png` (add 3–5 more at 1366×768 or larger)
   - Privacy policy: `PRIVACY.md` (host it as a page, e.g. GitHub Pages or the repo URL)
   - Support: `https://github.com/ethxmnhz/cache-cleaner/issues`
   - Pricing: Free (or paid — Microsoft keeps 12% with Store payments)
6. Submit for certification (typically 1–3 days).

## 5. Optional — Chocolatey / PowerShell Gallery

- **Chocolatey:** create a `cache-cleaner.nuspec` + `tools\chocolateyInstall.ps1` pointing at the GitHub zip URL + checksum, push to <https://push.chocolatey.org> for moderation.
- **PowerShell Gallery:** `Publish-Script -Path .\CacheCleaner.ps1 -NuGetApiKey <key>` — developers can then run `Install-Script CacheCleaner`.

## 6. After release — checklist

- [ ] GitHub release is public and the zip downloads
- [ ] `README.md` screenshot renders on the repo home page
- [ ] Test the exe on a clean Windows machine/VM (SmartScreen will warn until the exe is code-signed — this is expected for unsigned new apps)
- [ ] Star the repo, add topics: `windows`, `disk-cleanup`, `cache`, `powershell`, `winforms`, `utility`, `system-tools`
- [ ] Share on LinkedIn: <https://www.linkedin.com/in/minhazshaikh/>

## Version bumps

1. Change `$script:AppVersion` in `CacheCleaner.ps1`.
2. Run `.\build.ps1 -Version 1.0.1` (recompiles exe, zip, prints new SHA-256).
3. Copy `winget\manifests\m\MinhazShaikh\CacheCleaner\1.0.0` → `...\1.0.1`, update version + URL + SHA-256.
4. Tag `v1.0.1`, release, open winget PR.

## Costs & fees summary

| Channel | Cost | Fee |
|---|---|---|
| GitHub Releases | Free | — |
| winget | Free | — |
| PowerShell Gallery | Free | — |
| Chocolatey | Free | — |
| Microsoft Store | $19 one-time (individual) | 12% with Store payments |
| Code signing (optional but recommended) | Azure Trusted Signing ~$10/month, or OV/EV cert ~$150–300/year | — |
