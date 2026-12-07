# Project 2 - Cellula MLOps Internship

Week 2 work: the Docker assignments and the House Price prediction API.

## Docker tasks

Each assignment has a shell script in `Docker_tasks/`, and the output of running it is in `Docker_tasks/outputs/`.
Run a script from the `Docker_tasks` folder, for example: `bash assignment_01.sh`.
The explanations that each assignment asks for are written as comments at the top of its script.

| # | Assignment | Script | Extra files |
|---|---|---|---|
| 01 | Install Docker and verify it | `assignment_01.sh` | |
| 02 | Pull and inspect an image | `assignment_02.sh` | |
| 03 | Run your first container | `assignment_03.sh` | |
| 04 | Publish a container port | `assignment_04.sh` | |
| 05 | Explore container lifecycle commands | `assignment_05.sh` | `outputs/assignment_05_interactive.txt` |
| 06 | Use environment variables | `assignment_06.sh` | |
| 07 | Work with Docker volumes | `assignment_07.sh` | |
| 08 | Share files with bind mounts | `assignment_08.sh` | `site/` |
| 09 | Build an image with a Dockerfile | `assignment_09.sh` | `assignment_09/` |
| 10 | Use Docker image tags | `assignment_10.sh` | `assignment_10/` |
| 11 | Dockerize a small Python application | `assignment_11.sh` | `assignment_11/` |
| 12 | Use .dockerignore effectively | `assignment_12.sh` | `assignment_12/` |
| 13 | Connect containers with a user-defined network | `assignment_13.sh` | |
| 14 | Write a Docker Compose file | `assignment_14.sh` | `assignment_14/` |
| 15 | Set resource limits and inspect usage | `assignment_15.sh` | `assignment_15/` |

Environment: Windows 11, Ubuntu 22.04.5 LTS on WSL2, Docker Engine 29.10.1.


## House price project

`House_price_project/` continues the week 1 House Price Prediction project. The trained model is now served with FastAPI and Pydantic validation, packed in a Docker image, and tested with Pytest (20 tests).
See [House_price_project/README.md](House_price_project/README.md) for how to run it.