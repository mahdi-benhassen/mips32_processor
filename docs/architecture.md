# MIPS32 Processor Architecture

## Overview

This document describes the architecture of the 5-stage pipelined MIPS32 processor implementation.

## Pipeline Architecture

The processor implements a classic 5-stage MIPS pipeline:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              5-STAGE PIPELINE                                 │
├───────────┬───────────┬───────────┬───────────┬───────────────────────────────┤
│    IF     │    ID     │    EX     │    MEM    │              WB               │
├───────────┼───────────┼───────────┼───────────┼───────────────────────────────┤
│ Instruction│ Instruction│  Execute   │  Memory   │    Write Back                 │
│   Fetch   │  Decode   │            │  Access   │                               │
├───────────┼───────────┼───────────┼───────────┼───────────────────────────────┤
│ • PC+4    │ • Decode  │ • ALU Op   │ • Load    │ • Select                      │
│ • Fetch   │ • Reg Read│ • Branch   │ • Store   │ • Write Reg                   │
│   Inst    │ • Sign Ext│ • Jump Addr│           │                               │
│           │ • Ctrl Gen│            │           │                               │
└───────────┴───────────┴───────────┴───────────┴───────────────────────────────┘
```

## Stage Details

### 1. IF (Instruction Fetch)

**Function**: Fetch the instruction from instruction memory

**Inputs**:
- PC (Program Counter)

**Outputs**:
- Instruction
- PC+4

**Components**:
- Program Counter (PC) register
- Instruction Memory
- PC increment logic (+4)

**Operation**:
1. Use PC to index instruction memory
2. Calculate PC+4 for sequential execution
3. Select next PC (PC+4, branch target, or jump target)

### 2. ID (Instruction Decode)

**Function**: Decode instruction and read registers

**Inputs**:
- Instruction from IF/ID pipeline register
- PC+4 from IF/ID pipeline register

**Outputs**:
- Register values (RS, RT)
- Sign-extended immediate
- Control signals

**Components**:
- Register File (32 x 32-bit registers)
- Control Unit
- Sign/Zero extension unit
- Branch target calculator

**Operation**:
1. Extract instruction fields (opcode, rs, rt, rd, shamt, funct, immediate)
2. Decode instruction and generate control signals
3. Read register file (RS and RT)
4. Sign/zero extend immediate
5. Calculate branch target address
6. Detect hazards

### 3. EX (Execute)

**Function**: Execute ALU operation

**Inputs**:
- Register values from ID/EX pipeline register
- Sign-extended immediate
- Control signals

**Outputs**:
- ALU result
- Zero flag
- Branch decision

**Components**:
- ALU (Arithmetic Logic Unit)
- ALU control decoder
- Forwarding muxes
- Branch condition evaluator

**Operation**:
1. Select ALU operands (register or forwarded values)
2. Perform ALU operation
3. Calculate branch target
4. Evaluate branch condition
5. Select write register (RT or RD)

### 4. MEM (Memory Access)

**Function**: Access data memory

**Inputs**:
- ALU result (memory address)
- Write data (for stores)
- Control signals

**Outputs**:
- Memory read data

**Components**:
- Data Memory

**Operation**:
1. For loads: read from data memory using ALU result as address
2. For stores: write to data memory
3. Pass ALU result through for non-memory operations

### 5. WB (Write Back)

**Function**: Write result to register file

**Inputs**:
- ALU result or memory data
- Write register address
- Control signals

**Components**:
- Write data mux

**Operation**:
1. Select data to write (ALU result, memory data, or PC+4 for link)
2. Write to register file on falling clock edge

## Hazard Handling

### Data Hazards

#### RAW (Read After Write) Hazards

**Example**:
```
ADD $1, $2, $3   # Writes $1 in WB
SUB $4, $1, $5   # Reads $1 in ID (needs forwarding)
```

**Solution**: Data Forwarding
- Forward from EX/MEM pipeline register (EX hazard)
- Forward from MEM/WB pipeline register (MEM hazard)

**Forwarding Paths**:
```
EX/MEM → EX (forwardA or forwardB = 01)
MEM/WB → EX (forwardA or forwardB = 10)
```

#### Load-Use Hazards

**Example**:
```
LW  $1, 0($2)   # Loads $1 in MEM
ADD $3, $1, $4  # Uses $1 in EX (needs stall)
```

**Solution**: Pipeline Stall
- Detect load instruction in EX stage followed by use in ID stage
- Stall ID and IF stages for one cycle
- Insert bubble (NOP) in pipeline

### Control Hazards

**Example**:
```
BEQ $1, $2, label  # Branch decision in EX
ADD $3, $4, $5     # Fetched speculatively
```

**Solution**: Branch Not Taken Prediction
- Predict branch not taken and continue fetching
- If branch is taken, flush pipeline and fetch from branch target
- Flush signal clears IF/ID and ID/EX pipeline registers

## Control Signals

| Signal | Description | Stages |
|--------|-------------|--------|
| RegDst | Select write register (RT/RD/RA) | ID |
| ALUSrc | Select ALU B operand (reg/imm) | EX |
| MemtoReg | Select write data (ALU/mem) | WB |
| RegWrite | Enable register write | WB |
| MemRead | Enable memory read | MEM |
| MemWrite | Enable memory write | MEM |
| Branch | Branch type | EX |
| Jump | Jump instruction | ID |
| JR | Jump register | ID |
| Link | Link (JAL/JALR) | WB |

## Pipeline Registers

### IF/ID Pipeline Register

| Field | Bits | Description |
|-------|------|-------------|
| PC+4 | 32 | PC + 4 for link instructions |
| Instruction | 32 | Fetched instruction |
| Valid | 1 | Valid instruction flag |

### ID/EX Pipeline Register

| Field | Bits | Description |
|-------|------|-------------|
| PC+4 | 32 | PC + 4 for link |
| RS Data | 32 | Register RS value |
| RT Data | 32 | Register RT value |
| Sign Ext Imm | 32 | Sign-extended immediate |
| RS Addr | 5 | RS register address |
| RT Addr | 5 | RT register address |
| RD Addr | 5 | RD register address |
| Shamt | 5 | Shift amount |
| Control | ~20 | Control signals |

### EX/MEM Pipeline Register

| Field | Bits | Description |
|-------|------|-------------|
| PC+4 | 32 | PC + 4 for link |
| ALU Result | 32 | ALU operation result |
| Write Data | 32 | Data for store |
| Write Reg | 5 | Destination register |
| Zero | 1 | ALU zero flag |
| Control | ~10 | Control signals |

### MEM/WB Pipeline Register

| Field | Bits | Description |
|-------|------|-------------|
| ALU Result | 32 | ALU result |
| Mem Data | 32 | Memory read data |
| Write Reg | 5 | Destination register |
| Control | ~5 | Control signals |

## Memory Organization

### Instruction Memory

- **Type**: Read-only during execution
- **Size**: Configurable (default 4KB)
- **Access**: Word-aligned (32-bit)
- **Interface**: Synchronous read

### Data Memory

- **Type**: Read/Write
- **Size**: Configurable (default 4KB)
- **Access**: Byte, halfword, word aligned
- **Interface**: Synchronous read/write

## Instruction Format

### R-Type
```
31    26 25    21 20    16 15    11 10     6 5      0
+--------+--------+--------+--------+--------+--------+
| opcode |   rs   |   rt   |   rd   | shamt  | funct  |
+--------+--------+--------+--------+--------+--------+
   6 bits  5 bits   5 bits   5 bits   5 bits  6 bits
