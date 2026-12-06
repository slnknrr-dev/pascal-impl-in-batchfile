program JsonEffects;

{ Parses a JSON document from standard input and applies a chain of
  effects to it: queries, statistics, string and number transforms,
  array reversal, key sorting, pruning and flattening to path lines. }

uses JsonU;

var
  root, q: PNode;
  nodes: array[TKind] of integer;
  maxDepth: integer;
  k: TKind;

procedure Stats(n: PNode; depth: integer);
var p: PNode;
begin
  nodes[n^.kind] := nodes[n^.kind] + 1;
  if depth > maxDepth then maxDepth := depth;
  p := n^.first;
  while p <> nil do
  begin
    Stats(p, depth + 1);
    p := p^.next;
  end;
end;

function Rot13(const s: string): string;
var r: string;
    i: integer;
    c: char;
begin
  r := s;
  for i := 1 to length(r) do
  begin
    c := r[i];
    if c in ['a'..'z'] then
      r[i] := chr((ord(c) - ord('a') + 13) mod 26 + ord('a'))
    else if c in ['A'..'Z'] then
      r[i] := chr((ord(c) - ord('A') + 13) mod 26 + ord('A'));
  end;
  Rot13 := r;
end;

function Upper(const s: string): string;
var i: integer;
    r: string;
begin
  r := s;
  for i := 1 to length(r) do r[i] := upcase(r[i]);
  Upper := r;
end;

{ effect: 1 = upper-case strings, 2 = rot13 strings, 3 = scale numbers }
procedure MapValues(n: PNode; effect: integer; factor: real);
var p: PNode;
begin
  case n^.kind of
    jStr:
      if effect = 1 then n^.s := Upper(n^.s)
      else if effect = 2 then n^.s := Rot13(n^.s);
    jNum:
      if effect = 3 then
      begin
        if n^.isInt and (frac(factor) = 0) then
          n^.ival := n^.ival * trunc(factor)
        else
        begin
          if n^.isInt then n^.num := n^.ival;
          n^.isInt := false;
          n^.num := n^.num * factor;
        end;
      end;
  end;
  p := n^.first;
  while p <> nil do
  begin
    MapValues(p, effect, factor);
    p := p^.next;
  end;
end;

procedure ReverseArrays(n: PNode);
var p, prev, nxt: PNode;
begin
  p := n^.first;
  while p <> nil do
  begin
    ReverseArrays(p);
    p := p^.next;
  end;
  if n^.kind = jArr then
  begin
    prev := nil;
    p := n^.first;
    n^.last := p;
    while p <> nil do
    begin
      nxt := p^.next;
      p^.next := prev;
      prev := p;
      p := nxt;
    end;
    n^.first := prev;
  end;
end;

procedure SortKeys(n: PNode);
var sorted, p, nxt, s: PNode;
begin
  p := n^.first;
  while p <> nil do
  begin
    SortKeys(p);
    p := p^.next;
  end;
  if n^.kind <> jObj then exit;
  { insertion sort of the member list }
  sorted := nil;
  p := n^.first;
  while p <> nil do
  begin
    nxt := p^.next;
    if (sorted = nil) or (p^.key < sorted^.key) then
    begin
      p^.next := sorted;
      sorted := p;
    end
    else
    begin
      s := sorted;
      while (s^.next <> nil) and (s^.next^.key <= p^.key) do
        s := s^.next;
      p^.next := s^.next;
      s^.next := p;
    end;
    p := nxt;
  end;
  n^.first := sorted;
  n^.last := sorted;
  if sorted <> nil then
    while n^.last^.next <> nil do n^.last := n^.last^.next;
end;

procedure PruneNulls(n: PNode);
var p, prev, nxt: PNode;
begin
  prev := nil;
  p := n^.first;
  while p <> nil do
  begin
    nxt := p^.next;
    if p^.kind = jNull then
    begin
      if prev = nil then n^.first := nxt else prev^.next := nxt;
      n^.count := n^.count - 1;
      dispose(p);
    end
    else
    begin
      PruneNulls(p);
      prev := p;
    end;
    p := nxt;
  end;
  n^.last := prev;
end;

procedure Flatten(n: PNode; const path: string);
var p: PNode;
    i: integer;
    t: string;
begin
  case n^.kind of
    jObj:
      begin
        p := n^.first;
        while p <> nil do
        begin
          Flatten(p, path + '.' + p^.key);
          p := p^.next;
        end;
      end;
    jArr:
      begin
        i := 0;
        p := n^.first;
        while p <> nil do
        begin
          str(i, t);
          Flatten(p, path + '[' + t + ']');
          i := i + 1;
          p := p^.next;
        end;
      end;
  else
    begin
      write(path, ' = ');
      PrintCompact(n);
      writeln;
    end;
  end;
end;

{ path syntax: name.name[2].name }
function Query(n: PNode; path: string): PNode;
var name: string;
    i, idx: integer;
begin
  while (path <> '') and (n <> nil) do
  begin
    if path[1] = '.' then delete(path, 1, 1);
    if path[1] = '[' then
    begin
      i := pos(']', path);
      idx := 0;
      val(copy(path, 2, i - 2), idx, i);
      n := Item(n, idx);
      delete(path, 1, pos(']', path));
    end
    else
    begin
      i := 1;
      while (i <= length(path)) and not (path[i] in ['.', '[']) do
        i := i + 1;
      name := copy(path, 1, i - 1);
      delete(path, 1, i - 1);
      n := Member(n, name);
    end;
  end;
  Query := n;
end;

procedure Ask(const path: string);
begin
  q := Query(root, path);
  write(path, ' -> ');
  if q = nil then
    writeln('(none)')
  else
  begin
    PrintCompact(q);
    writeln('  : ', KindName(q^.kind));
  end;
end;

begin
  ReadSource;
  root := ParseJson;
  if JError <> '' then
  begin
    writeln('parse error: ', JError);
    halt(1);
  end;
  writeln('== lines read: ', SrcCount);

  writeln('== compact');
  PrintCompact(root);
  writeln;

  writeln('== stats');
  for k := jNull to jObj do nodes[k] := 0;
  maxDepth := 0;
  Stats(root, 1);
  for k := jNull to jObj do
    writeln(KindName(k):8, ': ', nodes[k]);
  writeln('depth: ', maxDepth);

  writeln('== queries');
  Ask('name');
  Ask('version');
  Ask('tags[1]');
  Ask('owner.contact.email');
  Ask('items[2].price');
  Ask('items[0].dims[2]');
  Ask('special');
  Ask('missing.key');

  writeln('== effect: upper + scale x2');
  MapValues(root, 1, 0);
  MapValues(root, 3, 2);
  PrintCompact(Member(root, 'items'));
  writeln;

  writeln('== effect: rot13 (twice is identity)');
  MapValues(root, 2, 0);
  PrintCompact(Member(root, 'tags'));
  writeln;
  MapValues(root, 2, 0);
  PrintCompact(Member(root, 'tags'));
  writeln;

  writeln('== effect: scale x0.5');
  MapValues(root, 3, 0.5);
  PrintCompact(Query(root, 'items[1]'));
  writeln;

  writeln('== effect: reverse arrays, prune nulls, sort keys');
  ReverseArrays(root);
  PruneNulls(root);
  SortKeys(root);
  PrintPretty(root, 0);
  writeln;

  writeln('== effect: flatten');
  Flatten(root, '$');

  FreeTree(root);
  writeln('== done');
end.
