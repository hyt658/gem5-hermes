# GAP in the original setting (2026-12-06)

The SPEC programs already had original-setting runs (`2026-11-17_spec_matrix`,
`2026-11-09_first_runs`, `2026-11-17_extensions`). These runs add bfs, pr and
cc with the same configs, so the report's gain table covers the same programs
in both settings. Original setting: no `--no-tso`, no `--dram` (gem5's
DDR4-2400, 2 ranks, 16 banks), threshold -17. Run lengths as usual: 1B
fast-forward, 20M warmup, 50M measured. Commands: `run_gap_orig.sh`.

`lbm_O_popet` is a regression run against `2026-11-17_spec_matrix/lbm_O_popet`:
all 1634 shared statistics are identical, so the current build gives the same
original-setting results as the 11/17 build.

## Results (IPC gain over the baseline)

| | Hermes-O | Hermes-P | Hermes-O + stores | POPET acc. / cov. | Store queue full |
|---|---:|---:|---:|---:|---:|
| bfs | +5.11% | +3.76% | +5.36% | 95.6% / 96.5% | 0.8% (base) |
| cc | +9.19% | +6.26% | +10.63% | 83.7% / 86.4% | 6.6% (base) |
| pr | -- | -- | -- | 72.2% / 36.5% | 0.0% (Hermes-O run) |

Store queue full is `rename.SQFullEvents / numCycles`. For comparison, lbm,
bwaves and roms have 53%, 46% and 39% in the original setting.

Geomeans without pr: GAP (bfs, cc) +7.13% (Hermes-O), +7.96% (+ stores);
all six programs +2.02%, +10.02%.

## pr baseline failed

`pr_base` stops right after the switch to the O3CPU on a gem5 assertion
(`src/cpu/timebuf.hh:54`, `TimeBuffer<IEWStruct>::valid`, see `pr_base.log`).
The run has no Hermes, so this is not our code. The same assertion stopped pr
in the partner's DDR4-6400 and SHiP runs. The three pr runs with Hermes
finished, but without a baseline they give no gain.

## Files

- `run_gap_orig.sh`: the 13 runs
- `done.txt`: exit codes and wall times
- One folder per run with `stats.txt` and `config.ini`
