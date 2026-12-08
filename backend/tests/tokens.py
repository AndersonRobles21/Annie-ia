"""Tokens de prueba firmados con HS256 (como el «Legacy JWT secret»)."""

import time
import uuid

import jwt

ISSUER = "https://prueba.supabase.co/auth/v1"
SECRET = "secreto-de-pruebas-de-al-menos-32-bytes!!"


def make_token(
    user_id: uuid.UUID | str | None = None,
    *,
    email: str | None = "ana@example.com",
    role: str = "authenticated",
    audience: str = "authenticated",
    issuer: str = ISSUER,
    expires_in: int = 3600,
    secret: str = SECRET,
) -> str:
    now = int(time.time())
    claims: dict[str, object] = {
        "sub": str(user_id or uuid.uuid4()),
        "role": role,
        "aud": audience,
        "iss": issuer,
        "iat": now,
        "exp": now + expires_in,
    }
    if email is not None:
        claims["email"] = email
    return jwt.encode(claims, secret, algorithm="HS256")


def bearer(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}
