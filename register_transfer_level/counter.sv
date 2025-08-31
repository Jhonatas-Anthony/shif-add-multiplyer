/**
 * Título:  Contador Genérico
 * Autor:   Jhonatas Anthony
 *
 * Descrição:
 * Este módulo implementa um contador síncrono configurável de N bits.
 *
 * Funcionalidades principais:
 * - Reset Assíncrono: O contador é limpo imediatamente quando 'rst' é ativado.
 * - Carga Paralela Síncrona: Permite carregar um valor inicial de 'data_in'
 *   na borda de subida do clock, com prioridade sobre a contagem.
 *
 * - Habilitação de Contagem: A contagem (incremento ou decremento) só ocorre
 *   quando o sinal 'en' está alto.
 *
 * - Direção de Contagem: Pode ser configurado para contar para cima ou para
 *   baixo através do sinal 'up_down'.
 *
 * - Flag de Fim de Contagem: A saída 'end_flag' é ativada quando o contador
 *   chega a zero, sinalizando o término da contagem.
 *
 * Parâmetros:
 * - N: O número de bits do contador, determinando a sua capacidade máxima.
 */
module counter #(
    parameter N = 8
) (
    // # Entradas # //
    // ------------ //
    input  logic clk,                  // Clock do sistema (borda de subida)
    input  logic rst,                  // Reset assíncrono (ativo alto)
    input  logic load,                 // Habilita o carregamento de 'data_in'
    input  logic en,                   // Habilita a contagem
    input  logic up_down,              // Direção da contagem: 1=UP, 0=DOWN
    input  logic [N-1:0] data_in,      // Valor para carregamento paralelo

    // # Saídas # //
    // ---------- //
    output logic [N-1:0] data_out,     // Valor atual do contador
    output logic end_flag              // Sinaliza quando o contador chega a zero
);

    // Registrador interno que armazena o valor da contagem.
    // Retém o valor entre os ciclos de clock.
    logic [N-1:0] count_reg;

    // Lógica sequencial para o registrador do contador.
    // O valor atualizado na borda de subida do clock
    // ou na borda de subida do reset.
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // O reset tem a maior prioridade.
            count_reg <= '0;
        end else begin
            if (load) begin
                // Carregamento síncrono: 'data_in' é carregado.
                count_reg <= data_in;
            end else if (en) begin
                // Contagem habilitada: o valor é incrementado ou decrementado
                // dependendo do sinal 'up_down'.
                count_reg <= up_down ? (count_reg + 1) : (count_reg - 1);
            end
            // Se 'load' e 'en' forem false, o valor é mantido.
        end
    end

    // Saídas combinacionais são atribuídas continuamente.
    // 'data_out' reflete o valor atual do registrador interno.
    assign data_out = count_reg;

    // A flag 'end_flag' é ativada quando o valor do contador é zero.
    // Isso é útil para controlar a FSM principal.
    assign end_flag = (count_reg == '0);

endmodule