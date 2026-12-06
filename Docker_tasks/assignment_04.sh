#!/bin/bash
# Assignment 04 - Publish a container port
# Run it from the Docker_tasks folder: bash assignment_04.sh

# Host port vs container port:
# -p HOST_PORT:CONTAINER_PORT, for example -p 8080:80.
# The container port (80) is where nginx listens inside the container. It is fixed by the image
# (EXPOSE 80), and every container has its own network, so many containers can use 80 at the same time.
# The host port (8080) is a port on my machine that I choose. Docker forwards the requests that reach it
# to the container port. One host port can only be used by one container at a time.
# EXPOSE alone does not publish the port: without -p the browser cannot reach the container.

# Remove the containers if they are left from an earlier run
docker rm -f web-8080 web-9090 2>/dev/null

echo "===== Run nginx with host port 8080 mapped to container port 80 ====="
docker run -d --name web-8080 -p 8080:80 nginx
sleep 2
docker ps

echo "===== Request through host port 8080 ====="
curl -I localhost:8080
curl -s localhost:8080 | grep "<title>"

echo "===== The last requests in the nginx logs ====="
docker logs --tail 2 web-8080

echo "===== Stop and remove the container ====="
docker stop web-8080
docker rm web-8080

echo "===== Port 8080 is closed now ====="
curl -I localhost:8080

echo "===== Repeat with host port 9090 ====="
docker run -d --name web-9090 -p 9090:80 nginx
sleep 2
docker ps
curl -I localhost:9090
curl -s localhost:9090 | grep "<title>"