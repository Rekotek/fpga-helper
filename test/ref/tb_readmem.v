module tb; reg clk = 0; wire [7:0] q; top dut (.clk(clk), .a(4'd0), .q(q));
    initial begin #1 $display("mem[0] = %h", dut.mem[0]); $finish; end
endmodule
