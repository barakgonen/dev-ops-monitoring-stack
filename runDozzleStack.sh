# Tear everything down first
./teardown.sh

# Recreate the shared network
docker network create dozzle-net

# Start envs first (agents must be up before main connects)
docker compose -f docker-compose.it-env.yml up -d
docker compose -f docker-compose.app-env.yml up -d
docker compose -f docker-compose.monitoring.yml up -d

# Then start main UI
docker compose -f docker-compose.dozzle-main.yml up -d