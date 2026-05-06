module pccontrol (
  input  [5:0] IDOpcode,        
      input  [31:0] R,              
     input  TwoCycle_Instr, 
  output [2:0] PCwrite          
);

  wire branchTaken, normal_jump, reg_jump, cll, two_cycle_hold;

  // === Branch Instructions ===
  
  
  assign branchTaken = 
    ((IDOpcode == 6'b001010) && ~R) || // BZ
    ((IDOpcode == 6'b001011) && ~R) || // BGZ
    ((IDOpcode == 6'b001100) && ~R);   // BLZ

  assign normal_jump = (IDOpcode == 6'b001110); // J
  assign reg_jump    = (IDOpcode == 6'b001101); // JR
  assign cll         = (IDOpcode == 6'b001111); // CLL

  // === Special case: LDW, SDW, CALL hold for 2nd cycle ===
  assign two_cycle_hold = 
    ((IDOpcode == 6'd8 || IDOpcode == 6'd9 || IDOpcode == 6'd15) && (TwoCycle_Instr == 0));

  // === Final PCwrite logic ===
  assign PCwrite = branchTaken   ? 3'b001 :
                   normal_jump   ? 3'b001 :
                   reg_jump      ? 3'b010 :
                   cll           ? 3'b011 :
                   two_cycle_hold? 3'b100 :  // stall PC
                   3'b000;                    // default PC + 1

endmodule


