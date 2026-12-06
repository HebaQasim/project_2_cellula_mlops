#!/bin/bash
# Assignment 13 - Connect containers with a user-defined network
# Run it from the Docker_tasks folder: bash assignment_13.sh

# How user-defined networks work:
# Every container gets its own IP on a Docker network, and the IP can change when the container is recreated.
# On a user-defined network, Docker runs a built-in DNS server (127.0.0.11 inside each container)
# that knows the name and the current IP of every container on that network.
# So the client reaches the web server with http://web without knowing its IP, and without -p,
# because both containers are inside the same Docker network.
# The default "bridge" network has no name resolution, so the same request there fails with "bad address".
# Containers on different networks are also isolated from each other.
# Note: the alpine nslookup tool adds my home network's "lan" search domain and prints NXDOMAIN,
# so ping is used here to show the name lookup.

# Remove the container and the network if they are left from an earlier run
docker rm -f web 2>/dev/null
docker network rm my-net 2>/dev/null

echo "===== Create a user-defined bridge network ====="
docker network create my-net
docker network ls

echo "===== Run the web server on it, without publishing a port ====="
docker run -d --name web --network my-net nginx
sleep 2
docker ps --filter name=web

echo "===== The network and the container's IP ====="
docker network inspect my-net

echo "===== The client finds web by its name ====="
docker run --rm --network my-net alpine ping -c 1 web

echo "===== The client gets the page from http://web ====="
docker run --rm --network my-net alpine wget -qO- http://web

echo "===== A client on the default bridge network cannot find web ====="
docker run --rm alpine wget -qO- http://web

echo "===== Clean up ====="
docker rm -f web
docker network rm my-net