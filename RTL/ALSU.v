module ALSU #(
    parameter INPUT_PRIORITY = "A",
    parameter FULL_ADDER = "ON"
)(
    input clk, rst, cin, serial_in, direction, red_op_A, red_op_B, bypass_A, bypass_B,
    input [2:0] A, B, opcode,
    output reg [5:0] out,
    output reg [15:0] leds
);

    localparam AND = 3'b000;
    localparam XOR = 3'b001;
    localparam ADD = 3'b010;
    localparam MUL = 3'b011;
    localparam SHO = 3'b100;
    localparam ROO = 3'b101;

    reg cin_reg, serial_in_reg, direction_reg;
    reg red_op_A_reg, red_op_B_reg, bypass_A_reg, bypass_B_reg;
    reg [2:0] A_reg, B_reg, opcode_reg;
    reg [5:0] result_comb;

    wire invalid_cases;
    assign invalid_cases = (opcode_reg == 3'b110 || opcode_reg == 3'b111) 
                        || ((red_op_A_reg || red_op_B_reg) && (opcode_reg > 3'b001));

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            cin_reg <= 0; serial_in_reg <= 0; direction_reg <= 0; 
            red_op_A_reg <= 0; red_op_B_reg <= 0; bypass_A_reg <= 0; 
            bypass_B_reg <= 0; A_reg <= 0; B_reg <= 0; opcode_reg <= 0;
        end
        else begin
            cin_reg <= cin;
            serial_in_reg <= serial_in;
            direction_reg <= direction;
            red_op_A_reg <= red_op_A;
            red_op_B_reg <= red_op_B;
            bypass_A_reg <= bypass_A;
            bypass_B_reg <= bypass_B;
            A_reg <= A;
            B_reg <= B;
            opcode_reg <= opcode;
        end
    end

    always @(*) begin
        result_comb = 0;
        if (bypass_A_reg || bypass_B_reg) begin
            if (bypass_A_reg && bypass_B_reg)
                result_comb = (INPUT_PRIORITY == "A") ? A_reg : B_reg;
            else if (bypass_A_reg)
                result_comb = A_reg;
            else
                result_comb = B_reg;
        end 
        else if (invalid_cases) begin
            result_comb = 0;
        end
        else begin
            case(opcode_reg)
                AND: begin
                    if (red_op_A_reg) result_comb = &A_reg;
                    else if (red_op_B_reg) result_comb = &B_reg;
                    else result_comb = A_reg & B_reg;
                end
                XOR: begin
                    if (red_op_A_reg) result_comb = ^A_reg;
                    else if (red_op_B_reg) result_comb = ^B_reg;
                    else result_comb = A_reg ^ B_reg;
                end
                ADD: begin
                    if (FULL_ADDER == "ON") result_comb = A_reg + B_reg + cin_reg;
                    else result_comb = A_reg + B_reg;
                end      
                MUL: begin
                    result_comb = A_reg * B_reg;
                end
                SHO: begin
                    if (direction_reg) result_comb = {out[4:0], serial_in_reg};
                    else result_comb = {serial_in_reg, out[5:1]};
                end
                ROO: begin
                    if (direction_reg) result_comb = {out[4:0], out[5]};
                    else result_comb = {out[0], out[5:1]};
                end
                default: result_comb = 0;
            endcase
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            out <= 0;
            leds <= 0;
        end else begin
            out <= result_comb;
            if (invalid_cases) 
                leds <= ~leds;
            else 
                leds <= 0;
        end
    end

endmodule