program Queens;
const N = 6;
var col: array[1..N] of integer;
    count: integer;

function Safe(r, c: integer): boolean;
var i: integer;
begin
  Safe := true;
  for i := 1 to r - 1 do
    if (col[i] = c) or (abs(col[i] - c) = r - i) then Safe := false;
end;

procedure Place(r: integer);
var c, i: integer;
begin
  if r > N then
  begin
    inc(count);
    if count = 1 then
    begin
      for i := 1 to N do write(col[i], ' ');
      writeln;
    end;
  end
  else
    for c := 1 to N do
      if Safe(r, c) then
      begin
        col[r] := c;
        Place(r + 1);
      end;
end;

begin
  count := 0;
  Place(1);
  writeln('Solutions: ', count);
end.
