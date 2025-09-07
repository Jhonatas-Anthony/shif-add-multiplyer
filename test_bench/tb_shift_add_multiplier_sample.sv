// `timescale 1ns/1ps

module tb_shift_add_multiplier;

    // === Sinais da TB ===
    logic clk;
    logic rst;
    logic [7:0] multiplicand;
    logic [7:0] multiplier;
    logic [15:0] result;
    logic done;

    // === Instancia o DUT ===
    shift_add_multiplier uut (
                             .clk(clk), .rst(rst),
                             .multiplicand(multiplicand), .multiplier(multiplier),
                             .product(result), .done(done)
                         );

    // === Clock: período de 10ns ===
    initial
        clk = 0;
    always #5 clk = ~clk;

    // === Vetores de teste ===
    logic [7:0] test_a;
    logic [7:0] test_b;

    integer i;
    integer cycles;
    integer timeout;
    logic [15:0] expected;

    initial begin
        // Dump para waveform
        $dumpfile("multiplier_tb.vcd");
        $dumpvars(0, tb_shift_add_multiplier);

        // Preenche casos de teste
        test_a = 8'd2;
        test_b = 8'd3;     // 2*3 = 6

        // Loop de execução
        multiplicand = test_a;
        multiplier   = test_b;

        // Reset curto para iniciar operação
        rst = 1;
        @(posedge clk);
        rst = 0;

        cycles = 0;
        timeout = 200;
        while (!done && cycles < timeout) begin
            @(posedge clk);
            cycles++;
        end

        expected = multiplicand * multiplier;

        // === Impressão simplificada ===
        $display("--------------------------------------------------");
        $display("Test %0d: %0d x %0d", i, multiplicand, multiplier);
        $display("Result DUT = %0d (0x%0h), Expected = %0d (0x%0h)",
                 result, result, expected, expected);

        if (result === expected)
            $display("PASS in %0d cycles", cycles);
        else
            $display("FAIL in %0d cycles", cycles);

        $display("=== Todos os testes concluídos ===");
        #20 $finish;
    end

endmodule
