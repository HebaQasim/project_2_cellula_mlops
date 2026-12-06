#!/bin/bash
# Assignment 10 - Use Docker image tags
# Run it from the Docker_tasks folder: bash assignment_10.sh
# Files: assignment_10/Dockerfile and assignment_10/version.py

# How tags control versions:
# A tag is a name that points to an image, like a Git tag points to a commit.
# python:3.10.22-slim points to one exact Python version, so everyone who builds my Dockerfile
# gets the same base image. python:3.10-slim and python:3.10.22-slim have the same ID today:
# one image with two tags.
#
# Why latest (or python:slim) can give inconsistent results:
# These tags move when a new version is released. Today python:slim is Python 3.15.2 and
# python:3.10-slim is 3.10.22. If my Dockerfile used FROM python:slim, building it next month could
# give a newer Python, and my packages or my saved model might not work with it, even though
# nobody changed the Dockerfile. A pinned tag gives the same base image every time.

echo "===== Pull two tags of the official Python image ====="
docker pull python:slim
docker pull python:3.10-slim
docker pull python:3.10.22-slim

echo "===== Compare them ====="
docker images python
docker run --rm python:slim python --version
docker run --rm python:3.10-slim python --version
docker image inspect python:slim --format 'Created: {{.Created}}  Env: {{.Config.Env}}'
docker image inspect python:3.10-slim --format 'Created: {{.Created}}  Env: {{.Config.Env}}'

echo "===== My Dockerfile uses a pinned base tag ====="
cat assignment_10/Dockerfile

echo "===== Build, run and record the tag ====="
docker build -t version-check:1.0 assignment_10
docker run --rm version-check:1.0
docker images version-check
docker image inspect version-check:1.0 --format 'Tags: {{.RepoTags}}'