unit LfU;
{ This unit is stored with LF line ends on purpose (see .gitattributes):
  it checks that units with Unix line ends are read line by line. }
interface

function Twice(n: integer): integer;
procedure Greet(const who: string);

implementation

function Twice(n: integer): integer;
begin
  Twice := n * 2;
end;

procedure Greet(const who: string);
begin
  writeln('hello, ', who);
end;

begin
  writeln('lfu ready');
end.
