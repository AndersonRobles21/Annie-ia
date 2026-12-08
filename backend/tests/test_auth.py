import time
import uuid

import jwt
import pytest
from cryptography.hazmat.primitives.asymmetric import ec

from app.core.auth import InvalidToken, TokenVerifier

from tokens import ISSUER, SECRET, make_token

VERIFIER = TokenVerifier(issuer=ISSUER, audience="authenticated", hs256_secret=SECRET)


def test_valid_token_gives_user_and_email() -> None:
    user_id = uuid.uuid4()
    user = VERIFIER.verify(make_token(user_id, email="ana@example.com"))
    assert user.id == user_id
    assert user.email == "ana@example.com"


def test_token_issued_ahead_of_a_slow_server_clock_is_accepted() -> None:
    # Pasó con un PC atrasado ~1 min: Supabase emite el token «en el futuro».
    now = int(time.time())
    token = jwt.encode(
        {"sub": str(uuid.uuid4()), "role": "authenticated", "aud": "authenticated",
         "iss": ISSUER, "iat": now + 120, "exp": now + 3600},
        SECRET,
        algorithm="HS256",
    )
    assert VERIFIER.verify(token).email is None


@pytest.mark.parametrize(
    "token",
    [
        make_token(secret="otro-secreto-distinto-de-32-bytes-o-mas"),
        make_token(expires_in=-3600),
        make_token(audience="otra-audiencia"),
        make_token(issuer="https://otro.supabase.co/auth/v1"),
        # La clave pública `anon` es un JWT del proyecto pero no un usuario.
        make_token(role="anon"),
        make_token("no-es-un-uuid"),
        "esto-no-es-un-jwt",
    ],
    ids=[
        "firma",
        "caducado",
        "audiencia",
        "emisor",
        "anon",
        "sub",
        "basura",
    ],
)
def test_invalid_tokens_are_rejected(token: str) -> None:
    with pytest.raises(InvalidToken):
        VERIFIER.verify(token)


def test_unsigned_token_is_rejected() -> None:
    token = jwt.encode(
        {"sub": str(uuid.uuid4()), "role": "authenticated", "aud": "authenticated",
         "iss": ISSUER, "exp": int(time.time()) + 60},
        None,
        algorithm="none",
    )
    with pytest.raises(InvalidToken):
        VERIFIER.verify(token)


def test_hs256_is_rejected_without_legacy_secret() -> None:
    verifier = TokenVerifier(issuer=ISSUER, audience="authenticated")
    with pytest.raises(InvalidToken):
        verifier.verify(make_token())


class _FakeJwks:
    """Sustituye la descarga de `/.well-known/jwks.json`."""

    def __init__(self, public_key: object) -> None:
        self.public_key = public_key

    def get_signing_key_from_jwt(self, token: str) -> object:
        return type("Key", (), {"key": self.public_key})()


def test_asymmetric_es256_token_is_accepted() -> None:
    private_key = ec.generate_private_key(ec.SECP256R1())
    verifier = TokenVerifier(
        issuer=ISSUER,
        audience="authenticated",
        jwks_client=_FakeJwks(private_key.public_key()),  # type: ignore[arg-type]
    )
    user_id = uuid.uuid4()
    token = jwt.encode(
        {"sub": str(user_id), "role": "authenticated", "aud": "authenticated",
         "iss": ISSUER, "exp": int(time.time()) + 60},
        private_key,
        algorithm="ES256",
        headers={"kid": "clave-1"},
    )
    assert verifier.verify(token).id == user_id

    # Firmado con otra clave: rechazado.
    other = ec.generate_private_key(ec.SECP256R1())
    forged = jwt.encode(
        {"sub": str(user_id), "role": "authenticated", "aud": "authenticated",
         "iss": ISSUER, "exp": int(time.time()) + 60},
        other,
        algorithm="ES256",
        headers={"kid": "clave-1"},
    )
    with pytest.raises(InvalidToken):
        verifier.verify(forged)
