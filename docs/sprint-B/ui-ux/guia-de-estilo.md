# Guia de estilo web (US_B003)

Elementos gráficos da plataforma ALFAS, para que o frontend e os protótipos tenham o mesmo aspeto.
A versão visual está em [`guia-de-estilo.html`](guia-de-estilo.html). Os valores são os de
`frontend/src/styles.css` e de `prototipo/prototipo.css`.

## Princípios

- **Claro e calmo**: fundo quase branco, uma cor principal (verde-azulado) e cores fortes só nas
  ilustrações das áreas de saúde e nos badges.
- **Para jovens dos 12 aos 18 anos**: frases curtas, tratamento por "tu", ações principais
  visíveis sem procurar (RNF03).
- **Acessível**: contraste WCAG 2.1 AA, foco visível, áreas de toque de 44 px, nada transmitido só
  pela cor (RNF02).

## 1. Paleta de cores

| Token (CSS) | Cor | Uso | Contraste |
|---|---|---|---|
| `--primaria` | `#1A7F74` | Botões primários, ligação ativa, barras de progresso | Branco sobre ela: 4,85:1 |
| `--primaria-escura` | `#12605A` | Hover dos botões, ligações | Sobre branco: 7,38:1 |
| `--destaque` | `#E6F4F1` | Etiquetas, opção selecionada, caixa do consentimento | Texto primária escura: 6,53:1 |
| `--texto` | `#1F2933` | Texto principal, rodapé | Sobre branco: 14,76:1 |
| `--texto-suave` | `#52606D` | Texto secundário, ajudas | Sobre branco: 6,46:1 |
| `--fundo` | `#F7FAF9` | Fundo das páginas | — |
| `--superficie` | `#FFFFFF` | Cartões, cabeçalho, campos | — |
| `--borda` | `#D9E2EC` | Divisórias e contorno de cartões (decorativo) | — |
| `--borda-campo` | `#7B8794` | Limite dos campos de formulário | Sobre branco: 3,66:1 (mínimo 3:1) |
| `--erro` | `#B42318` (fundo `#FEF3F2`) | Erros de validação e alertas | 6,57:1 |
| `--sucesso` | `#067647` (fundo `#ECFDF3`) | Confirmações, "Concluído" | 5,69:1 |
| `--aviso` | `#93370D` (fundo `#FEF0C7`) | Rascunhos, pendentes | 6,62:1 |

Cores das áreas de saúde, só para capas, badges e ilustrações (nunca para texto):
Nutrição `#F2994A`, Saúde Mental `#7B61FF`, Sono `#2F80ED`, Atividade Física `#27AE60`.

## 2. Tipografia

- Fonte do sistema: `system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif`. Não há download de
  fontes, o que ajuda a carregar as páginas em menos de 2 s em 4G (RNF08).
- Base de 16 px e altura de linha 1,5.

| Estilo | Tamanho | Peso |
|---|---|---|
| Título 1 | 28–36 px (ajusta ao ecrã) | 800 |
| Título 2 | 24 px | 700 |
| Título 3 | 18 px | 700 |
| Corpo | 16 px | 400 |
| Texto secundário | 14 px | 400, cor texto suave |
| Etiquetas e botões | 16 px | 700 |

## 3. Iconografia

- Ícones de linha 24 × 24, traço de 2 px, cantos arredondados, cor herdada do texto (`currentColor`).
- O conjunto está em `prototipo/icones.js` (37 ícones). No frontend React, os ícones provisórios
  (emojis) passam a usar este conjunto na Sprint C.
- Cada área de saúde tem um ícone: Nutrição → maçã, Saúde Mental → rosto, Sono → lua,
  Atividade Física → pulsação.
- Um ícone acompanha sempre um texto, ou tem `aria-label`. Os decorativos levam `aria-hidden="true"`.

## 4. Componentes de UI

| Componente | Regras |
|---|---|
| Botões | Primário (fundo primária), secundário (contorno), terciário (só texto), destrutivo (contorno vermelho). Altura mínima 44 px, texto a 700. Uma só ação primária por ecrã. |
| Campos | Etiqueta sempre visível por cima (nunca só placeholder), borda `--borda-campo`, foco com contorno de 3 px. Erro: borda vermelha, mensagem por baixo com ícone, `aria-invalid` e `aria-describedby`. |
| Cartões | Fundo branco, borda decorativa, raio 16 px. Cartões de recurso com capa colorida da área, tipo, duração e estado. |
| Etiquetas | Forma de pílula, 13 px a 700: Inscrito, Concluído, Rascunho, Suspensa, Arquivado. |
| Alertas | Informação, sucesso, erro e aviso, sempre com ícone e texto (não só cor). |
| Progresso | Barra de 10 px, `role="progressbar"` com valores. |
| Badges | Círculo de 88 px com a cor da área; bloqueado em cinzento com cadeado. |
| Navegação | Cabeçalho fixo; em ecrãs < 640 px o menu recolhe num botão. Backoffice com barra lateral escura. |
| Abas | Sublinhado de 3 px na cor primária na aba ativa. |

## 5. Espaçamento, forma e grelha

- Escala de espaços: 4, 8, 12, 16, 24, 32, 48 px.
- Raio de 8 px em campos e botões, e de 16 px em cartões.
- Largura máxima de 1120 px e margens laterais de 16 px.
- Pontos de quebra:
  - **640 px (telemóvel)**: menu recolhido e uma só coluna.
  - **900 px (tablet)**: as colunas laterais passam para baixo e o backoffice passa a ter a barra no topo.
- O protótipo funciona a partir de 360 px de largura (RNF01).
