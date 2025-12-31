# How We Built SageAttention for Blackwell

A step-by-step account of getting SageAttention 2.2.0 working on RTX 5090 with PyTorch 2.11 nightly.

## The Situation

- **Hardware**: RTX 5090 Laptop GPU (Blackwell architecture, sm_120)
- **Goal**: Run SageAttention for ~35% faster diffusion model inference
- **Problem**: No working wheel exists for this configuration

## Attempt 1: PyPI Wheel

```powershell
pip install sageattention
```

**Result**: Installed SageAttention 1.0.6 (outdated). Caused black/corrupted output with Qwen Image Edit models.

## Attempt 2: woct0rdho Prebuilt Wheels

Downloaded from https://github.com/woct0rdho/SageAttention/releases

Tried the `torch2.9.0andhigher` wheel since that was the newest available.

**Result**:
```
ImportError: DLL load failed while importing _fused: The specified procedure could not be found.
```

The wheel was compiled against PyTorch 2.9 ABI. PyTorch 2.11 has different symbols, causing the DLL load failure.

## Attempt 3: Build From Source

Downloaded SageAttention 2.2.0 source from https://github.com/thu-ml/SageAttention

### Problem 3a: VS 2025 Not Supported

Initial build attempt:
```powershell
pip install . --no-build-isolation
```

**Result**: CUDA 12.8's nvcc compiler doesn't recognize VS 2025. Error about unsupported compiler version.

**Fix**: Install VS 2022 Build Tools alongside VS 2025. Load the VS 2022 environment before building:
```batch
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
```

### Problem 3b: CUDA_HOME Not Set

**Result**: Build couldn't find nvcc.

**Fix**: Set CUDA environment:
```batch
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8
set PATH=%CUDA_HOME%\bin;%PATH%
```

### Problem 3c: DISTUTILS_USE_SDK

**Result**: Python's setuptools ignored the VS environment we loaded.

**Fix**: Tell Python to use the SDK environment:
```batch
set DISTUTILS_USE_SDK=1
```

### Problem 3d: MSVC C2872 "Ambiguous Symbol 'std'"

This was the hardest one. Build failed with:
```
error C2872: 'std': ambiguous symbol
```

The error occurred in PyTorch's header file `compiled_autograd.h` at line 1135. The `std::string` type reference was causing a namespace collision between PyTorch's includes and MSVC's standard library headers.

**Root Cause**: PyTorch 2.11 nightly headers have a template function that handles various types. One branch checks for `std::string`, but the way it's written causes MSVC to get confused about which `std` namespace is meant.

**Fix**: Patch the PyTorch header directly:

**File**: `venv/Lib/site-packages/torch/include/torch/csrc/dynamo/compiled_autograd.h`

**Line 1135-1137** - Comment out the problematic branch:
```cpp
// PATCHED: commented out to fix MSVC C2872 ambiguous symbol error
// } else if constexpr (::std::is_same_v<T, ::std::string>) {
//   return at::StringType::get();
```

This branch isn't needed for SageAttention's CUDA kernels, so removing it is safe.

## Success

After all fixes, the build completed successfully:

```powershell
build_sage.bat
```

Output:
```
Building wheel for sageattention (pyproject.toml): started
Building wheel for sageattention (pyproject.toml): finished with status 'done'
Successfully built sageattention
```

## Verification

```python
>>> import sageattention
>>> print("OK")
OK
```

## Performance Results

Tested with Qwen Image Edit 2511 (40 steps):

| Configuration | Time |
|--------------|------|
| Without SageAttention | ~14m 30s |
| With SageAttention | ~9.5 min |
| **Improvement** | **~35%** |

## The Final Build Script

`build_sage.bat`:
```batch
@echo off
cd /d "%~dp0"

REM Use VS 2022 Build Tools (not VS 2025)
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"

REM Set CUDA environment
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8
set PATH=%CUDA_HOME%\bin;%PATH%

REM Tell Python to use the VS environment
set DISTUTILS_USE_SDK=1

REM Build
cd SageAttention-main
pip install . --no-build-isolation

pause
```

## Key Takeaways

1. **Prebuilt wheels are version-locked** - PyTorch ABI changes between versions break compatibility
2. **CUDA toolkit has compiler requirements** - CUDA 12.8 needs VS 2017-2022, not VS 2025
3. **PyTorch nightly headers can have bugs** - The `std` ambiguity is a real bug that should be reported upstream
4. **The fix is simple once you know it** - Just comment out 2 lines in a header file

## Why This Matters

RTX 50-series (Blackwell) users are stuck on PyTorch 2.11 nightly because it's the only version with sm_120 support. Until PyTorch 2.11 releases officially and wheel builders catch up, this is the only way to run SageAttention on these GPUs.
