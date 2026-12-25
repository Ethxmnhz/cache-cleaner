#requires -Version 5.1
<#
.SYNOPSIS
    Build the Cache Cleaner release: compiles the exe, creates the release zip and prints its SHA-256.
.DESCRIPTION
    Requires the ps2exe module. If it is missing the script tries to install it for the current user.
    Bump $script:AppVersion in CacheCleaner.ps1 (and the -Version parameter here) when releasing.
.EXAMPLE
    .\build.ps1
#>
param(
    [string]$Version = '1.0.0'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$rel  = Join-Path $root 'release'
$stage = Join-Path $rel 'stage'
$zip  = Join-Path $rel "CacheCleaner-$Version-win-x64.zip"

if (-not (Get-Module -ListAvailable ps2exe)) {
    Write-Host 'ps2exe not found - installing for current user...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser -ErrorAction SilentlyContinue | Out-Null
    Install-Module ps2exe -Scope CurrentUser -Force -AllowClobber
}
Import-Module ps2exe

New-Item -ItemType Directory -Force -Path $rel | Out-Null
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }

Write-Host "Compiling CacheCleaner.exe ($Version)..."
Invoke-PS2EXE -inputFile (Join-Path $root 'CacheCleaner.ps1') `
    -outputFile (Join-Path $rel 'CacheCleaner.exe') `
    -iconFile (Join-Path $root 'CacheCleaner.ico') `
    -title 'Cache Cleaner' `
    -description 'Find and remove cache and temp files taking up space on C:' `
    -company 'Minhaz Shaikh' `
    -product 'Cache Cleaner' `
    -copyright 'Copyright (c) 2026 Minhaz Shaikh' `
    -version $Version -x64 -STA -noConsole -DPIAware -supportOS

Copy-Item (Join-Path $root 'CacheCleaner.ico') (Join-Path $rel 'CacheCleaner.ico') -Force

# Stage files for the zip
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item (Join-Path $rel 'CacheCleaner.exe') $stage
Copy-Item (Join-Path $rel 'CacheCleaner.ico') $stage
Copy-Item (Join-Path $root 'README.md') $stage
Copy-Item (Join-Path $root 'LICENSE') $stage
Copy-Item (Join-Path $root 'PRIVACY.md') $stage
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zip -CompressionLevel Optimal
Remove-Item $stage -Recurse -Force

$hash = (Get-FileHash $zip -Algorithm SHA256).Hash
Write-Host ''
Write-Host "Release zip : $zip"
Write-Host "SHA-256     : $hash"
Write-Host ''
Write-Host 'Next: upload the zip to a GitHub release, then update winget\manifests\...\installer.yaml with this SHA-256.'
