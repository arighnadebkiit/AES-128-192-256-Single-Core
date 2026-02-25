// aes_unicore.v : Unified AES core (enc/dec + 128/192/256)

module aes_unicore (
  input  clk,
  input  rst_n,
  input  enc_dec,           // 0=enc, 1=dec
  input  [1:0] key_len,     // 00=128, 01=192, 10=256
  input  load_key,
  input  [255:0] key_in,
  input  load_data,
  input  [127:0] data_in,
  input  start,             // pulse
  output busy,
  output reg done,          // 1-cycle pulse
  output [127:0] data_out
);

  // key expansion outputs
  wire         ke_busy;
  wire         ke_done;
  wire [3:0]   nr;          // 10/12/14
  wire [1919:0] rk_flat;

  // internal state/control
  reg [127:0] state_q;
  reg [3:0]   round_q;
  reg         run_q;

  // roundfunc controls
  reg  [3:0]   key_idx;
  reg  [127:0] rk_sel;
  reg          mc_byp;
  wire [127:0] rf_out;

  // keyexp
  aes_keyexpand u_ke (
    .clk     (clk),
    .rst_n   (rst_n),
    .start   (load_key),
    .key_len (key_len),
    .key_in  (key_in),
    .busy    (ke_busy),
    .done    (ke_done),
    .nr      (nr),
    .rk_flat (rk_flat)
  );

  // synthesis-friendly RK mux
  function [127:0] get_rk;
    input [3:0] idx;
    begin
      case (idx)
        4'd0:  get_rk = rk_flat[127:0];
        4'd1:  get_rk = rk_flat[255:128];
        4'd2:  get_rk = rk_flat[383:256];
        4'd3:  get_rk = rk_flat[511:384];
        4'd4:  get_rk = rk_flat[639:512];
        4'd5:  get_rk = rk_flat[767:640];
        4'd6:  get_rk = rk_flat[895:768];
        4'd7:  get_rk = rk_flat[1023:896];
        4'd8:  get_rk = rk_flat[1151:1024];
        4'd9:  get_rk = rk_flat[1279:1152];
        4'd10: get_rk = rk_flat[1407:1280];
        4'd11: get_rk = rk_flat[1535:1408];
        4'd12: get_rk = rk_flat[1663:1536];
        4'd13: get_rk = rk_flat[1791:1664];
        4'd14: get_rk = rk_flat[1919:1792];
        default: get_rk = 128'h0;
      endcase
    end
  endfunction

  // unified round function
  aes_roundfunc u_rf (
    .state_in  (state_q),
    .round_key (rk_sel),
    .inv_mode  (enc_dec),
    .mc_byp    (mc_byp),
    .state_out (rf_out)
  );

  assign busy     = run_q | ke_busy;
  assign data_out = state_q;

  // combinational control for current round
  always @(*) begin
    rk_sel = 128'h0;
    mc_byp = 1'b0;
    key_idx = 4'd0;

    if (run_q) begin
      // ENC uses RK[round_q], DEC uses RK[nr-round_q]
      key_idx = enc_dec ? (nr - round_q) : round_q;
      rk_sel  = get_rk(key_idx);
      mc_byp  = (round_q == nr);
    end
  end

  // sequential: INIT must be latched here (this is what you are missing now)
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state_q <= 128'h0;
      round_q <= 4'd0;
      run_q   <= 1'b0;
      done    <= 1'b0;
    end else begin
      done <= 1'b0;

      // optional explicit load (kept for your interface)
      if (load_data && !run_q) begin
        state_q <= data_in;
      end

      if (!run_q) begin
        if (start && !ke_busy) begin
          state_q <= data_in ^ (enc_dec ? get_rk(nr) : get_rk(4'd0));
          run_q   <= 1'b1;
          round_q <= 4'd1;
        end
      end else begin
        // one AES round per cycle
        state_q <= rf_out;

        if (round_q == nr) begin
          run_q   <= 1'b0;
          round_q <= 4'd0;
          done    <= 1'b1;
        end else begin
          round_q <= round_q + 4'd1;
        end
      end
    end
  end

endmodule