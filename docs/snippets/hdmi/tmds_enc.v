// Урок 13: кодер TMDS — 8 бит цвета → 10 бит для линии (DVI 1.0, раздел 3.2.2,
// рисунок 3-5). Часть готового передатчика dvi_tx: разбираем в занятии 4.
// Шаг 1: 8 бит → 9 (XOR или XNOR соседних битов — меньше переключений на линии).
// Шаг 2: 9 → 10 (инвертировать или нет — чтобы единиц и нулей было поровну).
// В гашении (de = 0) вместо цвета — одно из четырёх служебных слов: c = {c1, c0}.
module tmds_enc (
    input  wire       clk,              // пиксельный такт
    input  wire       rst,
    input  wire [7:0] d,                // цвет
    input  wire [1:0] c,                // служебные биты {c1, c0} (в канале синего — {vsync, hsync})
    input  wire       de,               // 1 — передаём цвет, 0 — служебное слово
    output reg  [9:0] q = 10'd0         // 10 бит на линию, первым уходит q[0]
);
    integer i, j;

    // ---------- Шаг 1: 8 → 9 бит ----------
    reg [3:0] n1d;                      // сколько единиц в d
    always @(*) begin
        n1d = 4'd0;
        for (i = 0; i < 8; i = i + 1)
            n1d = n1d + d[i];
    end

    wire use_xnor = (n1d > 4'd4) || (n1d == 4'd4 && d[0] == 1'b0);

    reg [8:0] qm;
    always @(*) begin
        qm[0] = d[0];
        for (j = 1; j < 8; j = j + 1)
            qm[j] = use_xnor ? ~(qm[j-1] ^ d[j]) : (qm[j-1] ^ d[j]);
        qm[8] = ~use_xnor;              // 1 — XOR, 0 — XNOR (приёмнику нужно знать)
    end

    // ---------- Шаг 2: 9 → 10 бит, баланс единиц и нулей ----------
    wire [3:0] n1q = qm[0] + qm[1] + qm[2] + qm[3] + qm[4] + qm[5] + qm[6] + qm[7];
    wire signed [5:0] bal  = $signed({1'b0, n1q, 1'b0}) - 6'sd8;  // единиц − нулей в qm[7:0]
    wire signed [5:0] two8 = qm[8]  ? 6'sd2 : 6'sd0;
    wire signed [5:0] twon = !qm[8] ? 6'sd2 : 6'sd0;

    reg signed [5:0] cnt = 6'sd0;       // перекос: сколько единиц уже «лишних» на линии

    always @(posedge clk) begin
        if (rst) begin
            q   <= 10'b1101010100;      // служебное слово «hsync = 0, vsync = 0»
            cnt <= 6'sd0;
        end else if (!de) begin
            cnt <= 6'sd0;
            case (c)
                2'b00:   q <= 10'b1101010100;
                2'b01:   q <= 10'b0010101011;
                2'b10:   q <= 10'b0101010100;
                default: q <= 10'b1010101011;
            endcase
        end else if (cnt == 6'sd0 || bal == 6'sd0) begin
            q   <= {~qm[8], qm[8], qm[8] ? qm[7:0] : ~qm[7:0]};
            cnt <= qm[8] ? cnt + bal : cnt - bal;
        end else if ((cnt > 6'sd0 && bal > 6'sd0) || (cnt < 6'sd0 && bal < 6'sd0)) begin
            q   <= {1'b1, qm[8], ~qm[7:0]};             // перекос растёт — инвертируем
            cnt <= cnt + two8 - bal;
        end else begin
            q   <= {1'b0, qm[8], qm[7:0]};
            cnt <= cnt - twon + bal;
        end
    end
endmodule
