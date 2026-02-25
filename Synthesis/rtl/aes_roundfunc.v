// aes_roundfunc.v : unified AES round (enc/dec)

module aes_roundfunc (
  input  [127:0] state_in,
  input  [127:0] round_key,
  input  inv_mode,   // 0=enc, 1=dec
  input  mc_byp,  // 1=bypass MixColumns in final round
  output [127:0] state_out
);
  `include "aes_func.vh"

  reg [127:0] sr, sb, pre_xor, mc, post_xor;

  always @(*) begin
    sr = aes_shiftrows128(state_in, inv_mode);
    sb = aes_subbytes128(sr, inv_mode);

    // dec: XOR before InvMixColumns; enc: XOR after MixColumns
    pre_xor = inv_mode ? (sb ^ round_key) : sb;

    mc = mc_byp ? pre_xor : aes_mixcolumns128(pre_xor, inv_mode);

    post_xor = inv_mode ? mc : (mc ^ round_key);

  end

  assign state_out = post_xor;

endmodule
