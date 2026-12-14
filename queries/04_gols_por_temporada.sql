-- Gols e média de gols por jogo em cada temporada.
SELECT temporada, count(*) AS jogos,
       sum(gols_mandante + gols_visitante) AS gols,
       round(avg(gols_mandante + gols_visitante), 2) AS media_gols
FROM jogos
GROUP BY temporada
ORDER BY temporada;
