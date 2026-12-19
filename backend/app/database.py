"""Ligação à base de dados através do ORM SQLAlchemy (MySQL em produção, SQLite nos testes)."""
from flask import current_app, g
from sqlalchemy import create_engine, event
from sqlalchemy.orm import DeclarativeBase, sessionmaker


class Base(DeclarativeBase):
    """Classe base de todos os modelos ORM."""


def init_app(app):
    """Cria o motor e a fábrica de sessões a partir de DATABASE_URL."""
    engine = create_engine(app.config["DATABASE_URL"], pool_pre_ping=True)
    if engine.dialect.name == "sqlite":
        # O SQLite só verifica as chaves estrangeiras com esta opção ligada.
        @event.listens_for(engine, "connect")
        def _foreign_keys_on(dbapi_connection, _record):
            dbapi_connection.execute("PRAGMA foreign_keys=ON")

    app.extensions["db_engine"] = engine
    app.extensions["db_sessionmaker"] = sessionmaker(bind=engine, expire_on_commit=False)
    app.teardown_appcontext(_close_session)


def get_session():
    """Devolve a sessão do pedido atual (uma sessão por pedido HTTP)."""
    if "db_session" not in g:
        g.db_session = current_app.extensions["db_sessionmaker"]()
    return g.db_session


def _close_session(exc):
    """Fecha a sessão no fim do pedido e desfaz alterações pendentes se houve erro."""
    session = g.pop("db_session", None)
    if session is not None:
        if exc is not None:
            session.rollback()
        session.close()
