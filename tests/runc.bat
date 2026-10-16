@echo off
rem Run only the corpus snippets (tests\c_*.pas).
setlocal
set /a ok=0, bad=0
for %%F in ("%~dp0c_*.pas") do call "%~dp0run.bat" %%~nF
