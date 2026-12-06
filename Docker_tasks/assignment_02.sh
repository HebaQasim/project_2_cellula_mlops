#!/bin/bash
# Assignment 02 - Pull and inspect an image
# Run it from the Docker_tasks folder: bash assignment_02.sh

# Three useful pieces of information from inspect:
# 1. ExposedPorts: 80/tcp - nginx listens on port 80 inside the container.
#    EXPOSE only documents the port; to reach it from my machine I still have to publish it with -p.
# 2. Env: NGINX_VERSION=1.31.10, and "1~trixie" in the release names shows the base system is Debian trixie.
# 3. Cmd: nginx -g "daemon off;" - nginx runs in the foreground, so the container keeps running.
# The image has 7 layers. history shows that only the steps that change files
# (the Debian base, RUN and COPY) make layers; ENV, EXPOSE and CMD only change the config (0B).

echo "===== Find the official Nginx image on Docker Hub ====="
docker search --filter is-official=true nginx

echo "===== Pull the latest version ====="
docker pull nginx:latest

echo "===== Images stored locally ====="
docker images

echo "===== Full inspect output ====="
docker image inspect nginx

echo "===== Exposed ports ====="
docker image inspect nginx --format '{{.Config.ExposedPorts}}'

echo "===== Environment variables ====="
docker image inspect nginx --format '{{.Config.Env}}'

echo "===== Default command ====="
docker image inspect nginx --format '{{.Config.Cmd}}'

echo "===== Number of layers ====="
docker image inspect nginx --format '{{len .RootFS.Layers}}'

echo "===== Layer history ====="
docker image history nginx