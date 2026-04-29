module top;

  logic clk;

  // 10 MHz clock => 100 ns period
  initial clk = 0;
  always #50 clk = ~clk;

  // Interface instance
  mem_if mif(clk);

  // DUT uses the interface in its port list 
  my_mem dut(mif);

  // Program test
  test t0(mif);

  // Wave dump
  initial begin
    $fsdbDumpfile("waves.fsdb");
    $fsdbDumpvars(0, top, "+all");
  end

endmodule
