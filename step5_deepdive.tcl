read_liberty timing_libs/sky130_fd_sc_hd__ff_100C_1v95.lib
read_liberty sta_libs/avsdpll.lib
read_liberty sta_libs/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc src/sdc/my_period8p25.sdc
report_checks -path_delay max -fields {slew cap input_pins fanout} -digits 4 > sta_output/mine/step5_setup_ff_100C_1v95.txt
report_checks -path_delay min -fields {slew cap input_pins fanout} -digits 4 > sta_output/mine/step5_hold_ff_100C_1v95.txt
