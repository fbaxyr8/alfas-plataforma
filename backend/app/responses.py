"""Formato comum das respostas de erro da API."""
from flask import jsonify


def error(message, status, **extra):
    """Resposta JSON de erro: {"erro": "...", ...} com o código HTTP indicado."""
    return jsonify(erro=message, **extra), status
