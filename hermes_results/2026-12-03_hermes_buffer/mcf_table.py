#!/usr/bin/env python3
"""Compare mcf runs in the final setting with and without the Hermes buffer.

usage: mcf_table.py BASE_DIR RUN_DIR...
DRAM reads leave out the reads answered by the write queue or the buffer.
"""

import os
import sys


def read(path):
    values = {}
    with open(os.path.join(path, "stats.txt")) as f:
        for line in f:
            parts = line.split()
            if len(parts) >= 2:
                try:
                    values[parts[0]] = float(parts[1])
                except ValueError:
                    pass
    return values


def summarize(path):
    s = read(path)
    c = "system.mem_ctrl."
    return {
        "name": os.path.basename(os.path.normpath(path)),
        "ipc": s.get("system.cpu.ipc", 0.0),
        "lat": s.get("system.l3.demandAvgMissLatency::total", 0.0) / 1000.0,
        "dram": s.get(c + "readBursts", 0.0) - s.get(c + "servicedByWrQ", 0.0)
        - s.get(c + "servicedByHermesBuf", 0.0),
        "merged": s.get(c + "hermesMerged", 0.0),
        "unused": s.get(c + "hermesUnused", 0.0),
        "bufhit": s.get(c + "servicedByHermesBuf", 0.0),
        "bufdrop": s.get(c + "hermesDropBuffered", 0.0),
    }


def main():
    base = summarize(sys.argv[1])
    print(f"{'run':<22}{'IPC':>8}{'gain':>8}{'LLC ns':>8}{'DRAM rd':>10}"
          f"{'merged':>9}{'unused':>9}{'buf hit':>9}{'buf drop':>9}")
    for r in [base] + [summarize(p) for p in sys.argv[2:]]:
        gain = 100.0 * (r["ipc"] / base["ipc"] - 1.0)
        print(f"{r['name']:<22}{r['ipc']:8.4f}{gain:+8.2f}{r['lat']:8.1f}"
              f"{r['dram']:10.0f}{r['merged']:9.0f}{r['unused']:9.0f}"
              f"{r['bufhit']:9.0f}{r['bufdrop']:9.0f}")


if __name__ == "__main__":
    main()
