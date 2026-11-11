module bad_drivers (input wire clk, input wire up, input wire rst, output wire [3:0] q);
    reg [3:0] cnt = 4'd0;
    always @(posedge clk) if (up)  cnt <= cnt + 1'b1;
    always @(posedge clk) if (rst) cnt <= 4'd0;     // второй хозяин у cnt
    assign q = cnt;
endmodule
