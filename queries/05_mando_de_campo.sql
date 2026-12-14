-- Fator casa: porcentagem de vitórias do mandante, empates e vitórias do visitante.
SELECT temporada,
       round(100.0 * avg(resultado = 'M'), 1) AS mandante_pct,
       round(100.0 * avg(resultado = 'E'), 1) AS empate_pct,
       round(100.0 * avg(resultado = 'V'), 1) AS visitante_pct
FROM jogos
GROUP BY temporada
ORDER BY temporada;
