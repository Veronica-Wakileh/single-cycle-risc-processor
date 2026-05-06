module regfile(
    input         clk, 
    input         RW, 
    input  [3:0]  Rs, Rt, Rd, 
    input  [31:0] BusW,
    input  [31:0] PC,
    output [31:0] BusA, BusB
);

reg [31:0] rf[15:0];   



    // Write to register (except R15/PC)
    always @(posedge clk)
        if (RW && Rd != 4'b1111)
            rf[Rd] <= BusW;

    // Read from register or PC
    assign BusA = (Rs == 4'b1111) ? PC : rf[Rs];
    assign BusB = (Rt == 4'b1111) ? PC : rf[Rt];   
	
	    // Initialization
    integer i;
    initial begin
        for (i = 0; i < 16; i = i + 1)
            rf[i] = 32'd0;

        rf[8]  = 32'h00000002;
		rf[0]  = 32'h00000001;
        rf[14] = 32'hDEADBEEF;   
        rf[1]  = 32'h00000000;
        rf[2]  = 32'h0000000F;
		rf[3]  = 32'h11111111;
		

        $display("==== Register File Initialized ====");
        $display("R8  = %h", rf[8]);
        $display("R14 = %h", rf[14]);
        $display("R1  = %h", rf[1]);
        $display("R2  = %h", rf[2]);
    end		  
	
	initial begin
  $monitor("REGFILE | Rs=%d -> BusA=%h | Rt=%d -> BusB=%h", Rs, BusA, Rt, BusB);
end

    //  Monitor register values during simulation
    always @(posedge clk) begin
        $display("\n[Time=%0t] REGFILE STATE:", $time);
        for (i = 0; i < 16; i = i + 1)
            $display("R%0d = %h", i, rf[i]);
    end
	
	


endmodule

