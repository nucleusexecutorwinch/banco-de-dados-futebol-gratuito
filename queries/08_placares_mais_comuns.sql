-- Placares mais frequentes, do ponto de vista do mandante.
SELECT gols_mandante || 'x' || gols_visitante AS placar, count(*) AS jogos,
       round(100.0 * count(*) / (SELECT count(*) FROM jogos), 1) AS pct
FROM jogos
GROUP BY gols_mandante, gols_visitante
ORDER BY jogos DESC
LIMIT 10;
