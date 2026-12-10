// EEE411
// Modified SAP-1 with Shift
// Name: Tirtha Nag   ID: 23121060

// full adder 
module full_adder(input a, b, cin, output sum, cout);
    wire ab_xor, aandb, cin_and_xor;
    xor (ab_xor, a, b);
    xor (sum, ab_xor, cin);
    and (aandb, a, b);
    and (cin_and_xor, cin, ab_xor);
    or  (cout, aandb, cin_and_xor);
endmodule

//  2:1 Mux 
module mux2(input in0, in1, sel, output out);
    wire nsel, a0, a1;
    not (nsel, sel);
    and (a0, in0, nsel);
    and (a1, in1, sel);
    or  (out, a0, a1);
endmodule

// D-Latch with async active-high reset
module d_latch_reset(input d, en, reset, output q, qbar);
    wire dn, nreset, s_raw, r_raw, s, r;
    not  (dn, d);
    not  (nreset, reset);
    nand (s_raw, d, en);
    nand (r_raw, dn, en);
    or   (s, s_raw, reset);
    and  (r, r_raw, nreset);
    nand (q, s, qbar);
    nand (qbar, r, q);
endmodule

//  Master slave D Flip-Flop 
module d_ff_reset(input d, clk, reset, output q);
    wire clkn, qm;
    not (clkn, clk);
    d_latch_reset master (.d(d),  .en(clkn), .reset(reset), .q(qm), .qbar());
    d_latch_reset slave  (.d(qm), .en(clk),  .reset(reset), .q(q),  .qbar());
endmodule

//  Loadable Register Bit 
module reg_bit(input clk, reset, load, input d, output q);
    wire muxed;
    mux2      M  (.in0(q), .in1(d), .sel(load), .out(muxed));
    d_ff_reset FF(.d(muxed), .clk(clk), .reset(reset), .q(q));
endmodule

//  8-bit Adder/Subtractor 
module adder8(input [7:0] a, b, input su, output [7:0] sum, output cout);
    wire [7:0] bin;
    wire [8:0] c;
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: xorb
            xor (bin[i], b[i], su);
        end
    endgenerate
    assign c[0] = su;
    generate
        for (i = 0; i < 8; i = i + 1) begin: fa
            full_adder FA(.a(a[i]), .b(bin[i]), .cin(c[i]), .sum(sum[i]), .cout(c[i+1]));
        end
    endgenerate
    assign cout = c[8];
endmodule

