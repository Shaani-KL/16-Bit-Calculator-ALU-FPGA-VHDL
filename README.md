# 16-Bit-Calculator-ALU-FPGA-VHDL
A 16-bit ALU implemented on the DE0 Nano in VHDL, supporting addition, subtraction, Booth's multiplication, and restoring division.

## Hardware
- **Board:** Altera DE0 Nano (Cyclone IV EP4CE22F17C6)
- **Tool:** Quartus II 13.0
- **Clock:** 50 MHz

---

## Files

| File | Purpose |
|---|---|
| `add_alu.vhd` | 16-bit adder |
| `sub_alu.vhd` | 16-bit subtractor |
| `mult_alu.vhd` | Booth's algorithm multiplier |
| `div_alu.vhd` | Restoring division FSM |
| `calc_alu.vhd` | Top-level ALU |
| `system_top.vhd` | System with LED output |

---

## Pin Assignments

| Signal | Pin | Function |
|---|---|---|
| `clk` | PIN_R8 | 50 MHz clock |
| `reset` | PIN_J15 | KEY0 — active-low reset |
| `KEY1` | PIN_E1 | Cycle test cases |
| `LED[0]` | PIN_A15 | Result bit 0 — value 1 |
| `LED[1]` | PIN_A13 | Result bit 1 — value 2 |
| `LED[2]` | PIN_B13 | Result bit 2 — value 4 |
| `LED[3]` | PIN_A11 | Result bit 3 — value 8 |
| `LED[4]` | PIN_D1 | Result bit 4 — value 16 |
| `LED[5]` | PIN_F3 | Result bit 5 — value 32 |
| `LED[6]` | PIN_B1 | Result bit 6 — value 64 |
| `LED[7]` | PIN_L3 | Result bit 7 — value 128 |

---

## Demo

Press **KEY1** to cycle through test cases — results shown on 8 onboard LEDs in binary:

```
5  + 3  = 8     00001000
10 - 4  = 6     00000110
4  × 3  = 12    00001100
12 ÷ 4  = 3     00000011
```

Press **KEY0** to reset.

---

## How to Build

1. Add all `.vhd` files to a Quartus II project
2. Set `system_top` as top-level entity
3. Compile (`Ctrl+L`) and program via USB-Blaster
