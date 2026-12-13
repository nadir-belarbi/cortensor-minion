@echo off
setlocal
cd /d "%~dp0"

echo ============================================================================
echo   MinionTriage - Cortensor Hackathon #5 (OpenMinion 0.1 Python SDK Demo)
echo ============================================================================
echo.

if not exist ".venv\Scripts\minion-triage.exe" (
    echo [ERROR] Virtual environment not found at .venv\
    echo Run the following setup commands first:
    echo   python -m venv .venv
    echo   .venv\Scripts\python.exe -m pip install -r requirements.txt
    echo   .venv\Scripts\python.exe -m pip install -e . --no-deps
    pause
    exit /b 1
)

echo [1/4] Checking OpenMinion 0.1 SDK ^& configured providers...
".venv\Scripts\minion-triage.exe" doctor
echo.

echo [2/4] Listing bundled real-world bug report fixtures...
".venv\Scripts\minion-triage.exe" list-fixtures
echo.

set PROVIDER=%~1
if "%PROVIDER%"=="" set PROVIDER=auto

echo [3/4] Running MinionTriage (Policy DRY-RUN: ActionPolicy DENIES disk write)...
".venv\Scripts\minion-triage.exe" run fixtures\issues\issue_proration_zero_days.json ^
    --repo fixtures\sample-repo ^
    --output-dir output\demo-dry-run ^
    --timeout 240 ^
    --provider %PROVIDER%
if errorlevel 1 (
    echo [WARN] Run exited with error %errorlevel%.
    pause
    exit /b %errorlevel%
)
echo.

echo [4/4] Running MinionTriage (Policy APPROVED: allow_once persists pytest stub)...
".venv\Scripts\minion-triage.exe" run fixtures\issues\issue_proration_zero_days.json ^
    --repo fixtures\sample-repo ^
    --output-dir output\demo-approved ^
    --timeout 240 ^
    --provider %PROVIDER% ^
    --approve-write
if errorlevel 1 (
    echo [WARN] Approved run exited with error %errorlevel%.
    pause
    exit /b %errorlevel%
)

echo.
echo ============================================================================
echo   Demo complete! Inspect artifacts in:
echo     output\demo-approved\triage-issue-418.md
echo     output\demo-approved\telemetry-issue-418.json
echo     output\demo-approved\tests\test_repro_issue_418_proration.py
echo ============================================================================
pause
