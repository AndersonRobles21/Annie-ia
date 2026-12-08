from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Request, status

from app.ai.gemini import GeminiGarmentAnalyzer
from app.ai.provider import AIProviderError, AIProviderTimeout, GarmentAnalyzer
from app.ai.schemas import AnalyzeGarmentRequest, GarmentAnalysis
from app.core.auth import CurrentUser, get_user_if_required
from app.core.config import settings
from app.core.rate_limit import RateLimiter

router = APIRouter(prefix="/garments", tags=["garments"])

analyze_limiter = RateLimiter(settings.analyze_rate_limit_per_minute)


def get_garment_analyzer() -> GarmentAnalyzer | None:
    """Proveedor configurado, o `None` si falta la clave. Las pruebas lo
    reemplazan con `app.dependency_overrides`."""
    key = settings.gemini_api_key
    if key is None or not key.get_secret_value():
        return None
    return GeminiGarmentAnalyzer(
        key.get_secret_value(),
        model=settings.gemini_model,
        base_url=settings.gemini_base_url,
        timeout_seconds=settings.ai_timeout_seconds,
    )


def get_analyze_limiter() -> RateLimiter:
    return analyze_limiter


def enforce_rate_limit(
    request: Request,
    limiter: Annotated[RateLimiter, Depends(get_analyze_limiter)],
    user: Annotated[CurrentUser | None, Depends(get_user_if_required)],
) -> None:
    # Con cuentas, el límite es por usuario (varias personas pueden compartir
    # IP); sin ellas (solo en desarrollo), por IP.
    if user is not None:
        client = f"usuario:{user.id}"
    else:
        client = request.client.host if request.client else "desconocido"
    wait = limiter.retry_after(client)
    if wait is not None:
        raise HTTPException(
            status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Demasiados análisis seguidos; espera un momento.",
            headers={"Retry-After": str(wait)},
        )


@router.post(
    "/analyze",
    response_model=GarmentAnalysis,
    dependencies=[Depends(enforce_rate_limit)],
)
async def analyze_garment(
    request: AnalyzeGarmentRequest,
    analyzer: Annotated[GarmentAnalyzer | None, Depends(get_garment_analyzer)],
) -> GarmentAnalysis:
    """Sugiere nombre, categoría, tipo, colores, temporadas y ocasiones a
    partir de la foto. No guarda la imagen. Exige sesión cuando las cuentas
    están configuradas (ver `enforce_rate_limit`)."""
    try:
        image = request.image_bytes()
    except ValueError as error:
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_CONTENT, detail=str(error)
        ) from error
    if analyzer is None:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="El análisis con IA no está configurado.",
        )
    try:
        return await analyzer.analyze(image, request.mime_type)
    except AIProviderTimeout as error:
        raise HTTPException(
            status.HTTP_504_GATEWAY_TIMEOUT, detail=str(error)
        ) from error
    except AIProviderError as error:
        raise HTTPException(status.HTTP_502_BAD_GATEWAY, detail=str(error)) from error
