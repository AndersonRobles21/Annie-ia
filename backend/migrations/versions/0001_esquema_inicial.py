"""Esquema inicial: perfil, prendas, outfits, usos, planes y valoraciones.

Revision ID: 0001
Revises:
Create Date: 2026-12-07
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects.postgresql import JSONB

revision: str = "0001"
down_revision: str | None = None
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

TABLES = (
    "profiles",
    "garments",
    "outfits",
    "outfit_wears",
    "outfit_plans",
    "outfit_feedbacks",
)

JsonList = sa.JSON().with_variant(JSONB(), "postgresql")
Timestamp = sa.DateTime(timezone=True)


def _user_id() -> sa.Column:
    return sa.Column("user_id", sa.Uuid(), nullable=False)


def upgrade() -> None:
    op.create_table(
        "profiles",
        _user_id(),
        sa.Column("name", sa.String(80), nullable=False),
        sa.Column("email", sa.String(320), nullable=False),
        sa.Column("member_since", Timestamp, nullable=False),
        sa.Column("styles", JsonList, nullable=False),
        sa.Column("favorite_colors", JsonList, nullable=False),
        sa.Column("onboarding_done_at", Timestamp, nullable=True),
        sa.Column("created_at", Timestamp, nullable=False),
        sa.Column("updated_at", Timestamp, nullable=False),
        sa.PrimaryKeyConstraint("user_id", name="profiles_pkey"),
    )
    op.create_table(
        "garments",
        _user_id(),
        sa.Column("id", sa.String(64), nullable=False),
        sa.Column("name", sa.String(120), nullable=False),
        sa.Column("category", sa.String(32), nullable=False),
        sa.Column("type", sa.String(32), nullable=False),
        sa.Column("notes", sa.Text(), nullable=False),
        sa.Column("favorite", sa.Boolean(), nullable=False),
        sa.Column("status", sa.String(32), nullable=False),
        sa.Column("colors", JsonList, nullable=False),
        sa.Column("seasons", JsonList, nullable=False),
        sa.Column("occasions", JsonList, nullable=False),
        sa.Column("created_at", Timestamp, nullable=False),
        sa.Column("updated_at", Timestamp, nullable=False),
        sa.Column("deleted_at", Timestamp, nullable=True),
        sa.PrimaryKeyConstraint("user_id", "id", name="garments_pkey"),
    )
    op.create_index(
        "garments_user_updated_idx", "garments", ["user_id", "updated_at"]
    )
    op.create_table(
        "outfits",
        _user_id(),
        sa.Column("id", sa.String(64), nullable=False),
        sa.Column("name", sa.String(120), nullable=False),
        sa.Column("occasion", sa.String(32), nullable=False),
        sa.Column("origin", sa.String(32), nullable=False),
        sa.Column("favorite", sa.Boolean(), nullable=False),
        sa.Column("rating", sa.SmallInteger(), nullable=False),
        sa.Column("garment_ids", JsonList, nullable=False),
        sa.Column("created_at", Timestamp, nullable=False),
        sa.Column("updated_at", Timestamp, nullable=False),
        sa.Column("deleted_at", Timestamp, nullable=True),
        sa.CheckConstraint("rating BETWEEN 0 AND 5", name="outfits_rating_range_ck"),
        sa.PrimaryKeyConstraint("user_id", "id", name="outfits_pkey"),
    )
    op.create_index("outfits_user_updated_idx", "outfits", ["user_id", "updated_at"])
    op.create_table(
        "outfit_wears",
        _user_id(),
        sa.Column("id", sa.String(64), nullable=False),
        sa.Column("outfit_id", sa.String(64), nullable=False),
        sa.Column("worn_on", sa.Date(), nullable=False),
        sa.Column("garment_ids", JsonList, nullable=False),
        sa.Column("created_at", Timestamp, nullable=False),
        sa.Column("deleted_at", Timestamp, nullable=True),
        sa.PrimaryKeyConstraint("user_id", "id", name="outfit_wears_pkey"),
        sa.UniqueConstraint(
            "user_id", "outfit_id", "worn_on", name="outfit_wears_day_uq"
        ),
    )
    op.create_table(
        "outfit_plans",
        _user_id(),
        sa.Column("planned_for", sa.Date(), nullable=False),
        sa.Column("outfit_id", sa.String(64), nullable=False),
        sa.Column("updated_at", Timestamp, nullable=False),
        sa.Column("deleted_at", Timestamp, nullable=True),
        sa.PrimaryKeyConstraint("user_id", "planned_for", name="outfit_plans_pkey"),
    )
    op.create_table(
        "outfit_feedbacks",
        _user_id(),
        sa.Column("combo_key", sa.String(1024), nullable=False),
        sa.Column("value", sa.SmallInteger(), nullable=False),
        sa.Column("updated_at", Timestamp, nullable=False),
        sa.CheckConstraint("value IN (-1, 1)", name="outfit_feedbacks_value_values_ck"),
        sa.PrimaryKeyConstraint("user_id", "combo_key", name="outfit_feedbacks_pkey"),
    )

    if op.get_bind().dialect.name == "postgresql":
        _secure_in_supabase()


def _secure_in_supabase() -> None:
    """En Supabase, las tablas de `public` quedan expuestas por su API REST a
    quien tenga la clave pública (que va dentro de la app). Activar RLS sin
    políticas bloquea ese acceso: solo el backend, que se conecta como dueño
    de las tablas, puede leerlas y escribirlas."""
    for table in (*TABLES, "alembic_version"):
        op.execute(f'ALTER TABLE "{table}" ENABLE ROW LEVEL SECURITY')

    # Borrar una cuenta en Supabase Auth borra sus datos. Solo si existe
    # `auth.users` (en un PostgreSQL sin Supabase se omite). Se decide en SQL
    # para que también funcione `alembic upgrade head --sql`.
    statements = "\n".join(
        f'    ALTER TABLE "{table}" ADD CONSTRAINT "{table}_user_id_fkey" '
        "FOREIGN KEY (user_id) REFERENCES auth.users (id) ON DELETE CASCADE;"
        for table in TABLES
    )
    op.execute(
        "DO $$\nBEGIN\n  IF to_regclass('auth.users') IS NOT NULL THEN\n"
        f"{statements}\n  END IF;\nEND\n$$"
    )


def downgrade() -> None:
    for table in reversed(TABLES):
        op.drop_table(table)
