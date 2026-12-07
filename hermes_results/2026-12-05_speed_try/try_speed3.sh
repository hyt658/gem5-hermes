#!/bin/bash
# Third part: peak memory of bwaves_s measured on the binary itself, roms_s
# with an unlimited stack, and whether lbm_r also stops in gem5 when given
# its obstacle file.
O=~/gem5/m5out/speed_try
exec >> $O/run3.log 2>&1
ulimit -c 0
S=~/spec2017/benchspec/CPU
R=run_base_refspeed_mytest-m64.0000

echo "== native bwaves_s, 150 s"
cd $S/603.bwaves_s/run/$R
/usr/bin/time -v timeout 150 ./speed_bwaves_base.mytest-m64 bwaves_1 < bwaves_1.in \
    > $O/bwaves_s.native2.out 2> $O/bwaves_s.native2.err
grep -h "Maximum resident\|Exit status\|Elapsed" $O/bwaves_s.native2.err

echo "== native roms_s, stack unlimited, 150 s"
cd $S/654.roms_s/run/$R
(ulimit -s unlimited; /usr/bin/time -v timeout 150 ./sroms_base.mytest-m64 < ocean_benchmark3.in \
    > $O/roms_s.native2.out 2> $O/roms_s.native2.err)
grep -h "Maximum resident\|Exit status\|Elapsed" $O/roms_s.native2.err
tail -3 $O/roms_s.native2.out

echo "== gem5 lbm_r with the obstacle file"
RR=$S/519.lbm_r/run/run_base_refrate_mytest-m64.0000
cd $RR
timeout 600 ~/gem5/build/X86/gem5.opt -d $O/g5_lbm_r_of ~/gem5/configs/hermes/se_hermes.py \
    --mem-size=8GB --fast-forward=20000000 --warmup=100000 --max-insts=1000000 \
    --no-tso --dram=ddr4_3200_1r8b --options="3000 reference.dat 0 0 100_100_130_ldc.of" \
    $RR/lbm_r_base.mytest-m64 > $O/g5_lbm_r_of.log 2>&1
echo "exit=$?"
grep -h "Exiting @\|switching cpus" $O/g5_lbm_r_of.log
tail -4 $O/g5_lbm_r_of/program.out
ls -la $RR/100_100_130_ldc.of $S/619.lbm_s/run/$R/200_200_260_ldc.of
echo ALL_DONE3
