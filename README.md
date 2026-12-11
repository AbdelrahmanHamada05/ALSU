# Arithmetic Logic Shift Unit (ALSU) — Verilog RTL

## About

A parameterized, clocked Arithmetic Logic Shift Unit implemented in Verilog. The design supports AND and XOR operations (including reduction modes), addition with optional carry-in, multiplication, serial shifting, rotation, and input bypass selection. It includes configurable input priority and optional full-adder behavior.

## Operations

| Opcode | Operation |
|---|---|
| `000` | AND or reduction AND |
| `001` | XOR or reduction XOR |
| `010` | Addition, optionally including carry-in |
| `011` | Multiplication |
| `100` | Direction-controlled serial shift |
| `101` | Direction-controlled rotation |

The design registers its inputs and produces a registered 6-bit result. Invalid opcodes or unsupported reduction-mode combinations activate the LED error indication.

## Repository structure

- `RTL/ALSU.v` — parameterized ALSU implementation.
- `Testbench/ALSU_tb.v` — Verilog testbench for bypass, logical, arithmetic, shift, and rotate operations.

## Configuration

- `INPUT_PRIORITY` selects input A or B when both bypass controls are asserted.
- `FULL_ADDER` enables or disables carry-in participation in addition.

Default parameters: `INPUT_PRIORITY = "A"` and `FULL_ADDER = "ON"`.
