# cactuBSSN check (2026-12-06)

The status report's grader suggested trying cactuBSSN as a second workload
next to mcf. These runs check whether 607.cactuBSSN_s meets the benchmark
rule (LLC MPKI of at least 3 without prefetching) over the same window as the
other programs: 1B fast-forward, 20M warmup, 50M measured. Commands:
`run_cactu.sh`.

The SPEC run directory has no binary, so the runs use
`607.cactuBSSN_s/build/build_base_mytest-m64.0000/cactuBSSN_s` with
`spec_ref.par` from the run directory. cactuBSSN writes `gxx.xl` and `gxy.xl`
into its working directory, so each run worked in its own copy under
`m5out/cactu_1206/wd/`. The binary is built with OpenMP and needs about
5.1 GB natively, so only two runs fit on the 15 GB server at once.

## Results

| Run | Setting | IPC | LLC MPKI (loads) | Store queue full |
|---|---|---:|---:|---:|
| `cactu_base` | original | 1.2407 | 1.04 (0.14) | 21.4% |
| `cactu_O_popet` | original, Hermes | 1.2435 | 1.04 (0.14) | 21.3% |
| `cactu_base_final` | final | 1.6826 | 1.04 (0.14) | 0.0% |
| `cactu_O_popet_final` | final, Hermes | 1.6938 | 1.04 (0.14) | 0.0% |

MPKI counts all LLC misses over the 50M measured instructions, the same way
as for the other programs (mcf 24.78, roms 3.97 in their final baselines).
Hermes gains 0.23% (original) and 0.67% (final). POPET accuracy and coverage
are both close to 100%, but very few loads go off-chip.

cactuBSSN fails the rule in our window, so it is not in the report's program
set. This matches the status report, which saw an MPKI of 5.2 only in the
first 0.5B instructions. The partner's runs with 100M and 300M of
fast-forward (`2026-12-02_cactubssn`) reach 6.1 MPKI, but almost all of
those misses are stores.

## Not finished

The script queued nine runs. After base_final showed MPKI 1.04, the rest were
stopped. `done.txt` lists the four that finished. `cactu_O_popet_st_final`
and `cactu_O_popet_buf` were killed after about two minutes (exit 143) and
have no usable stats, and the SPP runs and the original-setting store Hermes
run never started.

## Files

- `run_cactu.sh`: the nine runs
- `done.txt`: exit codes and wall times
- One folder per finished run with `stats.txt` and `config.ini`
