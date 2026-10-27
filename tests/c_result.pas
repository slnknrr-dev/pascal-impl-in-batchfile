program ResultVar;
{$mode objfpc}

function Sum(n: integer): integer;
var i: integer;
begin
  Result := 0;
  for i := 1 to n do Result := Result + i;
end;

function Max3(a, b, c: integer): integer;
begin
  Result := a;
  if b > Result then Result := b;
  if c > Result then Result := c;
end;

begin
  writeln(Sum(100));
  writeln(Max3(4, 9, 2));
end.
