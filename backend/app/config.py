"""Configuração da API, lida de variáveis de ambiente (ver .env.example)."""
import os

from dotenv import load_dotenv

load_dotenv()  # carrega o ficheiro .env, se existir, antes de ler as variáveis


class Config:
    """Valores por omissão. Em produção, definem-se no ambiente ou no ficheiro .env."""

    SECRET_KEY = os.environ.get("SECRET_KEY", "chave-so-para-desenvolvimento-local-nao-usar")
    DATABASE_URL = os.environ.get(
        "DATABASE_URL", "mysql+pymysql://alfas:alfas@127.0.0.1:3306/alfas?charset=utf8mb4"
    )
    # Validade, em horas, dos tokens de sessão (JWT) devolvidos no login.
    TOKEN_HOURS = int(os.environ.get("TOKEN_HOURS", "8"))
    # O cliente exige consentimento do encarregado de educação para todos os menores de idade
    # (relatório da Sprint A, secção 2.4), uma regra mais restritiva do que os 13 anos da Lei n.º 58/2019.
    ADULT_AGE = 18
    # Validade do pedido de consentimento parental (dicionário de dados: pedido + 7 dias).
    CONSENT_DAYS = 7
