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
| POST | `/api/auth/login` | US_B011 | Login; devolve o token de sessão (JWT) |
| GET | `/api/users/me` | US_B012 | Perfil do utilizador autenticado |
| PUT | `/api/users/me` | US_B012 | Atualiza nome, género, ano de escolaridade, idioma e fotografia |
| GET | `/api/stats/users` | US_B013 | N.º de utilizadores registados e ativos (manager/admin) |
| GET | `/api/stats/platform` | US_B014 | N.º de recursos publicados e de inscrições (manager/admin) |
| GET | `/api/stats/users/<id>/completed` | US_B015 | N.º de recursos concluídos por um utilizador |
| GET | `/api/health-areas` | US_B007 | Áreas de saúde publicadas (público) |
| GET | `/api/news` | US_B007 | Notícias publicadas; filtro `?area=<id>` (público) |
| GET | `/api/activities` | US_B007 | Agenda: `?periodo=proximas` (omissão) ou `passadas`; filtro `?area=<id>` (público) |
| GET | `/api/lookups` | US_B005, US_B008 | Géneros, anos de escolaridade e idiomas para os formulários (público) |

Os endpoints protegidos exigem o cabeçalho `Authorization: Bearer <token>`.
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

### POST /api/auth/login

Pedido `{"email", "password"}`. Resposta `200`:

```json
{
  "token": "eyJhbGciOi...",
  "tipo": "Bearer",
  "expira_em": 28800,
  "utilizador": {"id": 7, "name": "Ana Silva", "email": "ana@exemplo.pt", "perfis": ["user"]}
}
```

O token é um JWT assinado com `SECRET_KEY` e vale `TOKEN_HOURS` horas (8 por omissão). Email
desconhecido e palavra-passe errada dão a mesma resposta `401`, para não revelar que contas
existem. Contas que ainda não estão `ACTIVE` recebem `403` com o campo `estado`.

### GET e PUT /api/users/me

Exigem sessão. O `PUT` aceita só os campos a alterar, entre `name`, `gender_id`,
`schoolyear_id`, `language_id` e `img_url` (por exemplo `{"schoolyear_id": 5}`), e devolve o perfil
atualizado. O email, a data de nascimento e a palavra-passe não se alteram por aqui, porque têm
fluxos próprios (confirmação por email e consentimento parental).

### Indicadores da dashboard (`/api/stats/...`)

Exigem sessão de um manager ou administrador. Cada endpoint tem, na docstring, a query SQL
equivalente à que o SQLAlchemy gera, para servir de referência no relatório.

- `GET /api/stats/users` → `{"registados": 120, "ativos": 95}`. Contam todas as contas exceto as
  eliminadas; ativas são as que estão no estado `ACTIVE`.
- `GET /api/stats/platform` → `{"recursos_publicados": 12, "inscricoes": 340}`. Os recursos
  contam só no estado `PUBLISHED`; as inscrições são todas as linhas de `resource_user`.
- `GET /api/stats/users/<id>/completed` → `{"utilizador": 7, "recursos_concluidos": 3}`. Conta as
  inscrições do utilizador com `completed_at` preenchido. O próprio utilizador pode consultar os
  seus valores; managers e administradores podem consultar os de qualquer utilizador.

### Conteúdos públicos (US_B007)

Não exigem sessão e só devolvem conteúdos no estado `PUBLISHED`.

- `GET /api/health-areas` → lista de `{"id", "title", "subtitle", "description", "icon", "img_url", "video_url"}`.
- `GET /api/news?area=3` → notícias da mais recente para a mais antiga (máximo 50), cada uma com
  `{"id", "title", "description", "author", "news_date", "img_url", "healtharea": {"id", "title"} | null}`.
- `GET /api/activities?periodo=proximas&area=3` → atividades a partir de agora, da mais próxima
  para a mais distante; com `periodo=passadas`, as anteriores, da mais recente para a mais antiga.
  As datas vêm em UTC (`"2027-01-14T18:00:00"`).
- `GET /api/lookups` → `{"genders": [...], "schoolyears": [...], "languages": [...]}`, com os
  valores das tabelas de domínio usados nos formulários de registo e de perfil.

Um `?area=` ou `?periodo=` inválido devolve `400`.

## Ligação ao MySQL

A API usa o PyMySQL com o pacote `cryptography`, necessário para a autenticação por omissão do
MySQL 8 (`caching_sha2_password`). Para criar a base de dados e carregar os dados de exemplo, ver
`database/README.md`.
