program Sieve;
const Max = 50;
var
  isPrime: array[2..Max] of boolean;
  i, j, count: integer;
begin
  for i := 2 to Max do isPrime[i] := true;
  for i := 2 to Max do
    if isPrime[i] then
    begin
      j := i * i;
      while j <= Max do
      begin
        isPrime[j] := false;
        j := j + i;
      end;
    end;
  count := 0;
  for i := 2 to Max do
    if isPrime[i] then
    begin
      write(i, ' ');
      inc(count);
    end;
  writeln;
  writeln(count, ' primes');
end.
