// leen duha vera
// Module For ALU 
module ALU(IN1, IN2, ALU_OP, Result, ZeroFlag);
  input signed [31:0] IN1, IN2;
  input [2:0] ALU_OP;
  output reg [31:0] Result;
  output ZeroFlag;

  always @(*) begin
    case (ALU_OP)
      3'b000: Result = IN1 | IN2;
      3'b001: Result = IN1 + IN2;
      3'b010: Result = IN1 - IN2;
      3'b011: begin
        if (IN1 == IN2)
          Result = 32'd0;
        else if (IN1 < IN2)
          Result = -32'd1;
        else
          Result = 32'd1;
      end
      3'b100: Result = (IN1 == 0) ? 32'd1 : 32'd0;  // BZ
      3'b110: Result = (IN1 < 0) ? 32'd1 : 32'd0; // BLZ
      3'b101: Result = (IN1 > 0) ? 32'd1 : 32'd0; // BGZ
      default: Result = 32'd0;
    endcase
  end

  assign ZeroFlag = (Result == 0);
endmodule 














// Testbench
module ALU_test();
  reg [31:0] IN1, IN2;
  reg [2:0] ALU_OP;
  wire [31:0] Result;
  wire ZeroFlag;

  ALU test(IN1, IN2, ALU_OP, Result, ZeroFlag);

  initial begin
    // OR
    IN1 = 32'h0F0F0F0F; IN2 = 32'hF0F0F0F0; ALU_OP = 3'b000;
    #10 $display("OR: %h | %h = %h", IN1, IN2, Result);

    // ADD
    IN1 = 32'd10; IN2 = 32'd20; ALU_OP = 3'b001;
    #10 $display("ADD: %d + %d = %d", IN1, IN2, Result);

    // SUB
    IN1 = 32'd50; IN2 = 32'd30; ALU_OP = 3'b010;
    #10 $display("SUB: %d - %d = %d", IN1, IN2, Result);

    // CMP: equal
    IN1 = 32'd100; IN2 = 32'd100; ALU_OP = 3'b011;
    #10 $display("CMP (equal): %d ? %d => %d", IN1, IN2, Result);

    // CMP: less than
    IN1 = 32'd50; IN2 = 32'd100; ALU_OP = 3'b011;
    #10 $display("CMP (less): %d ? %d => %d", IN1, IN2, Result);

    // CMP: greater than
    IN1 = 32'd200; IN2 = 32'd100; ALU_OP = 3'b011;
    #10 $display("CMP (greater): %d ? %d => %d", IN1, IN2, Result);

    // BZ
    IN1 = 32'd0; ALU_OP = 3'b100;
    #10 $display("BZ: IN1 = %d, Result = %d", IN1, Result);

    // BLZ
    IN1 = -32'd5; ALU_OP = 3'b101;
    #10 $display("BLZ: IN1 = %d, Result = %d", IN1, Result);

    // BGZ
    IN1 = 32'd25; ALU_OP = 3'b110;
    #10 $display("BGZ: IN1 = %d, Result = %d", IN1, Result);

    $display("Done!");
    $stop;
  end
endmodule
