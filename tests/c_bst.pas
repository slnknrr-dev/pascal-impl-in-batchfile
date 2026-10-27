program BinaryTree;
type
  PNode = ^TNode;
  TNode = record
    key: integer;
    left, right: PNode;
  end;
var root: PNode;

procedure Insert(var t: PNode; k: integer);
begin
  if t = nil then
  begin
    new(t);
    t^.key := k;
    t^.left := nil;
    t^.right := nil;
  end
  else if k < t^.key then Insert(t^.left, k)
  else Insert(t^.right, k);
end;

procedure InOrder(t: PNode);
begin
  if t <> nil then
  begin
    InOrder(t^.left);
    write(t^.key, ' ');
    InOrder(t^.right);
  end;
end;

function Height(t: PNode): integer;
var l, r: integer;
begin
  if t = nil then Height := 0
  else
  begin
    l := Height(t^.left);
    r := Height(t^.right);
    if l > r then Height := l + 1 else Height := r + 1;
  end;
end;

begin
  root := nil;
  Insert(root, 50); Insert(root, 30); Insert(root, 70);
  Insert(root, 20); Insert(root, 40); Insert(root, 60);
  Insert(root, 80); Insert(root, 35);
  InOrder(root);
  writeln;
  writeln('height = ', Height(root));
end.
