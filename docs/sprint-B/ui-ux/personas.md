# Personas (US_B002)

As quatro personas da Sprint A (relatório, secção 3.2.2, Tabela 5) foram detalhadas para orientar o
protótipo (US_B001). As duas primeiras são as personas principais: o produto é desenhado em primeiro
lugar para elas.

---

## 1. Inês, 15 anos: jovem do ensino secundário (persona principal)

| | |
|---|---|
| **Ator** | Utilizador registado (menor) |
| **Contexto** | 10.º ano numa escola do Porto. Usa o telemóvel para quase tudo; computador só para trabalhos da escola. |
| **Literacia digital** | Alta em redes sociais, baixa em formulários longos. |
| **Citação** | "Se tiver de ler muito, desisto. Quero perceber rápido e ver que estou a evoluir." |

**Objetivos ao usar a plataforma**
- Perceber melhor temas que a preocupam: sono, ansiedade nos exames, alimentação.
- Ver o seu progresso e colecionar badges para mostrar aos amigos.
- Inscrever-se num webinar sem ter de pedir ajuda.

**Frustrações**
- Textos longos e vocabulário técnico.
- Ter de esperar muito pela autorização dos pais para começar.
- Perder respostas quando a rede falha a meio de um questionário.

**Cenário**: Num domingo à noite, a Inês não consegue dormir antes de um teste. Abre a ALFAS no
telemóvel, pesquisa "sono" e inscreve-se no workshop "Higiene do sono e ecrãs". Faz o diagnóstico
(25%), vê os dois vídeos ao longo da semana e, no questionário final, chega aos 100%. Ganha o badge
e partilha-o.

**O que o protótipo faz por ela**
- Registo com a secção de consentimento parental explicada em linguagem simples (ecrã 1).
- Pesquisa e filtros num só bloco, com filtros rápidos (ecrã 4).
- Percurso de aprendizagem em 4 passos e um único "próximo passo" destacado (ecrã 5).
- Questionário com uma pergunta de cada vez, opções grandes para tocar e respostas guardadas
  automaticamente (ecrã 6).
- Resultado com o badge, o ganho em pontos percentuais e o certificado (ecrãs 3 e 7).

---

## 2. Dra. Sofia, 34 anos: nutricionista e gestora de conteúdos (persona principal)

| | |
|---|---|
| **Ator** | Manager |
| **Contexto** | Trabalha num centro de saúde e dinamiza workshops para escolas. Prepara conteúdos ao fim da tarde, no portátil. |
| **Literacia digital** | Média: usa bem o email e as folhas de cálculo. |
| **Citação** | "Preciso de saber se os miúdos aprenderam alguma coisa, não só quantos se inscreveram." |

**Objetivos ao usar a plataforma**
- Publicar workshops e webinars com níveis, vídeos e questionários.
- Medir a aprendizagem: comparar o diagnóstico com o questionário final, por recurso.
- Exportar os resultados para os relatórios do projeto.

**Frustrações**
- Criar questionários pergunta a pergunta, com muitos cliques.
- Indicadores que mostram números sem contexto (ex.: inscrições sem conclusões).
- Não saber que webinars estão quase cheios.

**Cenário**: Na segunda-feira, a Sofia abre o dashboard. Vê que o recurso "Pequeno-almoço" tem um
ganho médio de +38 pontos percentuais, que o webinar de 14 de janeiro tem 2 de 100 lugares ocupados,
e exporta o CSV para a reunião do consórcio.

**O que o protótipo faz por ela**
- Dashboard com os quatro indicadores principais: registados e ativos, recursos publicados,
  inscrições e certificados. São as queries US_B013 a US_B015 (ecrã 8).
- Gráfico do ganho de aprendizagem por recurso (diagnóstico vs. final).
- Lista "A precisar de atenção" e tabela de recursos com o estado de cada um e o botão
  "Novo recurso".

---

## 3. António, 47 anos: encarregado de educação (persona secundária)

| | |
|---|---|
| **Ator** | Encarregado de educação (recebe o pedido de consentimento por email) |
| **Contexto** | Pai da Matilde (14 anos). Lê o email no telemóvel, ao intervalo do trabalho. |
| **Citação** | "Antes de autorizar, quero saber que dados recolhem e para quê." |

**Objetivos**
- Autorizar o registo da filha com segurança e rapidez.
- Perceber que dados são recolhidos e poder recusar.

**Frustrações**
- Emails confusos ou com ar de spam.
- Ter de criar uma conta só para autorizar.

**O que o protótipo faz por ele**: o registo explica à jovem que o pedido segue para o
encarregado de educação e que vale durante 7 dias. A página de resposta ao consentimento, sem
necessidade de conta, fica proposta para a Sprint C.

---

## 4. Carla, 52 anos: técnica do consórcio (persona secundária)

| | |
|---|---|
| **Ator** | Administrador |
| **Contexto** | Responsável pela plataforma e pelo cumprimento do RGPD. |
| **Citação** | "Tenho de conseguir provar cada consentimento e cumprir cada pedido de eliminação." |

**Objetivos**
- Gerir contas, perfis e estados (suspender e reativar).
- Rastrear os consentimentos parentais e os pedidos de eliminação.

**Frustrações**
- Informação espalhada por várias páginas.
- Ações irreversíveis sem confirmação.

**O que o protótipo faz por ela**: o backoffice tem secções próprias para "Utilizadores" e
"Consentimentos", e alertas de consentimentos a expirar e de contas suspensas (ecrã 8).

---

## Matriz persona × ecrã

| Ecrã do protótipo | Inês | Sofia | António | Carla |
|---|:-:|:-:|:-:|:-:|
| 1 Registo | ● | | ○ | |
| 2 Login | ● | ● | | ● |
| 3 Perfil | ● | | | |
| 4 Listagem de recursos | ● | ○ | | |
| 5 Detalhe do recurso | ● | ○ | | |
| 6–7 Questionário e resultado | ● | ○ | | |
| 8 Administração | | ● | | ● |

● utilizador principal do ecrã · ○ interessado indireto
