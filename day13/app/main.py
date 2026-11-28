import os

from fastapi import FastAPI

app = FastAPI()
VERSION = os.getenv("APP_VERSION", "dev")


@app.get("/")
def home():
    return {"app": "day13", "version": VERSION}


@app.get("/health")
def health():
    return {"status": 1 / 0}
