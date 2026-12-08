"""Tablas del servidor (PostgreSQL de Supabase).

Reflejan la base local de la app (`mobile/lib/core/data/local/annie_database.dart`)
con estas diferencias, pensadas para sincronizar:

- Toda fila pertenece a un usuario: `user_id` (el `sub` del JWT de Supabase)
  forma parte de la clave primaria. Los ids que genera la app solo tienen que
  ser únicos dentro de cada usuario, y una consulta sin `user_id` no puede
  encontrar filas de otra persona.
- Las listas cortas de enums (colores, temporadas, ocasiones, prendas de un
  outfit) van en columnas JSON en lugar de tablas aparte: se sincronizan como
  un solo valor y el orden se conserva.
- Las fotos llegan en la Fase 4 (Supabase Storage).
- Los datos de ejemplo (`isDemo`) y los ajustes del dispositivo no se suben.

Cambiar este archivo exige una migración nueva en `backend/migrations`.
"""

from datetime import date, datetime
from typing import Any
from uuid import UUID

from sqlalchemy import (
    JSON,
    CheckConstraint,
    Date,
    DateTime,
    Index,
    SmallInteger,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base

Timestamp = DateTime(timezone=True)
# JSONB en PostgreSQL; JSON genérico en SQLite (pruebas).
JsonList = JSON().with_variant(JSONB(), "postgresql")


def _id_column() -> Mapped[str]:
    return mapped_column(String(64), primary_key=True)


def _user_column() -> Mapped[UUID]:
    return mapped_column(primary_key=True)


class Profile(Base):
    __tablename__ = "profiles"

    user_id: Mapped[UUID] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(80))
    # Copia del correo de la cuenta (la fuente es Supabase Auth).
    email: Mapped[str] = mapped_column(String(320), default="")
    member_since: Mapped[datetime] = mapped_column(Timestamp)
    styles: Mapped[list[str]] = mapped_column(JsonList, default=list)
    favorite_colors: Mapped[list[str]] = mapped_column(JsonList, default=list)
    # Bienvenida completada con esta cuenta (en cualquier dispositivo).
    onboarding_done_at: Mapped[datetime | None] = mapped_column(Timestamp)
    created_at: Mapped[datetime] = mapped_column(Timestamp)
    updated_at: Mapped[datetime] = mapped_column(Timestamp)


class Garment(Base):
    __tablename__ = "garments"
    __table_args__ = (
        Index("garments_user_updated_idx", "user_id", "updated_at"),
    )

    user_id: Mapped[UUID] = _user_column()
    id: Mapped[str] = _id_column()
    name: Mapped[str] = mapped_column(String(120))
    category: Mapped[str] = mapped_column(String(32))
    type: Mapped[str] = mapped_column(String(32))
    notes: Mapped[str] = mapped_column(Text, default="")
    favorite: Mapped[bool] = mapped_column(default=False)
    status: Mapped[str] = mapped_column(String(32), default="available")
    colors: Mapped[list[str]] = mapped_column(JsonList, default=list)
    seasons: Mapped[list[str]] = mapped_column(JsonList, default=list)
    occasions: Mapped[list[str]] = mapped_column(JsonList, default=list)
    created_at: Mapped[datetime] = mapped_column(Timestamp)
    updated_at: Mapped[datetime] = mapped_column(Timestamp)
    # Borrado suave: otros dispositivos necesitan enterarse del borrado.
    deleted_at: Mapped[datetime | None] = mapped_column(Timestamp)


class Outfit(Base):
    __tablename__ = "outfits"
    __table_args__ = (
        CheckConstraint("rating BETWEEN 0 AND 5", name="rating_range"),
        Index("outfits_user_updated_idx", "user_id", "updated_at"),
    )

    user_id: Mapped[UUID] = _user_column()
    id: Mapped[str] = _id_column()
    name: Mapped[str] = mapped_column(String(120))
    occasion: Mapped[str] = mapped_column(String(32))
    origin: Mapped[str] = mapped_column(String(32))
    favorite: Mapped[bool] = mapped_column(default=False)
    rating: Mapped[int] = mapped_column(SmallInteger, default=0)
    # Ids de prendas en orden.
    garment_ids: Mapped[list[str]] = mapped_column(JsonList, default=list)
    created_at: Mapped[datetime] = mapped_column(Timestamp)
    updated_at: Mapped[datetime] = mapped_column(Timestamp)
    deleted_at: Mapped[datetime | None] = mapped_column(Timestamp)


class OutfitWear(Base):
    """«Me lo puse hoy», con copia de las prendas de ese día."""

    __tablename__ = "outfit_wears"
    __table_args__ = (
        UniqueConstraint("user_id", "outfit_id", "worn_on", name="outfit_wears_day_uq"),
    )

    user_id: Mapped[UUID] = _user_column()
    id: Mapped[str] = _id_column()
    outfit_id: Mapped[str] = mapped_column(String(64))
    worn_on: Mapped[date] = mapped_column(Date)
    garment_ids: Mapped[list[str]] = mapped_column(JsonList, default=list)
    created_at: Mapped[datetime] = mapped_column(Timestamp)
    deleted_at: Mapped[datetime | None] = mapped_column(Timestamp)


class OutfitPlan(Base):
    """«Planear mañana»: como máximo un outfit por día."""

    __tablename__ = "outfit_plans"

    user_id: Mapped[UUID] = _user_column()
    planned_for: Mapped[date] = mapped_column(Date, primary_key=True)
    outfit_id: Mapped[str] = mapped_column(String(64))
    updated_at: Mapped[datetime] = mapped_column(Timestamp)
    deleted_at: Mapped[datetime | None] = mapped_column(Timestamp)


class OutfitFeedback(Base):
    """«Me gusta / no me gusta» de una combinación de prendas."""

    __tablename__ = "outfit_feedbacks"
    __table_args__ = (
        CheckConstraint("value IN (-1, 1)", name="value_values"),
    )

    user_id: Mapped[UUID] = _user_column()
    # Ids de las prendas ordenados y separados por comas.
    combo_key: Mapped[str] = mapped_column(String(1024), primary_key=True)
    value: Mapped[int] = mapped_column(SmallInteger)
    updated_at: Mapped[datetime] = mapped_column(Timestamp)


# Todas las tablas con datos de usuarios (para migraciones y pruebas).
USER_TABLES: tuple[type[Any], ...] = (
    Profile,
    Garment,
    Outfit,
    OutfitWear,
    OutfitPlan,
    OutfitFeedback,
)
