# BabySoC GLS + 13-corner STA with OpenSTA

RTL-to-GLS verification and 13-corner static timing analysis of VSDBabySoC using Yosys, Icarus Verilog, GTKWave and OpenSTA.

| My unique parameters | Value |
|---|---|
| Clock period on `pll/CLK` | 8.25 ns |
| `set_clock_uncertainty` | setup 0.40 ns, hold 0.10 ns |
| Focus corner | ff_100C_1v95 |
| GLS checkpoint time | 17.12 us |

---

## 1. Hand-drawn flow diagram (GLS + STA)

<img src="flow_diagram_STA_GLS.jpeg" width="600">

---

## 2. Step 1: GLS (post-synthesis vs pre-synthesis simulation)

Synthesis: Yosys with the `sky130_fd_sc_hd__tt_025C_1v80` library (script in the Code section). Result: 10,336 cells, of which 1,799 are `dfxtp_1` flip-flops. The PLL and DAC stay as black boxes.

### At the checkpoint, 17.12 us (both windows, marker at 17120 ns)

| | RTL (pre-synthesis) | GLS (post-synthesis) | Match |
|---|---|---|---|
| `RV_TO_DAC[9:0]` | 320 | 320 | yes |
| `OUT` | 0 | 0 | yes |

| RTL (pre_synth_sim.vcd) | GLS (post_synth_sim.fst) |
|---|---|
| <img src="pre_synth_sim.png" width="450"> | <img src="post_synth_sim.png" width="450"> |

### Differences at the start (X values and reset), first 200 ns

| RTL, 0 to 200 ns | GLS, 0 to 200 ns |
|---|---|
| <img src="Screenshot%202026-12-09%20181326.png" width="450"> | <img src="Screenshot%202026-12-09%20183149.png" width="450"> |

Read from the waveforms (approximate values, taken from the cursor scale):

- `reset` is low at time 0, goes high at about 20 ns and goes low again at about 120 ns. This is the same in RTL and GLS.
- `RV_TO_DAC` is **X (unknown)** from time 0 until about 163 ns in **both** RTL and GLS. After that it shows a defined value (it appears as `17` in both windows).
- `OUT` shows 0 from the start in both. It is a real-valued analog output of the DAC model, so it does not display X.

Explanation:

1. At power-up nothing inside the design has a value. The synthesized netlist uses 1,799 `dfxtp_1` flip-flops, which have no reset pin, so each one is unknown (X) until real data reaches it. The RTL registers also have no initial value, which is why RTL starts with X too.
2. Releasing reset does not give a valid output immediately. The CPU needs a few clock cycles after reset goes low (about 120 ns) before the first valid value reaches `RV_TO_DAC` (about 163 ns).
3. The X clears at the same time in RTL and in GLS and the first value is the same. So the early X comes from the design starting up, and not from synthesis. After start-up, RTL and GLS agree (17.12 us table above).

---

## 3. Step 2: Reference STA (period 10 ns, no uncertainty, no I/O delays)

SDC: only `create_clock -name clk -period 10 [get_pins {pll/CLK}]`. One OpenSTA run per corner over the 13 corners of the Day 19 list.

| Corner | Worst setup (ns) | Worst hold (ns) | WNS (ns) | TNS (ns) |
|---|---|---|---|---|
| tt_025C_1v80 | -9.9146 | 0.3157 | -9.9146 | -4918.4248 |
| ff_100C_1v65 | -7.3489 | 0.2547 | -7.3489 | -3642.0767 |
| **ff_100C_1v95** | **-4.6655** | **0.2010** | **-4.6655** | **-1823.2086** |
| ff_n40C_1v56 | -9.5568 | 0.2979 | -9.5568 | -3646.2612 |
| ff_n40C_1v65 | -7.6992 | 0.2610 | -7.6992 | -2513.4915 |
| ff_n40C_1v76 | -6.0590 | 0.2298 | -6.0590 | -1580.4489 |
| ss_100C_1v40 | -38.4121 | 0.9135 | -38.4121 | -31021.8145 |
| ss_100C_1v60 | -24.4164 | 0.6490 | -24.4164 | -17864.9883 |
| ss_n40C_1v28 | -85.7392 | 1.8400 | -85.7392 | -84782.3906 |
| ss_n40C_1v35 | -67.2996 | 1.3566 | -67.2996 | -54474.1523 |
| ss_n40C_1v40 | -55.4209 | 1.1332 | -55.4209 | -43000.4688 |
| ss_n40C_1v44 | -45.4664 | 0.9986 | -45.4664 | -36045.2969 |
| ss_n40C_1v76 | -19.6737 | 0.5100 | -19.6737 | -11785.6162 |

