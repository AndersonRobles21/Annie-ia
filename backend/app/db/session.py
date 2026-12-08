from collections.abc import Iterator
from functools import lru_cache
from typing import Any

from fastapi import HTTPException, status
from sqlalchemy import Engine, create_engine
from sqlalchemy.orm import Session, sessionmaker

from app.core.config import settings


def normalize_database_url(url: str) -> str:
    """Supabase muestra `postgresql://...`; SQLAlchemy necesita saber que el
    controlador es psycopg 3."""
    for prefix in ("postgres://", "postgresql://"):
        if url.startswith(prefix):
            return "postgresql+psycopg://" + url[len(prefix) :]
    return url


def database_url() -> str | None:
    secret = settings.database_url
    if secret is None or not secret.get_secret_value().strip():
        return None
    return normalize_database_url(secret.get_secret_value().strip())


def make_engine(url: str, **kwargs: Any) -> Engine:
    connect_args: dict[str, object] = {}
    if url.startswith("postgresql+psycopg"):
        # El pooler de Supabase en modo transacción (puerto 6543) no admite
        # sentencias preparadas.
        connect_args["prepare_threshold"] = None
    return create_engine(
        url, pool_pre_ping=True, connect_args=connect_args, **kwargs
    )


@lru_cache
def _session_factory() -> sessionmaker[Session] | None:
    url = database_url()
    if url is None:
        return None
    return sessionmaker(bind=make_engine(url), expire_on_commit=False)


def get_db() -> Iterator[Session]:
    """Sesión por petición; 503 si no hay base configurada. Las pruebas la
    reemplazan con `app.dependency_overrides`."""
    factory = _session_factory()
    if factory is None:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="La base de datos no está configurada.",
        )
    with factory() as session:
        yield session
