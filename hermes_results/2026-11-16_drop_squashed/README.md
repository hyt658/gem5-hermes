# Dropping queued Hermes requests of squashed loads (2026-11-16)

`--drop-squashed` (commit 37c421d) lets the core drop the Hermes request of a
squashed load while the request still waits in the Hermes queue. These runs
test it in the original setting (TSO, gem5's DDR4-2400 with 2 ranks of 16
banks, threshold -17). Commands: `run2.sh`. The folder also holds an LLC
MPKI profile of five SPECrate programs (`mpki_r.sh`, `mpki_profile_r/`).

## Runs

| Run | Program | Config |
|---|---|---|
| `squash_O` | squash test | Hermes-O |
| `squash_O_drop` | squash test | Hermes-O with `--drop-squashed` |
| `store_O_drop` | store test | Hermes-O with `--drop-squashed` |
| `chase_popet_O_regress` | pointer chase | Hermes-O with POPET, a regression check after the change |
| `mcf_popet_O_drop` | 605.mcf_s | Hermes-O with POPET and `--drop-squashed` |
| `mcf_popet_P_drop` | 605.mcf_s | Hermes-P with POPET and `--drop-squashed` |
| `mcf_popet_O_lat0` | 605.mcf_s | Hermes-O with POPET and an issue latency of 0 |

The mcf runs use 1B instructions of fast-forward, 20M of warmup and 50M
measured, and compare with `2026-11-09_first_runs`. The test programs run to
completion.

## Results

Few Hermes requests of squashed loads are still in the queue when the load
is squashed. On mcf, Hermes-O drops 5,292 of 299,582 such requests (Hermes-P:
14,354 of 299,760), and the IPC change over `mcf_base` stays at -0.72%
(-0.74% without the option; Hermes-P: -1.28% vs. -1.26%). The squash test
drops 28 of 131,983. With an issue latency of 0, Hermes-O on mcf changes the
IPC by -0.50%. Counters: `system.cpu.lsq0.squashedHermes` and
`system.cpu.lsq0.droppedSquashedHermes`.

## MPKI profile

`mpki_r.sh` profiles LLC MPKI per 500M instructions on the atomic CPU
without prefetching, from the start of each program, up to 3B instructions.
It uses `~/hermes_work/configs/hermes_se.py`, which is not in this
repository. lbm_r runs without its obstacle file `100_100_130_ldc.of`: gem5
returns a wrong size for that file, and lbm_r stops at once.
`mpki_profile_r/summary.txt` holds one value per interval:

| Program | LLC MPKI per 500M-instruction interval |
|---|---|
| 503.bwaves_r | 21.46, 18.18, 16.06 |
| 519.lbm_r | 31.00, 21.41, 21.40, 20.96 |
| 520.omnetpp_r | none: the program stops at startup |
| 549.fotonik3d_r | 0.05, 0.04, 0.04, 0.04, 0.04, 0.04 |
| 554.roms_r | 29.48, 7.74, 5.67, 8.20 |

These results were committed (37c421d) about an hour after the runs started.
fotonik3d_r had reached 3B instructions, but bwaves_r, lbm_r and roms_r were
still running, so they have only three or four intervals. Each of their logs
ends as the next interval starts, with no exit message. omnetpp_r stops with
a startup error of the program after 39M instructions. `summary.txt` shows
0.03 for it because it divides by 500M; over the 39M instructions the value
is 0.42.

## Files

- `run2.sh`: the seven runs above; `done.txt`: their exit codes and times
- `mpki_r.sh`, `mpki_profile_r/`: the MPKI profile, with `summary.txt`
- `final_matrix.sh`: the same matrix script as in `2026-11-17_spec_matrix`
- One folder per run with `stats.txt` and `config.ini`, and one log per run
