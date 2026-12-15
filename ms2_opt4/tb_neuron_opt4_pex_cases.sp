* tb_neuron_opt4_pex_cases.sp -- the 20 selected test cases of the overall-design test
* Derived from tb_neuron_opt4_pex_2n.sp: same model file, VDD = 0.9 V, FO4 load
* (4 x INV, PMOS 3 fins, NMOS 2 fins), 25 ps input rise/fall, 1 ns per step,
* outputs sampled at 0.9 ns into each step. DUT = Calibre xACT 3D extracted neuron_opt4.
* Only the vectors of the results table are applied, instead of the full 243-vector walk.
*
* Sequence: step 0 = all inputs 0, then 32 steps (one per random case,
*   two per edge case: start vector, then end vector). Each edge case's delay is
*   measured on its end step, where exactly one operand changes.
*
* Inputs are 2-bit signed, pin pair (sign, low): -1 = 11, 0 = 00, +1 = 01.
* y = x0*w0 + x1*w1 + b,  z = max(0,y) on z1 z0.
*
* Results (0 = PASS):
*   NFAIL_FUNC   wrong output bits over all steps (high > voh, low < vol)
*   NGLITCH      on edge-case end steps, outputs that must stay constant but cross vmid
*   tpd_cNN_<z><r|f>   delay of case NN, 50% input edge to 50% output edge
*   TPD_Z0_RISE ... TPD_MAX, FMAX_GHZ   worst delays over the selected cases
*   PWR_AVG, E_PER_STEP   average DUT power over this short sequence (not comparable
*                         to the full walk, which has a different switching mix)
*
* Case table:
*    1 Random [x0=-1 w0=+1 x1=+1 w1=0 b=+1]  y=0  z1z0=00  (random, z = 00 group)
*    2 Random [x0=0 w0=0 x1=-1 w1=-1 b=-1]  y=0  z1z0=00  (random, z = 00 group)
*    3 Random [x0=-1 w0=0 x1=-1 w1=0 b=+1]  y=+1  z1z0=01  (random, z = 01 group)
*    4 Random [x0=-1 w0=-1 x1=+1 w1=+1 b=-1]  y=+1  z1z0=01  (random, z = 01 group)
*    5 Random [x0=+1 w0=+1 x1=-1 w1=-1 b=0]  y=+2  z1z0=10  (random, z = 10 group)
*    6 Random [x0=+1 w0=+1 x1=+1 w1=0 b=+1]  y=+2  z1z0=10  (random, z = 10 group)
*    7 Random [x0=-1 w0=-1 x1=-1 w1=-1 b=+1]  y=+3  z1z0=11  (random, z = 11 group)
*    8 Random [x0=+1 w0=+1 x1=+1 w1=+1 b=+1]  y=+3  z1z0=11  (random, z = 11 group)
*    9 Edge   [x0=+1 w0=+1 x1=+1 w1=-1 b=+1] -> [x0=-1 w0=+1 x1=+1 w1=-1 b=+1]  y 1->-1  z1z0 01->00  (multiplier sign flip, ReLU clamps to 0)
*   10 Edge   [x0=-1 w0=+1 x1=+1 w1=-1 b=+1] -> [x0=+1 w0=+1 x1=+1 w1=-1 b=+1]  y -1->1  z1z0 00->01  (reverse of 9, output leaves ReLU clamp)
*   11 Edge   [x0=+1 w0=+1 x1=+1 w1=+1 b=+1] -> [x0=+1 w0=+1 x1=+1 w1=-1 b=+1]  y 3->1  z1z0 11->01  (second multiplier sign flip, carry falls)
*   12 Edge   [x0=+1 w0=+1 x1=+1 w1=+1 b=-1] -> [x0=+1 w0=+1 x1=+1 w1=+1 b=0]  y 1->2  z1z0 01->10  (both output bits toggle, bias 2-bit change)
*   13 Edge   [x0=+1 w0=+1 x1=+1 w1=+1 b=0] -> [x0=+1 w0=+1 x1=+1 w1=+1 b=-1]  y 2->1  z1z0 10->01  (reverse of 12)
*   14 Edge   [x0=-1 w0=+1 x1=+1 w1=+1 b=0] -> [x0=+1 w0=+1 x1=+1 w1=+1 b=0]  y 0->2  z1z0 00->10  (sign flip moves y by 2, z1 rises via carry)
*   15 Edge   [x0=-1 w0=+1 x1=-1 w1=+1 b=-1] -> [x0=-1 w0=+1 x1=+1 w1=+1 b=-1]  y -3->-1  z1z0 00->00  (glitch check, ReLU must hold 00)
*   16 Edge   [x0=0 w0=+1 x1=+1 w1=+1 b=0] -> [x0=0 w0=-1 x1=+1 w1=+1 b=0]  y 1->1  z1z0 01->01  (glitch check, zero gating hides weight flip)
*   17 Worst  [x0=-1 w0=-1 x1=0 w1=+1 b=+1] -> [x0=-1 w0=0 x1=0 w1=+1 b=+1]  y 2->1  z1z0 10->01  (slowest transition overall (TPD_MAX))
*   18 Worst  [x0=+1 w0=-1 x1=-1 w1=+1 b=+1] -> [x0=+1 w0=+1 x1=-1 w1=+1 b=+1]  y -1->1  z1z0 00->01  (slowest z0 rise)
*   19 Worst  [x0=0 w0=+1 x1=0 w1=0 b=+1] -> [x0=+1 w0=+1 x1=0 w1=0 b=+1]  y 1->2  z1z0 01->10  (slowest z1 rise)
*   20 Worst  [x0=-1 w0=-1 x1=-1 w1=+1 b=+1] -> [x0=+1 w0=-1 x1=-1 w1=+1 b=+1]  y 1->-1  z1z0 01->00  (slowest z0 fall)

