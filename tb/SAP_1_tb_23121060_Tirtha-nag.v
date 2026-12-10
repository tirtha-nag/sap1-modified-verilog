// EEE 411
// Testbench for Modified SAP-1 (with full diagnostic monitoring)
// Name: Tirtha Nag   ID: 23121060

module SAP1_tb;

    reg clk, reset, mem_reset;
    reg wr_en;
    reg [3:0] wr_addr;
    reg [7:0] wr_data;
    wire [7:0] w_bus, acc_out, out_reg;
    wire hlt;

    SAP_1 dut (
        .clk(clk), .reset(reset), .mem_reset(mem_reset),
        .wr_en(wr_en), .wr_addr(wr_addr), .wr_data(wr_data),
        .w_bus(w_bus), .acc_out(acc_out), .out_reg(out_reg), .hlt(hlt)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // write one byte into RAM through the gate-level write port
    task write_mem(input [3:0] a, input [7:0] d);
        begin
            wr_addr = a;
            wr_data = d;
            wr_en   = 1;
            #10;
            wr_en   = 0;
            #2;
        end
    endtask

    // Reset, preload program, then release CPU
    // Program: exercises LDA, ADD, SHL, SHR, SUB, OUT, HLT
    // Addr  Instruction     Expected running total in A
    //  0    LDA 12          A = 5
    //  1    ADD 13          A = 5 + 3 = 8
    //  2    SHL             A = 8  << 1 = 16
    //  3    SHR             A = 16 >> 1 = 8
    //  4    SUB 13          A = 8 - 3  = 5
    //  5    OUT             out_reg = 5
    //  6    HLT
    // 12    data = 5
    // 13    data = 3
    initial begin
        reset     = 1;
        mem_reset = 1;
        wr_en     = 0;
        wr_addr   = 0;
        wr_data   = 0;
        #12;

        mem_reset = 0;

        write_mem(0,  8'b0000_1100); // LDA 12
        write_mem(1,  8'b0001_1101); // ADD 13
        write_mem(2,  8'b0011_0000); // SHL
        write_mem(3,  8'b0100_0000); // SHR
        write_mem(4,  8'b0010_1101); // SUB 13
        write_mem(5,  8'b1110_0000); // OUT
        write_mem(6,  8'b1111_0000); // HLT
        write_mem(12, 8'b0000_0101); // data = 5
        write_mem(13, 8'b0000_0011); // data = 3

        #10;
        reset = 0;
    end

    // ---- Full diagnostic monitor: T-states, PC, MAR, control signals ----
    initial begin
        $display("=========================================================");
        $display(" Modified SAP-1 - DIAGNOSTIC Run Log");
        $display(" Name: Tirtha Nag   ID: 23121060");
        $display("=========================================================");
        $display("time\tPC\tMAR\tT654321\tCp\tLm\tCE\tLi\tIR\t\tACC");
        $monitor("%0t\t%0d\t%0d\t%b%b%b%b%b%b\t%b\t%b\t%b\t%b\t%b\t%b",
                  $time, dut.pc_out, dut.mar_out,
                  dut.T6, dut.T5, dut.T4, dut.T3, dut.T2, dut.T1,
                  dut.Cp, dut.Lm, dut.CE, dut.Li,
                  dut.ir_out, acc_out);
    end

    // End simulation
    initial begin
        #900 $finish;
    end

endmodule
