"""Verificación de las sesiones de Supabase Auth.

La app Flutter inicia sesión directamente con Supabase y envía el token de
acceso (JWT) en `Authorization: Bearer ...`. Aquí solo se comprueba: firma,
emisor, audiencia, caducidad y que sea un usuario (no la clave pública
`anon`). Nunca se confía en ids enviados en el cuerpo de las peticiones.
"""

import logging
from dataclasses import dataclass
from functools import lru_cache
from typing import Annotated
from uuid import UUID

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.config import settings

# Algoritmos asimétricos que usa Supabase con claves de firma (JWKS).
ASYMMETRIC_ALGORITHMS = ["ES256", "RS256"]

# El logger de uvicorn se ve en la consola del servidor sin más configuración.
_log = logging.getLogger("uvicorn.error")


@dataclass(frozen=True)
class CurrentUser:
    id: UUID
    email: str | None


class InvalidToken(Exception):
    """Token ausente de datos, mal firmado, caducado o de otro proyecto."""


class TokenVerifier:
    """Valida tokens de un proyecto de Supabase.

    `jwks_client` resuelve las claves públicas por `kid` (se cachean);
    `hs256_secret` solo se usa si el token viene firmado con HS256. Cada
    algoritmo se verifica con su propio tipo de clave, así que un token no
    puede elegir el algoritmo para saltarse la verificación.
    """

    def __init__(
        self,
        *,
        issuer: str,
        audience: str,
        jwks_client: jwt.PyJWKClient | None = None,
        hs256_secret: str | None = None,
    ) -> None:
        self.issuer = issuer
        self.audience = audience
        self.jwks_client = jwks_client
        self.hs256_secret = hs256_secret

    def verify(self, token: str) -> CurrentUser:
        try:
            header = jwt.get_unverified_header(token)
            algorithm = header.get("alg")
            if algorithm == "HS256" and self.hs256_secret:
                key: object = self.hs256_secret
                algorithms = ["HS256"]
            elif algorithm in ASYMMETRIC_ALGORITHMS and self.jwks_client:
                key = self.jwks_client.get_signing_key_from_jwt(token).key
                algorithms = ASYMMETRIC_ALGORITHMS
            else:
                raise InvalidToken("Algoritmo de firma no admitido.")
            claims = jwt.decode(
                token,
                key,
                algorithms=algorithms,
                audience=self.audience,
                issuer=self.issuer,
                # `iat` en el futuro solo indica relojes desfasados (un PC con
                # la hora atrasada rechazaba sesiones recién emitidas); la
                # caducidad (`exp`) sigue verificándose.
                options={
                    "require": ["exp", "sub", "aud", "iss"],
                    "verify_iat": False,
                },
                leeway=30,
            )
        except jwt.PyJWTError as error:
            raise InvalidToken(str(error)) from error

        # La clave `anon` de Supabase también es un JWT válido del proyecto,
        # pero no identifica a nadie.
        if claims.get("role") != "authenticated":
            raise InvalidToken("El token no es de un usuario.")
        try:
            user_id = UUID(str(claims["sub"]))
        except ValueError as error:
            raise InvalidToken("Identificador de usuario no válido.") from error
        email = claims.get("email")
        return CurrentUser(
            id=user_id, email=email if isinstance(email, str) and email else None
        )


@lru_cache
def _verifier_from_settings() -> TokenVerifier | None:
    if not settings.supabase_url:
        return None
    base = settings.supabase_url.rstrip("/")
    secret = settings.supabase_jwt_secret
    return TokenVerifier(
        issuer=f"{base}/auth/v1",
        audience=settings.jwt_audience,
        jwks_client=jwt.PyJWKClient(
            f"{base}/auth/v1/.well-known/jwks.json",
            cache_keys=True,
            lifespan=600,
            timeout=10,
        ),
        hs256_secret=secret.get_secret_value() if secret else None,
    )


def get_token_verifier() -> TokenVerifier | None:
    """Verificador configurado, o `None` sin Supabase. Las pruebas lo
    reemplazan con `app.dependency_overrides`."""
    return _verifier_from_settings()


_bearer = HTTPBearer(auto_error=False)


def _unauthorized(detail: str) -> HTTPException:
    return HTTPException(
        status.HTTP_401_UNAUTHORIZED,
        detail=detail,
        headers={"WWW-Authenticate": "Bearer"},
    )


def _authenticate(
    verifier: TokenVerifier, credentials: HTTPAuthorizationCredentials | None
) -> CurrentUser:
    if credentials is None or not credentials.credentials:
        _log.warning("Petición sin token de sesión (Authorization: Bearer).")
        raise _unauthorized("Inicia sesión para continuar.")
    try:
        return verifier.verify(credentials.credentials)
    except InvalidToken as error:
        # Solo el motivo (nunca el token), para diagnosticar 401 en consola.
        _log.warning("Token rechazado: %s", error)
        raise _unauthorized("La sesión no es válida o caducó.") from error
    except jwt.PyJWKClientConnectionError as error:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="No se pudo comprobar la sesión. Inténtalo de nuevo.",
        ) from error


# Funciones síncronas a propósito: FastAPI las ejecuta en un hilo aparte, así
# que la primera descarga de las claves públicas no bloquea el servidor.
def get_current_user(
    verifier: Annotated[TokenVerifier | None, Depends(get_token_verifier)],
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> CurrentUser:
    """Usuario de la petición; 401 sin sesión válida."""
    if verifier is None:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Las cuentas no están configuradas en el servidor.",
        )
    return _authenticate(verifier, credentials)


def get_user_if_required(
    verifier: Annotated[TokenVerifier | None, Depends(get_token_verifier)],
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
) -> CurrentUser | None:
    """Para endpoints que existían antes de las cuentas: exige sesión cuando
    Supabase está configurado. Sin Supabase solo se permite en desarrollo,
    para no publicar por error un servidor abierto."""
    if verifier is None:
        if settings.is_development:
            return None
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Las cuentas no están configuradas en el servidor.",
        )
    return _authenticate(verifier, credentials)
