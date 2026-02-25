// aes_keyexpand.v : AES key expansion (128/192/256)

module aes_keyexpand (
  input clk,
  input rst_n,
  input start,
  input [1:0] key_len,      // 00 = 128, 01 = 192, 10 = 256
  input [255:0] key_in,
  output reg busy,
  output reg done,
  output reg [3:0] nr,           // 10/12/14
  output reg [1919:0] rk_flat    // rk_flat holds RK0..RK14 as 15*128 = 1920 bits
);
  `include "aes_func.vh"

  // AES key schedule is usually described using 32-bit words
  // AES-128, Nk = 4 words of key, total words = 4 * (Nr + 1) = 44
  // AES-192, Nk = 6, total words = 4 * (Nr + 1) = 52
  // AES-256, Nk = 8, total words = 4 * (Nr + 1) = 60
  
  reg [31:0] w [0:59]; // holds one new word per clock when busy = 1

  reg [3:0] Nk_reg;          // 4/6/8
  reg [6:0] total_words_reg; // 44/52/60
  reg [6:0] iw_reg;      // next word index to generate
  
  reg [2:0] modNk_reg; 
  reg [2:0] nk_minus1_reg;
  reg [1:0] mod4_reg;
  
  reg [3:0] rcon_idx_reg;
  reg [3:0] rk_round_reg;
  
  reg [31:0] temp;
  reg [31:0] w_next;
  reg do_core;
  reg do_extra;
  reg [127:0] rk_data;


  function [127:0] pack_rk;
    input [31:0] a0, a1, a2, a3;
    begin
      pack_rk = {a0,a1,a2,a3};
    end
  endfunction
  
  task write_rk;
    input [3:0] idx;
    input [127:0] data;
    begin
      case (idx)
        4'd0: rk_flat[127:0] <= data;
        4'd1: rk_flat[255:128] <= data;
        4'd2: rk_flat[383:256] <= data;
        4'd3: rk_flat[511:384] <= data;
        4'd4: rk_flat[639:512] <= data;
        4'd5: rk_flat[767:640] <= data;
        4'd6: rk_flat[895:768] <= data;
        4'd7: rk_flat[1023:896] <= data;
        4'd8: rk_flat[1151:1024] <= data;
        4'd9: rk_flat[1279:1152] <= data;
        4'd10: rk_flat[1407:1280] <= data;
        4'd11: rk_flat[1535:1408] <= data;
        4'd12: rk_flat[1663:1536] <= data;
        4'd13: rk_flat[1791:1664] <= data;
        4'd14: rk_flat[1919:1792] <= data;
        default: ; // do nothing
      endcase
    end
  endtask

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      busy <= 1'b0;
      done <= 1'b0;
      nr   <= 4'd0;
      rk_flat <= {1920{1'b0}};

      Nk_reg <= 4'd0;
      total_words_reg <= 7'd0;
      iw_reg <= 7'd0;

      modNk_reg <= 3'd0;
      nk_minus1_reg <= 3'd0;
      mod4_reg <= 2'd0;

      rcon_idx_reg <= 4'd0;
      rk_round_reg <= 4'd0;

      temp <= 32'h0;
      w_next <= 32'h0;
      do_core <= 1'b0;
      do_extra <= 1'b0;
      rk_data <= 128'h0;
	  
	  w[0] <= 32'h0;  w[1] <= 32'h0; w[2] <= 32'h0; w[3] <= 32'h0;
	  w[4] <= 32'h0;  w[5] <= 32'h0; w[6] <= 32'h0; w[7] <= 32'h0;
	  w[8] <= 32'h0;  w[9] <= 32'h0; w[10] <= 32'h0; w[11] <= 32'h0;
	  w[12] <= 32'h0; w[13] <= 32'h0; w[14] <= 32'h0; w[15] <= 32'h0;
	  w[16] <= 32'h0; w[17] <= 32'h0; w[18] <= 32'h0; w[19] <= 32'h0;
	  w[20] <= 32'h0; w[21] <= 32'h0; w[22] <= 32'h0; w[23] <= 32'h0;
	  w[24] <= 32'h0; w[25] <= 32'h0; w[26] <= 32'h0; w[27] <= 32'h0;
	  w[28] <= 32'h0; w[29] <= 32'h0; w[30] <= 32'h0; w[31] <= 32'h0;
	  w[32] <= 32'h0; w[33] <= 32'h0; w[34] <= 32'h0; w[35] <= 32'h0;
	  w[36] <= 32'h0; w[37] <= 32'h0; w[38] <= 32'h0; w[39] <= 32'h0;
	  w[40] <= 32'h0; w[41] <= 32'h0; w[42] <= 32'h0; w[43] <= 32'h0;
	  w[44] <= 32'h0; w[45] <= 32'h0; w[46] <= 32'h0; w[47] <= 32'h0;
	  w[48] <= 32'h0; w[49] <= 32'h0; w[50] <= 32'h0; w[51] <= 32'h0;
	  w[52] <= 32'h0; w[53] <= 32'h0; w[54] <= 32'h0; w[55] <= 32'h0;
	  w[56] <= 32'h0; w[57] <= 32'h0; w[58] <= 32'h0; w[59] <= 32'h0;

    end else begin
      done <= 1'b0; // pulse

      
      if (start && !busy) begin
        busy <= 1'b1;

        // Default clear (optional)
        // rk_flat <= rk_flat; // keep previous unless overwritten

        // Decode and load w[0..Nk-1] using fixed slices only
        case (key_len)
          2'b00: begin // AES-128
            nr <= 4'd10;
            Nk_reg <= 4'd4;
            total_words_reg <= 7'd44;
            nk_minus1_reg <= 3'd3;

            // w0..w3 from key_in[127:0]
            w[0] <= key_in[127:96];
            w[1] <= key_in[95:64];
            w[2] <= key_in[63:32];
            w[3] <= key_in[31:0];

            // RK0 = key_in[127:0]
            write_rk(4'd0, key_in[127:0]);

            // next word to generate
            iw_reg <= 7'd4;

            // counters at iw = Nk
            modNk_reg <= 3'd0;     // 4 % 4 = 0
            mod4_reg  <= 2'd0;     // 4 % 4 = 0
            rcon_idx_reg <= 4'd1;  // first use is Rcon(1)
            rk_round_reg <= 4'd1;  // next is RK1
          end

          2'b01: begin // AES-192
            nr <= 4'd12;
            Nk_reg <= 4'd6;
            total_words_reg <= 7'd52;
            nk_minus1_reg <= 3'd5;

            // w0..w5 from key_in[191:0]
            w[0] <= key_in[191:160];
            w[1] <= key_in[159:128];
            w[2] <= key_in[127:96];
            w[3] <= key_in[95:64];
            w[4] <= key_in[63:32];
            w[5] <= key_in[31:0];

            // RK0 = key_in[191:64] (top 128 of 192-bit key region)
            write_rk(4'd0, key_in[191:64]);

            iw_reg <= 7'd6;

            // counters at iw = 6
            modNk_reg <= 3'd0;     // 6 % 6 = 0
            mod4_reg  <= 2'd2;     // 6 % 4 = 2
            rcon_idx_reg <= 4'd1;
            rk_round_reg <= 4'd1;
          end

          default: begin // AES-256 (2'b10 or others)
            nr <= 4'd14;
            Nk_reg <= 4'd8;
            total_words_reg <= 7'd60;
            nk_minus1_reg <= 3'd7;

            // w0..w7 from key_in[255:0]
            w[0] <= key_in[255:224];
            w[1] <= key_in[223:192];
            w[2] <= key_in[191:160];
            w[3] <= key_in[159:128];
            w[4] <= key_in[127:96];
            w[5] <= key_in[95:64];
            w[6] <= key_in[63:32];
            w[7] <= key_in[31:0];

            // RK0 = key_in[255:128]
            write_rk(4'd0, key_in[255:128]);

            // FIX: RK1 = key_in[127:0] (words w4..w7 are already available)
            write_rk(4'd1, key_in[127:0]);

            iw_reg <= 7'd8;

            // counters at iw = 8
            modNk_reg <= 3'd0;     // 8 % 8 = 0
            mod4_reg  <= 2'd0;     // 8 % 4 = 0
            rcon_idx_reg <= 4'd1;
            rk_round_reg <= 4'd2;  // next is RK2 (since RK1 already written)
          end
        endcase
      end

      
      // BUSY: generate 1 word per cycle
      
      else if (busy) begin
        if (iw_reg < total_words_reg) begin
          // conditions without % or /
          do_core  <= (modNk_reg == 3'd0);
          do_extra <= ((Nk_reg == 4'd8) && (modNk_reg == 3'd4)); // AES-256 special

          // compute next word
          temp = w[iw_reg - 1];

          if (modNk_reg == 3'd0) begin
            temp = subword(rotword(temp)) ^ rconst(rcon_idx_reg);
          end else if ((Nk_reg == 4'd8) && (modNk_reg == 3'd4)) begin
            temp = subword(temp);
          end

          w_next = w[iw_reg - Nk_reg] ^ temp;
          w[iw_reg] <= w_next;

          // emit round key when iw % 4 == 3
          if (mod4_reg == 2'd3) begin
            rk_data = pack_rk(w[iw_reg-3], w[iw_reg-2], w[iw_reg-1], w_next);
            write_rk(rk_round_reg, rk_data);
            rk_round_reg <= rk_round_reg + 4'd1;
          end

          // update rcon index each time we were at iw%Nk==0 (i.e., modNk==0)
          if (modNk_reg == 3'd0) begin
            rcon_idx_reg <= rcon_idx_reg + 4'd1;
          end

          // advance iw
          iw_reg <= iw_reg + 7'd1;

          // update mod4 (wrap 0..3)
          if (mod4_reg == 2'd3) mod4_reg <= 2'd0;
          else                  mod4_reg <= mod4_reg + 2'd1;

          // update modNk (wrap 0..Nk-1 using nk_minus1_reg)
          if (modNk_reg == nk_minus1_reg) modNk_reg <= 3'd0;
          else                            modNk_reg <= modNk_reg + 3'd1;

        end else begin
          busy <= 1'b0;
          done <= 1'b1;
        end
      end
    end
  end

endmodule
