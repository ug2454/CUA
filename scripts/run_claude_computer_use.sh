#!/usr/bin/env bash
# Convenience wrapper around anthropic's official computer-use-demo container.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
LOCAL_CLAUDE_DEMO_DIR="${CLAUDE_LOCAL_DEMO_DIR:-${REPO_ROOT}/claude-quickstarts/computer-use-demo}"

IMAGE="${CLAUDE_COMPUTER_USE_IMAGE:-ghcr.io/anthropics/anthropic-quickstarts:computer-use-demo-latest}"
PROVIDER="${API_PROVIDER:-anthropic}"
WIDTH="${WIDTH:-1280}"
HEIGHT="${HEIGHT:-720}"
VNC_PORT="${VNC_PORT:-5900}"
STREAMLIT_PORT="${STREAMLIT_PORT:-8501}"
DESKTOP_PORT="${DESKTOP_PORT:-6080}"
APP_PORT="${APP_PORT:-8080}"

case "$PROVIDER" in
  anthropic)
    : "${ANTHROPIC_API_KEY:?Set ANTHROPIC_API_KEY in your shell or scripts/.env}"
    ENV_FLAGS=("-e" "ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}")
    ;;
  bedrock)
    : "${AWS_REGION:?Set AWS_REGION for Bedrock}" 
    ENV_FLAGS=(
      "-e" "API_PROVIDER=bedrock"
      "-e" "AWS_REGION=${AWS_REGION}"
    )
    [[ -n "${AWS_PROFILE:-}" ]] && ENV_FLAGS+=("-e" "AWS_PROFILE=${AWS_PROFILE}" )
    [[ -n "${AWS_ACCESS_KEY_ID:-}" ]] && ENV_FLAGS+=(
      "-e" "AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID}"
      "-e" "AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY:?Set AWS_SECRET_ACCESS_KEY}" 
      "-e" "AWS_SESSION_TOKEN=${AWS_SESSION_TOKEN:?Set AWS_SESSION_TOKEN}" 
    )
    ;;
  vertex)
    : "${CLOUD_ML_REGION:?Set CLOUD_ML_REGION}" 
    : "${ANTHROPIC_VERTEX_PROJECT_ID:?Set ANTHROPIC_VERTEX_PROJECT_ID}"
    ENV_FLAGS=(
      "-e" "API_PROVIDER=vertex"
      "-e" "CLOUD_ML_REGION=${CLOUD_ML_REGION}"
      "-e" "ANTHROPIC_VERTEX_PROJECT_ID=${ANTHROPIC_VERTEX_PROJECT_ID}"
    )
    ;;
  *)
    echo "Unsupported API_PROVIDER '${PROVIDER}'. Use anthropic, bedrock, or vertex." >&2
    exit 1
    ;;
esac

VOLUME_FLAGS=("-v" "${HOME}/.anthropic:/home/computeruse/.anthropic")
if [[ "$PROVIDER" == "bedrock" ]]; then
  VOLUME_FLAGS+=("-v" "${HOME}/.aws:/home/computeruse/.aws")
elif [[ "$PROVIDER" == "vertex" ]]; then
  VOLUME_FLAGS+=("-v" "${HOME}/.config/gcloud/application_default_credentials.json:/home/computeruse/.config/gcloud/application_default_credentials.json")
fi

if [[ -d "${LOCAL_CLAUDE_DEMO_DIR}/computer_use_demo" ]]; then
  HOST_DEMO_DIR="$(cd -- "${LOCAL_CLAUDE_DEMO_DIR}/computer_use_demo" && pwd)"
  VOLUME_FLAGS+=("-v" "${HOST_DEMO_DIR}:/home/computeruse/computer_use_demo")
  echo "Mounting local computer_use_demo from ${HOST_DEMO_DIR}" >&2
fi

PORT_FLAGS=(
  "-p" "${VNC_PORT}:5900"
  "-p" "${STREAMLIT_PORT}:8501"
  "-p" "${DESKTOP_PORT}:6080"
  "-p" "${APP_PORT}:8080"
)

exec docker run \
  "${ENV_FLAGS[@]}" \
  "${VOLUME_FLAGS[@]}" \
  "${PORT_FLAGS[@]}" \
  -e WIDTH="${WIDTH}" \
  -e HEIGHT="${HEIGHT}" \
  -it "${IMAGE}" "$@"
