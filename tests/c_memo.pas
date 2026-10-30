program MemoFib;
var memo: array[0..40] of longint;
    i: integer;

function Fib(n: integer): longint;
begin
  if memo[n] < 0 then
  begin
    if n < 2 then memo[n] := n
    else memo[n] := Fib(n - 1) + Fib(n - 2);
  end;
  Fib := memo[n];
end;

begin
  for i := 0 to 40 do memo[i] := -1;
  writeln(Fib(30));
  writeln(Fib(40));
end.
