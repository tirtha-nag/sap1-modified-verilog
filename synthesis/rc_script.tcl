set_db lib_search_path ../lib/
set_db hdl_search_path ../rtl/
set_db library fast_vdd1v0_basicCells.lib
read_hdl SAP_1_23121060_Tirtha-nag.v
elaborate
read_sdc ../constraint/constraints_top.sdc
syn_generic
syn_map

#synthesize -to_mapped -effort medium
write_hdl > SAP_1_23121060_Tirtha-nag_netlist.v
write_sdc > SAP_1_23121060_Tirtha-nag_sdc.sdc
