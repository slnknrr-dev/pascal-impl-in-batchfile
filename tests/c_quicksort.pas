program QuickSortDemo;
const N = 12;
type TArr = array[1..N] of integer;
var a: TArr;
    i: integer;

procedure QuickSort(var a: TArr; lo, hi: integer);
var i, j, pivot, t: integer;
begin
  i := lo; j := hi;
  pivot := a[(lo + hi) div 2];
  repeat
    while a[i] < pivot do inc(i);
    while a[j] > pivot do dec(j);
    if i <= j then
    begin
      t := a[i]; a[i] := a[j]; a[j] := t;
      inc(i); dec(j);
    end;
  until i > j;
  if lo < j then QuickSort(a, lo, j);
  if i < hi then QuickSort(a, i, hi);
end;

begin
  for i := 1 to N do a[i] := (i * 37) mod 23;
  for i := 1 to N do write(a[i], ' ');
  writeln;
  QuickSort(a, 1, N);
  for i := 1 to N do write(a[i], ' ');
  writeln;
end.
