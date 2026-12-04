# Benchmarks

Hardware: RTX 3090 24 GB (350 W limit), 64 GB RAM, Windows 11, model on a mechanical HDD.
Model: Qwen3.8-27B Blackfrost abliterated Q4_K_M. Server: `-ngl 99 -fa on -ctk q4_0 -ctv q4_0 -b 2048 -ub 1024 -np 1`.
Requests: single user, temperature 0, thinking off, 600–700 max tokens. Two runs each.

## Speculative decoding (64K context)

| llama.cpp | Method | Code | Rewrite a file | Prose | 28K-token prompt | VRAM used |
|---|---|---|---|---|---|---|
| b12931 | none | 41 | – | 41 | 34 | – |
| b11538 | MTP, 8 draft tokens | 90–93 | 58–85 | 35–40 | – | 20.6 GB |
| b11538 | MTP, 4 draft tokens | 61–76 | 67–68 | 28–30 | – | 20.1 GB |
| b11538 | DFlash (Q4_K_M draft), 7 | 102–111 | 82–83 | 39 | – | 22.1 GB |
| b12931 | MTP, 8 | 112–123 | 100–115 | 37–41 | 54 | 19.5 GB |
| **b12931** | **DFlash2, 7** | **188–213** | **~150** | **~80** | **70** | 21.3 GB |
| b12931 | DFlash2 + ngram-mod | 199–210 | 148–214 | ~80 | 70 | 21.3 GB |
| b12931 | MTP 8 + ngram-mod | 121–197 | 115–138 | 47–55 | – | 19.5 GB |

Takeaways:

* The llama.cpp version matters as much as the method: same MTP 8 goes from ~90 to ~120 tok/s on code.
* DFlash2 roughly doubles code speed over the old MTP setup and is ~30% faster on long agent-style prompts.
* `ngram-mod` (reusing text already in the context) only helps when the answer copies the prompt (file rewrites).
* MTP 4 is slower than MTP 8.

Output check: greedy code output was identical with and without a draft. Prose and long-prompt output diverge
after a few words for every speculative method, including MTP; this is a numerical effect of batched
verification, not a quality change.

## Context size (DFlash2, b12931)

| Context | VRAM idle | 28K prompt decode | Prefill |
|---|---|---|---|
| 96K | 22.3 GB | 67 tok/s | 1,252 tok/s |
| 128K | 22.7 GB | 70 tok/s | 1,230 tok/s |
| 128K, 113K-token prompt | 23.2 GB | 83 tok/s | ~920 tok/s |

128K fits with ~1 GB VRAM left. Do not run other GPU apps (ComfyUI, games) at the same time.

## Agent adapters (harness-hub LoRA) on top of the abliterated model

8 small bug-fix tasks run through the Pi coding agent, thinking off, paired runs.

| Adapter | Solved (adapter / base) | Tool calls (adapter / base) | Time |
|---|---|---|---|
| Pi LoRA | 16/22 vs 16/21 | 141 vs 409 | 6 vs 15 min |
| Super-adapter (Pi + Hermes + OpenCode), 3 reps | 17/24 vs 17/24 | 130 vs 181 | ~same |

No quality gain measurable on this small task set; fewer tool calls. The task set is too easy to separate them
(6 tasks solved by both, 2 failed by both).

## Not useful for this setup

* **HyperQwen / vLLM DFlash2** — 2–4x faster decode, but only with stock Qwen compressed-tensors weights; GGUF fine-tunes do not load.
* **UBTree** — SGLang, BF16, datacenter GPUs.
* **ExLlamaV3 + DFlash2** (274 tok/s on LocalMaxxing) — needs EXL3 weights; no EXL3 of this fine-tune.
