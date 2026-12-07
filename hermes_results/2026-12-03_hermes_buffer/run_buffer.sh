#!/bin/bash
# Tests of the buffer of unused Hermes reads, and mcf with it in the final
# setting. Run after the build in m5out/buffer_1203 has finished. Everything
# stays inside ~/gem5; outputs go to m5out/buffer_1203
cd ~/gem5
G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
CMP=~/gem5/configs/hermes/compare_runs.py
REG=~/gem5/m5out/handoff/regress.py
O=~/gem5/m5out/buffer_1203
OLD=~/gem5/m5out/mcf_diag_1122
PARTNER=~/gem5/hermes_results/2026-11-20_github_verify
FINAL="--no-tso --dram=ddr4_3200_1r8b"
POPET="--hermes --popet --popet-threshold=5"
MCF=~/spec2017/benchspec/CPU/605.mcf_s
RUN=$MCF/run/run_base_refspeed_mytest-m64.0000
MCFBIN=$MCF/build/build_base_mytest-m64.0000/mcf_s
MCFOPT="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 \
--max-insts=50000000 --options=inp.in"
MAXJ=7
ulimit -c 0
start=$(date +%s)

if ! grep -q "^exit 0" $O/build.log; then
    echo "build failed" > $O/summary.txt
    tail -30 $O/build.log >> $O/summary.txt
    echo DONE > $O/done
    exit 1
fi

mkdir -p $O/bin
for t in pointer_chase squash_test store_test scan_test; do
    gcc -O2 -static -nostdlib -fno-stack-protector -o $O/bin/$t \
        tests/test-progs/hermes/$t.c
done

# at most MAXJ simulations at a time
throttle() {
    while [ "$(jobs -rp | wc -l)" -ge $MAXJ ]; do wait -n; done
}

# run DIR NAME ARGS...: one simulation in the background, started in DIR
run() {
    throttle
    local dir=$1 name=$2
    shift 2
    (cd $dir && $G -d $O/$name "$@" > $O/$name.log 2>&1
     echo "$name: exit $?" > $O/$name.rc) &
}

# 1. mcf first, since it takes the longest: Hermes-O with the buffer, and the
#    same run without it, which must match the partner's 11/20 run
run $RUN mcf_O_buf $CFG $MCFOPT $FINAL $POPET --hermes-buffer $MCFBIN
run $RUN mcf_O $CFG $MCFOPT $FINAL $POPET $MCFBIN

# 2. with the buffer off, the command of the 11/22 mcf diagnosis must give
#    the same statistics
run ~/gem5/m5out/mcf/run reg_mcf_O $CFG $MCFOPT --hermes --popet $MCFBIN

# 3. end-to-end programs with the buffer on, against the same programs
#    without Hermes: TSO with a Hermes request for every load, which leaves
#    many unused Hermes reads, and the final setting with POPET
for t in pointer_chase squash_test store_test scan_test; do
    run $O ${t}_off $CFG $O/bin/$t
    run $O ${t}_buf $CFG $O/bin/$t --hermes --hermes-buffer
    run $O ${t}_final_off $CFG $O/bin/$t $FINAL
    run $O ${t}_final_buf $CFG $O/bin/$t $FINAL $POPET --hermes-buffer
done

# 4. memory controller tester and the two misroute panics, one at a time
for s in hermes_only regular_only hermes_and_regular merge_in_read_queue \
         merge_latency two_hermes regular_then_hermes hermes_finished \
         write_before_merge queue_full write_queue_hit merge_after_write \
         drain_with_hermes drain_with_merge buffer_hit buffer_drops_hermes \
         buffer_evicts; do
    timeout 120 $G -d $O/tester/$s configs/hermes/memctrl_test.py $s \
        > $O/tester_$s.log 2>&1
    echo "$s: exit $?, $(grep -E '^(PASS|FAIL) ' $O/tester_$s.log | tail -1)" \
        >> $O/tester.txt
    grep -E "^(FAIL|system.tester.readLatency)" $O/tester_$s.log \
        >> $O/tester.txt
done
for m in membus cache; do
    timeout 120 $G -d $O/misroute_$m configs/hermes/memctrl_test.py \
        hermes_only --misroute $m > $O/misroute_$m.log 2>&1
    echo "misroute_$m: exit $?, $(grep -m1 'panic: ' $O/misroute_$m.log)" \
        >> $O/tester.txt
done

wait

{
    echo "=== tester"
    cat $O/tester.txt
    echo "=== exit codes"
    cat $O/*.rc
    echo "=== buffer off: same statistics as before"
    python3 $O/same_stats.py $OLD/mcf_O $O/reg_mcf_O
    python3 $O/same_stats.py $PARTNER/mcf_O_popet_final $O/mcf_O
    python3 $REG $PARTNER/mcf_O_popet_final $O/mcf_O
    echo "=== buffer on: same program output and instruction count"
    for t in pointer_chase squash_test store_test scan_test; do
        python3 $CMP $O/${t}_off $O/${t}_buf --skip-perf
        python3 $CMP $O/${t}_final_off $O/${t}_final_buf --skip-perf
    done
    echo "=== program output"
    grep -H . $O/*/program.out | sed "s|$O/||" | grep -v "^mcf"
    echo "=== Hermes outcomes add up"
    python3 $O/check_outcomes.py $O/*_buf $O/mcf_O
    echo "=== mcf, final setting"
    python3 $O/mcf_table.py $PARTNER/mcf_base_final $PARTNER/mcf_O_popet_final \
        $O/mcf_O $O/mcf_O_buf
} >> $O/summary.txt 2>&1

echo "all: $(( $(date +%s) - start ))s" >> $O/summary.txt
echo DONE > $O/done
