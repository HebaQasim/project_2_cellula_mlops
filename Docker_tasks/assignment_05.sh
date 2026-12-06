#!/bin/bash
# Assignment 05 - Explore container lifecycle commands
# Run it from the Docker_tasks folder: bash assignment_05.sh

# The interactive part was done by hand, and its output is in outputs/assignment_05_interactive.txt:
#   docker create -it --name my-ubuntu ubuntu
#   docker start -ai my-ubuntu
#   inside: cat /etc/os-release, uname -r, whoami, hostname, echo $$, then exit
# echo $$ printed 1: bash is PID 1, so exit stopped the container (Exited (0)).
#
# exec vs attach: attach joins PID 1 itself, so exit there stops the container.
# exec starts an extra process next to PID 1, so the container keeps running when it ends.
#
# stop gives Exited (137): bash as PID 1 ignores SIGTERM, so after 10 seconds
# Docker sends SIGKILL (128 + 9 = 137).

# Remove my-ubuntu if it is left from an earlier run
docker rm -f my-ubuntu 2>/dev/null

echo "===== create: make the container without starting it ====="
docker create -it --name my-ubuntu ubuntu
docker ps -a --filter name=my-ubuntu

echo "===== start: run it in the background ====="
docker start my-ubuntu
docker ps --filter name=my-ubuntu

echo "===== exec: basic Linux commands inside the container ====="
docker exec my-ubuntu cat /etc/os-release
docker exec my-ubuntu uname -r
docker exec my-ubuntu whoami
docker exec my-ubuntu hostname
docker exec my-ubuntu bash -c 'echo $$'
docker exec my-ubuntu bash -c 'echo "hello from heba" > /root/note.txt'
docker exec my-ubuntu cat /root/note.txt

echo "===== restart: stop and start again ====="
docker restart my-ubuntu
docker exec my-ubuntu cat /root/note.txt

echo "===== logs: what PID 1 printed ====="
docker logs my-ubuntu

echo "===== rm does not work while the container is running ====="
docker rm my-ubuntu

echo "===== stop, then check the status ====="
docker stop my-ubuntu
docker ps -a --filter name=my-ubuntu

echo "===== rm: remove the container ====="
docker rm my-ubuntu
docker ps -a --filter name=my-ubuntu