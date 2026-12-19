"""Testes dos conteúdos públicos (US_B007) e das listas dos formulários."""
from datetime import date, timedelta

import pytest
from sqlalchemy import select

from app.models import Activity, HealthArea, News, ResourceState
from app.routes.auth import utc_now

PUBLISHED, DRAFT = 2, 1


@pytest.fixture
def areas(db):
    """Área 1 (Nutrição, publicada, já existe), área 2 publicada e área 3 em rascunho."""
    db.add_all([
        HealthArea(id=2, title="Sono", subtitle="Dormir bem", icon="lua", resourcestate_id=PUBLISHED),
        HealthArea(id=3, title="Dependências", resourcestate_id=DRAFT),
    ])
    db.commit()


def add_news(db, title, days_ago, area=None, state=PUBLISHED):
    db.add(News(title=title, news_date=date.today() - timedelta(days=days_ago), healtharea_id=area,
                resourcestate_id=state))
    db.commit()


def add_activity(db, title, days_from_now, area=None, state=PUBLISHED):
    db.add(Activity(title=title, activity_datetime=utc_now() + timedelta(days=days_from_now),
                    healtharea_id=area, resourcestate_id=state))
    db.commit()


def titles(resp):
    assert resp.status_code == 200, resp.get_json()
    return [item["title"] for item in resp.get_json()]


def test_listas_dos_formularios(client):
    data = client.get("/api/lookups").get_json()
    assert data["genders"][0] == {"id": 1, "gender": "Feminino"}
    assert [s["schoolyear"] for s in data["schoolyears"]][:2] == ["7.º ano", "8.º ano"]
    assert data["languages"] == [{"id": 1, "code": "pt"}, {"id": 2, "code": "en"}]


def test_areas_de_saude_so_publicadas(client, db, areas):
    resp = client.get("/api/health-areas")
    assert titles(resp) == ["Nutrição", "Sono"]
    assert resp.get_json()[1]["subtitle"] == "Dormir bem"


def test_noticias_publicadas_da_mais_recente_para_a_mais_antiga(client, db, areas):
    add_news(db, "Antiga", 10, area=1)
    add_news(db, "Recente", 1, area=2)
    add_news(db, "Rascunho", 0, state=DRAFT)
    add_news(db, "Arquivada", 3, state=db.scalar(select(ResourceState.id).where(ResourceState.state == "ARCHIVED")))
    resp = client.get("/api/news")
    assert titles(resp) == ["Recente", "Antiga"]
    assert resp.get_json()[0]["healtharea"] == {"id": 2, "title": "Sono"}


def test_noticias_por_area(client, db, areas):
    add_news(db, "Sobre nutrição", 2, area=1)
    add_news(db, "Sobre sono", 1, area=2)
    add_news(db, "Geral", 0)
    assert titles(client.get("/api/news?area=1")) == ["Sobre nutrição"]
    assert client.get("/api/news?area=abc").status_code == 400


def test_agenda_proximas_e_passadas(client, db, areas):
    add_activity(db, "Daqui a 10 dias", 10, area=2)
    add_activity(db, "Amanhã", 1)
    add_activity(db, "Ontem", -1)
    add_activity(db, "Há um mês", -30)
    add_activity(db, "Rascunho", 5, state=DRAFT)
    # Próximas: da mais próxima para a mais distante; passadas: da mais recente para a mais antiga.
    assert titles(client.get("/api/activities")) == ["Amanhã", "Daqui a 10 dias"]
    assert titles(client.get("/api/activities?periodo=passadas")) == ["Ontem", "Há um mês"]
    assert titles(client.get("/api/activities?area=2")) == ["Daqui a 10 dias"]


def test_agenda_rejeita_parametros_invalidos(client):
    assert client.get("/api/activities?periodo=amanha").status_code == 400
    assert client.get("/api/activities?area=0").status_code == 400
