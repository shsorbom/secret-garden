#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="mumble-server"
COMPOSE_FILE="docker-compose.yml"
ENV_FILE=".env"
BOT_CONFIG_DIR="botamusique"
BOT_CONFIG_FILE="${BOT_CONFIG_DIR}/config.ini"

print_header() {
  echo "🎵 Setting up Mumble + Botamusique + Tailscale"
}

ensure_env() {
  if [[ -f "$ENV_FILE" ]]; then
    echo "✅ .env already exists, skipping."
    return
  fi

  cat > "$ENV_FILE" <<EOF
MUMBLE_SUPERUSER_PASSWORD=
TS_AUTHKEY=
EOF

  echo "📝 .env created"
}

ensure_bot_config() {
  if [[ -f "$BOT_CONFIG_FILE" ]]; then
    echo "✅ Botamusique config.ini already exists, skipping."
    return
  fi

  mkdir -p "$BOT_CONFIG_DIR"

  cat > "$BOT_CONFIG_FILE" <<'EOF'
[bot]
name = Botamusique
comment = Music bot
channel = Root
autoconnect = true

[server]
host = mumble
port = 64738
username = Botamusique
password =

[webinterface]
enabled = true
host = 0.0.0.0
port = 8181

[media]
volume = 0.25

[update]
enabled = false
EOF

  echo "📝 Botamusique config.ini created (updater disabled)"
}

write_compose() {
  cat > "$COMPOSE_FILE" <<'EOF'
services:
  tailscale-mumble:
    image: tailscale/tailscale:stable
    container_name: tailscale-mumble
    hostname: mumble-bot
    env_file:
      - .env
    environment:
      - TS_AUTHKEY=${TS_AUTHKEY}
      - TS_STATE_DIR=/var/lib/tailscale
    volumes:
      - tailscale-state:/var/lib/tailscale
      - /dev/net/tun:/dev/net/tun
    cap_add:
      - NET_ADMIN
      - SYS_MODULE
    restart: unless-stopped

  mumble:
    image: mumblevoip/mumble-server:latest
    network_mode: service:tailscale-mumble
    depends_on:
      - tailscale-mumble
    environment:
      - MUMBLE_SUPERUSER_PASSWORD=${MUMBLE_SUPERUSER_PASSWORD}
    restart: unless-stopped

  botamusique:
    image: azlux/botamusique:latest
    network_mode: service:tailscale-mumble
    depends_on:
      - mumble
    volumes:
      - ./botamusique:/config
    restart: unless-stopped

volumes:
  tailscale-state:
EOF

  echo "📝 Compose file written"
}

deploy() {
  print_header
  ensure_env
  ensure_bot_config
  write_compose

  echo "🛑 Stopping existing containers..."
  docker compose -p "$PROJECT_NAME" down || true

  echo "🚀 Starting stack..."
  docker compose -p "$PROJECT_NAME" up -d

  echo "⏳ Waiting for Tailscale to initialize..."
  sleep 5

  echo "✅ Deploy complete."
}

down() {
  print_header
  docker compose -p "$PROJECT_NAME" down
  echo "🛑 Stack stopped."
}

status() {
  print_header
  docker compose -p "$PROJECT_NAME" ps

  echo
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "🎉 Botamusique Status Summary"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  TS_IP=$(docker inspect tailscale-mumble \
    --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' 2>/dev/null || true)

  if [[ -n "$TS_IP" ]]; then
    echo "🔗 Tailscale IP:"
    echo "   $TS_IP"
    echo
    echo "🌐 Bot Web Interface:"
    echo "   http://$TS_IP:8181"
  else
    echo "⚠️  Tailscale not running"
  fi

  echo
  echo "🎧 Mumble Voice Port: 64738"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

case "${1:-}" in
  --deploy)
    deploy
    ;;
  --down)
    down
    ;;
  --status)
    status
    ;;
  *)
    echo "Usage: $0 --deploy | --down | --status"
    exit 1
    ;;
esac
