program Calc;
var expr: string;
    pos: integer;

function Peek: char;
begin
  if pos <= length(expr) then Peek := expr[pos] else Peek := #0;
end;

function Number: integer;
var n: integer;
begin
  n := 0;
  while Peek in ['0'..'9'] do
  begin
    n := n * 10 + ord(Peek) - ord('0');
    pos := pos + 1;
  end;
  Number := n;
end;

function Expression: integer; forward;

function Factor: integer;
begin
  if Peek = '(' then
  begin
    pos := pos + 1;
    Factor := Expression;
    pos := pos + 1;
  end
  else Factor := Number;
end;

function Term: integer;
var r: integer;
    op: char;
begin
  r := Factor;
  while Peek in ['*', '/'] do
  begin
    op := Peek;
    pos := pos + 1;
    if op = '*' then r := r * Factor else r := r div Factor;
  end;
  Term := r;
end;

function Expression: integer;
var r: integer;
    op: char;
begin
  r := Term;
  while Peek in ['+', '-'] do
  begin
    op := Peek;
    pos := pos + 1;
    if op = '+' then r := r + Term else r := r - Term;
  end;
  Expression := r;
end;

procedure Eval(s: string);
begin
  expr := s;
  pos := 1;
  writeln(s, ' = ', Expression);
end;

begin
  Eval('2+3*4');
  Eval('(2+3)*4');
  Eval('100/7-3');
  Eval('2*(3+4)*(5-1)');
end.
