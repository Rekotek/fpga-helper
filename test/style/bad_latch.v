module bad_latch (input wire sel, input wire a, output reg y);
    always @(*) begin
        if (sel) y = a;            // а если sel = 0?
    end
endmodule
