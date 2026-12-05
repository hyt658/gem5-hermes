# Benchmarks

How to build and run every program in our results. All runs use
`configs/hermes/se_hermes.py` in syscall-emulation (SE) mode. Each run line
in the `benches*.txt` files is `name|run dir|binary|options|stdin file`, and
`2026-11-17_spec_matrix/final_matrix.sh` runs every line with every config.

The main results use 1B instructions of fast-forward, 20M of warmup and 50M
measured:

```
gem5.opt -d <out> configs/hermes/se_hermes.py --mem-size=8GB \
  --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000 \
  <config flags> --options="<options>" --input="<stdin file>" <binary>
```

The final config flags are `--no-tso --dram=ddr4_3200_1r8b` for the baseline,
plus `--hermes --popet --popet-threshold=5` for Hermes-O and also
`--issue-latency=18` for Hermes-P.

## Microbenchmarks (ours)

Source in `tests/test-progs/hermes/`. They use no libc and a gem5 pseudo
instruction, so they only run in gem5. Build each one with:

```
gcc -O2 -static -nostdlib -fno-stack-protector -o <name> <name>.c
```

| Program | What it checks |
|---|---|
| `pointer_chase.c` | Shuffled linked list larger than the LLC: almost every load goes off-chip |
| `scan_test.c` | In-order scan: 1 in 8 loads misses, all with the same PC; also prefetch/Hermes races |
| `squash_test.c` | Squashed loads that sent a Hermes request still return correct data |
| `store_test.c` | Loads to lines with in-flight or dirty stores get the newest data |

## SPEC CPU2017

SPEC CPU2017 is licensed, so its sources, binaries and inputs are not in this
repository. With a SPEC installation, build the `base` binaries for x86-64
(`-m64`) and run them from SPEC's own run directories with
these commands (SPEC's reference inputs):

| Program | Binary | Options | stdin |
|---|---|---|---|
| mcf (used) | `605.mcf_s` `mcf_s` | `inp.in` | |
| lbm (used) | `519.lbm_r` `lbm_r` | `3000 reference.dat 0 0` | |
| bwaves (used) | `503.bwaves_r` `bwaves_r` | `bwaves_1` | `bwaves_1.in` |
| roms (used) | `554.roms_r` `roms_r` | | `ocean_benchmark2.in.x` |
| cactuBSSN | `607.cactuBSSN_s` `cactuBSSN_s` | `spec_ref.par` | |
| perlbench | `600.perlbench_s` `perlbench_s` | `-I./lib checkspam.pl 2500 5 25 11 150 1 1 1 1` | |
| gcc | `602.gcc_s` `sgcc` | `-nostdinc gcc-pp.c -O5 -fipa-pta -o /tmp/gcc-pp.s` | |
| nab | `644.nab_s` `nab_s` | `3j1n 20140317 220` | |
| fotonik3d | `549.fotonik3d_r` `fotonik3d_r` | | |
| leela | `641.leela_s` `leela_s` | `ref.sgf` | |
| xalancbmk | `623.xalancbmk_s` `xalancbmk_s` | `-v t5.xml xalanc.xsl` | |
| omnetpp | `520.omnetpp_r` `omnetpp_r` | `-c General -r 0` | |

Notes:

- We use the `_r` builds of lbm, bwaves and roms because the `_s` floating-point
  builds use OpenMP and fail in SE mode. bwaves needs a static libgfortran.
- gcc needs `-nostdinc` in SE mode.
- xalancbmk stops with a gem5 O3 assertion and omnetpp fails at startup in SE
  mode, so neither has results.
- Only the four programs marked "used" have at least 3 LLC MPKI. See
  `2026-11-30_mpki` for the others and `2026-12-02_cactubssn` for cactuBSSN.
- Exact run lines with our paths: `2026-11-17_spec_matrix/benches.txt`,
  `2026-11-30_mpki/benches_mpki.txt`, `2026-12-02_cactubssn/benches_cactu.txt`.
  The mcf line is in `configs/hermes/run_popet.sh`.

## GAP (bfs, pr, cc)

GAP Benchmark Suite (https://github.com/sbeamer/gapbs), commit 941462c,
built for baseline x86-64 because gem5 does not implement `pcmpeqq`, which the
optimized `mt19937` uses:

```
make SERIAL=1 CXX_FLAGS="-std=c++11 -O3 -march=x86-64 -mtune=generic -static" bfs pr cc
```

The graph is a Kronecker graph with 2^20 vertices, in GAP's serialized format
(`kron20.sg`).
Run lines are in `2026-11-21_gap_spp/benches_gap.txt`:

| Program | Options |
|---|---|
| bfs | `-f kron20.sg -n 128` |
| pr | `-f kron20.sg -n 4 -i 20` |
| cc | `-f kron20.sg -n 128` |
