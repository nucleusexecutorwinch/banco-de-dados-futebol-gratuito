-- Divisão dos gols entre primeiro e segundo tempo, por temporada.
SELECT temporada, count(*) AS jogos_com_intervalo,
       sum(gols_mandante_1t + gols_visitante_1t) AS gols_1t,
       sum(gols_mandante + gols_visitante - gols_mandante_1t - gols_visitante_1t) AS gols_2t,
       round(100.0 * sum(gols_mandante + gols_visitante - gols_mandante_1t - gols_visitante_1t)
             / sum(gols_mandante + gols_visitante), 1) AS pct_2t
FROM jogos
WHERE gols_mandante_1t IS NOT NULL
GROUP BY temporada
ORDER BY temporada;
