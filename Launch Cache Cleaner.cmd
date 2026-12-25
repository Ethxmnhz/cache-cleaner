@echo off
if exist "%~dp0release\CacheCleaner.exe" ( start "" "%~dp0release\CacheCleaner.exe" ) else ( start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0CacheCleaner.ps1" )

