//===============================================================================
//       Dorsa Akbari 402101255
//			Single cycle zynq implementation
//			Implemented Instructions are:
//			R format:  add(u), sub(u), and, or, xor, nor, slt, sltu;
//			I format:  beq, bne, lw, sw, addi(u), slti, sltiu, andi, ori, xori, lui.
//
//===============================================================================

`timescale 1ns/1ns

   `define ADD  4'h0
   `define SUB  4'h1
   `define SLT  4'h2
   `define SLTU 4'h3
   `define AND  4'h4
   `define OR   4'h5
   `define NOR  4'h6
   `define XOR  4'h7
   `define LUI  4'h8

module single_cycle_mips 
(
	input clk,
	input reset,
   input [3:0] A_dip_lsb , B_dip_msb,
   input [4:0] C_button,
   output reg [14:0] D_led,
   output reg [11:0] E_7seg 
);
 
	initial begin
		$display("Single Cycle MIPS Implemention");
		$display("Name & Student ID");
	end

	reg [31:0] PC;  

   wire [31:0] instr;
   wire [ 5:0] op   = instr[31:26];
   wire [ 5:0] func = instr[ 5: 0];

   wire [31:0] RD1, RD2, AluResult, MemReadData;

   wire AluZero;

   // Control Signals

   wire PCSrc;

   reg SZEn, ALUSrc, RegDst, MemtoReg, RegWrite, MemWrite;


   reg [3:0] AluOP;

   reg lw_flag;
   reg Branch;
   reg [31:0] ReadData;
   reg EN_D_led, EN_E_7seg, WEM;
   reg [1:0] RDsel;


	// CONTROLLER COMES HERE
   assign PCSrc = op == 6'b000100 ? AluZero : (op == 6'b000101 ? ~AluZero : 0);

   always @(*) begin
      SZEn = 1'bx;
      AluOP = 4'hx;
      ALUSrc = 1'bx;
      RegDst = 1'bx;
      MemtoReg = 1'bx;
      RegWrite = 1'b0;
      MemWrite = 1'b0;
      lw_flag = 0;

      case(op) //determimning the control signals based on the opcode
         6'b000000: begin // Opcode is 6'b0 for all R-Type instructions
            // the specific task that the R-Type code does (which determines AluOP), is determined by its last 6 bits (func)
            case(func)
               6'b100000: AluOP = `ADD;  // add
               6'b100001: AluOP = `ADD;  // addu
               6'b100010: AluOP = `SUB;  // sub
               6'b100011: AluOP = `SUB;  // subu
               6'b100100: AluOP = `AND;
               6'b100101: AluOP = `OR;
               6'b100110: AluOP = `XOR;
               6'b100111: AluOP = `NOR;
               6'b101010: AluOP = `SLT;
               6'b101011: AluOP = `SLTU;
               default:   AluOP = 4'hx;
            endcase
            RegDst = 1;
            ALUSrc = 0;
            MemtoReg = 0;
            RegWrite = 1;
            MemWrite = 0;
         end
         6'b001000: begin //addi
            RegDst = 0; // Destination register is rt. This is true for all I-Type instructions, however, for sw, beq and bne, we don't care about its value.
            RegWrite = 1; // This eanbles writing to the register file
            ALUSrc = 1; // ALUSrc selects whether the second input of the ALU is RD2 or an immediate (direct / sign extended version of the immediate)
            // ALUSrc = 0 for RD2 and ALUSrc = 1 for immediate 
            SZEn = 1; // determines whether the source for the second ALU input is RD2 or its sign extended version produced by the sign extension unit
            AluOP = `ADD;
            // In instructions such as lw, the result (which must be written in rt), is the output of the data memory. However, in all R-Type instructions,
            // the result is the output of the ALU directly
            MemtoReg = 0; // the result is from the ALU
            MemWrite = 0; // this is what enables wrting to the data memory
         end
         6'b001001: begin // addiu
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1; 
            SZEn = 0;
            AluOP = `ADD;
            MemtoReg = 0;
            MemWrite = 0;
         end
         6'b001100: begin //andi
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1;
            SZEn = 0; // this is a logical instruction and the immediate must be zero extended, not sign extended
            AluOP = `AND;
            MemtoReg = 0;
            MemWrite = 0;
         end
         6'b001101: begin //ori
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1;
            SZEn = 0; // logical instruction
            AluOP = `OR;
            MemtoReg = 0;
            MemWrite = 0;
         end
         6'b001110: begin //xori
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1;
            SZEn = 0; // logical instruction
            AluOP = `XOR;
            MemtoReg = 0;
            MemWrite = 0;
         end
         6'b001010: begin //slti
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1;
            SZEn = 1;
            AluOP = `SLT;
            MemtoReg = 0;
            MemWrite = 0;
         end
         6'b001011: begin //sltiu
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1;
            SZEn = 0;
            AluOP = `SLTU;
            MemtoReg = 0;
            MemWrite = 0;
         end
         6'b100011: begin //lw
            lw_flag = 1;
            RegDst = 0;
            RegWrite = 1;
            ALUSrc = 1;
            SZEn = 1;
            AluOP = `ADD; // since the base address and the offset must be ADDED together to make the target address
            MemtoReg = 1; // the output of the DATA MEMORY must be written to the register file
            MemWrite = 0;
         end
         6'b101011: begin //sw
            // We don't care about RegDst
            RegWrite = 0; // No writing happens in the register file
            // Data is still read from the address given to the data memory, but this ReadData is ignored because RegWrite = 0.
            ALUSrc = 1;
            SZEn = 1;
            AluOP = `ADD; // since the base address and the offset must be ADDED together to make the target address
            // MemtoReg does not matter
            MemWrite = 1; //sw is the only instruction among these that needs to write to the data memory
         end
         6'b000100: begin //beq
            // We don't care about RegDst
            ALUSrc = 0; // the source of the second ALU input is a register
            // we need to sign extend
            SZEn = 1; // the immediate (offset) must be sign extended, since the branch may go forward or backward with respect to the base address
            AluOP = `SUB;
            MemWrite = 0;
            RegWrite = 0;
            // We have: PC <= PCSrc ? PCbranch : PCplus4;
            // This means that we jump to the branch specified only if PCSrc = 1
            // Now in beq, we want to jump only if the two registers are equal, i.e. their subtraction is zero, i.e. the ALUZero output of the ALU unit signals zero
            // PCSrc = AluZero; => This is not correct since PCSrc is a wire and cannot be assigned this way. It is handled outside the always block.
         end
         6'b000101: begin //bne
            // We don't care about RegDst
            ALUSrc = 0;
            SZEn = 1;
            AluOP = `SUB;
            MemWrite = 0;
            RegWrite = 0;
            // For bne, the situation with PCSrc is the reverse.
            // PCSrc = ~AluZero; This is not correct since PCSrc is a wire and cannot be assigned this way. It is handled outside the always block.
         end
         6'b001111: begin //lui
            RegDst = 0;
            ALUSrc = 1;
            // SZEn = 0;
            AluOP = `LUI;
            MemtoReg = 0;
            MemWrite = 0;
            RegWrite = 1;
         end
         default: begin
            // in case of invalid opcode, do nothing
         end
      endcase

   end


	// DATA PATH STARTS HERE

   wire [31:0] PCplus4 = PC + 4'h4;

   wire [31:0] WD = MemtoReg ? ReadData : AluResult;

   wire [ 4:0] WR = RegDst ? instr[15:11] : instr[20:16];

   wire [31:0] Imm32 = SZEn ? {{16{instr[15]}},instr[15:0]} : {16'h0, instr[15:0]};
                  // ZSEn: 1 sign extend, 0 zero extend

   wire [31:0] PCbranch = PCplus4 + (Imm32 << 2);


   always @(posedge clk)
      if(reset)
         PC <= 32'h0;
      else
         PC <= PCSrc ? PCbranch : PCplus4;

//==========================================================//
//	instantiated modules
//==========================================================//

// Register File

   reg_file rf
   (
      .write ( RegWrite ),
      .RR1   ( instr[25:21] ),
      .RR2   ( instr[20:16] ),
      .*
	);

   my_alu alu
   (
      .Op( AluOP ),
      .A ( RD1 ),
      .B ( ALUSrc ? Imm32 : RD2),
      .X ( AluResult ),
      .Z ( AluZero )
   );
   
//	Instruction Memory
	async_mem_i imem			// keep the exact instance name
	(
		.clk		   (1'b0),
		.write		(1'b0),		// no write for instruction memory
		.address	   ( PC ),		   // address instruction memory with pc
		.write_data	(32'bx),
		.read_data	( instr )
	);
	
// Data Memory
	async_mem dmem			// keep the exact instance name
	(
		.clk		   ( clk ),
		.write		( WEM ),
		.address	   ( AluResult ),
		.write_data	( RD2 ),
		.read_data	( MemReadData )
	);

   // Added control unit (address decoder)
   always @(*) begin
        RDsel = 2'bxx; 
      WEM   = 1'b0; 
      EN_D_led = 1'b0; 
      EN_E_7seg = 1'b0; 
      if(lw_flag) begin 
         case (AluResult)
            32'd4080 : RDsel = 2'b01; 
            32'd4076 : RDsel = 2'b10;  
            32'd4084 : RDsel = 2'b11;  
            default:   RDsel = 2'b00;  
         endcase
   end

    if(MemWrite) begin // SW : either to memory, or to "led"
      case (AluResult)
         32'd4088 : EN_D_led = 1'b1;
         32'd4092 : EN_E_7seg = 1'b1; 
         default:   WEM   = 1'b1;
      endcase
      end
   end


   // Added datapath:
   // registers for output
   always @(posedge clk) begin
      if (reset) begin
         D_led  <= 15'b0;
         E_7seg <= 12'b0;
      end
      else begin
         if ( EN_D_led )
            D_led  <= RD2[14:0]; // The output register "D_led" with "EN_D_led" as the enable, described here
         if ( EN_E_7seg )
            E_7seg <= RD2[11:0]; // The output register "E_7seg" with "EN_E_7seg" as the enable, described here
      end
   end

   // muxes for inputs and the data memory
   always @(*) begin
      case (RDsel)
         2'b00: ReadData = MemReadData;
         2'b01: ReadData = {28'b0, A_dip_lsb};
         2'b10: ReadData = {28'b0, B_dip_msb};
         2'b11: ReadData = {27'b0, C_button};
         default: ReadData = 32'hxxxx_xxxx;
      endcase
   end
endmodule


//===============================================================================

module my_alu(
   input  [3:0] Op,
   input  [31:0] A,
   input  [31:0] B,
   output [31:0] X,
   output        Z
   );

   wire sub = Op != `ADD;
   wire [31:0] bb = sub ? ~B : B;
   wire [32:0] sum = A + bb + sub;
   wire sltu = ! sum[32];

   wire v = sub ?
            ( A[31] != B[31] && A[31] != sum[31] )
          : ( A[31] == B[31] && A[31] != sum[31] );

   wire slt = v ^ sum[31];

   reg [31:0] x;

   always @( * )
      case( Op )
         `ADD : x = sum;
         `SUB : x = sum;
         `SLT : x = slt;
         `SLTU: x = sltu;
         `AND : x = A & B;
         `OR  : x = A | B;
         `NOR : x = ~(A | B);
         `XOR : x = A ^ B;
         `LUI : x = {B[15:0], 16'h0};
         default : x = 32'hxxxxxxxx;
      endcase

   assign X = x;
   assign Z = x == 32'h00000000;

endmodule

//===============================================================================

