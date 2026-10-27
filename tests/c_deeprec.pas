program DeepRecursion;

function SumTo(n: integer): integer;
begin
  if n = 0 then SumTo := 0 else SumTo := n + SumTo(n - 1);
end;

function Ackermann(m, n: integer): integer;
begin
  if m = 0 then Ackermann := n + 1
  else if n = 0 then Ackermann := Ackermann(m - 1, 1)
  else Ackermann := Ackermann(m - 1, Ackermann(m, n - 1));
end;

begin
  writeln(SumTo(200));
  writeln(Ackermann(2, 3));
end.
