import asyncio
import base64
import json

import httpx2
import pytest
from fastapi.testclient import TestClient

from app.ai.gemini import GeminiGarmentAnalyzer
from app.ai.prompt import SYSTEM_PROMPT, extract_json
from app.ai.provider import AIProviderError, AIProviderTimeout
from app.ai.schemas import (
    Category,
    Color,
    GarmentAnalysis,
    GarmentType,
    parse_analysis,
)
from app.api.routes.garments import get_analyze_limiter, get_garment_analyzer
from app.core.rate_limit import RateLimiter
from app.main import app
from tokens import bearer, make_token

# JPEG mínimo: basta con la firma para la validación del endpoint.
JPEG = b"\xff\xd8\xff\xe0" + b"\x00" * 64
JPEG_B64 = base64.b64encode(JPEG).decode()
URL = "/api/v1/garments/analyze"


class FakeAnalyzer:
    def __init__(self, result: GarmentAnalysis | Exception) -> None:
        self.result = result
        self.calls: list[tuple[bytes, str]] = []

    async def analyze(self, image: bytes, mime_type: str) -> GarmentAnalysis:
        self.calls.append((image, mime_type))
        if isinstance(self.result, Exception):
            raise self.result
        return self.result


@pytest.fixture
def client():
    # Límite propio por prueba para que no se acumulen peticiones entre ellas.
    limiter = RateLimiter(1000)
    app.dependency_overrides[get_analyze_limiter] = lambda: limiter
    yield TestClient(app)
    app.dependency_overrides.clear()


def use_analyzer(analyzer) -> None:
    app.dependency_overrides[get_garment_analyzer] = lambda: analyzer


# ------------------------------------------------------------------ endpoint


def test_server_defaults_to_production(monkeypatch) -> None:
    from app.core.config import Settings

    monkeypatch.delenv("ENVIRONMENT", raising=False)
    assert Settings(_env_file=None).environment == "production"


def test_analyze_returns_suggestions(client) -> None:
    fake = FakeAnalyzer(
        GarmentAnalysis(
            name="Camisa de lino",
            category=Category.tops,
            type=GarmentType.shirt,
            colors=[Color.beige],
        )
    )
    use_analyzer(fake)

    response = client.post(URL, json={"image_base64": JPEG_B64})

    assert response.status_code == 200
    body = response.json()
    assert body["name"] == "Camisa de lino"
    assert body["type"] == "shirt"
    assert body["colors"] == ["beige"]
    assert fake.calls == [(JPEG, "image/jpeg")]


def test_analyze_accepts_data_url(client) -> None:
    fake = FakeAnalyzer(GarmentAnalysis())
    use_analyzer(fake)

    response = client.post(
        URL, json={"image_base64": f"data:image/jpeg;base64,{JPEG_B64}"}
    )

    assert response.status_code == 200
    assert fake.calls[0][0] == JPEG


@pytest.mark.parametrize(
    "payload",
    [
        {"image_base64": "esto no es base64!!"},
        {"image_base64": base64.b64encode(b"GIF89a" + b"\x00" * 20).decode()},
        {"image_base64": JPEG_B64, "mime_type": "image/png"},
        {"image_base64": JPEG_B64, "mime_type": "image/gif"},
    ],
)
def test_analyze_rejects_invalid_images(client, payload) -> None:
    fake = FakeAnalyzer(GarmentAnalysis())
    use_analyzer(fake)

    response = client.post(URL, json=payload)

    assert response.status_code == 422
    assert fake.calls == []


def test_analyze_without_key_is_not_configured(client) -> None:
    use_analyzer(None)

    response = client.post(URL, json={"image_base64": JPEG_B64})

    assert response.status_code == 503


@pytest.mark.parametrize(
    ("error", "status_code"),
    [(AIProviderTimeout("lento"), 504), (AIProviderError("falló"), 502)],
)
def test_analyze_maps_provider_errors(client, error, status_code) -> None:
    use_analyzer(FakeAnalyzer(error))

    response = client.post(URL, json={"image_base64": JPEG_B64})

    assert response.status_code == status_code


# ------------------------------------------------- interpretación de la IA


def test_parse_analysis_drops_unknown_values_and_fixes_category() -> None:
    analysis = parse_analysis(
        {
            "name": "  Jean recto  ",
            "category": "tops",  # no coincide con el tipo
            "type": "JEANS",
            "colors": ["denim", "purple", "denim", "white", "black", "gray"],
            "seasons": ["autumn", "monsoon"],
            "occasions": "casual",  # no es lista
            "quality_warnings": ["", "Poca luz", 3],
        }
    )

    assert analysis.name == "Jean recto"
    assert analysis.type == GarmentType.jeans
    assert analysis.category == Category.bottoms
    assert [c.value for c in analysis.colors] == ["denim", "white", "black"]
    assert [s.value for s in analysis.seasons] == ["autumn"]
    assert analysis.occasions == []
    assert analysis.quality_warnings == ["Poca luz"]


def test_parse_analysis_requires_an_object() -> None:
    with pytest.raises(ValueError):
        parse_analysis(["no", "es", "objeto"])


@pytest.mark.parametrize(
    "content",
    [
        '{"type": "shirt"}',
        '```json\n{"type": "shirt"}\n```',
        'Aquí está: {"type": "shirt"} ¡listo!',
    ],
)
def test_extract_json_tolerates_wrapping(content) -> None:
    assert extract_json(content) == {"type": "shirt"}


# ------------------------------------------------------ límite de peticiones


