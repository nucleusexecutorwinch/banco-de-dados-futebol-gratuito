-- Retrospecto de um confronto (troque os dois nomes). Nomes exatos estão na tabela clubes.
WITH par AS (SELECT 'Flamengo' AS a, 'Palmeiras' AS b)
SELECT count(*) AS jogos,
       sum(CASE WHEN (mandante = a AND resultado = 'M') OR (visitante = a AND resultado = 'V') THEN 1 ELSE 0 END) AS vitorias_a,
       sum(resultado = 'E') AS empates,
       sum(CASE WHEN (mandante = b AND resultado = 'M') OR (visitante = b AND resultado = 'V') THEN 1 ELSE 0 END) AS vitorias_b,
       sum(CASE WHEN mandante = a THEN gols_mandante ELSE gols_visitante END) AS gols_a,
       sum(CASE WHEN mandante = b THEN gols_mandante ELSE gols_visitante END) AS gols_b
FROM v_jogos, par
WHERE (mandante = a AND visitante = b) OR (mandante = b AND visitante = a);
