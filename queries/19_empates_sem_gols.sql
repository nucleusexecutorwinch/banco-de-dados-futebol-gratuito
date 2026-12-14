-- Empates em 0x0 por temporada e a porcentagem sobre o total de jogos.
SELECT temporada,
       sum(gols_mandante = 0 AND gols_visitante = 0) AS zero_a_zero,
       round(100.0 * avg(gols_mandante = 0 AND gols_visitante = 0), 1) AS pct
FROM jogos
GROUP BY temporada
ORDER BY temporada;
