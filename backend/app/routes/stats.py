"""Queries de indicadores para a dashboard (managers e administradores)."""
from flask import Blueprint, jsonify
from sqlalchemy import case, func, select

from ..database import get_session
from ..models import Resource, ResourceState, ResourceUser, User, UserState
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


@bp.get("/platform")
@login_required("manager", "admin")
def platform_summary():
    """US_B014 – número de recursos publicados e de inscrições realizadas até ao momento.

    SQL equivalente:
        SELECT (SELECT COUNT(*) FROM resources r
                JOIN resourcestates s ON s.id = r.resourcestate_id
                WHERE s.state = 'PUBLISHED') AS recursos_publicados,
               (SELECT COUNT(*) FROM resource_user) AS inscricoes;
    """
    published = (
        select(func.count(Resource.id)).join(Resource.state).where(ResourceState.state == "PUBLISHED")
    ).scalar_subquery()
    enrollments = select(func.count(ResourceUser.id)).scalar_subquery()
    resources, enrolled = get_session().execute(select(published, enrollments)).one()
    return jsonify(recursos_publicados=resources, inscricoes=enrolled)
