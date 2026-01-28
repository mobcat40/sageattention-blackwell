# How We Built SageAttention for Blackwell

A step-by-step account of getting SageAttention 2.2.0 working on RTX 5090 with PyTorch 2.11 nightly.

## The Situation

- **Hardware**: RTX 5090 Laptop GPU (Blackwell architecture, sm_120)
- **Goal**: Run SageAttention for ~35% faster diffusion model inference
- **Problem**: No working wheel exists for this configuration

## Round 1: cu128 Build (December 2025)

### Attempt 1: PyPI Wheel

```powershell
pip install sageattention
```

**Result**: Installed SageAttention 1.0.6 (outdated). Caused black/corrupted output with Qwen Image Edit models.

### Attempt 2: woct0rdho Prebuilt Wheels

Downloaded from https://github.com/woct0rdho/SageAttention/releases

Tried the `torch2.9.0andhigher` wheel since that was the newest available.

**Result**:
```
ImportError: DLL load failed while importing _fused: The specified procedure could not be found.
```

The wheel was compiled against PyTorch 2.9 ABI. PyTorch 2.11 has different symbols, causing the DLL load failure.

### Attempt 3: Build From Source

Downloaded SageAttention 2.2.0 source from https://github.com/thu-ml/SageAttention

#### Problem 3a: VS 2025 Not Supported

Initial build attempt:
```powershell
pip install . --no-build-isolation
```

**Result**: CUDA 12.8's nvcc compiler doesn't recognize VS 2025. Error about unsupported compiler version.

**Fix**: Install VS 2022 Build Tools alongside VS 2025. Load the VS 2022 environment before building:
```batch
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
```

#### Problem 3b: CUDA_HOME Not Set

**Result**: Build couldn't find nvcc.

**Fix**: Set CUDA environment:
```batch
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8
set PATH=%CUDA_HOME%\bin;%PATH%
```

#### Problem 3c: DISTUTILS_USE_SDK

**Result**: Python's setuptools ignored the VS environment we loaded.

**Fix**: Tell Python to use the SDK environment:
```batch
set DISTUTILS_USE_SDK=1
```

#### Problem 3d: MSVC C2872 "Ambiguous Symbol 'std'"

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

### Success (cu128)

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

---

## Round 2: cu130 Build (January 2026)

### Why cu130?

ComfyUI added support for NVFP4-quantized models (like `qwen_image_nvfp4.safetensors`) via the `comfy-kitchen` package. But comfy-kitchen requires CUDA 13+.

Upgrading PyTorch to cu130:
```powershell
pip install torch torchvision torchaudio --pre --index-url https://download.pytorch.org/whl/nightly/cu130
```

This broke the existing cu128 SageAttention wheel with the same DLL load error.

### Attempt 1: sdbds Prebuilt Wheel

Found a cu130 wheel at https://github.com/sdbds/SageAttention-for-windows/releases

```powershell
pip install sageattention-2.2.0+cu130torch2.9.1-cp311-cp311-win_amd64.whl
```

**Result**: Same DLL load failure. The wheel was built against torch 2.9.1, not 2.11.

### Attempt 2: Build From Source (cu130)

Same process as cu128, just updating CUDA_HOME:

1. Install CUDA Toolkit 13.1
2. Update `build_sage.bat` to point to v13.1
3. Apply the same PyTorch header patch (still needed)
4. Run build

**Result**: Success!

```
Successfully built sageattention
Successfully installed sageattention-2.2.0
```

### Final Configuration (cu130)

```
PyTorch: 2.11.0.dev20260108+cu130
CUDA Toolkit: 13.1
SageAttention: 2.2.0 (built from source)
comfy-kitchen: 0.2.5
```

---

## The Final Build Script

`build_sage.bat`:
```batch
@echo off
cd /d "%~dp0"

REM Use VS 2022 Build Tools (not VS 2025)
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"

REM Set CUDA environment - update version as needed
set CUDA_HOME=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.1
set PATH=%CUDA_HOME%\bin;%PATH%

REM Tell Python to use the VS environment
set DISTUTILS_USE_SDK=1

REM Build
cd SageAttention-main
D:\ComfyUI\venv\Scripts\python.exe -m pip install . --no-build-isolation

pause
```

---

## Key Takeaways

1. **Prebuilt wheels are version-locked** - PyTorch ABI changes between versions break compatibility, despite "stable ABI" claims
2. **CUDA toolkit has compiler requirements** - CUDA 12.8/13.x needs VS 2017-2022, not VS 2025
3. **PyTorch nightly headers can have bugs** - The `std` ambiguity is a real bug that affects MSVC builds
4. **The fix is simple once you know it** - Just comment out 2 lines in a header file
5. **comfy-kitchen forces cu130** - If you want NVFP4/FP8 model support, you need CUDA 13+

## Dependency Chain for NVFP4 Models

```
NVFP4 models (qwen_image_nvfp4.safetensors)
    -> comfy-kitchen (for dequantize_nvfp4)
        -> CUDA 13+ runtime
            -> PyTorch cu130
                -> SageAttention built against cu130 + torch 2.11
                    -> CUDA 13 toolkit + VS 2022 + header patch
```

## Why This Matters

RTX 50-series (Blackwell) users are stuck on PyTorch 2.11 nightly because it's the only version with sm_120 support. The ecosystem hasn't caught up - wheel builders are still targeting older PyTorch versions.

If you want both SageAttention (35% speedup) and NVFP4 models (60% memory savings), you have no choice but to build from source.

---

## Update: January 28, 2026

### PyTorch Nightly ABI Changes

Updated wheels from `2.11.0.dev20260108` to `2.11.0.dev20260127`. The previous wheels failed with "DLL load failed" on the newer nightly due to ABI changes.

**Key insight**: PyTorch nightly builds change frequently and break binary compatibility. Users on different nightly dates will likely need to rebuild from source.

The header patch (commenting out the `std::string` branch in `compiled_autograd.h`) is still required - line number moved from 1135 to 1143 in the newer PyTorch.
