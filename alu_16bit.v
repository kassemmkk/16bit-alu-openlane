module alu_16bit (
    input  [15:0] A,
    input  [15:0] B,
    input  [3:0]  ALUControl,
    output [15:0] Result,
    output        Zero,
    output        Overflow
);

    // ALU Control Encodings:
    // 0000 = ADD (Addition)
    // 0001 = SUB (Subtraction)
    // 0010 = AND (Bitwise AND)
    // 0011 = OR  (Bitwise OR)
    // 0100 = XOR (Bitwise XOR)
    // 0101 = SLT (Set Less Than)

    reg [15:0] alu_result;
    reg        overflow_flag;

    // Combinational logic for ALU operations
    always @(*) begin
        overflow_flag = 1'b0;
        case (ALUControl)
            4'b0000: begin // ADD
                alu_result = A + B;
                // Overflow detection for signed addition
                if ((A[15] == B[15]) && (alu_result[15] != A[15]))
                    overflow_flag = 1'b1;
            end
            4'b0001: begin // SUB
                alu_result = A - B;
                // Overflow detection for signed subtraction
                if ((A[15] != B[15]) && (alu_result[15] != A[15]))
                    overflow_flag = 1'b1;
            end
            4'b0010: begin // AND
                alu_result = A & B;
            end
            4'b0011: begin // OR
                alu_result = A | B;
            end
            4'b0100: begin // XOR
                alu_result = A ^ B;
            end
            4'b0101: begin // SLT (Set Less Than)
                alu_result = ($signed(A) < $signed(B)) ? 16'h0001 : 16'h0000;
            end
            default: begin
                alu_result = 16'h0000;
            end
        endcase
    end

    // Output assignments
    assign Result = alu_result;
    assign Zero = (alu_result == 16'h0000);
    assign Overflow = overflow_flag;

endmodule
