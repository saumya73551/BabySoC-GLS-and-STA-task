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
