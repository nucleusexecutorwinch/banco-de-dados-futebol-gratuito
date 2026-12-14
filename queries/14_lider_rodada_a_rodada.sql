-- Líder ao fim de cada rodada de 2026, com pontos acumulados (funções de janela).
-- Usa a rodada da tabela: jogos adiados contam na rodada original.
WITH pts AS (
    SELECT clube_id, rodada,
           sum(3 * (gols_pro > gols_contra) + (gols_pro = gols_contra))
               OVER (PARTITION BY clube_id ORDER BY rodada) AS pontos,
           sum(gols_pro > gols_contra) OVER (PARTITION BY clube_id ORDER BY rodada) AS vitorias,
           sum(gols_pro - gols_contra) OVER (PARTITION BY clube_id ORDER BY rodada) AS saldo
    FROM v_participacoes
    WHERE temporada = 2026
),
ordem AS (
    SELECT rodada, clube_id, pontos,
           row_number() OVER (PARTITION BY rodada ORDER BY pontos DESC, vitorias DESC, saldo DESC) AS pos
    FROM pts
)
SELECT rodada, c.nome AS lider, pontos
FROM ordem o JOIN clubes c ON c.id = o.clube_id
WHERE pos = 1
ORDER BY rodada;
