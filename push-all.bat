@echo off
setlocal ENABLEDELAYEDEXPANSION
cd /d "%CD%"
 
REM ----------------------------------

REM Collect commit messages

REM Usage:

REM   push-all.bat "msg1" -m "msg2" -m "msg3"

REM ----------------------------------
 
set COMMIT_ARGS=
 
:parse

if "%~1"=="" goto done
 
if "%~1"=="-m" (

    shift

    if "%~1"=="" (

        echo ❌ -m requires a message

        exit /b 1

    )

    set COMMIT_ARGS=!COMMIT_ARGS! -m "%~1"

) else (

    REM first message (no -m needed)

    set COMMIT_ARGS=-m "%~1"

)
 
shift

goto parse
 
:done
 
if "%COMMIT_ARGS%"=="" (

    echo ❌ Commit message required

    echo Usage: push-all.bat "msg1" -m "msg2"

    exit /b 1

)
 
REM ----------------------------------

REM Ensure git repo

REM ----------------------------------

git rev-parse --is-inside-work-tree > nul 2>&1

if errorlevel 1 (

    echo ❌ Not a git repository

    exit /b 1

)
 
REM ----------------------------------

REM Detect current branch

REM ----------------------------------

for /f %%b in ('git branch --show-current') do set BRANCH=%%b
 
if "%BRANCH%"=="" (

    echo ❌ Could not detect current branch

    exit /b 1

)
 
echo ==================================

echo 🚀 Repo: %CD%

echo 🌿 Branch: %BRANCH%

echo ==================================
 
REM ----------------------------------

REM Check for changes

REM ----------------------------------

set DIRTY=

for /f %%i in ('git status --porcelain') do set DIRTY=1
 
if not defined DIRTY (

    echo ⚠️  No changes to commit. Skipping push.

    exit /b 0

)
 
REM ----------------------------------

REM Commit & push

REM ----------------------------------

git add .

git commit %COMMIT_ARGS%

git push origin %BRANCH%
 
echo.

echo ✅ Push completed successfully!

exit /b 0