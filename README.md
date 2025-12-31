# SageAttention 2.2.0 for RTX 50-Series (Blackwell) + PyTorch 2.11 Nightly

Prebuilt wheel for SageAttention 2.2.0 compiled against PyTorch 2.11 nightly with CUDA 12.8.

**This is currently the only way to run SageAttention on RTX 5090/5080 with PyTorch 2.11.**

## Quick Start (2 minutes)

### Step 1: Download the wheel
Download `sageattention-2.2.0+cu128.torch2.11-cp311-cp311-win_amd64.whl` from this repo.

### Step 2: Install
```powershell
# For ComfyUI portable/standalone:
.\python_embeded\python.exe -m pip install sageattention-2.2.0+cu128.torch2.11-cp311-cp311-win_amd64.whl

# For venv installations:
path\to\venv\Scripts\python.exe -m pip install sageattention-2.2.0+cu128.torch2.11-cp311-cp311-win_amd64.whl

# For conda/system Python:
pip install sageattention-2.2.0+cu128.torch2.11-cp311-cp311-win_amd64.whl
```

### Step 3: Verify
```powershell
python -c "import sageattention; print('OK')"
```

### Step 4: Use in ComfyUI

**Option A - Global (all workflows):**
Add `--use-sage-attention` to your ComfyUI launch command.
> ⚠️ Warning: This uses Triton backend which causes black output with some models (Qwen, Wan).

**Option B - Per-workflow (recommended):**
1. Install [ComfyUI-KJNodes](https://github.com/kijai/ComfyUI-KJNodes)
2. Add **"Patch Sage Attention"** node to your workflow
3. Set backend to `sageattn_qk_int8_pv_fp16_cuda`
4. Connect it before your sampler

That's it! You should see ~35% faster generation.

---

## Compatibility

| Component | Required Version |
|-----------|-----------------|
| GPU | RTX 5090/5080/5070 (Blackwell, sm_120) |
| PyTorch | 2.11.0.dev* + cu128 |
| CUDA | 12.8 |
| Python | 3.11 |
| OS | Windows 10/11 (x64) |

### How to check your versions
```powershell
python -c "import torch; print(f'PyTorch: {torch.__version__}')"
python -c "import torch; print(f'CUDA: {torch.version.cuda}')"
python --version
```

You need output like:
```
PyTorch: 2.11.0.dev20251217+cu128
CUDA: 12.8
Python 3.11.x
```

If your PyTorch is older (2.9, 2.10, etc.), this wheel won't work - use the [woct0rdho wheels](https://github.com/woct0rdho/SageAttention/releases) instead.

---

## Performance

Tested on RTX 5090 Laptop (24GB) with Qwen Image Edit 2511:

| Metric | Without SageAttention | With SageAttention |
|--------|----------------------|-------------------|
| Time per iteration | ~22s | ~14s |
| 40 steps total | ~14m 30s | ~9.5 min |
| **Speedup** | - | **~35%** |

---

## Troubleshooting

### "DLL load failed" error
You're probably on a different PyTorch version. Check with:
```powershell
python -c "import torch; print(torch.__version__)"
```
This wheel requires PyTorch 2.11.x. For older versions, use [woct0rdho wheels](https://github.com/woct0rdho/SageAttention/releases).

### Black/corrupted output with Qwen or Wan models
Don't use `--use-sage-attention` flag. Instead:
1. Remove the flag from your launch command
2. Use KJNodes "Patch Sage Attention" node
3. Set backend to `sageattn_qk_int8_pv_fp16_cuda` (CUDA, not Triton)

### "No module named 'sageattention'"
You installed to the wrong Python. Make sure you're using the same Python that ComfyUI uses:
```powershell
# Find which Python ComfyUI uses, then install to that one
.\python_embeded\python.exe -m pip install <wheel>
```

### Want to build from source instead?
See [BUILD_STORY.md](BUILD_STORY.md) for full instructions. You'll need:
- VS 2022 Build Tools
- CUDA Toolkit 12.8
- PyTorch header patch (documented in BUILD_STORY.md)

---

## Why This Wheel Exists

| What people try | What happens |
|----------------|--------------|
| `pip install sageattention` | Installs 1.0.6, causes black output |
| woct0rdho wheel for torch2.9 | DLL load error on PyTorch 2.11 |
| Build from source | MSVC "ambiguous symbol 'std'" error |

RTX 50-series requires PyTorch 2.11 nightly for Blackwell (sm_120) support. No prebuilt wheel existed for this combination - until now.

---

## Credits

- [SageAttention](https://github.com/thu-ml/SageAttention) by THU-ML
- [woct0rdho](https://github.com/woct0rdho/SageAttention) for Windows wheel builds
- PyTorch header patch discovered while building for Blackwell

## License

SageAttention is licensed under Apache 2.0.
