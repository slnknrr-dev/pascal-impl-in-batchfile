unit MathU;

interface

function Sq(n: integer): integer;
function Cube(n: integer): integer;

implementation

function Sq(n: integer): integer;
begin
  Sq := n * n;
end;

function Cube(n: integer): integer;
begin
  Cube := n * Sq(n);
end;

end.
