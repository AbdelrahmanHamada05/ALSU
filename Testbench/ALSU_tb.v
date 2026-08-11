module ALSU_tb();
    reg clk, rst, cin, serial_in, direction;
    reg red_op_A, red_op_B, bypass_A, bypass_B;
    reg [2:0] A, B, opcode;
    wire [5:0] out;
    wire [15:0] leds;

    ALSU dut (clk, rst, cin, serial_in, direction, red_op_A, red_op_B, bypass_A, bypass_B, A, B, opcode, out, leds);

    initial clk = 0;
    always #5 clk = ~clk;
    integer i;
    initial begin

        rst = 1;

        A = 0;
        B = 0;
        opcode = 0;
        cin = 0;
        serial_in = 0;
        direction = 0;
        red_op_A = 0;
        red_op_B = 0;
        bypass_A = 0;
        bypass_B = 0;

        @(negedge clk);

        if (out !== 0 || leds !== 0) begin
            $display("ERROR at time %0t:", $time);
            $stop;
        end else begin
            $display("SUCCESS at time %0t ", $time);
        end

        rst = 0;
        @(negedge clk);
        rst = 0;
        bypass_A = 1; 
        bypass_B = 1;

        for (i = 0; i < 10; i = i + 1) begin
            A = $urandom; 
            B = $urandom; 
            opcode = $urandom_range(0, 5);

            repeat(2) @(negedge clk);

            if (out !== A) begin
                $display("ERROR at %0t", $time);
                $stop;
                
            end
        end

        @(negedge clk);

        bypass_A = 0; 
        bypass_B = 0; 
        opcode = 3'b000;

        for (i = 0; i < 10; i = i + 1) begin
            A = $urandom; 
            B = $urandom; 
            red_op_A = $urandom; 
            red_op_B = $urandom;
            
            repeat(2) @(negedge clk);
            
            if (red_op_A) begin
                if (out !== &A) begin
                    $display("ERROR: AND A failed!");
                    $stop;
                end
            end 
            else if (red_op_B) begin
                if (out !== &B) begin
                    $display("ERROR: AND B failed!");
                    $stop;
                end
            end 
            else begin
                if (out !== (A & B)) begin
                    $display("ERROR: Bitwise AND failed!");
                    $stop;
                end
            end
        end
        
        @(negedge clk);

        opcode = 3'b001;

        for (i = 0; i < 10; i = i + 1) begin

            A = $urandom; 
            B = $urandom; 
            red_op_A = $urandom; 
            red_op_B = $urandom;
            
            repeat(2) @(negedge clk);
            
            if (red_op_A) begin
                if (out !== ^A) begin
                    $display("ERROR: XOR A failed!");
                    $stop;
                end
            end 
            else if (red_op_B) begin
                if (out !== ^B) begin
                    $display("ERROR: XOR B failed!");
                    $stop;
                end
            end 
            else begin
                if (out !== (A ^ B)) begin
                    $display("ERROR: XOR failed!");
                    $stop;
                end 
            end
        end

        @(negedge clk);

        opcode = 3'b010;
        red_op_A = 0; 
        red_op_B = 0;

        for (i = 0; i < 10; i = i + 1) begin

            A = $urandom; 
            B = $urandom; 
            cin = $urandom;
            
            repeat(2) @(negedge clk);

            if (out !== (A + B + cin)) begin
                $display("ERROR: Addition failed!");
                $stop;
            end
        end

        @(negedge clk);

        opcode = 3'b011;

        for (i = 0; i < 10; i = i + 1) begin

            A = $urandom; 
            B = $urandom; 
            
            repeat(2) @(negedge clk);
            
            if (out !== (A * B)) begin
                $display("ERROR: Multiplication failed!");
                $stop;
            end
        end
        @(negedge clk);
        opcode = 3'b100;

        for (i = 0; i < 5; i = i + 1) begin

            A = $urandom; 
            B = $urandom; 
            direction = $urandom; 
            serial_in = $urandom;
            repeat(2) @(negedge clk);
        end

        @(negedge clk);
        opcode = 3'b101;

        for (i = 0; i < 5; i = i + 1) begin
            direction = $urandom;
            repeat(2) @(negedge clk);
        end

        $display("Simulation Finished.");
        $stop;
    end
endmodule