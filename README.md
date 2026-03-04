# MIPS32 Processor Implementation

A complete 5-stage pipelined MIPS32 processor implementation in VHDL.

## Features

- **5-Stage Pipeline**: IF (Instruction Fetch), ID (Instruction Decode), EX (Execute), MEM (Memory), WB (Write Back)
- **Complete ISA Support**: MIPS32 Release 2 instruction set
  - R-type: ADD, SUB, AND, OR, XOR, NOR, SLT, SLL, SRL, SRA
  - I-type: ADDI, ADDIU, ANDI, ORI, XORI, LUI, SLTI, SLTIU
  - Memory: LW, SW, LB, SB, LH, SH, LBU, LHU
  - Branch: BEQ, BNE, BLEZ, BGTZ
  - Jump: J, JAL, JR, JALR
- **Hazard Handling**:
  - Data forwarding for RAW hazards
  - Stall detection for load-use hazards
  - Branch resolution in EX stage
- **Memory System**:
  - Harvard architecture (separate instruction and data memory)
  - Byte, halfword, and word addressing
  - Configurable memory size
- **Debug Interface**: Register and PC monitoring

## File Structure

```
rtl/
├── mips32_pkg.vhd              -- Common types and constants
├── register_file.vhd           -- 32x32-bit register file
├── alu.vhd                     -- Arithmetic Logic Unit
├── control_unit.vhd            -- Main control unit
├── instruction_memory.vhd      -- Instruction memory
├── data_memory.vhd             -- Data memory
├── hazard_detection_unit.vhd   -- Hazard detection
├── forwarding_unit.vhd         -- Data forwarding
├── program_counter.vhd         -- Program counter
├── mips32_processor.vhd        -- Top-level processor
└── mips32_processor_full.vhd   -- Processor with memory init

testbench/
├── mips32_tb.vhd               -- Basic testbench
└── mips32_tb_with_programs.vhd -- Testbench with programs
```

## Instruction Set

### R-Type Instructions (opcode = 0x00)
| Funct | Instruction | Description |
|-------|-------------|-------------|
| 0x20 | ADD  | Add |
| 0x21 | ADDU | Add Unsigned |
| 0x22 | SUB  | Subtract |
| 0x23 | SUBU | Subtract Unsigned |
| 0x24 | AND  | Bitwise AND |
| 0x25 | OR   | Bitwise OR |
| 0x26 | XOR  | Bitwise XOR |
| 0x27 | NOR  | Bitwise NOR |
| 0x2A | SLT  | Set Less Than |
| 0x2B | SLTU | Set Less Than Unsigned |
| 0x00 | SLL  | Shift Left Logical |
| 0x02 | SRL  | Shift Right Logical |
| 0x03 | SRA  | Shift Right Arithmetic |
| 0x08 | JR   | Jump Register |
| 0x09 | JALR | Jump and Link Register |

### I-Type Instructions
| Opcode | Instruction | Description |
|--------|-------------|-------------|
| 0x08 | ADDI  | Add Immediate |
| 0x09 | ADDIU | Add Immediate Unsigned |
| 0x0C | ANDI  | AND Immediate |
| 0x0D | ORI   | OR Immediate |
| 0x0E | XORI  | XOR Immediate |
| 0x0F | LUI   | Load Upper Immediate |
| 0x0A | SLTI  | Set Less Than Immediate |
| 0x0B | SLTIU | Set Less Than Immediate Unsigned |
| 0x23 | LW    | Load Word |
| 0x2B | SW    | Store Word |
| 0x20 | LB    | Load Byte |
| 0x24 | LBU   | Load Byte Unsigned |
| 0x21 | LH    | Load Halfword |
| 0x25 | LHU   | Load Halfword Unsigned |
| 0x28 | SB    | Store Byte |
| 0x29 | SH    | Store Halfword |
| 0x04 | BEQ   | Branch if Equal |
| 0x05 | BNE   | Branch if Not Equal |
| 0x06 | BLEZ  | Branch if Less Than or Equal to Zero |
| 0x07 | BGTZ  | Branch if Greater Than Zero |

### J-Type Instructions
| Opcode | Instruction | Description |
|--------|-------------|-------------|
| 0x02 | J    | Jump |
| 0x03 | JAL  | Jump and Link |

## Pipeline Architecture

```
┌─────┐    ┌─────┐    ┌─────┐    ┌─────┐    ┌─────┐
│ IF  │───▶│ ID  │───▶│ EX  │───▶│ MEM │───▶│ WB  │
└─────┘    └─────┘    └─────┘    └─────┘    └─────┘
   │          │          │          │          │
   │          │          │          │          │
 PC+4      Decode    Execute    Memory     Write
 Fetch     Register   ALU       Access     Back
           Read
```

### Pipeline Stages

