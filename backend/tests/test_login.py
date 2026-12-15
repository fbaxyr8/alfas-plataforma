"""Testes da autenticação (US_B011)."""
from datetime import datetime, timedelta, timezone

import jwt
from conftest import create_user


def test_login_devolve_token_com_utilizador_e_perfis(client, db, app):
    user = create_user(db, "gestor@exemplo.pt", roles=("user", "manager"))
    resp = client.post("/api/auth/login", json={"email": " Gestor@Exemplo.pt ", "password": "segredo123"})
    assert resp.status_code == 200
    body = resp.get_json()
    assert body["tipo"] == "Bearer"
    assert body["utilizador"] == {"id": user.id, "name": "Utilizador de Teste",
                                  "email": "gestor@exemplo.pt", "perfis": ["manager", "user"]}
    payload = jwt.decode(body["token"], app.config["SECRET_KEY"], algorithms=["HS256"])
    assert payload["sub"] == str(user.id)
    assert payload["roles"] == ["manager", "user"]


def test_palavra_passe_errada_e_email_desconhecido_dao_a_mesma_resposta(client, db):
    create_user(db, "ana@exemplo.pt")
    errada = client.post("/api/auth/login", json={"email": "ana@exemplo.pt", "password": "outra1234"})
    desconhecido = client.post("/api/auth/login", json={"email": "nao@exemplo.pt", "password": "outra1234"})
    assert errada.status_code == desconhecido.status_code == 401
    assert errada.get_json() == desconhecido.get_json()


def test_conta_por_confirmar_nao_entra(client, db):
    create_user(db, "novo@exemplo.pt", state="PENDING_VERIFICATION")
    resp = client.post("/api/auth/login", json={"email": "novo@exemplo.pt", "password": "segredo123"})
    assert resp.status_code == 403
    assert resp.get_json()["estado"] == "PENDING_VERIFICATION"


def test_conta_a_aguardar_consentimento_nao_entra(client, db):
    create_user(db, "menor@exemplo.pt", state="PENDING_CONSENT")
    resp = client.post("/api/auth/login", json={"email": "menor@exemplo.pt", "password": "segredo123"})
    assert resp.status_code == 403
    assert resp.get_json()["estado"] == "PENDING_CONSENT"


def test_campos_em_falta(client):
    assert client.post("/api/auth/login", json={"email": "ana@exemplo.pt"}).status_code == 400
    assert client.post("/api/auth/login", data="x").status_code == 400


def test_registo_seguido_de_login_exige_confirmacao(client):
    client.post("/api/auth/register", json={"name": "Ana Silva", "email": "ana@exemplo.pt",
                                            "password": "segredo123", "birth_date": "2000-01-01"})
    resp = client.post("/api/auth/login", json={"email": "ana@exemplo.pt", "password": "segredo123"})
    assert resp.status_code == 403


def test_token_expirado_e_recusado(app):
    from app.security import login_required

    @app.get("/api/teste-protegido")
    @login_required()
    def protegido():
        return {"ok": True}

    expirado = jwt.encode({"sub": "1", "roles": ["user"],
                           "exp": datetime.now(timezone.utc) - timedelta(minutes=1)},
                          app.config["SECRET_KEY"], algorithm="HS256")
    client = app.test_client()
    assert client.get("/api/teste-protegido").status_code == 401
    assert client.get("/api/teste-protegido", headers={"Authorization": f"Bearer {expirado}"}).status_code == 401
    assert client.get("/api/teste-protegido", headers={"Authorization": "Bearer lixo"}).status_code == 401
