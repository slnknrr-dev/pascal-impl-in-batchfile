unit HidU;

interface

function Quad(x: integer): integer;
function Tag: string;

implementation

function Twice(x: integer): integer;
begin
  Twice := x * 2;
end;

function Name: string;
begin
  Name := 'unit';
end;

function Quad(x: integer): integer;
begin
  Quad := Twice(Twice(x));
end;

function Tag: string;
begin
  Tag := Name;
end;

end.
