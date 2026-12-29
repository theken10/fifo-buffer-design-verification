# FIFO Buffer Design & Verification

A parameterized synchronous FIFO implemented in SystemVerilog, accompanied by a self-checking testbench and reproducible simulation workflow.

## Design contract

- Single-clock synchronous FIFO.
- Configurable `DATA_WIDTH` and `DEPTH`; `DEPTH` must be a power of two and at least 2.
- Active-low asynchronous reset (`rst_n`).
- `wr_en` is accepted only when the FIFO is not full.
- `rd_en` is accepted only when the FIFO is not empty.
- A read and write accepted in the same cycle leave occupancy unchanged.
- A write attempted while full and a read attempted while empty are ignored.
- `dout` is registered and updates on an accepted read. It holds its previous value otherwise.
- `empty` and `full` describe the current occupancy.

## Repository layout

```text
rtl/fifo_sync.sv              Synthesizable FIFO RTL
tb/tb_fifo_sync.sv            Self-checking directed and randomized testbench
scripts/run_tests.sh          Local Icarus Verilog test runner
.github/workflows/rtl-ci.yml  CI simulation workflow
docs/verification-plan.md     Verification scenarios and assumptions
```

## Run locally

Install Icarus Verilog (including `iverilog` and `vvp`), then run:

```bash
./scripts/run_tests.sh
```

The runner compiles the RTL and testbench with SystemVerilog enabled, executes the simulation, and exits non-zero on a test failure.

## Verification coverage in this project

The testbench checks reset, empty/full flags, FIFO ordering, accepted and rejected boundary operations, simultaneous read/write, wrap-around and deterministic pseudo-random traffic against a software queue model. The testbench prints a PASS summary only after all checks complete.

## Parameters and interface

| Parameter | Default | Meaning |
|---|---:|---|
| `DATA_WIDTH` | 8 | Width of each data word |
| `DEPTH` | 8 | Number of stored words; power of two, minimum 2 |

| Signal | Direction | Meaning |
|---|---|---|
| `clk` | input | Rising-edge clock |
| `rst_n` | input | Active-low asynchronous reset |
| `wr_en` | input | Request write |
| `rd_en` | input | Request read |
| `din` | input | Input data |
| `dout` | output logic | Registered read data |
| `full` | output logic | FIFO full indicator |
| `empty` | output logic | FIFO empty indicator |
| `count` | output logic | Current occupancy |

## Scope and limitations

This is an educational RTL and simulation project. The included testbench is a functional simulation environment; it is not a substitute for industrial constrained-random verification, formal proof, gate-level timing analysis, or target-library synthesis. No hardware measurement or silicon validation is claimed.
