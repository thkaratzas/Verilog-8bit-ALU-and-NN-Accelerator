# Digital Systems Design: 8-bit ALU & Neural Network Accelerator

This repository contains the implementation of several digital design modules in **Verilog HDL**, developed as part of the Digital Systems course at the **Aristotle University of Thessaloniki (AUTh)**. The project spans from basic arithmetic units to a sequential Neural Network inference engine.

## 🚀 Project Overview

The project is divided into four main architectural components:

1.  **8-bit ALU (Arithmetic Logic Unit):** Supports arithmetic (addition, subtraction) and logical operations (AND, OR, XOR, etc.) with flag generation (Zero, Carry, Overflow).
2.  **Digital Calculator:** An enhanced unit that integrates the ALU with input encoding logic to perform multi-step operations.
3.  **Register File:** A 16-register storage unit (8-bit width) with dual-read and single-write ports, essential for CPU-like architectures.
4.  **Neural Network Accelerator (Inference Engine):** A sequential hardware accelerator that implements a basic layer of a Neural Network using a **Multiply-Accumulate (MAC) unit** and a **Finite State Machine (FSM)** for control.

## 🛠 Technical Specifications

* **Language:** Verilog HDL
* **Design Paradigm:** RTL (Register-Transfer Level)
* **Key Concepts:** FSM Design, Pipelining logic (MAC), Hierarchical Modeling, Testbench Verification.
* **Tools Used:** ModelSim / Vivado (Simulation & Verification).

## 📂 Repository Structure

├── src/
│   ├── alu.v             # Exercise 1: ALU Logic
│   ├── calc.v            # Exercise 2: Calculator Module
│   ├── regfile.v         # Exercise 3: 16x8 Register File
│   ├── mac_unit.v        # Exercise 4: Multiply-Accumulate Unit
│   ├── nn.v              # Exercise 4: Top-level Neural Network Controller
│   └── calc_enc.v        # Helper encoding logic
├── testbenches/
│   ├── calc_tb.v         # Testbench for the Calculator
│   └── tb_nn.v           # Testbench for the NN Accelerator
├── media/
│   ├── alu_waves.png     # Simulation waveforms for ALU
│   ├── nn_fsm_diag.png   # Finite State Machine diagram for NN controller
│   └── nn_inference.png  # Neural Network simulation results
└── README.md