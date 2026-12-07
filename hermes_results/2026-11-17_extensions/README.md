# Extensions in the original setting (2026-11-17)

Store Hermes, the cancel, faster DRAM and SPP on lbm, bwaves, roms and mcf,
all in the original setting: TSO, threshold -17, 2 ranks of 16 banks. Each
run is 1B instructions of fast-forward, 20M of warmup and 50M measured.

| Run suffix | Flags on top of the original setting | Baseline |
|---|---|---|
| `O_popet_st` | `--hermes --popet --hermes-stores` | `*_base` in `2026-11-17_spec_matrix` (mcf: `2026-11-09_first_runs/mcf_base`) |
| `O_popet_cancel` | `--hermes --popet --cancel-squashed` | same |
| `O_popet_st_cancel` | both of the above | same |
| `base_3200`, `O_popet_3200` | DDR4-3200 with gem5's default organization (2 ranks, 16 banks) | `base_3200` |
| `base_6400`, `O_popet_6400` | DDR4-6400 with gem5's default organization | `base_6400` |
| `base_spp`, `O_popet_spp` | SPP prefetcher at L2 | `base_spp` |

The pairings above are the ones `../summarize.py` uses for the "Extensions"
table in `../SUMMARY.md`. The DDR4-3200 and DDR4-6400 rows use the old
organization. For DRAM bandwidth in the final setting (1 rank, 8 banks), see
`2026-11-23_bop_bandwidth`.

The report uses the store Hermes runs (Table V, original setting) and the
cancel runs (Section V-E).

## Files

- `done_b1.txt`, `done_b2.txt`: exit codes and wall times of the two batches
- One folder per run with `stats.txt` and `config.ini`
