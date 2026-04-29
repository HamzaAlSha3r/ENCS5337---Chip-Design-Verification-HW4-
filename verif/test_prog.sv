import trans_pkg::*;

program test(mem_if.TB mif);

  localparam int N_TXN = 50; 

  Transaction gen_q[$];   // Generated transactions
  Transaction exp_q[$];   // Expected transactions 
  Transaction out_q[$];   // Collected output transactions from the monitor

  // Reference model memory to compute expected read data
  logic [8:0] ref_mem[int];

  // -------------------------
  // Task 1: Generate
  // -------------------------
  task generate_transactions();
  Transaction t;
  // Randomize address and data_in in the constructor then Push a deep copy into the generation queue 
    for (int i = 0; i < N_TXN; i++) begin
      t = new();               
      gen_q.push_back(t.copy()); 
    end
    $display("[%0t][GEN] Generated %0d transactions", $time, N_TXN);
  endtask

  // -------------------------
  // Task 2: Driver (write phase then read phase)
  // -------------------------
  task driver();
    Transaction t;

    // Initialize interface signals by the clocking block
    mif.cb.write   <= 0;
    mif.cb.read    <= 0;
    mif.cb.data_in <= '0;
    mif.cb.address <= '0;

    // write all transactions
    for (int i = 0; i < N_TXN; i++) begin
      t = gen_q[i];

      // Expected packed data = {parity_bit, data_in}
      t.expected_data   = {^t.data_in, t.data_in};
      ref_mem[t.address] = t.expected_data;

      @(mif.cb);
      mif.cb.write   <= 1;
      mif.cb.read    <= 0;
      mif.cb.address <= t.address;
      mif.cb.data_in <= t.data_in;

      $display("[%0t][DRV][WR] i=%0d addr=0x%0h data_in=0x%0h exp=0x%0h",
               $time, i, t.address, t.data_in, t.expected_data);
    end

    // Deassert write
    @(mif.cb);
    mif.cb.write <= 0;
    mif.cb.read  <= 0;

    // READ all transactions
    for (int i = 0; i < N_TXN; i++) begin
      t = gen_q[i].copy();
      t.expected_data = ref_mem[t.address];
      exp_q.push_back(t.copy());

      @(mif.cb);
      mif.cb.write   <= 0;
      mif.cb.read    <= 1;
      mif.cb.address <= t.address;

      $display("[%0t][DRV][RD] i=%0d addr=0x%0h exp=0x%0h",
               $time, i, t.address, t.expected_data);
    end

	// Keep read asserted for one extra cycle (no change)
	@(mif.cb);
	
	// Deassert read on the next cycle
	mif.cb.read <= 0;
	@(mif.cb);

  endtask

  // -------------------------
  // Task 3: Monitor 
  // -------------------------
  // -------------------------
  // Task 3: Monitor (collect read data_out)
  // -------------------------
  task monitor();
    Transaction t;

    int collected = 0;

    logic        prev_read;
    logic [15:0] prev_addr;

    prev_read = 0;
    prev_addr = '0;

    forever begin
      @(mif.cb);

      // If previous cycle had read asserted, then this cycle's data_out is valid for prev_addr
      if (prev_read) begin
        t = new();
        t.address  = prev_addr;
        t.data_out = mif.cb.data_out;   
        out_q.push_back(t);
        t.print_data_out();

        collected++;
        if (collected == N_TXN) begin
          $display("[%0t][MON] Collected %0d read outputs", $time, N_TXN);
          break;
        end
      end

      // use the sampled copies from clocking block to update history for next cycle
      prev_read = mif.cb.read_s;
      prev_addr = mif.cb.address_s;
    end
  endtask

  // -------------------------
  // Task 4: Checker
  // -------------------------
  task checker();
    Transaction exp_t, got_t;

    // Wait until both expected and output queues are full
    wait (out_q.size() == N_TXN && exp_q.size() == N_TXN);

    for (int i = 0; i < N_TXN; i++) begin
      exp_t = exp_q.pop_front();
      got_t = out_q.pop_front();

      // Assign the expected data to the collected transaction and check it
      got_t.expected_data = exp_t.expected_data;
      got_t.address       = exp_t.address;
      got_t.check();
    end

    // Print final static error count
    Transaction::print_error();

    if (Transaction::error == 0) $display("TEST PASS");
    else                         $display("TEST FAIL");

    $finish;
  endtask

  // Main program flow
  initial begin
    $display("=== HW4 program test start ===");
    generate_transactions();

    fork
      driver();
      monitor();
      checker();
    join  // wait for tasks to finish

  end
endprogram