#!/bin/bash
# Assignment 15 - Set resource limits and inspect usage
# Run it from the Docker_tasks folder: bash assignment_15.sh
# File: assignment_15/stress.py (takes about 100 MB of memory and keeps one CPU busy)

# My machine (WSL2): 12 CPUs and 3.67 GiB of memory.
# Limits chosen: --memory 256m (under 10% of the memory) and --cpus 0.5 (half of one CPU).
# Results: CPU stayed at about 50% even though the script wants a full CPU,
# and memory was about 105 MiB out of the 256 MiB limit.
# inspect shows the limits in bytes and nano CPUs: 268435456 = 256 * 1024 * 1024, 500000000 = 0.5 CPU.
# A container that goes over its memory limit is killed by the kernel (OOMKilled: true, exit code 137).
# stop gives 137 here too: python as PID 1 has no handler for SIGTERM, so Docker sends SIGKILL after 10 seconds.
#
# Why limits matter when several containers share one host:
# All containers share the same CPU and memory. Without limits, one container (a big model,
# a memory leak, a busy loop) can take everything, slow down the others, or make the kernel kill processes.
# Limits give each container a fair, predictable share and protect the host and the other containers.

# Remove the containers if they are left from an earlier run
docker rm -f limited too-small 2>/dev/null

echo "===== Resources of my machine ====="
nproc
free -h

echo "===== Run a container with a memory limit and a CPU limit ====="
docker run -d --name limited --memory 256m --cpus 0.5 -v $(pwd)/assignment_15:/app python:3.10.22-slim python /app/stress.py
sleep 5

echo "===== Resource usage ====="
docker stats --no-stream limited

echo "===== The configured limits ====="
docker container inspect limited --format 'Memory: {{.HostConfig.Memory}}  NanoCpus: {{.HostConfig.NanoCpus}}'

echo "===== Stop the container ====="
docker stop limited
docker ps -a --filter name=limited
docker rm limited

echo "===== Going over the memory limit ====="
docker run --name too-small --memory 50m python:3.10.22-slim python -c "x = bytearray(200 * 1024 * 1024)"
docker container inspect too-small --format 'OOMKilled: {{.State.OOMKilled}}  ExitCode: {{.State.ExitCode}}'
docker rm too-small