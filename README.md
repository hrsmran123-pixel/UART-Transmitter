# UART-Transmitter
# Universal Asynchronous Receiver Transmitter
A UART communication module that transmits and receives 8-bit data serially using asynchronous communication.

## Week 1: UART Basics and Module Planning

### What I built:
- Studied the UART communication protocol.
- Designed an 8-bit UART frame (8N1 format).
- Calculated clock divider values for 9600 and 115200 baud rates using a 50 MHz clock.
- Planned the UART transmitter and receiver module ports.
- Studied the effect of baud-rate mismatch.

### UART Frame Diagram

UART uses the 8N1 format:
- 1 Start bit (0)
- 8 Data bits (LSB first)
- 1 Stop bit (1)

```text
        Data transmitted from left to right →

  Idle   Start    Data Bits (LSB first)       Stop
   1       0      D0 D1 D2 D3 D4 D5 D6 D7      1
  ────┐  ┌───┐  ┌───┬───┬───┬───┬───┬───┬───┐  ┌──
      └──┘   └──┘   └───┘   └───┘   └───┘   └──
```

### Clock Divider Calculations

Input clock frequency = 50 MHz

Formula:

`Divider = Clock Frequency / Baud Rate`

**For 9600 baud:**

`50,000,000 / 9600 = 5208.33`

Approximate divider = **5208**

**For 115200 baud:**

`50,000,000 / 115200 = 434.03`

Approximate divider = **434**

| Baud Rate | Divider |
|---|---:|
| 9600 | 5208 |
| 115200 | 434 |

These values are approximate integer clock counts.

### Baud Rate Mismatch

If the transmitter and receiver use different baud rates:
- The receiver samples bits at incorrect times.
- Data may become corrupted.
- Framing errors may occur.
- Communication may fail.

Therefore, both devices should use compatible baud rates.

### Planned UART Module Ports

**Input Ports:**
- `clk` – 50 MHz system clock
- `rst` – Reset signal
- `tx_start` – Starts transmission
- `tx_data[7:0]` – 8-bit data to transmit
- `rx_serial` – Serial input data

**Output Ports:**
- `tx_serial` – Serial output data
- `tx_busy` – Indicates transmitter is busy
- `rx_data[7:0]` – Received 8-bit data
- `rx_valid` – Indicates valid received data

### What was hard and how I fixed it:
Understanding the UART frame structure and clock divider calculations was initially challenging. I understood them by studying the 8N1 format, breaking down the divider formula, and identifying the purpose of each module port.

## Tools
- Verilog HDL
- 50 MHz clock reference
- GitHub for documentation
- Icarus Verilog and GTKWave (for future simulation and waveform testing)


## Week 2: Baud Rate Generator

### 1. The Math
The divider value is calculated using the formula:

`DIVISOR = Clock_Frequency / Baud_Rate`

It determines how many clock cycles are required to generate one UART bit timing pulse.

### 2. Divider Calculations and Simulation Values
Input clock frequency = 50 MHz.

| Baud Rate | Calculated DIVISOR |
|---|---:|
| 9600 | 5208 |
| 115200 | 434 |

For simulation, I used a smaller divider value of **10** to easily observe the tick pulses.

### 3. Verification
The baud generator was simulated using Icarus Verilog on EDA Playground. The EPWave waveform was used to observe the clock, reset, and tick signals.

The `tick` signal becomes HIGH for one clock cycle after every DIVISOR clock cycles, confirming the correct operation of the baud generator.
