 module ext #(parameter WIDTH = 14) 
                (
                  input  [WIDTH-1:0] a,
                  input              extSignal,
                  output [31:0]      y
                );

  assign y = extSignal ? {{(32-WIDTH){a[WIDTH-1]}}, a} 
                       : {{(32-WIDTH){1'b0}}, a};
endmodule