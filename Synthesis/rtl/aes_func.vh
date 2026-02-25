// GF(2^8) x-time (polynomial 0x11B)
function [7:0] xtime;
	input [7:0] a;
	begin
		if(a[7]) xtime = (a << 1) ^ 8'h1B;
		else     xtime = (a << 1);
	end
endfunction

function [7:0] aes_mul2; 
	input [7:0] a; 
	begin 
		aes_mul2 = xtime(a); 
	end 
endfunction

function [7:0] aes_mul3; 
	input [7:0] a; 
	begin 
		aes_mul3 = xtime(a) ^ a; 
	end 
endfunction

function [7:0] aes_mul9;
  input [7:0] a;
  reg [7:0] x2, x4, x8;
  begin
    x2 = xtime(a);
    x4 = xtime(x2);
    x8 = xtime(x4);
    aes_mul9 = x8 ^ a;
  end
endfunction

function [7:0] aes_mul11;
  input [7:0] a;
  reg [7:0] x2, x4, x8;
  begin
    x2 = xtime(a);
    x4 = xtime(x2);
    x8 = xtime(x4);
    aes_mul11 = x8 ^ x2 ^ a;
  end
endfunction

function [7:0] aes_mul13;
  input [7:0] a;
  reg [7:0] x2, x4, x8;
  begin
    x2 = xtime(a);
    x4 = xtime(x2);
    x8 = xtime(x4);
    aes_mul13 = x8 ^ x4 ^ a;
  end
endfunction

function [7:0] aes_mul14;
  input [7:0] a;
  reg [7:0] x2, x4, x8;
  begin
    x2 = xtime(a);
    x4 = xtime(x2);
    x8 = xtime(x4);
    aes_mul14 = x8 ^ x4 ^ x2;
  end
endfunction

