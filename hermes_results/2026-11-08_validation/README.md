# End-to-end validation runs (2026-11-02 to 11-08)

These runs are the evidence for the end-to-end checks in Section V-B of the
report and the status report. Each test program checks the data of every
load, and each pair runs the same program with Hermes off and on. The test
programs and the memory controller tester are described in the report.
Copied from the server's `m5out` on 2026-12-06.

## Hermes off vs. on

| Pair | Program | What it adds | Committed instructions (off = on) | Output |
|---|---|---|---:|---|
| `chase_*` | pointer chase | plain run | 11,010,202 | same |
| `ff_*` | pointer chase | 9M instructions of atomic fast-forward first | 11,010,202 | same |
| `flow_*` | pointer chase | fast-forward, 0.5M warmup, 1M measured | 10,500,003 | same |
| `switch_*` | pointer chase | switches between the atomic CPU and the O3CPU every 1 ms (`--repeat-switch`) | 11,010,202 | same |
| `scan_bop_*` | scan | BOP prefetcher | 30,671,183 | same |
| `scan_stride_*` | scan | stride prefetcher | 30,671,183 | same |
| `squash_test_*` | squash test | loads squashed after sending a Hermes request | 24,576,803 | same |
| `store_test_*` | store test | stores to lines with a Hermes read in flight | 18,045,228 | same |

"Output" compares `program.out`. The runs with an `.rc` file record exit 0.
The two `switch_*` logs ran with the Drain debug flag (about 3 MB each) and
are not included.

## Misrouted Hermes port

`misroute_cache.log` and `misroute_membus.log` run the tester's `hermes_only`
scenario with the Hermes port wired to a cache or to the memory bus on
purpose. Both stop at once on the intended check:

- `src/mem/cache/base.cc:406: panic: panic condition pkt->isHermes() occurred`
- `src/mem/mem_ctrl.cc:426: panic: panic condition pkt->isHermes() occurred`

## Files

- One folder per run with `stats.txt`, `config.ini` and `program.out`
- `*.log` (gem5 output) and `*.rc` (exit codes) per run
