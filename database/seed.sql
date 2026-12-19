-- =============================================================================
-- ALFAS – dados de exemplo para desenvolvimento e testes                 US_B016
--
-- Dados fictícios: pessoas, emails (domínio .test), IPs (gamas de documentação) e links
-- (example.org) não correspondem a ninguém nem a nenhum serviço real.
-- Correr depois de schema.sql, que cria as tabelas e os valores das tabelas de domínio:
--     mysql -u <utilizador> -p alfas < database/seed.sql
--
-- Todas as contas têm a palavra-passe de teste Alfas2026 (só para desenvolvimento).
-- Resultados esperados das queries da dashboard com estes dados:
--   US_B013  registados = 9 (exclui a conta DELETED), ativos = 6
--   US_B014  recursos publicados = 4, inscrições = 10
--   US_B015  recursos concluídos: Inês (id 3) = 2, Tiago (4) = 1, Diogo (6) = 1, restantes = 0
-- =============================================================================

SET NAMES utf8mb4;

-- -----------------------------------------------------------------------------
-- A.1 Utilizadores e acessos
-- -----------------------------------------------------------------------------

INSERT INTO permissions (id, code, description) VALUES
    (1, 'resources.edit', 'Criar e editar recursos formativos, níveis e questionários'),
    (2, 'resources.publish', 'Publicar e arquivar recursos'),
    (3, 'contents.edit', 'Gerir notícias, agenda de atividades e biblioteca virtual'),
    (4, 'highlights.manage', 'Escolher os destaques da semana'),
    (5, 'stats.view', 'Consultar os indicadores da dashboard'),
    (6, 'users.manage', 'Gerir contas, perfis e estados dos utilizadores');

-- manager: conteúdos e indicadores; admin: tudo
INSERT INTO permission_role (role_id, permission_id) VALUES
    (2, 1),
    (2, 2),
    (2, 3),
    (2, 4),
    (2, 5),
    (3, 1),
    (3, 2),
    (3, 3),
    (3, 4),
    (3, 5),
    (3, 6);

