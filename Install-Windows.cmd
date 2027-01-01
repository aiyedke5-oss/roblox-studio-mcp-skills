@echo off
setlocal
title Roblox Studio Skills
echo Roblox Studio Skills - VFX, GUI Design and 3D Modeling
echo Install or update all three skills for this Windows account.
echo Existing managed copies are backed up. Local edits are protected.
echo.
echo   1  Codex
echo   2  Claude Code
echo   3  Both
echo   Q  Quit
echo.
choice /C 123Q /N /M "Choose 1, 2, 3 or Q: "
if errorlevel 4 exit /b 0
if not errorlevel 1 exit /b 1
if errorlevel 3 (
    set "target=both"
) else if errorlevel 2 (
    set "target=claude"
) else (
    set "target=codex"
)
if not exist "%~dp0scripts\install.py" (
    echo Extract the whole ZIP before opening this file.
    goto failed
)
where py.exe >nul 2>&1
if errorlevel 1 (
    python -I -B "%~dp0scripts\install.py" update --client %target%
) else (
    py -3 -I -B "%~dp0scripts\install.py" update --client %target%
)
if errorlevel 1 goto failed
echo Ready. Restart the selected client and open its skills list.
pause
exit /b 0
:failed
echo Setup stopped. Check the message above. Python 3.12 or newer is required.
pause
exit /b 1
