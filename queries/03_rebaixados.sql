-- Os quatro últimos de cada temporada (zona de rebaixamento), em uma linha por ano.
SELECT temporada, group_concat(clube || ' (' || pontos || ')', ', ') AS ultimos_quatro
FROM (SELECT * FROM v_classificacao WHERE posicao >= 17 ORDER BY temporada, posicao)
GROUP BY temporada
ORDER BY temporada;
