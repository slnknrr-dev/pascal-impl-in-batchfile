program MatMul;
const N = 3;
type TMat = array[1..N, 1..N] of integer;
var a, b, c: TMat;
    i, j, k: integer;
begin
  for i := 1 to N do
    for j := 1 to N do
    begin
      a[i, j] := i + j;
      if i = j then b[i, j] := 2 else b[i, j] := 0;
    end;
  for i := 1 to N do
    for j := 1 to N do
    begin
      c[i, j] := 0;
      for k := 1 to N do
        c[i, j] := c[i, j] + a[i, k] * b[k, j];
    end;
  for i := 1 to N do
  begin
    for j := 1 to N do write(c[i, j]:4);
    writeln;
  end;
end.
