program Temperatures;
var c: integer;
    f: real;
begin
  writeln('Celsius  Fahrenheit');
  c := -20;
  while c <= 40 do
  begin
    f := c * 9 / 5 + 32;
    writeln(c:7, f:12:1);
    c := c + 20;
  end;
end.
