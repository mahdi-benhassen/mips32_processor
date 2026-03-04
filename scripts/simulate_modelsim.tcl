# ModelSim/QuestaSim Simulation Script
# Usage: vsim -c -do simulate_modelsim.tcl

# Create work library
vlib work
vmap work work

# Compile RTL files
puts "Compiling RTL files..."
vcom -work work ../rtl/mips32_pkg.vhd
vcom -work work ../rtl/register_file.vhd
vcom -work work ../rtl/alu.vhd
vcom -work work ../rtl/control_unit.vhd
vcom -work work ../rtl/instruction_memory.vhd
vcom -work work ../rtl/data_memory.vhd
vcom -work work ../rtl/hazard_detection_unit.vhd
vcom -work work ../rtl/forwarding_unit.vhd
vcom -work work ../rtl/program_counter.vhd
vcom -work work ../rtl/mips32_processor_full.vhd

# Compile testbench
puts "Compiling testbench..."
vcom -work work ../testbench/mips32_tb_with_programs.vhd

# Load design
puts "Loading design..."
vsim -t ns work.mips32_tb_with_programs

# Add waves
puts "Adding signals to waveform..."
add wave -group "Processor" -radix hex sim:/mips32_tb_with_programs/uut/*
add wave -group "IF Stage" -radix hex sim:/mips32_tb_with_programs/uut/if_*
add wave -group "ID Stage" -radix hex sim:/mips32_tb_with_programs/uut/id_*
add wave -group "EX Stage" -radix hex sim:/mips32_tb_with_programs/uut/ex_*
add wave -group "MEM Stage" -radix hex sim:/mips32_tb_with_programs/uut/mem_*
add wave -group "WB Stage" -radix hex sim:/mips32_tb_with_programs/uut/wb_*

# Run simulation
puts "Running simulation..."
run 10 us

# Save waveform
puts "Saving waveform..."
write format wave -window .main_pane.wave.interior.cs.body.pw.wf wave.do

puts "Simulation completed!"
quit -f
