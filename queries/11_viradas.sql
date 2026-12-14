-- Viradas: clubes que mais venceram jogos em que perdiam no intervalo.
-- Só jogos com placar do intervalo (fonte = 'openfootball').
SELECT c.nome AS clube, count(*) AS viradas
FROM v_participacoes p JOIN clubes c ON c.id = p.clube_id
WHERE gols_pro_1t < gols_contra_1t AND gols_pro > gols_contra
GROUP BY c.nome
ORDER BY viradas DESC, clube
LIMIT 10;
