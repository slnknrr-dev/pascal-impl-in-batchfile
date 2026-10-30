program Transpose;
const N = 3;
type TMatrix = array[1..N, 1..N] of integer;
var m: TMatrix;
    i, j: integer;

procedure Fill(var a: TMatrix);
var i, j: integer;
begin
  for i := 1 to N do
    for j := 1 to N do
      a[i, j] := (i - 1) * N + j;
end;

procedure Trans(var a: TMatrix);
var i, j, t: integer;
begin
  for i := 1 to N do
    for j := i + 1 to N do
    begin
      t := a[i, j]; a[i, j] := a[j, i]; a[j, i] := t;
    end;
end;

function Trace(const a: TMatrix): integer;
var i, s: integer;
begin
  s := 0;
  for i := 1 to N do s := s + a[i, i];
  Trace := s;
end;

begin
  Fill(m);
  Trans(m);
  for i := 1 to N do
  begin
    for j := 1 to N do write(m[i, j]:3);
    writeln;
  end;
  writeln('trace = ', Trace(m));
end.