---

## 4. Step 3: Prediction by hand (written before running Step 4)

<img src="worst_steup_slack.jpeg" width="500">

Using the reference numbers at ff_100C_1v95 (setup -4.6655 ns, hold +0.2010 ns):

- Setup: `X = T_ref - slack_ref = 10 - (-4.6655) = 14.6655 ns`, so `slack_new = T_new - U_setup - X = 8.25 - 0.40 - 14.6655 = -6.8155 ns`
- Hold: the period does not appear in the hold check, so `slack_new = slack_ref - U_hold = 0.2010 - 0.10 = +0.1010 ns`
- Expected graph shape: the reference curve shifted down by 1.75 + 0.40 = 2.15 ns at every corner (setup), and by 0.10 ns (hold).

---

## 5. Step 4: My STA (8.25 ns, setup uncertainty 0.40, hold uncertainty 0.10)

| Corner | Worst setup (ns) | Worst hold (ns) | WNS (ns) | TNS (ns) |
|---|---|---|---|---|
| tt_025C_1v80 | -12.0646 | 0.2157 | -12.0646 | -7151.8247 |
| ff_100C_1v65 | -9.4989 | 0.1547 | -9.4989 | -5740.4927 |
| **ff_100C_1v95** | **-6.8155** | **0.1010** | **-6.8155** | **-3921.6184** |
| ff_n40C_1v56 | -11.7068 | 0.1979 | -11.7068 | -6005.8491 |
| ff_n40C_1v65 | -9.8492 | 0.1610 | -9.8492 | -4655.1909 |
| ff_n40C_1v76 | -8.2090 | 0.1298 | -8.2090 | -3678.8232 |
| ss_100C_1v40 | -40.5621 | 0.8135 | -40.5621 | -34281.3320 |
| ss_100C_1v60 | -26.5664 | 0.5490 | -26.5664 | -21044.5820 |
| ss_n40C_1v28 | -87.8892 | 1.7400 | -87.8892 | -88359.9688 |
| ss_n40C_1v35 | -69.4496 | 1.2566 | -69.4496 | -58014.4141 |
| ss_n40C_1v40 | -57.5709 | 1.0332 | -57.5709 | -46444.7500 |
| ss_n40C_1v44 | -47.6164 | 0.8986 | -47.6164 | -39433.4844 |
| ss_n40C_1v76 | -21.8236 | 0.4100 | -21.8236 | -14962.6455 |

### Prediction vs result at ff_100C_1v95

| | Predicted by hand | STA result |
|---|---|---|
| Worst setup slack | -6.8155 ns | **-6.8155 ns** |
| Worst hold slack | +0.1010 ns | **+0.1010 ns** |

In all 13 corners the setup slack is the reference minus 2.15 ns (the largest difference is 0.0001 ns, from rounding) and the hold slack is the reference minus 0.10 ns.

### The four graphs (reference and mine on the same graph)

| Worst setup slack | Worst hold slack |
|---|---|
| <img src="worst_setup.png" width="450"> | <img src="worst_hold.png" width="450"> |

| WNS | TNS |
|---|---|
| <img src="wns.png" width="450"> | <img src="tns.png" width="450"> |

---

## 6. Step 5: Deep dive at ff_100C_1v95 (my SDC)

Commands: `report_checks -path_delay max` and `-path_delay min`, both with `-fields {slew cap input_pins fanout}`.

