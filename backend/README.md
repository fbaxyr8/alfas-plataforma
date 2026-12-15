# API ALFAS (Flask)

Camada Controller da arquitetura (relatório, secção 3.2.11): API REST/JSON em Flask que acede ao
MySQL através do ORM SQLAlchemy. As tabelas são criadas por `database/schema.sql` (US_B009).

## Executar

```bash
cd backend
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env               # e ajustar SECRET_KEY e DATABASE_URL
flask --app app run --debug        # http://127.0.0.1:5000
```

## Testes e lint

```bash
pytest -q        # usa uma base de dados SQLite temporária, criada a partir dos modelos
flake8 .
```

## Endpoints

| Método | Caminho | US | Descrição |
|---|---|---|---|
| GET | `/api/health` | – | Estado da API |
| POST | `/api/auth/register` | US_B010 | Registo; menores ficam com pedido de consentimento parental |

Os erros têm sempre o formato `{"erro": "mensagem"}`; os de validação incluem `"campos"`, com a
mensagem de cada campo inválido.

### POST /api/auth/register

```json
{
  "name": "Ana Silva",
  "email": "ana@exemplo.pt",
  "password": "segredo123",
  "birth_date": "2010-05-14",
  "schoolyear_id": 4,
  "gender_id": 1,
  "guardian_name": "Rui Silva",
  "guardian_email": "rui@exemplo.pt"
}
```

`guardian_name` e `guardian_email` só são obrigatórios para menores de 18 anos (regra do cliente,
secção 2.4). A palavra-passe tem de ter 8 a 64 caracteres, com letras e algarismos, e é guardada
com bcrypt. A conta fica em `PENDING_VERIFICATION` (diagrama de estados): o envio dos emails de
confirmação e de consentimento fica para a Sprint C.

Respostas: `201` com `{"id", "estado", "consentimento_parental"}`, `400` (dados inválidos) ou
`409` (email já registado).
