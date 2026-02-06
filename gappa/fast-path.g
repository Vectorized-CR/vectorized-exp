@binary64 = float<ieee_64,ne>;

u = 1b-53; u2 = u * u; u3 = u * u * u;

q0 = 0x1p0; q1 = 0x1p0; q2 = 0x1p-1;
q3 = 0x1.5555555555555p-3 + 0x1.53f5ab576758p-57;
q4 = 0x1.5555555555555p-5; q5 = 0x1.111111111116ap-7;
q6 = 0x1.6c16c16c1ccf1p-10; q7 = 0x1.a01a019887c8fp-13;
q8 = 0x1.a019fd428a8e9p-16; q9 = 0x1.71e2783bd6366p-19;
q10 = 0x1.28e8d2b0de2dfp-22;

# Exact values
S9 = q9 + r * q10;
S8 = q8 + r * S9;
S7 = q7 + r * S8;
S6 = q6 + r * S7;
S5 = q5 + r * S6;
S4 = q4 + r * S5;
S3 = (q3 + (r * S4) * (1 + 0)) * (1 + 0);
S2 = (q2 + (r * S3) * (1 + 0)) * (1 + 0);
S1 = (q1 + (r * S2) * (1 + 0)) * (1 + 0);
S0 = (q0 + (r * S1) * (1 + 0)) * (1 + 0);

# Approximated values
s9 = binary64(q9 + yh * q10);
s8 = binary64(q8 + yh * s9);
s7 = binary64(q7 + yh * s8);
s6 = binary64(q6 + yh * s7);
s5 = binary64(q5 + yh * s6);
s4 = q4 + binary64(yh * s5);
s3 = (q3 + (r * s4) * (1 + e_dm)) * (1 + e_fds);
s2 = (q2 + (r * s3) * (1 + e_dm)) * (1 + e_fs);
s1 = (q1 + (r * s2) * (1 + e_dm)) * (1 + e_fs);
s0 = (q0 + (r * s1) * (1 + e_dm)) * (1 + e_fs);

{
  r in [-0.0434,0.0434] ->
  # 2u
  |yh -/ r| <= 0x1p-52 ->

  |e_dm / ((8 + 3 * u) * u2 / (1 - 2 * u + u2))| <= 1 ->
  |e_sm / (3 * u2 / (1 - 2 * u))| <= 1 ->
  |e_fs / (5 * u2 / (1 - 2 * u))| <= 1 ->
  |e_fds / ((5 + u) * u2 / (1 - 2 * u))| <= 1 ->

  s0 -/ S0 in ?
}
