# FPGA UART Communication Protocol

## Overview

This project implements a UART (Universal Asynchronous Receiver-Transmitter) communication system using Verilog HDL.

The design includes a configurable baud-rate generator, UART transmitter, UART receiver, and framing-error detection.

## Features

- Configurable baud-rate generation
- UART 8N1 communication
- 16× oversampling for receiver
- UART transmitter and receiver modules
- FSM-based TX and RX implementation
- Two-stage synchronizer for asynchronous RX input
- Loopback testing
- Framing-error detection

## Project Structure

```text
UART-Communication-Protocol/
│
├── rtl/
│   ├── baud_generator.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── uart_top.v
│
├── tb/
│   ├── baud_generator_tb.v
│   ├── uart_loopback_tb.v
│   └── uart_error_tb.v
│
├── simulation/
│   ├── baud_generator_waveform.png
│   ├── uart_loopback_waveform.png
│   └── uart_framing_error.png
│
└── README.md
```

## Simulation Tools

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Simulation Results

### 1. Baud Generator

Demonstrates baud-rate generation and 16× oversampling.

![Baud Generator](simulation/baud_generator_waveform.png)

### 2. UART Loopback Test

The transmitted data is connected directly to the receiver.

The test verifies successful transmission and reception of the byte `0x41`.

![UART Loopback](simulation/uart_loopback_waveform.png)

### 3. Framing Error Detection

Tests the receiver's ability to detect an invalid stop bit.

![Framing Error](simulation/uart_framing_error.png)

## How to Run

Compile and simulate the baud generator:

```bash
iverilog -g2012 -o baud_tb.vvp rtl/baud_generator.v tb/baud_generator_tb.v
vvp baud_tb.vvp
```

Compile and simulate the UART loopback:

```bash
iverilog -g2012 -o loopback_tb.vvp rtl/baud_generator.v rtl/uart_tx.v rtl/uart_rx.v rtl/uart_top.v tb/uart_loopback_tb.v
vvp loopback_tb.vvp
```

Compile and simulate framing-error detection:

```bash
iverilog -g2012 -o error_tb.vvp rtl/baud_generator.v rtl/uart_rx.v tb/uart_error_tb.v
vvp error_tb.vvp
```

## Learning Objectives

- Understanding UART serial communication
- Designing finite state machines
- Implementing baud-rate generators
- Understanding asynchronous signal synchronization
- Applying oversampling techniques
- Verifying digital designs using simulation