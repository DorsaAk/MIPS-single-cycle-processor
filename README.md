![Verilog](https://img.shields.io/badge/Verilog/System%20Verilog-FFFFFF?style=for-the-badge&color=FFBF00)
![SingleCycle](https://img.shields.io/badge/Single%20Cycle%20Processor-4382DF?style=for-the-badge)
![ModelSim](https://img.shields.io/badge/ModelSim-white?style=for-the-badge&color=428475)
![CA](https://img.shields.io/badge/Computer%20Architecture-white?style=for-the-badge&color=FF6A1C)
![Zynq SoC](https://img.shields.io/badge/Zynq%20SoC-EF476F?style=for-the-badge&logo=xilinx&logoColor=white)
![Digital Design](https://img.shields.io/badge/Digital%20Design-white?style=for-the-badge&color=4647AE)


# Single-Cycle MIPS Processor

A Verilog implementation of a single-cycle processor (a processor that executes one instruction per clock cycle). The design supports a subset of the MIPS Instruction Set Architecture. The exact list of instructions covered is shown in the figure below. There is also an excel file attached, which shows the complete signal assigning for each of them.

<p align="center">
  <img src="https://github.com/user-attachments/assets/622aabb6-6d3d-42d1-86e4-841c1abd6013"
       alt="instr list"
       width="700"/>
   <br>
   <sub>Figure 1 — List of the Instructions Covered</sub>
</p>

The processor is built around a classic single-cycle datapath. The overall schematic, showing the program counter, instruction memory, register file, ALU, data memory, and the control paths that tie them together, is shown in the figure below.

<p align="center">
  <img src="https://github.com/user-attachments/assets/a4d04a04-0d22-4e4c-bb90-2d1c1bdf6c76"
       alt="single-cycle-sch"
       width="700"/>
   <br>
   <sub>Figure 2 — Schematic of the Single Cycle Processor (<a href="https://biomisa.org/uploads/2015/09/Computer%20Organisation%20and%20Design%20(2014).pdf">source</a>)</sub>
</p>

Simulation was done in ModelSim to verify correct execution of each supported instruction. The source code includes thorough inline comments explaining each module and the control signals that govern the datapath.

## Hardware Implementation

As a hands-on extension, GPIO and other board-specific settings were added to the Verilog code. The full design was then synthesized and deployed onto a Xilinx Zynq board using Vivado. This made it possible to feed the processor MIPS machine code and observe the results on physical hardware: register values, memory outputs, and peripheral signals.

## Tech Stack

| Layer          | Tool / Device       |
|----------------|---------------------|
| Main Code      | Verilog             |
| Testbench      | SystemVerilog       |
| Verification   | ModelSim            |
| CAD Tool       | Vivado              |
| Implementation | Xilinx Zynq Board   |
