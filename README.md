
# BabySoC GLS & Multi-Corner Static Timing Analysis (STA)

RTL-to-GLS verification and 13-corner Static Timing Analysis on VSDBabySoC using Yosys, Icarus Verilog, GTKWave and OpenSTA.

This project focuses on RTL and Gate-Level Simulation comparison, multi-corner timing analysis, setup and hold slack prediction, critical-path analysis, and TNS evaluation.

---

## Project Overview

This project performs Gate-Level Simulation (GLS) and Multi-Corner Static Timing Analysis (STA) on the VSDBabySoC design.

The objective is to compare RTL and gate-level simulation results, analyze timing across 13 Process-Voltage-Temperature (PVT) corners, and study the effect of clock period and clock uncertainty on setup and hold timing.

## 1. Project Objectives

- Perform pre-synthesis RTL simulation.
- Perform post-synthesis Gate-Level Simulation.
- Compare RTL and GLS waveforms.
- Synthesize the VSDBabySoC design using Yosys.
- Perform STA using OpenSTA.
- Analyze timing across 13 PVT corners.
- Compare reference and modified timing constraints.
- Analyze critical setup and hold paths.
- Study fanout, capacitance and slew.
- Generate four timing comparison graphs.

## 2. Tools and Technologies

| Tool | Purpose |
|---|---|
| VSDBabySoC | SoC design |
| Icarus Verilog | RTL and GLS simulation |
| GTKWave | Waveform analysis |
| Yosys | Logic synthesis |
| OpenSTA 2.3.1 | Static timing analysis |
| SKY130 HD | Standard-cell library |
| Python | Graph generation |
| Matplotlib | Data visualization |
| Ubuntu | Development environment |

## 3. Unique Design Parameters

| Parameter | Value |
|---|---|
| Clock pin | `pll/CLK` |
| Reference clock period | 10 ns |
| Modified clock period | 8.25 ns |
| Setup uncertainty | 0.40 ns |
| Hold uncertainty | 0.10 ns |
| PVT corners | 13 |
| Timing analysis | Setup and Hold |

## 4. Design Flow

The complete implementation flow is:

1. VSDBabySoC RTL design
2. RTL simulation using Icarus Verilog
3. Waveform analysis using GTKWave
4. Synthesis using Yosys
5. Gate-Level Simulation
6. Library and SDC configuration
7. Multi-corner STA using OpenSTA
8. Critical-path analysis
9. Graph generation
10. Final timing comparison

### Project Flow Diagram

<p align="center">
  <img src="./flow_diagram_STA_GLS.jpeg" width="650" alt="BabySoC GLS and STA Project Flow">
</p>

## 5. RTL and Gate-Level Simulation

### 5.1 Pre-Synthesis RTL Simulation

The original RTL design was simulated using Icarus Verilog.

Waveforms were examined using GTKWave to observe the behavior of the design before synthesis.

<p align="center">
  <img src="./pre_synth_sim.png" width="700" alt="Pre-Synthesis RTL Simulation">
</p>

### 5.2 Post-Synthesis Gate-Level Simulation

The synthesized gate-level netlist was simulated to verify the behavior of the gate-level implementation.

<p align="center">
  <img src="./post_synth_sim.png" width="700" alt="Post-Synthesis Gate-Level Simulation">
</p>

### 5.3 RTL vs GLS Comparison

At the selected checkpoint of 17.12 us:

| Signal | RTL | GLS |
|---|---:|---:|
| RV_TO_DAC[9:0] | 320 | 320 |
| OUT | 0 | 0 |

Both simulations produce matching values at the selected checkpoint.

<p align="center">
  <img src="./Screenshot%202026-12-09%20181326.png" width="700" alt="RTL and GLS Waveform Comparison">
</p>

### 5.4 Initial X-State and Reset Observation

The RTL waveform showed:

- `RV_TO_DAC` initially contains unknown (X) values.
- Unknown values remain approximately until 160 ns.
- Reset becomes HIGH at approximately 20 ns.
- Reset becomes LOW at approximately 120 ns.

These observations help understand the initial simulation behavior and reset operation.

<p align="center">
  <img src="./Screenshot%202026-12-09%20183149.png" width="700" alt="Simulation Startup and Reset Waveform">
</p>

## 6. OpenSTA Setup

OpenSTA version 2.3.1 was installed and used for timing analysis.

The synthesis netlist was linked with the SKY130 standard-cell libraries.

Additional PLL and DAC libraries were prepared for compatibility with the OpenSTA Liberty parser.

The original library files were preserved. Separate copies were used for STA after removing unsupported commented-out lines from the PLL library.

### 6.1 Reference SDC

```tcl
set_units -time ns
create_clock [get_pins {pll/CLK}] -name clk -period 10
```

