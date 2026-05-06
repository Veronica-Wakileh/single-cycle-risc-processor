# Simple RISC Processor — Single-Cycle Implementation in Verilog

**ENCS4370 — Computer Architecture · Project #2**
Birzeit University · Faculty of Engineering and Technology · 2nd Semester 2024/2025

---

## Overview

This project implements a 32-bit RISC processor on a custom Instruction Set Architecture, written in Verilog and verified using Aldec **Active-HDL**. The datapath was first modeled visually in **Logisim** for structural clarity, then translated into RTL.

The final, working implementation is a **single-cycle** processor: every instruction completes in one clock cycle. A pipelined version was attempted as an extension but was not brought to a fully working state; the single-cycle build was retained as the verified baseline.

The processor supports arithmetic, logic, memory, branch, jump, and call instructions over a uniform 32-bit instruction format and a 16-register file. It can run complete programs — not only single-instruction smoke tests — as demonstrated in the verification section.

---

## Features

- 32-bit, word-addressable RISC core with a single fixed instruction format
- 16 general-purpose registers (R0–R15), with R15 mapped to the PC and R14 reserved as the return-address register
- Microprogrammed-style main control unit driven by opcode
- Separate PC control unit producing a 3-bit `PCwrite` signal
- Distinct instruction and data memories (Harvard-style)
- Sign- and zero-extension paths selected by control signal
- Support for relative branches (`BZ`, `BGZ`, `BLZ`), unconditional jump (`J`), register jump (`JR`), and call (`CLL`)
- Two-cycle double-word memory access path implemented for `LDW` / `SDW`

---

## Processor Architecture

The processor follows a classic single-cycle organization. In each cycle the instruction is fetched, decoded, executed, optionally accessed against data memory, and (when applicable) written back to the register file — all within a single clock period.

The next-PC logic is driven by a dedicated PC control unit so that branches, jumps, register jumps, returns, and multi-cycle holds can be expressed cleanly without entangling the main control word.

### Instruction Format

A single 32-bit fixed format is used for every instruction:

| Field   | Opcode | Rd  | Rs  | Rt  | Imm14 |
|---------|:------:|:---:|:---:|:---:|:-----:|
| Bits    | 6      | 4   | 4   | 4   | 14    |

### Register File

| Register | Role                                  |
|----------|---------------------------------------|
| R0–R13   | General-purpose                       |
| R14      | Return address (used by `CLL`)        |
| R15      | Program Counter (PC)                  |

The register file exposes two read ports and one write port. The second source can be `Rt` or `Rd` depending on `RegSrc`. The destination can be `Rd`, `R14`, or `Rd+1` depending on `DestSel` (the latter supports the second word in `LDW`/`SDW`).

---

## Instruction Set Architecture

| Opcode | Mnemonic            | Operation                                                                  |
|:------:|---------------------|----------------------------------------------------------------------------|
| 0      | `OR  Rd, Rs, Rt`    | `Rd = Rs \| Rt`                                                            |
| 1      | `ADD Rd, Rs, Rt`    | `Rd = Rs + Rt`                                                             |
| 2      | `SUB Rd, Rs, Rt`    | `Rd = Rs - Rt`                                                             |
| 3      | `CMP Rd, Rs, Rt`    | `Rd = 0 if Rs==Rt`, `-1 if Rs<Rt`, `1 if Rs>Rt`                            |
| 4      | `ORI  Rd, Rs, Imm`  | `Rd = Rs \| Imm` (zero-extended)                                           |
| 5      | `ADDI Rd, Rs, Imm`  | `Rd = Rs + Imm` (sign-extended)                                            |
| 6      | `LW  Rd, Imm(Rs)`   | `Rd = Mem[Rs + Imm]`                                                       |
| 7      | `SW  Rd, Imm(Rs)`   | `Mem[Rs + Imm] = Rd`                                                       |
| 8      | `LDW Rd, Imm(Rs)`   | Cycle 1: `Rd = Mem[Rs+Imm]` · Cycle 2: `Rd+1 = Mem[Rs+Imm+1]`              |
| 9      | `SDW Rd, Imm(Rs)`   | Cycle 1: `Mem[Rs+Imm] = Rd` · Cycle 2: `Mem[Rs+Imm+1] = Rd+1`              |
| 10     | `BZ  Rs, Label`     | `if (Rs == 0) PC = PC + 1 + Imm`                                           |
| 11     | `BGZ Rs, Label`     | `if (Rs >  0) PC = PC + 1 + Imm`                                           |
| 12     | `BLZ Rs, Label`     | `if (Rs <  0) PC = PC + 1 + Imm`                                           |
| 13     | `JR  Rs`            | `PC = Rs`                                                                  |
| 14     | `J   Label`         | `PC = target`                                                              |
| 15     | `CLL Label`         | `R14 = PC + 1; PC = target`                                                |

