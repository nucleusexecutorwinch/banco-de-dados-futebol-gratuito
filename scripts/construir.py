"""Gera futebol.db a partir dos CSVs de nucleusexecutorwinch/base-de-dados-futebol-csv.

Uso:
    python3 scripts/construir.py                      # baixa os CSVs do commit fixado
    python3 scripts/construir.py --ref main           # baixa a versão mais nova
    python3 scripts/construir.py --csv ../base-de-dados-futebol-csv   # usa um clone local

Só biblioteca padrão do Python 3.9+.
"""
import argparse
import csv
import io
import sqlite3
import sys
import urllib.error
import urllib.request
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
REPO = "nucleusexecutorwinch/base-de-dados-futebol-csv"
REF_FIXADO = "cf9b674b58e6e58f18c90e27d03b732d0252a051"
ANOS = range(2018, 2027)
CLASSIFICACOES_CBF = (2025, 2026)


class Fonte:
    """Lê arquivos de um clone local ou de raw.githubusercontent.com."""

    def __init__(self, pasta=None, ref=REF_FIXADO):
        self.pasta = Path(pasta) if pasta else None
        self.ref = ref

    def ler(self, caminho):
        if self.pasta:
            texto = (self.pasta / caminho).read_text(encoding="utf-8")
        else:
            url = f"https://raw.githubusercontent.com/{REPO}/{self.ref}/{caminho}"
            try:
                with urllib.request.urlopen(url, timeout=30) as r:
                    texto = r.read().decode("utf-8")
            except urllib.error.HTTPError as e:
                if e.code == 404:
                    raise FileNotFoundError(url) from None
                raise
        return list(csv.DictReader(io.StringIO(texto)))


def inteiro(valor):
    return int(valor) if valor not in ("", None) else None


def construir(fonte, destino, anos=ANOS):
    temporario = destino.with_suffix(".db.tmp")
    temporario.unlink(missing_ok=True)
    try:
        return _construir(fonte, destino, anos, temporario)
    finally:
        temporario.unlink(missing_ok=True)


def _construir(fonte, destino, anos, temporario):
    con = sqlite3.connect(temporario)
    con.executescript((RAIZ / "schema.sql").read_text(encoding="utf-8"))

    ids = {}
    for i, linha in enumerate(sorted(fonte.ler("data/clubes.csv"), key=lambda l: l["clube"]), 1):
        ids[linha["clube"]] = i
        con.execute("INSERT INTO clubes VALUES (?, ?, ?)", (i, linha["clube"], linha["uf"]))
        for apelido in linha["nomes_openfootball"].split("|"):
            con.execute("INSERT INTO clube_apelidos VALUES (?, ?)", (apelido, i))

    resumo = []
    for ano in anos:
        linhas = fonte.ler(f"data/brasileirao_serie_a_{ano}.csv")
        linhas.sort(key=lambda l: (l["data"], l["hora"] or "99:99", l["mandante"]))
        for l in linhas:
            for lado in ("mandante", "visitante"):
                if l[lado] not in ids:
                    sys.exit(f"{ano}: clube {l[lado]!r} não está em data/clubes.csv")
            con.execute(
                "INSERT INTO jogos (temporada, rodada, data, hora, mandante_id, visitante_id,"
                " gols_mandante, gols_visitante, gols_mandante_1t, gols_visitante_1t,"
                " resultado, fonte, sumula) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)",
                (int(l["temporada"]), int(l["rodada"]), l["data"], l["hora"] or None,
                 ids[l["mandante"]], ids[l["visitante"]],
                 inteiro(l["gols_mandante"]), inteiro(l["gols_visitante"]),
                 inteiro(l["gols_mandante_1t"]), inteiro(l["gols_visitante_1t"]),
                 l["resultado"] or None, l["fonte"], l["sumula"] or None),
            )
        cbf = sum(l["fonte"] == "cbf" for l in linhas)
        resumo.append(f"{ano}: {len(linhas)} jogos ({len(linhas) - cbf} openfootball, {cbf} cbf)")

    for ano in CLASSIFICACOES_CBF:
        if ano not in anos:
            continue
        for l in fonte.ler(f"fontes/cbf_classificacao_final_{ano}.csv"):
            con.execute(
                "INSERT INTO classificacao_cbf VALUES (?,?,?,?,?,?,?,?,?,?)",
                (ano, int(l["posicao"]), ids[l["clube"]], int(l["pontos"]), int(l["jogos"]),
                 int(l["vitorias"]), int(l["empates"]), int(l["derrotas"]),
                 int(l["gols_pro"]), int(l["gols_contra"])),
            )

    con.executemany("INSERT INTO metadados VALUES (?, ?)", [
        ("origem", f"https://github.com/{REPO}"),
        ("commit_origem", "clone local" if fonte.pasta else fonte.ref),
        ("temporadas", f"{min(anos)}-{max(anos)}"),
        ("licenca_openfootball", "CC0-1.0 (jogos com fonte = 'openfootball')"),
        ("licenca_cbf", "sem licença declarada pela CBF (jogos com fonte = 'cbf' e tabela classificacao_cbf)"),
        ("licenca_codigo", "MIT"),
    ])
    con.commit()
    problemas = con.execute("PRAGMA foreign_key_check").fetchall()
    if problemas:
        sys.exit(f"chaves estrangeiras quebradas: {problemas[:5]}")
    con.execute("VACUUM")
    con.close()
    temporario.replace(destino)
    return resumo


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--csv", help="pasta de um clone local de base-de-dados-futebol-csv")
    p.add_argument("--ref", default=REF_FIXADO, help="commit, tag ou branch para baixar (padrão: commit fixado)")
    p.add_argument("--ate", type=int, default=max(ANOS), help="última temporada a incluir")
    p.add_argument("--saida", default=str(RAIZ / "futebol.db"))
    a = p.parse_args()
    destino = Path(a.saida)
    try:
        resumo = construir(Fonte(a.csv, a.ref), destino, range(min(ANOS), a.ate + 1))
    except FileNotFoundError as e:
        sys.exit(f"arquivo não encontrado na origem: {e}. Nada foi alterado.")
    print("\n".join(resumo))
    con = sqlite3.connect(destino)
    jogos, gols = con.execute("SELECT count(*), sum(gols_mandante + gols_visitante) FROM jogos").fetchone()
    print(f"-> {destino.name}: {jogos} jogos, {gols} gols, {destino.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
