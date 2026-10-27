program DynArray;
var a: array of integer;
    i, n: integer;
begin
  n := 6;
  setlength(a, n);
  for i := 0 to high(a) do a[i] := i * i;
  for i := 0 to length(a) - 1 do write(a[i], ' ');
  writeln;
  writeln('length = ', length(a));
end.
