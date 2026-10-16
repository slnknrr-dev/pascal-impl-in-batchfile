program Forwards;

function IsOdd(n: integer): boolean; forward;

function IsEven(n: integer): boolean;
begin
  if n = 0 then IsEven := true else IsEven := IsOdd(n - 1);
end;

function IsOdd(n: integer): boolean;
begin
  if n = 0 then IsOdd := false else IsOdd := IsEven(n - 1);
end;

begin
  writeln(IsEven(10), ' ', IsOdd(7), ' ', IsEven(3));
end.
