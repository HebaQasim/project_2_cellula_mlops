#!/bin/bash
# Assignment 01 - Install Docker and verify it
# Run it from the Docker_tasks folder: bash assignment_01.sh

# Install Docker Engine only if the docker command does not exist yet
if ! command -v docker > /dev/null; then
    # PID 1 should be systemd, so Docker can run as a service
    ps -p 1 -o comm=

    # Download Docker's official install script and run it
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    rm get-docker.sh

    # Problem after the installation:
    #   docker info -> permission denied while trying to connect to the docker API
    #   at unix:///var/run/docker.sock
    # Cause: the socket belongs to root and the docker group, and my user was in neither.
    # Fix: add my user to the docker group, then open a new terminal.
    sudo usermod -aG docker $USER
    echo "Docker is installed. Open a new terminal and run this script again."
    exit 0
fi

echo "===== Operating system ====="
# 2>/dev/null hides a warning from CMD about the WSL folder
cmd.exe /c ver 2>/dev/null
grep PRETTY_NAME /etc/os-release
uname -r

echo "===== Docker client version ====="
docker --version

echo "===== Is the daemon running? ====="
systemctl is-active docker
systemctl is-enabled docker

echo "===== My user's groups ====="
groups

echo "===== Client and server versions ====="
docker version

echo "===== System information ====="
docker info

echo "===== End-to-end test ====="
docker run hello-world