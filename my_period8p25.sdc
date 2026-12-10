set_units -time ns
create_clock [get_pins {pll/CLK}] -name clk -period 8.25
set_clock_uncertainty -setup 0.40 [get_clocks clk]
set_clock_uncertainty -hold 0.10 [get_clocks clk]
