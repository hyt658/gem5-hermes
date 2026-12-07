# Final setting rebuilt from GitHub (2026-11-20)

The 16 final-setting runs of `2026-11-18_final_setting` (lbm, bwaves, roms
and mcf with `base_final`, `O_popet_final`, `P_popet_final` and
`O_popet_st_final`), rerun from a fresh build of commit ef607c3 on the
GitHub branch (then `popet`, now `hermes`). The flags are in
`configs_verify.txt`. The DRAM flag is now called `ddr4_3200_1r8b`; it is
the same DRAM as `ddr4_3200_paper` in the 11/18 runs. Each run is 1B
instructions of fast-forward, 20M of warmup and 50M measured.

All 16 runs have the same IPC and simTicks as the 11/18 runs (see "GitHub
build check" in `../SUMMARY.md`). The report's final-setting results for the
four SPEC programs come from these runs.

## Files

- `configs_verify.txt`: config name and flags
- `done.txt`: exit codes and wall times
- One folder per run with `stats.txt` and `config.ini`
