// Урок 15: ROM в блочной памяти BSRAM. Содержимое читается из файла .hex
// при сборке (и в симуляции). Чтение СИНХРОННОЕ: адрес, поданный перед
// фронтом такта, даёт данные на выходе q только после этого фронта —
// на такт позже. Именно такую память yosys кладёт в блок BSRAM.
module rom #(
    parameter integer AW    = 11,           // бит адреса
    parameter integer DW    = 8,            // бит в слове
    parameter integer DEPTH = 2048,         // слов в памяти (не больше 2^AW)
    parameter         FILE  = "font.hex"    // файл с содержимым, путь — от папки запуска
) (
    input  wire          clk,
    input  wire [AW-1:0] addr,
    output reg  [DW-1:0] q
);
    reg [DW-1:0] mem [0:DEPTH-1];

    initial $readmemh(FILE, mem);

    always @(posedge clk)
        q <= mem[addr];                     // данные — на следующем такте
endmodule
