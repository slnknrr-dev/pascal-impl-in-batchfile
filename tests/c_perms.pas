program Permutations;
var a: array[1..3] of char;
    count: integer;

procedure Swap(var x, y: char);
var t: char;
begin
  t := x; x := y; y := t;
end;

procedure Permute(k: integer);
var i: integer;
begin
  if k > 3 then
  begin
    writeln(a[1], a[2], a[3]);
    inc(count);
  end
  else
    for i := k to 3 do
    begin
      Swap(a[k], a[i]);
      Permute(k + 1);
      Swap(a[k], a[i]);
    end;
end;

begin
  a[1] := 'A'; a[2] := 'B'; a[3] := 'C';
  count := 0;
  Permute(1);
  writeln(count, ' permutations');
end.
