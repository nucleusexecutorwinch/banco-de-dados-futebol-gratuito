-- Aproveitamento (pontos ganhos / pontos disputados) em casa e fora, clubes com 5 temporadas ou mais.
-- Ordenado pela distância entre os dois: no topo, quem mais depende do mando de campo.
SELECT c.nome AS clube,
       count(DISTINCT p.temporada) AS temporadas,
       round(100.0 * sum(CASE WHEN em_casa THEN 3 * (gols_pro > gols_contra) + (gols_pro = gols_contra) END)
             / (3 * sum(em_casa)), 1) AS aproveitamento_casa,
       round(100.0 * sum(CASE WHEN NOT em_casa THEN 3 * (gols_pro > gols_contra) + (gols_pro = gols_contra) END)
             / (3 * sum(NOT em_casa)), 1) AS aproveitamento_fora
FROM v_participacoes p JOIN clubes c ON c.id = p.clube_id
GROUP BY c.nome
HAVING temporadas >= 5
ORDER BY aproveitamento_casa - aproveitamento_fora DESC, clube;
