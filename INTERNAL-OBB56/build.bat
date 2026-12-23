@echo off
setlocal EnableDelayedExpansion
rem Finds Visual Studio, cleans old EXEs, and builds sequentially numbered EXEs (1.exe, 2.exe, 3.exe...).
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS=%%i"
if not defined VS (
    echo Visual Studio with the C++ tools was not found.
    exit /b 1
)
call "%VS%\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
cd /d "%~dp0"

set /a NEXT_NUM=1
if exist ".build_num" (
    set /p LAST_NUM=<".build_num"
    set /a NEXT_NUM=!LAST_NUM!+1
)
echo !NEXT_NUM!>".build_num"

rem Delete old EXEs in root and build\ (ignore locked files if one is currently running)
powershell -NoProfile -Command "foreach ($d in @('.', 'build')) { if (Test-Path $d) { Get-ChildItem -Path $d -Filter '*.exe' | Where-Object { $_.BaseName -match '^(?:\d+|KanishkCheat.*|Veltrium.*)$' } | Remove-Item -Force -ErrorAction SilentlyContinue } }"

set "EXE_BASE=!NEXT_NUM!"
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DOUTPUT_EXE_NAME="!EXE_BASE!" || exit /b 1
cmake --build build || exit /b 1
if exist "build\!EXE_BASE!.exe" copy /y "build\!EXE_BASE!.exe" "!EXE_BASE!.exe" >nul
echo.
echo Built: %~dp0!EXE_BASE!.exe
