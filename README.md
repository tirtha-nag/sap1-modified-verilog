# Modified SAP-1 8-bit Computer (Gate-Level Verilog)

Individual project for **VLSI Design (EEE411)**, BRAC University, Summer 2026.

An 8-bit SAP-1 style computer written structurally in Verilog from gate primitives and extended with **shift-left (SHL)** and **shift-right (SHR)** instructions. The design was simulated in Cadence Xcelium, synthesized with Cadence Genus, and taken through the first stages of physical design in Cadence Innovus on a 45 nm GPDK.

## Architecture

| Block | Description |
|---|---|
| Program counter | 4-bit, built from loadable register bits |
| MAR | 4-bit memory address register |
| RAM | 16 x 8, latch-based, tri-state read buffers |
| Instruction register | 8-bit; opcode in IR[7:4], operand in IR[3:0] |
| Accumulator, B register, output register | 8-bit, master-slave flip-flops built from NAND-gate latches |
| ALU | 8-bit adder/subtractor plus a mux-based shifter |
| Ring counter | T1-T6 timing states |
| Instruction decoder and control matrix | Gate-level control word generation |
| Bus | Shared 8-bit bus with tri-state drivers |

**Instruction set** (opcode in IR[7:4]):

| Instruction | Opcode |
|---|---|
| LDA | 0000 |
| ADD | 0001 |
| SUB | 0010 |
| SHL (added) | 0011 |
| SHR (added) | 0100 |
| OUT | 1110 |
| HLT | 1111 |

**Design statistics** (from the Xcelium hierarchy summary): 22 unique modules, 391 module instances, 2,348 primitives.

### ALU shifter concept

![ALU shift-mux sketch](docs/ALU%20mux%20approach.jpg)

Initial sketch of the mux-based shifter: the first mux (S2) selects the shift direction and the second (S1) selects between the adder output and the shifted value. In the final RTL the shift acts directly on the accumulator value, not on the adder output, so ADD and SUB are unchanged. The shift instructions finish in four timing states (T1-T4).

### Module hierarchy

![Module hierarchy in SimVision](docs/hierarchy_simvision.png)

## Verification

- The testbench preloads a program into the RAM through a gate-level write port, then releases the CPU.
- The program in the run log (`docs/sim_run_output.txt`) is ADD, ADD, SHR, SHR, OUT, HLT. The accumulator loads 3, then 6, and the two shift-right instructions bring it to 3 and then 1. The IR column then shows the OUT and HLT opcodes being fetched.
- The testbench is not self-checking. Results were checked by reading the run log and waveforms.

### Simulation run log

![SimVision console run log](docs/run_log_console.png)

### Shift operation in the ALU

![ALU waveform showing the shift](docs/alu_shift_waveform.png)

When `shf` and `shr` are asserted, the shifter output `y` takes the shifted value (`upper`): 06 becomes 03, and later 03 becomes 01.

## Synthesis (Genus 21.1, 45 nm GPDK)

| Library corner | Cells | Leakage (nW) | Internal (nW) | Net (nW) | Switching (nW) |
|---|---|---|---|---|---|
| Slow (0.9 V, 125 C) | 1450 | 55.284 | 77707.992 | 22552.755 | 100260.747 |
| Fast (1.1 V, 0 C) | 1400 | 137.397 | 112936.900 | 39094.307 | 152031.206 |

## Physical design (Innovus 21.18)

Completed: floorplan, power rings and stripes, standard-cell placement, pre-CTS setup timing.

- Pre-CTS setup: WNS +1.692 ns, 0 violating paths (10 ns clock).

### After placement

![Layout after placement](docs/placement_layout.png)

### After optimization

![Layout after optimization](docs/placement_after_optimization.png)

## Limitations

- **Not completed:** clock tree synthesis, final signal routing, and sign-off. A connectivity check on the routing attempt reported open and dangling nets, and the floorplan had a site/row error (IMPSP-365). This repo does not claim a routed, DRC-clean layout. The "Routed" label in the Innovus status bar of the screenshots refers to the power routing.
- The simulation is directed, not self-checking, and covers one program.
- The pre-CTS hold report analysed 0 paths, so no hold result is claimed for this design.

## How to run

```
# Simulation (Xcelium)
xrun rtl/SAP_1_23121060_Tirtha-nag.v tb/SAP_1_tb_23121060_Tirtha-nag.v -access +rwc -gui

# Synthesis (Genus)
cd synthesis
genus -legacy_ui -f rc_script.tcl
```

The technology libraries (`slow_vdd1v0_basicCells.lib`, `fast_vdd1v0_basicCells.lib`) and LEF files come from the Cadence GPDK 45 nm kit and are **not included** in this repo. Warnings about invalid `cds.lib` paths in the run output are harmless.

## Repo layout

```
rtl/         SAP_1_23121060_Tirtha-nag.v
tb/          SAP_1_tb_23121060_Tirtha-nag.v
synthesis/   rc_script.tcl, constraints_top.sdc
layout/      Default.view
reports/     timing reports
docs/        sim_run_output.txt, ALU sketch, waveform, hierarchy and layout screenshots
```

## Author

Tirtha Nag, BSc EEE, BRAC University
