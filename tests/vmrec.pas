program VmRecursion;
var total, i: integer;
    a: array[1..10] of integer;

function SumTo(n: integer): integer;
begin
  if n = 0 then
  begin
    SumTo := 0;
    exit;
  end;
  SumTo := n + SumTo(n - 1);
end;

procedure Count(n: integer; var acc: integer);
var i: integer;
begin
  for i := 1 to 2 do
  begin
    acc := acc + 1;
    if n > 0 then Count(n - 1, acc);
  end;
end;

function Digits(n: integer): integer;
begin
  case n div 10 of
    0: Digits := 1;
  else
    Digits := 1 + Digits(n div 10);
  end;
end;

function FindFirst(k, x: integer): integer;
begin
  FindFirst := 0;
  while k <= 10 do
  begin
    if a[k] = x then
    begin
      FindFirst := k;
      break;
    end;
    FindFirst := FindFirst(k + 1, x);
    exit;
  end;
end;

procedure Hanoi(n: integer; a, b, c: char);
begin
  if n = 0 then exit;
  Hanoi(n - 1, a, c, b);
  inc(total);
  Hanoi(n - 1, c, b, a);
end;

function Gcd(a, b: integer): integer;
begin
  if b = 0 then Gcd := a else Gcd := Gcd(b, a mod b);
end;

begin
  writeln(SumTo(1000));
  total := 0;
  Count(3, total);
  writeln('count = ', total);
  writeln(Digits(7), ' ', Digits(12345));
  for i := 1 to 10 do a[i] := i * i;
  writeln(FindFirst(1, 49), ' ', FindFirst(1, 50));
  total := 0;
  Hanoi(8, 'A', 'B', 'C');
  writeln('moves = ', total);
  writeln(Gcd(1071, 462));
end.
