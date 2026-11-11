// Конечный автомат в двухблочном стиле: светофор КРАСНЫЙ → ЗЕЛЁНЫЙ → ЖЁЛТЫЙ.
// Блок 1 (always @(*)) решает, куда идти. Блок 2 (always @(posedge clk)) — память.
module fsm #(
    parameter integer CLK_HZ = 27_000_000
) (
    input  wire       clk,
    input  wire       rst,      // синхронный сброс (уже синхронизированный!)
    output reg  [2:0] light     // {красный, жёлтый, зелёный}, 1 = горит
);
    localparam [1:0] S_RED    = 2'd0,
                     S_GREEN  = 2'd1,
                     S_YELLOW = 2'd2;

    localparam integer SEC_LAST = CLK_HZ - 1;    // 1 с
    localparam integer W        = $clog2(SEC_LAST + 1);

    reg [1:0]   state = S_RED;
    reg [1:0]   next;           // НЕ триггер: присваивается в always @(*)
    reg [W-1:0] t = {W{1'b0}};  // таймер фазы
    wire        phase_end = (t == SEC_LAST);

    // Блок 1 — логика переходов: только =, у case есть default
    always @(*) begin
        next = state;                         // по умолчанию — остаёмся
        case (state)
            S_RED:    if (phase_end) next = S_GREEN;
            S_GREEN:  if (phase_end) next = S_YELLOW;
            S_YELLOW: if (phase_end) next = S_RED;
            default:  next = S_RED;           // «чужие» значения — на красный
        endcase
    end

    // Логика выходов: тоже always @(*) и default
    always @(*) begin
        case (state)
            S_RED:    light = 3'b100;
            S_GREEN:  light = 3'b001;
            S_YELLOW: light = 3'b010;
            default:  light = 3'b100;
        endcase
    end

    // Блок 2 — регистр состояния и таймер: только <=
    always @(posedge clk) begin
        if (rst) begin
            state <= S_RED;
            t     <= {W{1'b0}};
        end else begin
            state <= next;
            if (phase_end) t <= {W{1'b0}};
            else           t <= t + 1'b1;
        end
    end
endmodule
