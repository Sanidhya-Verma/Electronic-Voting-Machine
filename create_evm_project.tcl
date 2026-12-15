set script_dir [file dirname [file normalize [info script]]]
set proj_name  "EVM_PYNQZ2_VIO"
set proj_dir   "$script_dir/$proj_name"

create_project $proj_name $proj_dir -part xc7z020clg400-1 -force

add_files -fileset sources_1 [list \
    "$script_dir/src/clk_div_debounce.v" \
    "$script_dir/src/button_conditioner.v" \
    "$script_dir/src/fault_detector.v" \
    "$script_dir/src/voter_token_ram.v" \
    "$script_dir/src/pin_lock_fsm.v" \
    "$script_dir/src/master_election_fsm.v" \
    "$script_dir/src/vote_counters.v" \
    "$script_dir/src/evm_top.v" \
]

add_files -fileset constrs_1 "$script_dir/constraints/pynq_z2_evm.xdc"
add_files -fileset sim_1 "$script_dir/sim/tb_evm_top.v"

create_ip -name vio -vendor xilinx.com -library ip -module_name vio_0
set_property -dict [list \
    CONFIG.C_NUM_PROBE_IN {4} \
    CONFIG.C_NUM_PROBE_OUT {1} \
    CONFIG.C_PROBE_IN0_WIDTH {8} \
    CONFIG.C_PROBE_IN1_WIDTH {3} \
    CONFIG.C_PROBE_IN2_WIDTH {7} \
    CONFIG.C_PROBE_IN3_WIDTH {1} \
    CONFIG.C_PROBE_OUT0_WIDTH {1} \
    CONFIG.C_PROBE_OUT0_INIT_VAL {0x0} \
] [get_ips vio_0]

generate_target all [get_ips vio_0]

set_property top evm_top    [current_fileset]
set_property top tb_evm_top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

set_property AUTO_INCREMENTAL_CHECKPOINT 0 [get_runs synth_1]
