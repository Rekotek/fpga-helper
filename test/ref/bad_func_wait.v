// Ожидание внутри function: нельзя, для этого task.
module tb;
    reg clk = 1'b0;
    function [7:0] slow (input [7:0] a);
        begin
            @(posedge clk);
            slow = a;
        end
    endfunction
endmodule
