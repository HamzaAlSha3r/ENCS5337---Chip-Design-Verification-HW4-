module my_mem(mem_if.DUT mif);

  // Declare a 9-bit associative array using the logic data type
  logic [8:0] mem_array[int];

  always @(posedge mif.clk) begin
    if (mif.write) begin
      // Store {even_parity, data_in} in the 9-bit memory location
      mem_array[mif.address] = {^mif.data_in, mif.data_in};
    end
    else if (mif.read) begin
      // Synchronous read
      mif.data_out = mem_array[mif.address];
    end
  end

endmodule