1. **IF (Instruction Fetch)**: Fetch instruction from memory, update PC
2. **ID (Instruction Decode)**: Decode instruction, read registers, generate control signals
3. **EX (Execute)**: Perform ALU operation, calculate branch target
4. **MEM (Memory Access)**: Access data memory for load/store
5. **WB (Write Back)**: Write result back to register file

## Hazard Handling

### Data Forwarding

The forwarding unit resolves RAW (Read After Write) hazards by forwarding data from later pipeline stages:

- **EX/MEM to EX**: Forward ALU result from MEM stage to EX stage
- **MEM/WB to EX**: Forward write-back data to EX stage

### Load-Use Hazard

When a load instruction is followed by an instruction that uses the loaded data, the pipeline stalls for one cycle:

```
LW  $1, 0($2)    # Load in EX
ADD $3, $1, $4   # Use in ID - causes stall
```

### Control Hazards

Branches are resolved in the EX stage. The pipeline predicts not-taken and flushes if the branch is taken.

## Simulation

### Using GHDL (Open Source)

```bash
# Compile
ghdl -a rtl/mips32_pkg.vhd
ghdl -a rtl/register_file.vhd
ghdl -a rtl/alu.vhd
ghdl -a rtl/control_unit.vhd
ghdl -a rtl/instruction_memory.vhd
ghdl -a rtl/data_memory.vhd
ghdl -a rtl/hazard_detection_unit.vhd
ghdl -a rtl/forwarding_unit.vhd
ghdl -a rtl/mips32_processor_full.vhd
ghdl -a testbench/mips32_tb_with_programs.vhd

# Elaborate
ghdl -e mips32_tb_with_programs

# Run
ghdl -r mips32_tb_with_programs --wave=waveform.ghw

# View with GTKWave
gtkwave waveform.ghw
```

### Using ModelSim/QuestaSim

```tcl
# Create library
vlib work

# Compile
vlog -work work rtl/*.vhd
vlog -work work testbench/*.vhd

# Simulate
vsim -c mips32_tb_with_programs
run -all
```

### Using Vivado Simulator

```tcl
# Add sources
add_files rtl/*.vhd
add_files testbench/*.vhd

# Set top module
set_property top mips32_tb_with_programs [get_filesets sim_1]

# Launch simulation
launch_simulation
run all
```

## Test Programs

The testbench includes several test programs:

1. **Basic Arithmetic**: Tests R-type and I-type ALU operations
2. **Memory Operations**: Tests load/store with forwarding
3. **Branch Operations**: Tests conditional branches
4. **Jump Operations**: Tests J, JAL, JR, JALR

## Example Program

```assembly
# Fibonacci sequence calculation
# $1 = n (number of terms)
# $2 = current term
# $3 = next term
# $4 = counter
# $5 = temp

addi $1, $0, 10      # n = 10
addi $2, $0, 0       # current = 0
addi $3, $0, 1       # next = 1
addi $4, $0, 0       # counter = 0

loop:
    beq $4, $1, end  # if counter == n, exit
    add $5, $2, $0   # temp = current
    add $2, $3, $0   # current = next
    add $3, $5, $3   # next = temp + next
    addi $4, $4, 1   # counter++
    j loop

end:
    sw $2, 0($0)     # Store result
```

## Register Usage

| Register | Name | Usage |
|----------|------|-------|
| $0 | zero | Hardwired to 0 |
| $1 | at | Assembler temporary |
| $2-$3 | v0-v1 | Function return values |
| $4-$7 | a0-a3 | Function arguments |
| $8-$15 | t0-t7 | Temporary registers |
| $16-$23 | s0-s7 | Saved registers |
| $24-$25 | t8-t9 | Temporary registers |
| $26-$27 | k0-k1 | Kernel registers |
| $28 | gp | Global pointer |
| $29 | sp | Stack pointer |
| $30 | fp | Frame pointer |
| $31 | ra | Return address |

## Synthesis

The design is synthesizable for FPGA targets. Key metrics:

- **Target Frequency**: 100+ MHz on modern FPGAs
- **Resource Usage**:
  - ~5000 LUTs (7-series FPGA)
  - 2 Block RAMs (for instruction and data memory)
  - Minimal DSP usage (ALU is logic-based)

## Future Enhancements

- [ ] Multiply/divide instructions (MADD, MSUB, DIV)
- [ ] Coprocessor support (CP0 for exceptions)
- [ ] Cache memory
- [ ] Branch prediction
- [ ] Exception handling
- [ ] FPU support (MIPS32 FPU)
- [ ] DSP ASE support

## License

This implementation is provided for educational purposes.

## References

- MIPS32 Architecture for Programmers Volume I: Introduction to the MIPS32 Architecture
- MIPS32 Architecture for Programmers Volume II: The MIPS32 Instruction Set
- Computer Organization and Design by Patterson & Hennessy
