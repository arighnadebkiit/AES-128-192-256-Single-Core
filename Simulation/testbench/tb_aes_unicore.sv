module tb_aes_unicore;
	timeunit 1ns;
	timeprecision 1ps;
	
	localparam int DBG_RK = 1;  // print round keys after expansion
	localparam int DBG_TRACE = 1;  // print per-round state transitions
	
	logic clk;
	logic rst_n;
	logic enc_dec;
	logic [1:0] key_len;
	logic load_key;
	logic [255:0] key_in;
	
	logic load_data;
	logic [127:0] data_in;
	logic start;
	
	logic busy;
	logic done;
	logic [127:0] data_out;
	
	int errors;
	
	logic [127:0] PT;
	logic [255:0] K128, K192, K256;
	logic [127:0] CT128, CT192, CT256;
	
	aes_unicore dut (
    .clk      (clk),
    .rst_n    (rst_n),
    .enc_dec  (enc_dec),
    .key_len  (key_len),
    .load_key (load_key),
    .key_in   (key_in),
    .load_data(load_data),
    .data_in  (data_in),
    .start    (start),
    .busy     (busy),
    .done     (done),
    .data_out (data_out)
  );
  
	// 100 MHz clock
	initial clk = 1'b0;
	always #5 clk = ~clk;
	
	
	// Debug helpers
	int dbg_i;
	int dbg_maxrk;
	int dbg_key_idx;
	int dbg_init_idx;
	logic [127:0] dbg_init_rk;
	
	task automatic dump_round_keys(input int maxrk);
    int ii;
    begin
      $display("---- Round Keys RK0..RK%0d ----", maxrk);
      for (ii = 0; ii <= maxrk; ii++) begin
        $display("RK%0d = %032h", ii, dut.rk_flat[ii*128 +: 128]);
      end
      $display("--------------------------------");
    end
  endtask
  
	// Per-cycle trace: INIT + each round transition + DONE
	always_ff @(posedge clk) begin
    if (DBG_TRACE && rst_n) begin
      // INIT: when start is accepted (core not running, keyexp not busy)
      if (!dut.run_q && start && !dut.ke_busy) begin
        dbg_init_idx = enc_dec ? dut.nr : 0;
        dbg_init_rk  = dut.rk_flat[dbg_init_idx*128 +: 128];
        $display("t=%0t INIT  mode=%s nr=%0d init_idx=%0d init_rk=%032h  data_in=%032h  init_state=%032h",
                 $time, (enc_dec ? "DEC" : "ENC"), dut.nr, dbg_init_idx, dbg_init_rk,
                 data_in, (data_in ^ dbg_init_rk));
      end
	  
	  // ROUND: show state transition computed in combinational logic
      if (dut.run_q) begin
        dbg_key_idx = enc_dec ? (dut.nr - dut.round_q) : dut.round_q;
        $display("t=%0t %s  R%0d  key_idx=%0d mc_byp=%0d  state_in=%032h  -> state_out=%032h  rk_sel=%032h",
         $time, (enc_dec ? "DEC" : "ENC"),
         dut.round_q, dbg_key_idx, dut.mc_byp,
         dut.state_q, dut.rf_out, dut.rk_sel);

      end
	  
	  // DONE pulse
      if (done) begin
        $display("t=%0t DONE mode=%s data_out=%032h", $time, (enc_dec ? "DEC" : "ENC"), data_out);
      end
    end
  end
  
  task automatic do_reset();
    begin
      rst_n     = 1'b0;
      enc_dec   = 1'b0;
      key_len   = 2'b00;
      load_key  = 1'b0;
      key_in    = 256'h0;
      load_data = 1'b0;
      data_in   = 128'h0;
      start     = 1'b0;
      errors    = 0;

      repeat (5) @(posedge clk);
      rst_n = 1'b1;
      repeat (2) @(posedge clk);
    end
  endtask

  task automatic wait_done();
    begin
      while (done !== 1'b1) @(posedge clk);
      @(posedge clk); // consume the pulse
    end
  endtask

  task automatic expand_key(input logic [1:0] kl, input logic [255:0] kin);
    int maxrk;
    begin
      key_len  = kl;
      key_in   = kin;
      load_key = 1'b1;
      @(posedge clk);
      load_key = 1'b0;

      // wait for busy to go high then low (includes ke_busy)
      while (busy !== 1'b1) @(posedge clk);
      while (busy !== 1'b0) @(posedge clk);
      @(posedge clk);

      // Dump round keys after expansion completes
      if (DBG_RK) begin
        unique case (kl)
          2'b00: maxrk = 10; // AES-128
          2'b01: maxrk = 12; // AES-192
          default: maxrk = 14; // AES-256
        endcase
        dump_round_keys(maxrk);
      end
    end
  endtask

    task automatic encrypt_block(input logic [127:0] pt, output logic [127:0] ct);
    begin
      enc_dec   = 1'b0;

      data_in   = pt;
      load_data = 1'b1;
      @(posedge clk);
      load_data = 1'b0;

      start     = 1'b1;
      @(posedge clk);
      start     = 1'b0;

      wait_done();
      ct = data_out;
    end
  endtask

  task automatic decrypt_block(input logic [127:0] ct, output logic [127:0] pt);
    begin
      enc_dec   = 1'b1;

      data_in   = ct;
      load_data = 1'b1;
      @(posedge clk);
      load_data = 1'b0;

      start     = 1'b1;
      @(posedge clk);
      start     = 1'b0;

      wait_done();
      pt = data_out;
    end
  endtask

  task automatic check(input logic [127:0] got, input logic [127:0] exp, input string msg);
    begin
      if (got !== exp) begin
        $display("FAIL: %s", msg);
        $display("  got = %032h", got);
        $display("  exp = %032h", exp);
        errors++;
      end else begin
        $display("PASS: %s : %032h", msg, got);
      end
    end
  endtask

  task automatic run_kat(
    input string name;
    input logic [1:0]    kl;
    input logic [255:0]  kin;
    input logic [127:0]  pt;
    input logic [127:0]  exp_ct
	);
    logic [127:0] ct_got;
    logic [127:0] pt_got;
    begin
      $display("\n=== %s ===", name);
      expand_key(kl, kin);

      encrypt_block(pt, ct_got);
      check(ct_got, exp_ct, "ENC");

      decrypt_block(ct_got, pt_got);
      check(pt_got, pt, "DEC");
    end
  endtask

  // =============================
  // Main
  // =============================
  initial begin
    do_reset();

    // FIPS-197 plaintext
    PT = 128'h00112233445566778899aabbccddeeff;

    // AES-128 key in low 128 bits; MS 128 = 0
    K128  = {128'h0, 128'h000102030405060708090a0b0c0d0e0f};
    CT128 = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;

    // AES-192 key in low 192 bits; MS 64 = 0
    K192  = {64'h0, 192'h000102030405060708090a0b0c0d0e0f1011121314151617};
    CT192 = 128'hdda97ca4864cdfe06eaf70a0ec0d7191;

    // AES-256 key is full 256 bits
    K256  = 256'h000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f;
    CT256 = 128'h8ea2b7ca516745bfeafc49904b496089;

    run_kat("AES-128 KAT", 2'b00, K128, PT, CT128);
    run_kat("AES-192 KAT", 2'b01, K192, PT, CT192);
    run_kat("AES-256 KAT", 2'b10, K256, PT, CT256);

    if (errors == 0) $display("\nALL TESTS PASSED.");
    else             $display("\nTESTS FAILED. errors=%0d", errors);

    $finish;
  end


endmodule