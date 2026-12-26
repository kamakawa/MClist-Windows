#!/usr/bin/env python3
"""
compare_cpu_gpu.py — confere se a GPU dá os mesmos resultados físicos que a CPU, e mede a velocidade das duas.

CPU e GPU usam geradores de números aleatórios diferentes, então as saídas nunca são idênticas: o que tem de
coincidir são as médias. Cada caso de tests/regression/inputs roda com várias sementes em cada uma, e cada coluna do
po.dat é comparada pela diferença das médias dividida pelo erro estatístico dela (t). Só usa a biblioteca padrão.

    python3 tests/compare_cpu_gpu.py CPU GPU               # física (programas mc_sim_cpu e mc_sim)
    python3 tests/compare_cpu_gpu.py CPU GPU --seeds 12    # mais sementes: erro estatístico menor
    python3 tests/compare_cpu_gpu.py CPU GPU --bench       # velocidade, em redes de 16^3 a 128^3
"""
import argparse
import math
import os
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
INPUTS = os.path.join(HERE, "regression", "inputs")


def run(program, text, folder):
    os.makedirs(folder)
    with open(os.path.join(folder, "input.txt"), "w") as f:
        f.write(text)
    start = time.perf_counter()
    p = subprocess.run([program, "input.txt"], cwd=folder, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    elapsed = time.perf_counter() - start
    if p.returncode != 0:
        sys.exit("%s terminou com código %d em %s:\n%s" % (program, p.returncode, folder,
                                                           p.stdout.decode(errors="replace")[-1500:]))
    return elapsed


def read_po(folder):
    with open(os.path.join(folder, "po.dat")) as f:
        rows = [line.split() for line in f if line.strip()]
    return rows[0], [[float(v) for v in row] for row in rows[1:]]


def physics(cpu, gpu, seeds, work):
    subprocess.run([sys.executable, os.path.join(HERE, "regression", "make_cylinder.py"), "23", "24", work], check=True)
    all_t = []
    print("%-26s %-8s %7s %12s %12s %10s" % ("caso", "coluna", "pontos", "maior dif.", "erro (1 dp)", "maior |t|"))
    for name in sorted(os.listdir(INPUTS)):
        case = name[:-4]
        with open(os.path.join(INPUTS, name)) as f:
            text = f.read()
        text = re.sub(r"(?m)^((?:boundary|ic)_file\s+).*/", r"\1../../../", text)
        results = {}
        for device, program in (("cpu", cpu), ("gpu", gpu)):
            t = text if device == "gpu" else re.sub(r"(?m)^(evol\s+\w+)GPU", r"\1", text)
            results[device] = []
            for seed in range(1, seeds + 1):
                folder = os.path.join(work, case, device, str(seed))
                run(program, re.sub(r"(?m)^seed.*", "seed %d" % seed, t), folder)
                header, rows = read_po(folder)
                results[device].append(rows)
        for c, column in enumerate(header):
            if c == 0 or column.startswith("var"):
                continue
            worst = (0, 0, 0)
            for r in range(len(rows)):
                a = [run_rows[r][c] for run_rows in results["cpu"]]
                b = [run_rows[r][c] for run_rows in results["gpu"]]
                error = math.sqrt((statistics.variance(a) + statistics.variance(b)) / seeds)
                diff = statistics.mean(b) - statistics.mean(a)
                t_value = abs(diff) / error if error > 0 else (0 if diff == 0 else math.inf)
                all_t.append(t_value)
                worst = max(worst, (t_value, abs(diff), error))
            print("%-26s %-8s %7d %12.2g %12.2g %10.2f" % (case, column, len(rows), worst[1], worst[2], worst[0]))
    # Com 2 (seeds - 1) graus de liberdade, |t| > 4 em um ponto isolado já é raro.
    above2 = sum(t > 2 for t in all_t)
    above4 = sum(t > 4 for t in all_t)
    rms = math.sqrt(sum(t * t for t in all_t) / len(all_t))
    print("\n%d comparações: %d com |t| > 2 (o acaso sozinho dá cerca de %d), %d com |t| > 4, t médio (rms) %.2f"
          % (len(all_t), above2, round(0.06 * len(all_t)), above4, rms))
    return above4 == 0


def bench(cpu, gpu, work):
    print("%-7s %-10s %14s %14s %8s" % ("rede", "medida", "CPU", "GPU", "ganho"))
    for size, steps in ((16, 4000), (32, 2000), (64, 400), (96, 150), (128, 80)):
        for label in ("evolução", "medição"):
            per_step = {}
            for device, program, suffix in (("cpu", cpu, ""), ("gpu", gpu, "GPU")):
                elapsed = []
                # A diferença entre uma rodada curta e uma longa tira o tempo de abrir a placa e gravar os arquivos.
                for i, n in enumerate((steps // 4, steps + steps // 4)):
                    mct, mcs = (n, 1) if label == "evolução" else (0, n)
                    text = ("Nx {0}\nNy {0}\nNz {0}\ngeometry bulk\nxbound periodic\nybound periodic\nzbound periodic\n"
                            "potential ll\nevol thermal{1}\nTi 1\nTf 1\ndT -0.1\nMCT {2}\nMCS {3}\nseed 1\n"
                            .format(size, suffix, mct, mcs))
                    elapsed.append(run(program, text, os.path.join(work, "%d_%s_%s_%d" % (size, label[0:3], device, i))))
                per_step[device] = (elapsed[1] - elapsed[0]) / steps * 1000
            print("%-7s %-10s %11.3f ms %11.3f ms %7.1fx" % ("%d^3" % size, label, per_step["cpu"], per_step["gpu"],
                                                          per_step["cpu"] / per_step["gpu"]), flush=True)
    print("\nTempo por passo de Monte Carlo. evolução: MCT, sem medir; medição: MCS, com energia e parâmetro de ordem.")


def main():
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description="Compara a GPU com a CPU: resultados e velocidade.")
    ap.add_argument("cpu")
    ap.add_argument("gpu")
    ap.add_argument("--seeds", type=int, default=6)
    ap.add_argument("--bench", action="store_true")
    args = ap.parse_args()
    cpu, gpu = os.path.abspath(args.cpu), os.path.abspath(args.gpu)
    work = tempfile.mkdtemp(prefix="mclics_cpu_gpu_")
    try:
        if args.bench:
            ok = True
            bench(cpu, gpu, work)
        else:
            ok = physics(cpu, gpu, args.seeds, work)
    finally:
        shutil.rmtree(work, ignore_errors=True)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
