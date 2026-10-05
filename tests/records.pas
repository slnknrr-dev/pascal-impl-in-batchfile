program Records;
type
  TPoint = record
    x, y: integer;
  end;
  TPerson = record
    name: string;
    age: integer;
    pos: TPoint;
  end;
var p, q: TPerson;
    pts: array[1..3] of TPoint;
    i: integer;
begin
  p.name := 'Ann';
  p.age := 30;
  p.pos.x := 3;
  p.pos.y := 4;
  q := p;
  q.age := q.age + 1;
  writeln(q.name, ' ', q.age, ' ', q.pos.x, ',', q.pos.y);
  writeln(p.age);
  with p do
  begin
    name := 'Bob';
    pos.x := 10;
  end;
  writeln(p.name, ' ', p.pos.x);
  for i := 1 to 3 do
  begin
    pts[i].x := i;
    pts[i].y := i * i;
  end;
  for i := 1 to 3 do write('(', pts[i].x, ',', pts[i].y, ')');
  writeln;
end.
