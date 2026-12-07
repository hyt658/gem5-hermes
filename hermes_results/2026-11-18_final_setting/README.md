# Threshold sweep and the final setting (2026-11-18)

The runs that led to the final setting, on lbm, bwaves, roms and mcf. Each
run is 1B instructions of fast-forward, 20M of warmup and 50M measured.
Unless a suffix says otherwise, a run uses the original setting: TSO, gem5's
DDR4-2400 with 2 ranks of 16 banks, threshold -17. The flags of each config
are in `configs_b3.txt`, `configs_b4.txt` and `configs_b5.txt`.

| Run suffix | What changes | Baseline |
|---|---|---|
| `tm5`, `t0`, `t5`, `t10`, `t15` | threshold -5, 0, +5, +10, +15 | original-setting `*_base` (`2026-11-17_spec_matrix`, mcf in `2026-11-09_first_runs`) |
| `q4`, `q8`, `q16` | read queue limit (`--hermes-max-rdq`) | same |
| `t5_q8` | threshold +5 and a read queue limit of 8 | same |
| `notso` | `--no-tso` only | `base_notso` |
| `paper` | the paper's DRAM only (`--dram=ddr4_3200_paper`) | `base_paper` |
| `final` | the final setting: `--no-tso`, the paper's DRAM, threshold +5 | `base_final` |
| `final_tdef` | the final setting with the default threshold -17 | `base_final` |

`ddr4_3200_paper` is the DRAM that later flags call `ddr4_3200_1r8b`:
DDR4-3200 with 1 rank of 8 banks in 2 bank groups.

`../SUMMARY.md` has the tables. The report uses these runs for the threshold
sweep and the read queue limit (Section V-E) and for the gains after adding
the three changes in turn (Section V-F): `notso`, then `final_tdef`, then
`final`.

## Files

- `configs_b3.txt` to `configs_b5.txt`: config name and flags per batch
- `done_b3.txt` to `done_b5.txt`: exit codes and wall times
- One folder per run with `stats.txt` and `config.ini`
