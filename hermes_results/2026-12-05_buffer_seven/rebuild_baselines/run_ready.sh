#!/bin/bash
# Build lbm_r (C only, no Fortran needed), then rerun the final-setting
# baselines of every program whose binary exists, with the partner's exact
# commands, and compare them with his runs. Outputs in ~/gem5/m5out/rebuild_1205.
#   bash run_ready.sh [program ...]     (default: lbm bfs pr cc)
O=~/gem5/m5out/rebuild_1205
mkdir -p $O
exec >> $O/run.log 2>&1
ulimit -c 0
S=~/spec2017/benchspec/CPU
R=run_base_refrate_mytest-m64.0000
PROGS=${*:-lbm bfs pr cc}

for p in $PROGS; do
    case $p in
        lbm) b=519.lbm_r ;; bwaves) b=503.bwaves_r ;; roms) b=554.roms_r ;;
        *) continue ;;
    esac
    if [ ! -s $S/$b/run/$R/${p}_r_base.mytest-m64 ]; then
        (cd ~/spec2017 && source shrc &&
         runcpu --config=sample-gcc-linux-x86 --action=runsetup --size=ref \
             --tune=base $b)
        echo "runcpu $b exit=$?"
    fi
done

G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
COMMON="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000"
FINAL="--no-tso --dram=ddr4_3200_1r8b"
GRAPH="-f /home/ec2-user/gap_graphs/kron20.sg"
run() {
    local name=$1 cwd=$2 bin=$3 opts=$4 inp=$5
    if [ ! -s "$bin" ]; then
        echo "$name no_binary" >> $O/done.txt
        return
    fi
    cd "$cwd" || { echo "$name no_cwd" >> $O/done.txt; return; }
    local start=$(date +%s)
    $G -d $O/$name $CFG $COMMON $FINAL --options="$opts" --input="$inp" \
        $bin > $O/$name.log 2>&1
    echo "$name exit=$? $(( $(date +%s) - start ))s" >> $O/done.txt
}
for p in $PROGS; do
    case $p in
        lbm) run lbm_base_final $S/519.lbm_r/run/$R \
                 $S/519.lbm_r/run/$R/lbm_r_base.mytest-m64 "3000 reference.dat 0 0" "" & ;;
        bwaves) run bwaves_base_final $S/503.bwaves_r/run/$R \
                 $S/503.bwaves_r/run/$R/bwaves_r_base.mytest-m64 "bwaves_1" "bwaves_1.in" & ;;
        roms) run roms_base_final $S/554.roms_r/run/$R \
                 $S/554.roms_r/run/$R/roms_r_base.mytest-m64 "" "ocean_benchmark2.in.x" & ;;
        bfs) run bfs_base_final ~/gapbs ~/gapbs/bfs "$GRAPH -n 128" "" & ;;
        pr) run pr_base_final ~/gapbs ~/gapbs/pr "$GRAPH -n 4 -i 20" "" & ;;
        cc) run cc_base_final ~/gapbs ~/gapbs/cc "$GRAPH -n 128" "" & ;;
    esac
done
wait

# compare every shared statistic with the partner's runs
CMP=~/gem5/hermes_results/2026-12-03_hermes_buffer/same_stats.py
for p in $PROGS; do
    case $p in
        lbm|bwaves|roms) ref=~/gem5/hermes_results/2026-11-20_github_verify ;;
        *) ref=~/gem5/hermes_results/2026-11-21_gap_spp ;;
    esac
    [ -s $O/${p}_base_final/stats.txt ] &&
        python3 $CMP $ref/${p}_base_final $O/${p}_base_final >> $O/compare.txt 2>&1
done
echo "DONE $PROGS" >> $O/done
