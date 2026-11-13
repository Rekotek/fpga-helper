// != пропускает x.
module tb; reg [3:0] a;
    initial begin
        if (a != 4'd3) $display("!= поймал"); else $display("!= пропустил");
        if (a !== 4'd3) $display("!== поймал");
    end
endmodule
