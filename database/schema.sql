-- =============================================================================
-- ALFAS – Plataforma de Literacia em Saúde para Jovens
-- Esquema da base de dados relacional v1.1 (MySQL 8)                  US_B009
--
-- Segue o dicionário de dados do Anexo A do relatório: 32 tabelas, com os mesmos
-- nomes, tipos, chaves primárias (PK), estrangeiras (FK), únicas (UK) e restrições.
-- O script pode ser corrido várias vezes: apaga as tabelas e volta a criá-las.
--
-- Uso:  mysql -u <utilizador> -p alfas < database/schema.sql
--       (a base de dados "alfas" tem de existir, com utf8mb4)
--
-- Regras de eliminação (ON DELETE):
--   * tabelas de domínio e conteúdos referenciados: RESTRICT (não se apaga o que está em uso;
--     usam-se os estados INACTIVE/ARCHIVED);
--   * dados que só existem por causa de um utilizador ou de um "pai" (perfis, inscrições,
--     progresso, tentativas, níveis, perguntas, opções): CASCADE, para que a eliminação
--     definitiva de uma conta (RGPD) não deixe dados órfãos.
-- =============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS translations, highlights, contents, activities, news, contenttypes,
    ratings, certificates, answer_quiz_user, quiz_user, answers, questions, quizzes,
    resourcelevel_user, resource_user, resourcelevels, resources, healthareas,
    qastates, quiztypes, resourcetypes, resourcestates,
    parental_consents, role_user, users, permission_role, permissions, roles,
    languages, userstates, schoolyears, genders;

SET FOREIGN_KEY_CHECKS = 1;

-- -----------------------------------------------------------------------------
-- A.1 Utilizadores e acessos
-- -----------------------------------------------------------------------------

