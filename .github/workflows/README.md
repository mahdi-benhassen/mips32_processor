# GitHub Actions Workflows

This directory contains GitHub Actions workflows for continuous integration and testing of the MIPS32 processor using GHDL (open-source VHDL simulator).

## Workflows

### 1. Quick CI Check (`ci_quick.yml`)

**Triggers:** Push and pull requests to main/master branches

**Purpose:** Fast syntax and compilation check

**Jobs:**
- Install GHDL
- Analyze all VHDL files
- Elaborate the design
- Run quick simulation (5us)
- Generate code statistics

**Usage:** This runs automatically on every push/PR to ensure code compiles.

### 2. GHDL Simulation (`ghdl_simulation.yml`)

**Triggers:**
- Push/PR to main/master (when RTL or testbench files change)
- Manual trigger (for waveform generation)

**Purpose:** Comprehensive simulation and testing

**Jobs:**

| Job | Description |
|-----|-------------|
| `syntax-check` | Validates VHDL syntax |
| `unit-tests` | Tests individual components (register file, ALU) |
| `full-simulation` | Runs complete processor simulation |
| `synthesis-check` | Checks synthesizability with Yosys/GHDL |
| `code-stats` | Reports code metrics |
| `generate-waveform` | Generates waveform artifacts (manual only) |

**Artifacts:**
- Simulation logs
- Waveform files (GHW, VCD) - when manually triggered

### 3. Instruction Tests (`instruction_tests.yml`)

**Triggers:**
- Push/PR to main (when RTL files change)
- Manual trigger

**Purpose:** Test specific instruction categories

**Jobs:**

| Job | Tests |
|-----|-------|
| `test-rtype` | ADD, SUB, AND, OR, XOR, NOR, SLT, SLL, SRL |
| `test-itype` | ADDI, ANDI, ORI, XORI, LUI, SLTI |
| `test-branch` | BEQ, BNE, BGTZ, BLEZ |
| `test-memory` | LW, SW |
| `test-summary` | Aggregates all test results |

### 4. Simulation Matrix (`simulation_matrix.yml`)

**Triggers:** Manual only (`workflow_dispatch`)

**Purpose:** Test across different VHDL standards and configurations

**Inputs:**
- `test_program`: Select which test to run
- `stop_time`: Simulation duration
- `generate_waveform`: Whether to generate waveform files

**Jobs:**

| Job | Matrix |
|-----|--------|
| `simulate` | Tests with VHDL 93c, 02, and 08 standards |
| `waveform` | Generates GHW and FST waveforms |
| `metrics` | Performance and statistics reporting |

## How to Use

### Automatic Execution

All workflows run automatically on:
- Push to `main`, `master`, or `develop` branches
- Pull requests to `main` or `master`

### Manual Execution

To run workflows manually:

1. Go to **Actions** tab in GitHub
2. Select the workflow you want to run
3. Click **Run workflow**
4. Select the branch and options
5. Click **Run workflow**

### Running Locally

To simulate locally with GHDL:

```bash
# Install GHDL
sudo apt-get install ghdl

# Run the simulation script
cd scripts
./simulate_ghdl.sh

# Or manually:
mkdir -p work && cd work
ghdl -a ../rtl/mips32_pkg.vhd
ghdl -a ../rtl/*.vhd
ghdl -a ../testbench/mips32_tb_with_programs.vhd
ghdl -e mips32_tb_with_programs
ghdl -r mips32_tb_with_programs --stop-time=20us
```

## GHDL Version

The workflows use GHDL from Ubuntu repositories. Current version: **GHDL 2.x**

## Artifacts

Workflows generate the following artifacts:

| Artifact | Description | Retention |
|----------|-------------|-----------|
| `simulation-log` | Text output from simulation | 30 days |
| `simulation-waveform` | GHW and FST waveform files | 7-14 days |
| `simulation-metrics` | Performance statistics | 30 days |

## Status Badges

Add these to your main README.md:

```markdown
![Quick CI](https://github.com/YOUR_USERNAME/YOUR_REPO/workflows/Quick%20CI%20Check/badge.svg)
![GHDL Sim](https://github.com/YOUR_USERNAME/YOUR_REPO/workflows/GHDL%20Simulation/badge.svg)
![Instruction Tests](https://github.com/YOUR_USERNAME/YOUR_REPO/workflows/Instruction%20Tests/badge.svg)
```

## Troubleshooting

### Simulation Timeout

If simulation times out, check:
1. Infinite loops in test programs
2. Missing exit conditions
3. Clock generation issues

### Compilation Errors

Common issues:
- Missing `work` library: Create with `mkdir -p work`
- Wrong file order: Compile `mips32_pkg.vhd` first
- Syntax errors: Check with `ghdl -s filename.vhd`

### Artifact Not Found

Artifacts are only uploaded when:
1. Workflow completes (success or failure)
2. Job uses `actions/upload-artifact`
3. Retention period hasn't expired

## Contributing

When adding new workflows:
1. Test locally first
2. Use descriptive job and step names
3. Add appropriate triggers
4. Document in this README
5. Consider adding to the status badges
