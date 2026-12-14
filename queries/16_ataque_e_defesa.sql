-- Melhor ataque e melhor defesa de cada temporada.
SELECT temporada,
       (SELECT clube || ' (' || gols_pro || ')' FROM v_classificacao v2
        WHERE v2.temporada = v.temporada ORDER BY gols_pro DESC, posicao LIMIT 1) AS melhor_ataque,
       (SELECT clube || ' (' || gols_contra || ')' FROM v_classificacao v2
        WHERE v2.temporada = v.temporada ORDER BY gols_contra, posicao LIMIT 1) AS melhor_defesa
FROM (SELECT DISTINCT temporada FROM jogos) v
ORDER BY temporada;
