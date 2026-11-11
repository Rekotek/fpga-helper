module good_latch (input wire sel, input wire a, output reg y);
    always @(*) begin
        y = 1'b0;                  // значение по умолчанию — первой строкой
        if (sel) y = a;
    end
endmodule