-- 1 admin, 1 manager e 8 utilizadores (6 menores) em vários estados de conta
INSERT INTO users (id, name, gender_id, schoolyear_id, birth_date, email, img_url, email_verified_at, password, remember_token, userstate_id, language_id, deletion_requested_at, created_at, updated_at) VALUES
    (1, 'Administração ALFAS', NULL, 7, '1985-03-12', 'admin@alfas.test', NULL, '2026-09-01 09:05:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 3, 1, NULL, '2026-09-01 09:00:00', NULL),
    (2, 'Rita Moreira', 1, 7, '1990-07-05', 'gestor@alfas.test', NULL, '2026-09-02 10:12:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 3, 1, NULL, '2026-09-02 10:00:00', NULL),
    (3, 'Inês Carvalho', 1, 4, '2010-02-14', 'ines.carvalho@alfas.test', NULL, '2026-10-03 18:22:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 3, 1, NULL, '2026-10-03 18:20:00', NULL),
    (4, 'Tiago Sousa', 2, 3, '2011-09-30', 'tiago.sousa@alfas.test', NULL, '2026-10-06 20:41:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 3, 1, NULL, '2026-10-06 20:30:00', NULL),
    (5, 'Beatriz Lopes', 1, 6, '2008-05-20', 'beatriz.lopes@alfas.test', NULL, '2026-10-15 16:02:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 3, 1, NULL, '2026-10-15 16:00:00', NULL),
    (6, 'Diogo Martins', 2, 5, '2009-11-02', 'diogo.martins@alfas.test', NULL, '2026-11-02 11:15:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 3, 1, NULL, '2026-11-02 11:10:00', NULL),
    (7, 'Matilde Pereira', 1, 2, '2012-04-18', 'matilde.pereira@alfas.test', NULL, '2026-12-14 19:03:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 2, 1, NULL, '2026-12-14 19:00:00', NULL),
    (8, 'Rodrigo Alves', 2, 1, '2013-01-09', 'rodrigo.alves@alfas.test', NULL, NULL, '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 1, 1, NULL, '2026-12-15 21:40:00', NULL),
    (9, 'Sara Fonseca', 4, 4, '2010-08-25', 'sara.fonseca@alfas.test', NULL, '2026-10-20 17:31:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 4, 1, NULL, '2026-10-20 17:30:00', NULL),
    (10, 'Utilizador eliminado', NULL, NULL, '2009-01-01', 'eliminado.10@alfas.test', NULL, '2026-09-20 12:00:00', '$2b$12$MIZK2TIosc0809uOh1sd/ep.pbq/CAknj9ADjTHKES.3Dvu5QyxKq', NULL, 6, 1, '2026-11-01 09:00:00', '2026-09-20 11:58:00', NULL);

INSERT INTO role_user (role_id, user_id) VALUES
    (3, 1),
    (2, 2),
    (1, 3),
    (1, 4),
    (1, 5),
    (1, 6),
    (1, 7),
    (1, 8),
    (1, 9),
    (1, 10);

-- Um pedido por menor; os pendentes correspondem às contas ainda não ativas
INSERT INTO parental_consents (id, user_id, guardian_name, guardian_email, token, status, requested_at, expires_at, responded_at, responded_ip) VALUES
    (1, 3, 'Paula Carvalho', 'paula.carvalho@familia.test', '934e876e5c351339bf0abb74b8f020fabec4ed0b30fac4f10a91c8cf810195f0', 'GRANTED', '2026-10-03 18:20:00', '2026-10-10 18:20:00', '2026-10-04 08:47:00', '192.0.2.15'),
    (2, 4, 'Nuno Sousa', 'nuno.sousa@familia.test', '3cd0ad35061586071869f310e343f27206882b6ae8f33de63c52da1a4eda83fb', 'GRANTED', '2026-10-06 20:30:00', '2026-10-13 20:30:00', '2026-10-07 12:10:00', '198.51.100.23'),
    (3, 6, 'Helena Martins', 'helena.martins@familia.test', '8f88766ae04eb7b1cf70231f7a6a33f1b5419a8dda51732925b161408707fd85', 'GRANTED', '2026-11-02 11:10:00', '2026-11-09 11:10:00', '2026-11-02 19:55:00', '203.0.113.41'),
    (4, 7, 'Carla Pereira', 'carla.pereira@familia.test', '8523c8ea3504774b37b306a38dbc4cfd5d34ea4165b0e11f029d4dfaeab13756', 'PENDING', '2026-12-14 19:00:00', '2026-12-21 19:00:00', NULL, NULL),
    (5, 8, 'Jorge Alves', 'jorge.alves@familia.test', '54bfa04bb2e8121b29854e20d982eb14b610b7186a2ce7adb6060c18577ab4ee', 'PENDING', '2026-12-15 21:40:00', '2026-12-22 21:40:00', NULL, NULL),
    (6, 9, 'Marta Fonseca', 'marta.fonseca@familia.test', '3e27c38bdc5645a1ef0e1f0dfa740af2a6ebc1e5af405efe8d3846d0860e7ccf', 'GRANTED', '2026-10-20 17:30:00', '2026-10-27 17:30:00', '2026-10-21 09:02:00', '2001:db8::7');

-- -----------------------------------------------------------------------------
-- A.2 Recursos formativos e aprendizagem
-- -----------------------------------------------------------------------------

-- Uma área ainda em rascunho (não aparece nas páginas públicas)
INSERT INTO healthareas (id, title, subtitle, description, icon, resourcestate_id) VALUES
    (1, 'Nutrição', 'Comer bem para crescer bem', 'Escolhas alimentares do dia a dia: refeições equilibradas, lanches e leitura de rótulos.', 'maca', 2),
    (2, 'Saúde Mental', 'Cuidar da mente também é saúde', 'Emoções, stress e ansiedade: como os reconhecer e onde pedir ajuda.', 'cerebro', 2),
    (3, 'Sono', 'Dormir bem para render mais', 'Quantas horas dormir, rotinas de sono e o efeito dos ecrãs à noite.', 'lua', 2),
    (4, 'Atividade Física', 'Mexe-te todos os dias', 'Exercício adaptado à tua idade, em casa, na escola e ao ar livre.', 'corrida', 2),
    (5, 'Dependências', 'Ecrãs, álcool e tabaco', 'Área em preparação.', 'alerta', 1);

-- 4 publicados, 1 rascunho, 1 arquivado
INSERT INTO resources (id, name, description, healtharea_id, resourcetype_id, resourcestate_id, scheduled_at, duration_min, capacity, live_url) VALUES
    (1, 'Pequeno-almoço: a refeição que conta', 'Workshop sobre a importância do pequeno-almoço e como compor uma refeição equilibrada.', 1, 1, 2, NULL, 45, NULL, NULL),
    (2, 'Ansiedade nos exames: estratégias que funcionam', 'Webinar ao vivo com uma psicóloga, com técnicas simples para lidar com a ansiedade.', 2, 2, 2, '2027-01-14 18:00:00', 60, 100, 'https://example.org/alfas/webinar-ansiedade'),
    (3, 'Higiene do sono e ecrãs', 'Workshop sobre rotinas de sono e o impacto dos telemóveis e computadores à noite.', 3, 1, 2, NULL, 40, NULL, NULL),
    (4, 'Treino em casa sem equipamento', 'Workshop com um plano de exercícios curtos para fazer em casa.', 4, 1, 2, NULL, 30, NULL, NULL),
    (5, 'Rótulos alimentares sem mistério', 'Webinar em preparação.', 1, 2, 1, '2027-02-11 18:00:00', 45, 80, NULL),
    (6, 'Gestão do stress (edição 2025)', 'Edição anterior, mantida para histórico.', 2, 1, 3, NULL, 50, NULL, NULL);

INSERT INTO resourcelevels (id, level, title, resource_id, resourcestate_id) VALUES
    (1, 1, 'Porque é que o pequeno-almoço importa', 1, 2),
    (2, 2, 'Montar um pequeno-almoço equilibrado', 1, 2),
    (3, 1, 'Quanto e como dormir', 3, 2),
    (4, 2, 'Ecrãs e sono', 3, 2),
    (5, 1, 'Plano de 15 minutos', 4, 2);

-- Diagnóstico e final para dois recursos; o final exige 85 % para o certificado
INSERT INTO quizzes (id, name, resource_id, quiztype_id, qastate_id, max_attempts, passing_score) VALUES
    (1, 'Diagnóstico – Pequeno-almoço', 1, 1, 1, 2, NULL),
    (2, 'Questionário final – Pequeno-almoço', 1, 2, 1, 3, 85),
    (3, 'Diagnóstico – Higiene do sono', 3, 1, 1, 2, NULL),
    (4, 'Questionário final – Higiene do sono', 3, 2, 1, 3, 85);

-- 4 perguntas por questionário; a dimensão emparelha diagnóstico e final
INSERT INTO questions (id, title, quiz_id, qastate_id, position, dimension) VALUES
    (1, 'Porque é importante tomar o pequeno-almoço?', 1, 1, 1, 'importância'),
    (2, 'Qual destas opções é um pequeno-almoço equilibrado?', 1, 1, 2, 'composição'),
    (3, 'Qual destes alimentos costuma ter mais açúcar adicionado?', 1, 1, 3, 'açúcar'),
    (4, 'Qual é a melhor bebida para acompanhar o pequeno-almoço?', 1, 1, 4, 'hidratação'),
    (5, 'Quem salta o pequeno-almoço tem mais probabilidade de…', 2, 1, 1, 'importância'),
    (6, 'Que grupos da Roda dos Alimentos deve ter um pequeno-almoço completo?', 2, 1, 2, 'composição'),
    (7, 'Onde podes confirmar a quantidade de açúcar de um alimento embalado?', 2, 1, 3, 'açúcar'),
    (8, 'Qual destas bebidas é desaconselhada a jovens?', 2, 1, 4, 'hidratação'),
    (9, 'Quantas horas de sono por noite são recomendadas a adolescentes (13–18 anos)?', 3, 1, 1, 'duração'),
    (10, 'Porque se recomenda evitar ecrãs antes de dormir?', 3, 1, 2, 'ecrãs'),
    (11, 'O que ajuda a regular o sono?', 3, 1, 3, 'rotina'),
    (12, 'Qual destas bebidas pode prejudicar o sono se for tomada à noite?', 3, 1, 4, 'cafeína'),
    (13, 'Dormir pouco de forma regular pode causar…', 4, 1, 1, 'duração'),
    (14, 'Quanto tempo antes de deitar é aconselhado desligar os ecrãs?', 4, 1, 2, 'ecrãs'),
    (15, 'Qual destes hábitos ajuda a criar uma rotina de sono?', 4, 1, 3, 'rotina'),
    (16, 'Durante quanto tempo a cafeína pode afetar o sono?', 4, 1, 4, 'cafeína');

-- 3 opções por pergunta, uma correta
INSERT INTO answers (id, answer, question_id, correct, qastate_id) VALUES
    (1, 'Não tem influência no dia', 1, FALSE, 1),
    (2, 'Fornece energia para as primeiras horas do dia', 1, TRUE, 1),
    (3, 'Permite saltar o almoço', 1, FALSE, 1),
    (4, 'Bolo e refrigerante', 2, FALSE, 1),
    (5, 'Apenas um café', 2, FALSE, 1),
    (6, 'Pão integral, leite e uma peça de fruta', 2, TRUE, 1),
    (7, 'Cereais açucarados', 3, TRUE, 1),
    (8, 'Flocos de aveia simples', 3, FALSE, 1),
    (9, 'Iogurte natural sem açúcar', 3, FALSE, 1),
    (10, 'Bebida energética', 4, FALSE, 1),
    (11, 'Água ou leite', 4, TRUE, 1),
    (12, 'Refrigerante', 4, FALSE, 1),
    (13, 'Ter mais energia durante a manhã', 5, FALSE, 1),
    (14, 'Não sentir qualquer diferença', 5, FALSE, 1),
    (15, 'Ter menos concentração e mais fome a meio da manhã', 5, TRUE, 1),
    (16, 'Cereais e derivados, laticínios e fruta', 6, TRUE, 1),
    (17, 'Só gorduras e açúcares', 6, FALSE, 1),
    (18, 'Só carne e peixe', 6, FALSE, 1),
    (19, 'No preço', 7, FALSE, 1),
    (20, 'Na tabela nutricional do rótulo', 7, TRUE, 1),
    (21, 'Na cor da embalagem', 7, FALSE, 1),
    (22, 'Água', 8, FALSE, 1),
    (23, 'Leite', 8, FALSE, 1),
    (24, 'Bebidas energéticas', 8, TRUE, 1),
    (25, 'Entre 8 e 10 horas', 9, TRUE, 1),
    (26, 'Entre 5 e 6 horas', 9, FALSE, 1),
    (27, 'Mais de 12 horas', 9, FALSE, 1),
    (28, 'Não há nenhuma razão', 10, FALSE, 1),
    (29, 'A luz e os estímulos dificultam o adormecer', 10, TRUE, 1),
    (30, 'Os ecrãs gastam eletricidade', 10, FALSE, 1),
    (31, 'Dormir até tarde ao fim de semana para compensar', 11, FALSE, 1),
    (32, 'Fazer exercício intenso mesmo antes de deitar', 11, FALSE, 1),
    (33, 'Deitar e acordar a horas semelhantes todos os dias', 11, TRUE, 1),
    (34, 'Refrigerante com cafeína', 12, TRUE, 1),
    (35, 'Água', 12, FALSE, 1),
    (36, 'Leite morno', 12, FALSE, 1),
    (37, 'Melhores notas', 13, FALSE, 1),
    (38, 'Dificuldades de memória e de concentração', 13, TRUE, 1),
    (39, 'Mais energia durante o dia', 13, FALSE, 1),
    (40, 'Só quando se adormece', 14, FALSE, 1),
    (41, 'Não é preciso desligar', 14, FALSE, 1),
    (42, 'Cerca de uma hora antes', 14, TRUE, 1),
    (43, 'Um ritual calmo antes de deitar, como ler', 15, TRUE, 1),
    (44, 'Jogar videojogos na cama', 15, FALSE, 1),
    (45, 'Mudar a hora de deitar todos os dias', 15, FALSE, 1),
    (46, 'Não afeta o sono', 16, FALSE, 1),
    (47, 'Várias horas depois de ser consumida', 16, TRUE, 1),
    (48, 'Apenas 10 minutos', 16, FALSE, 1);

-- 10 inscrições, 4 concluídas
INSERT INTO resource_user (user_id, resource_id, favorite, enrolled_at, completed_at, reminder_opt_in) VALUES
    (3, 1, TRUE, '2026-11-12 17:00:00', '2026-11-20 18:30:00', FALSE),
    (3, 3, FALSE, '2026-11-28 21:00:00', '2026-12-05 22:10:00', FALSE),
    (3, 2, TRUE, '2026-12-06 10:00:00', NULL, TRUE),
    (4, 1, FALSE, '2026-11-10 19:00:00', NULL, TRUE),
    (4, 4, TRUE, '2026-11-25 18:00:00', '2026-12-01 18:40:00', FALSE),
    (5, 2, TRUE, '2026-12-01 15:00:00', NULL, TRUE),
    (5, 3, FALSE, '2026-12-08 22:00:00', NULL, FALSE),
    (6, 1, FALSE, '2026-12-02 16:00:00', '2026-12-10 17:20:00', FALSE),
    (6, 4, FALSE, '2026-12-11 18:00:00', NULL, FALSE),
    (9, 3, FALSE, '2026-10-25 20:00:00', NULL, FALSE);

INSERT INTO resourcelevel_user (user_id, resourcelevel_id, progress, updated_at) VALUES
    (3, 1, 100, '2026-11-13 17:30:00'),
    (3, 2, 100, '2026-11-18 18:00:00'),
    (3, 3, 100, '2026-11-30 21:30:00'),
    (3, 4, 100, '2026-12-04 22:00:00'),
    (4, 1, 60, '2026-11-11 19:20:00'),
    (4, 5, 100, '2026-11-30 18:30:00'),
    (6, 1, 100, '2026-12-03 16:30:00'),
    (6, 2, 100, '2026-12-08 16:45:00'),
    (5, 3, 30, '2026-12-09 22:15:00');

-- Nota = percentagem de respostas certas
INSERT INTO quiz_user (id, grade, grade_date, user_id, quiz_id, attempt_number) VALUES
    (1, 50, '2026-11-12 17:10:00', 3, 1, 1),
    (2, 75, '2026-11-19 18:00:00', 3, 2, 1),
    (3, 100, '2026-11-20 18:25:00', 3, 2, 2),
    (4, 25, '2026-11-28 21:10:00', 3, 3, 1),
    (5, 100, '2026-12-05 22:05:00', 3, 4, 1),
    (6, 25, '2026-11-10 19:10:00', 4, 1, 1),
    (7, 50, '2026-11-11 19:05:00', 4, 1, 2),
    (8, 75, '2026-12-02 16:10:00', 6, 1, 1),
    (9, 100, '2026-12-10 17:15:00', 6, 2, 1),
    (10, 50, '2026-12-08 22:10:00', 5, 3, 1);

-- Resposta escolhida em cada pergunta de cada tentativa
INSERT INTO answer_quiz_user (quiz_user_id, question_id, answer_id, is_correct) VALUES
    (1, 1, 2, TRUE),
    (1, 2, 6, TRUE),
    (1, 3, 8, FALSE),
    (1, 4, 10, FALSE),
    (2, 5, 15, TRUE),
    (2, 6, 16, TRUE),
    (2, 7, 20, TRUE),
    (2, 8, 22, FALSE),
    (3, 5, 15, TRUE),
    (3, 6, 16, TRUE),
    (3, 7, 20, TRUE),
    (3, 8, 24, TRUE),
    (4, 9, 25, TRUE),
    (4, 10, 28, FALSE),
    (4, 11, 31, FALSE),
    (4, 12, 35, FALSE),
    (5, 13, 38, TRUE),
    (5, 14, 42, TRUE),
    (5, 15, 43, TRUE),
    (5, 16, 47, TRUE),
    (6, 1, 2, TRUE),
    (6, 2, 4, FALSE),
    (6, 3, 8, FALSE),
    (6, 4, 10, FALSE),
    (7, 1, 2, TRUE),
    (7, 2, 6, TRUE),
    (7, 3, 8, FALSE),
    (7, 4, 10, FALSE),
    (8, 1, 2, TRUE),
    (8, 2, 6, TRUE),
    (8, 3, 7, TRUE),
    (8, 4, 10, FALSE),
    (9, 5, 15, TRUE),
    (9, 6, 16, TRUE),
    (9, 7, 20, TRUE),
    (9, 8, 24, TRUE),
    (10, 9, 25, TRUE),
    (10, 10, 29, TRUE),
    (10, 11, 31, FALSE),
    (10, 12, 35, FALSE);

-- Emitidos quando a nota do questionário final atingiu 85
INSERT INTO certificates (user_id, resource_id, code, final_grade, issued_at) VALUES
    (3, 1, '2IESVV2YV2K3', 100, '2026-11-20 18:30:00'),
    (3, 3, 'G3647TMESAJ2', 100, '2026-12-05 22:10:00'),
    (6, 1, 'QXWQLIMBHPAI', 100, '2026-12-10 17:20:00');

INSERT INTO ratings (user_id, resource_id, stars, comment, created_at) VALUES
    (3, 1, 5, 'Aprendi a escolher melhor o que como de manhã.', '2026-11-21 08:00:00'),
    (3, 3, 4, 'Útil, mas gostava de mais exemplos.', '2026-12-06 09:00:00'),
    (6, 1, 4, NULL, '2026-12-11 10:00:00'),
    (4, 4, 5, 'Faço o plano três vezes por semana.', '2026-12-02 19:00:00');

-- -----------------------------------------------------------------------------
-- A.3 Biblioteca virtual e conteúdos
-- -----------------------------------------------------------------------------

INSERT INTO news (id, title, description, author, news_date, healtharea_id, resourcestate_id) VALUES
    (1, 'Plataforma ALFAS chega a mais escolas do Porto', 'Três novas escolas aderiram à plataforma este período, juntando-se às turmas piloto.', 'Equipa ALFAS', '2026-12-01', NULL, 2),
    (2, 'Semana da alimentação saudável: o que mudou nos lanches', 'Os alunos trocaram bolos por fruta e sandes caseiras durante uma semana. Contamos como correu.', 'Rita Moreira', '2026-11-25', 1, 2),
    (3, 'Dormir bem antes dos exames', 'Dicas práticas para organizar o estudo sem sacrificar as horas de sono.', 'Rita Moreira', '2026-12-10', 3, 2),
    (4, 'Nova série sobre saúde mental (rascunho)', 'Em preparação.', 'Equipa ALFAS', '2026-12-15', 2, 1);

INSERT INTO activities (id, title, description, activity_datetime, url, healtharea_id, resourcestate_id) VALUES
    (1, 'Webinar: ansiedade nos exames', 'Sessão ao vivo com espaço para perguntas.', '2027-01-14 18:00:00', 'https://example.org/alfas/webinar-ansiedade', 2, 2),
    (2, 'Caminhada pela saúde', 'Percurso de 5 km aberto a alunos e famílias.', '2027-01-24 10:00:00', NULL, 4, 2),
    (3, 'Oficina de lanches saudáveis', 'Preparação de lanches rápidos para levar para a escola.', '2027-02-05 15:00:00', NULL, 1, 2),
    (4, 'Sessão de boas-vindas ALFAS', 'Apresentação da plataforma às turmas piloto.', '2026-11-20 17:00:00', NULL, NULL, 2),
    (5, 'Palestra sobre ecrãs (a confirmar)', 'Em preparação.', '2027-03-01 17:00:00', NULL, 5, 1);

INSERT INTO contents (id, title, description, author, url, healtharea_id, resourcestate_id, contenttype_id) VALUES
    (1, 'Como ler um rótulo alimentar', 'Guia passo a passo para perceber a tabela nutricional.', 'Equipa ALFAS', 'https://example.org/alfas/guia-rotulos.pdf', 1, 2, 2),
    (2, '10 dicas para dormir melhor', 'Infografia com hábitos simples para uma boa noite de sono.', 'Equipa ALFAS', 'https://example.org/alfas/infografia-sono.png', 3, 2, 3),
    (3, 'Falar sobre o que sentes', 'Artigo sobre como pedir ajuda a amigos, família e professores.', 'Rita Moreira', 'https://example.org/alfas/falar-sobre-o-que-sentes', 2, 2, 1);

-- Destaques da semana de 14/12/2026: cada linha aponta para um único item
INSERT INTO highlights (id, week_start, position, news_id, activity_id, content_id, resource_id) VALUES
    (1, '2026-12-14', 1, 3, NULL, NULL, NULL),
    (2, '2026-12-14', 2, NULL, 1, NULL, NULL),
    (3, '2026-12-14', 3, NULL, NULL, NULL, 2),
    (4, '2026-12-14', 4, NULL, NULL, 2, NULL);

-- Exemplos de tradução para inglês
INSERT INTO translations (language_id, table_name, row_id, field, value) VALUES
    (2, 'healthareas', 1, 'title', 'Nutrition'),
    (2, 'healthareas', 2, 'title', 'Mental Health'),
    (2, 'healthareas', 3, 'title', 'Sleep'),
    (2, 'healthareas', 4, 'title', 'Physical Activity'),
    (2, 'resources', 1, 'name', 'Breakfast: the meal that counts'),
    (2, 'resources', 3, 'name', 'Sleep hygiene and screens');