### Worst setup path (slowest): slack -6.8155 ns, VIOLATED

Startpoint `_16599_` (flip-flop), endpoint `_17307_` (flip-flop D pin).

| Cell | Type | Delay (ns) | Fanout |
|---|---|---|---|
| `_16599_` (CLK to Q) | dfxtp_1 | 5.5017 | 519 |
| `_11026_` | clkinv_1 | 8.1998 | 431 |
| `_11566_` | o21ai_0 | 0.3923 | 1 |
| `_11567_` | a21oi_1 | 0.0109 | 1 |
| `_11576_` | o311ai_0 | 0.2763 | 1 |
| `_11577_` | nand3_1 | 0.0659 | 1 |
| `_11601_` | o211ai_1 | 0.0627 | 1 |
| `_11602_` | o21ai_0 | 0.0486 | 1 |

Data arrival 14.5870 ns. Required time = 8.2500 - 0.4000 (uncertainty) - 0.0785 (setup time) = 7.7715 ns. Slack = 7.7715 - 14.5870 = **-6.8155 ns**. The first two cells (5.50 + 8.20 = 13.70 ns) account for about 94% of the arrival time and each drives a very large fanout (519 and 431).

### Worst hold path (fastest): slack +0.1010 ns, MET

Startpoint `_17716_` (flip-flop), endpoint `_17249_` (flip-flop D pin). There is no logic cell in between: clock-to-Q 0.1780 ns plus wire 0.0036 ns, so arrival = 0.1816 ns. Required = 0.0000 + 0.1000 (uncertainty) - 0.0194 (hold time) = 0.0806 ns. Slack = 0.1816 - 0.0806 = **+0.1010 ns**.

### Hand-drawn path sheets

| Setup path | Hold path |
|---|---|
| <img src="Setup_Path.jpeg" width="450"> | <img src="Hold_Path.jpeg" width="450"> |

<img src="Calculation.jpeg" width="450">

<details>
<summary>Full OpenSTA report: setup (max)</summary>

```
Startpoint: _16599_ (rising edge-triggered flip-flop clocked by clk)
Endpoint: _17307_ (rising edge-triggered flip-flop clocked by clk)
Path Group: clk
Path Type: max

      Cap      Slew     Delay      Time   Description
-------------------------------------------------------------------------------
             0.0000    0.0000    0.0000   clock clk (rise edge)
                       0.0000    0.0000   clock network delay (ideal)
             0.0000    0.0000    0.0000 ^ _16599_/CLK (sky130_fd_sc_hd__dfxtp_1)
   1.2266    7.8062    5.5017    5.5017 ^ _16599_/Q (sky130_fd_sc_hd__dfxtp_1)
             7.8062    0.0022    5.5039 ^ _11026_/A (sky130_fd_sc_hd__clkinv_1)
   0.9173    1.5478    8.1998   13.7037 v _11026_/Y (sky130_fd_sc_hd__clkinv_1)
             1.5478    0.0011   13.7048 v _11566_/A2 (sky130_fd_sc_hd__o21ai_0)
   0.0029    0.3829    0.3923   14.0971 ^ _11566_/Y (sky130_fd_sc_hd__o21ai_0)
             0.3829    0.0050   14.1021 ^ _11567_/B1 (sky130_fd_sc_hd__a21oi_1)
   0.0020    0.4182    0.0109   14.1131 v _11567_/Y (sky130_fd_sc_hd__a21oi_1)
             0.4182    0.0034   14.1165 v _11576_/A3 (sky130_fd_sc_hd__o311ai_0)
   0.0027    0.3205    0.2763   14.3928 ^ _11576_/Y (sky130_fd_sc_hd__o311ai_0)
             0.3205    0.0048   14.3976 ^ _11577_/A (sky130_fd_sc_hd__nand3_1)
   0.0027    0.0965    0.0659   14.4635 v _11577_/Y (sky130_fd_sc_hd__nand3_1)
             0.0966    0.0048   14.4682 v _11601_/C1 (sky130_fd_sc_hd__o211ai_1)
   0.0022    0.1574    0.0627   14.5309 ^ _11601_/Y (sky130_fd_sc_hd__o211ai_1)
             0.1574    0.0037   14.5346 ^ _11602_/B1 (sky130_fd_sc_hd__o21ai_0)
   0.0022    0.0894    0.0486   14.5832 v _11602_/Y (sky130_fd_sc_hd__o21ai_0)
             0.0895    0.0037   14.5870 v _17307_/D (sky130_fd_sc_hd__dfxtp_1)
                                14.5870   data arrival time

             0.0000    8.2500    8.2500   clock clk (rise edge)
                       0.0000    8.2500   clock network delay (ideal)
                      -0.4000    7.8500   clock uncertainty
                       0.0000    7.8500   clock reconvergence pessimism
                                 7.8500 ^ _17307_/CLK (sky130_fd_sc_hd__dfxtp_1)
                      -0.0785    7.7715   library setup time
                                 7.7715   data required time
-------------------------------------------------------------------------------
                                 7.7715   data required time
                               -14.5870   data arrival time
-------------------------------------------------------------------------------
                                -6.8155   slack (VIOLATED)
```
</details>

