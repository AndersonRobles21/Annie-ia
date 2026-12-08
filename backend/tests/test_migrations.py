"""Las migraciones crean exactamente lo que describen los modelos y se pueden
deshacer: así cualquier base nueva queda igual que la de producción."""

from pathlib import Path

from alembic import command
from alembic.autogenerate import compare_metadata
from alembic.config import Config
from alembic.migration import MigrationContext
from sqlalchemy import create_engine, inspect

from app.db.base import Base
from app.db.session import normalize_database_url

BACKEND_DIR = Path(__file__).resolve().parents[1]


def _config(url: str) -> Config:
    config = Config(str(BACKEND_DIR / "alembic.ini"))
    config.attributes["url"] = url
    return config


def test_upgrade_matches_models_and_downgrade_cleans_up(tmp_path) -> None:
    url = f"sqlite:///{tmp_path / 'migraciones.db'}"
    config = _config(url)

    command.upgrade(config, "head")
    engine = create_engine(url)
    with engine.connect() as connection:
        diff = compare_metadata(MigrationContext.configure(connection), Base.metadata)
    assert diff == []

    command.downgrade(config, "base")
    assert inspect(engine).get_table_names() == ["alembic_version"]
    engine.dispose()


def test_database_url_uses_psycopg() -> None:
    url = "postgresql://postgres.abc:clave@aws-0.pooler.supabase.com:5432/postgres"
    assert normalize_database_url(url).startswith("postgresql+psycopg://")
    assert normalize_database_url("postgres://x").startswith("postgresql+psycopg://")
    assert normalize_database_url("sqlite://") == "sqlite://"
