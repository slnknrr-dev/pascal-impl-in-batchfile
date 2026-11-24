program UsesUnits;
uses crt, Geom, MathU;
var a, b: TPoint;
begin
  writeln('main starts');
  a := MakePoint(1, 2);
  b := MakePoint(4, 6);
  ShowPoint(a);
  ShowPoint(b);
  writeln(Dist2(a, b), ' ', Cube(3), ' ', Created);
end.
