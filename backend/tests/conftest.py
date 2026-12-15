"""Configuração comum dos testes: API ligada a uma base de dados SQLite temporária."""
import sys
from datetime import date, datetime
from pathlib import Path

import pytest
from sqlalchemy.orm import Session

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from sqlalchemy import select  # noqa: E402

from app import create_app  # noqa: E402
from app.database import Base  # noqa: E402
from app.models import (Gender, HealthArea, Language, Resource, ResourceState, ResourceType,  # noqa: E402
                        ResourceUser, Role, SchoolYear, User, UserState)
from app.security import hash_password  # noqa: E402


def _rows(column, values):
    return [{"id": i, column: value} for i, value in enumerate(values, 1)]


# Valores iniciais das tabelas de domínio (Anexo A do relatório da Sprint A).
REFERENCE_DATA = {
    Gender: _rows("gender", ["Feminino", "Masculino", "Outro", "Prefiro não dizer"]),
    SchoolYear: _rows("schoolyear", ["7.º ano", "8.º ano", "9.º ano", "10.º ano", "11.º ano", "12.º ano",
                                     "Não aplicável"]),
    UserState: _rows("state", ["PENDING_VERIFICATION", "PENDING_CONSENT", "ACTIVE", "SUSPENDED",
                               "PENDING_DELETION", "DELETED"]),
    Language: _rows("code", ["pt", "en"]),
    Role: _rows("name", ["user", "manager", "admin"]),
    ResourceState: _rows("state", ["DRAFT", "PUBLISHED", "ARCHIVED"]),
    ResourceType: _rows("type", ["Workshop", "Webinar"]),
    HealthArea: [{"id": 1, "title": "Nutrição", "resourcestate_id": 2}],
}


def years_ago(years, today=None):
    """Data de há `years` anos (29 de fevereiro passa a 28 nos anos não bissextos)."""
    today = today or date.today()
    try:
        return today.replace(year=today.year - years)
    except ValueError:
        return today.replace(year=today.year - years, day=28)


@pytest.fixture
def app(tmp_path):
    app = create_app({"TESTING": True, "SECRET_KEY": "chave-de-teste-com-pelo-menos-32-bytes",
                      "DATABASE_URL": f"sqlite:///{tmp_path / 'alfas-teste.db'}"})
    engine = app.extensions["db_engine"]
    Base.metadata.create_all(engine)
    with Session(engine) as session:
        for model, rows in REFERENCE_DATA.items():  # pela ordem do dicionário, por causa das FK
            session.add_all(model(**row) for row in rows)
            session.flush()
        session.commit()
    yield app
    engine.dispose()


@pytest.fixture
def client(app):
    return app.test_client()


@pytest.fixture
def db(app):
    """Sessão para preparar e verificar dados diretamente na base de dados de teste."""
    with Session(app.extensions["db_engine"]) as session:
        yield session


def create_user(db, email, password="segredo123", state="ACTIVE", roles=("user",), **fields):
    """Cria um utilizador diretamente na base de dados (sem passar pelo registo)."""
    user = User(
        name=fields.pop("name", "Utilizador de Teste"),
        email=email,
        password=hash_password(password),
        birth_date=fields.pop("birth_date", years_ago(20)),
        state=db.scalar(select(UserState).where(UserState.state == state)),
        language=db.scalar(select(Language).where(Language.code == "pt")),
        created_at=datetime(2026, 12, 1, 10, 0),
        **fields,
    )
    user.roles = list(db.scalars(select(Role).where(Role.name.in_(roles))))
    db.add(user)
    db.commit()
    return user


@pytest.fixture
def login(client):
    """Inicia sessão e devolve o cabeçalho Authorization para usar nos pedidos."""
    def _login(email, password="segredo123"):
        resp = client.post("/api/auth/login", json={"email": email, "password": password})
        assert resp.status_code == 200, resp.get_json()
        return {"Authorization": f"Bearer {resp.get_json()['token']}"}
    return _login


def create_resource(db, name, state="PUBLISHED"):
    """Cria um recurso formativo (workshop) na área de saúde de teste."""
    resource = Resource(name=name, healtharea_id=1, resourcetype_id=1,
                        state=db.scalar(select(ResourceState).where(ResourceState.state == state)))
    db.add(resource)
    db.commit()
    return resource


def enroll(db, user, resource, completed=False):
    """Inscreve o utilizador no recurso, opcionalmente já concluído."""
    when = datetime(2026, 12, 2, 18, 0)
    db.add(ResourceUser(user_id=user.id, resource_id=resource.id, enrolled_at=when,
                        completed_at=when if completed else None))
    db.commit()
