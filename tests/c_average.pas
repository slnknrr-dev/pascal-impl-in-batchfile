program Average;
const N = 5;
var a: array[1..N] of integer;
    i, sum, mx, mn: integer;
    avg: real;
begin
  a[1] := 7; a[2] := 3; a[3] := 9; a[4] := 4; a[5] := 2;
  sum := 0; mx := a[1]; mn := a[1];
  for i := 1 to N do
  begin
    sum := sum + a[i];
    if a[i] > mx then mx := a[i];
    if a[i] < mn then mn := a[i];
  end;
  avg := sum / N;
  writeln('Sum = ', sum);
  writeln('Max = ', mx, ', Min = ', mn);
  writeln('Average = ', avg:0:2);
end.