---

## Datapath Overview

The datapath is composed of the following blocks; each is implemented as a separate Verilog module under `src/components/` (with control units under `src/CU/`).

- **Program Counter (`the_PC.v`)** — Holds the address of the current instruction. Updated each cycle according to the `PCwrite` signal produced by the PC control unit.
- **Instruction Memory (`inst_memory.v`)** — Returns the 32-bit instruction at the address driven by the PC.
- **Instruction Splitter (`instruction_splitter.v`)** — Decomposes the fetched word into Opcode, `Rd`, `Rs`, `Rt`, and `Imm14`.
- **Register File (`reg_file.v`)** — 16 × 32-bit registers with two read ports and one write port. Source/destination selection is governed by `RegSrc` and `DestSel`.
- **Immediate Extender (`ext.v`)** — Produces a 32-bit value from `Imm14` using sign- or zero-extension based on `extSignal`.
- **ALU (`ALU.v`)** — Performs arithmetic, logical, and comparison operations selected by the 3-bit `ALUop`. Includes the compare-with-zero modes used by the branch instructions.
- **Comparator (`comparator.v`)** — Auxiliary comparison logic used in branch decisions.
- **Data Memory (`data_memory.v`)** — Word-addressable data memory with `rMEM` / `wMEM` controls. The `Imm14 + 1` path supports the second word of `LDW` / `SDW`.
- **Main Control Unit (`mainCU.v`)** — Generates the datapath control word from the opcode.
- **PC Control Unit (`pc_cu.v`)** — Generates the 3-bit `PCwrite` signal that determines the next-PC source.
- **Top-Level CPU (`cpu.v`)** — Wires the components into the complete processor.

### ALU Operations

| `ALUop` | Operation                                          |
|:-------:|----------------------------------------------------|
| `000`   | OR                                                 |
| `001`   | ADD                                                |
| `010`   | SUB                                                |
| `011`   | Three-way compare (`0`, `1`, `-1`)                 |
| `100`   | Compare with zero — `BZ`                           |
| `101`   | Compare with zero — `BGZ`                          |
| `110`   | Compare with zero — `BLZ`                          |

---

## Control Signals Overview

The main control unit produces the following signals based on the opcode. The PC control unit independently drives `PCwrite`.

| Signal      | Purpose                                                                             |
|-------------|--------------------------------------------------------------------------------------|
| `PCwrite`   | Selects next-PC source: `PC+1`, `PC+1+Imm`, `Rs`, `R14`, or hold                     |
| `RegSrc`    | Selects second source register: `Rt` (0) or `Rd` (1)                                 |
| `DestSel`   | Selects write-target: `Rd` (0), `R14` (1, for `CLL`), `Rd+1` (2, for `LDW`/`SDW`)    |
| `ALUsrc`    | Selects ALU second operand: register, `Imm32`, or `Imm32+1`                          |
| `ALUop`     | Selects ALU operation                                                                |
| `wMEM`      | Write enable for data memory (`SW`, `SDW`)                                           |
| `rMEM`      | Read enable for data memory (`LW`, `LDW`)                                            |
| `Wback`     | Selects register-write data: ALU result (0) or memory output (1)                     |
| `RW`        | Register-file write enable                                                           |
| `extSignal` | Selects zero- vs. sign-extension for `Imm14`                                         |

