#!/usr/bin/env python3
"""Duas instâncias da Godot no mesmo computador, com 100 ms de ida e volta (ADR 0002).

  two_players.py              uma descida de cada modo na ladeira curta de teste, e a
                              queda do convidado nos dois modos (CI)
  two_players.py cinco        cinco descidas seguidas de cada modo, na rua de casa
  two_players.py cinco curta  cinco de cada modo, na ladeira curta

Aprova quando a correção do próprio carrinho não passa de 0,5 m fora de batida e
tombo, e a ordem de chegada é a mesma nos dois computadores. Só encerra processos
que ele mesmo criou.
"""

import csv
import os
import re
import socket
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROXY = os.path.join(ROOT, "tests", "e2e", "udp_proxy.py")
CURTA = "res://tests/fixtures/ladeiras/curta.tres"
DELAY_MS = 50  # por sentido
LIMITE_CORRECAO_M = 0.5
# Passos antes e depois de um tombo, volta ou batida que não contam (1 s).
MARGEM = 60
ERROS = re.compile(r"(SCRIPT ERROR|ERROR:|\[ERR\])")
STARTED = []


def porta_livre():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
        probe.bind(("127.0.0.1", 0))
        return probe.getsockname()[1]


def iniciar(*comando, log):
    processo = subprocess.Popen(comando, stdout=log, stderr=subprocess.STDOUT, cwd=ROOT)
    STARTED.append(processo)
    return processo


def jogo(log, *argumentos):
    comando = ("godot", "--headless", "--path", ROOT, "--quit-after", "40000")
    return iniciar(*comando, "--", "--piloto", "--ruido=1", "--sair-ao-chegar", *argumentos, log=log)


def esperar(caminho, texto, segundos):
    fim = time.monotonic() + segundos
    while time.monotonic() < fim:
        if os.path.exists(caminho) and texto in open(caminho, encoding="utf-8").read():
            return True
        time.sleep(0.2)
    return False


def ler(caminho):
    linhas = {}
    with open(caminho, newline="", encoding="utf-8") as arquivo:
        for linha in csv.DictReader(arquivo):
            linhas[(int(linha["tick"]), int(linha["carrinho"]))] = linha
    return linhas


def proibidos(host):
    """Ticks perto de tombo, volta ou batida, decididos por quem hospeda."""
    ruins = set()
    anterior = {}
    for (tick, carrinho), linha in sorted(host.items()):
        tombos = int(linha["tombos"])
        if (
            int(linha["estado"]) != 0
            or int(linha["batidas"]) > 0
            or anterior.get(carrinho, tombos) != tombos
        ):
            ruins.update(range(tick - MARGEM, tick + MARGEM + 1))
        anterior[carrinho] = tombos
    return ruins


def maior_correcao(host, convidado, carrinho):
    ruins = proibidos(host)
    maior, ticks = 0.0, 0
    for (tick, indice), linha in convidado.items():
        if indice != carrinho or tick in ruins or (tick, indice) not in host:
            continue
        final = host[(tick, indice)]
        dx = float(linha["previsto_distancia"]) - float(final["final_distancia"])
        dy = float(linha["previsto_desvio"]) - float(final["final_desvio"])
        maior = max(maior, (dx * dx + dy * dy) ** 0.5)
        ticks += 1
    return maior, ticks


def chegada(caminho):
    achado = re.search(r"CHEGADA ordem (.*) tempos (.*) batidas (\d+)", open(caminho).read())
    return achado.groups() if achado else None


