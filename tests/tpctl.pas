program TpControl;
var s: string;
    x: real;
    n, code: integer;
    c: char;
begin
  s := 'a'#9'b';
  writeln(length(s), ' ', ord(s[2]));
  s := 'x'#27'y';
  writeln(length(s), ' ', ord(s[2]));
  c := chr(7);
  writeln(ord(c));
  s := '';
  s := s + chr(1) + 'z';
  writeln(length(s), ' ', ord(s[1]));
  str(3.14159:0:2, s);
  writeln('[', s, ']');
  str(2.5:8:3, s);
  writeln('[', s, ']');
  val('12.75', x, code);
  writeln(x:0:3, ' ', code);
  val('42', n, code);
  writeln(n + 1);
end.
