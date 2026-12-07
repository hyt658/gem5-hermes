# lbm, bwaves and roms in the original setting (2026-11-17)

lbm, bwaves and roms (SPECrate versions) with the four configs of the
status report, in the original setting: TSO, gem5's DDR4-2400 with 2 ranks
of 16 banks, threshold -17. Each run is 1B instructions of fast-forward, 20M
of warmup and 50M measured. mcf has the same configs in
`2026-11-09_first_runs`.

| Config | Flags |
|---|---|
| `base` | (none) |
| `O_all` | `--hermes` (every load sends a request, no POPET) |
| `O_popet` | `--hermes --popet` |
| `P_popet` | `--hermes --popet --issue-latency=18` |

For lbm, bwaves and roms, the report's Table V (original setting) uses the
`O_popet` runs here, and the store Hermes runs in `2026-11-17_extensions`
are measured against the baselines here. The original-setting tables in
`../SUMMARY.md` use the same baselines.

## Files

- `benches.txt`: one line per program (`name|run dir|binary|options|stdin`)
- `final_matrix.sh`: runs every program with every config
- `done.txt`: exit codes and wall times
- One folder per run with `stats.txt` and `config.ini`, and one log per run
