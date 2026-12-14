"""Roda as consultas de queries/ no futebol.db e imprime o resultado em tabela.

Uso:
    python3 scripts/consultas.py            # todas
    python3 scripts/consultas.py 02 13      # só as que começam com esses números
    python3 scripts/consultas.py --linhas 5 # corta cada resultado em 5 linhas
"""
import argparse
import sqlite3
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent


def tabela(cabecalho, linhas):
    texto = [[("" if v is None else str(v)) for v in l] for l in [cabecalho, *linhas]]
    larg = [max(len(l[i]) for l in texto) for i in range(len(cabecalho))]
    saida = []
    for n, l in enumerate(texto):
        saida.append("  ".join(v.ljust(larg[i]) for i, v in enumerate(l)).rstrip())
        if n == 0:
            saida.append("  ".join("-" * w for w in larg))
    return "\n".join(saida)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("numeros", nargs="*")
    p.add_argument("--linhas", type=int, default=0, help="máximo de linhas por consulta (0 = todas)")
    p.add_argument("--db", default=str(RAIZ / "futebol.db"))
    a = p.parse_args()
    con = sqlite3.connect(f"file:{a.db}?mode=ro", uri=True)
    for arq in sorted((RAIZ / "queries").glob("*.sql")):
        if a.numeros and not any(arq.name.startswith(n) for n in a.numeros):
            continue
        cur = con.execute(arq.read_text(encoding="utf-8"))
        linhas = cur.fetchall()
        mostrar = linhas[: a.linhas] if a.linhas else linhas
        print(f"== {arq.name} ({len(linhas)} linhas)")
        print(tabela([d[0] for d in cur.description], mostrar))
        if len(mostrar) < len(linhas):
            print(f"... mais {len(linhas) - len(mostrar)} linhas")
        print()


if __name__ == "__main__":
    main()
