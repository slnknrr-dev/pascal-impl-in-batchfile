program UnitPrivate;
{ The program declares routines with the names of private routines of a
  unit; each side must keep calling its own. }
uses HidU;

function Twice(x: integer): integer;
begin
  Twice := x + x + 1;
end;

function Name: string;
begin
  Name := 'program';
end;

begin
  writeln(Quad(3), ' ', Twice(3), ' ', Tag, ' ', Name);
end.
