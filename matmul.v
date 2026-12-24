module matmul(input clk, rst, input [127:0] A, B,
              output reg valid, done,
              output reg signed [31:0] result);
  reg [1:0] i, j, k;
  reg signed [31:0] acc;
  wire signed [7:0] a = A[(i*4+k)*8 +: 8];
  wire signed [7:0] b = B[(k*4+j)*8 +: 8];
  wire signed [31:0] next = acc + a * b;
  always @(posedge clk)
    if (rst) begin
      i <= 0; j <= 0; k <= 0; acc <= 0; valid <= 0; done <= 0;
    end else if (!done) begin
      valid <= (k == 3);
      k <= k + 1;
      if (k == 3) begin
        result <= next; acc <= 0;
        {i, j} <= {i, j} + 1'b1;
        done <= (i == 3 && j == 3);
      end else acc <= next;
    end else valid <= 0;
endmodule

module tb;
  reg clk = 0, rst = 1;
  reg [127:0] A, B;
  wire valid, done;
  wire signed [31:0] result;
  integer n, cycles = 0;
  matmul dut(clk, rst, A, B, valid, done, result);
  always #5 clk = ~clk;
  always @(posedge clk) if (!rst && !done) cycles = cycles + 1;
  always @(negedge clk) begin
    if (valid) $display("%0d", result);
    if (done) begin $display("cycles=%0d", cycles); $finish; end
  end
  initial begin
    for (n = 0; n < 16; n = n + 1) begin
      A[n*8 +: 8] = n + 1; B[n*8 +: 8] = 1;
    end
    @(negedge clk) rst = 0;
  end
endmodule