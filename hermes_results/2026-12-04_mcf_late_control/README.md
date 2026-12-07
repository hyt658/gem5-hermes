# mcf control runs with later Hermes requests (2026-12-04)

A follow-up to `2026-11-22_mcf_diagnosis`. The control run there delays the
Hermes requests by 100 cycles, so almost no LLC miss takes one over. These two
runs delay them by 200 and 400 cycles to see the cost of the extra DRAM reads
with even fewer takeovers.

The setting is that of the 11/09 mcf runs: TSO, DDR4-2400, POPET threshold
-17, 1B instructions of fast-forward, 20M of warmup and 50M measured. The
baseline is `2026-11-09_first_runs/mcf_base`. The binary is `popet` at
`b5e6293` plus the uncommitted Hermes buffer code, which is off by default and
changes no stats when off. The command is that of `mcf_L100`, run from
`~/gem5/m5out/mcf/run`, with only `--issue-latency` changed:

```
gem5.opt -d <out>/mcf_L200 configs/hermes/se_hermes.py --mem-size=8GB \
    --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000 \
    --options=inp.in --hermes --popet --issue-latency=200 <path>/mcf_s
```

## Results

| Run | IPC change | LLC miss latency | Change | LLC misses taken over | Unused Hermes reads | DRAM reads | Read queue |
|---|---:|---:|---:|---:|---:|---:|---:|
| Baseline | - | 94.4 ns | - | - | - | 1,238,477 | 5.96 |
| Hermes-O (issue latency 6) | -0.74% | 93.8 ns | -0.6 ns | 77.5% | 199,355 | 1,437,807 | 7.34 |
| Control, issue latency 100 | -3.16% | 101.6 ns | +7.2 ns | 9.9% | 199,190 | 1,437,666 | 7.11 |
| Issue latency 200 | -4.78% | 105.9 ns | +11.5 ns | 4.2% | 282,366 | 1,520,833 | 7.66 |
| Issue latency 400 | -10.67% | 120.0 ns | +25.6 ns | 1.1% | 681,523 | 1,920,018 | 10.22 |

The first three rows come from `2026-11-09_first_runs` and
`2026-11-22_mcf_diagnosis`.

## Reading these results

- The unused reads do not stay at 199K. With 100 cycles, a late Hermes
  request still finds the regular read of its line in flight and is dropped.
  With 200 and 400 cycles, many arrive after the regular read has finished,
  so they read DRAM and nobody takes them over. So these runs do not keep the
  DRAM traffic of Hermes-O, and the 100-cycle run stays the control with the
  same traffic.
- Late takeovers save nothing. With 200 cycles, a regular read that takes
  over a Hermes read takes as long at the memory controller as one that does
  not (93.8 ns both).
- The delay grows in proportion to the extra DRAM reads: about 0.038 ns per
  LLC miss for every 1K extra reads in the 200 and 400 cycle runs. For the
  199K extra reads of Hermes-O, that is about 7.6 ns, close to the +7.2 ns of
  the 100-cycle control, whose few takeovers still save a little.
