@echo off
setlocal enabledelayedexpansion

set "EXTENSION_NAME=6ure Extension Base"
set "EXTENSION_ID=com.sixure.aftereffects.base"
set "CEP_PATH=%APPDATA%\Adobe\CEP\extensions"
set "SRC=%~dp0"
set "DEST=!CEP_PATH!\!EXTENSION_ID!"

echo Installing !EXTENSION_NAME! CEP extension...
echo Source: %SRC%
echo Dest:   !DEST!
echo.

if not exist "!CEP_PATH!" (
    mkdir "!CEP_PATH!"
)

if not exist "!CEP_PATH!" (
    echo Error: CEP extensions folder could not be created at !CEP_PATH!
    pause
    exit /b 1
)

if exist "!DEST!" (
    rmdir /S /Q "!DEST!"
)

mkdir "!DEST!"

echo Copying files...
robocopy "%SRC%" "!DEST!" /E /XD ".git" "node_modules" "dist" "scripts" /XF "install-win.bat" "install-mac.sh" ".debug" ".gitignore" "package.json" >nul
set "COPY_CODE=%ERRORLEVEL%"

if !COPY_CODE! LEQ 7 (
    reg add "HKCU\Software\Adobe\CSXS.9" /v PlayerDebugMode /t REG_SZ /d 1 /f >nul
    reg add "HKCU\Software\Adobe\CSXS.10" /v PlayerDebugMode /t REG_SZ /d 1 /f >nul
    reg add "HKCU\Software\Adobe\CSXS.11" /v PlayerDebugMode /t REG_SZ /d 1 /f >nul
    reg add "HKCU\Software\Adobe\CSXS.12" /v PlayerDebugMode /t REG_SZ /d 1 /f >nul

    echo.
    echo Installation complete!
    echo Debug mode enabled for CSXS.9, CSXS.10, CSXS.11 and CSXS.12.
    echo.
    echo Restart After Effects and open:
    echo Window ^> Extensions ^> !EXTENSION_NAME!
) else (
    echo.
    echo Error: Copy failed. Try running this file again.
)

echo.
pause
