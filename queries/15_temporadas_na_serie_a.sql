-- Clubes por número de temporadas disputadas na base, com o melhor resultado.
SELECT clube, count(*) AS temporadas, min(posicao) AS melhor_posicao,
       sum(pontos) AS pontos_somados
FROM v_classificacao
GROUP BY clube
ORDER BY temporadas DESC, pontos_somados DESC;