### 6.2 Modified SDC

```tcl
set_units -time ns
create_clock [get_pins {pll/CLK}] -name clk -period 8.25
set_clock_uncertainty -setup 0.40 [get_clocks clk]
set_clock_uncertainty -hold 0.10 [get_clocks clk]
```

## 7. Multi-Corner PVT Analysis

STA was performed across 13 PVT corners using SKY130 HD timing libraries.

### 7.1 PVT Corners

1. `tt_025C_1v80`
2. `ff_100C_1v65`
3. `ff_100C_1v95`
4. `ff_n40C_1v56`
5. `ff_n40C_1v65`
6. `ff_n40C_1v76`
7. `ss_100C_1v40`
8. `ss_100C_1v60`
9. `ss_n40C_1v28`
10. `ss_n40C_1v35`
11. `ss_n40C_1v40`
12. `ss_n40C_1v44`
13. `ss_n40C_1v76`

### 7.2 Timing Parameters

For every corner, the following parameters were collected:

- Worst Setup Slack
- Worst Hold Slack
- Worst Negative Slack (WNS)
- Total Negative Slack (TNS)

## 8. Reference STA Results

Reference clock period: **10 ns**

| PVT Corner | Worst Setup (ns) | Worst Hold (ns) | WNS (ns) | TNS (ns) |
|---|---:|---:|---:|---:|
| tt_025C_1v80 | -9.9146 | 0.3157 | -9.9146 | -4918.4248 |
| ff_100C_1v65 | -7.3489 | 0.2547 | -7.3489 | -3642.0767 |
| ff_100C_1v95 | -4.6655 | 0.2010 | -4.6655 | -1823.2086 |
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

### 8.1 Reference Analysis

- All 13 corners show negative setup slack.
- All 13 corners show positive hold slack.
- The worst setup corner is `ss_n40C_1v28`.
- The tightest hold corner is `ff_100C_1v95`.

## 9. Prediction Before Modified STA

The focus corner selected for prediction was:

**`ff_100C_1v95`**

Reference setup slack:

`-4.6655 ns`

Reference hold slack:

`+0.2010 ns`

### 9.1 Setup Prediction

First, calculate the data arrival time:

\[
X = T_{ref} - Slack_{ref}
\]

\[
X = 10 - (-4.6655)
\]

\[
X = 14.6655\ ns
\]

New setup slack:

\[
Slack_{new} = T_{new} - U_{setup} - X
\]

\[
Slack_{new} = 8.25 - 0.40 - 14.6655
\]

**Predicted setup slack = -6.8155 ns**

### 9.2 Hold Prediction

\[
Slack_{new} = Slack_{ref} - U_{hold}
\]

\[
Slack_{new} = 0.2010 - 0.10
\]

**Predicted hold slack = +0.1010 ns**

### Calculation Evidence

<p align="center">
  <img src="./Calculation.jpeg" width="550" alt="Setup and Hold Slack Calculations">
</p>

## 10. Modified Multi-Corner STA

The same 13 PVT corners were analyzed using:

- Clock period: 8.25 ns
- Setup uncertainty: 0.40 ns
- Hold uncertainty: 0.10 ns

### 10.1 Prediction vs Actual Result

Focus corner: `ff_100C_1v95`

| Parameter | Predicted | Actual |
|---|---:|---:|
| Worst Setup Slack | -6.8155 ns | -6.8155 ns |
| Worst Hold Slack | +0.1010 ns | +0.1010 ns |

The predicted setup and hold slack matched the actual OpenSTA results to four decimal places.

Across the 13 corners:

- Setup slack decreased by 2.15 ns.
- Hold slack decreased by 0.10 ns.

The setup change consists of a 1.75 ns clock-period reduction and an additional 0.40 ns setup uncertainty.

## 11. Timing Comparison Graphs

Four graphs were generated using Python and Matplotlib to compare timing results across the 13 PVT corners.

### 11.1 Worst Setup Slack

<p align="center">
  <img src="./worst_setup.png" width="700" alt="Worst Setup Slack Across 13 PVT Corners">
</p>

### 11.2 Worst Hold Slack

<p align="center">
  <img src="./worst_hold.png" width="700" alt="Worst Hold Slack Across 13 PVT Corners">
</p>

### 11.3 Worst Negative Slack (WNS)

<p align="center">
  <img src="./wns.png" width="700" alt="WNS Across 13 PVT Corners">
</p>

### 11.4 Total Negative Slack (TNS)

<p align="center">
  <img src="./tns.png" width="700" alt="TNS Across 13 PVT Corners">
</p>

## 12. Critical Path Analysis

Detailed timing analysis was performed at `ff_100C_1v95` using the modified SDC.

