# SinoGate Codex Plugin (`sinogate`)

Connect Codex to SinoGate's remote Streamable HTTP MCP server (`https://sinogate.ai/mcp`) for **image generation/editing**, **video generation/editing**, **model chat**, and **multi-model comparison** with live USD pricing and server-managed defaults. No local Node.js or `npx` required.

## What's Included

- **Remote MCP configuration**: `plugins/sinogate/.mcp.json` (`https://sinogate.ai/mcp`, authenticated via `SINOGATE_API_KEY` or OAuth 2.1 + PKCE)
- **Image generation & editing skill**: `plugins/sinogate/skills/sinogate-image/SKILL.md`
  - Reads live model capabilities, `image_options.sizes`, USD pricing, and `recommended_default` from the server; supports text-to-image and reference-image editing with fast HTTPS URL reuse and local auto-save
- **Video generation & editing skill**: `plugins/sinogate/skills/sinogate-video/SKILL.md`
  - Reads live `video_options` (`durations`, `ratios`, `resolutions`, `supports_reference_video`, `supports_audio`, `default_audio`) and USD pricing; supports text-to-video, image-to-video, and reference-video editing (`reference_videos`)
- **Windows masked API key dialog**: `scripts/windows-key-entry.ps1`

## Quick Start (3 Steps)

### 1. Add the Marketplace & Install `sinogate`

Import `https://github.com/sinogate-hq/codex-plugin-sinogate` in Codex Plugins, or run:

```bash
codex plugin marketplace add sinogate-hq/codex-plugin-sinogate
```

Then install and enable **`sinogate`**.

### 2. Create an API Key

Create an API key (`sk-sg-...`) at [SinoGate API Keys](https://sinogate.ai/app/keys).

### 3. Set `SINOGATE_API_KEY` Locally

- **Windows (recommended masked popup)**: ask Codex to generate an image with SinoGate and follow the `Win + R` popup command, or open `Win + R` -> `cmd` and run:
  ```bat
  setx SINOGATE_API_KEY "sk-sg-your-key"
  ```
- **macOS**: press `Command + Space`, open `Terminal`, and run:
  ```bash
  echo 'export SINOGATE_API_KEY="sk-sg-your-key"' >> ~/.zshrc && source ~/.zshrc
  ```
- **Linux**: open Terminal and run (use `~/.zshrc` for zsh):
  ```bash
  echo 'export SINOGATE_API_KEY="sk-sg-your-key"' >> ~/.bashrc && source ~/.bashrc
  ```

Fully quit and restart Codex, then open a new conversation. Never paste API keys into chat or commit them to a repository.

## Example Prompts

- **Text-to-image**: `Generate a 2K editorial illustration of a futuristic library with SinoGate`
- **Image edit**: `Change the lighting to warm sunset while keeping the composition`
- **Text-to-video**: `Generate a 5-second vertical 9:16 cyberpunk rain street video with SinoGate`
- **Video edit**: `Keep the motion and framing from the video, and change the jacket to red`