<details>
<summary>Full OpenSTA report: hold (min)</summary>

```
Startpoint: _17716_ (rising edge-triggered flip-flop clocked by clk)
Endpoint: _17249_ (rising edge-triggered flip-flop clocked by clk)
Path Group: clk
Path Type: min

      Cap      Slew     Delay      Time   Description
-------------------------------------------------------------------------------
             0.0000    0.0000    0.0000   clock clk (rise edge)
                       0.0000    0.0000   clock network delay (ideal)
             0.0000    0.0000    0.0000 ^ _17716_/CLK (sky130_fd_sc_hd__dfxtp_1)
   0.0021    0.0278    0.1780    0.1780 ^ _17716_/Q (sky130_fd_sc_hd__dfxtp_1)
             0.0282    0.0036    0.1816 ^ _17249_/D (sky130_fd_sc_hd__dfxtp_1)
                                 0.1816   data arrival time

             0.0000    0.0000    0.0000   clock clk (rise edge)
                       0.0000    0.0000   clock network delay (ideal)
                       0.1000    0.1000   clock uncertainty
                       0.0000    0.1000   clock reconvergence pessimism
                                 0.1000 ^ _17249_/CLK (sky130_fd_sc_hd__dfxtp_1)
                      -0.0194    0.0806   library hold time
                                 0.0806   data required time
-------------------------------------------------------------------------------
                                 0.0806   data required time
                                -0.1816   data arrival time
-------------------------------------------------------------------------------
                                 0.1010   slack (MET)
```
</details>

---

## 7. Step 6: WNS vs TNS

<!-- Upload the hand-written answer as Step6_Answer.jpeg, then remove the two comment markers around the next line -->
<!-- <img src="Step6_Answer.jpeg" width="500"> -->

At ff_100C_1v95:

| | Reference (10 ns) | Mine (8.25 ns, 0.40 uncertainty) |
|---|---|---|
| WNS | -4.6655 ns | -6.8155 ns |
| TNS | -1823.2086 ns | -3921.6184 ns |
| Failing endpoints | 976 | 976 |
| Average slack of a failing endpoint | about -1.87 ns | about -4.02 ns |

- WNS is one path only (the worst one). TNS adds the negative slack of every failing endpoint. At my period **976 endpoints fail**, and their average slack is about -4.0 ns.
- Going from the reference to my SDC, every setup path got 1.75 ns (period) + 0.40 ns (uncertainty) = 2.15 ns worse. WNS therefore moved by 2.15 ns, but TNS moved by 976 x 2.15 = 2098.4 ns. The measured change is 3921.6 - 1823.2 = 2098.4 ns, so it matches. TNS does not change 1:1 with the period because it is multiplied by the number of failing endpoints.
- At this corner the failing set did not grow: the same 976 endpoints fail in both runs. If the period were reduced much further, endpoints that currently pass would also start to fail and TNS would fall even faster. That is an expectation and not something I measured.

