from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    ENV: str = "dev"
    DEVICE_ID: str = "pi"
    CAMERA_DEVICE: int = 0
    FPS: int = 30
    REMOTE_INFER_URL: str
    API_KEY: str
    UPLOAD_FPS: int = 2
    CLIP_SECONDS_BEFORE: int = 6
    CLIP_SECONDS_AFTER: int = 12

    class Config:
        env_file = ".env"

settings = Settings()
