# 4x4 Systolic Array Matrix Multiplier (Verilog)
- Single-MAC baseline: 64 cycles
- Systolic array (16 MACs): 10 cycles (6.4x fewer)
- Verified with 1,000 random signed tests, 0 errors
- Tool: Icarus Verilog (simulation)

## Run
```
iverilog -o rand -s tb_rand systolic.v tb_random.v
vvp rand
```
