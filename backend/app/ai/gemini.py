"""Adaptador de Gemini (Google AI Studio, nivel gratuito) para analizar fotos.

Usa `models/{modelo}:generateContent` con la imagen en `inline_data` (base64)
y pide la respuesta como JSON. La clave se crea gratis en Google AI Studio y
va solo en `backend/.env` (`GEMINI_API_KEY`). En el nivel gratuito Google
puede usar los datos para mejorar sus modelos: ver README.
"""

import asyncio
import base64

import httpx2

from app.ai.prompt import SYSTEM_PROMPT, USER_PROMPT, extract_json
from app.ai.provider import AIProviderError, AIProviderTimeout
from app.ai.schemas import GarmentAnalysis, parse_analysis

DEFAULT_BASE_URL = "https://generativelanguage.googleapis.com/v1beta"


class GeminiGarmentAnalyzer:
    def __init__(
        self,
        api_key: str,
        *,
        model: str,
        base_url: str = DEFAULT_BASE_URL,
        timeout_seconds: float = 30,
        transport: httpx2.AsyncBaseTransport | None = None,
        attempts: int = 2,
        retry_delay_seconds: float = 2,
    ) -> None:
        self._api_key = api_key
        self._model = model
        self._base_url = base_url.rstrip("/")
        self._timeout = timeout_seconds
        self._transport = transport
        self._attempts = max(1, attempts)
        self._retry_delay = retry_delay_seconds

    async def analyze(self, image: bytes, mime_type: str) -> GarmentAnalysis:
        payload = {
            "system_instruction": {"parts": [{"text": SYSTEM_PROMPT}]},
            "contents": [
                {
                    "role": "user",
                    "parts": [
                        {
                            "inline_data": {
                                "mime_type": mime_type,
                                "data": base64.b64encode(image).decode(),
                            }
                        },
                        {"text": USER_PROMPT},
                    ],
                }
            ],
            "generationConfig": {
                "temperature": 0.2,
                "maxOutputTokens": 600,
                "responseMimeType": "application/json",
            },
        }
        try:
            async with httpx2.AsyncClient(
                base_url=self._base_url,
                timeout=self._timeout,
                transport=self._transport,
            ) as client:
                for attempt in range(self._attempts):
                    response = await client.post(
                        f"/models/{self._model}:generateContent",
                        json=payload,
                        # La clave va en cabecera, no en la URL, para no dejarla en logs.
                        headers={"x-goog-api-key": self._api_key},
                    )
                    # 503: el modelo está saturado; suele pasarse en segundos.
                    if response.status_code != 503 or attempt == self._attempts - 1:
                        break
                    await asyncio.sleep(self._retry_delay)
        except httpx2.TimeoutException as error:
            raise AIProviderTimeout("Gemini no respondió a tiempo.") from error
        except httpx2.HTTPError as error:
            raise AIProviderError("No se pudo conectar con Gemini.") from error

        if response.status_code == 503:
            raise AIProviderError(
                "Gemini está saturado en este momento; inténtalo en unos minutos."
            )
        if response.status_code == 429:
            raise AIProviderError(
                "Se agotó la cuota gratuita de Gemini; inténtalo más tarde."
            )
        if response.status_code != 200:
            # No se incluye el cuerpo: podría repetir datos de la petición.
            raise AIProviderError(f"Gemini respondió HTTP {response.status_code}.")
        try:
            parts = response.json()["candidates"][0]["content"]["parts"]
            text = "".join(p["text"] for p in parts if isinstance(p.get("text"), str))
            return parse_analysis(extract_json(text))
        except (KeyError, IndexError, TypeError, AttributeError, ValueError) as error:
            raise AIProviderError("La respuesta de Gemini no es válida.") from error
