// `timescale 1ns/1ps

module tb_shift_register;

    // PARÂMETROS DO TESTBENCH
    parameter N_BITS = 8;
    parameter CLK_PERIOD = 10; // PERÍODO DO CLOCK EM NS

    // DUT (DEVICE UNDER TEST)
    logic clk;
    logic rst;
    logic [1:0] ctrl;
    logic [N_BITS-1:0] parallel_in;
    logic ser_in;
    logic [N_BITS-1:0] parallel_out;
    logic ser_out;

    // INSTANCIAÇÃO DO MÓDULO A SER TESTADO
    shift_register #(
        .N_BITS(N_BITS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .ctrl(ctrl),
        .parallel_in(parallel_in),
        .ser_in(ser_in),
        .parallel_out(parallel_out),
        .ser_out(ser_out)
    );

    // GERAÇÃO DO CLOCK
    always begin
        clk = 1'b0;
        #(CLK_PERIOD / 2);
        clk = 1'b1;
        #(CLK_PERIOD / 2);
    end

    initial begin
        // GERAÇÃO DO ARQUIVO VCD PARA VISUALIZAÇÃO NO GTKWAVE
        $dumpfile("001.vcd");
        $dumpvars(0, tb_shift_register);

        $display("-------------------------------------------");
        $display("Iniciando a simulação do Shift Register...");
        $display("-------------------------------------------");
        
        // INICIALIZAÇÃO DE TODOS OS SINAIS
        rst = 1'b1; // ATIVA O RESET
        ctrl = 2'b00;
        parallel_in = '0;
        ser_in = 1'b0;
        
        // TEMPO PARA O RESET
        @(posedge clk);
        rst = 1'b0; // DESATIVA O RESET

        $display("Tempo=%0t | Teste de Carga Paralela", $time);
        
        // 1. TESTE DE CARGA PARALELA (CTRL = 2'B11)
        parallel_in = 8'b10101100; // VALOR A SER CARREGADO
        ctrl = 2'b11;
        @(posedge clk);
        if (parallel_out == 8'b10101100) begin
            $display("    --> SUCESSO: Carga paralela concluída. parallel_out = %b", parallel_out);
        end else begin
            $display("    --> FALHA: Erro na carga paralela. Valor esperado: 10101100, Valor obtido: %b", parallel_out);
        end
        
        $display("Tempo=%0t | Teste de Manutenção (ctrl = 2'b00)", $time);
        
        // 2. TESTE DE MANUTENÇÃO DO VALOR (CTRL = 2'B00)
        ctrl = 2'b00;
        @(posedge clk);
        if (parallel_out == 8'b10101100) begin
            $display("    --> SUCESSO: Manutenção do valor correta. parallel_out = %b", parallel_out);
        end else begin
            $display("    --> FALHA: Erro na manutenção do valor. Valor esperado: 10101100, Valor obtido: %b", parallel_out);
        end
        
        $display("Tempo=%0t | Teste de Deslocamento para a Direita (ctrl = 2'b01)", $time);
        
        // 3. TESTE DE DESLOCAMENTO PARA A DIREITA (CTRL = 2'B01)
        ser_in = 1'b1; // BIT A SER INSERIDO NA ESQUERDA
        ctrl = 2'b01;
        @(posedge clk);
        if (parallel_out == 8'b11010110) begin
            $display("    --> SUCESSO: Deslocamento para a direita concluído. parallel_out = %b", parallel_out);
            if (ser_out == 1'b0) begin
                $display("    --> SUCESSO: ser_out para deslocamento a direita está correto: %b", ser_out);
            end else begin
                $display("    --> FALHA: ser_out para deslocamento a direita está incorreto: %b", ser_out);
            end
        end else begin
            $display("    --> FALHA: Erro no deslocamento para a direita. Valor esperado: 11010110, Valor obtido: %b", parallel_out);
        end

        $display("Tempo=%0t | Teste de Deslocamento para a Esquerda (ctrl = 2'b10)", $time);
        
        // 4. TESTE DE DESLOCAMENTO PARA A ESQUERDA (CTRL = 2'B10)
        ser_in = 1'b1; // BIT A SER INSERIDO NA DIREITA
        ctrl = 2'b10;
        @(posedge clk);
        if (parallel_out == 8'b10101101) begin
            $display("    --> SUCESSO: Deslocamento para a esquerda concluído. parallel_out = %b", parallel_out);
            if (ser_out == 1'b1) begin
                $display("    --> SUCESSO: ser_out para deslocamento a esquerda está correto: %b", ser_out);
            end else begin
                $display("    --> FALHA: ser_out para deslocamento a esquerda está incorreto: %b", ser_out);
            end
        end else begin
            $display("    --> FALHA: Erro no deslocamento para a esquerda. Valor esperado: 10101101, Valor obtido: %b", parallel_out);
        end
        
        $display("-------------------------------------------");
        $display("Fim da simulação.");
        $display("-------------------------------------------");
        $finish; // ENCERRA A SIMULAÇÃO
    end

endmodule