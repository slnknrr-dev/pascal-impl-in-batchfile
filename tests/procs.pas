program Procs;
var x, y: integer;

function Fact(n: integer): integer;
begin
  if n <= 1 then Fact := 1 else Fact := n * Fact(n - 1);
end;

function Fib(n: integer): integer;
begin
  if n < 2 then Fib := n
  else Fib := Fib(n - 1) + Fib(n - 2);
end;

procedure Swap(var a, b: integer);
var t: integer;
begin
  t := a; a := b; b := t;
end;

procedure Greet(name: string; times: integer);
var i: integer;
begin
  for i := 1 to times do writeln('Hi, ', name);
end;

begin
  writeln(Fact(5), ' ', Fact(10));
  writeln(Fib(10));
  x := 1; y := 2;
  Swap(x, y);
  writeln(x, ' ', y);
  Greet('Bob', 2);
end.
