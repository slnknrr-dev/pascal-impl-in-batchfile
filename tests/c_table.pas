program MulTable;
var i, j: integer;
begin
  write('   |');
  for j := 1 to 5 do write(j:4);
  writeln;
  writeln('---+--------------------');
  for i := 1 to 5 do
  begin
    write(i:2, ' |');
    for j := 1 to 5 do write(i * j:4);
    writeln;
  end;
end.
