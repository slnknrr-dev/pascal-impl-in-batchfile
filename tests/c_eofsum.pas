program SumInput;
var x, sum, count: integer;
begin
  sum := 0; count := 0;
  while not eof do
  begin
    readln(x);
    sum := sum + x;
    inc(count);
  end;
  writeln('count = ', count, ', sum = ', sum);
end.
