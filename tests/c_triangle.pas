program Triangle;
var i, j, n: integer;
begin
  n := 4;
  for i := 1 to n do
  begin
    for j := 1 to n - i do write(' ');
    for j := 1 to 2 * i - 1 do write('*');
    writeln;
  end;
  for i := 1 to 3 do
    writeln('Row ', i, ': ', i * i:3, ' ', sqrt(i):6:3);
end.
