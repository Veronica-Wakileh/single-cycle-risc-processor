// leen vera duha
module MainControlUnit (
  input  [5:0] opcode,     // 6-bit opcode from instruction
  input  TwoCycle_instr,
  output reg RegSrc,
  output reg [1:0] DestSel,
  output reg [1:0] ALUsrc,
  output reg Is15,
  output reg [2:0] ALUop,
  output reg wMEM,
  output reg rMEM,
  output reg Wback,
  output reg RW,
  output reg extSignal
);

  reg [13:0] ctrl_bus;

  always @(*) begin
    case (opcode)
      6'd0:  ctrl_bus = 14'b0_00_00_0_000_0_0_0_1_0; // OR
      6'd1:  ctrl_bus = 14'b0_00_00_0_001_0_0_0_1_0; // ADD
      6'd2:  ctrl_bus = 14'b0_00_00_0_010_0_0_0_1_0; // SUB
      6'd3:  ctrl_bus = 14'b0_00_00_0_011_0_0_0_1_0; // CMP
      6'd4:  ctrl_bus = 14'bx_00_01_0_000_0_0_0_1_0; // ORI
      6'd5:  ctrl_bus = 14'bx_00_01_0_001_0_0_0_1_0; // ADDI
      6'd6:  ctrl_bus = 14'bx_00_01_0_001_0_1_1_1_0; // LW
      6'd7:  ctrl_bus = 14'b1_xx_01_0_001_1_0_x_0_0; // SW
      6'd8: begin // LDW
        if (TwoCycle_instr == 0)
          ctrl_bus = 14'bx_00_01_0_001_0_1_1_1_0; // first cycle
        else
          ctrl_bus = 14'bx_10_10_0_001_0_1_1_1_0; // second cycle
      end
      6'd9: begin // SDW
        if (TwoCycle_instr == 0)
          ctrl_bus = 14'b1_00_01_0_001_1_0_x_0_0; // first cycle
        else
          ctrl_bus = 14'b1_10_10_0_001_1_0_x_0_0; // second cycle
      end
      6'd10: ctrl_bus = 14'bx_xx_11_0_100_0_0_x_0_1; // BZ
      6'd11: ctrl_bus = 14'bx_xx_11_0_101_0_0_x_0_1; // BGZ
      6'd12: ctrl_bus = 14'bx_xx_11_0_110_0_0_x_0_1; // BLZ
      6'd13: ctrl_bus = 14'bx_xx_xx_0_xxx_0_0_x_0_1; // JR
      6'd14: ctrl_bus = 14'bx_xx_xx_0_xxx_0_0_x_0_1; // J
      6'd15: begin // CALL (CLL)
  if (TwoCycle_instr == 0)
    ctrl_bus = 14'bx_10_11_1_001_0_0_1_1_0; // First cycle: write PC+1 to R14
  else
    ctrl_bus = 14'bx_xx_xx_1_xxx_0_0_0_0_1; // Second cycle: perform jump
end
      default: ctrl_bus = 14'b0_00_00_0_000_0_0_0_0_0; // default NOP
    endcase
  end

  // Unpack the control bus
  always @(*) begin
    {RegSrc, DestSel, ALUsrc, Is15, ALUop, wMEM, rMEM, Wback, RW, extSignal} = ctrl_bus;
  end

endmodule