```

### I-Type
```
31    26 25    21 20    16 15                             0
+--------+--------+--------+--------------------------------+
| opcode |   rs   |   rt   |           immediate            |
+--------+--------+--------+--------------------------------+
   6 bits  5 bits   5 bits              16 bits
```

### J-Type
```
31    26 25                                                 0
+--------+--------------------------------------------------+
| opcode |                    target address                |
+--------+--------------------------------------------------+
   6 bits                       26 bits
```

## Critical Path Analysis

The critical path typically goes through:

1. Instruction Memory read
2. Register File read
3. ALU operation
4. Data Memory read (for loads)
5. Write back mux

**Optimization Strategies**:
- Register file read can be done in parallel with decode
- ALU can be pipelined for faster clock speeds
- Data memory can be dual-port for simultaneous read/write

## Performance Metrics

### Ideal CPI (Cycles Per Instruction)

With perfect pipelining: **CPI = 1**

### Actual CPI

```
CPI = 1 + stall_rate + branch_mispredict_rate * penalty
```

Typical values:
- Stall rate: 5-10% (mostly load-use)
- Branch mispredict: 10-20% (if no prediction)
- Branch penalty: 2 cycles (flush IF and ID)

### IPC (Instructions Per Cycle)

```
IPC = 1 / CPI
```

With optimizations (forwarding, branch prediction): **IPC ≈ 0.7-0.9**

## Timing Constraints

For a target frequency of 100 MHz (10 ns period):

| Path | Max Delay | Budget |
|------|-----------|--------|
| IF | 2 ns | 20% |
| ID | 2 ns | 20% |
| EX | 3 ns | 30% |
| MEM | 2 ns | 20% |
| WB | 1 ns | 10% |

Clock skew and setup/hold times must be considered during synthesis.
