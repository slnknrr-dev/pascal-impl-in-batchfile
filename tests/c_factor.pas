program Factorize;

procedure Factor(n: longint);
var d: longint;
    first: boolean;
begin
  write(n, ' =');
  d := 2;
  first := true;
  while n > 1 do
  begin
    while n mod d = 0 do
    begin
      if first then write(' ', d) else write(' * ', d);
      first := false;
      n := n div d;
    end;
    d := d + 1;
  end;
  writeln;
end;

begin
  Factor(360);
  Factor(97);
  Factor(1001);
end.
