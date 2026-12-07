#!/bin/bash
# Hermes-O with the buffer of unused Hermes reads, final setting, on the six
# programs besides mcf, with the partner's commands. Compared with his
# baselines and Hermes-O runs (the rebuilt baselines match his in every
# statistic). Outputs in ~/gem5/m5out/buffer_1205.
O=~/gem5/m5out/buffer_1205
mkdir -p $O
exec >> $O/run.log 2>&1
ulimit -c 0
S=~/spec2017/benchspec/CPU
R=run_base_refrate_mytest-m64.0000
G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
COMMON="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000"
FLAGS="--no-tso --dram=ddr4_3200_1r8b --hermes --popet --popet-threshold=5 --hermes-buffer"
GRAPH="-f /home/ec2-user/gap_graphs/kron20.sg"
run() {
    local name=$1 cwd=$2 bin=$3 opts=$4 inp=$5
    cd "$cwd" || { echo "$name no_cwd" >> $O/done.txt; return; }
    local start=$(date +%s)
    $G -d $O/$name $CFG $COMMON $FLAGS --options="$opts" --input="$inp" \
        $bin > $O/$name.log 2>&1
    echo "$name exit=$? $(( $(date +%s) - start ))s" >> $O/done.txt
}
run lbm_O_popet_buf $S/519.lbm_r/run/$R $S/519.lbm_r/run/$R/lbm_r_base.mytest-m64 \
    "3000 reference.dat 0 0" "" &
run bwaves_O_popet_buf $S/503.bwaves_r/run/$R $S/503.bwaves_r/run/$R/bwaves_r_base.mytest-m64 \
    "bwaves_1" "bwaves_1.in" &
run roms_O_popet_buf $S/554.roms_r/run/$R $S/554.roms_r/run/$R/roms_r_base.mytest-m64 \
    "" "ocean_benchmark2.in.x" &
run bfs_O_popet_buf ~/gapbs ~/gapbs/bfs "$GRAPH -n 128" "" &
run pr_O_popet_buf ~/gapbs ~/gapbs/pr "$GRAPH -n 4 -i 20" "" &
run cc_O_popet_buf ~/gapbs ~/gapbs/cc "$GRAPH -n 128" "" &
wait

# base, Hermes-O (partner) and Hermes-O + buffer per program
T=~/gem5/hermes_results/2026-12-03_hermes_buffer/mcf_table.py
H=~/gem5/hermes_results
for p in lbm bwaves roms; do
    echo "== $p"
    python3 $T $H/2026-11-20_github_verify/${p}_base_final \
        $H/2026-11-20_github_verify/${p}_O_popet_final $O/${p}_O_popet_buf
done > $O/table.txt 2>&1
for p in bfs pr cc; do
    echo "== $p"
    python3 $T $H/2026-11-21_gap_spp/${p}_base_final \
        $H/2026-11-21_gap_spp/${p}_O_popet_final $O/${p}_O_popet_buf
done >> $O/table.txt 2>&1
echo ALL_DONE > $O/done
