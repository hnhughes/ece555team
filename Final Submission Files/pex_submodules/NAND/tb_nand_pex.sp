* tb_nand_pex.sp -- exhaustive post-layout test of the NAND2 cell (HSPICE)
* DUT = Calibre xACT 3D extracted NAND.pex.netlist, ports VSS VDD A B Y.
* Conditions (project spec): VDD = 0.9 V; 25 ps input rise/fall; FO4 on Y =
*   four inverters (PMOS 3 fins, NMOS 2 fins) on their own supply VDDL, so
*   PWR_AVG is the NAND's power only. 1 ns per step, output sampled at 0.9 ns.
*
* Stimulus: all 4 input combinations, and every one of the 12 possible
*   transitions between them exactly once (including A and B switching together).
*
* Results (0 = PASS):
*   NFAIL_FUNC   wrong output samples (high > voh, low < vol)
*   NGLITCH      steps where Y must stay high but dips below vmid
*   tpd_kNN_<r|f>   delay of step NN, 50% input edge to 50% output edge
*   TPD_RISE, TPD_FALL, TPD_MAX, FMAX_GHZ   worst delays
*   TR_kNN / TF_kNN  output 20-80% rise / 80-20% fall time of step NN
*   PWR_AVG, E_PER_STEP   average power over the sequence
*
* Steps:
*   00  AB=00  Y=1  (start)
*   01  AB 00 -> 01  Y 1 -> 1  (B switches; Y stays 1, glitch check)
*   02  AB 01 -> 00  Y 1 -> 1  (B switches; Y stays 1, glitch check)
*   03  AB 00 -> 10  Y 1 -> 1  (A switches; Y stays 1, glitch check)
*   04  AB 10 -> 00  Y 1 -> 1  (A switches; Y stays 1, glitch check)
*   05  AB 00 -> 11  Y 1 -> 0  (A and B switch; Y falls)
*   06  AB 11 -> 01  Y 0 -> 1  (A switches; Y rises)
*   07  AB 01 -> 10  Y 1 -> 1  (A and B switch; Y stays 1, glitch check)
*   08  AB 10 -> 01  Y 1 -> 1  (A and B switch; Y stays 1, glitch check)
*   09  AB 01 -> 11  Y 1 -> 0  (A switches; Y falls)
*   10  AB 11 -> 10  Y 0 -> 1  (B switches; Y rises)
*   11  AB 10 -> 11  Y 1 -> 0  (B switches; Y falls)
*   12  AB 11 -> 00  Y 0 -> 1  (A and B switch; Y rises)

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

* FO4 load on the output
xld_y_1 y nld_y_1 vddl vss INV_LOAD
xld_y_2 y nld_y_2 vddl vss INV_LOAD
xld_y_3 y nld_y_3 vddl vss INV_LOAD
xld_y_4 y nld_y_4 vddl vss INV_LOAD

*======================================================================
* Stimulus
*======================================================================
Va a 0 PWL(
+ 0n 0  3n 0  3.025n 'supply'  4n 'supply'  4.025n 0
+ 5n 0  5.025n 'supply'  6n 'supply'  6.025n 0  7n 0  7.025n 'supply'
+ 8n 'supply'  8.025n 0  9n 0  9.025n 'supply'  12n 'supply'  12.025n 0
+ )

Vb b 0 PWL(
+ 0n 0  1n 0  1.025n 'supply'  2n 'supply'  2.025n 0
+ 5n 0  5.025n 'supply'  7n 'supply'  7.025n 0  8n 0  8.025n 'supply'
+ 10n 'supply'  10.025n 0  11n 0  11.025n 'supply'  12n 'supply'  12.025n 0
+ )

.tran 0.002n 13n
.probe tran v(a) v(b) v(y) i(VDD)

*======================================================================
* 1. Functional check in every step
*======================================================================
* step 00 @0n: A=0 B=0 -> Y=1
.meas tran s00 FIND v(y) AT=0.9n
.meas tran c00 PARAM='(0.5-0.5*sgn(s00-voh))'
* step 01 @1n: A=0 B=1 -> Y=1
.meas tran s01 FIND v(y) AT=1.9n
.meas tran c01 PARAM='c00+(0.5-0.5*sgn(s01-voh))'
* step 02 @2n: A=0 B=0 -> Y=1
.meas tran s02 FIND v(y) AT=2.9n
.meas tran c02 PARAM='c01+(0.5-0.5*sgn(s02-voh))'
* step 03 @3n: A=1 B=0 -> Y=1
.meas tran s03 FIND v(y) AT=3.9n
.meas tran c03 PARAM='c02+(0.5-0.5*sgn(s03-voh))'
* step 04 @4n: A=0 B=0 -> Y=1
.meas tran s04 FIND v(y) AT=4.9n
.meas tran c04 PARAM='c03+(0.5-0.5*sgn(s04-voh))'
* step 05 @5n: A=1 B=1 -> Y=0
.meas tran s05 FIND v(y) AT=5.9n
.meas tran c05 PARAM='c04+(0.5-0.5*sgn(vol-s05))'
* step 06 @6n: A=0 B=1 -> Y=1
.meas tran s06 FIND v(y) AT=6.9n
.meas tran c06 PARAM='c05+(0.5-0.5*sgn(s06-voh))'
* step 07 @7n: A=1 B=0 -> Y=1
.meas tran s07 FIND v(y) AT=7.9n
.meas tran c07 PARAM='c06+(0.5-0.5*sgn(s07-voh))'
* step 08 @8n: A=0 B=1 -> Y=1
.meas tran s08 FIND v(y) AT=8.9n
.meas tran c08 PARAM='c07+(0.5-0.5*sgn(s08-voh))'
* step 09 @9n: A=1 B=1 -> Y=0
.meas tran s09 FIND v(y) AT=9.9n
.meas tran c09 PARAM='c08+(0.5-0.5*sgn(vol-s09))'
* step 10 @10n: A=1 B=0 -> Y=1
.meas tran s10 FIND v(y) AT=10.9n
.meas tran c10 PARAM='c09+(0.5-0.5*sgn(s10-voh))'
* step 11 @11n: A=1 B=1 -> Y=0
.meas tran s11 FIND v(y) AT=11.9n
.meas tran c11 PARAM='c10+(0.5-0.5*sgn(vol-s11))'
* step 12 @12n: A=0 B=0 -> Y=1
.meas tran s12 FIND v(y) AT=12.9n
.meas tran c12 PARAM='c11+(0.5-0.5*sgn(s12-voh))'
.meas tran NFAIL_FUNC PARAM='c12'

