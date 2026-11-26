@echo off
REM Double-click this file to run the combined flow.
REM .ps1 files open in Notepad on double-click, so this launcher runs it for real.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-proxy-stop.ps1"
