program ReadIn;
var a, b: integer;
    name: string;
begin
  readln(name);
  readln(a, b);
  writeln('Hello, ', name, '! ', a, '+', b, '=', a + b);
end.