### 12.1 Setup Critical Path

- Startpoint: `_16599_`
- Endpoint: `_17307_`

| Cell | Type | Delay (ns) |
|---|---|---:|
| _16599_ | dfxtp_1 | 5.5017 |
| _11026_ | clkinv_1 | 8.1998 |
| _11566_ | o21ai_0 | 0.3923 |
| _11567_ | a21oi_1 | 0.0109 |
| _11576_ | o311ai_0 | 0.2763 |
| _11577_ | nand3_1 | 0.0659 |
| _11601_ | o211ai_1 | 0.0627 |
| _11602_ | o21ai_0 | 0.0486 |

Data arrival time: `14.5870 ns`

Data required time: `7.7715 ns`

**Setup slack: -6.8155 ns (VIOLATED)**

### 12.2 High-Fanout Analysis

| Cell | Fanout | Capacitance |
|---|---:|---:|
| _16599_/Q | 519 | 1.2266 |
| _11026_/Y | 431 | 0.9173 |

The first two cells contribute most of the path delay.

The large fanout and capacitance indicate heavy loading on these nets.

### Setup Path Evidence

<p align="center">
  <img src="./Setup_Path.jpeg" width="550" alt="Hand-Drawn Setup Critical Path">
</p>

<p align="center">
  <img src="./worst_steup_slack.jpeg" width="550" alt="Worst Setup Slack Evidence">
</p>

### 12.3 Hold Critical Path

- Startpoint: `_17716_`
- Endpoint: `_17249_`

| Element | Delay (ns) |
|---|---:|
| Starting flip-flop CLK-to-Q | 0.1780 |
| Connecting net | 0.0036 |

Data arrival time: `0.1816 ns`

Data required time: `0.0806 ns`

**Hold slack: +0.1010 ns (MET)**

### Hold Path Evidence

<p align="center">
  <img src="./Hold_Path.jpeg" width="550" alt="Hand-Drawn Hold Critical Path">
</p>

## 13. Key Observations

1. RTL and GLS produced matching output values at the selected checkpoint.
2. All 13 corners showed setup timing violations at the reference clock period.
3. All 13 corners showed positive hold slack.
4. Reducing the clock period from 10 ns to 8.25 ns reduced setup slack by 1.75 ns.
5. Adding 0.40 ns setup uncertainty further reduced setup slack.
6. The total setup slack reduction was 2.15 ns.
7. Adding 0.10 ns hold uncertainty reduced hold slack by 0.10 ns.
8. The predicted setup and hold slack at `ff_100C_1v95` matched the actual results.
9. The setup-critical path was dominated by two heavily loaded cells.
10. The worst setup corner was `ss_n40C_1v28`.

## 14. Conclusion

This project demonstrates RTL-to-GLS verification and multi-corner static timing analysis of the VSDBabySoC design.

The analysis highlights the impact of PVT variations, clock period and clock uncertainty on setup and hold timing.

The prediction exercise at `ff_100C_1v95` matched the actual OpenSTA results, validating the timing calculations for the selected design constraints.

The critical-path analysis also highlighted the importance of fanout, capacitance and signal slew in determining timing performance.

---

## 15. Repository Structure

```text
VSDBabySoC/
│
├── src/
│   ├── module/
│   │   └── avsddac_blackbox.v
│   ├── script/
│   │   └── yosys_synth.ys
│   └── sdc/
│       ├── ref_period10.sdc
│       └── my_period8p25.sdc
│
├── sta_libs/
├── timing_libs/
│
├── sta_output/
│   ├── ref/
│   │   ├── summary.csv
│   │   └── corner reports
│   └── mine/
│       ├── summary.csv
│       ├── step5_setup_ff_100C_1v95.txt
│       └── step5_hold_ff_100C_1v95.txt
│
├── flow_diagram_STA_GLS.jpeg
├── pre_synth_sim.png
├── post_synth_sim.png
├── Screenshot 2026-12-09 181326.png
├── Screenshot 2026-12-09 181349.png
├── Calculation.jpeg
├── Setup_Path.jpeg
├── Hold_Path.jpeg
├── worst_steup_slack.jpeg
├── worst_setup.png
├── worst_hold.png
├── wns.png
├── tns.png
│
├── run_sta_corner.tcl
├── run_all_corners.sh
├── step5_deepdive.tcl
├── plot_graphs.py
└── README.md
```

## References

- VSDBabySoC: https://github.com/manili/VSDBabySoC
- OpenSTA: https://github.com/The-OpenROAD-Project/OpenSTA
- PVT STA Reference: https://github.com/arunkpv/vsd-hdp/blob/main/docs/Day_19.md
- SKY130 PDK: https://github.com/efabless/skywater-pdk-libs-sky130_fd_sc_hd
