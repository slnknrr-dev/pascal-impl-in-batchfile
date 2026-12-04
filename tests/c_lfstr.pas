program lf;
var s, r: string; i: integer;
begin
  s := 'a' + #10 + 'b';
  r := '';
  for i := 1 to length(s) do r := r + chr(ord(s[i]) + 0);
  writeln(length(s), ' ', ord(s[2]), ' ', length(r), ' ', ord(r[2]), ' ', pos(#10, s));
  s := s + #13 + #9 + 'c';
  for i := 1 to length(s) do write(ord(s[i]), ' ');
  writeln;
  if s[2] = #10 then writeln('lf ok');
  s := '100% batch';
  r := 'x' + s + #10;
  writeln(length(r), ' ', copy(r, 2, 10));
end.
