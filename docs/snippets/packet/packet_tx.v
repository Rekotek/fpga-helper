// Урок 16: передатчик пакета. По импульсу start запоминает команду и два байта
// данных и отправляет через uart_tx пять байтов: A5, cmd, d0, d1, cmd ^ d0 ^ d1.
// Пока пакет уходит, busy = 1 и новые start не принимаются.
module packet_tx #(
    parameter integer CLK_HZ = 27_000_000,
    parameter integer BAUD   = 115_200
) (
    input  wire       clk,
    input  wire       start,            // 1 на такт: «отправь пакет»
    input  wire [7:0] cmd,
    input  wire [7:0] d0,
    input  wire [7:0] d1,
    output wire       tx,               // линия UART
    output wire       busy              // 1, пока идёт пакет
);
    localparam [1:0] T_IDLE = 2'd0,     // ждём start
                     T_SEND = 2'd1,     // отдаём байт k передатчику
                     T_WAIT = 2'd2;     // ждём, пока байт уйдёт

    reg [1:0] ts = T_IDLE;
    reg [2:0] k  = 3'd0;                // номер байта в пакете: 0…4
    reg [7:0] c  = 8'd0, a = 8'd0, b = 8'd0;   // запомненные cmd, d0, d1

    reg [7:0] byte_k;                   // НЕ регистр: какой байт отправлять
    always @(*) begin
        case (k)
            3'd0:    byte_k = 8'hA5;
            3'd1:    byte_k = c;
            3'd2:    byte_k = a;
            3'd3:    byte_k = b;
            default: byte_k = c ^ a ^ b;  // 4 — сумма
        endcase
    end

    wire u_busy;
    wire u_go = (ts == T_SEND) && !u_busy;     // импульс для uart_tx

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) utx0 (
        .clk(clk), .start(u_go), .data(byte_k), .tx(tx), .busy(u_busy)
    );

    always @(posedge clk) begin
        case (ts)
            T_IDLE: if (start) begin
                c  <= cmd;
                a  <= d0;
                b  <= d1;
                k  <= 3'd0;
                ts <= T_SEND;
            end
            T_SEND: if (u_go) ts <= T_WAIT;    // uart_tx взял байт
            T_WAIT: if (!u_busy) begin         // байт ушёл
                if (k == 3'd4) ts <= T_IDLE;
                else begin
                    k  <= k + 1'b1;
                    ts <= T_SEND;
                end
            end
            default: ts <= T_IDLE;
        endcase
    end

    assign busy = (ts != T_IDLE);
endmodule
