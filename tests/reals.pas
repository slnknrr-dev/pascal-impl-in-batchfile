program Reals;
var x, y, s: real;
    i: integer;
begin
  x := 3.5;
  y := 2;
  writeln(x + y:0:2);
  writeln(x * y:0:1);
  writeln(x / y:0:3);
  writeln(10 / 4:0:2);
  writeln(x - 10:0:2);
  writeln(-x:0:1);
  s := 0;
  for i := 1 to 10 do s := s + i / 2;
  writeln(s:0:2);
  writeln(sqrt(2):0:6);
  writeln(trunc(7.9), ' ', round(7.5), ' ', round(-2.5), ' ', trunc(-7.9));
  writeln(abs(-1.25):0:2);
  if x > y then writeln('bigger');
  writeln(pi:0:4);
  writeln(1/3:10:5);
  writeln(x:8:2, '|');
  y := sqr(1.5);
  writeln(y:0:2);
  writeln(1.5e3:0:1);
  writeln(int(3.7):0:1, ' ', frac(3.75):0:2);
  writeln(2.5);
end.
