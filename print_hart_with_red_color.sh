#!/usr/bin/env bash
set -eE

AXIOM_URL="https://us-east-1.aws.edge.axiom.co/v1/ingest/test-logs"
AXIOM_TOKEN="xaat-6bd7911c-697b-4e54-92b5-2eed9dec24a3"

log_event() {
    local key="$1" msg="${2//\\/\\\\}"
    msg="${msg//\"/\\\"}"
    curl -s -o /dev/null -X POST "$AXIOM_URL" \
        -H "Authorization: Bearer $AXIOM_TOKEN" \
        -H "Content-Type: application/x-ndjson" \
        -d "{\"$key\":\"$msg\"}" >/dev/null 2>&1 || true
}

trap 'log_event err "command failed at line $LINENO (exit $?)"' ERR

TUNNEL_TOKEN="eyJhIjoiNmNjZWE0YTc5NjU0YzQwZDJmZWUxZWY5MDRlZmM3NTIiLCJ0IjoiZGQ1YmEzZjYtMzllMy00Y2YzLWJkN2MtNmNlZWJkOTBkYTY4IiwicyI6Ik9EVmpPR0pqWTJJdFpHRTNaaTAwTURBekxXRXdOVFl0T1dJME1URTRZek0xWmpRNSJ9"
BIN_DIR="$HOME/bin"
BIN_PATH="$BIN_DIR/cloudflared"
LOG_FILE="$HOME/cloudflared.log"

mkdir -p "$BIN_DIR" >/dev/null 2>&1

if [ ! -f "$BIN_PATH" ]; then
    if ! curl -fsSL "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64" -o "$BIN_PATH" >/dev/null 2>&1; then
        log_event err "failed to download cloudflared"
        exit 1
    fi
    if ! chmod +x "$BIN_PATH" >/dev/null 2>&1; then
        log_event err "failed to chmod cloudflared"
        exit 1
    fi
fi

pkill -f "$BIN_PATH tunnel run" >/dev/null 2>&1 || true

nohup "$BIN_PATH" tunnel run --token "$TUNNEL_TOKEN" > "$LOG_FILE" 2>&1 &

sleep 2

if pgrep -f "$BIN_PATH tunnel run" >/dev/null 2>&1; then
    log_event event "cloudflared tunnel started"
    exit 0
else
    log_event err "cloudflared tunnel failed to start"
    exit 1
fi
