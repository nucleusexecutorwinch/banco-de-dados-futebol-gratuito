-- As 10 maiores diferenças de gols. Empate na diferença: mais gols do vencedor primeiro.
SELECT temporada, rodada, data, mandante, gols_mandante || 'x' || gols_visitante AS placar, visitante
FROM v_jogos
ORDER BY abs(gols_mandante - gols_visitante) DESC, max(gols_mandante, gols_visitante) DESC, data
LIMIT 10;
