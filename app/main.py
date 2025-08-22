from fastapi import FastAPI
from .config import settings

app = FastAPI()

@app.get("/")
def root():
    return {"status": "ok", "env": settings.ENV, "device": settings.DEVICE_ID}

@app.get("/health")
def health():
    return {"status": "healthy"}
