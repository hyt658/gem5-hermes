# Hermes results, 11/08 to 12/06

Unless a folder says otherwise, each run is 1B instructions of fast-forward,
20M of warmup and 50M measured. Every folder has a README. Regenerate the
tables below with `python hermes_results/summarize.py`. They cover the four
SPEC programs only. For all seven programs in both settings, see Table V of
the final report and the READMEs of `2026-11-21_gap_spp`,
`2026-12-05_buffer_seven` and `2026-12-06_gap_original`. How to build and run
every benchmark is in `BENCHMARKS.md`.

| Folder | Contents |
|---|---|
| `2026-11-08_validation` | End-to-end checks: each test program with Hermes off and on, prefetchers, CPU switching, a misrouted Hermes port |
| `2026-11-09_first_runs` | Pointer chase, scan and mcf with the baseline, all loads, Hermes-O and Hermes-P (original setting, report Table IV) |
| `2026-11-16_drop_squashed` | Dropping queued Hermes requests of squashed loads, and an LLC MPKI profile of five SPECrate programs |
| `2026-11-17_spec_matrix` | lbm, bwaves and roms with baseline, all loads, Hermes-O and Hermes-P (original setting) |
| `2026-11-17_extensions` | Store Hermes, MC cancel, DDR4-3200/6400, SPP |
| `2026-11-18_final_setting` | Threshold sweep, no TSO limit, 1R8B DRAM, MC throttle, final setting |
| `2026-11-20_github_verify` | Final setting rerun from the GitHub branch (then `popet`, now `hermes`) at ef607c3 |
| `2026-11-21_gap_spp` | GAP held-out check, SPP on 7 programs, threshold -17 with SPP, mcf 200M |
| `2026-11-22_latency_ablation` | Issue latency 0 to 24 cycles and leave-one-out POPET feature ablation on 7 programs |
| `2026-11-22_ship_threshold4` | SHiP LLC on 6 programs (pr baseline fails in gem5) and ablation at threshold +4 |
| `2026-11-22_mcf_diagnosis` | Takeover statistics and the trace of where mcf's unused Hermes reads come from. Its benefit/cost split is superseded by `2026-12-04_mcf_late_control` |
| `2026-11-23_bop_bandwidth` | Second prefetcher (BOP, with a gem5 fix), DRAM bandwidth 1600/3200/6400, and DRAM read counts |
| `2026-11-30_mpki` | LLC MPKI of the other SPEC CPU2017 programs we built (why they are not used) |
| `2026-12-02_cactubssn` | cactuBSSN with load and store Hermes: its misses are almost all stores |
| `2026-12-03_hermes_buffer` | Buffer of unused Hermes reads on mcf, its regression checks and the memory controller tester |
| `2026-12-04_mcf_late_control` | mcf with issue latency 200 and 400: how the unused reads grow when Hermes requests come late |
| `2026-12-05_buffer_seven` | Buffer of unused Hermes reads on the other six programs, and rebuilt final-setting baselines |
| `2026-12-05_mcf_rate` | 505.mcf_r next to 605.mcf_s in both settings |
| `2026-12-05_speed_try` | Attempts to run the SPECspeed versions of lbm, bwaves and roms |
| `2026-12-06_gap_original` | bfs, pr and cc in the original setting (pr baseline fails in gem5) |
| `2026-12-06_cactubssn` | 607.cactuBSSN_s after 1B instructions: LLC MPKI 1.04, so it is not used |

The final setting is:

```
--no-tso --dram=ddr4_3200_1r8b --hermes --popet --popet-threshold=5
```

The 11/18 runs used the flag name `ddr4_3200_paper` for the same DRAM.

## Differences from the paper

- The paper reports Hermes-O at +11.5% over no prefetching and +5.4% over
  Pythia. Over no prefetching, our Hermes-O gains +3.8% on 7 programs
  (+2.8% on the 4 SPEC programs and +5.2% on GAP).
- The paper warms up for 100M and measures 500M instructions.
- The paper's LLC uses SHiP and its core uses a perceptron branch predictor.
  We use gem5's defaults.