def descida(pasta, numero, modo_nome, ladeira):
    junto = modo_nome == "junto"
    porta_host, porta_proxy = porta_livre(), porta_livre()
    nomes = {k: os.path.join(pasta, f"{numero}-{k}") for k in ("proxy", "host", "convidado")}
    logs = {k: open(v + ".log", "w") for k, v in nomes.items()}
    proxy = iniciar(
        sys.executable, "-u", PROXY, "--port", str(porta_proxy),
        "--target", f"127.0.0.1:{porta_host}", "--delay-ms", str(DELAY_MS), log=logs["proxy"],
    )  # fmt: skip
    if not esperar(nomes["proxy"] + ".log", "proxy em", 10):
        raise SystemExit("FALHOU: o proxy não abriu")
    modo = {"junto": ["--junto"], "colado": ["--colado"]}.get(modo_nome, [])
    comum = [f"--ladeira={ladeira}", *modo]
    host = jogo(
        logs["host"], "--host", f"--porta={porta_host}", "--jogadores=2",
        f"--registro={nomes['host']}.csv", *comum,
    )  # fmt: skip
    if not esperar(nomes["host"] + ".log", "SALA host OK", 30):
        raise SystemExit("FALHOU: o host não abriu a sala")
    convidado = jogo(
        logs["convidado"], "--entrar=127.0.0.1", f"--porta={porta_proxy}",
        f"--registro={nomes['convidado']}.csv", *comum,
    )  # fmt: skip
    for processo in (host, convidado):
        processo.wait(timeout=600)
    proxy.terminate()
    proxy.wait()
    for log in logs.values():
        log.close()
    problemas = []
    for k in ("host", "convidado"):
        for linha in open(nomes[k] + ".log", encoding="utf-8"):
            if ERROS.search(linha):
                problemas.append(f"{k}: {linha.strip()}")
    a, b = chegada(nomes["host"] + ".log"), chegada(nomes["convidado"] + ".log")
    if a is None or b is None:
        problemas.append("alguém não chegou")
    elif a[0] != b[0]:
        problemas.append(f"ordem diferente: host {a[0]}, convidado {b[0]}")
    host_csv, convidado_csv = ler(nomes["host"] + ".csv"), ler(nomes["convidado"] + ".csv")
    carrinho = 0 if junto else 1
    maior, ticks = maior_correcao(host_csv, convidado_csv, carrinho)
    if modo_nome == "colado" and (not a or a[2] == "0"):
        problemas.append("os carrinhos não se bateram")
    if ticks < 600:
        problemas.append(f"só {ticks} passos comparáveis")
    if maior > LIMITE_CORRECAO_M:
        problemas.append(f"correção de {maior:.3f} m")
    nome = {"junto": "todos no mesmo", "colado": "cada um no seu, se batendo"}.get(
        modo_nome, "cada um no seu"
    )
    resumo = a[0] if a else "?"
    tempos = a[1] if a else "?"
    print(
        f"descida {numero} ({nome}): ordem {resumo}, tempos {tempos}, batidas {a[2] if a else '?'},"
        f" maior correção {maior:.3f} m em {ticks} passos"
    )
    for problema in problemas:
        print(f"  FALHOU: {problema}")
    return not problemas


def queda(pasta, numero, junto, ladeira):
    """O convidado cai no meio: a descida de quem hospeda segue até a chegada."""
    porta = porta_livre()
    nomes = {k: os.path.join(pasta, f"{numero}-{k}") for k in ("host", "convidado")}
    logs = {k: open(v + ".log", "w") for k, v in nomes.items()}
    comum = [f"--ladeira={ladeira}", *(["--junto"] if junto else [])]
    host = jogo(logs["host"], "--host", f"--porta={porta}", "--jogadores=2", *comum)
    if not esperar(nomes["host"] + ".log", "SALA host OK", 30):
        raise SystemExit("FALHOU: o host não abriu a sala")
    convidado = jogo(logs["convidado"], "--entrar=127.0.0.1", f"--porta={porta}", *comum)
    problemas = []
    if not esperar(nomes["convidado"] + ".log", "LARGADA", 60):
        problemas.append("a descida não começou")
    time.sleep(10)
    convidado.kill()
    convidado.wait()
    host.wait(timeout=600)
    for log in logs.values():
        log.close()
    texto = open(nomes["host"] + ".log", encoding="utf-8").read()
    if "SAIU" not in texto:
        problemas.append("o host não notou a queda")
    if "CHEGADA" not in texto:
        problemas.append("a descida do host não terminou")
    for linha in texto.splitlines():
        if ERROS.search(linha):
            problemas.append(f"host: {linha.strip()}")
    nome = "todos no mesmo" if junto else "cada um no seu"
    print(f"descida {numero} ({nome}, o convidado cai): {'segue' if not problemas else 'parou'}")
    for problema in problemas:
        print(f"  FALHOU: {problema}")
    return not problemas


def main():
    argumentos = sys.argv[1:]
    cinco = "cinco" in argumentos
    vezes = 5 if cinco else 1
    ladeira = CURTA if (not cinco or "curta" in argumentos) else "rua_de_casa"
    pasta = tempfile.mkdtemp(prefix="e2e-ferias-")
    print(f"registros em {pasta}")
    ok = True
    numero = 0
    try:
        for modo in ("cada", "colado", "junto"):
            for _ in range(vezes):
                numero += 1
                ok = descida(pasta, numero, modo, ladeira) and ok
        for junto in (False, True):
            numero += 1
            ok = queda(pasta, numero, junto, CURTA) and ok
    finally:
        for processo in STARTED:
            if processo.poll() is None:
                processo.kill()
    print("APROVADO" if ok else "REPROVADO")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
