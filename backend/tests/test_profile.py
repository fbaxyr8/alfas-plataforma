"""Testes do perfil do utilizador (US_B012)."""
from conftest import create_user


def test_perfil_exige_sessao(client):
    assert client.get("/api/users/me").status_code == 401
    assert client.put("/api/users/me", json={"name": "Outro"}).status_code == 401


def test_consulta_do_perfil(client, db, login):
    create_user(db, "ana@exemplo.pt", name="Ana Silva", gender_id=1, schoolyear_id=4)
    resp = client.get("/api/users/me", headers=login("ana@exemplo.pt"))
    assert resp.status_code == 200
    perfil = resp.get_json()
    assert perfil["name"] == "Ana Silva"
    assert perfil["gender"] == "Feminino"
    assert perfil["schoolyear"] == "10.º ano"
    assert perfil["language"] == "pt"
    assert perfil["perfis"] == ["user"]
    assert "password" not in perfil


def test_atualiza_nome_ano_e_idioma(client, db, login):
    create_user(db, "ana@exemplo.pt", schoolyear_id=4)
    headers = login("ana@exemplo.pt")
    resp = client.put("/api/users/me", headers=headers,
                      json={"name": "  Ana Sofia Silva ", "schoolyear_id": 5, "language_id": 2, "gender_id": None})
    assert resp.status_code == 200
    perfil = resp.get_json()
    assert (perfil["name"], perfil["schoolyear"], perfil["language"], perfil["gender"]) == \
        ("Ana Sofia Silva", "11.º ano", "en", None)
    assert client.get("/api/users/me", headers=headers).get_json()["name"] == "Ana Sofia Silva"


def test_nao_altera_email_nem_data_de_nascimento(client, db, login):
    create_user(db, "ana@exemplo.pt")
    resp = client.put("/api/users/me", headers=login("ana@exemplo.pt"),
                      json={"email": "outro@exemplo.pt", "birth_date": "2000-01-01"})
    assert resp.status_code == 400
    assert set(resp.get_json()["campos"]) == {"email", "birth_date"}


def test_valores_invalidos(client, db, login):
    create_user(db, "ana@exemplo.pt")
    resp = client.put("/api/users/me", headers=login("ana@exemplo.pt"),
                      json={"schoolyear_id": 99, "language_id": None, "img_url": "ficheiro.png", "name": "A"})
    assert resp.status_code == 400
    assert set(resp.get_json()["campos"]) == {"schoolyear_id", "language_id", "img_url", "name"}


def test_pedido_vazio(client, db, login):
    create_user(db, "ana@exemplo.pt")
    assert client.put("/api/users/me", headers=login("ana@exemplo.pt"), json={}).status_code == 400
