#!/bin/bash
# 607.cactuBSSN_s in both settings, so it can join the other seven programs.
# Same run lengths as the others (1B fast-forward, 20M warmup, 50M measured).
# The SPECspeed binary needs about 5 GB, so only two runs fit in 15 GB at once.
# cactuBSSN writes gxx.xl and gxy.xl into its working directory, so each run
# gets its own directory under m5out with a copy of spec_ref.par, and the
# SPEC run directory is left untouched.
# base_final runs first: its LLC MPKI decides whether cactuBSSN is kept.
# BOP runs are not here: they need bop_phase_fix.diff and a rebuild.
# Outputs in ~/gem5/m5out/cactu_1206.
O=~/gem5/m5out/cactu_1206
mkdir -p $O
exec >> $O/run.log 2>&1
ulimit -c 0
G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
BIN=/home/ec2-user/spec2017/benchspec/CPU/607.cactuBSSN_s/build/build_base_mytest-m64.0000/cactuBSSN_s
PAR=/home/ec2-user/spec2017/benchspec/CPU/607.cactuBSSN_s/run/run_base_refspeed_mytest-m64.0000/spec_ref.par
COMMON="--mem-size=8GB --fast-forward=1000000000 --warmup=20000000 --max-insts=50000000"
FIN="--no-tso --dram=ddr4_3200_1r8b"
HO="--hermes --popet"
HF="--hermes --popet --popet-threshold=5"
JOBS=2
export G CFG BIN PAR COMMON O

run_one() {
    IFS='|' read -r name flags <<< "$1"
    [ -s $O/$name/stats.txt ] && return
    local wd=$O/wd/$name
    mkdir -p $wd && cp $PAR $wd/ && cd $wd || { echo "$name no_wd" >> $O/done.txt; return; }
    local start=$(date +%s)
    $G -d $O/$name $CFG $COMMON $flags --options="spec_ref.par" --input="" \
        $BIN > $O/$name.log 2>&1
    echo "$name exit=$? $(( $(date +%s) - start ))s" >> $O/done.txt
}
export -f run_one

{
    echo "cactu_base_final|$FIN"
    echo "cactu_O_popet_final|$FIN $HF"
    echo "cactu_base|"
    echo "cactu_O_popet|$HO"
    echo "cactu_O_popet_st_final|$FIN $HF --hermes-stores"
    echo "cactu_O_popet_buf|$FIN $HF --hermes-buffer"
    echo "cactu_base_spp_final|$FIN --prefetcher=spp"
    echo "cactu_O_popet_spp_final|$FIN $HF --prefetcher=spp"
    echo "cactu_O_popet_st|$HO --hermes-stores"
} | xargs -P $JOBS -I{} bash -c 'run_one "$@"' _ {}
echo ALL_DONE > $O/done
