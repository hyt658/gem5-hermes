# LLC MPKI of the other SPEC CPU2017 programs (11/30)

Baseline only (no Hermes), final setting `--no-tso --dram=ddr4_3200_1r8b`.
Each run is 1B instructions of fast-forward, 20M of warmup and 50M measured,
the same window as the main results. Commands are in `benches_mpki.txt`.

LLC MPKI = `system.l3.demandMisses::total` / 50M measured instructions x 1000.

| Program | LLC MPKI |
|---|---:|
| cactuBSSN_s | 1.04 |
| perlbench_s | 0.64 |
| gcc_s | 0.47 |
| nab_s | 0.09 |
| fotonik3d_r | 0.04 |
| leela_s | 0.02 |
| xalancbmk_s | fails: gem5 O3 assertion (`timebuf.hh:54`) |
| omnetpp_r | fails at startup in syscall-emulation mode |

For comparison, the seven programs we use have 4.0 (roms) to 35.7 (pr) LLC MPKI.
Like the paper, we only evaluate programs with at least 3 LLC MPKI, so none of
these are used.

`gcc_s` needs `-nostdinc` in SE mode; `benches_mpki.txt` has the command that
produced these stats. Failed runs are not included.
