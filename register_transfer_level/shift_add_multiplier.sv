// module shift_add_multiplier (
//     input  logic        clk,
//     input  logic        rst,
//     input  logic        start,         // inicia operação
//     input  logic [7:0]  A_in,          // multiplicando (M)
//     input  logic [7:0]  B_in,          // multiplicador (Q inicial)
//     output logic [15:0] result_out,
//     output logic        end_operation
// );

//     // ------------------------------
//     // Estados da FSM
//     // ------------------------------
//     typedef enum logic [1:0] {IDLE, LOAD, PROCESS, DONE} state_t;
//     state_t current_state, next_state;

//     // Fase interna do PROCESS:
//     // 0 = soma condicional, 1 = shift + decremento
//     logic phase, next_phase;

//     // Controle dos registradores
//     logic [1:0] reg_a_ctrl, reg_b_ctrl, reg_q_ctrl;

//     // Sinais do datapath
//     logic [7:0] reg_a_out, reg_b_out, reg_q_out;
//     logic [7:0] ula_f;
//     logic [7:0] q_next_val;

//     // Contador (4 bits suficientes para 8 ciclos)
//     logic counter_load, counter_en;
//     logic [3:0] counter_out;
//     logic counter_end;

//     // ------------------------------
//     // Instanciação do Datapath
//     // ------------------------------

//     // Registrador A: mantém o multiplicando
//     shift_register #(8) reg_a (
//         .clk(clk),
//         .rst(rst),
//         .ctrl(reg_a_ctrl),
//         .parallel_in(A_in),
//         .ser_in(1'b0),
//         .parallel_out(reg_a_out),
//         .ser_out()
//     );

//     // Registrador B: multiplicador (parte baixa do produto)
//     // Shift conjunto {Q,B} >> 1
//     shift_register #(8) reg_b (
//         .clk(clk),
//         .rst(rst),
//         .ctrl(reg_b_ctrl),
//         .parallel_in(B_in),
//         .ser_in(reg_q_out[0]),
//         .parallel_out(reg_b_out),
//         .ser_out()
//     );

//     // Registrador Q: parte alta do produto
//     shift_register #(8) reg_q (
//         .clk(clk),
//         .rst(rst),
//         .ctrl(reg_q_ctrl),
//         .parallel_in(q_next_val),
//         .ser_in(1'b0), // ao deslocar, entra 0 no MSB
//         .parallel_out(reg_q_out),
//         .ser_out()
//     );

//     // ULA: Q + A
//     ula_8bits ula (
//         .a(reg_a_out),
//         .b(reg_q_out),
//         .s(4'b1001), // soma
//         .m(1'b0),
//         .c_in(1'b0),
//         .b_in(1'b0),
//         .f(ula_f),
//         .c_out(),
//         .b_out(),
//         .a_eq_b()
//     );

//     // Contador (número de bits)
//     counter #(4) counter (
//         .clk(clk),
//         .rst(rst),
//         .load(counter_load),
//         .en(counter_en),
//         .up_down(1'b0),   // sempre decrementa
//         .data_in(4'd8),   // 8 ciclos
//         .data_out(counter_out),
//         .end_count(counter_end)
//     );

//     // ------------------------------
//     // Lógica sequencial (estado, fase, saída)
//     // ------------------------------
//     always_ff @(posedge clk or posedge rst) begin
//         if (rst) begin
//             current_state <= IDLE;
//             phase <= 1'b0;
//         end else begin
//             current_state <= next_state;
//             phase <= next_phase;
//         end
//     end

//     // Registradores de saída
//     always_ff @(posedge clk or posedge rst) begin
//         if (rst) begin
//             result_out     <= 16'd0;
//             end_operation  <= 1'b0;
//         end else if (current_state == DONE) begin
//             result_out     <= {reg_q_out, reg_b_out};
//             end_operation  <= 1'b1;
//         end else begin
//             end_operation  <= 1'b0;
//         end
//     end

//     // ------------------------------
//     // Lógica combinacional (FSM + datapath)
//     // ------------------------------
//     always_comb begin
//         // defaults
//         next_state      = current_state;
//         next_phase      = phase;
//         reg_a_ctrl      = 2'b00;
//         reg_b_ctrl      = 2'b00;
//         reg_q_ctrl      = 2'b00;
//         counter_load    = 1'b0;
//         counter_en      = 1'b0;
//         q_next_val      = reg_q_out;

//         case (current_state)
//             IDLE: begin
//                 if (start) next_state = LOAD;
//             end

//             LOAD: begin
//                 // carrega A, B e zera Q
//                 reg_a_ctrl   = 2'b11;
//                 reg_b_ctrl   = 2'b11;
//                 reg_q_ctrl   = 2'b11;
//                 q_next_val   = 8'd0;
//                 counter_load = 1'b1;
//                 next_state   = PROCESS;
//                 next_phase   = 1'b0;
//             end

//             PROCESS: begin
//                 if (phase == 1'b0) begin
//                     // fase 0: soma condicional
//                     if (reg_b_out[0]) begin
//                         q_next_val = ula_f;
//                         reg_q_ctrl = 2'b11; // Q <- A+Q
//                     end
//                     next_phase = 1'b1;
//                 end else begin
//                     // fase 1: shift {Q,B} >> 1 + decremento
//                     reg_q_ctrl = 2'b01;
//                     reg_b_ctrl = 2'b01;
//                     counter_en = 1'b1;
//                     next_phase = 1'b0;

//                     if (counter_end)
//                         next_state = DONE;
//                 end
//             end

//             DONE: begin
//                 if (!start) next_state = IDLE;
//             end
//         endcase
//     end

// endmodule
