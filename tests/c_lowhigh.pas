program LowHigh;
var a: array[5..9] of integer;
    i, s: integer;
begin
  for i := low(a) to high(a) do a[i] := i * 10;
  s := 0;
  for i := low(a) to high(a) do s := s + a[i];
  writeln(low(a), ' ', high(a), ' ', s);
  writeln(high(integer) = maxint);
end.