*** EDIT THIS if needed: FinFET model file that defines nmos_rvt / pmos_rvt
.include '/srv/auto/apps/asap7pdk/2022-fixed/asap7PDK_r1p7/models/hspice/7nm_TT_160803.pm'

.TEMP 25
.option post=2 measform=3 ingold=2 probe
* gear integration: with the default (trap) one sweep run diverged numerically
.option method=gear
.param supply=0.9
.param voh='0.9*supply' vol='0.1*supply' vmid='0.5*supply'

VDD vdd 0 supply
VSS vss 0 0
VDDL vddl 0 supply

* FO4 load: four copies of OUR INV cell, netlist exported from the INV schematic
* (Cadence hspiceD export of ECE555/INV/schematic, transistor prefix changed to m).
* Named INV_LOAD so it does not clash with the INV subckt inside the DUT netlist.
.subckt INV_LOAD in out vdd vss
mxm0 out in vss vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm1 out in vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends INV_LOAD

xld_z0_1 z0 nld_z0_1 vddl vss INV_LOAD
xld_z0_2 z0 nld_z0_2 vddl vss INV_LOAD
xld_z0_3 z0 nld_z0_3 vddl vss INV_LOAD
xld_z0_4 z0 nld_z0_4 vddl vss INV_LOAD
xld_z1_1 z1 nld_z1_1 vddl vss INV_LOAD
xld_z1_2 z1 nld_z1_2 vddl vss INV_LOAD
xld_z1_3 z1 nld_z1_3 vddl vss INV_LOAD
xld_z1_4 z1 nld_z1_4 vddl vss INV_LOAD

*======================================================================
* Stimulus: one PWL per input pin
*======================================================================
Vxs0 xs0 0 PWL(
+ 0n 0  1n 0  1.025n 'supply'  2n 'supply'  2.025n 0
+ 3n 0  3.025n 'supply'  5n 'supply'  5.025n 0  7n 0  7.025n 'supply'
+ 8n 'supply'  8.025n 0  10n 0  10.025n 'supply'  12n 'supply'  12.025n 0
+ 19n 0  19.025n 'supply'  20n 'supply'  20.025n 0  21n 0  21.025n 'supply'
+ 23n 'supply'  23.025n 0  25n 0  25.025n 'supply'  27n 'supply'  27.025n 0
+ 31n 0  31.025n 'supply'  32n 'supply'  32.025n 0
+ )

Vxl0 xl0 0 PWL(
+ 0n 0  1n 0  1.025n 'supply'  2n 'supply'  2.025n 0
+ 3n 0  3.025n 'supply'  23n 'supply'  23.025n 0  25n 0  25.025n 'supply'
+ 29n 'supply'  29.025n 0  30n 0  30.025n 'supply'
+ )

