// 8-bit Kogge–Stone Prefix Adder with carry-in (cin) and carry-out (cout)
// Verilog-2001 compatible (works with Icarus Verilog)

`timescale 1ns/1ps
module prefix_adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       cin,
    output wire [7:0] sum,
    output wire       cout
);
    // Bitwise propagate & generate
    wire [7:0] p = a ^ b;
    wire [7:0] g = a & b;

    // Stage 1: span 1 (combine i with i-1)
    wire [7:0] G1, P1;
    assign G1[0] = g[0];
    assign P1[0] = p[0];
    genvar i;
    generate
        for (i = 1; i < 8; i = i + 1) begin : stage1
            assign G1[i] = g[i] | (p[i] & g[i-1]);
            assign P1[i] = p[i] & p[i-1];
        end
    endgenerate

    // Stage 2: span 2 (combine i with i-2)
    wire [7:0] G2, P2;
    assign G2[0] = G1[0];
    assign P2[0] = P1[0];
    assign G2[1] = G1[1];
    assign P2[1] = P1[1];
    generate
        for (i = 2; i < 8; i = i + 1) begin : stage2
            assign G2[i] = G1[i] | (P1[i] & G1[i-2]);
            assign P2[i] = P1[i] & P1[i-2];
        end
    endgenerate

    // Stage 3: span 4 (combine i with i-4)
    wire [7:0] G3, P3;
    assign G3[0] = G2[0];
    assign P3[0] = P2[0];
    assign G3[1] = G2[1];
    assign P3[1] = P2[1];
    assign G3[2] = G2[2];
    assign P3[2] = P2[2];
    assign G3[3] = G2[3];
    assign P3[3] = P2[3];
    generate
        for (i = 4; i < 8; i = i + 1) begin : stage3
            assign G3[i] = G2[i] | (P2[i] & G2[i-4]);
            assign P3[i] = P2[i] & P2[i-4];
        end
    endgenerate

    // Full-prefix (over bits [k:0]) pairs for carry computation:
    //  k=0   -> use (g[0], p[0])
    //  k=1   -> use (G1[1], P1[1])
    //  k=2,3 -> use (G2[k], P2[k])
    //  k=4..7-> use (G3[k], P3[k])

    // Carry array c[i] = carry into bit i (c[0] = cin)
    wire [8:0] c;
    assign c[0] = cin;

    // carry into bit 1 depends on prefix over [0:0]
    assign c[1] = g[0]     | (p[0]     & cin);
    // carry into bit 2 depends on prefix over [1:0]
    assign c[2] = G1[1]    | (P1[1]    & cin);
    // carry into bits 3..4 use stage2 full-prefix
    assign c[3] = G2[2]    | (P2[2]    & cin);
    assign c[4] = G2[3]    | (P2[3]    & cin);
    // carry into bits 5..8 use stage3 full-prefix
    assign c[5] = G3[4]    | (P3[4]    & cin);
    assign c[6] = G3[5]    | (P3[5]    & cin);
    assign c[7] = G3[6]    | (P3[6]    & cin);
    assign c[8] = G3[7]    | (P3[7]    & cin);  // final carry-out

    // Sums
    assign sum  = p ^ c[7:0];
    assign cout = c[8];

endmodule
