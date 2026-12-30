# Synthesis Report

Tool: Yosys 0.33 (generic synthesis, no target technology)

```bash
yosys -p "read_verilog -sv rtl/*.v; synth -top apb_uart -flatten; check; stat"
```

| Metric (FIFO_DEPTH = 16) | Count |
|---|---|
| Total cells | 2018 |
| Flip-flops | 390 |
| Combinational cells | 1628 |

- No latches inferred; `check` reported 0 problems
- 256 of the flip-flops are the TX and RX FIFO storage
- No timing analysis or FPGA/ASIC mapping yet
