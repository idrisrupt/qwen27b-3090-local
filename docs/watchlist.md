# Watch list (not tested yet)

| Item | Why it may help | Status (2026-12-04) |
|---|---|---|
| **DSpine** draft ([tencent/Qwen3.8-27B-DSpine-b16](https://huggingface.co/tencent/Qwen3.8-27B-DSpine-b16)) | Reports +9–26% accepted tokens per step vs DFlash2 | GGUFs exist; llama.cpp support is [PR #31941](https://github.com/ggml-org/llama.cpp/pull/31941), not merged |
| **DSpark** draft ([RadixArk/Qwen3.8-27B-DSpark](https://huggingface.co/RadixArk/Qwen3.8-27B-DSpark), GGUF by magnitudedev) | Another trained draft; `--spec-type draft-dspark` already in b12931 | Untested vs DFlash2 |
| **Magnitude** ([magnitudedev/magnitude](https://github.com/magnitudedev/magnitude)) | Per-GPU tuned kernels; supports Qwen3.8 27B GGUF fine-tunes with DFlash2 | No published 3090 number for the 27B dense; Windows support is young |
| **Qwen 4-27B** | New architecture seen in vLLM / llama.cpp PRs | Not released; an abliterated version would be needed for the same behaviour |
| 2–3-bit KV cache (TurboQuant fork, NOVA-KV, OSCAR) | More context headroom at 128K | Research or forks only |
| Undervolt / power limit tuning | The 3090 is power-capped at 350 W during speculative decoding | Unmeasured, likely a few % |
