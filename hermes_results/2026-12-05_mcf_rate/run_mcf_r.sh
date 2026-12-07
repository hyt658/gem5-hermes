#!/bin/bash
# 505.mcf_r (rate version, refrate input) next to the 605.mcf_s runs we
# already have: baseline and Hermes-O in the original setting (TSO, DDR4-2400,
# threshold -17) and in the final setting (no TSO limit, DDR4-3200 1R8B,
# threshold +5). Same run lengths as mcf_s. Outputs in ~/gem5/m5out/mcf_r_1206.
O=~/gem5/m5out/mcf_r_1206
mkdir -p $O
exec >> $O/run.log 2>&1
ulimit -c 0
B=505.mcf_r
S=~/spec2017/benchspec/CPU
R=$S/$B/run/run_base_refrate_mytest-m64.0000
BIN=$R/mcf_r_base.mytest-m64

if [ ! -s $BIN ]; then
    (cd ~/spec2017 && source shrc &&
     runcpu --config=sample-gcc-linux-x86 --action=runsetup --size=ref \
         --tune=base $B)
    echo "runcpu exit=$?"
fi
if [ ! -s $BIN ]; then
    echo BUILD_FAILED > $O/done
    exit 1
fi
grep -v '^-[CEuNr]' $R/speccmds.cmd

G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
COMMON="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000 --options=inp.in"
FINAL="--no-tso --dram=ddr4_3200_1r8b"
run() {
    local name=$1; shift
    cd $R || return
    local start=$(date +%s)
    $G -d $O/$name $CFG $COMMON "$@" $BIN > $O/$name.log 2>&1
    echo "$name exit=$? $(( $(date +%s) - start ))s" >> $O/done.txt
}
run mcf_r_base &
run mcf_r_O --hermes --popet &
run mcf_r_base_final $FINAL &
run mcf_r_O_final $FINAL --hermes --popet --popet-threshold=5 &
wait

T=~/gem5/hermes_results/2026-12-03_hermes_buffer/mcf_table.py
{
    echo "== original setting"
    python3 $T $O/mcf_r_base $O/mcf_r_O
    echo "== final setting"
    python3 $T $O/mcf_r_base_final $O/mcf_r_O_final
} > $O/table.txt 2>&1
echo ALL_DONE > $O/done
