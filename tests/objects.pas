program Objects;
type
  TShape = object
    x, y: integer;
    constructor Init(ax, ay: integer);
    procedure MoveBy(dx, dy: integer);
    function Area: real; virtual;
    function Name: string; virtual;
    procedure Show;
  end;
  TRect = object(TShape)
    w, h: integer;
    constructor Init(ax, ay, aw, ah: integer);
    function Area: real; virtual;
    function Name: string; virtual;
  end;
  TCircle = object(TShape)
    r: integer;
    constructor Init(ax, ay, ar: integer);
    function Area: real; virtual;
    function Name: string; virtual;
  end;
  PShape = ^TShape;
  PCircle = ^TCircle;

constructor TShape.Init(ax, ay: integer);
begin
  x := ax;
  y := ay;
end;

procedure TShape.MoveBy(dx, dy: integer);
begin
  x := x + dx;
  y := y + dy;
end;

function TShape.Area: real;
begin
  Area := 0;
end;

function TShape.Name: string;
begin
  Name := 'shape';
end;

procedure TShape.Show;
begin
  writeln(Name, ' at (', x, ',', y, ') area ', Area:0:2);
end;

constructor TRect.Init(ax, ay, aw, ah: integer);
begin
  inherited Init(ax, ay);
  w := aw;
  h := ah;
end;

function TRect.Area: real;
begin
  Area := w * h;
end;

function TRect.Name: string;
begin
  Name := 'rect';
end;

constructor TCircle.Init(ax, ay, ar: integer);
begin
  TShape.Init(ax, ay);
  r := ar;
end;

function TCircle.Area: real;
begin
  Area := 3.14159 * r * r;
end;

function TCircle.Name: string;
begin
  Name := 'circle';
end;

var
  s: TShape;
  rc: TRect;
  c: TCircle;
  p: PCircle;
begin
  s.Init(1, 1);
  rc.Init(0, 0, 3, 4);
  c.Init(5, 5, 2);
  s.Show;
  rc.Show;
  c.Show;
  rc.MoveBy(10, 20);
  rc.Show;
  writeln(rc.Area:0:1, ' ', c.x + rc.w);
  new(p, Init(7, 8, 1));
  p^.Show;
end.
