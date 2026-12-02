---
name: sinogate-video
description: Generate, edit, track, and download videos through SinoGate's API. Use when the user asks Codex to create, edit, or retrieve a video with SinoGate; uses the server-recommended default model unless the user chooses another.
---

# SinoGate Video

Use the `sinogate` MCP server (remote endpoint `https://sinogate.ai/mcp`, authenticated via OAuth 2.1 or `SINOGATE_API_KEY`) to create, edit, and retrieve videos.

## Check the MCP connection first

At the start of each video task, confirm that the `sinogate` server exposes `sinogate_list_models`, `sinogate_submit_video`, `sinogate_get_video_status`, `sinogate_list_videos`, `sinogate_cancel_video`, and `sinogate_download_video`.

## Before submitting

- Call `sinogate_list_models` with `modality: "video"` to inspect available models, USD pricing, `recommended_default`, and `video_options`.
- Validate `duration`, `ratio`, and `resolution` strictly against the selected model's `video_options`. Never infer generation support from `pricing.billing_expr` or borrow options from another model.
- When the user has not chosen a resolution, omit `resolution` to let the backend pick the model's highest supported tier.
- If the user names a model, honor it when available and compatible. If they do not name one, show up to four compatible live models, preselect `recommended_default` from `sinogate_list_models` (when present and compatible), and ask the user to accept or choose another. Include proposed duration, ratio, resolution behavior, audio setting, and USD estimate before submitting.
- For image-to-video, `image_url` accepts a base64 data URL (up to 20 MB, preferred for local/attached images) or a public HTTPS URL.
- For **video editing / follow-up modifications** (e.g. changing clothes, colors, background, or style of a video just generated in this conversation): choose a model with `video_options.supports_reference_video: true`, pass the fresh temporary HTTPS `url` from `sinogate_get_video_status` / `sinogate_download_video` directly in `reference_videos`, and refer to it as `Video 1` in the prompt. Do not combine `reference_videos` with `image_url` (first/last frame); you may combine `reference_videos` with `extra.reference_images`.
- For models with `video_options.supports_audio: true`, default to audio on unless the user asks for a silent video: when `video_options.default_audio` is `true`, omit `extra.audio` and pass `extra: { "audio": false }` only when silent is requested; when `default_audio` is `false`, pass `extra: { "audio": true }` when sound is requested.
- Save to the requested path or `outputs/sinogate-videos/` in the current workspace. Never overwrite an existing file without approval.

## Submit and retrieve

1. Call `sinogate_submit_video` once with confirmed parameters. Preserve and report the job ID.
2. Poll with `sinogate_get_video_status` until terminal (`succeeded`, `failed`, `expired`, `cancelled`). Stop after 10 minutes and give the user the job ID to resume later.
3. If submission times out before returning a job ID, call `sinogate_list_videos` before considering any retry. Never resubmit blindly.
4. On success, call `sinogate_download_video` and download from the returned HTTPS URL with `curl.exe -fsSL --connect-timeout 15 --max-time 90 -o "<target>" "<url>"` on Windows (or `curl` on macOS/Linux); do not use PowerShell `Invoke-WebRequest` and do not forward the Authorization header.
5. Report the final file path and job ID. On failure, report `error.detail` and any `hint` returned by MCP first, then error code/message and status. Do not automatically resubmit. Cancel only when asked.

## First-use setup

If `sinogate_*` tools are missing, connect via OAuth 2.1 at `https://sinogate.ai/mcp`, or set `SINOGATE_API_KEY` from `https://sinogate.ai/app/keys` (Windows: `Win + R` -> `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "<absolute path to scripts/windows-key-entry.ps1>"`, or `setx SINOGATE_API_KEY "sk-sg-your-key"`; macOS: `Command + Space` -> `Terminal` -> `echo 'export SINOGATE_API_KEY="sk-sg-your-key"' >> ~/.zshrc && source ~/.zshrc`), then fully restart Codex.
