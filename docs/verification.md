
# APB UART Verification Plan

## 1. Objective

The objective of verification is to check the functionality of the APB UART peripheral and its individual RTL modules.

Simulation is performed using Verilog testbenches.

## 2. Verification Environment

The project includes testbenches for:

- UART transmitter
- UART receiver
- Synchronous FIFO
- UART loopback
- APB UART interface

## 3. Test Cases

### UART Transmitter

- Check reset and idle output.
- Start transmission with an 8-bit data value.
- Check start, data, and stop bit timing.
- Check the busy and done indicators.

### UART Receiver

- Check reset and idle state.
- Apply a valid UART serial frame.
- Check the received 8-bit data.
- Check receive-valid behavior.
- Check invalid stop-bit handling.

### Synchronous FIFO

- Check reset and empty status.
- Write data into the FIFO.
- Read data and check ordering.
- Check full and empty detection.
- Check behavior during simultaneous read and write.

### UART Loopback

- Connect the transmitter output to the receiver input.
- Transmit selected data values.
- Check that received data matches transmitted data.
- Check completion and timeout behavior.

### APB UART

- Check APB setup and access phases.
- Write and read configuration registers.
- Check TX data writes.
- Check RX data reads.
- Check status-register behavior.
- Check invalid register accesses and error responses.

## 4. Simulation Tools

The project can be simulated using:

- Icarus Verilog
- GTKWave for waveform inspection

## 5. Simulation Commands

Run the following commands from the repository root:

```bash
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

## 6. Result Recording

Record the actual result of each simulation.

| Testbench | Result |
|---|---|
| uart_tx_tb | Not yet verified |
| uart_rx_tb | Not yet verified |
| sync_fifo_tb | Not yet verified |
| uart_loopback_tb | Not yet verified |
| apb_uart_tb | Not yet verified |

Do not mark a test as PASS until the simulation has completed successfully and its expected behavior has been checked.

## 7. Future Improvements

- Add more corner-case test scenarios.
- Improve assertion-based verification.
- Verify FIFO overflow and underflow behavior.
- Verify APB protocol timing.
- Add waveform screenshots.
- Perform synthesis and record resource utilization.
