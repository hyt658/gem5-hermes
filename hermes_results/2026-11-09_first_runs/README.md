# First runs with POPET (2026-11-09)

The first Hermes runs with POPET, in the original setting: TSO, gem5's
DDR4-2400 with 2 ranks of 16 banks, threshold -17. Commands:
`configs/hermes/run_popet.sh` (12 runs, results in `done.txt`) and
`configs/hermes/run_scan2.sh` (`scan_all_O` and `scan_popet_P`, added on
11/11).

| Config | Flags | Pointer chase | Scan | 605.mcf_s |
|---|---|---|---|---|
| baseline | (none) | `chase_base` | `scan_base` | `mcf_base` |
| POPET only | `--popet` | `chase_popet` | `scan_popet` | |
| Hermes-O, all loads | `--hermes` | `chase_all_O` | `scan_all_O` | `mcf_all_O` |
| Hermes-O, POPET | `--hermes --popet` | `chase_popet_O` | `scan_popet_O` | `mcf_popet_O` |
| Hermes-P, POPET | `--hermes --popet --issue-latency=18` | `chase_popet_P` | `scan_popet_P` | `mcf_popet_P` |

"All loads" means every load sends a Hermes request, without POPET. "POPET
only" runs the predictor without Hermes; its IPC equals the baseline's. The
test programs run to completion. The mcf runs use `inp.in`, 1B instructions
of fast-forward, 20M of warmup and 50M measured. `mcf_base/stats.txt` holds
two stats dumps; the last one is the measured region, which
`../summarize.py` and the report use.

The report's Table IV comes from these runs, except the POPET-only ones. Over
`mcf_base`, Hermes-O with POPET changes the IPC by -0.74% and Hermes-P by
-1.26%; Table V and the mcf analysis use these mcf runs.

Commit 52c907e removed every run here except the two scan runs of 11/11,
and 2da0464 added back the three mcf runs with POPET. The other nine runs
and `done.txt` were restored from f34e555, unchanged.

## Files

- `done.txt`: exit codes and wall times of the `run_popet.sh` runs
- One folder per run with `stats.txt`, `config.ini` and `program.out`, and
  one log per run (`nohup.log` is empty)
