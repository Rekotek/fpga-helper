// Урок 20: память программы и данных процессора в BSRAM.
// Слова по 32 бита, запись по байтам (we[0] — байт [7:0], ..., we[3] — [31:24]):
// команда sb процессора меняет один байт слова, sw — все четыре.
// Чтение синхронное, как у rom.v урока 15: адрес на этом такте — слово на следующем.
// Начальное содержимое — программа из файла FILE (делает makehex.py).
module ram32 #(
    parameter integer AW   = 11,            // бит адреса слова: 2^11 = 2048 слов = 8 КБ
    parameter         FILE = "prog.hex"     // программа: одно слово (8 hex-цифр) в строке
) (
    input  wire          clk,
    input  wire          en,                // 1 — обращение на этом такте
    input  wire [3:0]    we,                // какие байты записать (0000 — только чтение)
    input  wire [AW-1:0] addr,              // номер слова, а не байта
    input  wire [31:0]   wdata,
    output reg  [31:0]   q                  // слово — на следующем такте
);
    reg [31:0] mem [0:(1 << AW) - 1];

    initial $readmemh(FILE, mem);

    always @(posedge clk)
        if (en) begin
            if (we[0]) mem[addr][ 7: 0] <= wdata[ 7: 0];
            if (we[1]) mem[addr][15: 8] <= wdata[15: 8];
            if (we[2]) mem[addr][23:16] <= wdata[23:16];
            if (we[3]) mem[addr][31:24] <= wdata[31:24];
            q <= mem[addr];
        end
endmodule
