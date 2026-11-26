program tc;
var b: byte; i: integer; l: longint; c: char;
begin
  b := 200; i := 300;
  l := (longint(b) shl 24) or 5;
  writeln(l, ' ', longint(i) * 2, ' ', byte(i), ' ', byte(300), ' ', word(70000));
  writeln(shortint(200), ' ', shortint(b), ' ', char(65), char(i - 199), ' ', integer('A'), ' ', ord(boolean(1)));
  c := char(byte(i) + 21);
  writeln(c, ' ', integer(c));
end.
