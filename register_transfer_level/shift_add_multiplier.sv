/**
 * Título: Multiplicador Shift-Add (8x8 -> 16 bits)
 *
 * Descrição:
 * Implementa multiplicação síncrona de dois números sem sinal de 8 bits 
 * usando o algoritmo Shift-Add.
 *
 * Funcionamento:
 * 1. Carrega multiplicando (B) e multiplicador (Q).
 * 2. Inicializa acumulador (A) em zero.
 * 3. Executa 8 iterações:
 *    a) Se o bit menos significativo (LSB) de Q = 1 → soma A + B.
 *    b) Desloca {A, Q} uma posição à direita (A >> 1, Q >> 1 com carry).
 * 4. Após 8 ciclos, o resultado final = concatenação {A, Q}.
 *
 * Componentes:
 * - Registradores de deslocamento: A, B, Q
 * - ULA de 8 bits para soma condicional
 * - Contador de iterações (8 ciclos)
 * - FSM (máquina de estados): LOAD → ADD → SHIFT → DONE
 */

module shift_add_multiplier (
        input  logic        clk,                    // Clock do sistema (borda de subida)
        input  logic        rst,                    // Reset assíncrono (ativo alto)
        input  logic [7:0]  multiplicand,           // Valor a ser multiplicado (B)
        input  logic [7:0]  multiplier,             // Multiplicador (Q inicial)
        output logic [15:0] product,                // Resultado final de 16 bits
        output logic        done                    // Sinaliza o fim da operação
    );

    // # Registradores de deslocamento # //
    // --------------------------------- //
    logic [7:0] A_in,   B_in,   Q_in;
    logic [7:0] A_out,  B_out,  Q_out;
    logic [1:0] A_ctrl, B_ctrl, Q_ctrl;

    logic       A_shift_in,     B_shift_in,     Q_shift_in;
    logic       A_shift_out,    B_shift_out,    Q_shift_out;

    shift_register #(.N(8)) regA (
                       .clk(clk),           .rst(rst),
                       .ctrl(A_ctrl),       .parallel_in(A_in),
                       .ser_in(A_shift_in), .parallel_out(A_out),
                       .ser_out(A_shift_out)
                   );

    shift_register #(.N(8)) regB (
                       .clk(clk),           .rst(rst),
                       .ctrl(B_ctrl),       .parallel_in(B_in),
                       .ser_in(B_shift_in), .parallel_out(B_out),
                       .ser_out(B_shift_out)
                   );

    shift_register #(.N(8)) regQ (
                       .clk(clk),           .rst(rst),
                       .ctrl(Q_ctrl),       .parallel_in(Q_in),
                       .ser_in(Q_shift_in), .parallel_out(Q_out),
                       .ser_out(Q_shift_out)
                   );

    // ---------------------------------------

    // # Contador de iterações (8 ciclos) # //
    // ------------------------------------ //
    logic [7:0] cnt_data_in, cnt_data_out;

    logic       cnt_load, cnt_en, cnt_dir;
    logic       cnt_end;

    counter #(.N(8)) iter_cnt (
                .clk(clk),                  .rst(rst),
                .load(cnt_load),            .en(cnt_en),
                .up_down(cnt_dir),          .data_in(cnt_data_in),
                .data_out(cnt_data_out),    .end_flag(cnt_end)
            );

    // ------------------------------------------

    // # ULA de 8 bits para soma condicional # //
    // --------------------------------------- //
    logic [7:0] sum_result, addend;

    logic       c_out;

    assign addend = Q_out[0] ? B_out : 8'd0;

    ula_8bits alu (
                  .a(A_out),    .b(addend),
                  .s(4'b1001),  .m(1'b0),
                  .c_in(1'b0),  .f(sum_result),
                  .c_out(c_out)
              );

    // ---------------------------------

    // # FSM - Finite State Machine # //
    // ------------------------------ //
    typedef enum logic [2:0] {
                S_LOAD  = 3'd0,
                S_ADD   = 3'd1,
                S_SHIFT = 3'd2,
                S_DONE  = 3'd3
            } state_t;

    state_t state, next_state;

    logic carry_reg;

    always @* begin
        A_ctrl = 2'b00;
        B_ctrl = 2'b00;
        Q_ctrl = 2'b00;

        A_in = '0;
        B_in = '0;
        Q_in = '0;

        cnt_load = 1'b0;
        cnt_en = 1'b0;
        cnt_dir = 1'b0;
        cnt_data_in = '0;

        A_shift_in = 1'b0;
        Q_shift_in = 1'b0;
        B_shift_in = 1'b0;

        case (state)
            // Carregamento inicial
            S_LOAD: begin
                A_ctrl = 2'b11;
                A_in = 8'd0;                // A ← 0

                B_ctrl = 2'b11;
                B_in = multiplicand;        // B ← multiplicando

                Q_ctrl = 2'b11;
                Q_in = multiplier;          // Q ← multiplicador

                cnt_load = 1'b1;
                cnt_data_in = 8'd8;         // contador ← 8
            end

            // Soma condicional (Q0 ? A+B : A)
            S_ADD: begin
                A_ctrl = 2'b11;
                A_in = sum_result;
            end

            // Deslocamento
            S_SHIFT: begin
                A_ctrl = 2'b01;
                Q_ctrl = 2'b01;
                A_shift_in = carry_reg;
                Q_shift_in = A_shift_out;
                cnt_en = 1'b1;
                cnt_dir = 1'b0;
            end

            // Fim
            S_DONE: begin
                // hold
            end
        endcase
    end

    always @* begin
        next_state = state;
        case (state)
            S_LOAD:
                next_state = S_ADD;
            S_ADD:
                next_state = S_SHIFT;
            S_SHIFT: begin
                if (cnt_data_out == 8'd1)
                    next_state = S_DONE;
                else
                    next_state = S_ADD;
            end
            S_DONE:
                next_state = S_DONE;
            default:
                next_state = S_LOAD;
        endcase
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_LOAD;
            carry_reg <= 1'b0;
        end
        else begin
            state <= next_state;
            if (state == S_ADD)
                carry_reg <= c_out;     // guarda carry da soma
            else if (state == S_SHIFT)
                carry_reg <= 1'b0;      // limpa após uso
        end
    end

    assign product  =    {A_out, Q_out};
    assign done     =    (state == S_DONE);

endmodule
