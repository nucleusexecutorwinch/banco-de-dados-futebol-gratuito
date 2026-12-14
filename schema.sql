-- Esquema do futebol.db: Brasileirão Série A, 2018 a 2026.
-- SQLite 3.25 ou mais novo (as views usam funções de janela).

PRAGMA foreign_keys = ON;

-- Clubes que disputaram a Série A no período, com o nome curto usado em toda a base.
CREATE TABLE clubes (
    id    INTEGER PRIMARY KEY,
    nome  TEXT NOT NULL UNIQUE,
    uf    TEXT NOT NULL CHECK (length(uf) = 2)
);

-- Grafias do openfootball que levam a cada clube ("CR Flamengo", "Flamengo RJ" -> Flamengo).
CREATE TABLE clube_apelidos (
    apelido   TEXT PRIMARY KEY,
    clube_id  INTEGER NOT NULL REFERENCES clubes(id)
);

-- Um jogo por linha. fonte diz de onde veio o placar; sumula só existe quando fonte = 'cbf'.
CREATE TABLE jogos (
    id                 INTEGER PRIMARY KEY,
    temporada          INTEGER NOT NULL CHECK (temporada BETWEEN 2018 AND 2100),
    rodada             INTEGER NOT NULL CHECK (rodada BETWEEN 1 AND 38),
    data               TEXT    NOT NULL CHECK (data GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
    hora               TEXT    CHECK (hora IS NULL OR hora GLOB '[0-2][0-9]:[0-5][0-9]'),
    mandante_id        INTEGER NOT NULL REFERENCES clubes(id),
    visitante_id       INTEGER NOT NULL REFERENCES clubes(id),
    gols_mandante      INTEGER CHECK (gols_mandante >= 0),
    gols_visitante     INTEGER CHECK (gols_visitante >= 0),
    gols_mandante_1t   INTEGER CHECK (gols_mandante_1t <= gols_mandante),
    gols_visitante_1t  INTEGER CHECK (gols_visitante_1t <= gols_visitante),
    resultado          TEXT    CHECK (resultado IN ('M', 'E', 'V')),
    fonte              TEXT    NOT NULL CHECK (fonte IN ('openfootball', 'cbf')),
    sumula             TEXT    CHECK ((fonte = 'cbf') = (sumula IS NOT NULL)),
    CHECK (mandante_id <> visitante_id),
    UNIQUE (temporada, mandante_id, visitante_id)
);

-- Classificação final publicada pela CBF (2025 e 2026), usada para conferir a view v_classificacao.
CREATE TABLE classificacao_cbf (
    temporada    INTEGER NOT NULL,
    posicao      INTEGER NOT NULL CHECK (posicao BETWEEN 1 AND 20),
    clube_id     INTEGER NOT NULL REFERENCES clubes(id),
    pontos       INTEGER NOT NULL,
    jogos        INTEGER NOT NULL,
    vitorias     INTEGER NOT NULL,
    empates      INTEGER NOT NULL,
    derrotas     INTEGER NOT NULL,
    gols_pro     INTEGER NOT NULL,
    gols_contra  INTEGER NOT NULL,
    PRIMARY KEY (temporada, posicao)
);

-- Origem, licença e versão dos dados.
CREATE TABLE metadados (
    chave  TEXT PRIMARY KEY,
    valor  TEXT NOT NULL
);

-- Índices para os filtros mais comuns: temporada e rodada, um clube em casa ou fora, data.
CREATE INDEX idx_jogos_temporada_rodada ON jogos (temporada, rodada);
CREATE INDEX idx_jogos_mandante  ON jogos (mandante_id, temporada);
CREATE INDEX idx_jogos_visitante ON jogos (visitante_id, temporada);
CREATE INDEX idx_jogos_data      ON jogos (data);

-- Jogos com o nome dos clubes no lugar dos ids.
CREATE VIEW v_jogos AS
SELECT j.id, j.temporada, j.rodada, j.data, j.hora,
       m.nome AS mandante, v.nome AS visitante,
       j.gols_mandante, j.gols_visitante,
       j.gols_mandante_1t, j.gols_visitante_1t,
       j.resultado, j.fonte, j.sumula
FROM jogos j
JOIN clubes m ON m.id = j.mandante_id
JOIN clubes v ON v.id = j.visitante_id;

-- Uma linha por clube por jogo: cada partida vira duas, do ponto de vista de quem joga.
CREATE VIEW v_participacoes AS
SELECT j.id AS jogo_id, j.temporada, j.rodada, j.data, j.mandante_id AS clube_id,
       j.visitante_id AS adversario_id, 1 AS em_casa,
       j.gols_mandante AS gols_pro, j.gols_visitante AS gols_contra,
       j.gols_mandante_1t AS gols_pro_1t, j.gols_visitante_1t AS gols_contra_1t
FROM jogos j WHERE j.gols_mandante IS NOT NULL
UNION ALL
SELECT j.id, j.temporada, j.rodada, j.data, j.visitante_id, j.mandante_id, 0,
       j.gols_visitante, j.gols_mandante, j.gols_visitante_1t, j.gols_mandante_1t
FROM jogos j WHERE j.gols_mandante IS NOT NULL;

-- Classificação calculada a partir dos jogos. Ordem: pontos, vitórias, saldo, gols pró.
-- O regulamento da CBF ainda tem confronto direto e cartões; nos anos 2025 e 2026 a ordem coincide.
CREATE VIEW v_classificacao AS
WITH t AS (
    SELECT temporada, clube_id,
           count(*)                                  AS jogos,
           sum(gols_pro > gols_contra)               AS vitorias,
           sum(gols_pro = gols_contra)               AS empates,
           sum(gols_pro < gols_contra)               AS derrotas,
           sum(gols_pro)                             AS gols_pro,
           sum(gols_contra)                          AS gols_contra
    FROM v_participacoes
    GROUP BY temporada, clube_id
)
SELECT t.temporada,
       row_number() OVER (PARTITION BY t.temporada
                          ORDER BY 3 * t.vitorias + t.empates DESC, t.vitorias DESC,
                                   t.gols_pro - t.gols_contra DESC, t.gols_pro DESC, c.nome) AS posicao,
       c.nome AS clube,
       3 * t.vitorias + t.empates AS pontos,
       t.jogos, t.vitorias, t.empates, t.derrotas, t.gols_pro, t.gols_contra,
       t.gols_pro - t.gols_contra AS saldo
FROM t JOIN clubes c ON c.id = t.clube_id;
