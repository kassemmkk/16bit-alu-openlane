// Comprehensive testbench for 16-bit ALU
// Tests all operations with positive, negative, zero, and boundary cases
module alu_16bit_tb;

    // Testbench signals
    reg  [15:0] A;           // First operand
    reg  [15:0] B;           // Second operand  
    reg  [3:0]  ALUControl;  // Operation control
    wire [15:0] Result;      // ALU result
    wire        Zero;        // Zero flag (1 if Result == 0)
    wire        Overflow;    // Overflow flag for ADD/SUB

    // Test tracking variables
    integer test_count;
    integer pass_count;
    integer fail_count;

    // Instantiate the ALU under test
    alu_16bit uut (
        .A(A),
        .B(B),
        .ALUControl(ALUControl),
        .Result(Result),
        .Zero(Zero),
        .Overflow(Overflow)
    );

    // Task to verify test results and report PASS/FAIL
    task check_result;
        input [15:0] expected_result;
        input        expected_zero;
        input        expected_overflow;
        input [127:0] test_name;
        begin
            test_count = test_count + 1;
            if (Result === expected_result && Zero === expected_zero && Overflow === expected_overflow) begin
                $display("PASS: %s", test_name);
                $display("      A=0x%h, B=0x%h, ALUControl=%b", A, B, ALUControl);
                $display("      Result=0x%h, Zero=%b, Overflow=%b", Result, Zero, Overflow);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %s", test_name);
                $display("      A=0x%h, B=0x%h, ALUControl=%b", A, B, ALUControl);
                $display("      Expected: Result=0x%h, Zero=%b, Overflow=%b", expected_result, expected_zero, expected_overflow);
                $display("      Got:      Result=0x%h, Zero=%b, Overflow=%b", Result, Zero, Overflow);
                fail_count = fail_count + 1;
            end
            $display("");
        end
    endtask

    initial begin
        // Initialize test counters
        test_count = 0;
        pass_count = 0;
        fail_count = 0;

        $display("=== 16-bit ALU Comprehensive Testbench ===");
        $display("ALU Control Encodings:");
        $display("  0000 = ADD (Addition)");
        $display("  0001 = SUB (Subtraction)");
        $display("  0010 = AND (Bitwise AND)");
        $display("  0011 = OR  (Bitwise OR)");
        $display("  0100 = XOR (Bitwise XOR)");
        $display("  0101 = SLT (Set Less Than)");
        $display("");

        // Test Case 1: ADD - Positive numbers
        A = 16'h1234; B = 16'h5678; ALUControl = 4'b0000;
        #1;
        check_result(16'h68AC, 1'b0, 1'b0, "ADD: Positive + Positive");

        // Test Case 2: ADD - Zero result
        A = 16'h0000; B = 16'h0000; ALUControl = 4'b0000;
        #1;
        check_result(16'h0000, 1'b1, 1'b0, "ADD: Zero + Zero");

        // Test Case 3: ADD - Signed overflow (pos + pos = neg)
        A = 16'h7FFF; B = 16'h0001; ALUControl = 4'b0000;
        #1;
        check_result(16'h8000, 1'b0, 1'b1, "ADD: Signed overflow");

        // Test Case 4: ADD - Unsigned wraparound (no signed overflow)
        A = 16'hFFFF; B = 16'h0001; ALUControl = 4'b0000;
        #1;
        check_result(16'h0000, 1'b1, 1'b0, "ADD: Unsigned wraparound");

        // Test Case 5: SUB - Basic subtraction
        A = 16'h5678; B = 16'h1234; ALUControl = 4'b0001;
        #1;
        check_result(16'h4444, 1'b0, 1'b0, "SUB: Basic subtraction");

        // Test Case 6: SUB - Zero result
        A = 16'h1234; B = 16'h1234; ALUControl = 4'b0001;
        #1;
        check_result(16'h0000, 1'b1, 1'b0, "SUB: Equal operands");

        // Test Case 7: SUB - Signed overflow (pos - neg = overflow)
        A = 16'h7FFF; B = 16'h8000; ALUControl = 4'b0001;
        #1;
        check_result(16'hFFFF, 1'b0, 1'b1, "SUB: Signed overflow");

        // Test Case 8: SUB - Negative result (no overflow)
        A = 16'h1000; B = 16'h2000; ALUControl = 4'b0001;
        #1;
        check_result(16'hF000, 1'b0, 1'b0, "SUB: Negative result");

        // Test Case 9: AND - Complementary patterns
        A = 16'hF0F0; B = 16'h0F0F; ALUControl = 4'b0010;
        #1;
        check_result(16'h0000, 1'b1, 1'b0, "AND: Complementary bits");

        // Test Case 10: AND - All ones
        A = 16'hFFFF; B = 16'hFFFF; ALUControl = 4'b0010;
        #1;
        check_result(16'hFFFF, 1'b0, 1'b0, "AND: All ones");

        // Test Case 11: OR - Complementary patterns
        A = 16'hF0F0; B = 16'h0F0F; ALUControl = 4'b0011;
        #1;
        check_result(16'hFFFF, 1'b0, 1'b0, "OR: Complementary bits");

        // Test Case 12: XOR - Alternating patterns
        A = 16'hAAAA; B = 16'h5555; ALUControl = 4'b0100;
        #1;
        check_result(16'hFFFF, 1'b0, 1'b0, "XOR: Alternating bits");

        // Test Case 13: XOR - Same values (should be zero)
        A = 16'h1234; B = 16'h1234; ALUControl = 4'b0100;
        #1;
        check_result(16'h0000, 1'b1, 1'b0, "XOR: Identical operands");

        // Test Case 14: SLT - A < B (both positive)
        A = 16'h1234; B = 16'h5678; ALUControl = 4'b0101;
        #1;
        check_result(16'h0001, 1'b0, 1'b0, "SLT: Positive A < B");

        // Test Case 15: SLT - A > B
        A = 16'h5678; B = 16'h1234; ALUControl = 4'b0101;
        #1;
        check_result(16'h0000, 1'b1, 1'b0, "SLT: A > B");

        // Test Case 16: SLT - Negative < Positive
        A = 16'h8000; B = 16'h0001; ALUControl = 4'b0101;
        #1;
        check_result(16'h0001, 1'b0, 1'b0, "SLT: Negative < Positive");

        // Display comprehensive test summary
        $display("=== Test Summary ===");
        $display("Total Tests: %0d", test_count);
        $display("Passed:      %0d", pass_count);
        $display("Failed:      %0d", fail_count);
        $display("Success Rate: %0d%%", (pass_count * 100) / test_count);
        $display("");
        
        if (fail_count == 0) begin
            $display("*** ALL TESTS PASSED ***");
            $display("The 16-bit ALU is functioning correctly!");
        end else begin
            $display("*** %0d TESTS FAILED ***", fail_count);
            $display("Please review the ALU implementation.");
        end

        $finish;
    end

endmodule
