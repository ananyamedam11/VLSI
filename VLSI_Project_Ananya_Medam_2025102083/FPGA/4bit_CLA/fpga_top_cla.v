// Top module for the Boolean board.
// It only connects the board (clock, switches, LEDs) to the CLA_Adder in design.v.
// The adder itself is NOT changed.
module fpga_top_cla (
    input clk,                 // 100 MHz clock from the board
    input [3:0] sw_a,          // a[3:0]  -> switches SW3..SW0
    input [3:0] sw_b,          // b[3:0]  -> switches SW7..SW4
    input sw_c0,               // c0      -> switch SW8
    output [3:0] led_s,        // s[3:0]  -> LEDs LD3..LD0
    output led_cout,           // Cout    -> LED LD4
    output led_clk             // slow clock -> LED LD15 (blinks)
);

    // Clock divider: 100 MHz / 2^26 = about 1.5 Hz, slow enough to see
    reg [25:0] count = 0;
    always @(posedge clk) begin
        count <= count + 1;
    end
    wire slow_clk = count[25];

    // The 4-bit CLA from design.v
    CLA_Adder adder (
        .clk(slow_clk),
        .c0(sw_c0),
        .a(sw_a),
        .b(sw_b),
        .s(led_s),
        .Cout(led_cout)
    );

    assign led_clk = slow_clk;

endmodule
