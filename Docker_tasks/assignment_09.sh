#!/bin/bash
# Assignment 09 - Build an image with a Dockerfile
# Run it from the Docker_tasks folder: bash assignment_09.sh
# Files: assignment_09/Dockerfile and assignment_09/hello.py

# FROM python:3.10-slim      - the base image to start from. My image gets all of its layers and
#                              settings, like "extends" in Java.
# WORKDIR /app               - the working folder inside the image. It is created if missing, and the
#                              next instructions and the container start from it.
# COPY hello.py .            - copies hello.py from the build context (the assignment_09 folder) into /app.
#                              It adds a file, so it makes a new layer.
# CMD ["python", "hello.py"] - the default command when a container starts. It is only a setting (0B),
#                              and it replaces the base image's CMD ["python3"].

echo "===== The Dockerfile ====="
cat assignment_09/Dockerfile

echo "===== Build the image with a meaningful tag ====="
docker build -t hello-python:1.0 assignment_09

echo "===== The new image ====="
docker images hello-python

echo "===== Run it (it uses the default CMD) ====="
docker run --rm hello-python:1.0

echo "===== The same script on my machine, for comparison ====="
python3 assignment_09/hello.py

echo "===== Layers: my three steps on top of python:3.10-slim ====="
docker image history hello-python:1.0

echo "===== Settings from WORKDIR and CMD ====="
docker image inspect hello-python:1.0 --format 'WorkingDir: {{.Config.WorkingDir}}  Cmd: {{.Config.Cmd}}'