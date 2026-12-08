from datetime import datetime
from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.ai.schemas import Color


class StylePreference(StrEnum):
    """Mismos nombres que `StylePreference` en `annie_catalog.dart`."""

    classic = "classic"
    minimal = "minimal"
    casual = "casual"
    romantic = "romantic"
    urban = "urban"
    boho = "boho"
    sporty = "sporty"


class ProfileIn(BaseModel):
    """Lo que la app puede cambiar. El correo y el usuario salen del token."""

    model_config = ConfigDict(extra="forbid")

    name: str = Field(min_length=1, max_length=80)
    member_since: datetime
    styles: list[StylePreference] = Field(default_factory=list, max_length=20)
    favorite_colors: list[Color] = Field(default_factory=list, max_length=20)
    onboarding_done: bool = False

    @field_validator("name")
    @classmethod
    def _trim_name(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("El nombre no puede estar vacío.")
        return value

    @field_validator("styles", "favorite_colors")
    @classmethod
    def _unique(cls, values: list[StrEnum]) -> list[StrEnum]:
        return list(dict.fromkeys(values))


class ProfileOut(BaseModel):
    name: str
    email: str
    member_since: datetime
    styles: list[StylePreference]
    favorite_colors: list[Color]
    onboarding_done: bool
    updated_at: datetime
