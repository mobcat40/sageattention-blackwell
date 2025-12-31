@echo off
cd /d "%~dp0"

REM Use VS 2022 Build Tools
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"

REM Set CUDA
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8
set PATH=%CUDA_HOME%\bin;%PATH%

REM Fix for VC environment
set DISTUTILS_USE_SDK=1

REM Build SageAttention
cd SageAttention-main
D:\ComfyUI\venv\Scripts\python.exe -m pip install . --no-build-isolation

pause
