# Estudo de UI/UX – Sprint B

| US | Ficheiro | Conteúdo |
|---|---|---|
| US_B001 | [`prototipo/index.html`](prototipo/index.html) | Protótipo de alta fidelidade, em HTML/CSS, de 8 ecrãs-chave: registo, login, perfil, listagem e detalhe de recursos, questionário, resultado e administração |
| US_B001 | [`prototipo/capturas/`](prototipo/capturas/) | Capturas de cada ecrã em desktop (1280 px) e telemóvel (390 px) |
| US_B002 | [`personas.md`](personas.md) | As 4 personas detalhadas: objetivos, frustrações, cenário e o que o protótipo faz por cada uma |
| US_B003 | [`guia-de-estilo.md`](guia-de-estilo.md) e [`guia-de-estilo.html`](guia-de-estilo.html) | Paleta (com contrastes WCAG), tipografia, iconografia, componentes, espaçamento e grelha |

## Como abrir

Basta abrir `prototipo/index.html` ou `guia-de-estilo.html` no browser, diretamente a partir do
disco: não é preciso instalar nada nem ter um servidor. Para ver a versão de telemóvel, reduzam a
janela ou usem o modo de dispositivo das ferramentas de programador (F12).

## Decisões de usabilidade

- **Um próximo passo de cada vez**: no detalhe do recurso, o percurso (diagnóstico → conteúdos →
  questionário final → badge) mostra onde o utilizador está, e só há uma ação primária.
- **Questionário a uma pergunta por ecrã**: opções grandes para tocar, progresso visível e respostas
  guardadas automaticamente (RNF05).
- **Evolução visível**: o ganho entre o diagnóstico e o questionário final aparece no resultado, no
  perfil e no dashboard (métricas da secção 3.2.9 do relatório).
- **Formulários tolerantes**: etiquetas sempre visíveis, erros junto ao campo e a secção de
  consentimento parental só aparece quando a data de nascimento indica um menor.
- **Responsivo**: uma coluna até 640 px, menu recolhido e tabelas com deslocamento horizontal.

Os dados mostrados são fictícios e coerentes com `database/seed.sql`.
