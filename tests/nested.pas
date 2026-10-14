program Nested;
var total: integer;

procedure Outer(n: integer);
var acc: integer;

  procedure Add(k: integer);
  begin
    acc := acc + k;
    total := total + 1;
  end;

begin
  acc := 0;
  while n > 0 do
  begin
    Add(n);
    n := n - 1;
  end;
  writeln('acc=', acc);
end;

begin
  total := 0;
  Outer(4);
  Outer(2);
  writeln('total=', total);
end.
