interface mem_if(input logic clk);

  // DUT signals
  logic        write;
  logic        read;
  logic [7:0]  data_in;
  logic [15:0] address;
  logic [8:0]  data_out;

  // Interface-level checker:
  // Disallow asserting read and write in the same cycle/transaction.
  always @(*) begin
    if (write && read) begin
      $error("[%0t][IF] Illegal transaction: read and write asserted together!", $time);
    end
  end

  clocking cb @(posedge clk);
    // Drive to DUT
    output write;
    output read;
    output data_in;
    output address;

    // Observe from DUT
    input  data_out;

    // Sampled copies for monitoring (read-only in TB)
    input  write_s  = write;
    input  read_s   = read;
    input  data_in_s = data_in;
    input  address_s = address;
  endclocking

  // DUT modport:
  // Do NOT put the clocking block in the DUT modport.
  modport DUT (
    input  clk,
    input  write,
    input  read,
    input  data_in,
    input  address,
    output data_out
  );

  // Testbench modport uses the clocking block
  modport TB (clocking cb);

endinterface