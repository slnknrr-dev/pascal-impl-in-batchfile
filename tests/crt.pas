program CrtDemo;
uses crt;
var i: integer;
begin
  textcolor(Yellow);
  write('Hi');
  textcolor(7);
  writeln('!');
  gotoxy(5, 2);
  writeln('x');
  delay(10);
  for i := 1 to 2 do write(i);
  writeln;
end.
