* tb_inv_pex.sp -- post-layout testbench for the INV cell (HSPICE)
* DUT = Calibre xACT 3D extracted netlist INV.pex.netlist (subckt INV VSS VDD IN OUT).
* Run from the folder that holds both files:
*   synopsys-run hspice -i tb_inv_pex.sp -o tb_inv_pex
*
* Requirements: VDD = 0.9 V, 25 ps input rise/fall, FO4 load on OUT
*   (four inverters, PMOS 3 fins, NMOS 2 fins, on their own supply VDDL so
*   PWR_AVG is the DUT's power only).
*
* Stimulus: both input values and both transitions, each transition twice.
*   step  time   IN      OUT     what is checked
*   0     0-1n   0       1       starting level
*   1     1-2n   0->1    1->0    fall delay (1st)
*   2     2-3n   1->0    0->1    rise delay (1st)
*   3     3-4n   0->1    1->0    fall delay (2nd)
*   4     4-5n   1->0    0->1    rise delay (2nd)
*
* Results (.mt0.csv, also in the .lis):
*   NFAIL_FUNC     wrong output levels over the 5 steps (sampled at 0.9 ns in each
*                  step; high must be > 0.9*VDD, low < 0.1*VDD). 0 = PASS.
*   tpd_f1/tpd_f2  50% input to 50% output, output falling
*   tpd_r1/tpd_r2  50% input to 50% output, output rising
*   TPD_FALL, TPD_RISE, TPD_MAX, FMAX_GHZ = 1/TPD_MAX
*   tf1/tf2, tr1/tr2   output 80-20% fall and 20-80% rise times
*   PWR_AVG, E_PER_STEP   average DUT power over steps 1-4, energy per step

*** EDIT THIS if needed: FinFET model file that defines nmos_rvt / pmos_rvt
.include '/srv/auto/apps/asap7pdk/2022-fixed/asap7PDK_r1p7/models/hspice/7nm_TT_160803.pm'

.TEMP 25
.option post=2 measform=3 ingold=2 probe
.option method=gear
.param supply=0.9
.param voh='0.9*supply' vol='0.1*supply' vmid='0.5*supply'

VDD vdd 0 supply
VSS vss 0 0
VDDL vddl 0 supply

* FO4 load: same INV_LOAD as the neuron and NAND testbenches
.subckt INV_LOAD in out vdd vss
mxm0 out in vss vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm1 out in vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends INV_LOAD

xld_1 out nld_1 vddl vss INV_LOAD
xld_2 out nld_2 vddl vss INV_LOAD
xld_3 out nld_3 vddl vss INV_LOAD
xld_4 out nld_4 vddl vss INV_LOAD

* Input: ideal PWL, 25 ps edges, 1 ns per step
VIN in 0 PWL(0n 0  1n 0  1.025n 'supply'  2n 'supply'  2.025n 0
+ 3n 0  3.025n 'supply'  4n 'supply'  4.025n 0  5n 0)

.tran 1p 5n

*======================================================================
* 1. Functional check: sample OUT at 0.9 ns into each step
*======================================================================
.meas tran s0 FIND v(out) AT=0.9n
.meas tran s1 FIND v(out) AT=1.9n
.meas tran s2 FIND v(out) AT=2.9n
.meas tran s3 FIND v(out) AT=3.9n
.meas tran s4 FIND v(out) AT=4.9n
* expected high: fail if below voh;  expected low: fail if above vol
.meas tran NFAIL_FUNC PARAM='(0.5+0.5*sgn(voh-s0))+(0.5-0.5*sgn(vol-s1))+(0.5+0.5*sgn(voh-s2))+(0.5-0.5*sgn(vol-s3))+(0.5+0.5*sgn(voh-s4))'

*======================================================================
* 2. Propagation delay: 50% of the input edge to 50% of the output
*======================================================================
.meas tran tpd_f1 TRIG AT=1.0125n TARG v(out) VAL='vmid' TD=1n FALL=1
.meas tran tpd_r1 TRIG AT=2.0125n TARG v(out) VAL='vmid' TD=2n RISE=1
.meas tran tpd_f2 TRIG AT=3.0125n TARG v(out) VAL='vmid' TD=3n FALL=1
.meas tran tpd_r2 TRIG AT=4.0125n TARG v(out) VAL='vmid' TD=4n RISE=1
.meas tran TPD_FALL PARAM='max(tpd_f1,tpd_f2)'
.meas tran TPD_RISE PARAM='max(tpd_r1,tpd_r2)'
.meas tran TPD_MAX  PARAM='max(tpd_fall,tpd_rise)'
.meas tran FMAX_GHZ PARAM='1e-9/tpd_max'

*======================================================================
* 3. Output transition times (20-80%)
*======================================================================
.meas tran tf1 TRIG v(out) VAL='0.8*supply' TD=1n FALL=1 TARG v(out) VAL='0.2*supply' TD=1n FALL=1
.meas tran tr1 TRIG v(out) VAL='0.2*supply' TD=2n RISE=1 TARG v(out) VAL='0.8*supply' TD=2n RISE=1
.meas tran tf2 TRIG v(out) VAL='0.8*supply' TD=3n FALL=1 TARG v(out) VAL='0.2*supply' TD=3n FALL=1
.meas tran tr2 TRIG v(out) VAL='0.2*supply' TD=4n RISE=1 TARG v(out) VAL='0.8*supply' TD=4n RISE=1

*======================================================================
* 4. Power over steps 1-4
*======================================================================
.meas tran IVDD_AVG AVG i(VDD) FROM=1n TO=5n
.meas tran PWR_AVG PARAM='-supply*ivdd_avg'
.meas tran E_PER_STEP PARAM='pwr_avg*1e-09'

*======================================================================
* DUT: port order from its .SUBCKT line: VSS VDD IN OUT
*======================================================================
.include 'INV.pex.netlist'
xdut vss vdd in out INV

.end
