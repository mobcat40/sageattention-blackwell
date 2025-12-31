# Distribution Plan for SageAttention Blackwell Wheel

## Current State (December 2025)

**Important**: The SageAttention maintainers **reverted SM100/SM120 (Blackwell) support** due to accuracy concerns. They're selectively re-applying commits but official Blackwell support is uncertain. This makes our wheel valuable - it's a working build while official support is in limbo.

## Where to Share (Priority Order)

### 1. Active Blackwell Issues (Post Here First)

| Issue | Date | Problem | Link |
|-------|------|---------|------|
| **#322** | Dec 4 | B200/Blackwell support? Maintainers reverted sm_120 | https://github.com/thu-ml/SageAttention/issues/322 |
| **#330** | Dec 17 | Build fails on sm_121 (`num` undefined) | https://github.com/thu-ml/SageAttention/issues/330 |
| **#331** | Dec 17 | Falls back to PyTorch silently | https://github.com/thu-ml/SageAttention/issues/331 |

### 2. Blackwell Setup Threads

| Thread | Link |
|--------|------|
| ComfyUI Discussion #6980 - "How to run on Blackwell" | https://github.com/comfyanonymous/ComfyUI/discussions/6980 |
| ComfyUI Discussion #6643 - "50 Series Support" | https://github.com/comfyanonymous/ComfyUI/discussions/6643 |
| Comfy.org Blog - "Running on 5090" | https://blog.comfy.org/p/how-to-get-comfyui-running-on-your |

### 3. Older Issues (Still Getting Traffic)

| Issue | Problem | Link |
|-------|---------|------|
| #158 (Apr) | DLL load failed on 5090 | https://github.com/thu-ml/SageAttention/issues/158 |
| #101 (Feb) | `std` ambiguous symbol build error | https://github.com/thu-ml/SageAttention/issues/101 |
| ComfyUI #7907 | DLL load failed (high Google traffic) | https://github.com/comfyanonymous/ComfyUI/issues/7907 |

### 4. Community

| Platform | Link |
|----------|------|
| r/comfyui | https://reddit.com/r/comfyui |
| r/StableDiffusion | https://reddit.com/r/StableDiffusion |
| woct0rdho/SageAttention (wheel builder) | https://github.com/woct0rdho/SageAttention/releases |

---

## Hosting Options

**Option A: Hugging Face** (Recommended)
- Create repo: `yourname/sageattention-blackwell`
- Upload wheel + README
- No account needed to download

**Option B: GitHub Release**
- Fork woct0rdho/SageAttention
- Create release with wheel

**Option C: Direct Link**
- Google Drive / Dropbox
- Quick but less permanent

---

## Post Template

```markdown
## SageAttention 2.2.0 Working on RTX 5090 + PyTorch 2.11 (Native Windows)

Got SageAttention compiled and working on Blackwell (sm_120). Sharing for others stuck on this.

**System:**
- RTX 5090 (Blackwell, sm_120)
- PyTorch 2.11.0.dev20251217+cu128
- CUDA 12.8
- Windows 11, Python 3.11

**The Problems:**
1. Official sm_120 support was reverted
2. woct0rdho wheels only go up to PyTorch 2.9
3. `torch2.9.0andhigher` wheel → DLL load error on 2.11
4. Building from source → MSVC "ambiguous symbol 'std'" error

**The Fix:**
1. Install VS 2022 Build Tools (CUDA 12.8 doesn't support VS 2025)
2. Patch PyTorch header `compiled_autograd.h` line 1135 (comment out std::string branch)
3. Build with `DISTUTILS_USE_SDK=1`

**Download:** [link to wheel]

**Performance:** ~35% faster (14m30s → 9.5min on 40-step Qwen generation)

**For Qwen/Wan users:** Don't use `--use-sage-attention` flag - it uses buggy Triton backend. Use KJNodes "Patch Sage Attention" node with `sageattn_qk_int8_pv_fp16_cuda` backend instead.

Full build instructions in repo.
```

---

## Checklist

### Hosting
- [ ] Upload wheel to HuggingFace or GitHub

### Priority 1: Active Issues
- [ ] Comment on #322 (B200/Blackwell support)
- [ ] Comment on #330 (sm_121 build failure)
- [ ] Post to ComfyUI Discussion #6980

### Priority 2: Setup Threads
- [ ] Post to ComfyUI Discussion #6643
- [ ] Comment on comfy.org blog

### Priority 3: Community
- [ ] Post to r/comfyui
- [ ] Open issue on woct0rdho/SageAttention
