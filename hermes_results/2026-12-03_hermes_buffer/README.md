# Buffer of unused Hermes reads (2026-12-03)

The authors' experiments keep the line of each Hermes read that finishes with
nobody waiting in a 1024-entry buffer (64 sets of 16 lines,
`dram_cntlr_enable_ddrp_buffer` in their `config/hermes_base.ini`). A later
read of that line returns at once, without a DRAM read and without any
latency. The paper's text says the data is dropped instead, which is what our
design does by default. These runs add the buffer to the memory controller and
measure it on mcf.

The binary is `popet` at `b5e6293` plus the buffer, which is not committed
yet. `MemCtrl.py` gets `hermes_buffer_sets` (0 turns the buffer off, the
default) and `hermes_buffer_assoc`. `se_hermes.py` gets `--hermes-buffer`,
which sets 64 sets of 16 lines. As in the authors' code, a hit costs no DRAM
time and a write does not clear the line. A Hermes request for a line in the
buffer is dropped and counted in `hermesDropBuffered`. A regular read served
by the buffer counts in `servicedByHermesBuf`, and also in `readBursts`, like
a read served by the write queue. So the DRAM reads are
`readBursts - servicedByWrQ - servicedByHermesBuf`.

## mcf in the final setting

All three runs use `--no-tso --dram=ddr4_3200_1r8b`, 1B instructions of
fast-forward, 20M of warmup and 50M measured. Hermes adds `--hermes --popet
--popet-threshold=5`. The baseline and the Hermes-O run without the buffer are
the partner's runs in `2026-11-20_github_verify`. Our `mcf_O` repeats the
latter and matches it.

| Run | IPC gain | LLC miss latency | DRAM reads | Unused Hermes reads | Reads served by the buffer | Hermes requests dropped by the buffer |
|---|---:|---:|---:|---:|---:|---:|
| Baseline | - | 101.1 ns | 1,238,451 | - | - | - |
| Hermes-O | +1.07% | 95.6 ns | 1,308,256 | 69,794 | - | - |
| Hermes-O + buffer | +1.62% | 94.4 ns | 1,293,525 | 66,917 | 11,836 | 1,735 |

About 18% of the lines of unused Hermes reads are read again later and found
in the buffer. The gain is optimistic, because a hit costs no DRAM time.

## Checks

- Memory controller tester: all 17 scenarios pass, including the 3 new ones
  (`buffer_hit`, `buffer_drops_hermes`, `buffer_evicts`). In `buffer_hit`, a
  read served by the buffer takes 15 ns, and a read from DRAM takes 57 ns. The
  two misroute runs panic as expected.
- With the buffer off, nothing changes. `reg_mcf_O` repeats the command of
  `2026-11-22_mcf_diagnosis/mcf_O` (TSO, DDR4-2400, threshold -17), and all
  1680 statistics the two runs share are identical. `mcf_O` repeats the
  partner's final-setting run, and all 1733 shared statistics are identical.
- With the buffer on, the four self-checking programs (pointer chase, scan,
  squash, store) give the same output and instruction count as without
  Hermes. This holds in two settings: TSO with a Hermes request for every
  load, and the final setting with POPET.
- The Hermes outcomes add up, except for one request in some runs. This also
  happens without the buffer (`mcf_O`). It comes from the statistics reset
  after warmup and from requests still in flight at the end. The tester waits
  for every request before it dumps its statistics, and there they match
  exactly.

## Files

- `run_buffer.sh`: the runs and the checks, run from `m5out/buffer_1203`
- `check_outcomes.py`: the Hermes outcomes of each run, including the buffer
- `same_stats.py`: compares every statistic two runs share, except host ones
- `mcf_table.py`: the mcf table above
- `summary.txt`: the output of all checks
- `tester.txt`: the tester results
- One folder per run with `stats.txt` and `config.ini`, plus `program.out` for
  the test programs, and one log per run
