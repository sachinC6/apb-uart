
# APB UART Architecture

## 1. Overview

This project implements an educational UART peripheral with an AMBA APB-style register interface.

The design supports serial transmission and reception using an 8-bit data format, no parity, and one stop bit (8-N-1).

## 2. Top-Level Architecture

The design consists of the following functional blocks:

1. APB UART interface
2. APB register interface
3. UART transmitter
4. UART receiver
5. TX and RX synchronous FIFOs
6. Baud-rate timing logic

## 3. Functional Description

### APB Interface

The APB interface provides access to the UART control, status, data, and baud-divider registers.

It uses the following signals:

- PCLK: Peripheral clock
- PRESETn: Active-low reset
- PSEL: Peripheral select
- PENABLE: Access phase indicator
- PWRITE: Read/write control
- PADDR: Register address
- PWDATA: Write data
- PRDATA: Read data
- PREADY: Transfer completion
- PSLVERR: Error response

### UART Transmitter

The transmitter converts parallel 8-bit data into a serial UART frame.

The frame contains:

- One start bit
- Eight data bits, transmitted LSB first
- One stop bit

The transmitter uses a finite state machine to control transmission.

### UART Receiver

The receiver samples incoming serial data and reconstructs the original 8-bit value.

It detects the start bit, samples the data bits, and checks the stop bit.

### FIFO Buffers

The TX FIFO stores data waiting for transmission.

The RX FIFO stores received data until the processor reads it.

Both FIFOs use configurable depth and width.

### Baud Timing

The baud-divider configuration controls the number of clock cycles per UART bit.

## 4. Data Flow

### Transmission

1. The processor writes a byte through the APB interface.
2. The byte is stored in the TX FIFO.
3. The transmitter reads the byte.
4. The UART TX state machine serializes the data.
5. The serial output sends the UART frame.

### Reception

1. The UART RX input receives serial data.
2. The receiver detects and samples the frame.
3. The received byte is written into the RX FIFO.
4. The processor reads the received byte through APB.

## 5. Reset

The design uses an active-low reset signal.

Reset initializes the control logic, state machines, FIFO pointers, and status indicators.

## 6. Design Limitations

This is an educational single-clock design.

Current design scope:

- 8-bit UART data
- No parity
- One stop bit
- APB-style register interface
- FIFO-based buffering

Further verification is required before hardware deployment.
