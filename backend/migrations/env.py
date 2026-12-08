"""Entorno de Alembic. Usa la misma URL que la API (`DATABASE_URL`), salvo
que quien llama pase otra en `config.attributes["url"]` (pruebas)."""

from alembic import context
from sqlalchemy import pool

from app.db import models  # noqa: F401  (registra las tablas)
from app.db.base import Base
from app.db.session import database_url, make_engine

config = context.config
target_metadata = Base.metadata


def _url() -> str:
    url = config.attributes.get("url") or database_url()
    if not url:
        raise SystemExit(
            "Falta DATABASE_URL en backend/.env (cadena de conexión de Supabase)."
        )
    return url


def run_migrations_offline() -> None:
    context.configure(
        url=_url(),
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
    )
    with context.begin_transaction():
        context.run_migrations()


def run_migrations_online() -> None:
    engine = make_engine(_url(), poolclass=pool.NullPool)
    with engine.connect() as connection:
        context.configure(
            connection=connection,
            target_metadata=target_metadata,
            compare_type=True,
            render_as_batch=connection.dialect.name == "sqlite",
        )
        with context.begin_transaction():
            context.run_migrations()
    engine.dispose()


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