CREATE TABLE genders (
    id      TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    gender  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_genders PRIMARY KEY (id),
    CONSTRAINT uq_genders_gender UNIQUE (gender)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Tabela de domínio dos géneros';

CREATE TABLE schoolyears (
    id          TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    schoolyear  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_schoolyears PRIMARY KEY (id),
    CONSTRAINT uq_schoolyears_schoolyear UNIQUE (schoolyear)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Tabela de domínio dos anos de escolaridade';

CREATE TABLE userstates (
    id     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    state  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_userstates PRIMARY KEY (id),
    CONSTRAINT uq_userstates_state UNIQUE (state)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Estados possíveis de uma conta (diagrama de estados)';

CREATE TABLE languages (
    id    TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_languages PRIMARY KEY (id),
    CONSTRAINT uq_languages_code UNIQUE (code)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Idiomas suportados pela plataforma';

CREATE TABLE roles (
    id    TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name  VARCHAR(30)      NOT NULL COMMENT 'user, manager, admin',
    CONSTRAINT pk_roles PRIMARY KEY (id),
    CONSTRAINT uq_roles_name UNIQUE (name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Perfis de acesso';

CREATE TABLE permissions (
    id           SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code         VARCHAR(60)       NOT NULL COMMENT 'ex.: resources.edit',
    description  VARCHAR(255)      NULL,
    CONSTRAINT pk_permissions PRIMARY KEY (id),
    CONSTRAINT uq_permissions_code UNIQUE (code)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Permissões atómicas atribuíveis a perfis';

CREATE TABLE permission_role (
    role_id        TINYINT UNSIGNED  NOT NULL,
    permission_id  SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT pk_permission_role PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_permission_role_role FOREIGN KEY (role_id)
        REFERENCES roles (id) ON DELETE CASCADE,
    CONSTRAINT fk_permission_role_permission FOREIGN KEY (permission_id)
        REFERENCES permissions (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Associação N:M entre perfis e permissões';

CREATE TABLE users (
    id                     INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    name                   VARCHAR(120)     NOT NULL,
    gender_id              TINYINT UNSIGNED NULL,
    schoolyear_id          TINYINT UNSIGNED NULL,
    birth_date             DATE             NOT NULL COMMENT 'Determina se é menor',
    email                  VARCHAR(150)     NOT NULL,
    img_url                VARCHAR(255)     NULL,
    email_verified_at      DATETIME         NULL,
    password               VARCHAR(255)     NOT NULL COMMENT 'Hash bcrypt; nunca em texto',
    remember_token         VARCHAR(100)     NULL,
    userstate_id           TINYINT UNSIGNED NOT NULL,
    language_id            TINYINT UNSIGNED NOT NULL,
    deletion_requested_at  DATETIME         NULL COMMENT 'Pedido de eliminação (RGPD)',
    created_at             DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             DATETIME         NULL,
    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT fk_users_gender FOREIGN KEY (gender_id) REFERENCES genders (id),
    CONSTRAINT fk_users_schoolyear FOREIGN KEY (schoolyear_id) REFERENCES schoolyears (id),
    CONSTRAINT fk_users_userstate FOREIGN KEY (userstate_id) REFERENCES userstates (id),
    CONSTRAINT fk_users_language FOREIGN KEY (language_id) REFERENCES languages (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Utilizadores registados (inclui managers e administradores)';

CREATE TABLE role_user (
    role_id  TINYINT UNSIGNED NOT NULL,
    user_id  INT UNSIGNED     NOT NULL,
    CONSTRAINT pk_role_user PRIMARY KEY (role_id, user_id),
    CONSTRAINT fk_role_user_role FOREIGN KEY (role_id) REFERENCES roles (id) ON DELETE CASCADE,
    CONSTRAINT fk_role_user_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Associação N:M entre utilizadores e perfis';

CREATE TABLE parental_consents (
    id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id         INT UNSIGNED NOT NULL COMMENT 'Utilizador menor',
    guardian_name   VARCHAR(120) NOT NULL,
    guardian_email  VARCHAR(150) NOT NULL,
    token           CHAR(64)     NOT NULL COMMENT 'Token único do link de consentimento',
    status          ENUM('PENDING', 'GRANTED', 'REFUSED', 'EXPIRED') NOT NULL DEFAULT 'PENDING',
    requested_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at      DATETIME     NOT NULL COMMENT 'Pedido + 7 dias',
    responded_at    DATETIME     NULL,
    responded_ip    VARCHAR(45)  NULL COMMENT 'Prova do consentimento (IPv4 ou IPv6)',
    CONSTRAINT pk_parental_consents PRIMARY KEY (id),
    CONSTRAINT uq_parental_consents_user UNIQUE (user_id),
    CONSTRAINT uq_parental_consents_token UNIQUE (token),
    CONSTRAINT fk_parental_consents_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Pedidos de consentimento informado do encarregado de educação';

-- -----------------------------------------------------------------------------
-- A.2 Recursos formativos e aprendizagem
-- -----------------------------------------------------------------------------

CREATE TABLE resourcestates (
    id     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    state  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_resourcestates PRIMARY KEY (id),
    CONSTRAINT uq_resourcestates_state UNIQUE (state)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Estados de publicação de conteúdos';

CREATE TABLE resourcetypes (
    id    TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    type  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_resourcetypes PRIMARY KEY (id),
    CONSTRAINT uq_resourcetypes_type UNIQUE (type)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Tipos de recurso formativo';

CREATE TABLE quiztypes (
    id    TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    type  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_quiztypes PRIMARY KEY (id),
    CONSTRAINT uq_quiztypes_type UNIQUE (type)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Tipos de questionário';

CREATE TABLE qastates (
    id     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    state  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_qastates PRIMARY KEY (id),
    CONSTRAINT uq_qastates_state UNIQUE (state)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Estados de questionários, perguntas e respostas';

CREATE TABLE healthareas (
    id                SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    title             VARCHAR(120)      NOT NULL,
    subtitle          VARCHAR(200)      NULL,
    description       TEXT              NULL,
    icon              VARCHAR(60)       NULL,
    img_url           VARCHAR(255)      NULL,
    video_url         VARCHAR(255)      NULL,
    resourcestate_id  TINYINT UNSIGNED  NOT NULL,
    CONSTRAINT pk_healthareas PRIMARY KEY (id),
    CONSTRAINT fk_healthareas_resourcestate FOREIGN KEY (resourcestate_id) REFERENCES resourcestates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Áreas de saúde';

CREATE TABLE resources (
    id                INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    name              VARCHAR(150)      NOT NULL,
    description       TEXT              NULL,
    healtharea_id     SMALLINT UNSIGNED NOT NULL,
    resourcetype_id   TINYINT UNSIGNED  NOT NULL,
    resourcestate_id  TINYINT UNSIGNED  NOT NULL,
    img_url           VARCHAR(255)      NULL,
    badge_url         VARCHAR(255)      NULL COMMENT 'Imagem do badge atribuído',
    scheduled_at      DATETIME          NULL COMMENT 'Data/hora da sessão ao vivo',
    duration_min      SMALLINT UNSIGNED NULL,
    capacity          SMALLINT UNSIGNED NULL COMMENT 'NULL = ilimitada',
    live_url          VARCHAR(255)      NULL,
    CONSTRAINT pk_resources PRIMARY KEY (id),
    CONSTRAINT fk_resources_healtharea FOREIGN KEY (healtharea_id) REFERENCES healthareas (id),
    CONSTRAINT fk_resources_resourcetype FOREIGN KEY (resourcetype_id) REFERENCES resourcetypes (id),
    CONSTRAINT fk_resources_resourcestate FOREIGN KEY (resourcestate_id) REFERENCES resourcestates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Recursos formativos (workshops e webinars)';

CREATE TABLE resourcelevels (
    id                INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    level             TINYINT UNSIGNED NOT NULL COMMENT 'Número do nível (1, 2, 3...)',
    title             VARCHAR(150)     NOT NULL,
    description       TEXT             NULL,
    video_url         VARCHAR(255)     NULL,
    pdf_url           VARCHAR(255)     NULL,
    resource_id       INT UNSIGNED     NOT NULL,
    resourcestate_id  TINYINT UNSIGNED NOT NULL,
    CONSTRAINT pk_resourcelevels PRIMARY KEY (id),
    CONSTRAINT uq_resourcelevels_resource_level UNIQUE (resource_id, level),
    CONSTRAINT fk_resourcelevels_resource FOREIGN KEY (resource_id) REFERENCES resources (id) ON DELETE CASCADE,
    CONSTRAINT fk_resourcelevels_resourcestate FOREIGN KEY (resourcestate_id) REFERENCES resourcestates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Níveis de um recurso, com vídeo e materiais de apoio';

CREATE TABLE resource_user (
    id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id          INT UNSIGNED NOT NULL,
    resource_id      INT UNSIGNED NOT NULL,
    favorite         BOOLEAN      NOT NULL DEFAULT FALSE,
    enrolled_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at     DATETIME     NULL,
    reminder_opt_in  BOOLEAN      NOT NULL DEFAULT FALSE,
    CONSTRAINT pk_resource_user PRIMARY KEY (id),
    CONSTRAINT uq_resource_user UNIQUE (user_id, resource_id),
    CONSTRAINT fk_resource_user_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_resource_user_resource FOREIGN KEY (resource_id) REFERENCES resources (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Inscrições dos utilizadores nos recursos';

CREATE TABLE resourcelevel_user (
    id                INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    user_id           INT UNSIGNED     NOT NULL,
    resourcelevel_id  INT UNSIGNED     NOT NULL,
    progress          TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Percentagem visualizada',
    updated_at        DATETIME         NULL,
    CONSTRAINT pk_resourcelevel_user PRIMARY KEY (id),
    CONSTRAINT uq_resourcelevel_user UNIQUE (user_id, resourcelevel_id),
    CONSTRAINT ck_resourcelevel_user_progress CHECK (progress BETWEEN 0 AND 100),
    CONSTRAINT fk_resourcelevel_user_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_resourcelevel_user_level FOREIGN KEY (resourcelevel_id)
        REFERENCES resourcelevels (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Progresso do utilizador em cada nível';

CREATE TABLE quizzes (
    id             INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    name           VARCHAR(150)     NOT NULL,
    description    TEXT             NULL,
    resource_id    INT UNSIGNED     NOT NULL,
    quiztype_id    TINYINT UNSIGNED NOT NULL,
    qastate_id     TINYINT UNSIGNED NOT NULL,
    max_attempts   TINYINT UNSIGNED NOT NULL COMMENT 'Diagnóstico: 2',
    passing_score  DECIMAL(5,2)     NULL COMMENT 'Nota mínima para badge/certificado (final: 85)',
    CONSTRAINT pk_quizzes PRIMARY KEY (id),
    CONSTRAINT uq_quizzes_resource_type UNIQUE (resource_id, quiztype_id),
    CONSTRAINT fk_quizzes_resource FOREIGN KEY (resource_id) REFERENCES resources (id) ON DELETE CASCADE,
    CONSTRAINT fk_quizzes_quiztype FOREIGN KEY (quiztype_id) REFERENCES quiztypes (id),
    CONSTRAINT fk_quizzes_qastate FOREIGN KEY (qastate_id) REFERENCES qastates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Questionários de diagnóstico e finais';

CREATE TABLE questions (
    id          INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    title       VARCHAR(500)     NOT NULL,
    quiz_id     INT UNSIGNED     NOT NULL,
    qastate_id  TINYINT UNSIGNED NOT NULL,
    position    TINYINT UNSIGNED NOT NULL COMMENT 'Ordem de apresentação',
    dimension   VARCHAR(80)      NULL COMMENT 'Dimensão avaliada (emparelha pré e pós)',
    CONSTRAINT pk_questions PRIMARY KEY (id),
    CONSTRAINT fk_questions_quiz FOREIGN KEY (quiz_id) REFERENCES quizzes (id) ON DELETE CASCADE,
    CONSTRAINT fk_questions_qastate FOREIGN KEY (qastate_id) REFERENCES qastates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Perguntas de um questionário';

CREATE TABLE answers (
    id           INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    answer       VARCHAR(300)     NOT NULL,
    question_id  INT UNSIGNED     NOT NULL,
    correct      BOOLEAN          NOT NULL DEFAULT FALSE,
    qastate_id   TINYINT UNSIGNED NOT NULL,
    CONSTRAINT pk_answers PRIMARY KEY (id),
    CONSTRAINT fk_answers_question FOREIGN KEY (question_id) REFERENCES questions (id) ON DELETE CASCADE,
    CONSTRAINT fk_answers_qastate FOREIGN KEY (qastate_id) REFERENCES qastates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Opções de resposta de cada pergunta';

CREATE TABLE quiz_user (
    id              INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    grade           DECIMAL(5,2)     NOT NULL COMMENT 'Classificação 0-100',
    grade_date      DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    user_id         INT UNSIGNED     NOT NULL,
    quiz_id         INT UNSIGNED     NOT NULL,
    attempt_number  TINYINT UNSIGNED NOT NULL,
    CONSTRAINT pk_quiz_user PRIMARY KEY (id),
    CONSTRAINT uq_quiz_user_attempt UNIQUE (user_id, quiz_id, attempt_number),
    CONSTRAINT ck_quiz_user_grade CHECK (grade BETWEEN 0 AND 100),
    CONSTRAINT fk_quiz_user_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_quiz_user_quiz FOREIGN KEY (quiz_id) REFERENCES quizzes (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Tentativas de resposta a um questionário (uma linha por tentativa)';

CREATE TABLE answer_quiz_user (
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    quiz_user_id  INT UNSIGNED    NOT NULL,
    question_id   INT UNSIGNED    NOT NULL,
    answer_id     INT UNSIGNED    NOT NULL,
    is_correct    BOOLEAN         NOT NULL COMMENT 'Cópia da correção no momento da resposta',
    CONSTRAINT pk_answer_quiz_user PRIMARY KEY (id),
    CONSTRAINT uq_answer_quiz_user UNIQUE (quiz_user_id, question_id),
    CONSTRAINT fk_answer_quiz_user_attempt FOREIGN KEY (quiz_user_id)
        REFERENCES quiz_user (id) ON DELETE CASCADE,
    CONSTRAINT fk_answer_quiz_user_question FOREIGN KEY (question_id) REFERENCES questions (id),
    CONSTRAINT fk_answer_quiz_user_answer FOREIGN KEY (answer_id) REFERENCES answers (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Resposta escolhida em cada pergunta de uma tentativa';

CREATE TABLE certificates (
    id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id      INT UNSIGNED NOT NULL,
    resource_id  INT UNSIGNED NOT NULL,
    code         CHAR(12)     NOT NULL COMMENT 'Código público de verificação',
    final_grade  DECIMAL(5,2) NOT NULL,
    issued_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_certificates PRIMARY KEY (id),
    CONSTRAINT uq_certificates_code UNIQUE (code),
    CONSTRAINT uq_certificates_user_resource UNIQUE (user_id, resource_id),
    CONSTRAINT ck_certificates_final_grade CHECK (final_grade >= 85),
    CONSTRAINT fk_certificates_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_certificates_resource FOREIGN KEY (resource_id) REFERENCES resources (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Certificados emitidos (nota final >= 85%)';

CREATE TABLE ratings (
    id           INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    user_id      INT UNSIGNED     NOT NULL,
    resource_id  INT UNSIGNED     NOT NULL,
    stars        TINYINT UNSIGNED NOT NULL,
    comment      VARCHAR(500)     NULL,
    created_at   DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_ratings PRIMARY KEY (id),
    CONSTRAINT uq_ratings_user_resource UNIQUE (user_id, resource_id),
    CONSTRAINT ck_ratings_stars CHECK (stars BETWEEN 1 AND 5),
    CONSTRAINT fk_ratings_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_ratings_resource FOREIGN KEY (resource_id) REFERENCES resources (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Avaliação (1-5 estrelas) de um recurso';

-- -----------------------------------------------------------------------------
-- A.3 Biblioteca virtual e conteúdos
-- -----------------------------------------------------------------------------

CREATE TABLE contenttypes (
    id    TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    type  VARCHAR(50)      NOT NULL,
    CONSTRAINT pk_contenttypes PRIMARY KEY (id),
    CONSTRAINT uq_contenttypes_type UNIQUE (type)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Tipos de publicação';

CREATE TABLE news (
    id                INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    title             VARCHAR(200)      NOT NULL,
    description       TEXT              NULL COMMENT 'Corpo da notícia',
    author            VARCHAR(120)      NULL,
    news_date         DATE              NOT NULL,
    img_url           VARCHAR(255)      NULL,
    healtharea_id     SMALLINT UNSIGNED NULL,
    resourcestate_id  TINYINT UNSIGNED  NOT NULL,
    CONSTRAINT pk_news PRIMARY KEY (id),
    CONSTRAINT fk_news_healtharea FOREIGN KEY (healtharea_id) REFERENCES healthareas (id),
    CONSTRAINT fk_news_resourcestate FOREIGN KEY (resourcestate_id) REFERENCES resourcestates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Notícias';

CREATE TABLE activities (
    id                 INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    title              VARCHAR(200)      NOT NULL,
    description        TEXT              NULL,
    activity_datetime  DATETIME          NOT NULL,
    url                VARCHAR(255)      NULL,
    healtharea_id      SMALLINT UNSIGNED NULL,
    resourcestate_id   TINYINT UNSIGNED  NOT NULL,
    CONSTRAINT pk_activities PRIMARY KEY (id),
    CONSTRAINT fk_activities_healtharea FOREIGN KEY (healtharea_id) REFERENCES healthareas (id),
    CONSTRAINT fk_activities_resourcestate FOREIGN KEY (resourcestate_id) REFERENCES resourcestates (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Agenda de atividades';

CREATE TABLE contents (
    id                INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    title             VARCHAR(200)      NOT NULL,
    description       TEXT              NULL COMMENT 'Resumo',
    author            VARCHAR(120)      NULL,
    url               VARCHAR(255)      NULL COMMENT 'Link/ficheiro',
    healtharea_id     SMALLINT UNSIGNED NULL,
    resourcestate_id  TINYINT UNSIGNED  NOT NULL,
    contenttype_id    TINYINT UNSIGNED  NOT NULL,
    CONSTRAINT pk_contents PRIMARY KEY (id),
    CONSTRAINT fk_contents_healtharea FOREIGN KEY (healtharea_id) REFERENCES healthareas (id),
    CONSTRAINT fk_contents_resourcestate FOREIGN KEY (resourcestate_id) REFERENCES resourcestates (id),
    CONSTRAINT fk_contents_contenttype FOREIGN KEY (contenttype_id) REFERENCES contenttypes (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Publicações da biblioteca virtual';

-- As FK de highlights não têm ação ON DELETE: o MySQL não permite ações referenciais em colunas
-- usadas numa restrição CHECK. Antes de apagar uma notícia, atividade, publicação ou recurso
-- em destaque, apaga-se o destaque.
CREATE TABLE highlights (
    id           INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    week_start   DATE             NOT NULL COMMENT 'Segunda-feira da semana em destaque',
    position     TINYINT UNSIGNED NOT NULL COMMENT 'Ordem no destaque',
    news_id      INT UNSIGNED     NULL,
    activity_id  INT UNSIGNED     NULL,
    content_id   INT UNSIGNED     NULL,
    resource_id  INT UNSIGNED     NULL,
    CONSTRAINT pk_highlights PRIMARY KEY (id),
    CONSTRAINT ck_highlights_one_item CHECK (
        (news_id IS NOT NULL) + (activity_id IS NOT NULL)
        + (content_id IS NOT NULL) + (resource_id IS NOT NULL) = 1
    ),
    CONSTRAINT fk_highlights_news FOREIGN KEY (news_id) REFERENCES news (id),
    CONSTRAINT fk_highlights_activity FOREIGN KEY (activity_id) REFERENCES activities (id),
    CONSTRAINT fk_highlights_content FOREIGN KEY (content_id) REFERENCES contents (id),
    CONSTRAINT fk_highlights_resource FOREIGN KEY (resource_id) REFERENCES resources (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Destaques da semana (aponta para exatamente um item)';

CREATE TABLE translations (
    id           BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
    language_id  TINYINT UNSIGNED NOT NULL,
    table_name   VARCHAR(40)      NOT NULL COMMENT 'Tabela de origem (ex.: resources)',
    row_id       INT UNSIGNED     NOT NULL COMMENT 'Id da linha traduzida',
    field        VARCHAR(40)      NOT NULL COMMENT 'Coluna traduzida (ex.: title)',
    value        TEXT             NOT NULL,
    CONSTRAINT pk_translations PRIMARY KEY (id),
    CONSTRAINT uq_translations UNIQUE (language_id, table_name, row_id, field),
    CONSTRAINT fk_translations_language FOREIGN KEY (language_id) REFERENCES languages (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci
  COMMENT = 'Traduções dos campos de texto das tabelas de conteúdos';

-- -----------------------------------------------------------------------------
-- Valores iniciais das tabelas de domínio (Anexo A). A API depende destes valores
-- (por exemplo, o registo usa o estado PENDING_VERIFICATION, o idioma pt e o perfil user).
-- -----------------------------------------------------------------------------

INSERT INTO genders (id, gender) VALUES
    (1, 'Feminino'), (2, 'Masculino'), (3, 'Outro'), (4, 'Prefiro não dizer');

INSERT INTO schoolyears (id, schoolyear) VALUES
    (1, '7.º ano'), (2, '8.º ano'), (3, '9.º ano'), (4, '10.º ano'), (5, '11.º ano'), (6, '12.º ano'),
    (7, 'Não aplicável');

INSERT INTO userstates (id, state) VALUES
    (1, 'PENDING_VERIFICATION'), (2, 'PENDING_CONSENT'), (3, 'ACTIVE'), (4, 'SUSPENDED'),
    (5, 'PENDING_DELETION'), (6, 'DELETED');

INSERT INTO languages (id, code) VALUES (1, 'pt'), (2, 'en');

INSERT INTO roles (id, name) VALUES (1, 'user'), (2, 'manager'), (3, 'admin');

INSERT INTO resourcestates (id, state) VALUES (1, 'DRAFT'), (2, 'PUBLISHED'), (3, 'ARCHIVED');

INSERT INTO resourcetypes (id, type) VALUES (1, 'Workshop'), (2, 'Webinar');

INSERT INTO quiztypes (id, type) VALUES (1, 'DIAGNOSTIC'), (2, 'FINAL');

INSERT INTO qastates (id, state) VALUES (1, 'ACTIVE'), (2, 'INACTIVE');

INSERT INTO contenttypes (id, type) VALUES (1, 'Artigo'), (2, 'Guia'), (3, 'Infografia'), (4, 'Vídeo');
