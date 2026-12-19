# Frontend ALFAS (React)

Camada View da arquitetura (relatório, secção 3.2.11): aplicação de página única (SPA) em React,
criada com Vite, que comunica com a API Flask (`backend/`) por REST/JSON.

## Executar

```bash
cd frontend
npm install
npm run dev          # http://localhost:5173
```

Em desenvolvimento, os pedidos a `/api` seguem para a API Flask em `http://127.0.0.1:5000`
(proxy em `vite.config.js`), por isso a API tem de estar a correr ao mesmo tempo.

```bash
npm run build        # versão de produção em dist/ (é o que o CI verifica)
```

## Estrutura

```
src/
  main.jsx             ponto de entrada (React + router + sessão)
  api.js               pedidos à API Flask (JSON, cabeçalho Authorization)
  useApi.js            hook para carregar dados da API (estado de carregamento e erro)
  auth.jsx             sessão do utilizador: login, logout, token e atualização do nome
  format.js            datas em português e cálculo da idade
  App.jsx              rotas da aplicação
  styles.css           estilos base (cores provisórias até ao guia de estilo, US_B003)
  components/
    Layout.jsx         estrutura comum: cabeçalho, conteúdo e rodapé
    Header.jsx         cabeçalho e navegação principal (menu que abre e fecha em ecrãs pequenos)
    Footer.jsx         rodapé
    RequireAuth.jsx    protege as páginas que exigem sessão (envia para o login e volta)
    AreaFilter.jsx     filtro por área de saúde (notícias e agenda)
    LoadState.jsx      mensagens de carregamento, erro e lista vazia
  pages/
    Home.jsx           página inicial (provisória até ao protótipo, US_B001)
    HealthAreas.jsx    /areas – áreas de saúde (US_B007)
    News.jsx           /noticias – notícias, com filtro por área (US_B007)
    Agenda.jsx         /agenda – atividades próximas e já realizadas (US_B007)
    Register.jsx       /registo – registo com consentimento parental para menores (US_B005)
    Login.jsx          /login – página de login (US_B006)
    Profile.jsx        /perfil – ver e editar os dados pessoais (US_B008)
    NotFound.jsx       página 404
```

## Sessão

O login (`/login`) envia o email e a palavra-passe para `POST /api/auth/login`. O token JWT e os
dados básicos do utilizador ficam em `sessionStorage`, que se apaga ao fechar o separador. As
páginas que precisem da API protegida obtêm o token com `useAuth()` e passam-no a `apiRequest`.

## Páginas

| Endereço | US | Sessão | O que faz |
|---|---|---|---|
| `/areas` | US_B007 | Não | Áreas de saúde publicadas, com ligações para as notícias e atividades de cada uma |
| `/noticias` | US_B007 | Não | Notícias da mais recente para a mais antiga; filtro por área no endereço (`?area=`) |
| `/agenda` | US_B007 | Não | Atividades próximas ou já realizadas (`?periodo=passadas`), com filtro por área |
| `/registo` | US_B005 | Não | Registo; com data de nascimento de um menor de 18 anos, pede o nome e o email do encarregado de educação |
| `/perfil` | US_B008 | Sim | Mostra os dados da conta e permite alterar nome, ano, género, idioma e fotografia |

Os formulários validam os dados no browser com as mesmas regras da API e mostram por baixo de
cada campo os erros devolvidos pela API (`campos`). O envio dos emails de confirmação e de
consentimento parental fica para a Sprint C: por agora, as contas criadas no registo ficam em
`PENDING_VERIFICATION`, e para entrar usam-se as contas de teste de `database/seed.sql`.

## Acessibilidade (US_B022)

As páginas seguem o guia de estilo (`docs/sprint-B/ui-ux/guia-de-estilo.md`) e o requisito RNF02
(WCAG 2.1 nível AA):

- contraste de texto ≥ 4,5:1 e limite dos campos ≥ 3:1 (`--cor-borda-campo`);
- etiquetas visíveis em todos os campos; erros ligados ao campo com `aria-invalid` e `aria-describedby`;
- ligação "Saltar para o conteúdo" e foco visível em todos os elementos;
- mensagens de estado anunciadas aos leitores de ecrã (`role="alert"` e `role="status"`).

Auditoria com o axe-core (regras WCAG 2.0/2.1 A e AA) em `/`, `/areas`, `/noticias`, `/agenda`,
`/registo` (incluindo com erros e com o consentimento parental visível), `/login` e `/perfil`:
0 violações.
