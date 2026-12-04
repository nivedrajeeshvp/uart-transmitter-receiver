# UART Transmitter and Receiver Design with Loopback Verification

## 1. Project Overview

This project implements a Universal Asynchronous Receiver Transmitter (UART) using Verilog HDL.

The design consists of a UART transmitter and receiver. A loopback configuration connects the transmitter output directly to the receiver input, allowing serial data transmission and reception to be verified through simulation.

The project focuses on RTL design, Finite State Machines (FSMs), serial communication and functional verification.

## 2. Objectives

- Understand UART serial communication.
- Design transmitter and receiver modules using Verilog HDL.
- Implement FSM-based control logic.
- Develop a testbench for functional verification.
- Verify transmitted and received data through loopback simulation.

## 3. Design Architecture

The system consists of three main components:

**UART Transmitter (TX)**
- Accepts parallel 8-bit input data.
- Generates serial output.
- Controls transmission using an FSM.
- Uses start, data and stop bit states.

**UART Receiver (RX)**
- Receives serial input data.
- Detects the start bit.
- Samples and reconstructs the received data.
- Provides the received parallel data.

**Testbench**
- Generates clock and reset signals.
- Provides input test patterns.
- Connects transmitter output to receiver input.
- Compares transmitted and received data.
The following block diagram illustrates the UART transmitter and receiver loopback verification architecture.

![UART Architecture](docs/images/uart_architecture.png)
## 4. Communication Flow

```text
       8-bit Input Data
              |
              v
      +---------------+
      | UART          |
      | Transmitter   |
      +---------------+
              |
          Serial TX
              |
              v
      +---------------+
      | UART          |
      | Receiver      |
      +---------------+
              |
              v
       8-bit Output Data
              |
              v
      Verification Logic
              |
              v
        PASS / FAIL
```

## 5. Verification and Simulation

The design was simulated using EDA Playground with the Icarus Verilog simulator.

Four test patterns were used to verify data transmission and reception.

| Test Case | Input Data | Received Data | Result |
|---|---|---|---|
| 1 | 0x41 | 0x41 | PASS |
| 2 | 0x55 | 0x55 | PASS |
| 3 | 0xAA | 0xAA | PASS |
| 4 | 0xFF | 0xFF | PASS |


## 6. Simulation Waveform

The following waveform was captured using EDA Playground and EPWave during UART loopback simulation.

![UART Simulation Waveform](docs/images/uart_waveform.png)
## 7. Tools and Technologies

- Hardware Description Language: Verilog HDL
- Simulation Platform: EDA Playground
- Simulator: Icarus Verilog
- Design Methodology: RTL Design
- Verification Methodology: Testbench-based functional verification

## 8. Key Learning Outcomes

- Understanding RTL design using Verilog.
- Implementing FSM-based digital circuits.
- Understanding UART serial communication.
- Developing simulation testbenches.
- Debugging and verifying digital hardware designs.

## 9. Future Improvements

- Implement configurable baud rates.
- Add parity-bit support.
- Test back-to-back data transmission.
- Perform additional corner-case verification.
- Explore SystemVerilog-based verification.

## 10. Simulation

EDA Playground project:

https://edaplayground.com/x/vi6q

---

**Author:** Nived Rajeesh V P

**Domain:** Electronics and Communication Engineering | Digital Design | VLSI Verification
