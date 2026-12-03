# SinoGate Codex Plugin (`sinogate`)

Connect Codex to SinoGate's remote Streamable HTTP MCP server (`https://sinogate.ai/mcp`) for **image generation/editing**, **video generation/editing**, **model chat**, and **multi-model comparison** with live USD pricing and server-managed defaults. No local Node.js, `npx`, API key, or environment variable setup required.

## What's Included

- **Remote MCP configuration**: `plugins/sinogate/.mcp.json` (`https://sinogate.ai/mcp`, authenticated via **OAuth 2.1 + PKCE** auto-discovery)
- **Image generation & editing skill**: `plugins/sinogate/skills/sinogate-image/SKILL.md`
  - Reads live model capabilities, `image_options.sizes`, USD pricing, and `recommended_default` from the server; supports text-to-image and reference-image editing with fast HTTPS URL reuse and local auto-save
- **Video generation & editing skill**: `plugins/sinogate/skills/sinogate-video/SKILL.md`
  - Reads live `video_options` (`durations`, `ratios`, `resolutions`, `supports_reference_video`, `supports_audio`, `default_audio`) and USD pricing; supports text-to-video, image-to-video, and reference-video editing (`reference_videos`)

## Quick Start (2 Steps)

### 1. Add the Marketplace & Install `sinogate`

Import `https://github.com/sinogate-hq/codex-plugin-sinogate` in Codex Plugins, or run:

```bash
codex plugin marketplace add sinogate-hq/codex-plugin-sinogate
```

Then install and enable **`sinogate`**.

### 2. Sign In with OAuth 2.1

When you enable the plugin or invoke SinoGate for the first time, Codex opens your browser to the SinoGate OAuth consent page:

1. Sign in to your SinoGate account (or create one on the spot).
2. Click **Approve** to authorize Codex, then return to Codex and start generating.

> Authorization automatically creates an `MCP OAuth: Codex` entry under [SinoGate API Keys](https://sinogate.ai/app/keys), where you can monitor usage, set a spend cap, or revoke access at any time. Never paste API keys or OAuth tokens into chat.

## Example Prompts

- **Text-to-image**: `Generate a 2K editorial illustration of a futuristic library with SinoGate`
- **Image edit**: `Change the lighting to warm sunset while keeping the composition`
- **Text-to-video**: `Generate a 5-second vertical 9:16 cyberpunk rain street video with SinoGate`
- **Video edit**: `Keep the motion and framing from the video, and change the jacket to red`
