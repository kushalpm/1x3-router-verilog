# 1x3 Packet Router - Verilog RTL Design

## 📌 Overview
This project implements a **1x3 Packet Router** using Verilog HDL.  
The router receives packets from a single input and routes them to one of three output channels based on the destination address. The design ensures reliable data transmission through parity checking and efficient buffering.

---

## ⚙️ Features
- Designed using **Verilog RTL**
- Supports **1 input → 3 output ports**
- Implements **FIFO buffers** for each output channel
- Performs **parity generation and error detection**
- Handles **FIFO full conditions** by temporarily storing incoming data
- Includes **FSM-based control and synchronization logic**
- Fully verified using **task-based testbenches**

---

## 🧩 Modules
- `router_top.v` → Top module integrating all submodules  
- `router_fsm.v` → FSM controlling packet flow and routing decisions  
- `router_fifo.v` → FIFO buffers for temporary data storage  
- `router_reg.v` → Register block for data and parity handling  
- `router_sync.v` → Synchronization logic for control signals  

---

## 🧪 Testbench
- `router_top_tb.v`
- Developed **task-based Verilog testbench**
- Generated packets and verified routing functionality
- Tested scenarios:
  - Normal operation  
  - FIFO full condition  
  - Error detection cases  

---

## 🔄 Working
1. Packet enters through input interface  
2. Destination address is decoded  
3. FSM controls routing and data flow  
4. Data is stored in corresponding FIFO buffer  
5. Parity is generated and checked for errors  
6. Data is transmitted to the selected output port  

---

## 🛠 Tools Used
- Verilog HDL
- Xilinx ISE (Simulation & Debugging)
- Linux (Ubuntu)
- Git & GitHub

---

## 🎯 Learning Outcome
- Strong understanding of **RTL design and module integration**
- FSM-based control logic design
- FIFO design and handling full conditions
- Parity generation and error detection techniques
- Task-based testbench development
- Debugging using waveform analysis in Xilinx ISE

---

## 👨‍💻 Author
Kushal Gowda PM
