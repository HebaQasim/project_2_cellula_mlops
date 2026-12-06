#!/bin/bash
# Assignment 08 - Share files with bind mounts
# Run it from the Docker_tasks folder: bash assignment_08.sh

# Bind mount vs named volume:
# A named volume lives in a place that Docker manages (/var/lib/docker/volumes) and is used by its name.
# A bind mount uses a folder that I choose on my machine (here Docker_tasks/site) and is used by its path.
# The container sees the same files, not a copy, so editing the file on my machine changes it
# inside the container right away, without a restart.
# Mounting over /usr/share/nginx/html hides the default welcome page, so nginx serves my folder instead.

# Remove web-bind if it is left from an earlier run
docker rm -f web-bind 2>/dev/null

echo "===== A folder on my machine with a text file ====="
mkdir -p site
echo "<h1>Version 1 from my laptop</h1>" > site/index.html
cat site/index.html

echo "===== Run nginx with the folder bind-mounted as its web root ====="
docker run -d --name web-bind -p 8080:80 -v $(pwd)/site:/usr/share/nginx/html nginx
sleep 2
curl -s localhost:8080
docker exec web-bind cat /usr/share/nginx/html/index.html

echo "===== The mount in the container configuration ====="
docker container inspect web-bind --format '{{json .Mounts}}'

echo "===== Change the file on my machine ====="
echo "<h1>Version 2, edited on my laptop</h1>" > site/index.html

echo "===== The container sees the change without a restart ====="
curl -s localhost:8080
docker exec web-bind cat /usr/share/nginx/html/index.html

echo "===== Remove the container: the file stays in my folder ====="
docker rm -f web-bind
cat site/index.html