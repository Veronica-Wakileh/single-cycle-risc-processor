// Compare if Equal Module
module Comparator_EQ(
    input [31:0] A, B,
    output reg EQ
);
    always @(*) begin
        if (A == B)
            EQ = 1;
        else
            EQ = 0;
    end
endmodule

module comparator_test();
    reg [31:0] A, B;
    wire EQ;

    Comparator_EQ uut (.A(A), .B(B), .EQ(EQ));

    initial begin
        $monitor("Time = %0t | A = %0d | B = %0d | EQ = %b | NEQ = %b", $time, A, B, EQ, ~EQ);
        
        A = 32'd5; B = 32'd3;
        #10;
        A = 32'd3; B = 32'd3;
        #10;
        A = 32'd7; B = 32'd8;
        #10;
        $finish;
    end
endmodule
