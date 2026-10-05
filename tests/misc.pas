program Misc;
type Color = (Red, Green, Blue);
var c: Color;
    b: boolean;
    ch: char;
    i, k: integer;
    s: set of char;
begin
  c := Green;
  writeln(ord(c));
  if c = Green then writeln('green');
  b := 3 > 2;
  writeln(b, ' ', not b, ' ', odd(7));
  ch := 'q';
  if ch in ['a'..'z'] then writeln('lower');
  if not (ch in ['0'..'9', '_']) then writeln('not digit');
  for ch := 'a' to 'e' do write(ch);
  writeln;
  k := 0;
  for i := 1 to 100 do
  begin
    if i mod 2 = 0 then continue;
    if i > 9 then break;
    k := k + i;
  end;
  writeln('k=', k);
  i := 0;
  while true do
  begin
    inc(i);
    if i >= 5 then break;
  end;
  dec(i, 2);
  writeln('i=', i);
end.
