`timescale 1ns / 1ps

/**
 * Hamming (12,8) Decoder
 * 
 * Single-bit error correcting decoder using Hamming code.
 * Takes 12-bit codeword (8 data + 4 parity) and outputs
 * corrected 8-bit data with syndrome indicating error position.
 *
 * Codeword format:
 *   code[11:0] = {D7, D6, D5, D4, C3, D3, D2, D1, C2, D0, C1, C0}
 *   
 *   Check bits at power-of-2 positions: 1, 2, 4, 8
 *   Data bits at remaining positions: 3, 5, 6, 7, 9, 10, 11, 12
 *
 * Syndrome interpretation:
 *   0000 = No error
 *   Other = Position of bit error (1-indexed)
 */

module HammingDecoder (
    input  wire [11:0] code,      // 12-bit received codeword
    output wire [7:0]  data,      // 8-bit corrected data
    output wire [3:0]  syndrome   // Error position (0 = no error)
);

    // Syndrome bit calculation
    // Each syndrome bit is XOR of parity bit with covered data bits
    wire s0, s1, s2, s3;
    
    assign s0 = code[0] ^ code[2] ^ code[4] ^ code[6] ^ code[8] ^ code[10];
    assign s1 = code[1] ^ code[2] ^ code[5] ^ code[6] ^ code[9] ^ code[10];
    assign s2 = code[3] ^ code[4] ^ code[5] ^ code[6] ^ code[11];
    assign s3 = code[7] ^ code[8] ^ code[9] ^ code[10] ^ code[11];
    
    assign syndrome = {s3, s2, s1, s0};
    
    // Error correction logic
    reg [11:0] corrected;
    reg [7:0]  data_out;
    
    always @(*) begin
        // Flip the error bit based on syndrome
        case (syndrome)
            4'b0000: corrected = code;                    // No error
            4'b0001: corrected = code ^ 12'b000000000001; // Bit 1
            4'b0010: corrected = code ^ 12'b000000000010; // Bit 2
            4'b0011: corrected = code ^ 12'b000000000100; // Bit 3
            4'b0100: corrected = code ^ 12'b000000001000; // Bit 4
            4'b0101: corrected = code ^ 12'b000000010000; // Bit 5
            4'b0110: corrected = code ^ 12'b000000100000; // Bit 6
            4'b0111: corrected = code ^ 12'b000001000000; // Bit 7
            4'b1000: corrected = code ^ 12'b000010000000; // Bit 8
            4'b1001: corrected = code ^ 12'b000100000000; // Bit 9
            4'b1010: corrected = code ^ 12'b001000000000; // Bit 10
            4'b1011: corrected = code ^ 12'b010000000000; // Bit 11
            4'b1100: corrected = code ^ 12'b100000000000; // Bit 12
            default: corrected = code;
        endcase
        
        // Extract data bits from corrected codeword
        // Data at positions: 3, 5, 6, 7, 9, 10, 11, 12 (1-indexed)
        // Maps to indices: 2, 4, 5, 6, 8, 9, 10, 11 (0-indexed)
        data_out = {corrected[11], corrected[10], corrected[9], corrected[8],
                    corrected[6],  corrected[5],  corrected[4], corrected[2]};
    end
    
    assign data = data_out;

endmodule
