@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tu-dong-commit.ps1" -Install
if errorlevel 1 pause