Vws0 ws0 0 PWL(
+ 0n 0  4n 0  4.025n 'supply'  5n 'supply'  5.025n 0
+ 7n 0  7.025n 'supply'  8n 'supply'  8.025n 0  24n 0  24.025n 'supply'
+ 26n 'supply'  26.025n 0  27n 0  27.025n 'supply'  28n 'supply'  28.025n 0
+ 31n 0  31.025n 'supply'
+ )

Vwl0 wl0 0 PWL(
+ 0n 0  1n 0  1.025n 'supply'  2n 'supply'  2.025n 0
+ 4n 0  4.025n 'supply'  26n 'supply'  26.025n 0  27n 0  27.025n 'supply'
+ )

Vxs1 xs1 0 PWL(
+ 0n 0  2n 0  2.025n 'supply'  4n 'supply'  4.025n 0
+ 5n 0  5.025n 'supply'  6n 'supply'  6.025n 0  7n 0  7.025n 'supply'
+ 8n 'supply'  8.025n 0  21n 0  21.025n 'supply'  22n 'supply'  22.025n 0
+ 27n 0  27.025n 'supply'  29n 'supply'  29.025n 0  31n 0  31.025n 'supply'
+ )

Vxl1 xl1 0 PWL(
+ 0n 0  1n 0  1.025n 'supply'  25n 'supply'  25.025n 0
+ 27n 0  27.025n 'supply'  29n 'supply'  29.025n 0  31n 0  31.025n 'supply'
+ )

Vws1 ws1 0 PWL(
+ 0n 0  2n 0  2.025n 'supply'  3n 'supply'  3.025n 0
+ 5n 0  5.025n 'supply'  6n 'supply'  6.025n 0  7n 0  7.025n 'supply'
+ 8n 'supply'  8.025n 0  9n 0  9.025n 'supply'  13n 'supply'  13.025n 0
+ 14n 0  14.025n 'supply'  15n 'supply'  15.025n 0
+ )

Vwl1 wl1 0 PWL(
+ 0n 0  2n 0  2.025n 'supply'  3n 'supply'  3.025n 0
+ 4n 0  4.025n 'supply'  6n 'supply'  6.025n 0  7n 0  7.025n 'supply'
+ 29n 'supply'  29.025n 0  31n 0  31.025n 'supply'
+ )

Vbs bs 0 PWL(
+ 0n 0  2n 0  2.025n 'supply'  3n 'supply'  3.025n 0
+ 4n 0  4.025n 'supply'  5n 'supply'  5.025n 0  15n 0  15.025n 'supply'
+ 16n 'supply'  16.025n 0  18n 0  18.025n 'supply'  19n 'supply'  19.025n 0
+ 21n 0  21.025n 'supply'  23n 'supply'  23.025n 0
+ )

Vbl bl 0 PWL(
+ 0n 0  1n 0  1.025n 'supply'  5n 'supply'  5.025n 0
+ 6n 0  6.025n 'supply'  16n 'supply'  16.025n 0  18n 0  18.025n 'supply'
+ 19n 'supply'  19.025n 0  21n 0  21.025n 'supply'  23n 'supply'  23.025n 0
+ 25n 0  25.025n 'supply'
+ )

.tran 0.002n 33n
.probe tran v(xs0) v(xl0) v(ws0) v(wl0) v(xs1) v(xl1) v(ws1) v(wl1) v(bs) v(bl) v(z0) v(z1)
.probe tran i(VDD)

