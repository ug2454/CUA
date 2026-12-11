# Claude Computer Use Launcher

This repo is now a thin wrapper around [Anthropic's official computer-use demo](https://github.com/anthropics/claude-quickstarts/tree/main/computer-use-demo). Instead of calling OpenAI's Responses API, we proxy to the Claude container that bundles the desktop, Streamlit UI, and tool implementations needed for Claude's computer-use beta.

The `claude-quickstarts/` folder in this repo tracks the upstream sources. When present, the launcher mounts `claude-quickstarts/computer-use-demo/computer_use_demo` into the container so you automatically pick up local patches (for example, our temporary shim for the missing `EditTool20250429` class).

## Prerequisites

- Docker 24+
- An Anthropic API key with computer-use access (`ANTHROPIC_API_KEY`)
- (Optional) AWS or Google Cloud credentials if you want to use the Bedrock or Vertex providers instead of Anthropic's direct API

## Quick start (Anthropic API)

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
./scripts/run_claude_computer_use.sh
```

The script pulls `ghcr.io/anthropics/anthropic-quickstarts:computer-use-demo-latest`, mounts `~/.anthropic` to persist settings, and publishes all required ports:

- `8080` → combined Streamlit + remote desktop UI
- `8501` → Streamlit UI only
- `6080` → browser-based VNC desktop
- `5900` → direct VNC (e.g., Screen Sharing.app)

Open [http://localhost:8080](http://localhost:8080) to watch Claude operate the VM, upload instructions, and manage sessions exactly like the upstream demo.

## Switching providers

Set `API_PROVIDER` before running the script:

```bash
# Bedrock example
env API_PROVIDER=bedrock AWS_PROFILE=my-profile AWS_REGION=us-west-2 \
  ./scripts/run_claude_computer_use.sh

# Vertex example
env API_PROVIDER=vertex CLOUD_ML_REGION=us-central1 ANTHROPIC_VERTEX_PROJECT_ID=my-project \
  ./scripts/run_claude_computer_use.sh
```

The wrapper automatically mounts `~/.aws` or your GCP Application Default Credentials for the respective providers. See the upstream README for advanced auth scenarios.

## Customizing screen size and ports

Override the defaults via environment variables:

```bash
WIDTH=1920 HEIGHT=1080 STREAMLIT_PORT=9000 ./scripts/run_claude_computer_use.sh
```

| Variable | Description | Default |
| --- | --- | --- |
| `WIDTH` / `HEIGHT` | Remote desktop resolution | `1280` / `720` |
| `VNC_PORT` | Host port for raw VNC | `5900` |
| `STREAMLIT_PORT` | Host port for Streamlit-only UI | `8501` |
| `DESKTOP_PORT` | Host port for browser-based VNC (`/vnc.html`) | `6080` |
| `APP_PORT` | Host port for combined chat + desktop UI | `8080` |
| `CLAUDE_COMPUTER_USE_IMAGE` | Container image tag | `ghcr.io/anthropics/anthropic-quickstarts:computer-use-demo-latest` |

Any extra arguments passed to the script are forwarded to `docker run`, so you can append `--pull always`, `--name claude-computer-use`, etc.

## .env helper

You can still keep secrets in `scripts/.env` (ignored by git) and load them manually before launching:

```bash
set -a
source scripts/.env
set +a
./scripts/run_claude_computer_use.sh
```

## Updating to new Anthropic releases

Anthropic periodically ships new computer-use tool versions and models. To stay current, simply update the container tag:

```bash
CLAUDE_COMPUTER_USE_IMAGE=ghcr.io/anthropics/anthropic-quickstarts:computer-use-demo-2025-02-20 \
  ./scripts/run_claude_computer_use.sh
```

Because the container includes Streamlit, VNC, Firefox ESR, and the tool implementations, no Python dependencies are installed in this repo anymore.
