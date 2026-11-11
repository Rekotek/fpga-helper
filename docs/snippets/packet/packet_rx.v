// Урок 16: приёмник пакета. Пакет — 5 байтов:
//   A5 (метка) · команда · d0 · d1 · сумма = команда ^ d0 ^ d1
// Байты приходят от uart_rx. Пока нет метки, байты пропускаем (так автомат
// находит начало пакета после помехи). Сумма сошлась — valid на один такт,
// не сошлась — bad на один такт, и пакет выбрасываем.
module packet_rx (
    input  wire       clk,
    input  wire [7:0] byte_in,          // байт от uart_rx
    input  wire       byte_ok,          // 1 на такт: байт принят
    output reg  [7:0] cmd   = 8'd0,     // команда: 'N', 'M', …
    output reg  [7:0] d0    = 8'd0,     // данные: для 'M' — строка
    output reg  [7:0] d1    = 8'd0,     //         для 'M' — столбец
    output reg        valid = 1'b0,     // 1 на такт: пакет цел
    output reg        bad   = 1'b0      // 1 на такт: сумма не сошлась
);
    localparam [7:0] MARK = 8'hA5;      // 1010 0101 — редкий байт в данных

    localparam [2:0] P_MARK = 3'd0,     // ждём метку
                     P_CMD  = 3'd1,     // ждём команду
                     P_D0   = 3'd2,
                     P_D1   = 3'd3,
                     P_SUM  = 3'd4;     // ждём сумму и проверяем

    reg [2:0] st = P_MARK;

    always @(posedge clk) begin
        valid <= 1'b0;                  // по умолчанию — импульсов нет
        bad   <= 1'b0;
        if (byte_ok) begin
            case (st)
                P_MARK: if (byte_in == MARK) st <= P_CMD;   // остальное — мимо
                P_CMD:  begin cmd <= byte_in; st <= P_D0; end
                P_D0:   begin d0  <= byte_in; st <= P_D1; end
                P_D1:   begin d1  <= byte_in; st <= P_SUM; end
                P_SUM:  begin
                    if (byte_in == (cmd ^ d0 ^ d1)) valid <= 1'b1;
                    else                            bad   <= 1'b1;
                    st <= P_MARK;
                end
                default: st <= P_MARK;
            endcase
        end
    end
endmodule
