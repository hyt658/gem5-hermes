# Buffer of unused Hermes reads on all seven programs (2026-12-05)

`2026-12-03_hermes_buffer` added the buffer and measured it on mcf. These runs
measure it on the other six programs in the final setting
(`--no-tso --dram=ddr4_3200_1r8b --hermes --popet --popet-threshold=5`, plus
`--hermes-buffer`), with 1B instructions of fast-forward, 20M of warmup and
50M measured. The binary is the same as in `2026-12-03_hermes_buffer`.

## Rebuilt programs

The programs were rebuilt on our server at the partner's paths:

- lbm_r, bwaves_r and roms_r with `runcpu --action=runsetup` and
  `sample-gcc-linux-x86.cfg`. The Fortran programs needed
  `libgfortran-static`.
- GAP at commit 941462c with the build command in `2026-11-21_gap_spp`, and
  the graph with `converter -g20 -k16 -b kron20.sg`.

`rebuild_baselines/` reruns the six final-setting baselines with the partner's
commands. All statistics they share with his runs are identical
(`rebuild_baselines/compare.txt`). So the table uses his baselines and his
Hermes-O runs from `2026-11-20_github_verify` and `2026-11-21_gap_spp`.

The partner's lbm command, used here too, leaves out the obstacle file
`100_100_130_ldc.of` of the official refrate command.

## IPC gain

| Program | Hermes-O | Hermes-O + buffer | Unused Hermes reads | Reads served by the buffer |
|---|---:|---:|---:|---:|
| lbm | +5.00% | +4.99% | 986 | 976 |
| bwaves | +4.10% | +4.10% | 22 | 22 |
| roms | +0.92% | +0.99% | 3 | 1 |
| mcf | +1.07% | +1.62% | 66,917 | 11,836 |
| bfs | +3.41% | +3.75% | 9,498 | 8,817 |
| pr | +4.56% | +5.66% | 16,257 | 14,076 |
| cc | +7.72% | +7.89% | 39,651 | 3,042 |
| SPEC geomean | +2.76% | +2.91% | | |
| GAP geomean | +5.21% | +5.75% | | |
| All seven | +3.80% | +4.12% | | |

mcf is from `2026-12-03_hermes_buffer`. The unused reads and buffer hits are
from the runs with the buffer. In bfs and pr most unused Hermes reads are
read again later, so their regular reads came after the Hermes read had
finished. In cc only 8% are, so most of its unused reads are false
positives.

The gain is optimistic, mainly because a write does not clear the line from
the buffer (as in the authors' code). The set index is the line address
modulo the number of sets, not the authors' hash.

## Files

- `run_buffer6.sh`: the six runs and `table.txt`
- `table.txt`: base, Hermes-O and Hermes-O + buffer for each program
- `rebuild_baselines/`: `rebuild.sh` and `run_ready.sh` (builds and baselines),
  `compare.txt`, and build logs (`build_try1.log` failed on a variable name
  clash with SPEC's `shrc`, `build.log` on the missing `libgfortran.a`)
- One folder per run with `stats.txt` and `config.ini`, and one log per run
