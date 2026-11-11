module good_drivers (input wire clk, input wire up, input wire rst, output wire [3:0] q);
    reg [3:0] cnt = 4'd0;
    always @(posedge clk) begin
        if (rst)     cnt <= 4'd0;          // сброс главнее — первым
        else if (up) cnt <= cnt + 1'b1;
    end
    assign q = cnt;
endmodule
