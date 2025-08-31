/**
 * Título:  Registrador de Deslocamento Genérico
 * Autor:   Jhonatas Anthony
 *
 * Descrição:
 * Este módulo implementa um registrador de deslocamento síncrono,
 * permitindo o armazenamento de dados e a manipulação de bits em um barramento.
 *
 * Funcionalidades principais:
 * - Carga Paralela: Carrega um novo valor de 'parallel_in' no registrador.
 * - Deslocamento à Direita: Move todos os bits uma posição para a direita.
 *
 * O bit de entrada (MSB) é determinado por 'ser_in'.
 * - Deslocamento à Esquerda: Move todos os bits uma posição para a esquerda.
 *
 * O bit de entrada (LSB) é determinado por 'ser_in'.
 * - Hold: Mantém o valor atual do registrador.
 *
 * Parâmetros:
 * - N: O número de bits do registrador.
 */
module shift_register #(
        parameter N = 8
    ) (
        // # Entradas # //
        // ------------ //
        input  logic clk,                        // Clock do sistema (borda de subida)
        input  logic rst,                        // Reset assíncrono (ativo alto)
        input  logic [1:0] ctrl,                 // Sinal de controle para a operação
        input  logic [N-1:0] parallel_in,        // Entrada para carga paralela
        input  logic ser_in,                     // Entrada serial para deslocamento

        // # Saídas # //
        // ---------- //
        output logic [N-1:0] parallel_out,       // Saída paralela do registrador
        output logic ser_out                     // Saída serial do deslocamento
    );

    // Parametros locais para facilitar a leitura do código e entender o comportamento.
    localparam HOLD          = 2'b00;   // Hold - Mantém o valor atual do registrador
    localparam SHIFT_RIGHT   = 2'b01;   // Deslocamento à Direita - Move todos os bits uma posição para a direita
    localparam SHIFT_LEFT    = 2'b10;   // Deslocamento à Esquerda - Move todos os bits uma posição para a esquerda
    localparam PARALLEL_LOAD = 2'b11;   // Carga Paralela - Carrega um novo valor de 'parallel_in' no registrador

    // O registrador interno que armazena o dado.
    logic [N-1:0] reg_data;

    // Lógica sequencial para o registrador.
    // O valor de 'reg_data' é atualizado na borda de subida do clock ou do reset.
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset tem a maior prioridade.
            reg_data <= '0;
        end
        else begin
            // O comando 'case' determina o comportamento do registrador
            // com base no sinal de controle.
            case (ctrl)
                PARALLEL_LOAD:
                    reg_data <= parallel_in;
                SHIFT_LEFT:
                    reg_data <= {reg_data[N-2:0], ser_in};
                SHIFT_RIGHT:
                    reg_data <= {ser_in, reg_data[N-1:1]};
                default:
                    reg_data <= reg_data; // HOLD
            endcase
        end
    end

    // Saída paralela reflete o valor atual do registrador interno.
    assign parallel_out = reg_data;

    // A saída serial ('ser_out') é o bit que 'sai' do registrador durante um deslocamento.
    // Para o deslocamento à esquerda, é o MSB. Para o deslocamento à direita, é o LSB.
    assign ser_out = (ctrl == SHIFT_RIGHT) ? reg_data[0] :
           (ctrl == SHIFT_LEFT)  ? reg_data[N-1] :
           1'b0; // Valor padrão para operações que não são de deslocamento.

endmodule
