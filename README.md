# Qwen3.8 27B on one RTX 3090 — fast local setup

A reproducible Windows setup for running **Qwen3.8-27B** (tested with the
[Blackfrost abliterated Q4_K_M GGUF](https://huggingface.co/Blackfrost-AI/Qwen3.8-27B-ABLITERATED-GGUF))
on a single 24 GB RTX 3090 with **llama.cpp + DFlash2 speculative decoding** and a **128K context**,
plus the measurements behind every choice.

Any Qwen3.8-27B GGUF works the same way; the DFlash2 draft is trained for the base Qwen3.8-27B.

## Result

| Setup (RTX 3090, 64K–128K ctx, KV q4_0) | Code | Rewrite file | Prose | 28K-token prompt |
|---|---|---|---|---|
| No speculative decoding (b12931) | 41 tok/s | – | 41 | 34 |
| Old setup: llama.cpp b11538 + MTP 8 | 90–93 | 58–85 | 35–40 | – |
| b12931 + MTP 8 | 112–123 | 100–115 | 37–41 | 54 |
| **b12931 + DFlash2 (this repo)** | **188–213** | **~150** | **~80** | **70** |

* Greedy code output is byte-identical to decoding without a draft.
* 128K context: a real 113,313-token prompt was read in ~2 min, then generated at 83 tok/s.
  VRAM at that point: 23.2 / 24.6 GB. RAM after load: ~0.7 GB (see `scripts/trim-ram.ps1`).
* Cold start with the model already in the OS cache: ~20 s.

Details and what did **not** help: [docs/benchmarks.md](docs/benchmarks.md).

## Install (Windows, NVIDIA)

Requirements: RTX 3090 or another 24 GB NVIDIA GPU, recent driver, ~20 GB free disk, PowerShell 7 (`pwsh`).

```powershell
git clone <this repo>
cd qwen27b-3090-local
pwsh -File .\install.ps1 -InstallDir "$env:USERPROFILE\qwen" -ModelDir "D:\qwen\models" -DesktopShortcut
```

The installer:

1. downloads llama.cpp **b12931** (CUDA 12.4 build + runtime) from the official GitHub release;
2. downloads the target GGUF and the DFlash2 draft GGUF from Hugging Face (resumable);
3. checks SHA256 of both;
4. writes `config.bat`, copies the launcher and the RAM-trim helper, and optionally creates a desktop shortcut.

Use another quant or fine-tune with `-ModelRepo`, `-ModelFile` and `-ModelSha256`.

Then start `start-qwen.bat` (or the shortcut). The OpenAI-compatible API is at `http://127.0.0.1:18086/v1`.

## Connect an agent

* **OpenCodex / Codex:** [docs/opencodex.md](docs/opencodex.md)
* Anything else: OpenAI-compatible endpoint `http://127.0.0.1:18086/v1`, model alias from `config.bat`.

## Benchmark it yourself

With the server running: `pwsh -File .\bench\speed.ps1` — see [bench/README.md](bench/README.md).

## Watch list

Things that may beat this setup later: [docs/watchlist.md](docs/watchlist.md).

## Notes

* Model weights are not redistributed here; they are downloaded from their authors' Hugging Face repos under their licenses.
* Measured 2026-12-03 on Windows 11, RTX 3090 (350 W), 64 GB RAM, model on a mechanical HDD.
