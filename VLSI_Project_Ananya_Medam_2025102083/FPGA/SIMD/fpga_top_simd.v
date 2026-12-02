// Top module for the Boolean board.
// It only connects the board (clock, switches, buttons, LEDs) to the SIMD_Adder in simd_design.v.
// The adder itself is NOT changed.
module fpga_top_simd #(parameter DIV = 25) (
    input clk,                 // 100 MHz clock from the board
    input [7:0] sw_a,          // a[7:0]  -> switches SW7..SW0
    input [7:0] sw_b,          // b[7:0]  -> switches SW15..SW8
    input btn_c0,              // BTN0: press once to toggle c0
    input btn_simd,            // BTN1: press once to toggle SIMD mode
    output [7:0] led_s,        // s[7:0]  -> LEDs LD7..LD0
    output led_cout_lo,        // Cout_lo -> LED LD8
    output led_cout,           // Cout    -> LED LD9
    output led_c0,             // shows c0   -> LED LD13
    output led_simd,           // shows mode -> LED LD14
    output led_clk             // slow clock -> LED LD15 (blinks)
);

    // Clock divider: 100 MHz / 2^26 = about 1.5 Hz, slow enough to see
    reg [DIV:0] count = 0;
    always @(posedge clk) begin
        count <= count + 1;
    end
    wire slow_clk = count[DIV];

    // Buttons: check them about 100 times a second (this ignores switch bounce),
    // and flip c0 / simd each time a button is pressed
    reg [19:0] tick = 0;
    reg btn_c0_old = 0, btn_simd_old = 0;
    reg c0 = 0, simd = 0;
    always @(posedge clk) begin
        tick <= tick + 1;
        if (tick == 0) begin
            btn_c0_old   <= btn_c0;
            btn_simd_old <= btn_simd;
            if (btn_c0 & ~btn_c0_old)     c0   <= ~c0;
            if (btn_simd & ~btn_simd_old) simd <= ~simd;
        end
    end

    // The 8-bit SIMD adder from simd_design.v
    SIMD_Adder adder (
        .clk(slow_clk),
        .c0(c0),
        .simd(simd),
        .a(sw_a),
        .b(sw_b),
        .s(led_s),
        .Cout_lo(led_cout_lo),
        .Cout(led_cout)
    );

    assign led_c0   = c0;
    assign led_simd = simd;
    assign led_clk  = slow_clk;

endmodule
