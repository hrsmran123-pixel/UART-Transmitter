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

# Week 3: UART Transmitter Using FSM

## Project Overview
This week, I worked on designing and implementing a UART transmitter using Verilog HDL. I used a Finite State Machine (FSM) to control the transmission of serial data and created a testbench to verify its functionality.

## What I Built
- Designed a UART transmitter using four FSM states: IDLE, START, DATA, and STOP.
- Added a `start` input to initiate data transmission.
- Added a `busy` output to indicate when the transmitter is active.
- Implemented a 10-bit shift register containing:
  - 1 Start bit (0)
  - 8 Data bits (LSB first)
  - 1 Stop bit (1)
- Implemented a 3-bit counter to track the transmission of 8 data bits.
- Used a baud tick signal to control transmission timing.
- Created a testbench to generate clock and reset signals.
- Implemented a receiver monitor to sample the serial TX line and reconstruct transmitted bytes.
- Tested consecutive transmission of the word **HELLO**.

## Files Included

| File | Description |
|---|---|
| `uart_tx.v` | Synthesizable UART transmitter RTL |
| `tb_uart_tx.v` | Testbench for simulation and verification |

## UART Frame Format

Each UART frame consists of 10 bits:

| Start Bit | Data Bits | Stop Bit |
|---|---|---|
| 0 | 8 bits (LSB first) | 1 |

## Baud Rate Configuration

- Clock frequency: 50 MHz (target hardware)
- Target baud rate: 9600
- Clock cycles per bit: Approximately 5208
- Simulation clock period: 10 ns
- Simulation interval: 16 clock cycles per bit (for faster simulation)

## Simulation Results

The testbench was designed to transmit five ASCII characters:

| Character | ASCII (Hex) |
|---|---|
| H | 48 |
| E | 45 |
| L | 4C |
| L | 4C |
| O | 4F |

The receiver monitor samples the TX line and reconstructs the transmitted characters.

**Expected output:** `HELLO`

### Simulation Screenshot

![UART FSM Output](uart_fsm_output.png)

## What I Learned
- Understanding and implementing FSM-based designs.
- Managing state transitions in UART communication.
- Using shift registers for serial data transmission.
- Understanding LSB-first data transmission.
- Using counters to track transmitted bits.
- Understanding baud tick generation and timing.
- Writing testbenches for hardware verification.
- Sampling serial data and reconstructing bytes.

## Challenges Faced
Understanding the FSM transitions and coordinating baud timing with data transmission were challenging. I approached these problems by dividing the transmitter into four states and using a shift register, bit counter, and baud tick signal.

## Tools Used
- Verilog HDL
- EDA Playground
- Icarus Verilog

## Conclusion
This week helped me understand how UART serial transmission works and how FSMs can be used to control hardware communication. I also gained practical experience in writing Verilog RTL, creating testbenches, and verifying serial data transmission.

# Week 4: UART Receiver (RX) & Loopback Simulation

## Project Overview
This week, I developed a UART Receiver using Verilog and connected it with my UART Transmitter to perform a loopback simulation.

The goal was to transmit serial data, receive it, and verify that both values matched.

## What I Built
- Designed the UART Receiver (`uart_rx.v`).
- Implemented an FSM with IDLE, START, DATA, and STOP states.
- Used 16× oversampling and mid-bit sampling.
- Added framing error detection.
- Connected TX and RX for loopback simulation.
- Created a testbench (`tb_uart_loopback.v`) to verify data reception.

## Simulation Results

- **Transmitted Data:** `0x41`
- **Received Data:** `0x41`
- **ASCII Character:** `A`
- **Status:** PASS – Data received correctly!

![UART Loopback Result](uart_loopback_result.png)

## Files Included

| File | Description |
|---|---|
| `uart_tx.v` | UART Transmitter |
| `uart_rx.v` | UART Receiver |
| `tb_uart_loopback.v` | Loopback Testbench |

## Tools Used
- Verilog HDL
- EDA Playground
- Icarus Verilog

## Key Learnings
- UART serial communication
- FSM-based receiver design
- 16× oversampling and mid-bit sampling
- TX-RX integration and loopback testing
- Testbench-based verification

## Conclusion
Successfully completed the UART Receiver and Loopback Simulation. The receiver correctly received the transmitted byte `0x41` (ASCII `A`), and the testbench confirmed a PASS result.
