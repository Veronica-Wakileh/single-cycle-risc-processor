//leen vera duha 
//Data Memory Module (stores loaded data from the register file using cpu for address calculation)

 module Data_MEM(
input clk, MemRd, MemWr,
input [23:0] address,
input [31:0] DataIn,
            output reg [31:0] Dataout);

// 2^24 entries (16777216 Memory Slots)
reg  [31:0] RAM[0:16777215];


  wire [23:0] addr = address >> 2; // Word-addressing

  // Optional memory preload for testing
  initial begin     
    RAM[2] = 32'h33333333;  
    RAM[3] = 32'h22222222;
    

  end
  
  

// Write operation
    always @(posedge clk) begin    
        if (MemWr) begin
            RAM[address] <= DataIn;    
        end
    end

    // Read operation 
    always @(*) begin
        if (MemRd) begin
            Dataout = RAM[address];
        end else begin
            Dataout = 32'd0; //Dataout equals zero if we are not reading from memory
        end
    end     
    
    always @(posedge clk) begin
  if (MemWr) begin
    RAM[address >> 2] <= DataIn;
    $display("WRITE: RAM[%0d] = %h", address >> 2, DataIn);
  end
end     


// Debug: print contents of RAM[0] to RAM[15] at every positive edge
always @(posedge clk) begin
  if (MemWr || MemRd) begin
    $display("======== Memory Dump ========");
    for (int i = 0; i < 16; i = i + 1) begin
      $display("RAM[%0d] = %h", i, RAM[i]);
    end
    $display("=============================");
  end
end

endmodule