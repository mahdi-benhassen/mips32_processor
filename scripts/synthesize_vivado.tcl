# Vivado Synthesis Script
# Usage: vivado -mode batch -source synthesize_vivado.tcl

# Set project name
set project_name "mips32_processor"
set part_name "xc7a35ticsg324-1L"  ;# Artix-7 35T (adjust for your FPGA)

# Create project
puts "Creating project $project_name..."
create_project $project_name ./vivado_project -part $part_name -force

# Add source files
puts "Adding source files..."
read_vhdl ../rtl/mips32_pkg.vhd
read_vhdl ../rtl/register_file.vhd
read_vhdl ../rtl/alu.vhd
read_vhdl ../rtl/control_unit.vhd
read_vhdl ../rtl/instruction_memory.vhd
read_vhdl ../rtl/data_memory.vhd
read_vhdl ../rtl/hazard_detection_unit.vhd
read_vhdl ../rtl/forwarding_unit.vhd
read_vhdl ../rtl/program_counter.vhd
read_vhdl ../rtl/mips32_processor.vhd

# Set top module
puts "Setting top module..."
set_property top mips32_processor [get_filesets sources_1]

# Run synthesis
puts "Running synthesis..."
synth_design -top mips32_processor -part $part_name

# Generate reports
puts "Generating reports..."
report_utilization -file ./reports/utilization_report.txt
report_timing -file ./reports/timing_report.txt

# Save checkpoint
write_checkpoint -force ./checkpoints/post_synthesis.dcp

puts "Synthesis completed!"
puts "Reports saved in ./reports/"
