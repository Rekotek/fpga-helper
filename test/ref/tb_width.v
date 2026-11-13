// %d печатает integer на всю ширину, %0d — без пробелов.
module tb; integer n = 5; initial $display("[%d] [%0d]", n, n); endmodule