// Shift-Mux Network 
module shifter8(input [7:0] sum, input [7:0] a, input shf, shr, output [7:0] y);
    wire [7:0] upper;
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: umux
            if (i == 0)
                mux2 U(.in0(1'b0), .in1(a[1]), .sel(shr), .out(upper[0]));
            else if (i == 7)
                mux2 U(.in0(a[6]), .in1(1'b0), .sel(shr), .out(upper[7]));
            else
                mux2 U(.in0(a[i-1]), .in1(a[i+1]), .sel(shr), .out(upper[i]));
        end
    endgenerate
    generate
        for (i = 0; i < 8; i = i + 1) begin: lmux
            mux2 L(.in0(sum[i]), .in1(upper[i]), .sel(shf), .out(y[i]));
        end
    endgenerate
endmodule

module alu_mux(input [7:0] a, b, input su, shf, shr, output [7:0] y);
    wire [7:0] sum;
    wire cout;
    adder8   ADD8(.a(a), .b(b), .su(su), .sum(sum), .cout(cout));
    shifter8 SH8 (.sum(sum), .a(a), .shf(shf), .shr(shr), .y(y));
endmodule

//  Instruction Decoder 
module instruction_decoder (
    input  wire I3, I2, I1, I0,
    output wire LDA, ADD, SUB, SHL, SHR_op, OUTI, HLTI
);
    wire nI3, nI2, nI1, nI0;
    not (nI3, I3);
    not (nI2, I2);
    not (nI1, I1);
    not (nI0, I0);
    and (LDA,    nI3, nI2, nI1, nI0);
    and (ADD,    nI3, nI2, nI1,  I0);
    and (SUB,    nI3, nI2,  I1, nI0);
    and (SHL,    nI3, nI2,  I1,  I0);
    and (SHR_op, nI3,  I2, nI1, nI0);
    and (OUTI,    I3,  I2,  I1, nI0);
    and (HLTI,    I3,  I2,  I1,  I0);
endmodule

//  Control Matrix 
module control_matrix (
    input  wire T1, T2, T3, T4, T5, T6,
    input  wire LDA, ADD, SUB, SHL, SHR_op, OUTI, HLTI,
    output wire Cp, Ep, Lm, CE, Li, Ei, La, Ea, Su, Eu, Lb, Lo, SHF, SHR,
    output wire Hlt, cycle_end
);
    wire ldaAddSub; or (ldaAddSub, LDA, ADD, SUB);
    wire shlShr;    or (shlShr, SHL, SHR_op);
    wire addSub;    or (addSub, ADD, SUB);
    buf (Ep, T1);
    buf (Cp, T2);
    wire lm_t4; and (lm_t4, T4, ldaAddSub); or (Lm, T1, lm_t4);
    wire ce_t5; and (ce_t5, T5, ldaAddSub); or (CE, T3, ce_t5);
    buf (Li, T3);
    and (Ei, T4, ldaAddSub);
    wire la1, la2, la3, la4;
    and (la1, T5, LDA); and (la2, T6, ADD); and (la3, T6, SUB); and (la4, T4, shlShr);
    or  (La, la1, la2, la3, la4);
    and (Ea, T4, OUTI);
    and (Su, T6, SUB);
    wire eu1, eu2;
    and (eu1, T6, addSub); and (eu2, T4, shlShr);
    or  (Eu, eu1, eu2);
    and (Lb, T5, addSub);
    and (Lo, T4, OUTI);
    and (SHF, T4, shlShr);
    and (SHR, T4, SHR_op);
    and (Hlt, T4, HLTI);
    wire ce1, ce2, ce3, t4term;
    and (ce1, T5, LDA);
    and (ce2, T6, addSub);
    or  (t4term, SHL, SHR_op, OUTI, HLTI);
    and (ce3, T4, t4term);
    or  (cycle_end, ce1, ce2, ce3);
endmodule

module controller_sequencer (
    input  wire I3, I2, I1, I0,
    input  wire T1, T2, T3, T4, T5, T6,
    output wire Cp, Ep, Lm, CE, Li, Ei, La, Ea, Su, Eu, Lb, Lo, SHF, SHR,
    output wire Hlt, cycle_end
);
    wire LDA, ADD, SUB, SHL, SHR_op, OUTI, HLTI;
    instruction_decoder u_decoder (
        .I3(I3), .I2(I2), .I1(I1), .I0(I0),
        .LDA(LDA), .ADD(ADD), .SUB(SUB), .SHL(SHL), .SHR_op(SHR_op),
        .OUTI(OUTI), .HLTI(HLTI)
    );
    control_matrix u_matrix (
        .T1(T1), .T2(T2), .T3(T3), .T4(T4), .T5(T5), .T6(T6),
        .LDA(LDA), .ADD(ADD), .SUB(SUB), .SHL(SHL), .SHR_op(SHR_op),
        .OUTI(OUTI), .HLTI(HLTI),
        .Cp(Cp), .Ep(Ep), .Lm(Lm), .CE(CE), .Li(Li), .Ei(Ei),
        .La(La), .Ea(Ea), .Su(Su), .Eu(Eu), .Lb(Lb), .Lo(Lo),
        .SHF(SHF), .SHR(SHR), .Hlt(Hlt), .cycle_end(cycle_end)
    );
endmodule

//  Ring Counter 
module ring_counter(
    input  wire clk, reset, hold, cycle_end,
    output wire T1, T2, T3, T4, T5, T6
);
    wire t0, t1, t2;
    wire inc0, inc1, inc2, c0, c1;
    wire stage1_0, stage1_1, stage1_2;
    wire next0, next1, next2;
    not (inc0, t0);
    assign c0 = t0;
    xor (inc1, t1, c0);
    and (c1, t1, c0);
    xor (inc2, t2, c1);
    mux2 S1_0(.in0(inc0), .in1(1'b0), .sel(cycle_end), .out(stage1_0));
    mux2 S1_1(.in0(inc1), .in1(1'b0), .sel(cycle_end), .out(stage1_1));
    mux2 S1_2(.in0(inc2), .in1(1'b0), .sel(cycle_end), .out(stage1_2));
    mux2 S2_0(.in0(stage1_0), .in1(t0), .sel(hold), .out(next0));
    mux2 S2_1(.in0(stage1_1), .in1(t1), .sel(hold), .out(next1));
    mux2 S2_2(.in0(stage1_2), .in1(t2), .sel(hold), .out(next2));
    reg_bit B0(.clk(clk), .reset(reset), .load(1'b1), .d(next0), .q(t0));
    reg_bit B1(.clk(clk), .reset(reset), .load(1'b1), .d(next1), .q(t1));
    reg_bit B2(.clk(clk), .reset(reset), .load(1'b1), .d(next2), .q(t2));
    wire nt0, nt1, nt2;
    not (nt0, t0); not (nt1, t1); not (nt2, t2);
    and (T1, nt2, nt1, nt0);
    and (T2, nt2, nt1,  t0);
    and (T3, nt2,  t1, nt0);
    and (T4, nt2,  t1,  t0);
    and (T5,  t2, nt1, nt0);
    and (T6,  t2, nt1,  t0);
endmodule

//  Program Counter 
module program_counter(input clk, reset, Cp, output wire [3:0] count);
    wire inc0, inc1, inc2, inc3, c0, c1, c2;
    not (inc0, count[0]);
    assign c0 = count[0];
    xor (inc1, count[1], c0);
    and (c1, count[1], c0);
    xor (inc2, count[2], c1);
    and (c2, count[2], c1);
    xor (inc3, count[3], c2);
    reg_bit B0(.clk(clk), .reset(reset), .load(Cp), .d(inc0), .q(count[0]));
    reg_bit B1(.clk(clk), .reset(reset), .load(Cp), .d(inc1), .q(count[1]));
    reg_bit B2(.clk(clk), .reset(reset), .load(Cp), .d(inc2), .q(count[2]));
    reg_bit B3(.clk(clk), .reset(reset), .load(Cp), .d(inc3), .q(count[3]));
endmodule

//  MAR (gate-level) 
module mar_reg(input clk, reset, Lm, input [3:0] d, output wire [3:0] q);
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin: bit
            reg_bit RB(.clk(clk), .reset(reset), .load(Lm), .d(d[i]), .q(q[i]));
        end
    endgenerate
endmodule

//  4-to-16 Decoder 
module decoder4to16(input [3:0] a, output wire [15:0] y);
    wire na3, na2, na1, na0;
    not (na3, a[3]); not (na2, a[2]); not (na1, a[1]); not (na0, a[0]);
    and (y[0],  na3, na2, na1, na0);
    and (y[1],  na3, na2, na1,  a[0]);
    and (y[2],  na3, na2,  a[1], na0);
    and (y[3],  na3, na2,  a[1],  a[0]);
    and (y[4],  na3,  a[2], na1, na0);
    and (y[5],  na3,  a[2], na1,  a[0]);
    and (y[6],  na3,  a[2],  a[1], na0);
    and (y[7],  na3,  a[2],  a[1],  a[0]);
    and (y[8],   a[3], na2, na1, na0);
    and (y[9],   a[3], na2, na1,  a[0]);
    and (y[10],  a[3], na2,  a[1], na0);
    and (y[11],  a[3], na2,  a[1],  a[0]);
    and (y[12],  a[3],  a[2], na1, na0);
    and (y[13],  a[3],  a[2], na1,  a[0]);
    and (y[14],  a[3],  a[2],  a[1], na0);
    and (y[15],  a[3],  a[2],  a[1],  a[0]);
endmodule

//  RAM (16 x 8) 
module ram_mem (
    input  wire mem_reset,
    input  wire [3:0] addr,
    output wire [7:0] dout,
    input  wire wr_en,
    input  wire [3:0] wr_addr,
    input  wire [7:0] wr_data
);
    wire [15:0] read_sel, write_sel, cell_en;
    wire [127:0] cell_q;
    decoder4to16 RD (.a(addr),    .y(read_sel));
    decoder4to16 WR (.a(wr_addr), .y(write_sel));
    genvar w, b;
    generate
        for (w = 0; w < 16; w = w + 1) begin: word_gen
            and (cell_en[w], write_sel[w], wr_en);
            for (b = 0; b < 8; b = b + 1) begin: bit_gen
                d_latch_reset CELL (
                    .d(wr_data[b]), .en(cell_en[w]), .reset(mem_reset),
                    .q(cell_q[w*8+b]), .qbar()
                );
                bufif1 RDBUF (dout[b], cell_q[w*8+b], read_sel[w]);
            end
        end
    endgenerate
endmodule

//  Instruction Register  
module instr_reg(input clk, reset, Li, input [7:0] d, output wire [7:0] q);
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: bit
            reg_bit RB(.clk(clk), .reset(reset), .load(Li), .d(d[i]), .q(q[i]));
        end
    endgenerate
endmodule

//  Accumulator 
module accumulator(input clk, reset, La, input [7:0] d, output wire [7:0] q);
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: bit
            reg_bit RB(.clk(clk), .reset(reset), .load(La), .d(d[i]), .q(q[i]));
        end
    endgenerate
endmodule

//  B Register  
module b_register(input clk, reset, Lb, input [7:0] d, output wire [7:0] q);
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: bit
            reg_bit RB(.clk(clk), .reset(reset), .load(Lb), .d(d[i]), .q(q[i]));
        end
    endgenerate
endmodule

//  Output Register 
module output_register(input clk, reset, Lo, input [7:0] d, output wire [7:0] q);
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin: bit
            reg_bit RB(.clk(clk), .reset(reset), .load(Lo), .d(d[i]), .q(q[i]));
        end
    endgenerate
endmodule

//  Top-level SAP-1 CPU 
module SAP_1 (
    input  wire clk, reset, mem_reset,
    input  wire wr_en,
    input  wire [3:0] wr_addr,
    input  wire [7:0] wr_data,
    output wire [7:0] w_bus,
    output wire [7:0] acc_out,
    output wire [7:0] out_reg,
    output wire       hlt
);
    wire Cp, Ep, Lm, CE, Li, Ei, La, Ea, Su, Eu, Lb, Lo, SHF, SHR, cycle_end;
    wire T1, T2, T3, T4, T5, T6;
    wire [3:0] pc_out, mar_out;
    wire [7:0] ram_out, ir_out, b_out, alu_out;
    wire Hlt_w;
    assign hlt = Hlt_w;

    ring_counter RC (
        .clk(clk), .reset(reset), .hold(Hlt_w), .cycle_end(cycle_end),
        .T1(T1), .T2(T2), .T3(T3), .T4(T4), .T5(T5), .T6(T6)
    );

    controller_sequencer CU (
        .I3(ir_out[7]), .I2(ir_out[6]), .I1(ir_out[5]), .I0(ir_out[4]),
        .T1(T1), .T2(T2), .T3(T3), .T4(T4), .T5(T5), .T6(T6),
        .Cp(Cp), .Ep(Ep), .Lm(Lm), .CE(CE), .Li(Li), .Ei(Ei),
        .La(La), .Ea(Ea), .Su(Su), .Eu(Eu), .Lb(Lb), .Lo(Lo),
        .SHF(SHF), .SHR(SHR), .Hlt(Hlt_w), .cycle_end(cycle_end)
    );

    wire [7:0] pc_ext = {4'b0, pc_out};
    wire [7:0] ir_ext = {4'b0, ir_out[3:0]};
    genvar k;
    generate
        for (k = 0; k < 8; k = k + 1) begin: bus_driver
            bufif1 (w_bus[k], pc_ext[k],  Ep);
            bufif1 (w_bus[k], ram_out[k], CE);
            bufif1 (w_bus[k], ir_ext[k],  Ei);
            bufif1 (w_bus[k], acc_out[k], Ea);
            bufif1 (w_bus[k], alu_out[k], Eu);
        end
    endgenerate

    program_counter PC_I  (.clk(clk), .reset(reset), .Cp(Cp), .count(pc_out));
    mar_reg         MAR_I (.clk(clk), .reset(reset), .Lm(Lm), .d(w_bus[3:0]), .q(mar_out));
    ram_mem RAM_I (
        .mem_reset(mem_reset), .addr(mar_out), .dout(ram_out),
        .wr_en(wr_en), .wr_addr(wr_addr), .wr_data(wr_data)
    );
    instr_reg       IR_I  (.clk(clk), .reset(reset), .Li(Li), .d(w_bus), .q(ir_out));
    accumulator     ACC_I (.clk(clk), .reset(reset), .La(La), .d(w_bus), .q(acc_out));
    b_register      B_I   (.clk(clk), .reset(reset), .Lb(Lb), .d(w_bus), .q(b_out));
    alu_mux         ALU_I (.a(acc_out), .b(b_out), .su(Su), .shf(SHF), .shr(SHR), .y(alu_out));
    output_register OUT_I (.clk(clk), .reset(reset), .Lo(Lo), .d(w_bus), .q(out_reg));
endmodule
