# 16-Bit-Calculator-ALU-FPGA-VHDL
A 16-bit ALU implemented on the DE0 Nano in VHDL, supporting addition, subtraction, Booth's multiplication, and restoring division.

Hardware


Board: Altera DE0 Nano (Cyclone IV EP4CE22F17C6)
Tool: Quartus II 13.0
Clock: 50 MHz



Files

FilePurposeadd_alu.vhd16-bit addersub_alu.vhd16-bit subtractormult_alu.vhdBooth's algorithm multiplierdiv_alu.vhdRestoring division FSMcalc_alu.vhdTop-level ALUsystem_top.vhdSystem with LED output


Demo

Press KEY1 to cycle through test cases — results shown on 8 onboard LEDs in binary:

5  + 3  = 8     00001000
10 - 4  = 6     00000110
4  × 3  = 12    00001100
12 ÷ 4  = 3     00000011

Press KEY0 to reset.


How to Build


Add all .vhd files to a Quartus II project
Set system_top as top-level entity
Compile (Ctrl+L) and program via USB-Blaster
