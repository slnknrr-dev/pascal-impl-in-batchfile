program IsoArrays;
type
  vec = array[1..5] of real;
  small = array[3..4] of real;
  shape = record
    name: char;
    case kind: integer of
      1: (radius: real);
      2: (w, h: real)
  end;
var
  v: vec;
  sm: small;
  i: integer;
  p: packed array[1..3] of char;
  u: array[1..6] of char;
  s: shape;
  q: ^shape;

function Sum(var a: array[lo..hi: integer] of real): real;
var k: integer;
    t: real;
begin
  t := 0;
  for k := lo to hi do t := t + a[k];
  Sum := t;
end;

procedure Scale(var a: array[lo..hi: integer] of real; f: real);
var k: integer;
begin
  for k := lo to hi do a[k] := a[k] * f;
end;

begin
  for i := 1 to 5 do v[i] := i;
  sm[3] := 1.5;
  sm[4] := 2.5;
  writeln(Sum(v):0:1, ' ', Sum(sm):0:1);
  Scale(v, 2);
  writeln(v[5]:0:1, ' ', Sum(v):0:1);
  u := 'abcdef';
  pack(u, 2, p);
  writeln(p);
  p := 'xyz';
  unpack(p, u, 4);
  writeln(u);
  s.kind := 2;
  s.w := 3;
  s.h := 4;
  writeln(s.w * s.h:0:1);
  new(q, 1);
  q^.kind := 1;
  q^.radius := 2;
  writeln(q^.radius * q^.radius:0:1);
end.
