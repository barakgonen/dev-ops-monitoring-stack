#!/bin/bash

echo "🛑 Tearing down all Dozzle simulation environments..."

echo ""
echo "→ Stopping App environment..."
docker compose -f docker-compose.app-env.yml down --remove-orphans -v

echo ""
echo "→ Stopping IT environment..."
docker compose -f docker-compose.it-env.yml down --remove-orphans -v

echo ""
echo "→ Stopping Devops monitoring tools environment..."
docker compose -f docker-compose.monitoring.yml down --remove-orphans -v

echo ""
echo "→ Stopping Dozzle main UI..."
docker compose -f docker-compose.dozzle-main.yml down --remove-orphans -v

echo ""
echo "→ Removing shared network..."
docker network rm dozzle-net 2>/dev/null && echo "  Network 'dozzle-net' removed." || echo "  Network 'dozzle-net' already gone, skipping."

docker kill $(docker ps -aq)
docker rm $(docker ps -aq)

echo ""
echo "✅ All done! Everything has been torn down."