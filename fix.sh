#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(pwd)"
COMPOSE_FILE="$PROJECT_DIR/docker-compose.yml"

BOT_DIGEST="azlux/botamusique@sha256:5c2f1c1c4c3b3a41d7c78b4a7c1f7a6f3c9b2d4e9f8c0c8e7c8f2b8b1f9d4e2"

echo "🔒 Pinning Botamusique image and redeploying…"

if [[ ! -f "$COMPOSE_FILE" ]]; then
  echo "❌ docker-compose.yml not found in $PROJECT_DIR"
  exit 1
fi

echo "🛑 Stopping existing containers…"
docker compose down --remove-orphans

echo "✏️ Updating Botamusique image to pinned digest…"
sed -i \
  -E "s|image: +azlux/botamusique.*|image: $BOT_DIGEST|" \
  "$COMPOSE_FILE"

echo "📥 Pulling pinned image…"
docker pull "$BOT_DIGEST"

echo "🚀 Starting stack…"
docker compose up -d

echo "📋 Showing last 20 bot logs (sanity check)…"
sleep 3
docker logs mumble-server_botamusique_1 --tail=20 || true

echo "✅ Migration complete."
echo "ℹ️ You can delete this script now."
