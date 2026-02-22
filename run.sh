#!/bin/bash
set -e

IMAGE_NAME="${IMAGE_NAME:-only-opencode}"
CONFIG_DIR="${CONFIG_DIR:-$HOME/code/personal/dotfiles/conf/opencode}"
WORK_DIR="${WORK_DIR:-$(pwd)}"

if [ -z "$ZAI_API_KEY" ]; then
    echo "Error: ZAI_API_KEY is not set"
    echo "Please set it with: export ZAI_API_KEY='your-key'"
    exit 1
fi

cd "$(dirname "$0")"

exec docker run -it --rm \
    -v "$WORK_DIR:/workspace" \
    -e "OPENAI_API_KEY=$ZAI_API_KEY" \
    -e "OPENAI_BASE_URL=https://api.zukijourney.com/v1" \
    -w /workspace \
    "$IMAGE_NAME"