def test_analyze_is_rate_limited(client) -> None:
    limiter = RateLimiter(2)
    app.dependency_overrides[get_analyze_limiter] = lambda: limiter
    fake = FakeAnalyzer(GarmentAnalysis())
    use_analyzer(fake)

    codes = [
        client.post(URL, json={"image_base64": JPEG_B64}).status_code
        for _ in range(3)
    ]

    assert codes == [200, 200, 429]
    assert len(fake.calls) == 2


def test_analyze_requires_session_when_accounts_are_configured(
    client, with_auth
) -> None:
    use_analyzer(FakeAnalyzer(GarmentAnalysis()))
    body = {"image_base64": JPEG_B64}

    assert client.post(URL, json=body).status_code == 401
    assert client.post(URL, json=body, headers=bearer("basura")).status_code == 401
    ok = client.post(URL, json=body, headers=bearer(make_token()))
    assert ok.status_code == 200


def test_analyze_rate_limit_is_per_user(client, with_auth) -> None:
    limiter = RateLimiter(1)
    app.dependency_overrides[get_analyze_limiter] = lambda: limiter
    use_analyzer(FakeAnalyzer(GarmentAnalysis()))
    body = {"image_base64": JPEG_B64}
    ana = bearer(make_token())
    luis = bearer(make_token())

    assert client.post(URL, json=body, headers=ana).status_code == 200
    assert client.post(URL, json=body, headers=ana).status_code == 429
    # Misma IP, otra cuenta: no comparte el límite de Ana.
    assert client.post(URL, json=body, headers=luis).status_code == 200


def test_analyze_outside_development_needs_accounts(client, monkeypatch) -> None:
    from app.core.config import settings

    monkeypatch.setattr(settings, "environment", "production")
    use_analyzer(FakeAnalyzer(GarmentAnalysis()))
    response = client.post(URL, json={"image_base64": JPEG_B64})
    assert response.status_code == 503


def test_rate_limiter_window_slides() -> None:
    now = [0.0]
    limiter = RateLimiter(2, window_seconds=60, clock=lambda: now[0])

    assert limiter.retry_after("a") is None
    assert limiter.retry_after("a") is None
    assert limiter.retry_after("a") is not None
    assert limiter.retry_after("b") is None  # otra IP no se ve afectada
    now[0] = 61
    assert limiter.retry_after("a") is None


def test_rate_limiter_zero_disables_it() -> None:
    limiter = RateLimiter(0)
    assert all(limiter.retry_after("a") is None for _ in range(50))


# ----------------------------------------------------------- adaptador Gemini


def gemini_with(handler) -> GeminiGarmentAnalyzer:
    return GeminiGarmentAnalyzer(
        "clave-de-prueba",
        model="gemini-prueba",
        transport=httpx2.MockTransport(handler),
        retry_delay_seconds=0,
    )


def gemini_answer(text: str) -> dict:
    return {"candidates": [{"content": {"parts": [{"text": text}]}}]}


def test_gemini_sends_image_and_parses_answer() -> None:
    seen = {}

    def handler(request: httpx2.Request) -> httpx2.Response:
        seen["url"] = str(request.url)
        seen["key"] = request.headers["x-goog-api-key"]
        seen["body"] = json.loads(request.content)
        return httpx2.Response(
            200, json=gemini_answer('{"type": "boots", "colors": ["black"]}')
        )

    result = asyncio.run(gemini_with(handler).analyze(JPEG, "image/jpeg"))

    assert seen["url"] == (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        "gemini-prueba:generateContent"
    )
    assert "clave-de-prueba" not in seen["url"]
    assert seen["key"] == "clave-de-prueba"
    body = seen["body"]
    assert body["system_instruction"]["parts"][0]["text"] == SYSTEM_PROMPT
    image_part = body["contents"][0]["parts"][0]["inline_data"]
    assert image_part == {"mime_type": "image/jpeg", "data": JPEG_B64}
    assert body["generationConfig"]["responseMimeType"] == "application/json"
    assert result.type == GarmentType.boots
    assert result.category == Category.shoes
    assert result.colors == [Color.black]


@pytest.mark.parametrize(
    "response",
    [
        httpx2.Response(400, json={"error": "clave inválida"}),
        httpx2.Response(429, json={"error": "cuota"}),
        httpx2.Response(503, json={"error": "saturado"}),
        httpx2.Response(200, json={"candidates": []}),
        httpx2.Response(200, json={"promptFeedback": {"blockReason": "SAFETY"}}),
        httpx2.Response(200, json=gemini_answer("hola")),
    ],
)
def test_gemini_bad_answers_raise_provider_error(response) -> None:
    analyzer = gemini_with(lambda request: response)

    with pytest.raises(AIProviderError):
        asyncio.run(analyzer.analyze(JPEG, "image/jpeg"))


def test_gemini_timeout_is_reported() -> None:
    def handler(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ReadTimeout("lento", request=request)

    with pytest.raises(AIProviderTimeout):
        asyncio.run(gemini_with(handler).analyze(JPEG, "image/jpeg"))


def test_gemini_retries_once_when_overloaded() -> None:
    calls = []

    def handler(request: httpx2.Request) -> httpx2.Response:
        calls.append(request)
        if len(calls) == 1:
            return httpx2.Response(503, json={"error": "saturado"})
        return httpx2.Response(200, json=gemini_answer('{"type": "shirt"}'))

    result = asyncio.run(gemini_with(handler).analyze(JPEG, "image/jpeg"))

    assert len(calls) == 2
    assert result.type == GarmentType.shirt
