`timescale 1ns/1ps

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
    initial clk = 0;
    always #5 clk = ~clk;

    // === Vetores de teste ===
    // Adicionei casos extras (1x1, potências de 2, overflow, etc.)
    logic [7:0] test_a [0:7];
    logic [7:0] test_b [0:7];

    integer i;
    integer cycles;
    integer timeout;
    logic [15:0] expected;

    initial begin
        // Dump para waveform
        $dumpfile("multiplier_tb.vcd");
        $dumpvars(0, tb_shift_add_multiplier);

        // Preenche casos de teste
        test_a[0] = 8'd3;    test_b[0] = 8'd5;     // 3*5 = 15
        test_a[1] = 8'd10;   test_b[1] = 8'd12;    // 120
        test_a[2] = 8'd127;  test_b[2] = 8'd201;   // valor alto
        test_a[3] = 8'd255;  test_b[3] = 8'd255;   // saturado (máximo)
        test_a[4] = 8'd0;    test_b[4] = 8'd123;   // multiplicando zero
        test_a[5] = 8'd13;   test_b[5] = 8'd11;    // aleatório
        test_a[6] = 8'd1;    test_b[6] = 8'd1;     // mínimo válido
        test_a[7] = 8'd16;   test_b[7] = 8'd8;     // potência de 2 → 128

        // Loop de execução
        for (i = 0; i < 8; i = i + 1) begin
            multiplicand = test_a[i];
            multiplier   = test_b[i];

            // Reset curto para iniciar operação
            rst = 1;
            @(posedge clk);
            rst = 0;

            // Aguarda término da multiplicação ou timeout
            cycles = 0;
            timeout = 200;
            while (!done && cycles < timeout) begin
                @(posedge clk);
                cycles++;
            end

            // Resultado esperado pelo operador de multiplicação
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

            // Pequena pausa entre testes
            repeat (2) @(posedge clk);
        end

        $display("=== Todos os testes concluídos ===");
        #20 $finish;
    end

endmodule
