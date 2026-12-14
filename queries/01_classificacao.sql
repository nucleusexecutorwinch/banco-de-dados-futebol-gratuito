-- Classificação final de uma temporada (troque 2026 pelo ano desejado).
-- Critérios da view: pontos, vitórias, saldo, gols pró.
SELECT posicao, clube, pontos, jogos, vitorias, empates, derrotas, gols_pro, gols_contra, saldo
FROM v_classificacao
WHERE temporada = 2026
ORDER BY posicao;
