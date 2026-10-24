program PowerFact;

function Power(base, exp: integer): integer;
begin
  if exp = 0 then Power := 1
  else if exp mod 2 = 0 then Power := sqr(Power(base, exp div 2))
  else Power := base * Power(base, exp - 1);
end;

function Fact(n: integer): longint;
var i: integer;
    r: longint;
begin
  r := 1;
  for i := 2 to n do r := r * i;
  Fact := r;
end;

var i: integer;
begin
  writeln(Power(2, 10), ' ', Power(3, 5));
  for i := 1 to 10 do write(Fact(i), ' ');
  writeln;
end.