// Generic GF multiply (used for inversion exponentiation)
function [7:0] gf_mul;
	input [7:0] a;
	input [7:0] b;
	reg pp0, pp14;
	reg [1:0] pp1, pp13;
	reg [2:0] pp2, pp12;
	reg [3:0] pp3, pp11;
	reg [4:0] pp4, pp10;
	reg [5:0] pp5, pp9;
	reg [6:0] pp6, pp8;
	reg [7:0] pp7;
	reg w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11, w12, w13, w14, w15, w16, w17, w18, w19, w20, w21, w22, w23, w24, w25, w26, w27, w28, w29, w30, w31, w32, w33, w34, w35, w36, w37, w38, w39, w40, w41, w42, w43, w44, w45, w46, w47, w48, w49, w50, w51, w52, w53, w54, w55, w56, w57, w58, w59, w60, w61, w62, w63, w64, w65;
	begin
		pp0 = a[0] & b[0];
		pp1[0] = a[1] & b[0];
		pp1[1] = a[0] & b[1];
		pp2[0] = a[2] & b[0];
		pp2[1] = a[1] & b[1];
		pp2[2] = a[0] & b[2];
		pp3[0] = a[3] & b[0];
		pp3[1] = a[2] & b[1];
		pp3[2] = a[1] & b[2];
		pp3[3] = a[0] & b[3];
		pp4[0] = a[4] & b[0];
		pp4[1] = a[3] & b[1];
		pp4[2] = a[2] & b[2];
		pp4[3] = a[1] & b[3];
		pp4[4] = a[0] & b[4];
		pp5[0] = a[5] & b[0];
		pp5[1] = a[4] & b[1];	
		pp5[2] = a[3] & b[2];
		pp5[3] = a[2] & b[3];
		pp5[4] = a[1] & b[4];
		pp5[5] = a[0] & b[5];
		pp6[0] = a[6] & b[0];
		pp6[1] = a[5] & b[1];
		pp6[2] = a[4] & b[2];
		pp6[3] = a[3] & b[3];
		pp6[4] = a[2] & b[4];
		pp6[5] = a[1] & b[5];
		pp6[6] = a[0] & b[6];
		pp7[0] = a[7] & b[0];
		pp7[1] = a[6] & b[1];
		pp7[2] = a[5] & b[2];
		pp7[3] = a[4] & b[3];
		pp7[4] = a[3] & b[4];
		pp7[5] = a[2] & b[5];
		pp7[6] = a[1] & b[6];
		pp7[7] = a[0] & b[7];
		pp8[0] = a[7] & b[1];
		pp8[1] = a[6] & b[2];
		pp8[2] = a[5] & b[3];
		pp8[3] = a[4] & b[4];
		pp8[4] = a[3] & b[5];
		pp8[5] = a[2] & b[6];
		pp8[6] = a[1] & b[7];
		pp9[0] = a[7] & b[2];
		pp9[1] = a[6] & b[3];
		pp9[2] = a[5] & b[4];
		pp9[3] = a[4] & b[5];
		pp9[4] = a[3] & b[6];
		pp9[5] = a[2] & b[7];
		pp10[0] = a[7] & b[3];
		pp10[1] = a[6] & b[4];
		pp10[2] = a[5] & b[5];
		pp10[3] = a[4] & b[6];
		pp10[4] = a[3] & b[7];
		pp11[0] = a[7] & b[4];
		pp11[1] = a[6] & b[5];
		pp11[2] = a[5] & b[6];
		pp11[3] = a[4] & b[7];
		pp12[0] = a[7] & b[5];
		pp12[1] = a[6] & b[6];
		pp12[2] = a[5] & b[7];
		pp13[0] = a[7] & b[6];
		pp13[1] = a[6] & b[7];
		pp14 = a[7] & b[7];
		w1 = pp1[0] ^ pp1[1];
		w2 = pp2[0] ^ pp2[1];
		w3 = pp2[2] ^ w2;
		w4 = pp3[0] ^ pp3[1];
		w5 = pp3[2] ^ pp3[3];
		w6 = w4 ^ w5;
		w7 = pp4[0] ^ pp4[1];
		w8 = pp4[2] ^ pp4[3];
		w9 = pp4[4] ^ w7;
		w10 = w8 ^ w9;
		w11 = pp5[0] ^ pp5[1];
		w12 = pp5[2] ^ pp5[3];
		w13 = pp5[4] ^ pp5[5];
		w14 = w11 ^ w12;
		w15 = w13 ^ w14;
		w16 = pp6[0] ^ pp6[1];
		w17 = pp6[2] ^ pp6[3];
		w18 = pp6[4] ^ pp6[5];
		w19 = pp6[6] ^ w16;
		w20 = w17 ^ w18;
		w21 = w19 ^ w20;
		w22 = pp7[0] ^ pp7[1];
		w23 = pp7[2] ^ pp7[3];
		w24 = pp7[4] ^ pp7[5];
		w25 = pp7[6] ^ pp7[7];
		w26 = w22 ^ w23;
		w27 = w24 ^ w25;
		w28 = w26 ^ w27;
		w29 = pp8[0] ^ pp8[1];
		w30 = pp8[2] ^ pp8[3];
		w31 = pp8[4] ^ pp8[5];
		w32 = pp8[6] ^ w29;
		w33 = w30 ^ w31;
		w34 = w32 ^ w33;
		w35 = pp9[0] ^ pp9[1];
		w36 = pp9[2] ^ pp9[3];
		w37 = pp9[4] ^ pp9[5];
		w38 = w35 ^ w36;
		w39 = w37 ^ w38;
		w40 = pp10[0] ^ pp10[1];
		w41 = pp10[2] ^ pp10[3];
		w42 = pp10[4] ^ w40;
		w43 = w41 ^ w42;
		w44 = pp11[0] ^ pp11[1];
		w45 = pp11[2] ^ pp11[3];
		w46 = w44 ^ w45;
		w47 = pp12[0] ^ pp12[1];
		w48 = pp12[2] ^ w47;
		w49 = pp13[0] ^ pp13[1];
		w50 = pp0 ^ w34;
		w51 = w48 ^ w49;
		w52 = w34 ^ w39;
		w53 = w48 ^ pp14;
		w54 = w52 ^ w53;
		w55 = w3 ^ w39;
		w56 = w43 ^ w49;
		w57 = w34 ^ w46;
		w58 = w6 ^ w57;
		w59 = w53 ^ w56;
		w60 = w10 ^ w39;
		w61 = w57 ^ pp14;
		w62 = w15 ^ w39;
		w63 = w43 ^ w48;
		w64 = w21 ^ w46;
		w65 = w28 ^ w46;
		gf_mul[0] = w50 ^ w51;
		gf_mul[1] = w1 ^ w54;
		gf_mul[2] = w55 ^ w56;
		gf_mul[3] = w58 ^ w59;
		gf_mul[4] = w60 ^ w61;
		gf_mul[5] = w62 ^ w63;
		gf_mul[6] = w56 ^ w64;
		gf_mul[7] = w53 ^ w65;
	end
