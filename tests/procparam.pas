program ProcParams;

function Square(x: real): real;
begin
  Square := x * x;
end;

function Cube(x: real): real;
begin
  Cube := x * x * x;
end;

function Integrate(function f(x: real): real; a, b: real; n: integer): real;
var i: integer;
    h, s: real;
begin
  h := (b - a) / n;
  s := 0;
  for i := 0 to n - 1 do s := s + f(a + (i + 0.5) * h) * h;
  Integrate := s;
end;

procedure Show(k: integer);
begin
  write(k * 10, ' ');
end;

procedure Apply(procedure p(k: integer); n: integer);
var i: integer;
begin
  for i := 1 to n do p(i);
end;

function Twice(function g(x: real): real; x: real): real;
begin
  Twice := g(g(x));
end;

function Pass(function g(x: real): real; x: real): real;
begin
  Pass := Twice(g, x);
end;

begin
  writeln(Integrate(Square, 0, 1, 10):0:4);
  writeln(Integrate(Cube, 0, 2, 4):0:4);
  Apply(Show, 3);
  writeln;
  writeln(Twice(Square, 3):0:1, ' ', Pass(Cube, 2):0:1);
end.
