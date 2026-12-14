# Banco de dados futebol gratuito em SQLite

`futebol.db` é um banco de dados de futebol gratuito com os 3.420 jogos da Série A do Brasileirão de 2018 a 2026, pronto para abrir e consultar em SQL. Vem com esquema comentado, índices, views de classificação e 20 consultas prontas, num arquivo de menos de 500 KB que não precisa de servidor.

![Banco de dados futebol gratuito: cilindro de banco de dados amarelo ao lado de uma árvore de índice e linhas de tabela](assets/banner.webp)

Os placares vêm da [base de dados futebol CSV](https://github.com/nucleusexecutorwinch/base-de-dados-futebol-csv), que reúne o openfootball (domínio público) e, para o fim de 2026, as súmulas da CBF. Aqui os mesmos jogos viram tabelas relacionadas, com chaves, restrições e consultas que respondem perguntas sobre nove temporadas em uma linha de comando.

## Esquema das tabelas

O esquema completo está em [`schema.sql`](schema.sql). São quatro tabelas e três views:

| Objeto | Linhas | Para que serve |
|---|---|---|
| `clubes` | 32 | Um clube por linha, com o nome curto (`Flamengo`, `Bragantino`) e a UF |
| `clube_apelidos` | 56 | Liga `CR Flamengo`, `Flamengo RJ` e outras variantes ao clube certo |
| `jogos` | 3.420 | Um jogo por linha: temporada, rodada, data, hora, mandante, visitante, placar final e do intervalo, resultado, fonte e súmula |
| `classificacao_cbf` | 40 | Tabela final publicada pela CBF para 2025 e 2026, usada nos testes |
| `metadados` | 6 | Origem, commit dos CSVs e licenças |
| `v_jogos` | 3.420 | `jogos` com o nome dos clubes no lugar dos ids |
| `v_participacoes` | 6.840 | Cada jogo do ponto de vista de cada clube: gols pró, gols contra, em casa ou fora |
| `v_classificacao` | 180 | Classificação de cada temporada calculada a partir dos jogos |

A tabela `jogos` tem restrições que impedem erro de digitação passar em silêncio. `resultado` só aceita `M`, `E` ou `V`, o placar do intervalo não pode passar do final, um clube não joga contra si mesmo e o mesmo confronto não se repete com o mesmo mandante na mesma temporada. A coluna `fonte` diz de onde veio o placar (`openfootball` ou `cbf`), e `sumula` guarda o link da súmula oficial exatamente nos jogos com `fonte = 'cbf'`, regra que também está no `CHECK` da tabela.

Os quatro índices cobrem os filtros mais comuns:

| Índice | Colunas | Consulta típica |
|---|---|---|
| `idx_jogos_temporada_rodada` | `temporada, rodada` | jogos da rodada 38 de 2026 |
| `idx_jogos_mandante` | `mandante_id, temporada` | jogos do Palmeiras em casa num ano |
| `idx_jogos_visitante` | `visitante_id, temporada` | jogos de um clube fora de casa |
| `idx_jogos_data` | `data` | tudo o que aconteceu em novembro |

Datas estão no formato ISO (`2026-11-23`), então `BETWEEN`, `strftime` e ordenação funcionam sem conversão. A temporada de 2020 terminou em fevereiro de 2021, por isso jogos com data de 2021 aparecem com `temporada = 2020`.

A view `v_classificacao` ordena por pontos, vitórias, saldo e gols pró. Em 2025 e 2026 ela reproduz os números da CBF clube a clube. A única troca de posição é em 2026, entre Grêmio e Mirassol, empatados em pontos, vitórias, saldo e gols, e com uma vitória em casa para cada um no confronto direto. A CBF pôs o Mirassol em 15º por um critério que não está nos placares, e a view, sem esse dado, desempata pelo nome.

## Baixar o .db

O arquivo `futebol.db` está na raiz do repositório. Baixe direto ou clone:

```bash
curl -LO https://github.com/nucleusexecutorwinch/banco-de-dados-futebol-gratuito/raw/main/futebol.db
sqlite3 futebol.db "SELECT clube, pontos FROM v_classificacao WHERE temporada = 2026 AND posicao <= 3;"
```

```text
Flamengo|82
Palmeiras|75
Cruzeiro|72
```

As views usam funções de janela, que existem a partir do SQLite 3.25. O Python 3 já traz o SQLite embutido, então nada precisa ser instalado:

```python
import sqlite3
import pandas as pd

con = sqlite3.connect("futebol.db")
tabela = pd.read_sql("SELECT * FROM v_classificacao WHERE temporada = 2025", con)
```

Para olhar as tabelas sem escrever código, programas como DB Browser for SQLite e DBeaver abrem o arquivo e mostram o esquema.

## 20 consultas SQL prontas

Cada arquivo de [`queries/`](queries) responde uma pergunta e tem um comentário no topo. Para rodar uma no terminal, `sqlite3 futebol.db < queries/02_campeoes.sql`. O script `scripts/consultas.py` roda todas e imprime o resultado em tabela.

| Arquivo | Pergunta |
|---|---|
| `01_classificacao.sql` | Classificação final de uma temporada |
| `02_campeoes.sql` | Campeão de cada ano e vantagem sobre o vice |
| `03_rebaixados.sql` | Os quatro últimos de cada temporada |
| `04_gols_por_temporada.sql` | Total e média de gols por ano |
| `05_mando_de_campo.sql` | Vitórias do mandante, empates e vitórias do visitante |
| `06_maiores_goleadas.sql` | As 10 maiores diferenças de gols |
| `07_jogos_com_mais_gols.sql` | Jogos com 7 gols ou mais |
| `08_placares_mais_comuns.sql` | Placares mais frequentes |
| `09_casa_e_fora.sql` | Aproveitamento em casa e fora por clube |
| `10_confronto_direto.sql` | Retrospecto entre dois clubes |
| `11_viradas.sql` | Quem mais venceu jogos em que perdia no intervalo |
| `12_gols_por_tempo.sql` | Gols no primeiro e no segundo tempo |
| `13_maior_invencibilidade.sql` | Maiores sequências sem derrota |
| `14_lider_rodada_a_rodada.sql` | Líder de 2026 ao fim de cada rodada |
| `15_temporadas_na_serie_a.sql` | Clubes por temporadas disputadas |
| `16_ataque_e_defesa.sql` | Melhor ataque e melhor defesa de cada ano |
| `17_dia_da_semana.sql` | Jogos e gols por dia da semana |
| `18_origem_dos_placares.sql` | Quantos placares vêm do openfootball e quantos da CBF |
| `19_empates_sem_gols.sql` | Empates em 0x0 por temporada |
| `20_turno_e_returno.sql` | Pontos no turno e no returno de 2026 |

A consulta 02 lê a view de classificação e compara o primeiro com o segundo colocado:

```sql
SELECT temporada, clube AS campeao, pontos,
       pontos - (SELECT pontos FROM v_classificacao v2
                 WHERE v2.temporada = v.temporada AND v2.posicao = 2) AS vantagem
FROM v_classificacao v
WHERE posicao = 1
ORDER BY temporada;
```

```text
temporada  campeao      pontos  vantagem
---------  -----------  ------  --------
2018       Palmeiras    80      8
2019       Flamengo     90      16
2020       Flamengo     71      1
2021       Atlético-MG  84      13
2022       Palmeiras    81      8
2023       Palmeiras    70      2
2024       Botafogo     79      6
2025       Flamengo     79      3
2026       Flamengo     82      7
```

A consulta 13 usa a técnica gaps-and-islands. Uma soma acumulada de derrotas separa a temporada de cada clube em blocos, e o maior bloco sem derrota é a sequência invicta:

```sql
WITH seq AS (
    SELECT temporada, clube_id, data, gols_pro < gols_contra AS derrota,
           sum(gols_pro < gols_contra) OVER (PARTITION BY temporada, clube_id ORDER BY data, jogo_id) AS bloco
    FROM v_participacoes
)
SELECT s.temporada, c.nome AS clube, count(*) AS jogos_sem_perder,
       min(s.data) AS inicio, max(s.data) AS fim
FROM seq s JOIN clubes c ON c.id = s.clube_id
WHERE NOT s.derrota
GROUP BY s.temporada, s.clube_id, s.bloco
ORDER BY jogos_sem_perder DESC, s.temporada
LIMIT 10;
```

```text
temporada  clube          jogos_sem_perder  inicio      fim
---------  -------------  ----------------  ----------  ----------
2019       Flamengo       24                2019-08-10  2019-12-05
2018       Palmeiras      23                2018-07-29  2018-12-02
2022       Palmeiras      22                2022-07-10  2022-11-09
2021       Atlético-MG    18                2021-07-01  2021-10-13
2020       São Paulo      17                2020-09-06  2020-12-09
```

A sequência conta só jogos da Série A dentro da mesma temporada. A do Palmeiras de 2018 vai até a última rodada, então o clube terminou aquele campeonato invicto desde julho.

A consulta 14 soma os pontos rodada a rodada com `sum() OVER`. Em 2026 o Palmeiras liderou da rodada 8 à 22, e o Flamengo assumiu a ponta na 26 para não sair mais. Jogos adiados contam na rodada original da tabela, então a liderança em uma rodada pode não ser a mesma que se via no dia.

A consulta 18 mostra a divisão por fonte em 2026:

```text
temporada  fonte         jogos  primeira_rodada  ultima_rodada  com_sumula
---------  ------------  -----  ---------------  -------------  ----------
2026       cbf           103    21               38             103
2026       openfootball  277    1                28             0
```

Para ver as chances de título e de Z4 da próxima temporada a partir de dados como estes, o [simulador do Brasileirão 2027](https://nucleusexecutorwinch.github.io/api-futebol-gratis/simulador-brasileirao/?utm_source=github&utm_medium=readme&utm_campaign=nucleusexecutorwinch) faz a conta rodada a rodada. Quem prefere receber jogos e tabela em JSON, sem baixar arquivo, encontra isso na [API de futebol grátis do Brasileirão](https://nucleusexecutorwinch.github.io/api-futebol-gratis/api-futebol/?utm_source=github&utm_medium=readme&utm_campaign=nucleusexecutorwinch).

## Como regenerar

O script `scripts/construir.py` baixa os CSVs de um commit fixado da base CSV, aplica o `schema.sql` e grava o `futebol.db`. Usa só a biblioteca padrão do Python 3.9+:

```bash
python3 scripts/construir.py
```

```text
2018: 380 jogos (380 openfootball, 0 cbf)
...
2025: 380 jogos (380 openfootball, 0 cbf)
2026: 380 jogos (277 openfootball, 103 cbf)
-> futebol.db: 3420 jogos, 8239 gols, 484 KB
```

O banco é montado num arquivo temporário e só substitui o `futebol.db` no fim, depois de conferir as chaves estrangeiras. Se faltar um arquivo na origem ou aparecer um clube fora de `clubes.csv`, o script para e o banco antigo fica como estava. Opções úteis:

| Comando | O que faz |
|---|---|
| `python3 scripts/construir.py --ref main` | Usa a versão mais nova da base CSV em vez do commit fixado |
| `python3 scripts/construir.py --ref main --ate 2027` | Inclui 2027 quando o arquivo da temporada existir na base CSV |
| `python3 scripts/construir.py --csv ../base-de-dados-futebol-csv` | Lê de um clone local, sem internet |

Os testes conferem o banco sem internet:

```bash
python3 -m unittest -v
```

São 9 testes. Eles checam a integridade do arquivo e das chaves estrangeiras, os totais de 3.420 jogos e 8.239 gols, 380 jogos, 38 rodadas e 20 clubes por temporada, o resultado contra o placar, os 103 placares da CBF com súmula, a classificação calculada contra a tabela da CBF de 2025 e 2026, o uso dos índices pelo `EXPLAIN QUERY PLAN` e as 20 consultas.

## Fonte e licença

Os dados vêm de [nucleusexecutorwinch/base-de-dados-futebol-csv](https://github.com/nucleusexecutorwinch/base-de-dados-futebol-csv), commit `cf9b674`, registrado na tabela `metadados`. Lá estão os detalhes de como cada temporada foi montada.

- Os 3.317 jogos com `fonte = 'openfootball'` vêm do [openfootball/south-america](https://github.com/openfootball/south-america), em domínio público (CC0-1.0).
- Os 103 jogos de 2026 com `fonte = 'cbf'` (rodadas 29 a 38 e três jogos adiados da rodada 21) e a tabela `classificacao_cbf` vêm do site da CBF, cada jogo com o link da súmula. A CBF não declara licença para esses dados. Para um uso que só aceite domínio público, filtre `WHERE fonte = 'openfootball'`.
- O código (`schema.sql`, `scripts/`, `queries/`, `tests/`) está sob a licença MIT, no arquivo `LICENSE`.

## FAQ

### Existe banco de dados de futebol gratuito em SQL?

Este é um. O `futebol.db` traz a Série A de 2018 a 2026 em SQLite, com 32 clubes e 3.420 jogos, e abre em qualquer programa que leia SQLite, inclusive o Python sem instalar nada.

### Posso usar o banco em um projeto comercial?

Os jogos do openfootball estão em domínio público e o código é MIT. Os 103 placares de 2026 tirados das súmulas da CBF não têm licença declarada. Se isso importa no seu caso, filtre `fonte = 'openfootball'` ou remova as linhas da CBF com um `DELETE`.

### O banco tem escanteios, cartões e escalações?

Não. Cada jogo tem data, horário, placar final e placar do intervalo. O placar do intervalo existe nos 3.317 jogos do openfootball e falta nos 103 jogos vindos da CBF.

### Dá para usar o esquema em PostgreSQL ou MySQL?

As tabelas e os índices passam com poucas mudanças. Os `CHECK` com `GLOB` e as consultas com `strftime` são do SQLite e precisam das funções equivalentes do outro banco. As funções de janela das views existem no PostgreSQL e no MySQL a partir da versão 8.

### Quando entra o Brasileirão 2027?

Quando a base CSV publicar a temporada. Depois disso, `python3 scripts/construir.py --ref main --ate 2027` gera o banco novo e os testes de totais passam a precisar dos números de 2027.

---

Atualizado em 14 de dezembro de 2026, com a Série A 2026 encerrada.
