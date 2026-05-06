 //leen vera duha
//module to Split the instruction into OpCode, Registers, ...
module Split(Inst,OPCode, Rd, Rs, Rt, Imm14);
  input [31:0] Inst;
  output [5:0] OPCode;
  output [3:0] Rd ,Rs, Rt;
  output [13:0] Imm14;
  
  
  assign OPCode = Inst[31:26];
  assign Rd = Inst[25:22];
  assign Rs = Inst[21:18];
  assign Rt = Inst[17:14];
  assign Imm14 = Inst[13:0];

  
endmodule	







//Test the Splitter of the instruction
module Splitter_test();
  reg [31:0] Inst;
  wire [5:0] OPCode;
  wire [3:0] Rd, Rs, Rt;
  wire [13:0] Imm14;

  Split uut(Inst, OPCode, Rd, Rs, Rt, Imm14);

  initial begin
    // Sample instruction: opcode = 6'b010101, Rd = 4'b0001, Rs = 4'b0010, Rt = 4'b0011, Imm = 14'b01010101010101
    Inst = 32'b010101_0001_0010_0011_01010101010101;
    #10;
    $display("Instruction: %b", Inst);
    $display("Opcode: %b", OPCode);
    $display("Rd: %b", Rd);
    $display("Rs: %b", Rs);
    $display("Rt: %b", Rt);
    $display("Imm14: %b", Imm14);

    $stop;
  end
endmodule
