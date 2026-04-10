#!/bin/bash
set -e

ENV_FILE=".env"

# Load current .env values
source "$ENV_FILE"

echo "╔══════════════════════════════════════════════╗"
echo "║     Docker Environment Startup Script        ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ── Step 0: Ensure shared network exists ──────────────────────────────────────
echo "→ [0/4] Checking shared Docker network..."
if ! docker network inspect dozzle-net &>/dev/null; then
  docker network create dozzle-net
  echo "  ✅ Network 'dozzle-net' created."
else
  echo "  ✅ Network 'dozzle-net' already exists — skipping."
fi
echo ""

# ── Step 1: Encryption key ────────────────────────────────────────────────────
echo "→ [1/5] Checking Dockhand encryption key..."
if [[ -z "$DOCKHAND_ENCRYPTION_KEY" ]]; then
  ENCRYPTION_KEY=$(openssl rand -hex 32)
  sed -i '' "s|DOCKHAND_ENCRYPTION_KEY=.*|DOCKHAND_ENCRYPTION_KEY=${ENCRYPTION_KEY}|" "$ENV_FILE"
  echo "  ✅ New encryption key generated and saved to $ENV_FILE"
else
  echo "  ✅ Encryption key already set — skipping."
fi
echo ""

# ── Step 2: Start monitoring stack ────────────────────────────────────────────
echo "→ [2/5] Starting monitoring stack (Dockhand, Dozzle, Homepage...)..."
docker compose -f docker-compose.it-env.yml up -d
docker compose -f docker-compose.monitoring.yml up -d
echo "  ✅ Monitoring stack is up."
echo ""

# ── Step 3: Hawser tokens ─────────────────────────────────────────────────────
echo "→ [3/5] Checking Hawser tokens..."

TOKEN_IT_SET=true
TOKEN_APP_SET=true

if [[ -z "$HAWSER_TOKEN_IT" ]]; then
  TOKEN_IT_SET=false
fi
if [[ -z "$HAWSER_TOKEN_APP" ]]; then
  TOKEN_APP_SET=false
fi

if $TOKEN_IT_SET && $TOKEN_APP_SET; then
  echo "  ✅ Both tokens already set in $ENV_FILE — skipping UI step."
else
  echo ""
  if ! $TOKEN_IT_SET; then
    echo "  ┌─────────────────────────────────────────────────────────┐"
    echo "  │  Open Dockhand:  http://localhost:3002                  │"
    echo "  │  Settings > Environments > Add Environment              │"
    echo "  │  Name: 'IT Environment'  |  Type: Hawser (Standard)    │"
    echo "  │  Copy the generated token                               │"
    echo "  └─────────────────────────────────────────────────────────┘"
    echo ""
    while true; do
      read -rp "  Paste HAWSER_TOKEN_IT: " INPUT_TOKEN_IT
      if [[ -n "$INPUT_TOKEN_IT" ]]; then break; fi
      echo "  ⚠️  Token cannot be empty. Please try again."
    done
    sed -i '' "s|HAWSER_TOKEN_IT=.*|HAWSER_TOKEN_IT=${INPUT_TOKEN_IT}|" "$ENV_FILE"
    echo "  ✅ IT token saved."
    echo ""
  else
    echo "  ✅ HAWSER_TOKEN_IT already set — skipping."
  fi

  if ! $TOKEN_APP_SET; then
    echo "  ┌─────────────────────────────────────────────────────────┐"
    echo "  │  Back in Dockhand: Add a second environment             │"
    echo "  │  Name: 'App Environment'  |  Type: Hawser (Standard)   │"
    echo "  │  Copy the generated token                               │"
    echo "  └─────────────────────────────────────────────────────────┘"
    echo ""
    while true; do
      read -rp "  Paste HAWSER_TOKEN_APP: " INPUT_TOKEN_APP
      if [[ -n "$INPUT_TOKEN_APP" ]]; then break; fi
      echo "  ⚠️  Token cannot be empty. Please try again."
    done
    sed -i '' "s|HAWSER_TOKEN_APP=.*|HAWSER_TOKEN_APP=${INPUT_TOKEN_APP}|" "$ENV_FILE"
    echo "  ✅ App token saved."
  else
    echo "  ✅ HAWSER_TOKEN_APP already set — skipping."
  fi
fi
echo ""

# ── Step 4: Start IT and App environments ─────────────────────────────────────
echo "→ [5/5] Starting IT and App environments..."
docker compose -f docker-compose.it-env.yml up -d
docker compose -f docker-compose.app-env.yml up -d
echo ""

echo "╔══════════════════════════════════════════════╗"
echo "║           ✅ All stacks are running!          ║"
echo "╠══════════════════════════════════════════════╣"
echo "║  Dockhand    →  http://localhost:3002         ║"
echo "║  Dozzle      →  http://localhost:8080         ║"
echo "║  Homepage    →  http://localhost:3001         ║"
echo "║  Mongo UI    →  http://localhost:8081         ║"
echo "║  RedisInsight → http://localhost:5540         ║"
echo "╚══════════════════════════════════════════════╝"