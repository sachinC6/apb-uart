# Register Map

32-bit APB registers. Unused bits read as 0.

| Offset | Name | Access | Bits |
|---|---|---|---|
| 0x00 | TXDATA | W | [7:0] byte to send; pushes into TX FIFO. A write while full is rejected and sets TX overflow. |
| 0x04 | RXDATA | R | [7:0] received byte; reading pops RX FIFO. |
| 0x08 | STATUS | R | [0] TX full, [1] TX empty, [2] RX full, [3] RX empty, [4] TX busy |
| 0x0C | CTRL | R/W | [0] TX enable, [1] RX enable |
| 0x10 | BAUDDIV | R/W | [15:0] clock cycles per bit |
| 0x14 | ERROR | R/W1C | [0] framing error, [1] RX overflow, [2] TX overflow |

R/W1C means writing 1 to a bit clears that flag. Writing 0 leaves it unchanged. Error flags are sticky until cleared or reset. A rejected TXDATA write also asserts PSLVERR for that APB access.
