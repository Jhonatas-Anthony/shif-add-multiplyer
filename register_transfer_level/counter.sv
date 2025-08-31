module counter #(
    parameter N_BITS = 4
) (
    input logic clk,
    input logic rst,
    input logic load,
    input logic en,
    input logic up_down,
    input logic [N_BITS-1:0] data_in,
    output logic [N_BITS-1:0] data_out,
    output logic end_count
);

    logic [N_BITS-1:0] count_reg;

    assign data_out = count_reg;
    assign end_count = (count_reg == '0);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            count_reg <= '0;
        end else if (load) begin
            count_reg <= data_in;
        end else if (en) begin
            if (up_down) begin // Contagem positiva
                count_reg <= count_reg + 1;
            end else begin // Contagem negativa
                count_reg <= count_reg - 1;
            end
        end
    end

endmodule