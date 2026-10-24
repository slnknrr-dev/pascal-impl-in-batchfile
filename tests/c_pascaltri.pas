program PascalTriangle;
var row: array[0..10] of integer;
    i, j, n: integer;
begin
  n := 6;
  for i := 0 to n - 1 do
  begin
    row[i] := 1;
    for j := i - 1 downto 1 do
      row[j] := row[j] + row[j - 1];
    for j := 0 to i do write(row[j], ' ');
    writeln;
  end;
end.
