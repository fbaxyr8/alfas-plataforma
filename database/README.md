# Base de dados

MySQL 8, modelo relacional v1.1 (32 tabelas, dicionário de dados no Anexo A do relatório).

| Ficheiro | US | Conteúdo |
|---|---|---|
| `schema.sql` | US_B009 | Cria as 32 tabelas com chaves primárias, estrangeiras, únicas e restrições `CHECK`, e insere os valores iniciais das tabelas de domínio (géneros, anos de escolaridade, estados, idiomas, perfis, tipos) |
| `seed.sql` | US_B016 | Dados fictícios para desenvolvimento e testes: contas, recursos, questionários, tentativas, certificados, notícias, agenda e biblioteca |

O pipeline de CI cria uma base de dados MySQL 8 com estes dois ficheiros e confirma os resultados
das queries da dashboard (US_B013 a US_B015) sobre os dados de exemplo.

## Criar a base de dados local

```bash
mysql -u root -p -e "CREATE DATABASE alfas CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
                     CREATE USER 'alfas'@'localhost' IDENTIFIED BY 'alfas';
                     GRANT ALL ON alfas.* TO 'alfas'@'localhost';"
mysql -u alfas -p alfas < database/schema.sql
mysql -u alfas -p alfas < database/seed.sql
```

O `schema.sql` apaga e volta a criar as tabelas, por isso pode ser corrido de novo para recomeçar
do zero (perdem-se os dados). Depois, a API liga-se com
`DATABASE_URL=mysql+pymysql://alfas:alfas@127.0.0.1:3306/alfas?charset=utf8mb4` (ver `backend/.env.example`).

## Decisões do esquema

- Nomes, tipos e chaves seguem o dicionário de dados. As restrições do dicionário estão como
  `UNIQUE` e `CHECK` com nome (por exemplo, `ck_highlights_one_item` garante que cada destaque
  aponta para exatamente um item).
- `ON DELETE CASCADE` só nos dados que pertencem a um utilizador ou a um "pai" (perfis, pedido de
  consentimento, inscrições, progresso, tentativas, certificados, avaliações, níveis, perguntas e
  opções). Assim, a eliminação definitiva de uma conta (RGPD) não deixa dados órfãos.
- As tabelas de domínio e os conteúdos referenciados ficam protegidos (`RESTRICT`): em vez de
  apagar, usam-se os estados `INACTIVE` ou `ARCHIVED`.
- As FK de `highlights` não têm ação `ON DELETE`, porque o MySQL não permite ações referenciais
  em colunas usadas numa restrição `CHECK`.

## Contas de teste (seed.sql)

Todas com a palavra-passe `Alfas2026`. Os emails usam o domínio reservado `.test`.

| Id | Email | Perfil | Estado | Notas |
|---|---|---|---|---|
| 1 | admin@alfas.test | admin | ACTIVE | |
| 2 | gestor@alfas.test | manager | ACTIVE | |
| 3 | ines.carvalho@alfas.test | user | ACTIVE | 16 anos, consentimento dado, 2 recursos concluídos |
| 4 | tiago.sousa@alfas.test | user | ACTIVE | 15 anos, 1 recurso concluído |
| 5 | beatriz.lopes@alfas.test | user | ACTIVE | 18 anos (sem consentimento parental) |
| 6 | diogo.martins@alfas.test | user | ACTIVE | 17 anos, 1 recurso concluído |
| 7 | matilde.pereira@alfas.test | user | PENDING_CONSENT | Aguarda o encarregado de educação |
| 8 | rodrigo.alves@alfas.test | user | PENDING_VERIFICATION | Email por confirmar |
| 9 | sara.fonseca@alfas.test | user | SUSPENDED | |
| 10 | eliminado.10@alfas.test | user | DELETED | Conta eliminada |

## Resultados esperados das queries da dashboard

| Query | Resultado com `seed.sql` |
|---|---|
| US_B013 – utilizadores registados e ativos | 9 registados (a conta `DELETED` não conta), 6 ativos |
| US_B014 – recursos publicados e inscrições | 4 recursos publicados, 10 inscrições |
| US_B015 – recursos concluídos por utilizador | Inês 2, Tiago 1, Diogo 1, restantes 0 |
