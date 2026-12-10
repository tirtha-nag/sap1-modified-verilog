create_clock -name clk -period 10 -waveform {0 5} [get_ports "clk"]
set_clock_transition -rise 0.1 [get_clocks "clk"]
set_clock_transition -fall 0.1 [get_clocks "clk"]
set_clock_uncertainty 0.01 [get_ports "clk"]

# Input delays mapped to your SAP_1 input ports
set_input_delay -max 1.0 [get_ports "reset"] -clock [get_clocks "clk"]
set_input_delay -max 1.0 [get_ports "mem_reset"] -clock [get_clocks "clk"]
set_input_delay -max 1.0 [get_ports "wr_en"] -clock [get_clocks "clk"]
set_input_delay -max 1.0 [get_ports "wr_addr"] -clock [get_clocks "clk"]
set_input_delay -max 1.0 [get_ports "wr_data"] -clock [get_clocks "clk"]

# Output delays mapped to your SAP_1 output ports
set_output_delay -max 1.0 [get_ports "out_reg"] -clock [get_clocks "clk"]
set_output_delay -max 1.0 [get_ports "hlt"] -clock [get_clocks "clk"]
set_output_delay -max 1.0 [get_ports "acc_out"] -clock [get_clocks "clk"]
set_output_delay -max 1.0 [get_ports "w_bus"] -clock [get_clocks "clk"]



