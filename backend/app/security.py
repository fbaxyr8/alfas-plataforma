"""Funções de segurança: hash das palavras-passe (bcrypt, RNF15) e tokens de sessão (JWT)."""
from datetime import datetime, timedelta, timezone
from functools import wraps

import bcrypt
import jwt
from flask import current_app, g, request

from .responses import error

_dummy_hash = None


def hash_password(password):
    """Devolve o hash bcrypt da palavra-passe, para guardar em users.password."""
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def check_password(password, password_hash):
    """Indica se a palavra-passe corresponde ao hash guardado."""
    return bcrypt.checkpw(password.encode("utf-8"), password_hash.encode("utf-8"))


def burn_password_check(password):
    """Gasta o mesmo tempo de uma verificação real quando o email não existe.

    Assim, o tempo de resposta do login não revela que emails estão registados.
    """
    global _dummy_hash
    if _dummy_hash is None:
        _dummy_hash = hash_password("palavra-passe-que-nunca-coincide")
    check_password(password, _dummy_hash)


def create_token(user_id, roles):
    """Token de sessão (JWT assinado com SECRET_KEY) com o utilizador, os perfis e a validade."""
    now = datetime.now(timezone.utc)
    hours = current_app.config["TOKEN_HOURS"]
    payload = {"sub": str(user_id), "roles": roles, "iat": now, "exp": now + timedelta(hours=hours)}
    return jwt.encode(payload, current_app.config["SECRET_KEY"], algorithm="HS256"), hours * 3600


def login_required(*roles):
    """Exige um token válido no cabeçalho Authorization: Bearer <token>.

    Se forem indicados perfis (ex.: "manager", "admin"), o utilizador tem de ter pelo menos um.
    Dentro do endpoint, g.user_id e g.roles identificam quem fez o pedido.
    """
    def decorator(view):
        @wraps(view)
        def wrapper(*args, **kwargs):
            scheme, _, token = request.headers.get("Authorization", "").partition(" ")
            if scheme.lower() != "bearer" or not token:
                return error("Autenticação necessária.", 401)
            try:
                payload = jwt.decode(token, current_app.config["SECRET_KEY"], algorithms=["HS256"])
            except jwt.ExpiredSignatureError:
                return error("A sessão expirou. Inicia sessão novamente.", 401)
            except jwt.InvalidTokenError:
                return error("Token inválido.", 401)
            g.user_id = int(payload["sub"])
            g.roles = payload.get("roles", [])
            if roles and not set(roles) & set(g.roles):
                return error("Não tens permissão para este pedido.", 403)
            return view(*args, **kwargs)
        return wrapper
    return decorator