*======================================================================
* 1. Functional check of z1 z0 in every step
*    sNN_z0 / sNN_z1 = sampled output (V); cNN = running count of wrong bits
*======================================================================
* step 00 @0n: x0=0 w0=0 x1=0 w1=0 b=0  y=0 -> z1z0=00   (start, all inputs 0)
.meas tran s00_z0 FIND v(z0) AT=0.9n
.meas tran s00_z1 FIND v(z1) AT=0.9n
.meas tran c00 PARAM='(0.5-0.5*sgn(vol-s00_z0))+(0.5-0.5*sgn(vol-s00_z1))'
* step 01 @1n: x0=-1 w0=+1 x1=+1 w1=0 b=+1  y=0 -> z1z0=00   (case 1: random, z = 00 group)
.meas tran s01_z0 FIND v(z0) AT=1.9n
.meas tran s01_z1 FIND v(z1) AT=1.9n
.meas tran c01 PARAM='c00+(0.5-0.5*sgn(vol-s01_z0))+(0.5-0.5*sgn(vol-s01_z1))'
* step 02 @2n: x0=0 w0=0 x1=-1 w1=-1 b=-1  y=0 -> z1z0=00   (case 2: random, z = 00 group)
.meas tran s02_z0 FIND v(z0) AT=2.9n
.meas tran s02_z1 FIND v(z1) AT=2.9n
.meas tran c02 PARAM='c01+(0.5-0.5*sgn(vol-s02_z0))+(0.5-0.5*sgn(vol-s02_z1))'
* step 03 @3n: x0=-1 w0=0 x1=-1 w1=0 b=+1  y=+1 -> z1z0=01   (case 3: random, z = 01 group)
.meas tran s03_z0 FIND v(z0) AT=3.9n
.meas tran s03_z1 FIND v(z1) AT=3.9n
.meas tran c03 PARAM='c02+(0.5-0.5*sgn(s03_z0-voh))+(0.5-0.5*sgn(vol-s03_z1))'
* step 04 @4n: x0=-1 w0=-1 x1=+1 w1=+1 b=-1  y=+1 -> z1z0=01   (case 4: random, z = 01 group)
.meas tran s04_z0 FIND v(z0) AT=4.9n
.meas tran s04_z1 FIND v(z1) AT=4.9n
.meas tran c04 PARAM='c03+(0.5-0.5*sgn(s04_z0-voh))+(0.5-0.5*sgn(vol-s04_z1))'
* step 05 @5n: x0=+1 w0=+1 x1=-1 w1=-1 b=0  y=+2 -> z1z0=10   (case 5: random, z = 10 group)
.meas tran s05_z0 FIND v(z0) AT=5.9n
.meas tran s05_z1 FIND v(z1) AT=5.9n
.meas tran c05 PARAM='c04+(0.5-0.5*sgn(vol-s05_z0))+(0.5-0.5*sgn(s05_z1-voh))'
* step 06 @6n: x0=+1 w0=+1 x1=+1 w1=0 b=+1  y=+2 -> z1z0=10   (case 6: random, z = 10 group)
.meas tran s06_z0 FIND v(z0) AT=6.9n
.meas tran s06_z1 FIND v(z1) AT=6.9n
.meas tran c06 PARAM='c05+(0.5-0.5*sgn(vol-s06_z0))+(0.5-0.5*sgn(s06_z1-voh))'
* step 07 @7n: x0=-1 w0=-1 x1=-1 w1=-1 b=+1  y=+3 -> z1z0=11   (case 7: random, z = 11 group)
.meas tran s07_z0 FIND v(z0) AT=7.9n
.meas tran s07_z1 FIND v(z1) AT=7.9n
.meas tran c07 PARAM='c06+(0.5-0.5*sgn(s07_z0-voh))+(0.5-0.5*sgn(s07_z1-voh))'
* step 08 @8n: x0=+1 w0=+1 x1=+1 w1=+1 b=+1  y=+3 -> z1z0=11   (case 8: random, z = 11 group)
.meas tran s08_z0 FIND v(z0) AT=8.9n
.meas tran s08_z1 FIND v(z1) AT=8.9n
.meas tran c08 PARAM='c07+(0.5-0.5*sgn(s08_z0-voh))+(0.5-0.5*sgn(s08_z1-voh))'
* step 09 @9n: x0=+1 w0=+1 x1=+1 w1=-1 b=+1  y=+1 -> z1z0=01   (case 9 start: multiplier sign flip, ReLU clamps to 0)
.meas tran s09_z0 FIND v(z0) AT=9.9n
.meas tran s09_z1 FIND v(z1) AT=9.9n
.meas tran c09 PARAM='c08+(0.5-0.5*sgn(s09_z0-voh))+(0.5-0.5*sgn(vol-s09_z1))'
* step 10 @10n: x0=-1 w0=+1 x1=+1 w1=-1 b=+1  y=-1 -> z1z0=00   (case 9 end: multiplier sign flip, ReLU clamps to 0)
.meas tran s10_z0 FIND v(z0) AT=10.9n
.meas tran s10_z1 FIND v(z1) AT=10.9n
.meas tran c10 PARAM='c09+(0.5-0.5*sgn(vol-s10_z0))+(0.5-0.5*sgn(vol-s10_z1))'
* step 11 @11n: x0=-1 w0=+1 x1=+1 w1=-1 b=+1  y=-1 -> z1z0=00   (case 10 start: reverse of 9, output leaves ReLU clamp)
.meas tran s11_z0 FIND v(z0) AT=11.9n
.meas tran s11_z1 FIND v(z1) AT=11.9n
.meas tran c11 PARAM='c10+(0.5-0.5*sgn(vol-s11_z0))+(0.5-0.5*sgn(vol-s11_z1))'
* step 12 @12n: x0=+1 w0=+1 x1=+1 w1=-1 b=+1  y=+1 -> z1z0=01   (case 10 end: reverse of 9, output leaves ReLU clamp)
.meas tran s12_z0 FIND v(z0) AT=12.9n
.meas tran s12_z1 FIND v(z1) AT=12.9n
.meas tran c12 PARAM='c11+(0.5-0.5*sgn(s12_z0-voh))+(0.5-0.5*sgn(vol-s12_z1))'
* step 13 @13n: x0=+1 w0=+1 x1=+1 w1=+1 b=+1  y=+3 -> z1z0=11   (case 11 start: second multiplier sign flip, carry falls)
.meas tran s13_z0 FIND v(z0) AT=13.9n
.meas tran s13_z1 FIND v(z1) AT=13.9n
.meas tran c13 PARAM='c12+(0.5-0.5*sgn(s13_z0-voh))+(0.5-0.5*sgn(s13_z1-voh))'
* step 14 @14n: x0=+1 w0=+1 x1=+1 w1=-1 b=+1  y=+1 -> z1z0=01   (case 11 end: second multiplier sign flip, carry falls)
.meas tran s14_z0 FIND v(z0) AT=14.9n
.meas tran s14_z1 FIND v(z1) AT=14.9n
.meas tran c14 PARAM='c13+(0.5-0.5*sgn(s14_z0-voh))+(0.5-0.5*sgn(vol-s14_z1))'
* step 15 @15n: x0=+1 w0=+1 x1=+1 w1=+1 b=-1  y=+1 -> z1z0=01   (case 12 start: both output bits toggle, bias 2-bit change)
.meas tran s15_z0 FIND v(z0) AT=15.9n
.meas tran s15_z1 FIND v(z1) AT=15.9n
.meas tran c15 PARAM='c14+(0.5-0.5*sgn(s15_z0-voh))+(0.5-0.5*sgn(vol-s15_z1))'
* step 16 @16n: x0=+1 w0=+1 x1=+1 w1=+1 b=0  y=+2 -> z1z0=10   (case 12 end: both output bits toggle, bias 2-bit change)
.meas tran s16_z0 FIND v(z0) AT=16.9n
.meas tran s16_z1 FIND v(z1) AT=16.9n
.meas tran c16 PARAM='c15+(0.5-0.5*sgn(vol-s16_z0))+(0.5-0.5*sgn(s16_z1-voh))'
* step 17 @17n: x0=+1 w0=+1 x1=+1 w1=+1 b=0  y=+2 -> z1z0=10   (case 13 start: reverse of 12)
.meas tran s17_z0 FIND v(z0) AT=17.9n
.meas tran s17_z1 FIND v(z1) AT=17.9n
.meas tran c17 PARAM='c16+(0.5-0.5*sgn(vol-s17_z0))+(0.5-0.5*sgn(s17_z1-voh))'
* step 18 @18n: x0=+1 w0=+1 x1=+1 w1=+1 b=-1  y=+1 -> z1z0=01   (case 13 end: reverse of 12)
.meas tran s18_z0 FIND v(z0) AT=18.9n
.meas tran s18_z1 FIND v(z1) AT=18.9n
.meas tran c18 PARAM='c17+(0.5-0.5*sgn(s18_z0-voh))+(0.5-0.5*sgn(vol-s18_z1))'
* step 19 @19n: x0=-1 w0=+1 x1=+1 w1=+1 b=0  y=0 -> z1z0=00   (case 14 start: sign flip moves y by 2, z1 rises via carry)
.meas tran s19_z0 FIND v(z0) AT=19.9n
.meas tran s19_z1 FIND v(z1) AT=19.9n
.meas tran c19 PARAM='c18+(0.5-0.5*sgn(vol-s19_z0))+(0.5-0.5*sgn(vol-s19_z1))'
* step 20 @20n: x0=+1 w0=+1 x1=+1 w1=+1 b=0  y=+2 -> z1z0=10   (case 14 end: sign flip moves y by 2, z1 rises via carry)
.meas tran s20_z0 FIND v(z0) AT=20.9n
.meas tran s20_z1 FIND v(z1) AT=20.9n
.meas tran c20 PARAM='c19+(0.5-0.5*sgn(vol-s20_z0))+(0.5-0.5*sgn(s20_z1-voh))'
* step 21 @21n: x0=-1 w0=+1 x1=-1 w1=+1 b=-1  y=-3 -> z1z0=00   (case 15 start: glitch check, ReLU must hold 00)
.meas tran s21_z0 FIND v(z0) AT=21.9n
.meas tran s21_z1 FIND v(z1) AT=21.9n
.meas tran c21 PARAM='c20+(0.5-0.5*sgn(vol-s21_z0))+(0.5-0.5*sgn(vol-s21_z1))'
* step 22 @22n: x0=-1 w0=+1 x1=+1 w1=+1 b=-1  y=-1 -> z1z0=00   (case 15 end: glitch check, ReLU must hold 00)
.meas tran s22_z0 FIND v(z0) AT=22.9n
.meas tran s22_z1 FIND v(z1) AT=22.9n
.meas tran c22 PARAM='c21+(0.5-0.5*sgn(vol-s22_z0))+(0.5-0.5*sgn(vol-s22_z1))'
* step 23 @23n: x0=0 w0=+1 x1=+1 w1=+1 b=0  y=+1 -> z1z0=01   (case 16 start: glitch check, zero gating hides weight flip)
.meas tran s23_z0 FIND v(z0) AT=23.9n
.meas tran s23_z1 FIND v(z1) AT=23.9n
.meas tran c23 PARAM='c22+(0.5-0.5*sgn(s23_z0-voh))+(0.5-0.5*sgn(vol-s23_z1))'
* step 24 @24n: x0=0 w0=-1 x1=+1 w1=+1 b=0  y=+1 -> z1z0=01   (case 16 end: glitch check, zero gating hides weight flip)
.meas tran s24_z0 FIND v(z0) AT=24.9n
.meas tran s24_z1 FIND v(z1) AT=24.9n
.meas tran c24 PARAM='c23+(0.5-0.5*sgn(s24_z0-voh))+(0.5-0.5*sgn(vol-s24_z1))'
* step 25 @25n: x0=-1 w0=-1 x1=0 w1=+1 b=+1  y=+2 -> z1z0=10   (case 17 start: slowest transition overall (TPD_MAX))
.meas tran s25_z0 FIND v(z0) AT=25.9n
.meas tran s25_z1 FIND v(z1) AT=25.9n
.meas tran c25 PARAM='c24+(0.5-0.5*sgn(vol-s25_z0))+(0.5-0.5*sgn(s25_z1-voh))'
* step 26 @26n: x0=-1 w0=0 x1=0 w1=+1 b=+1  y=+1 -> z1z0=01   (case 17 end: slowest transition overall (TPD_MAX))
.meas tran s26_z0 FIND v(z0) AT=26.9n
.meas tran s26_z1 FIND v(z1) AT=26.9n
.meas tran c26 PARAM='c25+(0.5-0.5*sgn(s26_z0-voh))+(0.5-0.5*sgn(vol-s26_z1))'
* step 27 @27n: x0=+1 w0=-1 x1=-1 w1=+1 b=+1  y=-1 -> z1z0=00   (case 18 start: slowest z0 rise)
.meas tran s27_z0 FIND v(z0) AT=27.9n
.meas tran s27_z1 FIND v(z1) AT=27.9n
.meas tran c27 PARAM='c26+(0.5-0.5*sgn(vol-s27_z0))+(0.5-0.5*sgn(vol-s27_z1))'
* step 28 @28n: x0=+1 w0=+1 x1=-1 w1=+1 b=+1  y=+1 -> z1z0=01   (case 18 end: slowest z0 rise)
.meas tran s28_z0 FIND v(z0) AT=28.9n
.meas tran s28_z1 FIND v(z1) AT=28.9n
.meas tran c28 PARAM='c27+(0.5-0.5*sgn(s28_z0-voh))+(0.5-0.5*sgn(vol-s28_z1))'
* step 29 @29n: x0=0 w0=+1 x1=0 w1=0 b=+1  y=+1 -> z1z0=01   (case 19 start: slowest z1 rise)
.meas tran s29_z0 FIND v(z0) AT=29.9n
.meas tran s29_z1 FIND v(z1) AT=29.9n
.meas tran c29 PARAM='c28+(0.5-0.5*sgn(s29_z0-voh))+(0.5-0.5*sgn(vol-s29_z1))'
* step 30 @30n: x0=+1 w0=+1 x1=0 w1=0 b=+1  y=+2 -> z1z0=10   (case 19 end: slowest z1 rise)
.meas tran s30_z0 FIND v(z0) AT=30.9n
.meas tran s30_z1 FIND v(z1) AT=30.9n
.meas tran c30 PARAM='c29+(0.5-0.5*sgn(vol-s30_z0))+(0.5-0.5*sgn(s30_z1-voh))'
* step 31 @31n: x0=-1 w0=-1 x1=-1 w1=+1 b=+1  y=+1 -> z1z0=01   (case 20 start: slowest z0 fall)
.meas tran s31_z0 FIND v(z0) AT=31.9n
.meas tran s31_z1 FIND v(z1) AT=31.9n
.meas tran c31 PARAM='c30+(0.5-0.5*sgn(s31_z0-voh))+(0.5-0.5*sgn(vol-s31_z1))'
* step 32 @32n: x0=+1 w0=-1 x1=-1 w1=+1 b=+1  y=-1 -> z1z0=00   (case 20 end: slowest z0 fall)
.meas tran s32_z0 FIND v(z0) AT=32.9n
.meas tran s32_z1 FIND v(z1) AT=32.9n
.meas tran c32 PARAM='c31+(0.5-0.5*sgn(vol-s32_z0))+(0.5-0.5*sgn(vol-s32_z1))'
.meas tran NFAIL_FUNC PARAM='c32'

