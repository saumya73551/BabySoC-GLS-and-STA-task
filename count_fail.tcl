read_liberty timing_libs/sky130_fd_sc_hd__ff_100C_1v95.lib
read_liberty sta_libs/avsdpll.lib
read_liberty sta_libs/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc $::env(SDC)
report_checks -path_delay max -group_count 100000 -endpoint_count 1 -slack_max 0 -format end > $::env(OUTF)
