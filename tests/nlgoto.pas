program NonLocalGoto;
label 99;
var depth: integer;

procedure Search(n: integer);

  procedure Fail;
  begin
    writeln('fail at ', n);
    goto 99;
  end;

begin
  depth := depth + 1;
  if n = 3 then Fail;
  Search(n + 1);
  writeln('never');
end;

function Check(x: integer): integer;
label 1;
var r: integer;

  procedure Bad;
  begin
    goto 1;
  end;

begin
  r := x * 2;
  if x < 0 then Bad;
  Check := r;
  exit;
1:
  Check := -1;
end;

begin
  writeln(Check(5), ' ', Check(-4));
  depth := 0;
  Search(1);
  writeln('not reached');
99:
  writeln('recovered, depth = ', depth);
end.
