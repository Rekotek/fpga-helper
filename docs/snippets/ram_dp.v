// Урок 15: двухпортовая память в блочной памяти BSRAM.
// Порт записи работает от своего такта wclk, порт чтения — от своего rclk.
// Такты могут быть разными: каждый порт — обычная синхронная схема в своём
// домене, общая у них только сама ячейка памяти. Так память передаёт данные
// из одного тактового домена в другой.
module ram_dp #(
    parameter integer AW    = 12,           // бит адреса
    parameter integer DW    = 8,            // бит в слове
    parameter integer DEPTH = 3600,         // слов в памяти (не больше 2^AW)
    parameter         FILE  = "text.hex"    // начальное содержимое
) (
    input  wire          wclk,              // порт записи
    input  wire          we,                // 1 — записать wdata по адресу waddr
    input  wire [AW-1:0] waddr,
    input  wire [DW-1:0] wdata,
    input  wire          rclk,              // порт чтения
    input  wire [AW-1:0] raddr,
    output reg  [DW-1:0] q                  // данные — на следующем такте rclk
);
    reg [DW-1:0] mem [0:DEPTH-1];

    initial $readmemh(FILE, mem);

    always @(posedge wclk)
        if (we)
            mem[waddr] <= wdata;

    always @(posedge rclk)
        q <= mem[raddr];
endmodule