*======================================================================
* 2. Edge cases: delay of each toggling output, glitch check on the others
*======================================================================
* case 9 (step 10): case 9 end: multiplier sign flip, ReLU clamps to 0
.meas tran tpd_c09_z0f TRIG AT=10.0125n TARG v(z0) VAL='vmid' TD=10n FALL=1
.meas tran gpk_c09_z1 MAX v(z1) FROM=10n TO=11n
* case 10 (step 12): case 10 end: reverse of 9, output leaves ReLU clamp
.meas tran tpd_c10_z0r TRIG AT=12.0125n TARG v(z0) VAL='vmid' TD=12n RISE=1
.meas tran gpk_c10_z1 MAX v(z1) FROM=12n TO=13n
* case 11 (step 14): case 11 end: second multiplier sign flip, carry falls
.meas tran gpk_c11_z0 MIN v(z0) FROM=14n TO=15n
.meas tran tpd_c11_z1f TRIG AT=14.0125n TARG v(z1) VAL='vmid' TD=14n FALL=1
* case 12 (step 16): case 12 end: both output bits toggle, bias 2-bit change
.meas tran tpd_c12_z0f TRIG AT=16.0125n TARG v(z0) VAL='vmid' TD=16n FALL=1
.meas tran tpd_c12_z1r TRIG AT=16.0125n TARG v(z1) VAL='vmid' TD=16n RISE=1
* case 13 (step 18): case 13 end: reverse of 12
.meas tran tpd_c13_z0r TRIG AT=18.0125n TARG v(z0) VAL='vmid' TD=18n RISE=1
.meas tran tpd_c13_z1f TRIG AT=18.0125n TARG v(z1) VAL='vmid' TD=18n FALL=1
* case 14 (step 20): case 14 end: sign flip moves y by 2, z1 rises via carry
.meas tran gpk_c14_z0 MAX v(z0) FROM=20n TO=21n
.meas tran tpd_c14_z1r TRIG AT=20.0125n TARG v(z1) VAL='vmid' TD=20n RISE=1
* case 15 (step 22): case 15 end: glitch check, ReLU must hold 00
.meas tran gpk_c15_z0 MAX v(z0) FROM=22n TO=23n
.meas tran gpk_c15_z1 MAX v(z1) FROM=22n TO=23n
* case 16 (step 24): case 16 end: glitch check, zero gating hides weight flip
.meas tran gpk_c16_z0 MIN v(z0) FROM=24n TO=25n
.meas tran gpk_c16_z1 MAX v(z1) FROM=24n TO=25n
* case 17 (step 26): case 17 end: slowest transition overall (TPD_MAX)
.meas tran tpd_c17_z0r TRIG AT=26.0125n TARG v(z0) VAL='vmid' TD=26n RISE=1
.meas tran tpd_c17_z1f TRIG AT=26.0125n TARG v(z1) VAL='vmid' TD=26n FALL=1
* case 18 (step 28): case 18 end: slowest z0 rise
.meas tran tpd_c18_z0r TRIG AT=28.0125n TARG v(z0) VAL='vmid' TD=28n RISE=1
.meas tran gpk_c18_z1 MAX v(z1) FROM=28n TO=29n
* case 19 (step 30): case 19 end: slowest z1 rise
.meas tran tpd_c19_z0f TRIG AT=30.0125n TARG v(z0) VAL='vmid' TD=30n FALL=1
.meas tran tpd_c19_z1r TRIG AT=30.0125n TARG v(z1) VAL='vmid' TD=30n RISE=1
* case 20 (step 32): case 20 end: slowest z0 fall
.meas tran tpd_c20_z0f TRIG AT=32.0125n TARG v(z0) VAL='vmid' TD=32n FALL=1
.meas tran gpk_c20_z1 MAX v(z1) FROM=32n TO=33n

