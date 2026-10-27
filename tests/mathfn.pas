program MathFn;
uses Math, SysUtils;
var x: real;
    s: string;
begin
  writeln(sin(0):0:4, ' ', cos(0):0:4);
  writeln(sin(pi / 2):0:4, ' ', cos(pi):0:4);
  writeln(exp(1):0:5, ' ', ln(10):0:5);
  writeln(exp(ln(2) * 10):0:2);
  writeln(arctan(1) * 4:0:5);
  writeln(power(2, 10):0:1, ' ', power(2.5, 2):0:2, ' ', power(9, 0.5):0:3);
  writeln(max(3, 8), ' ', min(3, 8), ' ', max(2.5, 1.5):0:1);
  s := '  Hello World  ';
  writeln('[', trim(s), ']');
  writeln(uppercase('mixed Case'), ' ', lowercase('MIXED Case'));
  x := sqrt(16);
  writeln(x:0:1);
end.
