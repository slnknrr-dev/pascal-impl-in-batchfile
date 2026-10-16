program BinSearch;
const N = 10;
var a: array[1..N] of integer;
    i: integer;

function Find(x: integer): integer;
var lo, hi, mid: integer;
begin
  lo := 1; hi := N;
  Find := -1;
  while lo <= hi do
  begin
    mid := (lo + hi) div 2;
    if a[mid] = x then
    begin
      Find := mid;
      lo := hi + 1;
    end
    else if a[mid] < x then lo := mid + 1
    else hi := mid - 1;
  end;
end;

begin
  for i := 1 to N do a[i] := i * 3;
  writeln(Find(9), ' ', Find(30), ' ', Find(10), ' ', Find(3));
end.
