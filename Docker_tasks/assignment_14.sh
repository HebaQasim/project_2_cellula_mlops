#!/bin/bash
# Assignment 14 - Write a Docker Compose file
# Run it from the Docker_tasks folder: bash assignment_14.sh
# Files: assignment_14/compose.yaml, Dockerfile, main.py (FastAPI) and requirements.txt

# How Compose simplifies multi-container environments:
# Without Compose, each container needs its own long docker run command (build, -p, -e, -v, --network),
# typed in the right order every time. With Compose, all of that is written once in compose.yaml:
#   build: .            -> docker build (the image is named hello-compose:1.0)
#   ports: "8000:8000"  -> -p 8000:8000
#   environment         -> -e APP_NAME=hello-compose
# One command starts everything (up) and one command removes everything (down),
# and the file goes into Git, so the whole team runs the same setup.
# Compose also creates a network for the project (assignment_14_default), so in a project with
# more services they reach each other by service name, for example http://ollama:11434.
# stop keeps the containers and the network; down removes them (the image stays).

cd assignment_14

echo "===== The Compose file ====="
cat compose.yaml

echo "===== Build and start the service in detached mode ====="
docker compose up -d --build
sleep 2

echo "===== Status ====="
docker compose ps

echo "===== The app answers on host port 8000 ====="
curl -s localhost:8000
echo
curl -s localhost:8000/health
echo

echo "===== Logs ====="
docker compose logs

echo "===== The network Compose created ====="
docker network ls

echo "===== Stop the service ====="
docker compose stop
docker compose ps -a

echo "===== down removes the containers and the network ====="
docker compose down
docker compose ps -a
docker network ls

cd ..