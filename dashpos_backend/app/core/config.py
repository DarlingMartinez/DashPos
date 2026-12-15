import os
from functools import lru_cache
from pydantic import BaseModel


class Settings(BaseModel):
    """Configuración centralizada del microservicio DashPos."""

    app_name: str = "DashPos Analytics API"
    app_version: str = "0.1.0"
    environment: str = os.getenv("ENVIRONMENT", "development")
    firebase_project_id: str = os.getenv("FIREBASE_PROJECT_ID", "dashpos-5f9ae")
    google_application_credentials: str | None = os.getenv(
        "GOOGLE_APPLICATION_CREDENTIALS"
    )
    cors_origins: list[str] = [
        origin.strip()
        for origin in os.getenv("CORS_ORIGINS", "*").split(",")
        if origin.strip()
    ]


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Retorna la instancia cacheada de configuración."""
    return Settings()
