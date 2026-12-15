"""Configuração comum dos testes: API ligada a uma base de dados SQLite temporária."""
import sys
from datetime import date
from pathlib import Path

import pytest
from sqlalchemy.orm import Session

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app import create_app  # noqa: E402
from app.database import Base  # noqa: E402
from app.models import Gender, Language, Role, SchoolYear, UserState  # noqa: E402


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
        for model, rows in REFERENCE_DATA.items():
            session.add_all(model(**row) for row in rows)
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
