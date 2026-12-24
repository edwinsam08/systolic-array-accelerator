module mac(input clk, rst, en,
           input signed [7:0] a, b,
           output reg signed [31:0] acc);
  always @(posedge clk)
    if (rst) acc <= 0;
    else if (en) acc <= acc + a * b;
endmodule

module tb;
  reg clk = 0, rst = 1, en = 0;
  reg signed [7:0] a = 0, b = 0;
  wire signed [31:0] acc;
  mac dut(clk, rst, en, a, b, acc);
  always #5 clk = ~clk;
  initial begin
    @(negedge clk) rst = 0; en = 1; a = 3; b = 4;
    @(negedge clk) $display("acc=%0d", acc); a = 5; b = 6;
    @(negedge clk) $display("acc=%0d", acc); a = -2; b = 7;
    @(negedge clk) $display("acc=%0d", acc);
    $finish;
  end
endmodule