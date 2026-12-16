"""Conteúdos públicos (US_B007) e valores das listas dos formulários (US_B005, US_B008).

Estes endpoints não exigem sessão: servem as páginas que os visitantes não registados também veem.
Só devolvem conteúdos no estado PUBLISHED.
"""
from flask import Blueprint, jsonify, request
from sqlalchemy import select

from ..database import get_session
from ..models import Activity, Gender, HealthArea, Language, News, ResourceState, SchoolYear
from ..responses import error
from .auth import utc_now

bp = Blueprint("public", __name__, url_prefix="/api")

MAX_ITEMS = 50
PERIODS = ("proximas", "passadas")


def _published(model):
    """Consulta dos registos publicados de uma tabela de conteúdos."""
    return select(model).join(model.state).where(ResourceState.state == "PUBLISHED")


def _area_filter():
    """Valor do parâmetro ?area=<id>. Devolve (id ou None, mensagem de erro ou None)."""
    value = request.args.get("area", "")
    if value == "":
        return None, None
    if not value.isdigit() or int(value) <= 0:
        return None, "Área de saúde inválida."
    return int(value), None


def _area_json(area):
    return {"id": area.id, "title": area.title} if area else None


@bp.get("/lookups")
def lookups():
    """Valores das tabelas de domínio usados nos formulários de registo e de perfil."""
    session = get_session()
    return jsonify(
        genders=[{"id": g.id, "gender": g.gender} for g in session.scalars(select(Gender).order_by(Gender.id))],
        schoolyears=[{"id": s.id, "schoolyear": s.schoolyear}
                     for s in session.scalars(select(SchoolYear).order_by(SchoolYear.id))],
        languages=[{"id": lang.id, "code": lang.code}
                   for lang in session.scalars(select(Language).order_by(Language.id))],
    )


@bp.get("/health-areas")
def health_areas():
    """US_B007 – áreas de saúde publicadas."""
    areas = get_session().scalars(_published(HealthArea).order_by(HealthArea.id))
    return jsonify([
        {
            "id": area.id,
            "title": area.title,
            "subtitle": area.subtitle,
            "description": area.description,
            "icon": area.icon,
            "img_url": area.img_url,
            "video_url": area.video_url,
        }
        for area in areas
    ])


@bp.get("/news")
def news():
    """US_B007 – notícias publicadas, da mais recente para a mais antiga. Filtro opcional ?area=<id>."""
    area_id, message = _area_filter()
    if message:
        return error(message, 400)
    query = _published(News)
    if area_id is not None:
        query = query.where(News.healtharea_id == area_id)
    items = get_session().scalars(query.order_by(News.news_date.desc(), News.id.desc()).limit(MAX_ITEMS))
    return jsonify([
        {
            "id": item.id,
            "title": item.title,
            "description": item.description,
            "author": item.author,
            "news_date": item.news_date.isoformat(),
            "img_url": item.img_url,
            "healtharea": _area_json(item.healtharea),
        }
        for item in items
    ])


@bp.get("/activities")
def activities():
    """US_B007 – agenda de atividades publicadas.

    ?periodo=proximas (por omissão) devolve as atividades a partir de agora, da mais próxima para a
    mais distante; ?periodo=passadas devolve as anteriores, da mais recente para a mais antiga.
    Filtro opcional ?area=<id>.
    """
    period = request.args.get("periodo", "proximas")
    if period not in PERIODS:
        return error("Período inválido: usa 'proximas' ou 'passadas'.", 400)
    area_id, message = _area_filter()
    if message:
        return error(message, 400)

    now = utc_now()
    query = _published(Activity)
    if period == "proximas":
        query = query.where(Activity.activity_datetime >= now).order_by(Activity.activity_datetime)
    else:
        query = query.where(Activity.activity_datetime < now).order_by(Activity.activity_datetime.desc())
    if area_id is not None:
        query = query.where(Activity.healtharea_id == area_id)
    items = get_session().scalars(query.limit(MAX_ITEMS))
    return jsonify([
        {
            "id": item.id,
            "title": item.title,
            "description": item.description,
            "activity_datetime": item.activity_datetime.isoformat(),
            "url": item.url,
            "healtharea": _area_json(item.healtharea),
        }
        for item in items
    ])