### `PCwrite` Encoding

| `PCwrite` | Next PC                | Used By                                    |
|:---------:|------------------------|--------------------------------------------|
| `000`     | `PC + 1`               | Sequential flow                            |
| `001`     | `PC + 1 + Imm14`       | Taken branches, `J`                        |
| `010`     | `Reg[Rs]`              | `JR`                                       |
| `011`     | `Reg[R14]`             | Return from `CLL`                          |
| `100`     | `PC` (hold)            | First cycle of `LDW` / `SDW` / `CLL`       |

---

## Memory System

The processor uses a Harvard organization with separate instruction and data memories. Both are word-addressable. Data memory is read when `rMEM` is asserted and written when `wMEM` is asserted; the address is driven by the ALU result (`Reg[Rs] + Imm`). For `LDW` and `SDW`, the second word is reached by selecting `Imm14 + 1` through the ALU-source mux during the second cycle.

## Program Counter and Control Flow

Sequential execution is the default (`PC + 1`). Branches add the sign-extended immediate to `PC + 1` only when the corresponding condition holds. `JR` jumps to the value stored in `Rs`. `J` performs an unconditional relative jump. `CLL` saves `PC + 1` into `R14` and transfers control to the target; a subsequent `JR R14` returns to the caller.

For multi-cycle operations (`LDW`, `SDW`, `CLL`), the PC is held in place during the first cycle (`PCwrite = 100`) so that the same instruction can drive a second memory access or save the return address before advancing.

---

## Implementation Details

