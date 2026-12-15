"""Testes do registo de utilizadores (US_B010)."""
from datetime import date

import bcrypt
from conftest import years_ago
from sqlalchemy import select

from app.models import ParentalConsent, User


def adult(**changes):
    data = {"name": "Ana Silva", "email": "ana@exemplo.pt", "password": "segredo123",
            "birth_date": years_ago(20).isoformat(), "schoolyear_id": 7}
    data.update(changes)
    return data


def test_regista_adulto_com_palavra_passe_em_hash(client, db):
    resp = client.post("/api/auth/register", json=adult(email="Ana@Exemplo.PT"))
    assert resp.status_code == 201
    body = resp.get_json()
    assert body["estado"] == "PENDING_VERIFICATION"
    assert body["consentimento_parental"] is False

    user = db.scalar(select(User).where(User.email == "ana@exemplo.pt"))
    assert user.password != "segredo123"
    assert bcrypt.checkpw(b"segredo123", user.password.encode())
    assert [role.name for role in user.roles] == ["user"]
    assert user.state.state == "PENDING_VERIFICATION"
    assert user.parental_consent is None


def test_menor_sem_encarregado_de_educacao_e_recusado(client):
    resp = client.post("/api/auth/register", json=adult(birth_date=years_ago(15).isoformat()))
    assert resp.status_code == 400
    assert set(resp.get_json()["campos"]) == {"guardian_name", "guardian_email"}


def test_menor_fica_com_pedido_de_consentimento(client, db):
    resp = client.post("/api/auth/register", json=adult(
        birth_date=years_ago(15).isoformat(), schoolyear_id=4,
        guardian_name="Rui Silva", guardian_email="rui@exemplo.pt"))
    assert resp.status_code == 201
    assert resp.get_json()["consentimento_parental"] is True

    consent = db.scalar(select(ParentalConsent))
    assert consent.status == "PENDING"
    assert consent.guardian_email == "rui@exemplo.pt"
    assert len(consent.token) == 64
    assert (consent.expires_at - consent.requested_at).days == 7


def test_quem_faz_18_anos_hoje_ja_e_adulto(client):
    resp = client.post("/api/auth/register", json=adult(birth_date=years_ago(18).isoformat()))
    assert resp.status_code == 201
    assert resp.get_json()["consentimento_parental"] is False


def test_email_repetido_da_conflito(client):
    assert client.post("/api/auth/register", json=adult()).status_code == 201
    resp = client.post("/api/auth/register", json=adult(email="ANA@exemplo.pt"))
    assert resp.status_code == 409


def test_campos_invalidos(client):
    resp = client.post("/api/auth/register", json={
        "name": "A", "email": "sem-arroba", "password": "curta",
        "birth_date": date(date.today().year + 1, 1, 1).isoformat(), "schoolyear_id": 99})
    assert resp.status_code == 400
    assert set(resp.get_json()["campos"]) == {"name", "email", "password", "birth_date", "schoolyear_id"}


def test_palavra_passe_sem_algarismo(client):
    resp = client.post("/api/auth/register", json=adult(password="sóletrasaqui"))
    assert resp.status_code == 400
    assert "password" in resp.get_json()["campos"]


def test_pedido_sem_json(client):
    resp = client.post("/api/auth/register", data="nome=Ana")
    assert resp.status_code == 400
