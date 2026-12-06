program UnitObj;
uses ShapeU;
var r: PRect;
    s: PShape;
    t: TShape;
    p: TPair;
begin
  new(r, Init(3, 4));
  s := r;
  s^.Show;
  t.Init('plain');
  t.Show;
  p.a := 20;
  p.b := 22;
  writeln(PairSum(p));
end.
