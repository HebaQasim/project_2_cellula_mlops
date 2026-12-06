import os

from fastapi import FastAPI

app = FastAPI()
app_name = os.getenv("APP_NAME", "my-app")


@app.get("/")
def home():
    return {"message": "Hello from FastAPI running with Docker Compose", "app": app_name}


@app.get("/health")
def health():
    return {"status": "ok"}