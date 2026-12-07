#!/bin/bash
# Second part: native memory of bwaves_s and roms_s (correct binary names),
# then start each speed program in gem5 for a few million instructions.
O=~/gem5/m5out/speed_try
exec >> $O/run2.log 2>&1
ulimit -c 0
S=~/spec2017/benchspec/CPU
R=run_base_refspeed_mytest-m64.0000

native() {
    local name=$1 dir=$2; shift 2
    cd $dir || return
    echo "== native $name"
    /usr/bin/time -v timeout 90 "$@" > $O/$name.native.out 2> $O/$name.native.err
    grep -h "Maximum resident\|Exit status\|Elapsed" $O/$name.native.err
    tail -3 $O/$name.native.out
}
native bwaves_s $S/603.bwaves_s/run/$R sh -c './speed_bwaves_base.mytest-m64 bwaves_1 < bwaves_1.in'
native roms_s $S/654.roms_s/run/$R sh -c './sroms_base.mytest-m64 < ocean_benchmark3.in'
echo NATIVE_DONE

# gem5: final setting baseline, a short fast-forward and a tiny measurement,
# one at a time, only to see whether each program starts and runs
G=~/gem5/build/X86/gem5.opt
CFG=~/gem5/configs/hermes/se_hermes.py
SHORT="--fast-forward=20000000 --warmup=100000 --max-insts=1000000"
gem5try() {
    local name=$1 dir=$2 mem=$3 bin=$4 opts=$5 inp=$6
    # skip if the native run already used more than 12 GB (host has 15 GB)
    local rss=$(grep -h "Maximum resident" $O/$name.native.err 2>/dev/null | awk '{print $NF}')
    if [ -n "$rss" ] && [ "$rss" -gt 12000000 ]; then
        echo "== gem5 $name skipped, native RSS ${rss} kB"
        return
    fi
    cd $dir || return
    echo "== gem5 $name (mem $mem)"
    /usr/bin/time -v timeout 1800 $G -d $O/g5_$name $CFG --mem-size=$mem $SHORT \
        --no-tso --dram=ddr4_3200_1r8b --options="$opts" --input="$inp" $bin \
        > $O/g5_$name.log 2> $O/g5_$name.time
    grep -h "Maximum resident\|Exit status\|Elapsed" $O/g5_$name.time
    grep -h -i "fatal\|panic\|error\|abort\|switching cpus\|Exiting @" $O/g5_$name.log | head -8
    tail -5 $O/g5_$name/program.out 2>/dev/null
}
gem5try lbm_s $S/619.lbm_s/run/$R 8GB $S/619.lbm_s/run/$R/lbm_s_base.mytest-m64 \
    "2000 reference.dat 0 0 200_200_260_ldc.of" ""
gem5try bwaves_s $S/603.bwaves_s/run/$R 14GB $S/603.bwaves_s/run/$R/speed_bwaves_base.mytest-m64 \
    "bwaves_1" "bwaves_1.in"
gem5try roms_s $S/654.roms_s/run/$R 14GB $S/654.roms_s/run/$R/sroms_base.mytest-m64 \
    "" "ocean_benchmark3.in"
echo ALL_DONE
