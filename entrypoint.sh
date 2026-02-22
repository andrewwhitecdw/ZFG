#!/bin/bash
set -e

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-/home/opencode/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-/home/opencode/.local/share}"

mkdir -p "$XDG_CONFIG_HOME/opencode"
mkdir -p "$XDG_DATA_HOME/opencode"

CONFIG_FILE="$XDG_CONFIG_HOME/opencode/opencode.json"
AUTH_FILE="$XDG_DATA_HOME/opencode/auth.json"

if [ -n "$OPENAI_API_KEY" ] && [ ! -f "$AUTH_FILE" ]; then
    mkdir -p "$(dirname "$AUTH_FILE")"
    printf '{"openai":{"type":"api","key":"%s"}}' "$OPENAI_API_KEY" > "$AUTH_FILE"
fi

if [ ! -f "$CONFIG_FILE" ]; then
    cat > "$CONFIG_FILE" << 'EOF'
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "openai": {
      "options": {
        "baseURL": "https://api.zukijourney.com/v1"
      }
    }
  },
  "model": "openai/zai-coding-plan/glm-5"
}
EOF
fi

exec /usr/local/bin/opencode . "$@"

