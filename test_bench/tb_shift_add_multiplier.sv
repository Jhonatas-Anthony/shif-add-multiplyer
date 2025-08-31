// `timescale 1ns/1ps

module tb_shift_add_multiplier;

    // Parâmetros do testbench
    parameter CLK_PERIOD = 10; // Período do clock em ns

    // Sinais para o DUT (Device Under Test)
    logic [7:0] A_in;
    logic [7:0] B_in;
    logic clk;
    logic rst;
    logic start;
    logic [15:0] result_out;
    logic end_operation;

    // Instanciação do módulo a ser testado
    shift_add_multiplier dut (
        .A_in(A_in),
        .B_in(B_in),
        .clk(clk),
        .rst(rst),
        .start(start),
        .result_out(result_out),
        .end_operation(end_operation)
    );

    // Geração do clock
    always begin
        clk = 1'b0;
        #(CLK_PERIOD / 2);
        clk = 1'b1;
        #(CLK_PERIOD / 2);
    end

    // Tarefas de simulação
    initial begin
        // Geração do arquivo VCD para visualização no GTKWave
        $dumpfile("tb_shift_add_multiplier.vcd");
        $dumpvars(0, tb_shift_add_multiplier);

        $display("-------------------------------------------");
        $display("Iniciando a simulação do Multiplicador...");
        $display("-------------------------------------------");
        
        // Inicialização de sinais
        rst = 1'b1;
        start = 1'b0;
        A_in = 8'd0;
        B_in = 8'd0;
        @(posedge clk);
        rst = 1'b0; // Desativa o reset

        // 1. Teste 1: 5 * 10
        $display("Tempo=%0t | Teste 1: Multiplicando 5 por 10", $time);
        A_in = 8'd5;
        B_in = 8'd10;
        start = 1'b1;
        @(posedge clk);
        start = 1'b0; // Retira o sinal de start
        
        // Espera o fim da operação
        wait (end_operation == 1'b1);
        $display("Tempo=%0t | Operacao concluida. Resultado: %d", $time, result_out);
        if (result_out == (5 * 10)) begin
            $display("    --> SUCESSO: Resultado correto (50).");
        end else begin
            $display("    --> FALHA: Resultado incorreto. Valor esperado: 50, Valor obtido: %d", result_out);
        end
        
        // Espera um tempo antes do proximo teste para "respirar"
        @(posedge clk);
        
        // 2. Teste 2: 12 * 7
        $display("-------------------------------------------");
        $display("Tempo=%0t | Teste 2: Multiplicando 12 por 7", $time);
        A_in = 8'd12;
        B_in = 8'd7;
        start = 1'b1;
        @(posedge clk);
        start = 1'b0;
        
        wait (end_operation == 1'b1);
        $display("Tempo=%0t | Operacao concluida. Resultado: %d", $time, result_out);
        if (result_out == (12 * 7)) begin
            $display("    --> SUCESSO: Resultado correto (84).");
        end else begin
            $display("    --> FALHA: Resultado incorreto. Valor esperado: 84, Valor obtido: %d", result_out);
        end

        // Espera um tempo antes do proximo teste
        @(posedge clk);

        // 3. Teste 3: 255 * 255 (caso extremo)
        $display("-------------------------------------------");
        $display("Tempo=%0t | Teste 3: Multiplicando 255 por 255", $time);
        A_in = 8'd255;
        B_in = 8'd255;
        start = 1'b1;
        @(posedge clk);
        start = 1'b0;
        
        wait (end_operation == 1'b1);
        $display("Tempo=%0t | Operacao concluida. Resultado: %d", $time, result_out);
        if (result_out == (255 * 255)) begin
            $display("    --> SUCESSO: Resultado correto (65025).");
        end else begin
            $display("    --> FALHA: Resultado incorreto. Valor esperado: 65025, Valor obtido: %d", result_out);
        end
        
        $display("-------------------------------------------");
        $display("Fim da simulação.");
        $display("-------------------------------------------");
        $finish; // Encerra a simulação
    end

endmodule