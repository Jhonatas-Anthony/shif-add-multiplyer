module shift_register #(
        parameter N_BITS = 8
    ) (
        input  logic clk,                       // CLOCK DO SISTEMA;
        input  logic rst,                       // RESET ASSÍNCRONO;
        input  logic [1:0] ctrl,                // SELEÇÃO DA OPERAÇÃO (2 BITS);
        input  logic [N_BITS-1:0] parallel_in,  // ENTRADA PARALELA (N BITS, USAR PARÂMETRO);
        input  logic ser_in,                    // ENTRADA SERIAL (1 BIT).
        output logic [N_BITS-1:0] parallel_out, // CONTEÚDO ATUAL DO REGISTRADOR (N_BITS);
        output logic ser_out                    // SAÍDA SERIAL (1 BIT).
    );
    logic [N_BITS-1:0] shift_reg;

    assign parallel_out = shift_reg;
    assign ser_out = (ctrl == 2'b10) ? shift_reg[N_BITS-1] : shift_reg[0];

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            shift_reg <= '0;
        end
        else begin
            case (ctrl)
                2'b11: begin    // CARREGAMENTO PARALELO
                    shift_reg <= parallel_in;
                end
                2'b10: begin    // DESLOCAMENTO PARA A ESQUERDA
                    shift_reg <= {shift_reg[N_BITS-2:0], ser_in};
                end
                2'b01: begin    // DESLOCAMENTO PARA A DIREITA
                    shift_reg <= {ser_in, shift_reg[N_BITS-1:1]};
                end
                2'b00: begin    // MANUTENÇÃO DO VALOR
                    shift_reg <= shift_reg; // OU APENAS NÃO FAÇA NADA
                end
                default: begin  // ESTADO NÃO PREVISTO, MANTÉM O VALOR
                    shift_reg <= shift_reg;
                end
            endcase
        end
    end

endmodule
