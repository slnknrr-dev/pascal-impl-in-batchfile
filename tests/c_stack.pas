program LinkedStack;
type
  PNode = ^TNode;
  TNode = record
    value: integer;
    next: PNode;
  end;
var
  top, p: PNode;
  i: integer;
begin
  top := nil;
  for i := 1 to 5 do
  begin
    new(p);
    p^.value := i * i;
    p^.next := top;
    top := p;
  end;
  p := top;
  while p <> nil do
  begin
    write(p^.value, ' ');
    p := p^.next;
  end;
  writeln;
end.