---

## 8. Conclusion

At ff_100C_1v95 the hand prediction (setup -6.8155 ns, hold +0.1010 ns) matched the OpenSTA result exactly, and the other 12 corners moved by the same 2.15 ns (setup) and 0.10 ns (hold). This is because the design has one ideal clock, so each path's slack depends linearly on the period and the uncertainty. The same simple rule does not work for TNS: it changed by 2098.4 ns and not by 2.15 ns, because the same 976 failing endpoints each got 2.15 ns worse. The worst setup path is dominated by two cells that drive fanouts of 519 and 431, which suggests the design needs buffering (this is my reading of the report, the report itself does not say it). Hold passes in all 13 corners; setup fails in all 13 at both clock periods.

---

## 9. Notes and deviations (for honesty and reproducibility)

- OpenSTA 2.3.1 (a May 2022 version) was used, because newer versions do not build on this Ubuntu 18.04 VM. Yosys is version 0.7.
- Yosys 0.7 cannot parse `avsddac.lib`, so for synthesis only the DAC is replaced by a black-box stub (`avsddac_blackbox.v`). The simulation still uses the real `avsddac.v` model.
- OpenSTA 2.3.1 rejects `//` comment lines in `avsdpll.lib`. A cleaned copy was made with those commented-out lines removed (`sed -i '/^[[:space:]]*\/\//d'`). The original file is untouched.
- Each corner is run in a fresh `sta` process so libraries cannot mix between corners.
- Synthesis used the `tt_025C_1v80` library shipped in the repo. The STA corners use 13 libraries from one PDK source. The PDK `tt_025C_1v80` file differs from the repo one (`default_fanout_load` 1.0 vs 0.0, and wire-load tables present), so the tt row here (-9.9146 ns) is different from a quick early test with the repo library (-8.70 ns). All 13 corners use the same source, so they can be compared with each other.

---

## 10. Code

All scripts shown below are also stored as files in this repository (click to open):

| Purpose | File |
|---|---|
| Yosys synthesis script | [yosys_synth.ys](yosys_synth.ys) |
| DAC black-box stub for Yosys | [avsddac_blackbox.v](avsddac_blackbox.v) |
| SDC, reference (10 ns) | [ref_period10.sdc](ref_period10.sdc) |
| SDC, mine (8.25 ns, uncertainty 0.40 / 0.10) | [my_period8p25.sdc](my_period8p25.sdc) |
| STA Tcl, one corner | [run_sta_corner.tcl](run_sta_corner.tcl) |
| STA loop over the 13 corners | [run_all_corners.sh](run_all_corners.sh) |
| Step 5 deep-dive Tcl | [step5_deepdive.tcl](step5_deepdive.tcl) |
| Failing-endpoint count Tcl | [count_fail.tcl](count_fail.tcl) |
| Plotting script | [plot_graphs.py](plot_graphs.py) |
| Cleaned PLL library for OpenSTA 2.3.1 | [avsdpll.lib](avsdpll.lib) |
| Reference results (CSV) | [ref_summary.csv](ref_summary.csv) |
| My results (CSV) | [mine_summary.csv](mine_summary.csv) |

The same code is also shown inline below (click to expand).

<details>
<summary>Yosys: <code>yosys_synth.ys</code> (run from the <code>src</code> folder: <code>yosys -s script/yosys_synth.ys</code>)</summary>

```tcl
read_verilog ./module/vsdbabysoc.v
read_verilog -I./include ../output/compiled_tlv/rvmyth.v
read_verilog -I./include ./module/clk_gate.v
read_liberty -lib ./lib/avsdpll.lib
read_verilog ./module/avsddac_blackbox.v
read_liberty -lib ./lib/sky130_fd_sc_hd__tt_025C_1v80.lib
synth -top vsdbabysoc
dfflibmap -liberty ./lib/sky130_fd_sc_hd__tt_025C_1v80.lib
opt
abc -liberty ./lib/sky130_fd_sc_hd__tt_025C_1v80.lib -script +strash;scorr;ifraig;retime;{D};strash;dch,-f;map,-M,1,{D}
flatten
setundef -zero
clean -purge
rename -enumerate
stat
write_verilog -noattr ../output/synth/vsdbabysoc.synth.v
```
</details>

