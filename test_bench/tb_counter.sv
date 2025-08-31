// `timescale 1ns/1ps

module tb_counter;

    // Parâmetros do testbench
    parameter N_BITS = 4;
    parameter CLK_PERIOD = 10; // Período do clock em ns

    // Sinais para o DUT (Device Under Test)
    logic clk;
    logic rst;
    logic load;
    logic en;
    logic up_down;
    logic [N_BITS-1:0] data_in;
    logic [N_BITS-1:0] data_out;
    logic end_count;

    // Instanciação do módulo a ser testado
    counter #(
        .N_BITS(N_BITS)
    ) dut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .en(en),
        .up_down(up_down),
        .data_in(data_in),
        .data_out(data_out),
        .end_count(end_count)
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
        $dumpfile("002.vcd");
        $dumpvars(0, tb_counter);

        $display("-------------------------------------------");
        $display("Iniciando a simulação do Contador...");
        $display("-------------------------------------------");

        // 1. Inicialização e Reset
        rst = 1'b1; // Ativa o reset assíncrono
        load = 1'b0;
        en = 1'b0;
        up_down = 1'b0;
        data_in = '0;
        @(posedge clk);
        rst = 1'b0; // Desativa o reset
        $display("Tempo=%0t | Teste de Reset. data_out=%d", $time, data_out);
        if (data_out == 4'b0000) begin
            $display("    --> SUCESSO: Reset funcionando corretamente.");
        end else begin
            $display("    --> FALHA: Erro no Reset.");
        end

        // 2. Teste de Carga Paralela
        data_in = 4'd10; // Carga com o valor 10
        load = 1'b1;
        @(posedge clk);
        load = 1'b0; // Desativa a carga para iniciar a contagem
        $display("Tempo=%0t | Teste de Carga. data_out=%d", $time, data_out);
        if (data_out == 4'd10) begin
            $display("    --> SUCESSO: Carga paralela concluída.");
        end else begin
            $display("    --> FALHA: Erro na carga paralela. Valor esperado: 10, Valor obtido: %d", data_out);
        end
        
        // 3. Teste de Contagem Decrescente (en=1, up_down=0)
        $display("Tempo=%0t | Teste de Contagem Decrescente", $time);
        en = 1'b1;
        up_down = 1'b0;
        repeat (10) @(posedge clk); // Conta de 10 até 0
        $display("Tempo=%0t | Fim da Contagem Decrescente. data_out=%d", $time, data_out);
        if (data_out == 4'd0 && end_count == 1'b1) begin
            $display("    --> SUCESSO: Contagem decrescente e `end_count` corretos.");
        end else begin
            $display("    --> FALHA: Erro na contagem decrescente ou `end_count` incorreto.");
        end
        
        // 4. Teste de Contagem Crescente (re-load, up_down=1)
        $display("Tempo=%0t | Teste de Carga e Contagem Crescente", $time);
        load = 1'b1;
        data_in = 4'd5;
        @(posedge clk);
        load = 1'b0;
        up_down = 1'b1;
        repeat (3) @(posedge clk); // Conta de 5 até 8
        $display("Tempo=%0t | Contagem Crescente em progresso. data_out=%d", $time, data_out);
        if (data_out == 4'd8) begin
            $display("    --> SUCESSO: Contagem crescente em 3 ciclos.");
        end else begin
            $display("    --> FALHA: Erro na contagem crescente.");
        end
        
        // 5. Teste de Manutenção (en=0)
        $display("Tempo=%0t | Teste de Manutenção (en=0)", $time);
        en = 1'b0;
        @(posedge clk);
        if (data_out == 4'd8) begin
            $display("    --> SUCESSO: Manutenção do valor correta.");
        end else begin
            $display("    --> FALHA: Erro na manutenção do valor.");
        end

        $display("-------------------------------------------");
        $display("Fim da simulação.");
        $display("-------------------------------------------");
        $finish; // Encerra a simulação
    end

endmodule