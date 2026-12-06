#!/bin/bash
# Assignment 07 - Work with Docker volumes
# Run it from the Docker_tasks folder: bash assignment_07.sh

# Data persistence:
# Files written inside a container go to its writable layer, which is deleted with docker rm
# (in Assignment 05, note.txt was lost this way).
# A named volume is storage managed by Docker outside every container, under /var/lib/docker/volumes.
# -v my-data:/data mounts it at /data, so files written there go to the volume, not to the container.
# When the container is removed the volume stays, and a new container that mounts it sees the same files.
# This is how databases, uploaded files or downloaded models survive when a container is replaced.

# Start clean: remove the container and the volume if they are left from an earlier run
docker rm -f writer 2>/dev/null
docker volume rm my-data 2>/dev/null

echo "===== Create a named volume ====="
docker volume create my-data
docker volume ls

echo "===== Inspect the volume ====="
docker volume inspect my-data

echo "===== First container: mount the volume at /data and write a file ====="
docker run --name writer -v my-data:/data ubuntu bash -c 'echo "saved by the first container" > /data/note.txt; cat /data/note.txt'

echo "===== The mount in the container configuration ====="
docker container inspect writer --format '{{json .Mounts}}'

echo "===== Remove the first container ====="
docker rm writer

echo "===== Second container: same volume, the file is still there ====="
docker run --rm -v my-data:/data ubuntu bash -c 'cat /data/note.txt; echo "added by the second container" >> /data/note.txt; cat /data/note.txt'

echo "===== The file on my machine, outside any container (needs sudo) ====="
sudo cat /var/lib/docker/volumes/my-data/_data/note.txt