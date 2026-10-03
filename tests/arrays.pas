program Arrays;
const N = 6;
var a: array[1..N] of integer;
    m: array[0..2, 0..2] of integer;
    i, j, t: integer;
begin
  a[1] := 5; a[2] := 3; a[3] := 9; a[4] := 1; a[5] := 7; a[6] := 2;
  for i := 1 to N - 1 do
    for j := 1 to N - i do
      if a[j] > a[j + 1] then
      begin
        t := a[j]; a[j] := a[j + 1]; a[j + 1] := t;
      end;
  for i := 1 to N do write(a[i], ' ');
  writeln;
  for i := 0 to 2 do
    for j := 0 to 2 do
      m[i, j] := i * 3 + j;
  for i := 0 to 2 do
  begin
    for j := 0 to 2 do write(m[i][j]:3);
    writeln;
  end;
end.
