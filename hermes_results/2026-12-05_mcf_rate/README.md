# mcf: SPECrate version next to the SPECspeed version (2026-12-05)

All our mcf runs use 605.mcf_s, as the paper does. These runs use 505.mcf_r
with its refrate input (`mcf_r inp.in`), built with `runcpu --action=runsetup`
and `sample-gcc-linux-x86.cfg`, to see how much the version changes the
result. The two versions share the same source code and differ in the input.
Run lengths are the same as for mcf_s: 1B instructions of fast-forward, 20M of
warmup and 50M measured.

| Run | Flags |
|---|---|
| `mcf_r_base`, `mcf_r_O` | original setting (TSO, DDR4-2400), Hermes-O with `--hermes --popet` (threshold -17) |
| `mcf_r_base_final`, `mcf_r_O_final` | final setting (`--no-tso --dram=ddr4_3200_1r8b`), Hermes-O with `--popet-threshold=5` |

## Results

| | mcf_s | mcf_r |
|---|---:|---:|
| LLC MPKI (baseline) | 24.8 | 18.9 |
| **Original setting**: Hermes-O IPC gain | -0.74% | +1.11% |
| POPET accuracy / coverage | 77.0% / 74.0% | 90.3% / 66.7% |
| Hermes reads taken over | 960K | 718K |
| Unused Hermes reads | 199K | 44K |
| LLC miss latency, base to Hermes-O | 94.4 to 93.8 ns | 92.2 to 86.3 ns |
| **Final setting**: Hermes-O IPC gain | +1.07% | +0.79% |
| POPET accuracy / coverage | 89.4% / 71.5% | 97.4% / 56.4% |
| Hermes reads taken over | 922K | 543K |
| Unused Hermes reads | 70K | 10K |
| LLC miss latency, base to Hermes-O | 101.1 to 95.6 ns | 95.1 to 89.6 ns |

mcf_s numbers are from `2026-11-09_first_runs` (original) and
`2026-11-20_github_verify` (final).

## Reading these results

- In the original setting the version matters. POPET is much more accurate on
  the mcf_r input (90% vs 77%), so it makes only 44K unused reads instead of
  199K, and Hermes-O gains 1.1% instead of losing 0.7%. This fits the mcf
  analysis: the extra reads are the main cost.
- In the final setting both versions gain about 1%, and the LLC miss latency
  drops by about 5.5 ns in both. So "mcf gains little" holds for both inputs.
- For mcf_r, threshold +5 cuts coverage from 67% to 56% and the takeovers by
  24%, while there were few unused reads to remove. The final setting also
  changes the store model and the DRAM, so this is not a clean threshold
  comparison, but +5 was tuned on mcf_s and may not suit other inputs.

## Full comparison

Runs: mcf_s original base `2026-11-09_first_runs/mcf_base`, Hermes-O
`2026-11-22_mcf_diagnosis/mcf_O`; final base
`2026-11-20_github_verify/mcf_base_final`, Hermes-O
`2026-12-03_hermes_buffer/mcf_O` (same stats as the partner's run, plus the
takeover stats). MPKI is per 1K of the 50M measured instructions.

| Baseline | mcf_s orig | mcf_r orig | mcf_s final | mcf_r final |
|---|---:|---:|---:|---:|
| IPC | 0.6478 | 0.6294 | 0.6201 | 0.6176 |
| L1D / L2 / LLC MPKI | 103.5 / 30.2 / 24.8 | 90.1 / 23.3 / 18.9 | 107.7 / 30.2 / 24.8 | 95.4 / 23.3 / 18.9 |
| LLC miss latency | 94.4 ns | 92.2 ns | 101.1 ns | 95.1 ns |
| DRAM reads | 1238K | 946K | 1238K | 946K |
| DRAM bus utilization | 21.4% | 15.9% | 15.4% | 11.7% |
| Read row hit rate | 67.5% | 72.6% | 65.7% | 70.8% |
| Average read queue length | 5.96 | 5.84 | 6.35 | 5.81 |
| Branch mispredictions per 1K instructions | 5.0 | 12.3 | 5.0 | 12.2 |

| Hermes-O | mcf_s orig | mcf_r orig | mcf_s final | mcf_r final |
|---|---:|---:|---:|---:|
| IPC gain | -0.74% | +1.11% | +1.07% | +0.79% |
| LLC miss latency change | -0.6 ns | -5.9 ns | -5.6 ns | -5.5 ns |
| DRAM reads change | +16.1% | +4.6% | +5.6% | +1.1% |
| POPET accuracy / coverage | 77.0% / 74.0% | 90.3% / 66.7% | 89.4% / 71.5% | 97.4% / 56.4% |
| Hermes requests sent | 1182K | 771K | 995K | 555K |
| from loads later squashed | 299K | 405K | 258K | 268K |
| Taken over (share of LLC misses) | 960K (77.5%) | 718K (75.9%) | 922K (74.4%) | 543K (57.4%) |
| still queued / issued to DRAM | 511K / 449K | 326K / 392K | 549K / 373K | 258K / 285K |
| Unused | 199K | 44K | 70K | 10K |
| Dropped: line in flight | 22K | 9K | 3K | 2K |
| Average early arrival of taken-over reads | 16.0 ns | 13.3 ns | 15.5 ns | 13.0 ns |
| Expected saving (share x early arrival) | 12.4 ns | 10.1 ns | 11.6 ns | 7.5 ns |

## Files

- `run_mcf_r.sh`: the build and the four runs
- `table.txt`: output of `2026-12-03_hermes_buffer/mcf_table.py`
- One folder per run with `stats.txt` and `config.ini`, and one log per run
