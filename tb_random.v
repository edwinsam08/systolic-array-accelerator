module tb_rand;
  reg clk = 0, rst = 1;
  reg [127:0] A, B;
  wire done;
  wire [511:0] C;
  integer test, i, j, k, expected, errors = 0;
  systolic dut(clk, rst, A, B, done, C);
  always #5 clk = ~clk;
  initial begin
    for (test = 0; test < 1000; test = test + 1) begin
      @(negedge clk) rst = 1;
      for (i = 0; i < 16; i = i + 1) begin
        A[i*8 +: 8] = $random; B[i*8 +: 8] = $random;
      end
      @(negedge clk) rst = 0;
      wait (done);
      for (i = 0; i < 4; i = i + 1)
        for (j = 0; j < 4; j = j + 1) begin
          expected = 0;
          for (k = 0; k < 4; k = k + 1)
            expected = expected + $signed(A[(i*4+k)*8 +: 8])
                                * $signed(B[(k*4+j)*8 +: 8]);
          if ($signed(C[(i*4+j)*32 +: 32]) !== expected)
            errors = errors + 1;
        end
    end
    $display("tests=1000 errors=%0d", errors);
    $finish;
  end
endmodule