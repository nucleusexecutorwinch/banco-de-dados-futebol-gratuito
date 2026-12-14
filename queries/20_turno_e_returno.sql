-- Pontos no turno (rodadas 1 a 19) e no returno (20 a 38) em 2026, e a diferença.
SELECT c.nome AS clube,
       sum(CASE WHEN rodada <= 19 THEN 3 * (gols_pro > gols_contra) + (gols_pro = gols_contra) END) AS turno,
       sum(CASE WHEN rodada >= 20 THEN 3 * (gols_pro > gols_contra) + (gols_pro = gols_contra) END) AS returno,
       sum(CASE WHEN rodada >= 20 THEN 3 * (gols_pro > gols_contra) + (gols_pro = gols_contra) END)
     - sum(CASE WHEN rodada <= 19 THEN 3 * (gols_pro > gols_contra) + (gols_pro = gols_contra) END) AS diferenca
FROM v_participacoes p JOIN clubes c ON c.id = p.clube_id
WHERE temporada = 2026
GROUP BY c.nome
ORDER BY diferenca DESC, clube;
