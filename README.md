# RISC-V 5-Stage Pipelined Processor

A 5-stage pipelined RISC-V processor implemented in Verilog, featuring forwarding, hazard detection, and a 2-bit saturating counter branch predictor.

---

## Pipeline Stages

| Stage | Module | Description |
|-------|--------|-------------|
| IF | `IF_Stage.v` | Instruction Fetch — fetches instruction from memory using the PC |
| ID | `ID_Stage.v` | Instruction Decode — decodes instruction and reads register file |
| EX | `Execution_stage.v` | Execute — performs ALU operations |
| MEM | `MemStage.v` | Memory Access — reads/writes data memory |
| WB | `WB_stage.v` | Write Back — writes result back to register file |

---

## Features

- **Forwarding Unit** (`fwding_unit.v`) — resolves data hazards by forwarding results between pipeline stages
- **Hazard Detection Unit** (`HazardDetectionUnit.v`) — detects load-use hazards and inserts stalls
- **Branch Predictor** (`Branch Predictor.v`) — 2-bit saturating counter for dynamic branch prediction
- **Branch Resolver** (`Branch_Resolver.v`) — resolves branch outcomes and handles mispredictions
- **Pipeline Registers** — IF/ID, ID/EX, EX/MEM, MEM/WB registers to hold inter-stage data

---

## How to Simulate

Using **Icarus Verilog** (free, open-source):

```bash
# Compile
iverilog -o processor processor_tb.v *.v

# Run
vvp processor

# View waveforms (requires GTKWave)
gtkwave wave.vcd
```

Using **ModelSim**:
1. Create a new project and add all `.v` files
2. Compile all sources
3. Simulate `processor_tb`

---

## Tools Used

- **Language:** Verilog HDL
- **Simulator:** Icarus Verilog / ModelSim
- **Waveform Viewer:** GTKWave



---

## Project Structure
