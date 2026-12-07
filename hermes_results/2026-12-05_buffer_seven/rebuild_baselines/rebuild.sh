#!/bin/bash
# Rebuild lbm_r, bwaves_r, roms_r and GAP (bfs, pr, cc) on this server at the
# partner's paths, then rerun the six final-setting baselines with his exact
# commands, so they can be compared with 2026-11-20_github_verify and
# 2026-11-21_gap_spp. Outputs go to ~/gem5/m5out/rebuild_1205.
O=~/gem5/m5out/rebuild_1205
mkdir -p $O
exec > $O/build.log 2>&1
ulimit -c 0
S=~/spec2017/benchspec/CPU
BENCHES="519.lbm_r 503.bwaves_r 554.roms_r"

# 1. SPEC rate binaries and run dirs (binary copied into the run dir)
cd ~/spec2017 && source shrc
runcpu --config=sample-gcc-linux-x86 --action=runsetup --size=ref \
    --tune=base $BENCHES
echo "runcpu exit=$?"
for b in $BENCHES; do
    ls -la $S/$b/run/run_base_refrate_mytest-m64.0000/
done

# 2. GAP at the partner's commit, built for baseline x86-64
cd ~
[ -d gapbs ] || git clone https://github.com/sbeamer/gapbs.git
cd ~/gapbs && git checkout 941462c
make SERIAL=1 \
    CXX_FLAGS="-std=c++11 -O3 -march=x86-64 -mtune=generic -static" \
    bfs pr cc converter
echo "make exit=$?"
mkdir -p ~/gap_graphs
[ -f ~/gap_graphs/kron20.sg ] || ./converter -g20 -k16 -b ~/gap_graphs/kron20.sg
echo "converter exit=$?"
ls -la ~/gap_graphs

missing=0
for f in $S/519.lbm_r/run/run_base_refrate_mytest-m64.0000/lbm_r_base.mytest-m64 \
         $S/503.bwaves_r/run/run_base_refrate_mytest-m64.0000/bwaves_r_base.mytest-m64 \
         $S/554.roms_r/run/run_base_refrate_mytest-m64.0000/roms_r_base.mytest-m64 \
         ~/gapbs/bfs ~/gapbs/pr ~/gapbs/cc ~/gap_graphs/kron20.sg; do
    [ -s $f ] || { echo "MISSING $f"; missing=1; }
done
if [ $missing = 1 ]; then
    echo BUILD_FAILED > $O/done
    exit 1
fi
echo BUILD_DONE

# 3. The six baselines, with the partner's commands
G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
COMMON="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000"
FINAL="--no-tso --dram=ddr4_3200_1r8b"
run() {
    local name=$1 cwd=$2 bin=$3 opts=$4 inp=$5
    cd "$cwd" || { echo "$name no_cwd" >> $O/done.txt; return; }
    local start=$(date +%s)
    $G -d $O/$name $CFG $COMMON $FINAL --options="$opts" --input="$inp" \
        $bin > $O/$name.log 2>&1
    echo "$name exit=$? $(( $(date +%s) - start ))s" >> $O/done.txt
}
R=run_base_refrate_mytest-m64.0000
run lbm_base_final $S/519.lbm_r/run/$R $S/519.lbm_r/run/$R/lbm_r_base.mytest-m64 \
    "3000 reference.dat 0 0" "" &
run bwaves_base_final $S/503.bwaves_r/run/$R $S/503.bwaves_r/run/$R/bwaves_r_base.mytest-m64 \
    "bwaves_1" "bwaves_1.in" &
run roms_base_final $S/554.roms_r/run/$R $S/554.roms_r/run/$R/roms_r_base.mytest-m64 \
    "" "ocean_benchmark2.in.x" &
run bfs_base_final ~/gapbs ~/gapbs/bfs "-f /home/ec2-user/gap_graphs/kron20.sg -n 128" "" &
run pr_base_final ~/gapbs ~/gapbs/pr "-f /home/ec2-user/gap_graphs/kron20.sg -n 4 -i 20" "" &
run cc_base_final ~/gapbs ~/gapbs/cc "-f /home/ec2-user/gap_graphs/kron20.sg -n 128" "" &
wait

# 4. Compare every shared statistic with the partner's runs
CMP=~/gem5/hermes_results/2026-12-03_hermes_buffer/same_stats.py
for b in lbm bwaves roms; do
    echo "== $b"
    python3 $CMP ~/gem5/hermes_results/2026-11-20_github_verify/${b}_base_final $O/${b}_base_final
done > $O/compare.txt 2>&1
for b in bfs pr cc; do
    echo "== $b"
    python3 $CMP ~/gem5/hermes_results/2026-11-21_gap_spp/${b}_base_final $O/${b}_base_final
done >> $O/compare.txt 2>&1
echo ALL_DONE > $O/done
