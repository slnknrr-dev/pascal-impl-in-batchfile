program sn;
var s: string; n, a, total, lines: integer;
begin
  readln(s);
  writeln('first: [', s, ']');
  read(n);
  total := 0;
  while n > 0 do begin read(a); total := total + a; n := n - 1; end;
  readln;
  writeln('sum: ', total);
  lines := 0;
  while not eof do
  begin
    readln(s);
    lines := lines + 1;
    if lines <= 3 then writeln(lines, ': [', s, ']');
  end;
  writeln('lines: ', lines, ' last: [', s, ']');
end.