- **Language:** Verilog (SystemVerilog 2017 mode in Active-HDL, per the project's compile flags)
- **Top-level module:** `cpu.v`
- **Control:** opcode-driven main control unit (`mainCU.v`) plus a small PC control unit (`pc_cu.v`)
- **Instruction memory contents:** loaded from `InstFile.dat`; data memory pre-populated with test patterns where required
- **Reset behavior:** R14 is initialized to `0xDEADBEEF` so it is observable as "uninitialized" during early-cycle dumps
- **Modeling tools:** Logisim was used to draw and validate the datapath before RTL coding; Active-HDL was used for compilation, simulation, and verification

---

## Verification and Testing

Each instruction was driven through a directed test that loaded a known initial register/memory state, executed the instruction, and dumped the register file (and, where relevant, RAM) for inspection.

Each test case below is shown with the encoded instruction word followed by the resulting state observed in simulation.

### Single-Instruction Tests

**`OR R3, R2, R1` — `00C84FFF`**
With `R1 = 0x0000000A` and `R2 = 0x00000005`, the result `R3 = 0x0000000F` is written, confirming bitwise OR through the register file and ALU.

**`ADD R12, R9, R1` — `072440FF`**
With `R9 = 9` and `R1 = 1`, `R12` is updated to `0x0000000A`. The full register dump matches expectations.

**`SUB R12, R9, R1` — `0B2440FF`**
With `R9 = 9` and `R1 = 1`, `R12 = 0x00000008`.

**`CMP R6, R4, R3` — `0D90C000`**
With `R4 = R3 = 0x11111111`, the compare yields equal, so `R6 = 0`. A second run with `R4 > R3` yields `R6 = 1`. The `-1` case appears as `0xFFFFFFFF` in the dump.

**`ORI R8, R7, 1` — `121D0001`**
Confirms the zero-extension path and immediate ALU source.

**`ADDI R13, R12, 49` — `17724031`**
Confirms the sign-extension path; `R13` receives `R12 + 49`.

### Memory: `SW` followed by `LW` (Multi-Instruction Program)

```
1D62400F   SW R5, 15(R8)
1808C010   LW R0, 16(R2)
```

A value pre-written to `InstFile.dat` at the target address is loaded back into `R0`, and the register file shows the correct propagation. **This program demonstrates that the processor executes more than one instruction per simulation run** — i.e., the design is a complete processor, not a single-instruction harness.

### `SDW` (Double-Word Store)

Test case `2481C001` (`SDW R2, [R1], R7, 1`) exercises the two-cycle store path. Both target words in data memory are updated as expected, validating the `Imm14 + 1` ALU-source mux and the `DestSel = 2` path.

### Branches

| Test          | Instruction word | Condition            | Outcome           |
|---------------|------------------|----------------------|-------------------|
| `BZ  R2, +1`  | `28480001`       | `R2 == 0` ⇒ taken    | PC = `PC+1+Imm` ✅ |
| `BGZ R2, +1`  | `2C480001`       | `R2 > 0`  ⇒ taken    | PC = `PC+1+Imm` ✅ |
| `BLZ R2, +1`  | `30480001`       | `R2 ≥ 0`  ⇒ not taken| PC = `PC+1`     ✅ |

The branches behave correctly in both the taken and not-taken directions.

### Jumps

- **`JR R12` — `34300000`** — Control transfers to the address stored in `R12`. The simulation log shows `PC` updated to `R12`'s contents in the cycle following the jump.
- **`J (PC+1)` — `38000001`** — Unconditional jump correctly advances `PC` by `1 + Imm14`.

### Verification Summary

| Instruction | Implemented in RTL | Verification Written | Verified Working |
|-------------|:------------------:|:--------------------:|:----------------:|
| `OR`        | ✅                 | ✅                   | ✅               |
| `ADD`       | ✅                 | ✅                   | ✅               |
| `SUB`       | ✅                 | ✅                   | ✅               |
| `CMP`       | ✅                 | ✅                   | ✅               |
| `ORI`       | ✅                 | ✅                   | ✅               |
| `ADDI`      | ✅                 | ✅                   | ✅               |
| `LW`        | ✅                 | ✅                   | ✅               |
| `SW`        | ✅                 | ✅                   | ✅               |
| `SDW`       | ✅                 | ✅                   | ✅               |
| `BZ`        | ✅                 | ✅                   | ✅               |
| `BGZ`       | ✅                 | ✅                   | ✅               |
| `BLZ`       | ✅                 | ✅                   | ✅               |
| `JR`        | ✅                 | ✅                   | ✅               |
| `J`         | ✅                 | ✅                   | ✅               |
| `LDW`       | ✅                 | ✅                   | Partial          |
| `CLL`       | ✅                 | ✅                   | Not working      |

---

## Pipelined Architecture Attempt

A 5-stage pipelined version (Fetch → Decode → Execute → Memory → Write-Back) was designed and partially implemented. Inter-stage buffers, basic stall and kill signals, and a forwarding skeleton were drafted, and each stage was sanity-checked individually. However, when the stages were composed into a full pipeline the system did not behave correctly end-to-end.

To guarantee a correct, demonstrable baseline, the team reverted to the single-cycle organization and used it as the final submitted implementation. The pipelined design notes and datapath sketches are retained as a reference for future work.

---

## Limitations

- **`LDW`** is implemented end-to-end but does not return correct values for the second word in all cases. The single-word load path (`LW`) is fully functional.
- **`CLL`** is implemented in RTL with a two-cycle control sequence, but the verified end-to-end behavior is not yet correct. `JR` (used to return) works in isolation.
- **Pipelined execution** is not enabled in the final build; the project ships as a verified single-cycle processor.
- **No hazard-detection logic** is included in the final build, since hazards do not arise in the single-cycle organization.

---

## Future Work

- Complete the **5-stage pipeline**: re-validate buffers, integrate the stages, and bring up a clean baseline.
- Add **data-hazard detection** with forwarding (EX/MEM and MEM/WB → EX) and stall insertion for load-use hazards.
- Add **control-hazard handling** via flush/kill on taken branches and jumps; consider a simple branch-prediction policy.
- Address **structural hazards** that surface once instruction and data memory access overlap in time.
- Finish the **double-word path** (`LDW`) so the second-word read is consistent across all cases.
- Bring **`CLL`** to a fully verified state alongside `JR R14`-based return.
- Extend the **test suite** with longer programs (loops, function calls, mixed memory traffic) and add self-checking testbenches.

---

## Team Members

| Name             | Student ID  |
|------------------|-------------|
| Leen Al-Qazaqi   | 1220380     |
| Veronica Wakileh | 1220245     |
| Duha Imad        | 1220623     |

 **Date:** 10 June 2025

---

## Tools Used

- **Aldec Active-HDL (Student Edition)** — Verilog compilation and simulation
- **Logisim** — Datapath modeling and structural validation
- **Verilog (SystemVerilog 2017 mode)** — RTL implementation language

---

## How to Run / Simulate

The project is organized as an Active-HDL workspace (`SingleCycle.aws`) containing a single design (`SingleCycle.adf` / `library.cfg`).

### Open in Active-HDL

1. Launch Active-HDL.
2. **File → Open → Workspace…** and select `SingleCycle.aws`.
3. In the Design Browser, set the active design to `SingleCycle`.
4. Compile all sources: **Design → Compile All**, or right-click the design and choose *Compile All*.
5. Set the top-level module to **`cpu`** (or the testbench wrapper, if one is selected).
6. **Simulation → Initialize Simulation**, then **Run** to step through the program.
7. Inspect the console for the `KERNEL` register-file dumps and waveform for signal-level debugging.

### Loading a Test Program

Test programs are provided as hex-encoded instruction words (e.g. `00C84FFF` for `OR R3, R2, R1`). They are loaded into the instruction memory through a `$readmemh` on a file named `InstFile.dat`. To run a different program, replace the contents of `InstFile.dat` and re-run the simulation.

> If the workspace paths in `library.cfg` resolve to a previous machine, update them to point to the local `SingleCycle/` folder before compiling.

---

### Original Active-HDL Project Layout
 
For reference, the working project on disk is organized as follows:
 
```
lastupdate/
├── library.cfg
├── SingleCycle.aws             # Active-HDL workspace
├── SingleCycle.wsw
└── SingleCycle/
    ├── SingleCycle.adf         # Active-HDL design
    ├── compile.cfg, projlib.cfg, compilation.order, ...
    ├── compile/                # Build artifacts (sources.sth, vlog.cmd, ...)
    ├── log/                    # Simulation logs (console.log)
    ├── SingleCycle/            # Compiled library (.mgf, .lib, elaboration.log)
    └── src/
        ├── cpu.v
        ├── processor.v
        ├── InstFile.dat        # Program image loaded into instruction memory
        ├── wave.asdb           # Saved waveform
        ├── components/         # ALU.v, reg_file.v, the_PC.v, ext.v,
        ├──                     # data_memory.v, inst_memory.v,
        ├──                     # instruction_splitter.v, comparator.v
        └── CU/                 # mainCU.v, pc_cu.v
```
 
---

## Conclusion

The final submission is a fully working 32-bit single-cycle RISC processor that correctly executes complete programs spanning arithmetic, logical, memory, branch, and jump instructions on a custom ISA. The instruction-by-instruction verification matches the expected register and memory state, and the `SW`+`LW` program confirms multi-instruction execution.

The pipelined extension and the `LDW` / `CLL` paths remain open work items. They form a natural starting point for a follow-up iteration that would push the design from a correct single-cycle baseline toward a higher-throughput pipelined implementation with proper hazard handling.
