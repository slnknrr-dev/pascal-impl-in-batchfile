unit ShapeU;
{ objects and records in a unit interface: their method headings are not
  routines of the unit }
interface
type
  TPair = record
    a, b: integer;
  end;
  TShape = object
    name: string;
    constructor Init(const n: string);
    function Area: integer; virtual;
    procedure Show;
  end;
  TRect = object(TShape)
    w, h: integer;
    constructor Init(aw, ah: integer);
    function Area: integer; virtual;
  end;
  PShape = ^TShape;
  PRect = ^TRect;

function PairSum(const p: TPair): integer;

implementation

constructor TShape.Init(const n: string);
begin
  name := n;
end;

function TShape.Area: integer;
begin
  Area := 0;
end;

procedure TShape.Show;
begin
  writeln(name, ' area ', Area);
end;

constructor TRect.Init(aw, ah: integer);
begin
  inherited Init('rect');
  w := aw;
  h := ah;
end;

function TRect.Area: integer;
begin
  Area := w * h;
end;

function PairSum(const p: TPair): integer;
begin
  PairSum := p.a + p.b;
end;

end.
