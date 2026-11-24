unit Geom;

interface

uses MathU;

type
  TPoint = record
    x, y: integer;
  end;

var
  Created: integer;

function MakePoint(ax, ay: integer): TPoint;
procedure ShowPoint(const p: TPoint);
function Dist2(const a, b: TPoint): integer;

implementation

function MakePoint(ax, ay: integer): TPoint;
var r: TPoint;
begin
  r.x := ax;
  r.y := ay;
  inc(Created);
  MakePoint := r;
end;

procedure ShowPoint(const p: TPoint);
begin
  writeln('(', p.x, ', ', p.y, ')');
end;

function Dist2(const a, b: TPoint): integer;
begin
  Dist2 := Sq(a.x - b.x) + Sq(a.y - b.y);
end;

begin
  Created := 0;
  writeln('Geom ready');
end.
