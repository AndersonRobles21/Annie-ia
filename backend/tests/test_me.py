import uuid

import pytest
from fastapi.testclient import TestClient

from app.main import app

from tokens import bearer, make_token

URL = "/api/v1/me"
PROFILE = {
    "name": "Ana",
    "member_since": "2026-11-30T10:00:00Z",
    "styles": ["minimal", "classic"],
    "favorite_colors": ["navy", "beige"],
    "onboarding_done": True,
}


@pytest.fixture
def client(with_auth, db_session_factory) -> TestClient:
    return TestClient(app)


def test_requires_a_session(client) -> None:
    response = client.get(URL)
    assert response.status_code == 401
    assert response.headers["www-authenticate"] == "Bearer"
    assert client.put(URL, json=PROFILE).status_code == 401
    assert client.get(URL, headers=bearer("basura")).status_code == 401


def test_without_supabase_configured_returns_503(db_session_factory) -> None:
    # Sin `with_auth`, el verificador es `None` (conftest).
    response = TestClient(app).get(URL, headers=bearer(make_token()))
    assert response.status_code == 503


def test_without_database_returns_503(with_auth, monkeypatch) -> None:
    # No depender de la DATABASE_URL que haya en backend/.env.
    monkeypatch.setattr("app.db.session._session_factory", lambda: None)
    response = TestClient(app).get(URL, headers=bearer(make_token()))
    assert response.status_code == 503


def test_new_account_has_no_profile_until_it_uploads_one(client) -> None:
    headers = bearer(make_token(email="ana@example.com"))
    assert client.get(URL, headers=headers).status_code == 404

    saved = client.put(URL, json=PROFILE, headers=headers)
    assert saved.status_code == 200
    body = saved.json()
    assert body["name"] == "Ana"
    # El correo sale del token, no de la app.
    assert body["email"] == "ana@example.com"
    assert body["styles"] == ["minimal", "classic"]
    assert body["favorite_colors"] == ["navy", "beige"]
    assert body["onboarding_done"] is True

    again = client.get(URL, headers=headers).json()
    assert again["name"] == "Ana"


def test_onboarding_stays_done_once_set(client) -> None:
    headers = bearer(make_token())
    client.put(URL, json=PROFILE, headers=headers)
    later = client.put(URL, json={**PROFILE, "onboarding_done": False}, headers=headers)
    assert later.json()["onboarding_done"] is True


def test_users_cannot_see_or_change_each_other(client) -> None:
    ana = bearer(make_token(uuid.uuid4(), email="ana@example.com"))
    luis = bearer(make_token(uuid.uuid4(), email="luis@example.com"))

    client.put(URL, json=PROFILE, headers=ana)
    # Luis no ve el perfil de Ana.
    assert client.get(URL, headers=luis).status_code == 404

    # Lo que guarda Luis no toca el de Ana.
    client.put(URL, json={**PROFILE, "name": "Luis"}, headers=luis)
    assert client.get(URL, headers=ana).json()["name"] == "Ana"
    assert client.get(URL, headers=luis).json()["name"] == "Luis"


@pytest.mark.parametrize(
    "change",
    [
        {"name": "   "},
        {"styles": ["inventado"]},
        {"favorite_colors": ["fucsia"]},
        # No se acepta elegir dueño ni correo desde la app.
        {"user_id": str(uuid.uuid4())},
        {"email": "otro@example.com"},
    ],
)
def test_rejects_invalid_profiles(client, change) -> None:
    response = client.put(URL, json={**PROFILE, **change}, headers=bearer(make_token()))
    assert response.status_code == 422


def test_duplicates_are_removed(client) -> None:
    body = {**PROFILE, "styles": ["minimal", "minimal"]}
    response = client.put(URL, json=body, headers=bearer(make_token()))
    assert response.json()["styles"] == ["minimal"]
