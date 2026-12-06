@echo off
rem Test runner: tests\run.bat [name-filter]
rem   <name>.pas + <name>.tok  -> compare "pc.bat -tokens" output
rem   <name>.pas + <name>.out  -> compile, run (stdin from <name>.in if present), compare output
setlocal DisableDelayedExpansion
set "T=%~dp0"
set "PC=%~dp0..\pc.bat"
set "FC=%SystemRoot%\System32\fc.exe"
set "WORK=%TEMP%\pc_tests"
if not exist "%WORK%" md "%WORK%"
set "FILTER=%~1"
set /a pass=0, fail=0
for %%F in ("%T%*.pas") do call :one "%%~nF"
echo.
echo passed %pass%, failed %fail%
if %fail% GTR 0 exit /b 1
exit /b 0

:one
set "N=%~1"
if defined FILTER if /i not "%N%"=="%FILTER%" exit /b 0
if exist "%T%%N%.tok" (
  call "%PC%" -tokens "%T%%N%.pas" > "%WORK%\%N%.tok.txt" 2>&1
  "%FC%" "%T%%N%.tok" "%WORK%\%N%.tok.txt" > "%WORK%\%N%.diff" 2>&1
  call :verdict "%N% (tokens)"
)
if exist "%T%%N%.out" (
  pushd "%T%"
  cmd /d /c ""%PC%" "%T%%N%.pas" "%WORK%\%N%.bat"" > "%WORK%\%N%.out.txt" 2>&1
  if not errorlevel 1 (
    if exist "%T%%N%.in" (
      cmd /d /c ""%WORK%\%N%.bat"" < "%T%%N%.in" > "%WORK%\%N%.out.txt" 2>&1
    ) else (
      cmd /d /c ""%WORK%\%N%.bat"" < nul > "%WORK%\%N%.out.txt" 2>&1
    )
  )
  popd
  "%FC%" "%T%%N%.out" "%WORK%\%N%.out.txt" > "%WORK%\%N%.diff" 2>&1
  call :verdict "%N%"
)
exit /b 0

:verdict
if errorlevel 1 goto :verdict_fail
set /a pass+=1
echo ok   %~1
exit /b 0
:verdict_fail
set /a fail+=1
echo FAIL %~1   see %WORK%\%N%.diff
exit /b 0
