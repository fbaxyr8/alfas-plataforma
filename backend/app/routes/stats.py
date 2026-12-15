"""Queries de indicadores para a dashboard (managers e administradores)."""
from flask import Blueprint, g, jsonify
from sqlalchemy import case, func, select

from ..database import get_session
from ..models import Resource, ResourceState, ResourceUser, User, UserState
from ..responses import error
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
    # No MySQL, SUM devolve DECIMAL; o int() garante números (e não texto) no JSON.
    return jsonify(registados=int(registered), ativos=int(active or 0))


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
    return jsonify(recursos_publicados=int(resources), inscricoes=int(enrolled))


@bp.get("/users/<int:user_id>/completed")
@login_required()
def completed_resources(user_id):
    """US_B015 – número de recursos concluídos por um utilizador.

    O próprio utilizador vê os seus; managers e administradores veem os de qualquer utilizador.

    SQL equivalente:
        SELECT COUNT(*) AS recursos_concluidos
        FROM resource_user
        WHERE user_id = :user_id AND completed_at IS NOT NULL;
    """
    if user_id != g.user_id and not {"manager", "admin"} & set(g.roles):
        return error("Não tens permissão para este pedido.", 403)
    session = get_session()
    if session.get(User, user_id) is None:
        return error("Utilizador não encontrado.", 404)
    completed = session.scalar(
        select(func.count(ResourceUser.id))
        .where(ResourceUser.user_id == user_id, ResourceUser.completed_at.is_not(None))
    )
    return jsonify(utilizador=user_id, recursos_concluidos=int(completed))
