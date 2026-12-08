"""Utilidades comunes: tokens de prueba y base SQLite en memoria."""

from collections.abc import Callable, Iterator

import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.auth import TokenVerifier, get_token_verifier
from app.core.config import settings
from app.db.base import Base
from app.db.session import get_db
from app.main import app
from tokens import ISSUER, SECRET

@pytest.fixture(autouse=True)
def _sin_cuentas_por_defecto(monkeypatch: pytest.MonkeyPatch) -> Iterator[None]:
    """Las pruebas no dependen de lo que haya en backend/.env: por defecto el
    servidor se comporta como si Supabase no estuviera configurado."""
    monkeypatch.setattr(settings, "environment", "development")
    app.dependency_overrides[get_token_verifier] = lambda: None
    yield
    app.dependency_overrides.pop(get_token_verifier, None)


@pytest.fixture
def with_auth() -> Iterator[TokenVerifier]:
    verifier = TokenVerifier(
        issuer=ISSUER, audience="authenticated", hs256_secret=SECRET
    )
    app.dependency_overrides[get_token_verifier] = lambda: verifier
    yield verifier
    app.dependency_overrides.pop(get_token_verifier, None)


@pytest.fixture
def db_session_factory() -> Iterator[Callable[[], Session]]:
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(engine)
    factory = sessionmaker(bind=engine, expire_on_commit=False)

    def override() -> Iterator[Session]:
        with factory() as session:
            yield session

    app.dependency_overrides[get_db] = override
    yield factory
    app.dependency_overrides.pop(get_db, None)
    engine.dispose()
