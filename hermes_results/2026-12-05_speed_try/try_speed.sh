#!/bin/bash
# Can the SPECspeed versions of lbm, bwaves, and roms run? Build bwaves_s and
# roms_s, then run each speed program natively for 90 s to see its memory use,
# then start each one in gem5 for a few instructions. Outputs in
# ~/gem5/m5out/speed_try.
O=~/gem5/m5out/speed_try
mkdir -p $O
exec >> $O/run.log 2>&1
ulimit -c 0
S=~/spec2017/benchspec/CPU

# 1. build
(cd ~/spec2017 && source shrc &&
 runcpu --config=sample-gcc-linux-x86 --action=runsetup --size=ref \
     --tune=base 619.lbm_s 603.bwaves_s 654.roms_s)
echo "runcpu exit=$?"
for b in 619.lbm_s 603.bwaves_s 654.roms_s; do
    echo "== $b"
    ls -la $S/$b/run/run_base_refspeed_mytest-m64.0000/
    grep -v '^-[CEuNr]' $S/$b/run/run_base_refspeed_mytest-m64.0000/speccmds.cmd
done

# 2. native, 90 s each, peak memory
R=run_base_refspeed_mytest-m64.0000
native() {
    local name=$1 dir=$2; shift 2
    cd $dir || return
    echo "== native $name"
    /usr/bin/time -v timeout 90 "$@" > $O/$name.native.out 2> $O/$name.native.err
    grep -h "Maximum resident\|Exit status\|Elapsed" $O/$name.native.err
    tail -3 $O/$name.native.out
}
native lbm_s $S/619.lbm_s/run/$R ./lbm_s_base.mytest-m64 2000 reference.dat 0 0 200_200_260_ldc.of
native bwaves_s $S/603.bwaves_s/run/$R sh -c './bwaves_s_base.mytest-m64 bwaves_1 < bwaves_1.in'
native roms_s $S/654.roms_s/run/$R sh -c './roms_s_base.mytest-m64 < ocean_benchmark3.in.x'
echo NATIVE_DONE
