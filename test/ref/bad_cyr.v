// Кириллица в reg-строке: в reg лежат байты UTF-8, и они портятся.
module tb; reg [8*4:1] s; initial begin s = "ля"; $display("[%s]", s); end endmodule
