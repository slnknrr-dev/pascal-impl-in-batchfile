program MutualRecursion;

function IsOdd(n: integer): boolean; forward;

function IsEven(n: integer): boolean;
begin
  if n = 0 then IsEven := true else IsEven := IsOdd(n - 1);
end;

function IsOdd(n: integer): boolean;
begin
  if n = 0 then IsOdd := false else IsOdd := IsEven(n - 1);
end;

procedure Ping(n: integer; var log: integer); forward;

procedure Pong(n: integer; var log: integer);
begin
  log := log + 10;
  if n > 0 then Ping(n - 1, log);
end;

procedure Ping(n: integer; var log: integer);
begin
  log := log + 1;
  if n > 0 then Pong(n - 1, log);
end;

var l: integer;
begin
  writeln(IsEven(10), ' ', IsOdd(7), ' ', IsEven(3));
  writeln(IsEven(600), ' ', IsOdd(601));
  l := 0;
  Ping(5, l);
  writeln('log = ', l);
end.
