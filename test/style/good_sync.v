module good_sync (input wire clk, input wire btn, output wire q);
    reg meta = 1'b0, sync = 1'b0;
    always @(posedge clk) begin
        meta <= btn;
        sync <= meta;
    end
    assign q = sync;
endmodule
