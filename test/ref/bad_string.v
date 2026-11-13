// В строках Verilog-2005 нет \r.
module tb; reg [7:0] c; initial begin c = "\r"; $display("код %h", c); end endmodule
