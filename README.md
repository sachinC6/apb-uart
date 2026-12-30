# APB UART Peripheral

A UART peripheral in Verilog with an APB register interface and TX/RX FIFOs.

Status: simulation only, not yet synthesised or tested on hardware.

## Features
- 8 data bits, no parity, 1 stop bit, LSB first
- Configurable clocks per bit (minimum 2)
- TX and RX FIFOs
- APB setup/access transfers with PSLVERR for invalid writes and addresses
- Sticky framing and overflow flags, cleared by writing 1

## Documentation
- [Register map](docs/register_map.md)
- [Architecture](docs/architecture.md)
- [Verification](docs/verification.md)

## Quick start
```bash
git clone https://github.com/sachinC6/apb-uart.git
cd apb-uart
mkdir -p build
iverilog -g2012 -o build/apb_uart.vvp rtl/*.v tb/apb_uart_tb.v
vvp build/apb_uart.vvp
```

## Verification
Five self-checking testbenches (TX, RX, FIFO, loopback and APB) run
with Icarus Verilog through GitHub Actions.

## Limitations
- Single clock; no interrupts, DMA or parity
- No assertions, functional coverage or synthesis results yet
