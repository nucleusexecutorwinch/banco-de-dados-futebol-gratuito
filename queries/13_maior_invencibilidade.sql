-- Maiores sequências sem derrota dentro de uma temporada (técnica gaps-and-islands).
WITH seq AS (
    SELECT temporada, clube_id, data, gols_pro < gols_contra AS derrota,
           sum(gols_pro < gols_contra) OVER (PARTITION BY temporada, clube_id ORDER BY data, jogo_id) AS bloco
    FROM v_participacoes
)
SELECT s.temporada, c.nome AS clube, count(*) AS jogos_sem_perder,
       min(s.data) AS inicio, max(s.data) AS fim
FROM seq s JOIN clubes c ON c.id = s.clube_id
WHERE NOT s.derrota
GROUP BY s.temporada, s.clube_id, s.bloco
ORDER BY jogos_sem_perder DESC, s.temporada
LIMIT 10;