.meas tran NGLITCH PARAM='(0.5+0.5*sgn(gpk_c09_z1-vmid))+(0.5+0.5*sgn(gpk_c10_z1-vmid))+(0.5+0.5*sgn(vmid-gpk_c11_z0))+(0.5+0.5*sgn(gpk_c14_z0-vmid))+(0.5+0.5*sgn(gpk_c15_z0-vmid))+(0.5+0.5*sgn(gpk_c15_z1-vmid))+(0.5+0.5*sgn(vmid-gpk_c16_z0))+(0.5+0.5*sgn(gpk_c16_z1-vmid))+(0.5+0.5*sgn(gpk_c18_z1-vmid))+(0.5+0.5*sgn(gpk_c20_z1-vmid))'
.meas tran TPD_Z0_RISE PARAM='max(max(max(tpd_c10_z0r,tpd_c13_z0r),tpd_c17_z0r),tpd_c18_z0r)'
.meas tran TPD_Z0_FALL PARAM='max(max(max(tpd_c09_z0f,tpd_c12_z0f),tpd_c19_z0f),tpd_c20_z0f)'
.meas tran TPD_Z1_RISE PARAM='max(max(tpd_c12_z1r,tpd_c14_z1r),tpd_c19_z1r)'
.meas tran TPD_Z1_FALL PARAM='max(max(tpd_c11_z1f,tpd_c13_z1f),tpd_c17_z1f)'
.meas tran TPD_MAX PARAM='max(max(tpd_z0_rise,tpd_z0_fall),max(tpd_z1_rise,tpd_z1_fall))'
.meas tran FMAX_GHZ PARAM='1e-9/tpd_max'

*======================================================================
* 3. Power over the sequence (after the first step)
*======================================================================
.meas tran IVDD_AVG AVG i(VDD) FROM=1n TO=33n
.meas tran PWR_AVG PARAM='-supply*ivdd_avg'
.meas tran E_PER_STEP PARAM='pwr_avg*1e-09'

*======================================================================
* DUT: Calibre xACT extracted netlist (post-layout). Port order taken from
* its .SUBCKT line: VSS VDD BS XS0 WL0 XL0 BL WS0 XL1 XS1 WL1 WS1 Z1 Z0
*======================================================================
.include 'neuron_opt4.pex.netlist'
xdut vss vdd bs xs0 wl0 xl0 bl ws0 xl1 xs1 wl1 ws1 z1 z0 neuron_opt4

.end
