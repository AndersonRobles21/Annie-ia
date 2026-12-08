"""Esquemas del análisis de prendas con IA.

Los valores permitidos son los nombres de los enums de la app Flutter
(`mobile/lib/core/data/annie_catalog.dart`); si cambian allí, deben cambiar aquí.
"""

import base64
import binascii
from enum import StrEnum
from typing import Any, Literal

from pydantic import BaseModel, Field, field_validator


class Category(StrEnum):
    tops = "tops"
    bottoms = "bottoms"
    dresses = "dresses"
    outerwear = "outerwear"
    shoes = "shoes"
    accessories = "accessories"


class GarmentType(StrEnum):
    tshirt = "tshirt"
    shirt = "shirt"
    sweater = "sweater"
    blouse = "blouse"
    pants = "pants"
    jeans = "jeans"
    skirt = "skirt"
    dress = "dress"
    blazer = "blazer"
    coat = "coat"
    sneakers = "sneakers"
    boots = "boots"
    bag = "bag"
    scarf = "scarf"


TYPE_CATEGORY: dict[GarmentType, Category] = {
    GarmentType.tshirt: Category.tops,
    GarmentType.shirt: Category.tops,
    GarmentType.sweater: Category.tops,
    GarmentType.blouse: Category.tops,
    GarmentType.pants: Category.bottoms,
    GarmentType.jeans: Category.bottoms,
    GarmentType.skirt: Category.bottoms,
    GarmentType.dress: Category.dresses,
    GarmentType.blazer: Category.outerwear,
    GarmentType.coat: Category.outerwear,
    GarmentType.sneakers: Category.shoes,
    GarmentType.boots: Category.shoes,
    GarmentType.bag: Category.accessories,
    GarmentType.scarf: Category.accessories,
}


class Color(StrEnum):
    black = "black"
    white = "white"
    beige = "beige"
    camel = "camel"
    gray = "gray"
    navy = "navy"
    denim = "denim"
    olive = "olive"
    burgundy = "burgundy"
    terracotta = "terracotta"
    mustard = "mustard"
    pink = "pink"
    lavender = "lavender"


class Season(StrEnum):
    spring = "spring"
    summer = "summer"
    autumn = "autumn"
    winter = "winter"


class Occasion(StrEnum):
    casual = "casual"
    work = "work"
    formal = "formal"
    party = "party"
    sport = "sport"


MAX_IMAGE_BYTES = 4 * 1024 * 1024
MAX_COLORS = 3

_MAGIC = {
    "image/jpeg": (b"\xff\xd8\xff",),
    "image/png": (b"\x89PNG\r\n\x1a\n",),
    "image/webp": (b"RIFF",),
}


class AnalyzeGarmentRequest(BaseModel):
    """Foto de la prenda en base64 (la app ya la envía comprimida)."""

    image_base64: str = Field(
        min_length=8,
        # 4 MiB en base64 ≈ 5,6 millones de caracteres.
        max_length=(MAX_IMAGE_BYTES * 4) // 3 + 8,
    )
    mime_type: Literal["image/jpeg", "image/png", "image/webp"] = "image/jpeg"

    @field_validator("image_base64")
    @classmethod
    def _strip_data_url(cls, value: str) -> str:
        # Acepta también "data:image/jpeg;base64,...".
        if value.startswith("data:") and "," in value:
            value = value.split(",", 1)[1]
        return value.strip()

    def image_bytes(self) -> bytes:
        """Decodifica y valida la imagen; lanza `ValueError` si no es válida."""
        try:
            data = base64.b64decode(self.image_base64, validate=True)
        except (binascii.Error, ValueError) as error:
            raise ValueError("La imagen no está en base64 válido.") from error
        if not data:
            raise ValueError("La imagen está vacía.")
        if len(data) > MAX_IMAGE_BYTES:
            raise ValueError("La imagen supera 4 MB; envíala comprimida.")
        if not data.startswith(_MAGIC[self.mime_type]):
            raise ValueError(f"El contenido no corresponde a {self.mime_type}.")
        return data


class GarmentAnalysis(BaseModel):
    """Atributos sugeridos. Son sugerencias: el usuario puede corregirlas."""

    name: str | None = Field(default=None, max_length=60)
    category: Category | None = None
    type: GarmentType | None = None
    colors: list[Color] = Field(default_factory=list, max_length=MAX_COLORS)
    seasons: list[Season] = Field(default_factory=list)
    occasions: list[Occasion] = Field(default_factory=list)
    quality_warnings: list[str] = Field(default_factory=list, max_length=3)


def _enum_list[E: StrEnum](enum: type[E], values: Any, limit: int | None = None) -> list[E]:
    """Valores válidos y sin repetir, en el orden recibido; ignora el resto."""
    if not isinstance(values, list):
        return []
    result: list[E] = []
    for value in values:
        if not isinstance(value, str):
            continue
        try:
            item = enum(value.strip().lower())
        except ValueError:
            continue
        if item not in result:
            result.append(item)
    return result[:limit] if limit is not None else result


def _enum_value[E: StrEnum](enum: type[E], value: Any) -> E | None:
    if not isinstance(value, str):
        return None
    try:
        return enum(value.strip().lower())
    except ValueError:
        return None


def parse_analysis(raw: Any) -> GarmentAnalysis:
    """Convierte la respuesta del modelo en un análisis válido.

    Es tolerante: los valores desconocidos se descartan en lugar de fallar, y
    la categoría se deduce del tipo cuando no coinciden.
    """
    if not isinstance(raw, dict):
        raise ValueError("La respuesta del modelo no es un objeto JSON.")
    garment_type = _enum_value(GarmentType, raw.get("type"))
    category = _enum_value(Category, raw.get("category"))
    if garment_type is not None:
        category = TYPE_CATEGORY[garment_type]

    name = raw.get("name")
    name = name.strip()[:60] if isinstance(name, str) and name.strip() else None

    warnings_raw = raw.get("quality_warnings")
    warnings = (
        [w.strip()[:140] for w in warnings_raw if isinstance(w, str) and w.strip()][:3]
        if isinstance(warnings_raw, list)
        else []
    )
    return GarmentAnalysis(
        name=name,
        category=category,
        type=garment_type,
        colors=_enum_list(Color, raw.get("colors"), MAX_COLORS),
        seasons=_enum_list(Season, raw.get("seasons")),
        occasions=_enum_list(Occasion, raw.get("occasions")),
        quality_warnings=warnings,
    )
