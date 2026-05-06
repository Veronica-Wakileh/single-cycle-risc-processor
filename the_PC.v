module PC_Block (
  input clk,
  input reset,
  input [2:0] PCWrite,
  input [31:0] address_extended,
  input [31:0] rs_value,
  input [31:0] r14_value,
  output reg [31:0] PC
);

  reg [31:0] next_pc;

  always @(*) begin
    case (PCWrite)
      3'b000: next_pc = PC + 1;                      // sequential
      3'b001: next_pc = PC + 1 + address_extended;   // relative jump/branch
      3'b010: next_pc = rs_value;                    // JR
      3'b011: next_pc = r14_value;                   // CALL
      3'b100: next_pc = PC;                          // hold
      default: next_pc = PC + 1;
    endcase
  end

  always @(posedge clk or posedge reset) begin
    if (reset)
      PC <= 0;
    else
      PC <= next_pc;
  end

endmodule


