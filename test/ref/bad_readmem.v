// Файла с содержимым памяти нет.
module top (input wire clk, input wire [3:0] a, output reg [7:0] q);
    reg [7:0] mem [0:15];
    initial $readmemh("nofile.hex", mem);
    always @(posedge clk) q <= mem[a];
endmodule
