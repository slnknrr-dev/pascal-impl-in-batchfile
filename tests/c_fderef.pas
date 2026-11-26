program dr;
type
  PNode = ^TNode;
  TNode = record name: string; val: integer; next: PNode; arr: array[1..3] of integer; end;
var head: PNode;
function Make(const n: string; v: integer; nx: PNode): PNode;
var p: PNode;
begin
  new(p); p^.name := n; p^.val := v; p^.next := nx; p^.arr[2] := v * 10;
  Make := p;
end;
function Find(const n: string): PNode;
var p: PNode;
begin
  p := head; Find := nil;
  while p <> nil do begin if p^.name = n then begin Find := p; exit; end; p := p^.next; end;
end;
begin
  head := Make('a', 1, Make('b', 2, Make('c', 3, nil)));
  writeln(Find('b')^.val, ' ', Find('c')^.name, ' ', Find('a')^.next^.next^.val + 100, ' ', Find('b')^.arr[2]);
  if Find('c')^.next = nil then writeln('c is last');
  writeln(ord(Find('a')^.name[1]), ' ', length(Find('b')^.name + 'xyz'));
end.
