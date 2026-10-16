program GcdLcm;

function Gcd(a, b: integer): integer;
begin
  while b <> 0 do
  begin
    a := a mod b;
    if a = 0 then begin a := b; b := 0 end
    else b := b mod a;
  end;
  Gcd := a;
end;

function GcdRec(a, b: integer): integer;
begin
  if b = 0 then GcdRec := a
  else GcdRec := GcdRec(b, a mod b);
end;

var x, y: integer;
begin
  x := 84; y := 36;
  writeln('gcd(', x, ',', y, ') = ', Gcd(x, y));
  writeln('gcdrec = ', GcdRec(x, y));
  writeln('lcm = ', x div GcdRec(x, y) * y);
end.
