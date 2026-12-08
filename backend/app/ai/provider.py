"""Interfaz del proveedor de IA.

Las rutas solo dependen de esta interfaz; cambiar de proveedor (Gemini u
otro) no debe tocar rutas, esquemas ni la app.
"""

from typing import Protocol

from app.ai.schemas import GarmentAnalysis


class AIProviderError(Exception):
    """El proveedor falló o devolvió algo inutilizable."""


class AIProviderTimeout(AIProviderError):
    """El proveedor no respondió a tiempo."""


class GarmentAnalyzer(Protocol):
    async def analyze(self, image: bytes, mime_type: str) -> GarmentAnalysis:
        """Sugiere atributos de la prenda de la foto."""
        ...
