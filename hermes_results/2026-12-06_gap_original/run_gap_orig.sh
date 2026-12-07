#!/bin/bash
# GAP (bfs, pr, cc) in the original setting (TSO, gem5's DDR4-2400 with two
# ranks of 16 banks, threshold -17), with the same configs as the SPEC runs in
# 2026-11-17_spec_matrix and 2026-11-17_extensions, so the original setting
# covers the same seven programs as the final setting.
# lbm_O_popet is a regression run: it must match
# 2026-11-17_spec_matrix/lbm_O_popet, which was built from older code.
# Outputs in ~/gem5/m5out/gap_orig_1206.
O=~/gem5/m5out/gap_orig_1206
mkdir -p $O
exec >> $O/run.log 2>&1
ulimit -c 0
G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
COMMON="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000"
GRAPH="-f /home/ec2-user/gap_graphs/kron20.sg"
S=/home/ec2-user/spec2017/benchspec/CPU/519.lbm_r/run/run_base_refrate_mytest-m64.0000
JOBS=7
export G CFG COMMON O

run_one() {
    IFS='|' read -r name cwd bin opts inp flags <<< "$1"
    [ -s $O/$name/stats.txt ] && return
    cd "$cwd" || { echo "$name no_cwd" >> $O/done.txt; return; }
    local start=$(date +%s)
    $G -d $O/$name $CFG $COMMON $flags --options="$opts" --input="$inp" \
        $bin > $O/$name.log 2>&1
    echo "$name exit=$? $(( $(date +%s) - start ))s" >> $O/done.txt
}
export -f run_one

{
    echo "lbm_O_popet|$S|$S/lbm_r_base.mytest-m64|3000 reference.dat 0 0||--hermes --popet"
    for c in "base|" "O_popet|--hermes --popet" \
             "P_popet|--hermes --popet --issue-latency=18" \
             "O_popet_st|--hermes --popet --hermes-stores"; do
        cname=${c%%|*}; cflags=${c#*|}
        echo "bfs_$cname|/home/ec2-user/gapbs|/home/ec2-user/gapbs/bfs|$GRAPH -n 128||$cflags"
        echo "pr_$cname|/home/ec2-user/gapbs|/home/ec2-user/gapbs/pr|$GRAPH -n 4 -i 20||$cflags"
        echo "cc_$cname|/home/ec2-user/gapbs|/home/ec2-user/gapbs/cc|$GRAPH -n 128||$cflags"
    done
} | xargs -P $JOBS -I{} bash -c 'run_one "$@"' _ {}
echo ALL_DONE > $O/done
