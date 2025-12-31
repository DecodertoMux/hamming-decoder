# Hamming (12,8) Decoder

Verilog implementation of a single-bit error correcting Hamming decoder.

## Overview

Decodes 12-bit codewords (8 data bits + 4 parity bits) and corrects single-bit errors using syndrome-based detection.

## Theory

### Codeword Structure

```
Position:  12  11  10   9   8   7   6   5   4   3   2   1
          ─────────────────────────────────────────────────
Bit:      D7  D6  D5  D4  C3  D3  D2  D1  C2  D0  C1  C0
          ─────────────────────────────────────────────────
Index:    [11][10][9] [8] [7] [6] [5] [4] [3] [2] [1] [0]
```

- **Parity bits (C)**: Positions 1, 2, 4, 8 (powers of 2)
- **Data bits (D)**: Remaining positions 3, 5, 6, 7, 9, 10, 11, 12

### Syndrome Calculation

Each syndrome bit checks specific positions based on binary representation:

| Syndrome | Checks Positions |
|----------|------------------|
| S0 | 1, 3, 5, 7, 9, 11 (bit 0 = 1) |
| S1 | 2, 3, 6, 7, 10, 11 (bit 1 = 1) |
| S2 | 4, 5, 6, 7, 12 (bit 2 = 1) |
| S3 | 8, 9, 10, 11, 12 (bit 3 = 1) |

### Error Correction

- **Syndrome = 0000**: No error detected
- **Syndrome ≠ 0000**: Syndrome value indicates error position (1-12)

The decoder flips the bit at the error position to correct single-bit errors.

## Architecture

```
                    ┌─────────────────────────┐
    code[11:0] ────▶│   Syndrome Calculator   │────▶ syndrome[3:0]
         │          │   (XOR trees for S0-S3) │
         │          └─────────────────────────┘
         │                      │
         ▼                      ▼
    ┌─────────────────────────────────────────┐
    │           Error Correction              │
    │    (XOR with syndrome-selected mask)    │
    └─────────────────────────────────────────┘
                        │
                        ▼
    ┌─────────────────────────────────────────┐
    │           Data Extraction               │
    │   (Select bits 3,5,6,7,9,10,11,12)      │
    └─────────────────────────────────────────┘
                        │
                        ▼
                   data[7:0]
```

## Files

| File | Description |
|------|-------------|
| `hamming_decoder.v` | Decoder module (combinational logic) |
| `hamming_decoder_tb.v` | Testbench with 13 test cases |

## Usage

### Simulation (Icarus Verilog)

```bash
# Compile
iverilog -o hamming_tb hamming_decoder.v hamming_decoder_tb.v

# Run
vvp hamming_tb
```

### Simulation (Vivado)

```tcl
# Add sources
add_files hamming_decoder.v
add_files -fileset sim_1 hamming_decoder_tb.v

# Run simulation
launch_simulation
run all
```
