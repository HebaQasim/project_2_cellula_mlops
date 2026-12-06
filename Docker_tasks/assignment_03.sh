#!/bin/bash
# Assignment 03 - Run your first container
# Run it from the Docker_tasks folder: bash assignment_03.sh

# Image vs container:
# An image is a read-only template made of layers, like a class in Java.
# A container is a running instance of an image, like an object: Docker adds a thin
# writable layer on top of the image layers and starts the image's Cmd as the main process.
# Many containers can come from one image, and changes in a container never change the image.
# Proof from the logs: after stop and start, 10-listen-on-ipv6 says "already enabled",
# because the file it changed is still in this container's writable layer.

# Remove my-nginx if it is left from an earlier run, so the name is free
docker rm -f my-nginx 2>/dev/null

echo "===== Start nginx in detached mode with a clear name ====="
docker run -d --name my-nginx nginx
sleep 2

echo "===== Running containers ====="
docker ps

echo "===== Logs ====="
docker logs my-nginx

echo "===== Is it still running? ====="
docker container inspect my-nginx --format '{{.State.Status}}'

echo "===== Stop the container ====="
docker stop my-nginx

echo "===== All containers, including stopped ones ====="
docker ps -a

echo "===== Start it again ====="
docker start my-nginx
sleep 2

echo "===== Running again ====="
docker ps

echo "===== Logs after the restart ====="
docker logs my-nginx