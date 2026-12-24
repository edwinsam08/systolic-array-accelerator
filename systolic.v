module systolic(input clk, rst, input [127:0] A, B,
                output reg done, output reg [511:0] C);
  reg signed [7:0] ar[0:15], br[0:15], x, y;
  reg [3:0] t;
  integer i, j;
  always @(posedge clk)
    if (rst) begin
      t <= 0; done <= 0; C <= 0;
      for (i = 0; i < 16; i = i + 1) begin ar[i] <= 0; br[i] <= 0; end
    end else if (!done) begin
      for (i = 0; i < 4; i = i + 1)
        for (j = 0; j < 4; j = j + 1) begin
          if (j == 0) x = (t >= i && t < i+4) ? A[(i*4+t-i)*8 +: 8] : 8'd0;
          else x = ar[i*4+j-1];
          if (i == 0) y = (t >= j && t < j+4) ? B[((t-j)*4+j)*8 +: 8] : 8'd0;
          else y = br[(i-1)*4+j];
          ar[i*4+j] <= x;
          br[i*4+j] <= y;
          C[(i*4+j)*32 +: 32] <= $signed(C[(i*4+j)*32 +: 32]) + x * y;
        end
      t <= t + 1;
      done <= (t == 9);
    end
endmodule

module tb;
  reg clk = 0, rst = 1;
  reg [127:0] A, B;
  wire done;
  wire [511:0] C;
  integer n, cycles = 0;
  systolic dut(clk, rst, A, B, done, C);
  always #5 clk = ~clk;
  always @(posedge clk) if (!rst && !done) cycles = cycles + 1;
  initial begin
    for (n = 0; n < 16; n = n + 1) begin
      A[n*8 +: 8] = n + 1; B[n*8 +: 8] = 1;
    end
    @(negedge clk) rst = 0;
    wait (done);
    for (n = 0; n < 4; n = n + 1)
      $display("%0d %0d %0d %0d", C[n*128 +: 32], C[n*128+32 +: 32],
               C[n*128+64 +: 32], C[n*128+96 +: 32]);
    $display("cycles=%0d", cycles);
    $finish;
  end
endmodule