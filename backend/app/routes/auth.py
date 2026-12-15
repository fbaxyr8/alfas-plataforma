"""Registo e autenticação de utilizadores."""
import secrets
from datetime import date, datetime, timedelta, timezone

from flask import Blueprint, current_app, jsonify, request
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError

from ..database import get_session
from ..models import Gender, Language, ParentalConsent, Role, SchoolYear, User, UserState
from ..responses import error
from ..security import burn_password_check, check_password, create_token, hash_password
from ..validation import validate_registration

bp = Blueprint("auth", __name__, url_prefix="/api/auth")

# Mensagem de cada estado de conta que ainda não (ou já não) permite entrar na plataforma.
BLOCKED_STATES = {
    "PENDING_VERIFICATION": "Confirme o seu email antes de iniciar sessão.",
    "PENDING_CONSENT": "A conta aguarda o consentimento do encarregado de educação.",
    "SUSPENDED": "A conta está suspensa. Contacte a equipa da plataforma.",
    "PENDING_DELETION": "A conta tem um pedido de eliminação em curso.",
    "DELETED": "A conta foi eliminada.",
}


def utc_now():
    """Data e hora atuais em UTC, sem fuso (as colunas DATETIME guardam UTC)."""
    return datetime.now(timezone.utc).replace(tzinfo=None)


def _reference(session, model, column, value):
    """Linha de uma tabela de domínio; falha se os dados iniciais não estiverem carregados."""
    row = session.scalar(select(model).where(column == value))
    if row is None:
        raise LookupError(f"{model.__tablename__}: falta o valor inicial '{value}'")
    return row


@bp.post("/register")
def register():
    """US_B010 – regista um utilizador. Menores ficam com um pedido de consentimento parental."""
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return error("Pedido inválido: envie os dados em JSON.", 400)

    values, errors = validate_registration(data, date.today(), current_app.config["ADULT_AGE"])
    session = get_session()
    if values["gender_id"] is not None and session.get(Gender, values["gender_id"]) is None:
        errors["gender_id"] = "Género inválido."
    if values["schoolyear_id"] is not None and session.get(SchoolYear, values["schoolyear_id"]) is None:
        errors["schoolyear_id"] = "Ano de escolaridade inválido."
    if errors:
        return error("Dados inválidos.", 400, campos=errors)

    if session.scalar(select(User.id).where(User.email == values["email"])) is not None:
        return error("Já existe uma conta com este email.", 409)

    now = utc_now()
    # Estado inicial do diagrama de estados: a conta só fica ativa depois de confirmar o email
    # e, no caso de menores, depois do consentimento do encarregado de educação.
    user = User(
        name=values["name"],
        email=values["email"],
        password=hash_password(values["password"]),
        birth_date=values["birth_date"],
        gender_id=values["gender_id"],
        schoolyear_id=values["schoolyear_id"],
        state=_reference(session, UserState, UserState.state, "PENDING_VERIFICATION"),
        language=_reference(session, Language, Language.code, "pt"),
        created_at=now,
    )
    user.roles.append(_reference(session, Role, Role.name, "user"))
    if values["is_minor"]:
        user.parental_consent = ParentalConsent(
            guardian_name=values["guardian_name"],
            guardian_email=values["guardian_email"],
            token=secrets.token_hex(32),
            status="PENDING",
            requested_at=now,
            expires_at=now + timedelta(days=current_app.config["CONSENT_DAYS"]),
        )
    session.add(user)
    try:
        session.commit()
    except IntegrityError:
        session.rollback()
        return error("Já existe uma conta com este email.", 409)

    return jsonify(id=user.id, estado="PENDING_VERIFICATION", consentimento_parental=values["is_minor"]), 201


@bp.post("/login")
def login():
    """US_B011 – valida as credenciais e devolve um token de sessão (JWT)."""
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return error("Pedido inválido: envie os dados em JSON.", 400)
    email = data.get("email").strip().lower() if isinstance(data.get("email"), str) else ""
    password = data.get("password") if isinstance(data.get("password"), str) else ""
    if not email or not password:
        return error("Indique o email e a palavra-passe.", 400)

    user = get_session().scalar(select(User).where(User.email == email))
    if user is None:
        burn_password_check(password)
        return error("Email ou palavra-passe incorretos.", 401)
    if not check_password(password, user.password):
        return error("Email ou palavra-passe incorretos.", 401)
    if user.state.state in BLOCKED_STATES:
        return error(BLOCKED_STATES[user.state.state], 403, estado=user.state.state)

    roles = sorted(role.name for role in user.roles)
    token, expires_in = create_token(user.id, roles)
    return jsonify(
        token=token,
        tipo="Bearer",
        expira_em=expires_in,
        utilizador={"id": user.id, "name": user.name, "email": user.email, "perfis": roles},
    )
