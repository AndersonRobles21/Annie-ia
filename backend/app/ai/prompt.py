"""Instrucciones para el modelo y lectura de su respuesta.

Son independientes del proveedor: cualquier adaptador las reutiliza.
"""

import json
import re
from typing import Any

from app.ai.schemas import MAX_COLORS, Category, Color, GarmentType, Occasion, Season


def _values(enum: type) -> str:
    return ", ".join(item.value for item in enum)


SYSTEM_PROMPT = f"""Eres el asistente de vestuario de ANNIE. Analiza la foto de UNA prenda
y responde SOLO con un objeto JSON, sin texto adicional, con estas claves:

- "name": nombre corto en español (máx. 40 caracteres), p. ej. "Camisa de lino".
- "category": uno de [{_values(Category)}].
- "type": uno de [{_values(GarmentType)}].
- "colors": de 1 a {MAX_COLORS} colores, el principal primero, de [{_values(Color)}].
- "seasons": temporadas adecuadas de [{_values(Season)}].
- "occasions": ocasiones adecuadas de [{_values(Occasion)}].
- "quality_warnings": lista (máx. 3, en español) de problemas de la foto que
  impidan analizarla bien (poca luz, desenfoque, prenda cortada, varias
  prendas). Lista vacía si la foto está bien.

Usa exactamente los valores en inglés de las listas. Si un dato no se puede
saber, usa null o una lista vacía. Si no hay una prenda en la foto, deja todo
vacío y explícalo en "quality_warnings"."""

USER_PROMPT = "Analiza esta prenda."

_FENCE = re.compile(r"^```(?:json)?\s*|\s*```$", re.IGNORECASE)


def extract_json(content: str) -> Any:
    """Obtiene el JSON de la respuesta aunque venga entre ``` o con texto."""
    text = _FENCE.sub("", content.strip())
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        start, end = text.find("{"), text.rfind("}")
        if start != -1 and end > start:
            return json.loads(text[start : end + 1])
        raise
