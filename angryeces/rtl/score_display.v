// Ticker-tape label for the 7 segment display
module score_ticker #(parameter TICK_CYCLES = 25000000) ( // 0.5 s at 50 MHz
    input wire clk,
    input wire enable,
    input wire [3:0] s2, s1, s0, // current score digits
    input wire [3:0] h2, h1, h0, // high score
    output wire [6:0] HEX5, HEX4, HEX3, HEX2, HEX1, HEX0
);
    localparam LEN = 28; // 22 characters + 6 blanks
    localparam NUM_DISPLAYS = 6;

    // 4-bit character codes
    localparam [3:0] S = 4'h5, C = 4'hC, O = 4'h0, E = 4'hE, I = 4'h1;
    localparam [3:0] R = 4'hA, H = 4'hB, BLANK = 4'hF;

    wire [LEN*4-1:0] message = {
        S, C, O, R, E, BLANK,
        s2, s1, s0, BLANK,
        H, I, BLANK,
        S, C, O, R, E, BLANK,
        h2, h1, h0,
        BLANK, BLANK, BLANK, BLANK, BLANK, BLANK
    };

    reg [25:0] tick_count = 26'd0;
    reg [4:0] offset = LEN - NUM_DISPLAYS; // start after blanks

    always @(posedge clk) begin
        if (!enable) begin
            tick_count <= 26'd0;
            offset <= LEN - NUM_DISPLAYS;
        end else if (tick_count == TICK_CYCLES - 1) begin
            tick_count <= 26'd0;
            offset <= (offset == LEN - 1) ? 5'd0 : offset + 5'd1;
        end else begin
            tick_count <= tick_count + 26'd1;
        end
    end

    wire [5:0] sum5 = offset + 6'd0; // HEX5
    wire [5:0] sum4 = offset + 6'd1; // HEX4
    wire [5:0] sum3 = offset + 6'd2; // HEX3
    wire [5:0] sum2 = offset + 6'd3; // HEX2
    wire [5:0] sum1 = offset + 6'd4; // HEX1
    wire [5:0] sum0 = offset + 6'd5; // HEX0

    wire [4:0] index5 = (sum5 >= LEN) ? sum5 - LEN : sum5[4:0];
    wire [4:0] index4 = (sum4 >= LEN) ? sum4 - LEN : sum4[4:0];
    wire [4:0] index3 = (sum3 >= LEN) ? sum3 - LEN : sum3[4:0];
    wire [4:0] index2 = (sum2 >= LEN) ? sum2 - LEN : sum2[4:0];
    wire [4:0] index1 = (sum1 >= LEN) ? sum1 - LEN : sum1[4:0];
    wire [4:0] index0 = (sum0 >= LEN) ? sum0 - LEN : sum0[4:0];

    // Assign the 4 bit code at each position
    wire [3:0] code5 = message[(LEN-1-index5)*4 +: 4];
    wire [3:0] code4 = message[(LEN-1-index4)*4 +: 4];
    wire [3:0] code3 = message[(LEN-1-index3)*4 +: 4];
    wire [3:0] code2 = message[(LEN-1-index2)*4 +: 4];
    wire [3:0] code1 = message[(LEN-1-index1)*4 +: 4];
    wire [3:0] code0 = message[(LEN-1-index0)*4 +: 4];

    // turn each code into 7seg
    code_to_7seg char5 (.code(code5), .HEX(HEX5));
    code_to_7seg char4 (.code(code4), .HEX(HEX4));
    code_to_7seg char3 (.code(code3), .HEX(HEX3));
    code_to_7seg char2 (.code(code2), .HEX(HEX2));
    code_to_7seg char1 (.code(code1), .HEX(HEX1));
    code_to_7seg char0 (.code(code0), .HEX(HEX0));
endmodule

// 4-bit code to 7 segment display
module code_to_7seg (code, HEX);
    input wire [3:0] code;
    output reg [6:0] HEX;

    always @* begin
        case (code)
            4'h0: HEX = 7'b1000000; // 0 and O
            4'h1: HEX = 7'b1111001; // 1 and I
            4'h2: HEX = 7'b0100100; // 2
            4'h3: HEX = 7'b0110000; // 3
            4'h4: HEX = 7'b0011001; // 4
            4'h5: HEX = 7'b0010010; // 5 and S
            4'h6: HEX = 7'b0000010; // 6
            4'h7: HEX = 7'b1111000; // 7
            4'h8: HEX = 7'b0000000; // 8
            4'h9: HEX = 7'b0010000; // 9
            4'hA: HEX = 7'b0101111; // r
            4'hB: HEX = 7'b0001001; // H
            4'hC: HEX = 7'b1000110; // C
            4'hE: HEX = 7'b0000110; // E
            default: HEX = 7'b1111111; // blank
        endcase
    end
endmodule