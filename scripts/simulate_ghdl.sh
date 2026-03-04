#!/bin/bash
# Simulation script for GHDL

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}MIPS32 Processor Simulation with GHDL${NC}"
echo "======================================"

# Create work directory
mkdir -p work
cd work

# Clean previous builds
rm -f *.o *.cf *.ghw

echo -e "${YELLOW}Analyzing RTL files...${NC}"

# Analyze packages
echo "  -> mips32_pkg.vhd"
ghdl -a ../rtl/mips32_pkg.vhd
if [ $? -ne 0 ]; then exit 1; fi

# Analyze components
echo "  -> register_file.vhd"
ghdl -a ../rtl/register_file.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> alu.vhd"
ghdl -a ../rtl/alu.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> control_unit.vhd"
ghdl -a ../rtl/control_unit.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> instruction_memory.vhd"
ghdl -a ../rtl/instruction_memory.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> data_memory.vhd"
ghdl -a ../rtl/data_memory.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> hazard_detection_unit.vhd"
ghdl -a ../rtl/hazard_detection_unit.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> forwarding_unit.vhd"
ghdl -a ../rtl/forwarding_unit.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> program_counter.vhd"
ghdl -a ../rtl/program_counter.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo "  -> mips32_processor_full.vhd"
ghdl -a ../rtl/mips32_processor_full.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo -e "${YELLOW}Analyzing testbench...${NC}"
echo "  -> mips32_tb_with_programs.vhd"
ghdl -a ../testbench/mips32_tb_with_programs.vhd
if [ $? -ne 0 ]; then exit 1; fi

echo -e "${YELLOW}Elaborating design...${NC}"
ghdl -e mips32_tb_with_programs
if [ $? -ne 0 ]; then exit 1; fi

echo -e "${YELLOW}Running simulation...${NC}"
ghdl -r mips32_tb_with_programs --wave=mips32_waveform.ghw --stop-time=10us
if [ $? -ne 0 ]; then exit 1; fi

echo -e "${GREEN}Simulation completed successfully!${NC}"
echo ""
echo "View waveform with:"
echo "  gtkwave work/mips32_waveform.ghw"
echo ""
echo "Or run the waveform script:"
echo "  ./scripts/view_waveform.sh"
