-- Jogos com 7 gols ou mais.
SELECT temporada, data, mandante, gols_mandante || 'x' || gols_visitante AS placar, visitante,
       gols_mandante + gols_visitante AS gols
FROM v_jogos
WHERE gols_mandante + gols_visitante >= 7
ORDER BY gols DESC, data;
