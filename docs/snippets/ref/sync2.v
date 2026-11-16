// Справочник языка: синхронизатор из двух триггеров (урок 6) —
// маленький модуль, который generate размножает в gen.v.
module sync2 (
    input  wire clk,            // такт
    input  wire d,              // асинхронный вход (кнопка, вывод платы)
    output wire q               // тот же сигнал, но уже в домене clk
);
    reg meta = 1'b0, sync = 1'b0;

    always @(posedge clk) begin
        meta <= d;              // первый триггер может «задуматься» (метастабильность)
        sync <= meta;           // второй уже видит устойчивое значение
    end

    assign q = sync;
endmodule
