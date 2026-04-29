package trans_pkg;

  class Transaction;

    rand logic [15:0] address;
    rand logic [7:0]  data_in;
         logic [8:0]  data_out;
         logic [8:0]  expected_data;

    // static error counter
    static int error = 0;

    // custom constructor: randomize address & data_in
    function new();
      void'(this.randomize());
    endfunction

    // print_data_out: time + data_out
    function void print_data_out();
      $display("[%0t][TR] data_out=0x%0h", $time, data_out);
    endfunction

    // static function to print error
    static function void print_error();
      $display("[%0t][TR] error=%0d", $time, error);
    endfunction

    // check expected vs actual, increment error
    function void check();
      if (data_out !== expected_data) begin
        error++;
        $display("[%0t][TR][ERR] addr=0x%0h exp=0x%0h got=0x%0h",
                 $time, address, expected_data, data_out);
      end else begin
        $display("[%0t][TR][OK ] addr=0x%0h exp=0x%0h got=0x%0h",
                 $time, address, expected_data, data_out);
      end
    endfunction

    // deep copy
    function Transaction copy();
      Transaction t = new();
      t.address       = this.address;
      t.data_in        = this.data_in;
      t.data_out       = this.data_out;
      t.expected_data  = this.expected_data;
      return t;
    endfunction

  endclass

endpackage
