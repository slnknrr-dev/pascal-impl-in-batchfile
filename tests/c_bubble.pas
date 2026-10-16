program BubbleSort;
type TArr = array[1..8] of integer;
var a: TArr;
    i: integer;

procedure Sort(var a: TArr; n: integer);
var i, j, t: integer;
    swapped: boolean;
begin
  repeat
    swapped := false;
    for i := 1 to n - 1 do
      if a[i] > a[i + 1] then
      begin
        t := a[i]; a[i] := a[i + 1]; a[i + 1] := t;
        swapped := true;
      end;
  until not swapped;
end;

procedure Print(const a: TArr);
var i: integer;
begin
  for i := 1 to 8 do write(a[i]:4);
  writeln;
end;

begin
  a[1] := 64; a[2] := 34; a[3] := 25; a[4] := 12;
  a[5] := 22; a[6] := 11; a[7] := 90; a[8] := 5;
  Print(a);
  Sort(a, 8);
  Print(a);
end.