*======================================================================
* 2. Delay and output slew of every output transition; glitch check otherwise
*======================================================================
* step 01: AB 00 -> 01, Y 1 -> 1
.meas tran gpk_k01 MIN v(y) FROM=1n TO=2n
* step 02: AB 01 -> 00, Y 1 -> 1
.meas tran gpk_k02 MIN v(y) FROM=2n TO=3n
* step 03: AB 00 -> 10, Y 1 -> 1
.meas tran gpk_k03 MIN v(y) FROM=3n TO=4n
* step 04: AB 10 -> 00, Y 1 -> 1
.meas tran gpk_k04 MIN v(y) FROM=4n TO=5n
* step 05: AB 00 -> 11, Y 1 -> 0
.meas tran tpd_k05_f TRIG AT=5.0125n TARG v(y) VAL='vmid' TD=5n FALL=1
.meas tran tf_k05 TRIG v(y) VAL='0.8*supply' TD=5n FALL=1 TARG v(y) VAL='0.2*supply' TD=5n FALL=1
* step 06: AB 11 -> 01, Y 0 -> 1
.meas tran tpd_k06_r TRIG AT=6.0125n TARG v(y) VAL='vmid' TD=6n RISE=1
.meas tran tr_k06 TRIG v(y) VAL='0.2*supply' TD=6n RISE=1 TARG v(y) VAL='0.8*supply' TD=6n RISE=1
* step 07: AB 01 -> 10, Y 1 -> 1
.meas tran gpk_k07 MIN v(y) FROM=7n TO=8n
* step 08: AB 10 -> 01, Y 1 -> 1
.meas tran gpk_k08 MIN v(y) FROM=8n TO=9n
* step 09: AB 01 -> 11, Y 1 -> 0
.meas tran tpd_k09_f TRIG AT=9.0125n TARG v(y) VAL='vmid' TD=9n FALL=1
.meas tran tf_k09 TRIG v(y) VAL='0.8*supply' TD=9n FALL=1 TARG v(y) VAL='0.2*supply' TD=9n FALL=1
* step 10: AB 11 -> 10, Y 0 -> 1
.meas tran tpd_k10_r TRIG AT=10.0125n TARG v(y) VAL='vmid' TD=10n RISE=1
.meas tran tr_k10 TRIG v(y) VAL='0.2*supply' TD=10n RISE=1 TARG v(y) VAL='0.8*supply' TD=10n RISE=1
* step 11: AB 10 -> 11, Y 1 -> 0
.meas tran tpd_k11_f TRIG AT=11.0125n TARG v(y) VAL='vmid' TD=11n FALL=1
.meas tran tf_k11 TRIG v(y) VAL='0.8*supply' TD=11n FALL=1 TARG v(y) VAL='0.2*supply' TD=11n FALL=1
* step 12: AB 11 -> 00, Y 0 -> 1
.meas tran tpd_k12_r TRIG AT=12.0125n TARG v(y) VAL='vmid' TD=12n RISE=1
.meas tran tr_k12 TRIG v(y) VAL='0.2*supply' TD=12n RISE=1 TARG v(y) VAL='0.8*supply' TD=12n RISE=1

.meas tran NGLITCH PARAM='(0.5+0.5*sgn(vmid-gpk_k01))+(0.5+0.5*sgn(vmid-gpk_k02))+(0.5+0.5*sgn(vmid-gpk_k03))+(0.5+0.5*sgn(vmid-gpk_k04))+(0.5+0.5*sgn(vmid-gpk_k07))+(0.5+0.5*sgn(vmid-gpk_k08))'
.meas tran TPD_RISE PARAM='max(max(tpd_k06_r,tpd_k10_r),tpd_k12_r)'
.meas tran TPD_FALL PARAM='max(max(tpd_k05_f,tpd_k09_f),tpd_k11_f)'
.meas tran TPD_MAX PARAM='max(tpd_rise,tpd_fall)'
.meas tran FMAX_GHZ PARAM='1e-9/tpd_max'

*======================================================================
* 3. Power (after the first step)
*======================================================================
.meas tran IVDD_AVG AVG i(VDD) FROM=1n TO=13n
.meas tran PWR_AVG PARAM='-supply*ivdd_avg'
.meas tran E_PER_STEP PARAM='pwr_avg*1e-09'

*======================================================================
* DUT: Calibre xACT extracted netlist. Port order from its .SUBCKT line:
* VSS VDD A B Y
*======================================================================
.include 'NAND.pex.netlist'
xdut vss vdd a b y NAND

.end
