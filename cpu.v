  // Single-Cycle Processor based on provided pipelined stages
 //10:42 10/6/2025
module SingleCycleProcessor(
    input clk,
    input reset
);

  // === INTERNAL WIRES ===
  wire [31:0] PC_internal;
  wire [31:0] Inst, NPC;
  wire [5:0] OpCode;
  wire [3:0] Rs, Rt, Rd;
  wire [13:0] Imm14;

  wire [31:0] Reg1, R2;
  wire [31:0] IN1, IN2;
  wire [31:0] ALU_result, MemOut, WriteBackData;
  wire [31:0] Extend_out;
  wire [3:0] src, dst;

  wire [2:0] ALUop;
  wire RegSrc, Is15, Wback, RW, extSignal, rMEM, wMEM;
  wire [1:0] DestSel, ALUsrc;	   
  
  wire [2:0] PC_sel; 
    reg TwoCycle_instr; 
  initial begin
  TwoCycle_instr = 0; // This runs at time = 0 ps 
end
    

//  // === PROGRAM COUNTER ===
  PC_Block pc_block (
    .clk(clk),
    .reset(reset),
    .PCWrite(PC_sel), // Default to PC+1
    .address_extended({{18{Imm14[13]}}, Imm14}),
    .rs_value(Reg1),
    .r14_value(PC_internal + 1),
    .PC(PC_internal)
  );
  

//  // === INSTRUCTION MEMORY ===
  Inst_MEM inst_mem (
    .pc(PC_internal),
    .inst(Inst)
  ); 
  
  
  
  /////////////////////////////////////////////////////////////////

//  // === SPLIT INSTRUCTION ===
  Split splitter (
    .Inst(Inst),
    .OPCode(OpCode),
    .Rd(Rd),
    .Rs(Rs),
    .Rt(Rt),
    .Imm14(Imm14)
  ); 
  



//  // === REGISTER FILE ===
  regfile RF (
    .clk(clk),
    .RW(RW),
    .Rs(Rs),
    .Rt(src),
    .Rd(dst), 
	.PC(PC_internal),
    .BusW(WriteBackData),
    .BusA(Reg1),
    .BusB(R2)
  );

//  // === CONTROL UNIT ===
  MainControlUnit CU (
  .opcode(OpCode),
  .TwoCycle_instr(TwoCycle_Instr),
    .RegSrc(RegSrc), .DestSel(DestSel), .ALUsrc(ALUsrc), .Is15(Is15),
    .ALUop(ALUop), .wMEM(wMEM), .rMEM(rMEM), .Wback(Wback), .RW(RW), .extSignal(extSignal)
	
  );  
  
  pccontrol pc_ctrl (
  .IDOpcode(OpCode),
  .R(zero),
  .TwoCycle_Instr(TwoCycle_Instr),
  .PCwrite(PC_sel)
); 	

  // === REGISTER SELECTION ===
  assign src = (RegSrc == 1'b0) ? Rt : Rd;
  assign dst = (DestSel == 2'b00) ? Rd :
               (DestSel == 2'b01) ? 4'd14 :
               (DestSel == 2'b10) ? Rd + 1 : Rd;

///////////////////////////////////////////////////////////////////////////////////////////
//
//
//  // === EXTENDER ===
  ext #(14) Extender (
    .a(Imm14),
    .extSignal(extSignal),
    .y(Extend_out)
  );



//  // === ALU OPERANDS ===
  assign IN1 = Reg1;
  assign IN2 = (ALUsrc == 2'b00) ? R2 :
             (ALUsrc == 2'b01) ? Extend_out :
             (ALUsrc == 2'b10) ? (Extend_out + 1) :	
			 (ALUsrc == 2'b11) ? PC_internal:
             32'd0;  
				 
				 
wire zero;
//  // === ALU ===
  ALU alu (
    .IN1(IN1),
    .IN2(IN2),
    .ALU_OP(ALUop),
    .Result(ALU_result),
	.ZeroFlag(zero)
  ); 
  
  
  //////////////////////////////////////////////////////////////////////////////////////////////////////

  // === DATA MEMORY ===
  Data_MEM memory (
    .clk(clk),
    .MemRd(rMEM),
    .MemWr(wMEM),
    .address(ALU_result[23:0]),
    .DataIn(R2),
    .Dataout(MemOut)
  );

 
  

  
  
//help us in the LDW SDW and CALL instructions 

always @(posedge clk or posedge reset) begin
  if (reset) begin
    TwoCycle_instr <= 0;
  end else begin
     //check if a two-cycle instruction just started
    if (OpCode == 8 || OpCode == 9 || OpCode == 15) begin
      if (TwoCycle_instr == 0) begin
        TwoCycle_instr <= 1;  //first cycle ? set the flag
      end else begin
        TwoCycle_instr <= 0;  //second cycle ? clear the flag
      end
    end else begin
      TwoCycle_instr <= 0;  //for all other opcodes, make sure it's off
    end
  end
end	






////////////////////////////////////////////////////////////////////////////////////////  


  // === WRITEBACK MUX ===
  assign WriteBackData = (Wback) ? MemOut : ALU_result;	

endmodule	



// -------------------- TESTBENCH FOR SINGLE-CYCLE PROCESSOR --------------------

module SingleCycleProcessor_tb;
  reg clk;
  reg reset;  
  

  // Instantiate the processor
  SingleCycleProcessor uut (
    .clk(clk),
    .reset(reset)
  );

  // Clock generation
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Reset and simulation
  initial begin
    $display("==== Single-Cycle Processor Simulation Start ====");
    reset = 1;
    #10;
    reset = 0;

    // Run simulation for 200 time units (40 cycles)
    #100;
    $display("==== Simulation Finished ====");
    $finish;
  end

  // Monitor PC and instruction
  initial begin
    $monitor("Time=%0t | PC=%h | Inst=%h", $time, uut.PC_internal, uut.Inst);
	  $monitor("Time=%0t | PC=%h | Inst=%h", $time, uut.PC_internal, uut.Inst); 
	
  end
endmodule