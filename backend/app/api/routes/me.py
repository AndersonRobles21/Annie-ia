"""Perfil de la cuenta. Primer recurso con dueño: todas las consultas filtran
por el usuario del token, nunca por datos que envíe la app."""

from datetime import UTC, datetime
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.schemas.profile import ProfileIn, ProfileOut
from app.core.auth import CurrentUser, get_current_user
from app.db.models import Profile
from app.db.session import get_db

router = APIRouter(prefix="/me", tags=["cuenta"])

UserDep = Annotated[CurrentUser, Depends(get_current_user)]
DbDep = Annotated[Session, Depends(get_db)]


def _to_out(profile: Profile) -> ProfileOut:
    return ProfileOut(
        name=profile.name,
        email=profile.email,
        member_since=profile.member_since,
        styles=profile.styles,
        favorite_colors=profile.favorite_colors,
        onboarding_done=profile.onboarding_done_at is not None,
        updated_at=profile.updated_at,
    )


@router.get("", response_model=ProfileOut)
def get_my_profile(user: UserDep, db: DbDep) -> ProfileOut:
    """Perfil guardado en la nube; 404 si esta cuenta aún no subió uno."""
    profile = db.get(Profile, user.id)
    if profile is None:
        raise HTTPException(
            status.HTTP_404_NOT_FOUND, detail="Esta cuenta aún no tiene perfil."
        )
    return _to_out(profile)


@router.put("", response_model=ProfileOut)
def put_my_profile(body: ProfileIn, user: UserDep, db: DbDep) -> ProfileOut:
    """Crea o reemplaza el perfil de la cuenta."""
    now = datetime.now(UTC)
    profile = db.get(Profile, user.id)
    if profile is None:
        profile = Profile(user_id=user.id, created_at=now)
        db.add(profile)
    profile.name = body.name
    profile.email = user.email or ""
    profile.member_since = body.member_since
    profile.styles = [style.value for style in body.styles]
    profile.favorite_colors = [color.value for color in body.favorite_colors]
    if body.onboarding_done and profile.onboarding_done_at is None:
        profile.onboarding_done_at = now
    profile.updated_at = now
    db.commit()
    return _to_out(profile)
