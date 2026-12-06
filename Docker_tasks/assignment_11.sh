#!/bin/bash
# Assignment 11 - Dockerize a small Python application
# Run it from the Docker_tasks folder: bash assignment_11.sh
# Files: assignment_11/app.py, assignment_11/requirements.txt, assignment_11/Dockerfile

# The app uses numpy to compute the average and median of a few house prices.
# The Dockerfile:
#   FROM python:3.10.22-slim   - pinned base image
#   WORKDIR /app
#   COPY requirements.txt .    - copied alone first...
#   RUN pip install ...        - ...so this slow step stays cached when only app.py changes
#                                (first build 33.7s, rebuild after editing app.py 1.5s)
#   COPY app.py .              - the code changes often, so it is copied last
#   CMD ["python", "app.py"]
# RUN runs at build time and saves its result as a layer (numpy: 79.4MB).
# CMD runs when a container starts.
# On my machine, python3 app.py fails because numpy is not installed on the host.
# The container works because numpy is installed inside the image.

echo "===== The application files ====="
cat assignment_11/requirements.txt
cat assignment_11/app.py
cat assignment_11/Dockerfile

echo "===== On my machine: numpy is not installed ====="
python3 assignment_11/app.py

echo "===== Build the image ====="
docker build -t house-stats:1.0 assignment_11

echo "===== Run the application in a container ====="
docker run --rm house-stats:1.0

echo "===== Layers: pip install is the big one ====="
docker image history house-stats:1.0