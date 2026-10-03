program Arith;
var a, b, c: integer;
begin
  a := 17; b := 5;
  writeln(a + b, ' ', a - b, ' ', a * b, ' ', a div b, ' ', a mod b);
  c := (a + b) * 2 - a div (b - 2);
  writeln('c = ', c);
  writeln(-a + 3, ' ', -(a * 2), ' ', 2 + 3 * 4 - 6 div 2);
  writeln(a:5, b:3, '|');
  a := a shl 2; b := b xor 3;
  writeln(a, ' ', b, ' ', a and 12, ' ', a or 1);
  writeln(abs(-7), ' ', sqr(9), ' ', succ(4), ' ', pred(4));
  writeln(maxint);
end.
