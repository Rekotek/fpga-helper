// Две платы, шаг 1 — Tang Nano 9K («эхо»).
// Возвращает каждый байт обратно; LED5…LED0 — младшие 6 бит последнего байта.
// ⚠️ У 9K светодиоды в банке 3 на 1,8 В (см. top.cst), линия связи — в банке 2 на 3,3 В.
module top (
    input  wire       clk,      // 27 МГц, вывод 52
    input  wire       link_rx,  // от 20K, вывод 26 (IOB8B, банк 2, 3,3 В; левая гребёнка, контакт 6)
    output wire       link_tx,  // к 20K, вывод 25 (IOB8A, банк 2, 3,3 В; левая гребёнка, контакт 5)
    output wire [5:0] led       // LED0…LED5, выводы 10, 11, 13, 14, 15, 16, горят по нулю
);
    wire [7:0] last;

    link_echo echo0 (
        .clk(clk), .rx(link_rx), .tx(link_tx), .last(last)
    );

    assign led = ~last[5:0];
endmodule
