"""Aplicação Flask da plataforma ALFAS."""
from flask import Flask, jsonify

from . import database
from .config import Config
from .responses import error
from .routes import auth, public, stats, users


def create_app(config=None):
    """Cria e configura a aplicação Flask. `config` sobrepõe-se aos valores do ambiente (testes)."""
    app = Flask(__name__)
    app.config.from_object(Config)
    if config:
        app.config.update(config)

    database.init_app(app)
    app.register_blueprint(auth.bp)
    app.register_blueprint(users.bp)
    app.register_blueprint(stats.bp)
    app.register_blueprint(public.bp)

    @app.get("/api/health")
    def health():
        """Indica que a API está a funcionar."""
        return jsonify(status="ok")

    @app.errorhandler(404)
    def not_found(_exc):
        return error("Recurso não encontrado.", 404)

    @app.errorhandler(405)
    def method_not_allowed(_exc):
        return error("Método não permitido.", 405)

    return app
