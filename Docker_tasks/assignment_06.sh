#!/bin/bash
# Assignment 06 - Use environment variables
# Run it from the Docker_tasks folder: bash assignment_06.sh

# Why environment variables are useful:
# 1. They keep settings out of the code, so the same image runs with different settings
#    without a rebuild (for example OLLAMA_URL is localhost on my laptop but "ollama" inside docker compose).
# 2. Secrets such as API keys and passwords stay out of the code and out of the Git repository.
# 3. One variable can switch how the app behaves (for example LLM_PROVIDER=ollama or groq).
#
# In the inspect output, GREETING and MODEL_NAME are mine; PATH, LANG and PYTHON_VERSION come from the image.
# The last run prints None for GREETING because it was not given, so code should use a default:
# os.getenv("GREETING", "some default").
# docker inspect shows the values in plain text, so anyone who can use Docker on the machine can read them.

# Remove env-demo if it is left from an earlier run
docker rm -f env-demo 2>/dev/null

echo "===== Run a container with two environment variables ====="
docker run --name env-demo -e GREETING="Hello from Heba" -e MODEL_NAME=linear_regression python:3.10-slim python -c "import os; print(os.getenv('GREETING')); print(os.getenv('MODEL_NAME'))"

echo "===== The container stopped after Python printed the values ====="
docker ps -a --filter name=env-demo

echo "===== Environment stored in the container configuration ====="
docker container inspect env-demo --format '{{.Config.Env}}'

echo "===== Same image, a different value, and a variable that was not given ====="
docker run --rm -e MODEL_NAME=random_forest python:3.10-slim python -c "import os; print(os.getenv('MODEL_NAME')); print(os.getenv('GREETING'))"