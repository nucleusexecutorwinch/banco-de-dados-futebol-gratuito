-- Jogos e média de gols por dia da semana (strftime('%w'): 0 = domingo).
SELECT CASE strftime('%w', data)
         WHEN '0' THEN 'domingo' WHEN '1' THEN 'segunda' WHEN '2' THEN 'terça'
         WHEN '3' THEN 'quarta'  WHEN '4' THEN 'quinta'  WHEN '5' THEN 'sexta'
         ELSE 'sábado' END AS dia,
       count(*) AS jogos,
       round(avg(gols_mandante + gols_visitante), 2) AS media_gols
FROM jogos
GROUP BY strftime('%w', data)
ORDER BY strftime('%w', data);
