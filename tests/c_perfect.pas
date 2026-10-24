program Numbers;
var n, i, s, d, t, k: integer;
begin
  write('Perfect:');
  for n := 2 to 500 do
  begin
    s := 0;
    for i := 1 to n div 2 do
      if n mod i = 0 then s := s + i;
    if s = n then write(' ', n);
  end;
  writeln;
  write('Armstrong:');
  for n := 100 to 999 do
  begin
    t := n; s := 0;
    while t > 0 do
    begin
      d := t mod 10;
      s := s + d * d * d;
      t := t div 10;
    end;
    if s = n then write(' ', n);
  end;
  writeln;
  k := 0;
  for n := 1 to 100 do if odd(n) and (n mod 3 = 0) then k := k + n;
  writeln('k = ', k);
end.
