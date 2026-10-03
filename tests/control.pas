program Control;
var i, s, n: integer;
begin
  s := 0;
  for i := 1 to 10 do s := s + i;
  writeln('sum ', s);
  for i := 5 downto 1 do write(i, ' ');
  writeln;
  n := 0;
  while n < 5 do
  begin
    n := n + 2;
    if n = 4 then writeln('four') else writeln('n=', n);
  end;
  i := 0;
  repeat
    i := i + 3
  until i > 10;
  writeln('i=', i);
  for i := 1 to 4 do
    case i of
      1: writeln('one');
      2, 3: writeln('two or three');
    else
      writeln('other');
    end;
  if (i > 2) and not (i = 3) then writeln('ok') else writeln('bad');
end.
