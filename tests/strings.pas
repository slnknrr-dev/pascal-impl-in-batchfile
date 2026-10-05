program Strings;
var s, t: string;
    c: char;
    i, n: integer;
begin
  s := 'Hello';
  t := s + ', ' + 'World!';
  writeln(t);
  writeln(length(t));
  writeln(copy(t, 8, 5));
  writeln(pos('World', t));
  c := t[1];
  writeln(c, ' ', ord(c), ' ', chr(ord(c) + 1));
  n := 0;
  for i := 1 to length(t) do
    if t[i] = 'l' then n := n + 1;
  writeln('l count: ', n);
  s := '';
  for i := length(t) downto 1 do s := s + t[i];
  writeln(s);
  s := 'abc';
  s[2] := upcase(s[2]);
  writeln(s);
  if 'apple' < 'banana' then writeln('less');
  if s = 'aBc' then writeln('equal');
end.
