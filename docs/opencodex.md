# Use it from OpenCodex / Codex

The server exposes an OpenAI-compatible Chat Completions API at `http://127.0.0.1:18086/v1`.

## 1. Add a provider

In the OpenCodex GUI (or `ocx provider`), add an **openai-chat** provider:

| Setting | Value |
|---|---|
| name | `qwen38-local` |
| baseUrl | `http://127.0.0.1:18086/v1` |
| allowPrivateNetwork | `true` |
| model id | the alias from `config.bat` (default `qwen3.8-27b-local`) |
| context window | `131072` |

## 2. Fix "System message must be at the beginning"

Qwen's chat template rejects a system message that is not the first message. Codex sends developer
messages mid-conversation, so tell OpenCodex to fold them into one leading system message:

```powershell
ocx config set providers.qwen38-local.singleLeadingSystemMessage true
```

## 3. Set the context window

Make OpenCodex and the custom model both report 131072 tokens (provider `modelContextWindows` and the
custom model's `contextWindow`), so Codex compacts before llama.cpp's 128K limit.
If you change `CTX` in `config.bat`, change these too.

## 4. Check end to end

Start the server, then in an empty folder:

```powershell
Set-Content notes.txt 'The secret word is OWL-42.'
codex exec --skip-git-repo-check -m qwen38-local/qwen3.8-27b-local "Read notes.txt with a shell command and tell me the secret word."
```

Expected: the model runs a shell command and answers `OWL-42`.
