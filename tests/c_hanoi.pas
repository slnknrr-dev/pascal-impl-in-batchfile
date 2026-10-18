program Hanoi;
var moves: integer;

procedure Move(n: integer; src, dst, tmp: char);
begin
  if n > 0 then
  begin
    Move(n - 1, src, tmp, dst);
    writeln('Move disk ', n, ' from ', src, ' to ', dst);
    moves := moves + 1;
    Move(n - 1, tmp, dst, src);
  end;
end;

begin
  moves := 0;
  Move(3, 'A', 'C', 'B');
  writeln('Total moves: ', moves);
end.
