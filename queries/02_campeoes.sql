-- Campeão de cada temporada, com pontos e vantagem sobre o vice.
SELECT temporada, clube AS campeao, pontos,
       pontos - (SELECT pontos FROM v_classificacao v2
                 WHERE v2.temporada = v.temporada AND v2.posicao = 2) AS vantagem
FROM v_classificacao v
WHERE posicao = 1
ORDER BY temporada;
