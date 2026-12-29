# APB UART Peripheral

A synthesizable UART peripheral with an AMBA APB-style register interface, TX/RX FIFOs, configurable baud divider, and self-checking simulation testbenches.

**Status:** Starter implementation. Run every testbench and review the known limitations before treating this as production IP.

## Features
- 8 data bits, no parity, 1 stop bit (8-N-1), LSB first
- Configurable clocks-per-bit divider
- TX and RX FIFOs
- APB3-style setup/access transfers (`PSEL`, `PENABLE`, `PREADY`, `PSLVERR`)
- Sticky framing and overflow error flags, cleared by writing 1
- Self-checking testbenches

## Register map
See [`docs/register_map.md`](docs/register_map.md).

## Repository layout
- `rtl/`: synthesizable RTL
- `tb/`: simulation testbenches
- `docs/`: architecture and verification notes
- `synth/`: synthesis report template

## Simulation with Icarus Verilog
Install Icarus Verilog, then run from the repository root:

```sh
mkdir -p build
iverilog -g2012 -Wall -o build/uart_tx_tb.vvp rtl/uart_tx.v tb/uart_tx_tb.v
vvp build/uart_tx_tb.vvp

iverilog -g2012 -Wall -o build/uart_rx_tb.vvp rtl/uart_rx.v tb/uart_rx_tb.v
vvp build/uart_rx_tb.vvp

iverilog -g2012 -Wall -o build/sync_fifo_tb.vvp rtl/sync_fifo.v tb/sync_fifo_tb.v
vvp build/sync_fifo_tb.vvp

iverilog -g2012 -Wall -o build/uart_loopback_tb.vvp rtl/uart_tx.v rtl/uart_rx.v tb/uart_loopback_tb.v
vvp build/uart_loopback_tb.vvp

iverilog -g2012 -Wall -o build/apb_uart_tb.vvp rtl/sync_fifo.v rtl/uart_tx.v rtl/uart_rx.v rtl/baud_generator.v rtl/uart_top.v rtl/apb_slave.v rtl/apb_uart.v tb/apb_uart_tb.v
vvp build/apb_uart_tb.vvp
```

A test printing `PASS` is evidence for that test only. Do not claim full verification unless all tests have actually been run.

## Synthesis
A starter Yosys script is not included because target technology and synthesis constraints are project-specific. Record the exact Yosys version, command, parameters, and target assumptions in `synth/synthesis_report.md`.

## Limitations
- This is an educational single-clock peripheral.
- APB data width is 32 bits; UART data width is 8 bits.
- FIFO depth is configurable at elaboration.
- No parity, programmable word length, DMA, interrupts, or clock-domain crossing support.
- The APB bus and UART logic share `PCLK`; the serial RX input is synchronized.
- Review reset behavior, parameter corner cases, and bus timing before hardware use.
