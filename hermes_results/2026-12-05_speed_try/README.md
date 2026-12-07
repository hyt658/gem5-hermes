# SPECspeed attempts (2026-12-05)

The paper's SPEC CPU2017 traces come from the SPECspeed versions. We use the
SPECrate versions of lbm, bwaves and roms. These runs check whether
619.lbm_s, 603.bwaves_s and 654.roms_s can run in our setup, first natively
and then briefly in gem5 (final setting, 20M fast-forward, 0.1M warmup, 1M
measured). The host has 15 GB of memory and a 10 MB hard stack limit.
Scripts: `try_speed.sh`, `try_speed2.sh`, `try_speed3.sh`. Logs: `run*.log`.

## Results

| Program | Native | gem5 |
|---|---|---|
| lbm_s | runs (3.3 GB, stopped by the 90 s timeout) | stops at once (`g5_lbm_s`) |
| bwaves_s | runs, but reaches 11.7 GB within 150 s (`bwaves_s.native2.err`) | starts and runs (`g5_bwaves_s`) |
| roms_s | segfaults at once under the 10 MB stack limit | starts (`g5_roms_s`, no stats) |

In gem5, lbm_s checks the size of its obstacle file and stops:

```
size of file '200_200_260_ldc.of' is 1405541405 bytes
expected size is 10452260 bytes
```

gem5's system call emulation returns a wrong file size here.
`g5_lbm_r_of` shows the same with 519.lbm_r when it is given its obstacle
file (`100_100_130_ldc.of`), which is why our lbm_r runs do not use one.
Because of these limits, the report uses the SPECrate versions of these
three programs. No SPECspeed version was run to the end in gem5.

## Files

- `*.native.err` / `*.native.out`: `/usr/bin/time -v` of the native runs
- `g5_*.log`, `g5_*.time` and one folder per gem5 attempt
- `try_speed*.sh`, `run*.log`: commands and their output
