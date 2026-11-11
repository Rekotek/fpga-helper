module bad_width (input wire clk, output wire [2:0] q);
    localparam [2:0] LAST = 3'd9;           // 9 в 3 бита не помещается
    reg [2:0] cnt = 3'd0;
    always @(posedge clk) begin
        if (cnt == LAST) cnt <= 3'd0;
        else             cnt <= cnt + 1'b1;
    end
    assign q = cnt;
endmodule