<details>
<summary>Black-box stub for the DAC (<code>avsddac_blackbox.v</code>)</summary>

```verilog
(* blackbox *)
module avsddac (OUT, D, VREFH, VREFL);
  output OUT;
  input [9:0] D;
  input VREFH;
  input VREFL;
endmodule
```
</details>

<details>
<summary>Simulation commands (pre-synthesis and post-synthesis)</summary>

```bash
# pre-synthesis (RTL)
mkdir -p output/pre_synth_sim
iverilog -o output/pre_synth_sim/pre_synth_sim.out -DPRE_SYNTH_SIM \
  -I src/include -I src/module src/module/testbench.v
cd output/pre_synth_sim && vvp pre_synth_sim.out && cd ../..

# post-synthesis (GLS)
mkdir -p output/post_synth_sim
iverilog -o output/post_synth_sim/post_synth_sim.out \
  -DPOST_SYNTH_SIM -DFUNCTIONAL -DUNIT_DELAY=#1 \
  src/module/testbench.v \
  -I src/include -I src/module -I src/gls_model -I output/synth
cd output/post_synth_sim && vvp post_synth_sim.out
```
In GTKWave: Time, Move To Time, `17120 ns`; right-click `RV_TO_DAC` and choose Data Format, Decimal.
</details>

<details>
<summary>SDC files</summary>

`ref_period10.sdc`
```tcl
set_units -time ns
create_clock [get_pins {pll/CLK}] -name clk -period 10
```

`my_period8p25.sdc`
```tcl
set_units -time ns
create_clock [get_pins {pll/CLK}] -name clk -period 8.25
set_clock_uncertainty -setup 0.40 [get_clocks clk]
set_clock_uncertainty -hold 0.10 [get_clocks clk]
```
</details>

<details>
<summary>STA Tcl: one corner (<code>run_sta_corner.tcl</code>)</summary>

```tcl
set corner $::env(CORNER)
set sdc    $::env(SDC)
read_liberty timing_libs/sky130_fd_sc_hd__${corner}.lib
read_liberty sta_libs/avsdpll.lib
read_liberty sta_libs/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc $sdc
puts "== CORNER $corner =="
puts "-- worst setup"
report_worst_slack -max -digits 4
puts "-- worst hold"
report_worst_slack -min -digits 4
puts "-- wns"
report_wns -digits 4
puts "-- tns"
report_tns -digits 4
report_checks -path_delay min_max -fields {nets cap slew input_pins fanout} -digits 4
```
</details>

<details>
<summary>STA loop over the 13 corners (<code>run_all_corners.sh</code>)</summary>

```bash
#!/bin/bash
# usage: ./run_all_corners.sh <tag> <sdc file>
TAG=$1
SDC=$2
OUT=sta_output/$TAG
mkdir -p $OUT
echo "corner,worst_setup,worst_hold,wns,tns" > $OUT/summary.csv
for c in tt_025C_1v80 ff_100C_1v65 ff_100C_1v95 ff_n40C_1v56 ff_n40C_1v65 ff_n40C_1v76 \
         ss_100C_1v40 ss_100C_1v60 ss_n40C_1v28 ss_n40C_1v35 ss_n40C_1v40 ss_n40C_1v44 ss_n40C_1v76; do
  echo "running $c ..."
  CORNER=$c SDC=$SDC sta -exit run_sta_corner.tcl > $OUT/$c.log 2>&1
  setup=$(grep -A1 -e '-- worst setup' $OUT/$c.log | tail -1 | awk '{print $3}')
  hold=$(grep -A1 -e '-- worst hold'  $OUT/$c.log | tail -1 | awk '{print $3}')
  wns=$(grep -A1 -e '-- wns' $OUT/$c.log | tail -1 | awk '{print $2}')
  tns=$(grep -A1 -e '-- tns' $OUT/$c.log | tail -1 | awk '{print $2}')
  echo "$c,$setup,$hold,$wns,$tns" >> $OUT/summary.csv
done
cat $OUT/summary.csv
```
Run: `./run_all_corners.sh ref src/sdc/ref_period10.sdc` and `./run_all_corners.sh mine src/sdc/my_period8p25.sdc`
</details>

