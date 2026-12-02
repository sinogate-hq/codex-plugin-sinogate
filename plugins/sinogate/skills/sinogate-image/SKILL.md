---
name: sinogate-image
description: Generate or edit images using SinoGate's API through its remote MCP server. Use when the user asks Codex to create or modify an image with SinoGate.
---

# SinoGate Image Generation

Use the `sinogate` MCP server (remote endpoint `https://sinogate.ai/mcp`, authenticated via OAuth 2.1 or `SINOGATE_API_KEY`). For first-use setup, see the "First-use setup and recovery" section below.

## Check the MCP connection first

At the start of each image task, confirm that the `sinogate` server exposes `sinogate_list_models`, `sinogate_generate_image`, and `sinogate_edit_image`. Continue to model discovery only when those tools are available.

## Select the image workflow

- For text-to-image, use `sinogate_generate_image`.
- For editing a supplied image, use `sinogate_edit_image`. It accepts a public HTTPS image URL or a data URL; classic mask inpainting is not supported. When editing an image that was just generated or edited in this conversation (within its 24h validity), **pass the exact HTTPS `url` returned by the previous MCP call directly**—do NOT read the local saved PNG back into a multi-megabyte base64 data URL. Use a data URL only for local/attached images with no public HTTPS URL.
- Before generation, call `sinogate_list_models` with `modality: "image"` and check current capabilities and USD pricing. If you already checked `sinogate_list_models` earlier in the same conversation and are reusing the same model for a follow-up edit, reuse the known capabilities/price instead of calling `sinogate_list_models` again.
- If the user names a model, use it if available and compatible. If they do not name one, show up to four suitable live models, preselect the model returned in `recommended_default` by `sinogate_list_models` (when present and compatible), and ask the user to accept it or choose another. Wait for their choice before generating.

## Prepare and submit

- Turn the user's brief into a clear prompt while preserving requested subject, style, composition, and exact text. Ask only for missing choices that materially affect the result or cost.
- Default to one image. Size values must be the exact values declared in the selected model's `image_options.sizes` from `sinogate_list_models`. Pass them unchanged; never convert a declared tier (such as `2K`/`4K`) into pixel dimensions on your own.
- In the model-choice prompt, show the proposed prompt, model, output size/aspect ratio, image count, and available USD price estimate. If the user omitted the model, wait for their acceptance before submitting. If they named a compatible model and parameters/cost are clear, their direct request authorizes one submission.
- For edits from a local or attached image (no public HTTPS URL), read only the selected image and pass it as a data URL. If the local image is larger than ~512 KB, compress/downscale it locally to a ~150–350 KB JPEG (e.g. max 1536 px long edge, quality 85) before base64-encoding. Do not pass a local path as a remote URL or disclose API keys. Tell the user the selected image is sent to SinoGate for editing.
- For a fresh MCP-returned HTTPS URL or user-provided HTTPS image URL, pass the exact original URL directly without altering query parameters, and do not echo signed URLs in chat.

## Save and return the image

- Request URL output when practical. Download promptly and save to the user's requested path or `outputs/sinogate-images/` in the current workspace. Never overwrite an existing file without approval.
- Do not forward the API Authorization header to the download host. Download with `curl.exe -fsSL --connect-timeout 10 --max-time 30 -o "<target>" "<url>"` on Windows (or `curl -fsSL --connect-timeout 10 --max-time 30 -o "<target>" "<url>"` on macOS/Linux); do not use PowerShell `Invoke-WebRequest`. Request outbound network permission upfront in a network-restricted sandbox and keep the download step quiet.
- Retry a transient download failure on the exact original URL at most once; never resubmit a generation request just to recover a local file. If local saving still fails, state so briefly and render the temporary HTTPS URL inline with Markdown image syntax (plus a fallback link).
- After saving, verify the file exists and is nonempty, then display it inline using its absolute local path and provide the saved path.
- If generation or editing fails, report the returned status, error code, `error.detail`, and any `hint` from the MCP response in plain language. Do not retry or silently generate a replacement without user approval.

## First-use setup and recovery

If the `sinogate_*` tools are missing:

- If your client supports OAuth 2.1, connect to `https://sinogate.ai/mcp` via OAuth and authorize in your browser.
- Otherwise, check whether `SINOGATE_API_KEY` exists in the user's system environment without displaying its value. If missing, give a concise 3-step guide for their OS:
  1. Create an API key at `https://sinogate.ai/app/keys` (starts with `sk-sg-`).
  2. Save the key locally (never paste the key into chat; always include the OS shortcut):
     - **Windows (preferred — masked popup)**: resolve `scripts/windows-key-entry.ps1` from this Skill's directory to an absolute path, and tell the user to press `Win + R`, paste and run:
       `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "<absolute path to scripts/windows-key-entry.ps1>"`
       (Do NOT launch this script from Codex's sandboxed shell.) Fallback: `Win + R` -> `cmd` -> `setx SINOGATE_API_KEY "sk-sg-your-key"`.
     - **macOS**: press `Command + Space`, open `Terminal`, and run: `echo 'export SINOGATE_API_KEY="sk-sg-your-key"' >> ~/.zshrc && source ~/.zshrc`
     - **Linux**: open Terminal and run: `echo 'export SINOGATE_API_KEY="sk-sg-your-key"' >> ~/.bashrc && source ~/.bashrc` (use `~/.zshrc` for zsh)
  3. Fully quit and restart Codex, then open a new conversation and continue without making the user repeat their request.
- If a key appears in chat or an image, treat it as exposed and advise revoking it at `https://sinogate.ai/app/keys`.
