** Generated for: hspiceD
** Generated on: Dec  2 16:33:25 2026
** Design library name: ECE555
** Design cell name: neuron_opt3
** Design view name: schematic


.TEMP 25
.OPTION
+    ARTIST=2
+    INGOLD=2
+    PARHIER=LOCAL
+    PSF=2
+    HIER_DELIM=0

** Library name: ECE555
** Cell name: NAND
** View name: schematic
.subckt NAND a b vdd vss y
mxm1 net1 b vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm0 y a net1 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm3 y b vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm2 y a vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends NAND
** End of subcircuit definition.

** Library name: ECE555
** Cell name: INV
** View name: schematic
.subckt INV in out vdd vss
mxm0 out in vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm1 out in vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends INV
** End of subcircuit definition.

** Library name: ECE555
** Cell name: NEGO
** View name: schematic
.subckt NEGO vdd vss ni_bar si wl ws xl xs
mxm4 net7 si vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm3 net11 ws net7 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm2 ni_bar xl net11 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm1 net3 xs net7 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm0 ni_bar wl net3 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm9 net26 xl vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm8 ni_bar wl net26 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm7 net26 ws vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm6 ni_bar xs net26 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm5 ni_bar si vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends NEGO
** End of subcircuit definition.

** Library name: ECE555
** Cell name: AOI22
** View name: schematic
.subckt AOI22 a b c d vdd vss z
mxm3 net11 d vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm2 z c net11 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm1 net3 b vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm0 z a net3 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm5 net19 b vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm4 net19 a vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm7 z d net19 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm6 z c net19 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends AOI22
** End of subcircuit definition.

** Library name: ECE555
** Cell name: MAJ
** View name: schematic
.subckt MAJ a b c d e vdd vss x
mxm2 x d net2 vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm1 net3 b vss vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm0 x a net3 vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm4 net2 c vss vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm3 x e net2 vss nmos_rvt w=54e-9 l=20e-9 nfin=2
mxm8 net29 e net37 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm6 x b net29 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm9 net37 d vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm5 x a net29 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm7 net29 c vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends MAJ
** End of subcircuit definition.

** Library name: ECE555
** Cell name: NAND3
** View name: schematic
.subckt NAND3 a b c u vdd vss
mxm2 u c vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm1 u b vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm0 u a vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm5 net19 c vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm4 net15 b net19 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm3 u a net15 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
.ends NAND3
** End of subcircuit definition.

** Library name: ECE555
** Cell name: NOR
** View name: schematic
.subckt NOR a b vdd vss y
mxm1 y a vss vss nmos_rvt w=27e-9 l=20e-9 nfin=1
mxm0 y b vss vss nmos_rvt w=27e-9 l=20e-9 nfin=1
mxm3 net11 b vdd vdd pmos_rvt w=54e-9 l=20e-9 nfin=2
mxm2 y a net11 vdd pmos_rvt w=54e-9 l=20e-9 nfin=2
.ends NOR
** End of subcircuit definition.

** Library name: ECE555
** Cell name: AOI1X
** View name: schematic
.subckt AOI1X vdd vss j_bar m_bar p_bar u_bar z0
mxm3 z0 u_bar net5 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm2 z0 m_bar net5 vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm1 net5 j_bar vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm0 z0 p_bar vss vss nmos_rvt w=81e-9 l=20e-9 nfin=3
mxm7 net18 m_bar vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm6 net8 u_bar net18 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm5 net8 j_bar vdd vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
mxm4 z0 p_bar net8 vdd pmos_rvt w=81e-9 l=20e-9 nfin=3
.ends AOI1X
** End of subcircuit definition.

** Library name: ECE555
** Cell name: neuron_opt3
** View name: schematic
xi11 xl1 wl1 vdd vss m1_bar NAND
xi8 xs1 ws1 vdd vss s1 NAND
xi1 xs0 ws0 vdd vss s0 NAND
xi0 xl0 wl0 vdd vss m0_bar NAND
xi18 bl bl_bar vdd vss INV
xi17 bs bs_bar vdd vss INV
xi9 m1_bar m1 vdd vss INV
xi2 m0_bar m0 vdd vss INV
xi10 vdd vss n1_bar s1 wl1 ws1 xl1 xs1 NEGO
xi3 vdd vss n0_bar s0 wl0 ws0 xl0 xs0 NEGO
xi19 a bl_bar a_bar bl vdd vss p_bar AOI22
xi13 m0 m1_bar m0_bar m1 vdd vss a_bar AOI22
xi12 m0 m1 m0_bar m1_bar vdd vss a AOI22
xi16 n0_bar n1_bar bs_bar n0_bar n1_bar vdd vss u_bar MAJ
xi14 m0 m1 bl m0 m1 vdd vss m_bar MAJ
xi15 n0_bar n1_bar bs_bar j_bar vdd vss NAND3
xi20 j_bar m_bar vdd vss z1 NOR
xi21 vdd vss j_bar m_bar p_bar u_bar z0 AOI1X
vi22 vss z2 DC=0
.END