<details>
<summary>Step 5 deep dive and failing-endpoint count</summary>

`step5_deepdive.tcl`
```tcl
read_liberty timing_libs/sky130_fd_sc_hd__ff_100C_1v95.lib
read_liberty sta_libs/avsdpll.lib
read_liberty sta_libs/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc src/sdc/my_period8p25.sdc
report_checks -path_delay max -fields {slew cap input_pins fanout} -digits 4 > sta_output/mine/step5_setup_ff_100C_1v95.txt
report_checks -path_delay min -fields {slew cap input_pins fanout} -digits 4 > sta_output/mine/step5_hold_ff_100C_1v95.txt
```

`count_fail.tcl`
```tcl
read_liberty timing_libs/sky130_fd_sc_hd__ff_100C_1v95.lib
read_liberty sta_libs/avsdpll.lib
read_liberty sta_libs/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc $::env(SDC)
report_checks -path_delay max -group_count 100000 -endpoint_count 1 -slack_max 0 -format end > $::env(OUTF)
```
Count: `grep -c "(VIOLATED)" sta_output/mine/fail_ff.txt`
</details>

<details>
<summary>Plotting script (<code>plot_graphs.py</code>)</summary>

```python
import csv, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(path):
    with open(path) as f:
        return list(csv.DictReader(f))

ref  = load("sta_output/ref/summary.csv")
mine = load("sta_output/mine/summary.csv")
corners = [r["corner"] for r in ref]
x = list(range(len(corners)))
os.makedirs("graphs", exist_ok=True)

for key, title in [("worst_setup", "Worst Setup Slack"),
                   ("worst_hold",  "Worst Hold Slack"),
                   ("wns", "WNS"),
                   ("tns", "TNS")]:
    plt.figure(figsize=(11, 5))
    plt.plot(x, [float(r[key]) for r in ref],  "o-", label="Reference (10 ns, no uncertainty)")
    plt.plot(x, [float(r[key]) for r in mine], "s-", label="Mine (8.25 ns, setup 0.40 / hold 0.10)")
    plt.xticks(x, corners, rotation=60, ha="right")
    plt.ylabel("ns")
    plt.title(title + " vs corner")
    plt.grid(True)
    plt.legend()
    plt.tight_layout()
    plt.savefig("graphs/%s.png" % key, dpi=150)
    plt.close()
```
</details>

<details>
<summary>Setup of libraries</summary>

```bash
# 13 PDK corner libraries (about 165 MB, not stored in this repo)
mkdir -p timing_libs && cd timing_libs
for c in tt_025C_1v80 ff_100C_1v65 ff_100C_1v95 ff_n40C_1v56 ff_n40C_1v65 ff_n40C_1v76 \
         ss_100C_1v40 ss_100C_1v60 ss_n40C_1v28 ss_n40C_1v35 ss_n40C_1v40 ss_n40C_1v44 ss_n40C_1v76; do
  curl -L -O -C - "https://raw.githubusercontent.com/efabless/skywater-pdk-libs-sky130_fd_sc_hd/master/timing/sky130_fd_sc_hd__$c.lib"
done
cd ..

# cleaned PLL/DAC libraries for OpenSTA 2.3.1
mkdir -p sta_libs
cp src/lib/avsdpll.lib src/lib/avsddac.lib sta_libs/
sed -i '/^[[:space:]]*\/\//d' sta_libs/avsdpll.lib
```
</details>
