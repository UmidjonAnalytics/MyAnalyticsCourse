@echo off
rem Starts the Data Expert click logger. Close this window (or press Q in it) to stop.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0click-logger.ps1"
pause