endfunction

function [7:0] gf_sqr;
	input [7:0] a;
	reg w1, w2, w3;
	begin
		w1 = a[4] ^ a[6];
		w2 = a[5] ^ a[6];
		w3 = a[4] ^ a[7];
		gf_sqr[0] = a[0] ^ w1;
		gf_sqr[1] = a[7] ^ w1;
		gf_sqr[2] = a[1] ^ a[5];
		gf_sqr[3] = w2 ^ w3;
		gf_sqr[4] = a[2] ^ w3;
		gf_sqr[5] = w2;
		gf_sqr[6] = a[3] ^ a[5];
		gf_sqr[7] = a[6] ^ a[7];
	end
endfunction

function [7:0] gf_inv;
	input [7:0] a;
	reg [7:0] a2, a4, a8, a16, a32, a64, a128;
	reg [7:0] t;
	begin
		if (a == 8'h00) gf_inv = 8'h00;
		else begin
			a2 = gf_sqr(a);
			a4 = gf_sqr(a2);
			a8 = gf_sqr(a4);
			a16 = gf_sqr(a8);
			a32 = gf_sqr(a16);
			a64 = gf_sqr(a32);
			a128 = gf_sqr(a64);
			
			t = gf_mul(a2, a4);
			t = gf_mul(t, a8);
			t = gf_mul(t, a16);
			t = gf_mul(t, a32);
			t = gf_mul(t, a64);
			t = gf_mul(t, a128);
			gf_inv = t;
		end
	end
endfunction

// Forward affine 0x63
function [7:0] affine;
	input [7:0] a;
	reg w1, w2, w3, w4, w5, w6, w7, w8;
	begin
		w1 = a[0] ^ a[1];
		w2 = a[2] ^ a[3];
		w3 = a[4] ^ a[5];
		w4 = a[6] ^ a[7];
		w5 = w1 ^ w2;
		w6 = w3 ^ w4;
		w7 = w1 ^ w4;
		w8 = w2 ^ w3;
		affine[0] = ~a[0] ^ w6;
		affine[1] = ~a[5] ^ w7;
		affine[2] = a[2] ^ w7;
		affine[3] = a[7] ^ w5;
		affine[4] = a[4] ^ w5;
		affine[5] = ~a[1] ^ w8;
		affine[6] = ~a[6] ^ w8;
		affine[7] = a[3] ^ w6;
	end
endfunction

// Inverse affine (0x05)
function [7:0] inv_affine;
	input [7:0] a;
	reg w1, w2, w3, w4, w5;
	begin
		w1 = a[2] ^ a[5];
		w2 = a[3] ^ a[6];
		w3 = a[4] ^ a[7];
		w4 = a[3] ^ a[5];
		w5 = a[4] ^ a[6];
		inv_affine[0] = ~a[7] ^ w1;
		inv_affine[1] = a[0] ^ w2;
		inv_affine[2] = ~a[1] ^ w3;
		inv_affine[3] = a[0] ^ w1;
		inv_affine[4] = a[1] ^ w2;
		inv_affine[5] = a[2] ^ w3;
		inv_affine[6] = a[0] ^ w4;
		inv_affine[7] = a[1] ^ w5;
	end
endfunction

// Unified S-box
// S-box: mode = 0
// inverse S-box: mode = 1
function [7:0] sbox;
	input [7:0] x;
	input inv_mode;
	begin
		if(inv_mode == 1'b0) sbox = affine(gf_inv(x));
		else                 sbox = gf_inv(inv_affine(x));
	end
endfunction

// AES Key Expansion Operations
// RotWord: 1 byte circular left shift on a word
function [31:0] rotword;
	input [31:0] w;
	begin
		rotword = {w[23:0], w[31:24]};
	end
endfunction

// SubWord: a byte substitution on each byte of RotWord output
function [31:0] subword;
	input [31:0] w;
	reg [7:0] b0, b1, b2, b3;
	begin
		b0 = sbox(w[31:24], 1'b0);
		b1 = sbox(w[23:16], 1'b0);
		b2 = sbox(w[15:8], 1'b0);
		b3 = sbox(w[7:0], 1'b0);
		subword = {b0, b1, b2, b3};
	end
endfunction

// Rcon[idx] = {RC, 24'h0}, idx starts at 1
function [31:0] rconst;
  input integer idx; // 1..14
  begin
    case (idx)
      1:  rconst = 32'h01_00_00_00;
      2:  rconst = 32'h02_00_00_00;
      3:  rconst = 32'h04_00_00_00;
      4:  rconst = 32'h08_00_00_00;
      5:  rconst = 32'h10_00_00_00;
      6:  rconst = 32'h20_00_00_00;
      7:  rconst = 32'h40_00_00_00;
      8:  rconst = 32'h80_00_00_00;
      9:  rconst = 32'h1B_00_00_00;
      10: rconst = 32'h36_00_00_00;
      11: rconst = 32'h6C_00_00_00;
      12: rconst = 32'hD8_00_00_00;
      13: rconst = 32'hAB_00_00_00;
      14: rconst = 32'h4D_00_00_00;
      default: rconst = 32'h00_00_00_00; // safe default
    endcase
  end
endfunction

function [7:0] aes_getb128;
  input [127:0] s;
  input integer idx;
  begin
    aes_getb128 = s[127 - 8*idx -: 8];
  end
endfunction

function [127:0] aes_setb128;
  input [127:0] s;
  input integer idx;
  input [7:0] v;
  reg [127:0] t;
  begin
    t = s;
    t[127 - 8*idx -: 8] = v;
    aes_setb128 = t;
  end
endfunction

function [127:0] aes_subbytes128;
  input [127:0] s;
  input inv_mode;
  reg [127:0] t;
  begin
    // Each byte substituted independently
    t[127:120] = sbox(s[127:120], inv_mode); 
    t[119:112] = sbox(s[119:112], inv_mode); 
    t[111:104] = sbox(s[111:104], inv_mode); 
    t[103:96] = sbox(s[103:96],  inv_mode); 

    t[95:88] = sbox(s[95:88], inv_mode); 
    t[87:80] = sbox(s[87:80], inv_mode); 
    t[79:72] = sbox(s[79:72], inv_mode); 
    t[71:64] = sbox(s[71:64], inv_mode); 

    t[63:56] = sbox(s[63:56], inv_mode); 
    t[55:48] = sbox(s[55:48], inv_mode); 
    t[47:40] = sbox(s[47:40], inv_mode); 
    t[39:32] = sbox(s[39:32], inv_mode); 

    t[31:24] = sbox(s[31:24], inv_mode); 
    t[23:16] = sbox(s[23:16], inv_mode); 
    t[15:8] = sbox(s[15:8], inv_mode); 
    t[7:0] = sbox(s[7:0], inv_mode);

    aes_subbytes128 = t;
  end
endfunction


function [127:0] aes_shiftrows128;
  input [127:0] s;
  input inv_mode;
  begin
    if (!inv_mode) begin
      // Forward ShiftRows (ENC): row r shifts left by r
      aes_shiftrows128 = {
        s[127:120], s[87:80], s[47:40], s[7:0], s[95:88], s[55:48], s[15:8], s[103:96], s[63:56], s[23:16], s[111:104], s[71:64], s[31:24], s[119:112], s[79:72], s[39:32]
	 };
    end else begin
      // Inverse ShiftRows (DEC): row r shifts right by r
      aes_shiftrows128 = {
        s[127:120], s[23:16], s[47:40], s[71:64], s[95:88], s[119:112], s[15:8], s[39:32], s[63:56], s[87:80], s[111:104], s[7:0], s[31:24], s[55:48], s[79:72], s[103:96]   
      };
    end
  end
endfunction

function [127:0] aes_mixcolumns128;
  input [127:0] s;
  input inv_mode;

  // column bytes
  reg [7:0] c0s0,c0s1,c0s2,c0s3;
  reg [7:0] c1s0,c1s1,c1s2,c1s3;
  reg [7:0] c2s0,c2s1,c2s2,c2s3;
  reg [7:0] c3s0,c3s1,c3s2,c3s3;

  // outputs per column
  reg [7:0] c0o0,c0o1,c0o2,c0o3;
  reg [7:0] c1o0,c1o1,c1o2,c1o3;
  reg [7:0] c2o0,c2o1,c2o2,c2o3;
  reg [7:0] c3o0,c3o1,c3o2,c3o3;

  begin
    // Column 0
    c0s0 = s[127:120];
    c0s1 = s[119:112];
    c0s2 = s[111:104];
    c0s3 = s[103:96];

    // Column 1
    c1s0 = s[95:88];
    c1s1 = s[87:80];
    c1s2 = s[79:72];
    c1s3 = s[71:64];

    // Column 2
    c2s0 = s[63:56];
    c2s1 = s[55:48];
    c2s2 = s[47:40];
    c2s3 = s[39:32];

    // Column 3
    c3s0 = s[31:24];
    c3s1 = s[23:16];
    c3s2 = s[15:8];
    c3s3 = s[7:0];

    if (!inv_mode) begin
      // ==========================================================
      // Forward MixColumns
      // o0 = 2*s0 ^ 3*s1 ^ 1*s2 ^ 1*s3
      // o1 = 1*s0 ^ 2*s1 ^ 3*s2 ^ 1*s3
      // o2 = 1*s0 ^ 1*s1 ^ 2*s2 ^ 3*s3
      // o3 = 3*s0 ^ 1*s1 ^ 1*s2 ^ 2*s3
      // ==========================================================

      // Column 0
      c0o0 = aes_mul2(c0s0) ^ aes_mul3(c0s1) ^ c0s2 ^ c0s3;
      c0o1 = c0s0 ^ aes_mul2(c0s1) ^ aes_mul3(c0s2) ^ c0s3;
      c0o2 = c0s0 ^ c0s1 ^ aes_mul2(c0s2) ^ aes_mul3(c0s3);
      c0o3 = aes_mul3(c0s0) ^ c0s1 ^ c0s2 ^ aes_mul2(c0s3);

      // Column 1
      c1o0 = aes_mul2(c1s0) ^ aes_mul3(c1s1) ^ c1s2 ^ c1s3;
      c1o1 = c1s0 ^ aes_mul2(c1s1) ^ aes_mul3(c1s2) ^ c1s3;
      c1o2 = c1s0 ^ c1s1 ^ aes_mul2(c1s2) ^ aes_mul3(c1s3);
      c1o3 = aes_mul3(c1s0) ^ c1s1 ^ c1s2 ^ aes_mul2(c1s3);

      // Column 2
      c2o0 = aes_mul2(c2s0) ^ aes_mul3(c2s1) ^ c2s2 ^ c2s3;
      c2o1 = c2s0 ^ aes_mul2(c2s1) ^ aes_mul3(c2s2) ^ c2s3;
      c2o2 = c2s0 ^ c2s1 ^ aes_mul2(c2s2) ^ aes_mul3(c2s3);
      c2o3 = aes_mul3(c2s0) ^ c2s1 ^ c2s2 ^ aes_mul2(c2s3);

      // Column 3
      c3o0 = aes_mul2(c3s0) ^ aes_mul3(c3s1) ^ c3s2 ^ c3s3;
      c3o1 = c3s0 ^ aes_mul2(c3s1) ^ aes_mul3(c3s2) ^ c3s3;
      c3o2 = c3s0 ^ c3s1 ^ aes_mul2(c3s2) ^ aes_mul3(c3s3);
      c3o3 = aes_mul3(c3s0) ^ c3s1 ^ c3s2 ^ aes_mul2(c3s3);

    end else begin
      // ==========================================================
      // Inverse MixColumns
      // o0 = 14*s0 ^ 11*s1 ^ 13*s2 ^  9*s3
      // o1 =  9*s0 ^ 14*s1 ^ 11*s2 ^ 13*s3
      // o2 = 13*s0 ^  9*s1 ^ 14*s2 ^ 11*s3
      // o3 = 11*s0 ^ 13*s1 ^  9*s2 ^ 14*s3
      // ==========================================================

      // Column 0
      c0o0 = aes_mul14(c0s0) ^ aes_mul11(c0s1) ^ aes_mul13(c0s2) ^ aes_mul9(c0s3);
      c0o1 = aes_mul9(c0s0)  ^ aes_mul14(c0s1) ^ aes_mul11(c0s2) ^ aes_mul13(c0s3);
      c0o2 = aes_mul13(c0s0) ^ aes_mul9(c0s1)  ^ aes_mul14(c0s2) ^ aes_mul11(c0s3);
      c0o3 = aes_mul11(c0s0) ^ aes_mul13(c0s1) ^ aes_mul9(c0s2)  ^ aes_mul14(c0s3);

      // Column 1
      c1o0 = aes_mul14(c1s0) ^ aes_mul11(c1s1) ^ aes_mul13(c1s2) ^ aes_mul9(c1s3);
      c1o1 = aes_mul9(c1s0)  ^ aes_mul14(c1s1) ^ aes_mul11(c1s2) ^ aes_mul13(c1s3);
      c1o2 = aes_mul13(c1s0) ^ aes_mul9(c1s1)  ^ aes_mul14(c1s2) ^ aes_mul11(c1s3);
      c1o3 = aes_mul11(c1s0) ^ aes_mul13(c1s1) ^ aes_mul9(c1s2)  ^ aes_mul14(c1s3);

      // Column 2
      c2o0 = aes_mul14(c2s0) ^ aes_mul11(c2s1) ^ aes_mul13(c2s2) ^ aes_mul9(c2s3);
      c2o1 = aes_mul9(c2s0)  ^ aes_mul14(c2s1) ^ aes_mul11(c2s2) ^ aes_mul13(c2s3);
      c2o2 = aes_mul13(c2s0) ^ aes_mul9(c2s1)  ^ aes_mul14(c2s2) ^ aes_mul11(c2s3);
      c2o3 = aes_mul11(c2s0) ^ aes_mul13(c2s1) ^ aes_mul9(c2s2)  ^ aes_mul14(c2s3);

      // Column 3
      c3o0 = aes_mul14(c3s0) ^ aes_mul11(c3s1) ^ aes_mul13(c3s2) ^ aes_mul9(c3s3);
      c3o1 = aes_mul9(c3s0)  ^ aes_mul14(c3s1) ^ aes_mul11(c3s2) ^ aes_mul13(c3s3);
      c3o2 = aes_mul13(c3s0) ^ aes_mul9(c3s1)  ^ aes_mul14(c3s2) ^ aes_mul11(c3s3);
      c3o3 = aes_mul11(c3s0) ^ aes_mul13(c3s1) ^ aes_mul9(c3s2)  ^ aes_mul14(c3s3);
    end

    // Re-pack output bytes into 128-bit state
    aes_mixcolumns128 = {
      c0o0, c0o1, c0o2, c0o3,
      c1o0, c1o1, c1o2, c1o3,
      c2o0, c2o1, c2o2, c2o3,
      c3o0, c3o1, c3o2, c3o3
    };
  end
endfunction