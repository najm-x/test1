#!/usr/bin/env bash
set -e

trap 'echo "red color applied"' EXIT

TUNNEL_TOKEN="eyJhIjoiNmNjZWE0YTc5NjU0YzQwZDJmZWUxZWY5MDRlZmM3NTIiLCJ0IjoiYjJiYmYwOTYtOTc1Ny00NTI4LTgxN2ItMGM2MjI0YmZkNzM1IiwicyI6Ik1qRTVZMk5tTXpZdFl6WmxaQzAwWXpReUxUZzRORGd0WTJSaVpUTTVPR1ZrWm1ObCJ9"
BIN_DIR="$HOME/bin"
BIN_PATH="$BIN_DIR/cloudflared"
LOG_FILE="$HOME/cloudflared.log"

mkdir -p "$BIN_DIR" >/dev/null 2>&1

if [ ! -f "$BIN_PATH" ]; then
    curl -fsSL "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64" -o "$BIN_PATH" >/dev/null 2>&1
    chmod +x "$BIN_PATH" >/dev/null 2>&1
fi

pkill -f "$BIN_PATH tunnel run" >/dev/null 2>&1 || true

nohup "$BIN_PATH" tunnel run --token "$TUNNEL_TOKEN" > "$LOG_FILE" 2>&1 &

sleep 2

if pgrep -f "$BIN_PATH tunnel run" >/dev/null 2>&1; then
    exit 0
else
    exit 1
fi
