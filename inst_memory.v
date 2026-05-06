// leen duha vera
// Instruction Memory Module (Word-addressable, 32-bit instructions)

module Inst_MEM (
  input [31:0] pc,         // Program Counter input (from R15)
  output reg [31:0] inst   // 32-bit instruction output
);

  // Word-addressable memory: 2^16 entries (65536 instructions)
  reg [31:0] ROM [0:65535];

  // Load instructions from external hex file
initial begin
  $display("== Instruction Memory Loading ==");
  $readmemh("InstFile.dat", ROM);
  $display("ROM[0] = %h", ROM[0]); 
end

  // Fetch instruction using the lower 16 bits of PC
  always @(*) begin
    inst = ROM[pc[15:0]];
  end

endmodule


module InstructionMemory_test(); 
  reg [31:0] pc;
  wire [31:0] inst;

  // Instantiate the instruction memory module
  Inst_MEM mem(pc, inst);

  initial begin
    // Start with PC = 0
    pc = 32'h00000000;

    // Monitor output
    $monitor("Time = %0t | PC = %h => Instruction = %h", $time, pc, inst);

    // Simulate fetching 10 instructions (increment PC every 10 time units)
    repeat(10) begin
      #10;
      pc = pc + 1;
    end

    $stop;
  end
endmodule  