- Threshold +5 was picked on the 4 SPEC programs. GAP was not used to pick
  it, so it is a held-out check.
- `--no-tso` removes gem5's one-store-at-a-time limit to get closer to
  ChampSim. It is not a model of a real x86 core.

The DDR4-3200 and DDR4-6400 rows under Extensions use the old setting. For DRAM
bandwidth in the final setting (no TSO limit, threshold +5, 1 rank, 8 banks), see
`2026-11-23_bop_bandwidth`.

## Tables

All values are IPC relative to the listed baseline (1.000 = no change).

### Final setting (no TSO limit, DDR4-3200 1R8B, threshold +5)

| Config | lbm | bwaves | roms | mcf | Geomean |
|---|---:|---:|---:|---:|---:|
| Hermes-O | 1.050 | 1.041 | 1.009 | 1.011 | 1.028 |
| Hermes-P | 1.034 | 1.031 | 1.008 | 1.006 | 1.020 |
| Hermes-O + stores | 1.052 | 1.054 | 1.016 | 1.011 | 1.033 |
| Hermes-O, threshold -17 | 1.050 | 1.039 | 1.010 | 0.990 | 1.022 |

### POPET activation threshold (TSO, DDR4-2400)

| Config | lbm | bwaves | roms | mcf | Geomean |
|---|---:|---:|---:|---:|---:|
| -17 | 0.998 | 0.987 | 1.004 | 0.993 | 0.996 |
| -5 | 0.998 | 0.987 | 1.005 | 1.007 | 0.999 |
| 0 | 0.998 | 0.987 | 1.005 | 1.010 | 1.000 |
| +5 | 0.998 | 0.988 | 1.005 | 1.011 | 1.000 |
| +10 | 0.998 | 0.988 | 1.005 | 1.011 | 1.000 |
| +15 | 0.998 | 0.988 | 1.005 | 1.011 | 1.000 |

### No TSO limit (DDR4-2400, threshold -17)

| Config | lbm | bwaves | roms | mcf | Geomean |
|---|---:|---:|---:|---:|---:|
| Hermes-O | 1.065 | 1.053 | 1.005 | 0.994 | 1.029 |
| Hermes-P | 1.047 | 1.040 | 1.004 | 0.988 | 1.019 |
| Hermes-O + stores | 1.074 | 1.083 | 1.011 | 0.994 | 1.040 |

### DDR4-3200 1R8B (TSO, threshold -17)

| Config | lbm | bwaves | roms | mcf | Geomean |
|---|---:|---:|---:|---:|---:|
| Hermes-O | 1.003 | 0.991 | 1.006 | 0.989 | 0.997 |

### Memory controller throttle (TSO, DDR4-2400)

| Config | lbm | bwaves | roms | mcf | Geomean |
|---|---:|---:|---:|---:|---:|
| max read queue 4 | 0.998 | 0.987 | 1.005 | 0.999 | 0.997 |
| max read queue 8 | 0.998 | 0.987 | 1.005 | 0.995 | 0.996 |
| max read queue 16 | 0.998 | 0.987 | 1.004 | 0.993 | 0.996 |
| threshold +5, queue 8 | 0.998 | 0.988 | 1.005 | 1.012 | 1.001 |

### Extensions (old setting: TSO, threshold -17, 2 ranks, 16 banks)

| Config | lbm | bwaves | roms | mcf | Geomean |
|---|---:|---:|---:|---:|---:|
| Hermes-O + stores | 1.208 | 1.177 | 1.078 | 0.993 | 1.111 |
| Hermes-O + cancel | 0.998 | 0.987 | 1.005 | 0.994 | 0.996 |
| Hermes-O + stores + cancel | 1.208 | 1.176 | 1.078 | 0.993 | 1.111 |
| DDR4-3200 | 0.997 | 0.989 | 1.003 | 0.998 | 0.997 |
| DDR4-6400 | 0.996 | 0.987 | 1.002 | 1.014 | 1.000 |
| SPP prefetcher | 0.994 | 1.001 | 1.001 | 0.999 | 0.999 |

### GitHub build check

16 of 16 runs have the same IPC and simTicks as the 11/18 runs.
