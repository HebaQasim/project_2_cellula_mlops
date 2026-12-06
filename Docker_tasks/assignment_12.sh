#!/bin/bash
# Assignment 12 - Use .dockerignore effectively
# Run it from the Docker_tasks folder: bash assignment_12.sh
# Files: assignment_12/app.py, requirements.txt, Dockerfile (now with COPY . .) and .dockerignore

# How .dockerignore helps:
# With COPY . . everything in the build context goes into the image. In a real project that includes
# the virtual environment, the Python cache, Git history, temporary files and secrets like .env.
# .dockerignore works like .gitignore: Docker acts as if those files do not exist.
# - Faster builds: the context went from 16.31MB to 292B, and unpacking the image went from 88.6s to 0s.
# - Better caching: files that change all the time (cache, logs) no longer make COPY . . run again.
# - No secrets in the image: without it, "cat /app/.env" printed the API key from inside the image,
#   so anyone who gets the image could read it. With it, .env is not in the image at all.
# The "commit information" warning comes from the fake .git folder. It is not an error.

# Files that a real project folder usually has, made for the test
python3 -m venv assignment_12/.venv
mkdir -p assignment_12/__pycache__ assignment_12/.git
echo "cache" > assignment_12/__pycache__/app.cpython-310.pyc
echo "git data" > assignment_12/.git/HEAD
echo "temporary notes" > assignment_12/notes.tmp
echo "API_KEY=fake-secret-123" > assignment_12/.env

echo "===== The folder and its size ====="
ls -a assignment_12
du -sh assignment_12

echo "===== The .dockerignore file ====="
cat assignment_12/.dockerignore

echo "===== Build WITHOUT .dockerignore (moved away for this build only) ====="
mv assignment_12/.dockerignore assignment_12/dockerignore.off
docker build -t house-stats:no-ignore assignment_12
mv assignment_12/dockerignore.off assignment_12/.dockerignore
docker run --rm house-stats:no-ignore ls -a /app
docker run --rm house-stats:no-ignore cat /app/.env

echo "===== Build WITH .dockerignore ====="
docker build -t house-stats:2.0 assignment_12
docker run --rm house-stats:2.0 ls -a /app
docker run --rm house-stats:2.0 cat /app/.env
docker run --rm house-stats:2.0

echo "===== Compare the images ====="
docker images house-stats

echo "===== Clean up the test files and the image without .dockerignore ====="
rm -rf assignment_12/.venv assignment_12/__pycache__ assignment_12/.git assignment_12/notes.tmp assignment_12/.env
docker rmi house-stats:no-ignore
ls -a assignment_12