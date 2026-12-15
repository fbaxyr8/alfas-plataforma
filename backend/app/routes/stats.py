"""Queries de indicadores para a dashboard (managers e administradores)."""
from flask import Blueprint, jsonify
from sqlalchemy import case, func, select

from ..database import get_session
from ..models import User, UserState
from ..security import login_required

bp = Blueprint("stats", __name__, url_prefix="/api/stats")


@bp.get("/users")
@login_required("manager", "admin")
def users_summary():
    """US_B013 – número de utilizadores registados e de utilizadores ativos.

    SQL equivalente:
        SELECT COUNT(u.id) AS registados,
               SUM(CASE WHEN s.state = 'ACTIVE' THEN 1 ELSE 0 END) AS ativos
        FROM users u JOIN userstates s ON s.id = u.userstate_id
        WHERE s.state <> 'DELETED';
    """
    query = (
        select(func.count(User.id), func.sum(case((UserState.state == "ACTIVE", 1), else_=0)))
        .join(User.state)
        .where(UserState.state != "DELETED")
    )
    registered, active = get_session().execute(query).one()
    return jsonify(registados=registered, ativos=active or 0)
