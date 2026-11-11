module bad_sync (input wire clk, input wire btn, output wire q);
    reg meta = 1'b0, sync = 1'b0;
    always @(posedge clk) begin
        meta = btn;                // = в тактовом блоке
        sync = meta;               // видит уже новое meta: триггер пропал
    end
    assign q = sync;
endmodule
