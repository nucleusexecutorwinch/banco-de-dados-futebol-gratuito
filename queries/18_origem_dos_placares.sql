-- De onde vem cada placar. Jogos com fonte = 'cbf' têm o link da súmula oficial.
-- Para usar só dados em domínio público (CC0), filtre fonte = 'openfootball'.
SELECT temporada, fonte, count(*) AS jogos,
       min(rodada) AS primeira_rodada, max(rodada) AS ultima_rodada,
       count(sumula) AS com_sumula
FROM jogos
GROUP BY temporada, fonte
HAVING temporada = 2026 OR fonte = 'cbf'
ORDER BY temporada, fonte;
