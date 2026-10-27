program LCS;
var a, b: string;
    dp: array[0..20, 0..20] of integer;
    i, j: integer;

function Max(x, y: integer): integer;
begin
  if x > y then Max := x else Max := y;
end;

begin
  a := 'ABCBDAB';
  b := 'BDCABA';
  for i := 0 to length(a) do dp[i, 0] := 0;
  for j := 0 to length(b) do dp[0, j] := 0;
  for i := 1 to length(a) do
    for j := 1 to length(b) do
      if a[i] = b[j] then dp[i, j] := dp[i - 1, j - 1] + 1
      else dp[i, j] := Max(dp[i - 1, j], dp[i, j - 1]);
  writeln('LCS length = ', dp[length(a), length(b)]);
end.
