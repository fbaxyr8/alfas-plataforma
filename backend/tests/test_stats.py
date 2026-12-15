"""Testes das queries da dashboard (US_B013 a US_B015)."""
import pytest
from conftest import create_resource, create_user, enroll


@pytest.fixture
def manager(db, login):
    create_user(db, "gestor@exemplo.pt", roles=("user", "manager"))
    return login("gestor@exemplo.pt")


def test_estatisticas_so_para_managers_e_admins(client, db, login):
    create_user(db, "ana@exemplo.pt")
    assert client.get("/api/stats/users").status_code == 401
    assert client.get("/api/stats/users", headers=login("ana@exemplo.pt")).status_code == 403


def test_utilizadores_registados_e_ativos(client, db, manager):
    create_user(db, "ativo@exemplo.pt")
    create_user(db, "novo@exemplo.pt", state="PENDING_VERIFICATION")
    create_user(db, "menor@exemplo.pt", state="PENDING_CONSENT")
    create_user(db, "suspenso@exemplo.pt", state="SUSPENDED")
    create_user(db, "apagado@exemplo.pt", state="DELETED")
    resp = client.get("/api/stats/users", headers=manager)
    assert resp.status_code == 200
    # O gestor também conta: 5 contas não eliminadas, das quais 2 ativas.
    assert resp.get_json() == {"registados": 5, "ativos": 2}


def test_recursos_publicados_e_inscricoes(client, db, manager):
    publicado = create_resource(db, "Sono e rendimento escolar")
    outro = create_resource(db, "Alimentação saudável")
    create_resource(db, "Rascunho", state="DRAFT")
    create_resource(db, "Antigo", state="ARCHIVED")
    ana = create_user(db, "ana@exemplo.pt")
    rui = create_user(db, "rui@exemplo.pt")
    enroll(db, ana, publicado)
    enroll(db, ana, outro, completed=True)
    enroll(db, rui, publicado)
    resp = client.get("/api/stats/platform", headers=manager)
    assert resp.status_code == 200
    assert resp.get_json() == {"recursos_publicados": 2, "inscricoes": 3}


def test_plataforma_vazia(client, manager):
    assert client.get("/api/stats/platform", headers=manager).get_json() == \
        {"recursos_publicados": 0, "inscricoes": 0}
