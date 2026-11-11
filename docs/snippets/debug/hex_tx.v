// Отладка на плате: RATE_HZ раз в секунду печатает value в терминал
// двумя hex-цифрами и переводом строки, например "3F\r\n".
// Терминал на Mac: picocom -b 115200 /dev/cu.usbserial-XXXX
module hex_tx #(
    parameter integer CLK_HZ  = 27_000_000,  // частота clk
    parameter integer BAUD    = 115_200,     // скорость UART
    parameter integer RATE_HZ = 10           // строк в секунду
) (
    input  wire       clk,
    input  wire [7:0] value,   // что показывать
    output wire       tx       // линия UART → вывод 69 (к BL616 → USB)
);
    localparam integer LAST = CLK_HZ / RATE_HZ - 1;  // тактов между строками
    localparam integer W    = $clog2(LAST + 1);
    localparam [2:0]   IDLE = 3'd4;                  // idx = 4: строка отправлена

    // Цифра 0..15 → код ASCII '0'..'9', 'A'..'F'
    function [7:0] hex;
        input [3:0] d;
        hex = (d < 4'd10) ? 8'h30 + d : 8'h37 + d;   // 8'h37 + 10 = 8'h41 = 'A'
    endfunction

    reg [W-1:0] timer = {W{1'b0}};
    reg [7:0]   snap  = 8'h00;   // снимок value: строка печатается целиком из одного значения
    reg [2:0]   idx   = IDLE;    // номер символа строки: 0..3
    reg         start = 1'b0;
    reg [7:0]   data  = 8'h00;
    reg [7:0]   ch;              // НЕ регистр: символ номер idx
    wire        busy;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) tx0 (
        .clk   (clk),
        .start (start),
        .data  (data),
        .tx    (tx),
        .busy  (busy)
    );

    always @(*) begin
        case (idx)
            3'd0:    ch = hex(snap[7:4]);
            3'd1:    ch = hex(snap[3:0]);
            3'd2:    ch = 8'h0D;           // \r
            default: ch = 8'h0A;           // \n
        endcase
    end

    always @(posedge clk) begin
        start <= 1'b0;
        if (timer == LAST) timer <= {W{1'b0}};
        else               timer <= timer + 1'b1;

        if (timer == LAST && idx == IDLE) begin
            snap <= value;                 // пора печатать новую строку
            idx  <= 3'd0;
        end else if (idx != IDLE && !busy && !start) begin
            data  <= ch;                   // передатчик свободен: следующий символ
            start <= 1'b1;                 // !start: busy поднимется только через такт
            idx   <= idx + 1'b1;
        end
    end
endmodule
