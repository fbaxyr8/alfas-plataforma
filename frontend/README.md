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
  main.jsx             ponto de entrada (React + router)
  App.jsx              rotas da aplicação
  styles.css           estilos base (cores provisórias até ao guia de estilo, US_B003)
  components/
    Layout.jsx         estrutura comum: cabeçalho, conteúdo e rodapé
    Header.jsx         cabeçalho e navegação principal (menu que abre e fecha em ecrãs pequenos)
    Footer.jsx         rodapé
  pages/
    Home.jsx           página inicial (provisória até ao protótipo, US_B001)
    NotFound.jsx       página 404
```
