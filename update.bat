@echo off
setlocal
set "SCRIPT=%~dp0tools\windows\install.ps1"
pushd "%TEMP%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Update %*
set "RESULT=%ERRORLEVEL%"
popd
echo.
pause
exit /b %RESULT%
