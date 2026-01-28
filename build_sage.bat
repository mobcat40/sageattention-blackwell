@echo off
cd /d "%~dp0"

REM ============================================
REM SageAttention Build Script for Blackwell
REM ============================================
REM
REM Prerequisites:
REM   1. VS 2022 Build Tools installed
REM   2. CUDA Toolkit 12.8+ or 13.x installed
REM   3. PyTorch header patched (see README.md)
REM   4. SageAttention source in ..\SageAttention-main
REM
REM Edit CUDA_HOME and VENV_PATH for your setup.
REM ============================================

REM Use VS 2022 Build Tools (not VS 2025 - CUDA doesn't support it yet)
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"

REM === EDIT THESE FOR YOUR SETUP ===
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.1
set VENV_PATH=D:\ComfyUI\venv_cu130
set CUDA_TAG=cu130
REM =================================

set PATH=%CUDA_HOME%\bin;%PATH%
set DISTUTILS_USE_SDK=1

REM Clean old build artifacts
if exist "..\SageAttention-main\build" rmdir /s /q "..\SageAttention-main\build"
if exist "..\SageAttention-main\sageattention.egg-info" rmdir /s /q "..\SageAttention-main\sageattention.egg-info"
if exist "..\SageAttention-main\dist" rmdir /s /q "..\SageAttention-main\dist"

REM Build SageAttention
cd ..\SageAttention-main
%VENV_PATH%\Scripts\python.exe -m pip install . --no-build-isolation

REM Copy and rename the wheel
if exist "dist\sageattention-2.2.0-cp311-cp311-win_amd64.whl" (
    copy "dist\sageattention-2.2.0-cp311-cp311-win_amd64.whl" "..\sageattention_blackwell\sageattention-2.2.0+%CUDA_TAG%.torch2.11-cp311-cp311-win_amd64.whl"
    echo.
    echo ========================================
    echo Wheel copied to sageattention_blackwell\sageattention-2.2.0+%CUDA_TAG%.torch2.11-cp311-cp311-win_amd64.whl
    echo ========================================
)

pause
