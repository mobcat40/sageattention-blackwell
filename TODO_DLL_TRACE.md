# DLL Trace Investigation

woct0rdho claims `torch2.9.0andhigher` wheel works on PyTorch 2.11 nightly. We saw it fail, as did multiple others in community threads.

## What to do

### 1. Download DependenciesGui
https://github.com/lucasg/Dependencies/releases

### 2. Get woct0rdho's wheel
```powershell
pip download sageattention --no-deps -d temp_wheel
# or grab torch2.9.0andhigher from https://github.com/woct0rdho/SageAttention/releases
```

### 3. Extract and trace
```powershell
# Extract the wheel (it's just a zip)
Expand-Archive -Path "sageattention-*.whl" -DestinationPath "extracted_wheel"

# Find the _fused.pyd
dir extracted_wheel -Recurse -Filter "_fused.pyd"

# Open in DependenciesGui - look for missing imports (red/yellow entries)
```

### 4. Compare with our wheel
Do the same trace on our `sageattention-2.2.0+cu128.torch2.11` wheel. See what's different in the linked symbols.

## What we're looking for

- Missing PyTorch symbols → proves ABI mismatch
- Missing CUDA symbols → different issue (runtime version)
- Missing VC++ runtime → environment issue

## Evidence to gather for reply

1. Screenshot of DependenciesGui showing unresolved imports
2. Exact error message from `python -c "from sageattention import _fused"`
3. Links to other threads with same error (we saw multiple)

## The question to answer

If his wheel truly works universally on 2.11, why does ours (compiled from source against 2.11) also work? We're clearly bridging something.
