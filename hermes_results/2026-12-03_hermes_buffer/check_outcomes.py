#!/usr/bin/env python3
"""Check that every Hermes request of each run ended in exactly one outcome.

usage: check_outcomes.py RUN_DIR...
Same as outcomes.py, plus the outcome of the buffer of unused Hermes reads.
"""

import os
import sys

CTRL = "system.mem_ctrl."
OUTCOMES = ["hermesMerged", "hermesUnused", "hermesDropFull",
            "hermesDropInFlight", "hermesDropThrottle", "hermesServicedByWrQ",
            "hermesCancelled", "hermesDropBuffered"]
SHOWN = ["servicedByHermesBuf"]


def read(path):
    values = {}
    with open(os.path.join(path, "stats.txt")) as f:
        for line in f:
            parts = line.split()
            if len(parts) >= 2 and parts[0].startswith(CTRL):
                try:
                    values[parts[0][len(CTRL):]] = float(parts[1])
                except ValueError:
                    pass
    return values


def main():
    for path in sys.argv[1:]:
        v = read(path)
        reqs = v.get("hermesReqs", 0)
        ended = sum(v.get(o, 0) for o in OUTCOMES)
        parts = ", ".join(f"{o} {v.get(o, 0):.0f}" for o in OUTCOMES + SHOWN)
        name = os.path.basename(os.path.normpath(path))
        verdict = "OK" if reqs == ended else f"MISSING {reqs - ended:.0f}"
        print(f"{name}: {verdict}, hermesReqs {reqs:.0f}; {parts}")


if __name__ == "__main__":
    main()
