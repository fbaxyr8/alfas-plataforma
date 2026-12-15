"""Perfil do utilizador autenticado."""
from flask import Blueprint, g, jsonify, request

from ..database import get_session
from ..models import Gender, Language, SchoolYear, User
from ..responses import error
from ..security import login_required
from ..validation import validate_profile_update
from .auth import utc_now

bp = Blueprint("users", __name__, url_prefix="/api/users")

LOOKUPS = {"gender_id": (Gender, "Género inválido."), "schoolyear_id": (SchoolYear, "Ano de escolaridade inválido."),
           "language_id": (Language, "Idioma inválido.")}


def profile_json(user):
    """Dados do perfil devolvidos ao cliente (nunca inclui a palavra-passe)."""
    return {
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "birth_date": user.birth_date.isoformat(),
        "gender_id": user.gender_id,
        "gender": user.gender.gender if user.gender else None,
        "schoolyear_id": user.schoolyear_id,
        "schoolyear": user.schoolyear.schoolyear if user.schoolyear else None,
        "language_id": user.language_id,
        "language": user.language.code,
        "img_url": user.img_url,
        "estado": user.state.state,
        "perfis": sorted(role.name for role in user.roles),
        "created_at": user.created_at.isoformat(),
    }


def _current_user(session):
    """Utilizador do token, ou None se a conta já não existir."""
    user = session.get(User, g.user_id)
    return None if user is None or user.state.state == "DELETED" else user


@bp.get("/me")
@login_required()
def get_profile():
    """US_B012 – devolve os dados pessoais do utilizador autenticado."""
    user = _current_user(get_session())
    if user is None:
        return error("Utilizador não encontrado.", 404)
    return jsonify(profile_json(user))


@bp.put("/me")
@login_required()
def update_profile():
    """US_B012 – atualiza os dados pessoais que o utilizador pode alterar."""
    data = request.get_json(silent=True)
    if not isinstance(data, dict) or not data:
        return error("Pedido inválido: envie em JSON os campos a alterar.", 400)
    session = get_session()
    user = _current_user(session)
    if user is None:
        return error("Utilizador não encontrado.", 404)

    values, errors = validate_profile_update(data)
    for field, (model, message) in LOOKUPS.items():
        if values.get(field) is not None and session.get(model, values[field]) is None:
            errors[field] = message
    if errors:
        return error("Dados inválidos.", 400, campos=errors)

    for field, value in values.items():
        setattr(user, field, value)
    user.updated_at = utc_now()
    session.commit()
    session.refresh(user)
    return jsonify(profile_json(user))
