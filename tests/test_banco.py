"""Testes do futebol.db. Rodar na raiz do repositório: python3 -m unittest -v"""
import sqlite3
import unittest
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DB = RAIZ / "futebol.db"
ANOS = range(2018, 2027)


class Banco(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.con = sqlite3.connect(f"file:{DB}?mode=ro", uri=True)

    @classmethod
    def tearDownClass(cls):
        cls.con.close()

    def um(self, sql, *args):
        return self.con.execute(sql, args).fetchone()

    def test_integridade(self):
        self.assertEqual(self.um("PRAGMA integrity_check")[0], "ok")
        self.assertEqual(self.con.execute("PRAGMA foreign_key_check").fetchall(), [])

    def test_totais(self):
        self.assertEqual(self.um("SELECT count(*), sum(gols_mandante + gols_visitante) FROM jogos"), (3420, 8239))
        self.assertEqual(self.um("SELECT count(*) FROM clubes"), (32,))

    def test_cada_temporada_completa(self):
        for ano in ANOS:
            with self.subTest(ano=ano):
                jogos, rodadas, clubes = self.um(
                    "SELECT count(*), count(DISTINCT rodada), count(DISTINCT mandante_id) FROM jogos WHERE temporada = ?", ano)
                self.assertEqual((jogos, rodadas, clubes), (380, 38, 20))
                self.assertEqual(self.con.execute(
                    "SELECT count(*) FROM jogos WHERE temporada = ? GROUP BY rodada HAVING count(*) <> 10", (ano,)).fetchall(), [])

    def test_resultado_bate_com_placar(self):
        self.assertEqual(self.um("""SELECT count(*) FROM jogos WHERE resultado <> CASE
            WHEN gols_mandante > gols_visitante THEN 'M'
            WHEN gols_mandante = gols_visitante THEN 'E' ELSE 'V' END"""), (0,))

    def test_fonte_e_sumula(self):
        self.assertEqual(self.con.execute(
            "SELECT fonte, count(*), count(sumula), count(gols_mandante_1t) FROM jogos GROUP BY fonte ORDER BY fonte").fetchall(),
            [("cbf", 103, 103, 0), ("openfootball", 3317, 0, 3317)])
        self.assertEqual(self.um("SELECT count(*) FROM jogos WHERE fonte = 'cbf' AND temporada <> 2026"), (0,))
        self.assertEqual(self.um("SELECT count(*) FROM jogos WHERE sumula NOT LIKE 'https://conteudo.cbf.com.br/sumulas/2026/%'"), (0,))

    def test_classificacao_confere_com_cbf(self):
        """Números de cada clube iguais aos da CBF; posição igual, salvo empate em tudo que a base tem."""
        for ano in (2025, 2026):
            calc = {r[0]: r[1:] for r in self.con.execute(
                "SELECT clube, posicao, pontos, jogos, vitorias, empates, derrotas, gols_pro, gols_contra"
                " FROM v_classificacao WHERE temporada = ?", (ano,))}
            cbf = {r[0]: r[1:] for r in self.con.execute(
                "SELECT c.nome, posicao, pontos, jogos, vitorias, empates, derrotas, gols_pro, gols_contra"
                " FROM classificacao_cbf JOIN clubes c ON c.id = clube_id WHERE temporada = ?", (ano,))}
            self.assertEqual(len(cbf), 20)
            for clube, linha in cbf.items():
                with self.subTest(ano=ano, clube=clube):
                    self.assertEqual(calc[clube][1:], linha[1:])
                    if calc[clube][0] != linha[0]:
                        empatados = [c for c, l in calc.items() if l[1:] == calc[clube][1:]]
                        self.assertGreater(len(empatados), 1, "posição diferente sem empate total")

    def test_indices_usados(self):
        planos = {
            "SELECT * FROM jogos WHERE temporada = 2026 AND rodada = 38": "idx_jogos_temporada_rodada",
            "SELECT * FROM jogos WHERE mandante_id = 1 AND temporada = 2026": "idx_jogos_mandante",
            "SELECT * FROM jogos WHERE visitante_id = 1": "idx_jogos_visitante",
            "SELECT * FROM jogos WHERE data BETWEEN '2026-11-01' AND '2026-11-30'": "idx_jogos_data",
        }
        for sql, indice in planos.items():
            with self.subTest(sql=sql):
                plano = " ".join(r[-1] for r in self.con.execute("EXPLAIN QUERY PLAN " + sql))
                self.assertIn(indice, plano)

    def test_consultas_rodam(self):
        arquivos = sorted((RAIZ / "queries").glob("*.sql"))
        self.assertEqual(len(arquivos), 20)
        for arq in arquivos:
            with self.subTest(consulta=arq.name):
                linhas = self.con.execute(arq.read_text(encoding="utf-8")).fetchall()
                self.assertTrue(linhas)

    def test_valores_das_consultas(self):
        def rodar(nome):
            return self.con.execute((RAIZ / "queries" / nome).read_text(encoding="utf-8")).fetchall()
        campeoes = {r[0]: r[1] for r in rodar("02_campeoes.sql")}
        self.assertEqual(campeoes[2024], "Botafogo")
        self.assertEqual(campeoes[2026], "Flamengo")
        self.assertEqual(rodar("04_gols_por_temporada.sql")[-1], (2026, 380, 1011, 2.66))
        self.assertEqual(rodar("08_placares_mais_comuns.sql")[0], ("1x0", 467, 13.7))
        self.assertEqual(rodar("18_origem_dos_placares.sql"),
                         [(2026, "cbf", 103, 21, 38, 103), (2026, "openfootball", 277, 1, 28, 0)])


if __name__ == "__main__":
    unittest.main()
