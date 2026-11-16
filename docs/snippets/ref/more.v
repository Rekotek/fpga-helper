// Справочник языка: конструкции, которых нет в уроках, но которые встречаются
// в чужом коде (примеры Sipeed, GitHub): +:, casez, асинхронный сброс, $clog2.
// Модуль собран только для проверки (симуляция + синтез).
module more #(
    parameter integer DEPTH = 10    // сколько тактов считает счётчик
) (
    input  wire        clk,         // 27 МГц, вывод 4
    input  wire        rst,         // 1 = сброс (для примера асинхронного сброса)
    input  wire [31:0] word,        // 32-битное слово
    input  wire [1:0]  k,           // номер байта в слове
    input  wire [3:0]  req,         // запросы: бит 3 главнее всех
    output wire [7:0]  byte_k,      // k-й байт слова
    output reg  [1:0]  who,         // номер старшего запроса
    output reg         any,         // есть хоть один запрос
    output reg  [3:0]  cnt_a,       // счётчик с асинхронным сбросом
    output wire        last         // 1 на последнем такте счётчика
);
    // #region partsel
    assign byte_k = word[8*k +: 8];     // 8 бит, начиная с бита 8*k (вверх)
    // то же самое сверху вниз:  word[8*k + 7 -: 8]
    // #endregion partsel

    // #region casez
    always @(*) begin
        any = 1'b1;
        casez (req)                     // ? в образце = «этот бит не важен»
            4'b1???: who = 2'd3;
            4'b01??: who = 2'd2;
            4'b001?: who = 2'd1;
            4'b0001: who = 2'd0;
            default: begin who = 2'd0; any = 1'b0; end
        endcase
    end
    // #endregion casez

    // #region clog2
    localparam integer W = $clog2(DEPTH);   // 10 значений (0…9) → 4 бита
    reg [W-1:0] cnt = {W{1'b0}};

    always @(posedge clk)
        cnt <= (cnt == DEPTH - 1) ? {W{1'b0}} : cnt + 1'b1;

    assign last = (cnt == DEPTH - 1);
    // #endregion clog2

    // #region areset
    always @(posedge clk or posedge rst) begin  // rst в списке: сброс без такта
        if (rst) cnt_a <= 4'd0;                 // первой веткой — всегда сброс
        else     cnt_a <= cnt_a + 1'b1;
    end
    // #endregion areset
endmodule
