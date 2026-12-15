from typing import Any

import firebase_admin
from firebase_admin import credentials, firestore

from app.core.config import get_settings


def init_firebase() -> firebase_admin.App:
    """Inicializa la aplicación de Firebase Admin si aún no está activa."""
    if firebase_admin._apps:
        return firebase_admin.get_app()

    settings = get_settings()
    options = {"projectId": settings.firebase_project_id}

    if settings.google_application_credentials:
        cred = credentials.Certificate(settings.google_application_credentials)
        return firebase_admin.initialize_app(cred, options=options)

    return firebase_admin.initialize_app(options=options)


def get_firestore_client() -> Any:
    """Retorna el cliente de Cloud Firestore administrado."""
    init_firebase()
    return firestore.client()
