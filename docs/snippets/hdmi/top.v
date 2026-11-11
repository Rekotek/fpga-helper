// Урок 13, практика 1: тестовая таблица 1280×720 на HDMI.
// Слева 8 цветных полос по 128 пикселей, справа серая шкала из 256 ступеней.
// Наша часть — генератор развёртки и цвет пикселя; dvi_tx — готовый передатчик.
module top (
    input  wire       clk,          // 27 МГц, вывод 4
    output wire [5:0] led,          // LED0…LED5, выводы 15…20, горят по нулю
    output wire       tmds_clk_p,   // HDMI, такт: выводы 33/34
    output wire       tmds_clk_n,
    output wire [2:0] tmds_d_p,     // HDMI, данные: 35/36, 37/38, 39/40
    output wire [2:0] tmds_d_n
);
    // ---------- Такты: 27 → rPLL 371,25 → CLKDIV 74,25 МГц ----------
    wire clk_x5, clk_pix, lock;

    pll pll0 (.clkin(clk), .clk_x5(clk_x5), .clk_pix(clk_pix), .lock(lock));

    // ---------- Сброс пиксельного домена до LOCK (урок 12) ----------
    reg lock_meta = 1'b0, lock_sync = 1'b0;

    always @(posedge clk_pix) begin
        lock_meta <= lock;
        lock_sync <= lock_meta;
    end

    wire rst = ~lock_sync;

    // ---------- Развёртка ----------
    wire [10:0] x;
    wire [9:0]  y;
    wire        hsync, vsync, de, frame;

    video_timing vt0 (
        .clk(clk_pix), .rst(rst),
        .x(x), .y(y), .hsync(hsync), .vsync(vsync), .de(de), .frame(frame)
    );

    // ---------- Цвет пикселя: функция от (x, y) ----------
    reg [7:0] r, g, b;

    always @(*) begin
        r = 8'd0; g = 8'd0; b = 8'd0;                   // по умолчанию — чёрный
        if (x < 11'd1024) begin
            case (x[9:7])                               // номер полосы 0…7
                3'd0: begin r = 8'd255; g = 8'd255; b = 8'd255; end   // белый
                3'd1: begin r = 8'd255; g = 8'd255;             end   // жёлтый
                3'd2: begin             g = 8'd255; b = 8'd255; end   // голубой
                3'd3: begin             g = 8'd255;             end   // зелёный
                3'd4: begin r = 8'd255;             b = 8'd255; end   // пурпурный
                3'd5: begin r = 8'd255;                         end   // красный
                3'd6: begin                         b = 8'd255; end   // синий
                default: ;                                            // 7 — чёрный
            endcase
        end else begin                                  // x = 1024…1279: x[7:0] = 0…255
            r = x[7:0]; g = x[7:0]; b = x[7:0];         // серая шкала
        end
    end

    // ---------- Передатчик ----------
    dvi_tx dvi0 (
        .clk_pix(clk_pix), .clk_x5(clk_x5), .rst(rst),
        .r(r), .g(g), .b(b), .hsync(hsync), .vsync(vsync), .de(de),
        .tmds_clk_p(tmds_clk_p), .tmds_clk_n(tmds_clk_n),
        .tmds_d_p(tmds_d_p), .tmds_d_n(tmds_d_n)
    );

    // ---------- «Кадры идут»: LED0 мигает раз в секунду (60 кадров) ----------
    reg [4:0] fcnt  = 5'd0;
    reg       blink = 1'b0;

    always @(posedge clk_pix) begin
        if (rst) begin
            fcnt  <= 5'd0;
            blink <= 1'b0;
        end else if (frame) begin
            if (fcnt == 5'd29) begin                    // 30 кадров = 0,5 с
                fcnt  <= 5'd0;
                blink <= ~blink;
            end else
                fcnt <= fcnt + 1'b1;
        end
    end

    assign led = ~{lock, 4'b0000, blink};   // LED5 — LOCK, LED0 — кадры идут
endmodule
