// Проверка фрагментов кода со страниц (синтаксис + синтез).
module inline_check (
    input  wire       clk,
    input  wire       tick,
    input  wire       up_press,
    input  wire       down_press,
    input  wire [3:0] lvl_in,
    input  wire [7:0] s8,
    output wire [5:0] led,
    output wire [7:0] g,
    output wire [5:0] ring_out,
    output wire [3:0] level_out,
    output wire [8:0] ext_out
);
    // always.md: function
    function [7:0] gamma (input [3:0] lvl);
        case (lvl)
            4'd0:    gamma = 8'd0;
            4'd15:   gamma = 8'd255;
            default: gamma = {lvl, lvl};
        endcase
    endfunction
    assign g = gamma(lvl_in);

    // always.md: generate
    reg [3:0] level = 4'd8;
    genvar i;
    generate
        for (i = 0; i < 6; i = i + 1) begin : g_led
            assign led[i] = ~(level > i);
        end
    endgenerate

    // counters.md: кольцо
    reg [5:0] ring = 6'b000001;
    always @(posedge clk)
        if (tick) ring <= {ring[4:0], ring[5]};
    assign ring_out = ring;

    // counters.md: насыщение
    localparam [3:0] MAX = 4'd15;
    always @(posedge clk) begin
        if (up_press && level != MAX)        level <= level + 1'b1;
        else if (down_press && level != 0)   level <= level - 1'b1;
    end
    assign level_out = level;

    // operators.md: расширение знака
    wire signed [8:0] ext = {s8[7], s8};
    assign ext_out = ext;
endmodule
