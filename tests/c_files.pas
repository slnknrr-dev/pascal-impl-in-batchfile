program TextFiles;
var f: text;
    s: string;
    i, n, total: integer;
begin
  assign(f, 'pc_test_numbers.txt');
  rewrite(f);
  for i := 1 to 5 do writeln(f, i * 10);
  writeln(f, 'end');
  close(f);
  assign(f, 'pc_test_numbers.txt');
  reset(f);
  total := 0;
  for i := 1 to 5 do
  begin
    readln(f, n);
    total := total + n;
  end;
  readln(f, s);
  close(f);
  writeln('total = ', total, ', last = ', s);
  append(f);
  writeln(f, 'more');
  close(f);
  reset(f);
  n := 0;
  while not eof(f) do
  begin
    readln(f, s);
    inc(n);
  end;
  close(f);
  writeln('lines = ', n);
  erase(f);
end.
