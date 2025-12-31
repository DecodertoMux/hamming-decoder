`timescale 1ns / 1ps

/**
 * Hamming Decoder Testbench
 * 
 * Verifies single-bit error detection and correction for all
 * 12 bit positions plus no-error case.
 */

module HammingDecoderTB;

    reg  [11:0] code;
    wire [7:0]  data;
    wire [3:0]  syndrome;
    
    // Expected data output (constant for all test cases)
    localparam [7:0] EXPECTED_DATA = 8'b01101001;
    
    // Valid codeword with no errors
    localparam [11:0] VALID_CODE = 12'b001101001111;
    
    // Unit under test
    HammingDecoder uut (
        .code(code),
        .data(data),
        .syndrome(syndrome)
    );
    
    // Test results tracking
    integer errors;
    integer tests;
    
    initial begin
        $display("========================================");
        $display("Hamming (12,8) Decoder Testbench");
        $display("========================================");
        $display("");
        $display("Valid codeword: %b", VALID_CODE);
        $display("Expected data:  %b", EXPECTED_DATA);
        $display("");
        $display("Time\t| Code\t\t| Data\t\t| Syndrome | Status");
        $display("--------|---------------|---------------|----------|-------");
        
        errors = 0;
        tests = 0;
        
        // Test Case 0: No error
        code = VALID_CODE;
        #10;
        check_result(4'b0000, "No error");
        
        // Test Cases 1-12: Single bit error at each position
        code = VALID_CODE ^ 12'b000000000001; #10; check_result(4'b0001, "Bit 1 error");
        code = VALID_CODE ^ 12'b000000000010; #10; check_result(4'b0010, "Bit 2 error");
        code = VALID_CODE ^ 12'b000000000100; #10; check_result(4'b0011, "Bit 3 error");
        code = VALID_CODE ^ 12'b000000001000; #10; check_result(4'b0100, "Bit 4 error");
        code = VALID_CODE ^ 12'b000000010000; #10; check_result(4'b0101, "Bit 5 error");
        code = VALID_CODE ^ 12'b000000100000; #10; check_result(4'b0110, "Bit 6 error");
        code = VALID_CODE ^ 12'b000001000000; #10; check_result(4'b0111, "Bit 7 error");
        code = VALID_CODE ^ 12'b000010000000; #10; check_result(4'b1000, "Bit 8 error");
        code = VALID_CODE ^ 12'b000100000000; #10; check_result(4'b1001, "Bit 9 error");
        code = VALID_CODE ^ 12'b001000000000; #10; check_result(4'b1010, "Bit 10 error");
        code = VALID_CODE ^ 12'b010000000000; #10; check_result(4'b1011, "Bit 11 error");
        code = VALID_CODE ^ 12'b100000000000; #10; check_result(4'b1100, "Bit 12 error");
        
        // Summary
        $display("");
        $display("========================================");
        $display("Results: %0d/%0d tests passed", tests - errors, tests);
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("FAILURES: %0d", errors);
        $display("========================================");
        
        $finish;
    end
    
    // Verification task
    task check_result;
        input [3:0] expected_syndrome;
        input [63:0] test_name;
        begin
            tests = tests + 1;
            if (data == EXPECTED_DATA && syndrome == expected_syndrome) begin
                $display("%0t\t| %b\t| %b\t| %b\t   | PASS", 
                         $time, code, data, syndrome);
            end else begin
                $display("%0t\t| %b\t| %b\t| %b\t   | FAIL <- %s", 
                         $time, code, data, syndrome, test_name);
                errors = errors + 1;
            end
        end
    endtask

endmodule
