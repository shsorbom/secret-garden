#!/usr/bin/env bash
set -e

HOST="localhost"
PORT="64738"
RETRY_SECONDS="${BOT_RETRY_SECONDS:-5}"
MAX_RETRIES="${BOT_MAX_RETRIES:-0}"

echo "⏳ Waiting for Mumble server at $HOST:$PORT..."

COUNT=0
while true; do
  if nc -z "$HOST" "$PORT"; then
    echo "✅ Mumble is reachable!"
    exec "$@"
  fi

  COUNT=$((COUNT + 1))
  if [ "$MAX_RETRIES" -ne 0 ] && [ "$COUNT" -ge "$MAX_RETRIES" ]; then
    echo "❌ Mumble not reachable after $COUNT attempts"
    exit 1
  fi

  sleep "$RETRY_SECONDS"
done
