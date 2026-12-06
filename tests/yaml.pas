program YamlToJson;

(* Parses a YAML subset (block mappings and sequences by indentation,
  flow [..] and {..}, quoted and plain scalars, | and > block scalars,
  comments) into the JsonU tree, prints it as JSON, emits it back as
  YAML and parses that again to check the round trip. *)

uses JsonU;

const
  MaxL = 400;

var
  ind: array[1..MaxL] of integer;
  txt: array[1..MaxL] of string;
  nl, li: integer;
  emitted: array[1..MaxL] of string;
  ne: integer;
  root, again: PNode;
  first: string;

  fs: string;     { flow text being parsed }
  fp: integer;

function Trim(const s: string): string;
var a, b: integer;
begin
  a := 1;
  b := length(s);
  while (a <= b) and (s[a] in [' ', #9]) do a := a + 1;
  while (b >= a) and (s[b] in [' ', #9]) do b := b - 1;
  Trim := copy(s, a, b - a + 1);
end;

{ removes a # comment that is outside quotes }
function StripComment(const s: string): string;
var i: integer;
    q: char;
begin
  q := ' ';
  for i := 1 to length(s) do
  begin
    if q = ' ' then
    begin
      if (s[i] = '"') or (s[i] = '''') then q := s[i]
      else if (s[i] = '#') and ((i = 1) or (s[i - 1] = ' ')) then
      begin
        StripComment := copy(s, 1, i - 1);
        exit;
      end;
    end
    else if s[i] = q then
      q := ' ';
  end;
  StripComment := s;
end;

function Indent(const s: string): integer;
var k: integer;
begin
  k := 1;
  while (k <= length(s)) and (s[k] = ' ') do k := k + 1;
  Indent := k - 1;
end;

procedure LoadLines;
var i, k: integer;
    s, raw: string;
begin
  nl := 0;
  i := 1;
  while i <= SrcCount do
  begin
    raw := SrcLines[i];
    s := Trim(StripComment(raw));
    if (s <> '') and (s <> '---') then
    begin
      nl := nl + 1;
      k := 1;
      while (k <= length(raw)) and (raw[k] = ' ') do k := k + 1;
      ind[nl] := k - 1;
      { block scalars keep their raw lines }
      if (s[length(s)] in ['|', '>']) and (pos(': ', s + ' ') > 0) then
      begin
        txt[nl] := s;
        k := ind[nl];
        i := i + 1;
        while (i <= SrcCount) and ((Trim(SrcLines[i]) = '') or
              (Indent(SrcLines[i]) > k)) do
        begin
          nl := nl + 1;
          ind[nl] := 999;
          txt[nl] := SrcLines[i];
          i := i + 1;
        end;
        i := i - 1;
      end
      else
        txt[nl] := s;
    end;
    i := i + 1;
  end;
end;

function IsNumber(const s: string; var isReal: boolean): boolean;
var i: integer;
    digits: boolean;
begin
  IsNumber := false;
  isReal := false;
  digits := false;
  if s = '' then exit;
  for i := 1 to length(s) do
    case s[i] of
      '0'..'9': digits := true;
      '-', '+': if (i > 1) and not (s[i - 1] in ['e', 'E']) then exit;
      '.', 'e', 'E': isReal := true;
    else
      exit;
    end;
  IsNumber := digits;
end;

function Unescape(const s: string): string;
var r: string;
    i: integer;
begin
  r := '';
  i := 1;
  while i <= length(s) do
  begin
    if (s[i] = '\') and (i < length(s)) then
    begin
      i := i + 1;
      case s[i] of
        'n': r := r + #10;
        't': r := r + #9;
        '"': r := r + '"';
        '\': r := r + '\';
      else
        r := r + '\' + s[i];
      end;
    end
    else
      r := r + s[i];
    i := i + 1;
  end;
  Unescape := r;
end;

function Scalar(s: string): PNode;
var v: real;
    iv: longint;
    code: integer;
    isReal: boolean;
    low: string;
    i: integer;
begin
  s := Trim(s);
  low := s;
  for i := 1 to length(low) do
    if low[i] in ['A'..'Z'] then low[i] := chr(ord(low[i]) + 32);
  if (length(s) >= 2) and (s[1] = '"') and (s[length(s)] = '"') then
    Scalar := NewStr(Unescape(copy(s, 2, length(s) - 2)))
  else if (length(s) >= 2) and (s[1] = '''') and (s[length(s)] = '''') then
  begin
    s := copy(s, 2, length(s) - 2);
    i := pos('''''', s);
    while i > 0 do
    begin
      delete(s, i, 1);
      i := pos('''''', s);
    end;
    Scalar := NewStr(s);
  end
  else if (low = 'true') or (low = 'yes') or (low = 'on') then
    Scalar := NewBool(true)
  else if (low = 'false') or (low = 'no') or (low = 'off') then
    Scalar := NewBool(false)
  else if (low = 'null') or (s = '~') or (s = '') then
    Scalar := NewNode(jNull)
  else if IsNumber(s, isReal) then
  begin
    if isReal then
    begin
      val(s, v, code);
      Scalar := NewReal(v);
    end
    else
    begin
      val(s, iv, code);
      Scalar := NewInt(iv);
    end;
  end
  else
    Scalar := NewStr(s);
end;

{ ---------- flow collections ---------- }

procedure FSkip;
begin
  while (fp <= length(fs)) and (fs[fp] = ' ') do fp := fp + 1;
end;

function FlowValue: PNode;
var n, child: PNode;
    start, depth: integer;
    k: string;
    q: char;
begin
  FSkip;
  if fs[fp] = '[' then
  begin
    n := NewNode(jArr);
    fp := fp + 1;
    FSkip;
    while (fp <= length(fs)) and (fs[fp] <> ']') do
    begin
      Append(n, FlowValue);
      FSkip;
      if fs[fp] = ',' then fp := fp + 1;
      FSkip;
    end;
    fp := fp + 1;
  end
  else if fs[fp] = '{' then
  begin
    n := NewNode(jObj);
    fp := fp + 1;
    FSkip;
    while (fp <= length(fs)) and (fs[fp] <> '}') do
    begin
      start := fp;
      while (fp <= length(fs)) and (fs[fp] <> ':') do fp := fp + 1;
      k := Trim(copy(fs, start, fp - start));
      fp := fp + 1;
      child := FlowValue;
      AddMember(n, k, child);
      FSkip;
      if fs[fp] = ',' then fp := fp + 1;
      FSkip;
    end;
    fp := fp + 1;
  end
  else
  begin
    (* a scalar runs to the next , ] or } outside quotes *)
    start := fp;
    q := ' ';
    depth := 0;
    while (fp <= length(fs)) and ((q <> ' ') or not (fs[fp] in [',', ']', '}'])) do
    begin
      if q = ' ' then
      begin
        if fs[fp] in ['"', ''''] then q := fs[fp];
      end
      else if fs[fp] = q then
        q := ' ';
      fp := fp + 1;
    end;
    n := Scalar(copy(fs, start, fp - start));
  end;
  FlowValue := n;
end;

function Value(const s: string): PNode;
begin
  if (s <> '') and (s[1] in ['[', '{']) then
  begin
    fs := s;
    fp := 1;
    Value := FlowValue;
  end
  else
    Value := Scalar(s);
end;

{ ---------- block structure ---------- }

{ position of the "key: value" colon, or 0 }
function KeyColon(const s: string): integer;
var i: integer;
    q: char;
begin
  KeyColon := 0;
  q := ' ';
  if (s = '') or (s[1] in ['[', '{']) then exit;
  for i := 1 to length(s) do
  begin
    if q = ' ' then
    begin
      if s[i] in ['"', ''''] then q := s[i]
      else if (s[i] = ':') and ((i = length(s)) or (s[i + 1] = ' ')) then
      begin
        KeyColon := i;
        exit;
      end;
    end
    else if s[i] = q then
      q := ' ';
  end;
end;

function IsItem(const s: string): boolean;
begin
  IsItem := (s = '-') or (copy(s, 1, 2) = '- ');
end;

function BlockScalar(style: char; level: integer): PNode;
var r, line: string;
    base, k: integer;
begin
  r := '';
  base := -1;
  while (li <= nl) and (ind[li] = 999) do
  begin
    line := txt[li];
    if base < 0 then
    begin
      k := 1;
      while (k <= length(line)) and (line[k] = ' ') do k := k + 1;
      base := k - 1;
    end;
    line := copy(line, base + 1, length(line));
    if style = '|' then
      r := r + line + #10
    else if r = '' then
      r := line
    else
      r := r + ' ' + line;
    li := li + 1;
  end;
  if style = '>' then r := r + #10;
  BlockScalar := NewStr(r);
end;

function Block(level: integer): PNode; forward;

{ value after "key:" or "- " on line li-1, given its text }
function NodeAfter(const rest: string; level: integer): PNode;
begin
  if (rest = '|') or (rest = '>') then
    NodeAfter := BlockScalar(rest[1], level)
  else if rest <> '' then
    NodeAfter := Value(rest)
  else if (li <= nl) and (ind[li] > level) then
    NodeAfter := Block(ind[li])
  else if (li <= nl) and (ind[li] = level) and IsItem(txt[li]) then
    NodeAfter := Block(level)
  else
    NodeAfter := NewNode(jNull);
end;

function Block(level: integer): PNode;
var n: PNode;
    s, k, rest: string;
    c: integer;
begin
  if IsItem(txt[li]) then
  begin
    n := NewNode(jArr);
    while (li <= nl) and (ind[li] = level) and IsItem(txt[li]) do
    begin
      rest := Trim(copy(txt[li], 2, length(txt[li])));
      if KeyColon(rest) > 0 then
      begin
        { "- key: value" starts a mapping indented past the dash }
        txt[li] := rest;
        ind[li] := level + 2;
        Append(n, Block(level + 2));
      end
      else if (rest <> '') and IsItem(rest) then
      begin
        txt[li] := rest;
        ind[li] := level + 2;
        Append(n, Block(level + 2));
      end
      else
      begin
        li := li + 1;
        Append(n, NodeAfter(rest, level));
      end;
    end;
  end
  else if KeyColon(txt[li]) > 0 then
  begin
    n := NewNode(jObj);
    while (li <= nl) and (ind[li] = level) and not IsItem(txt[li]) do
    begin
      s := txt[li];
      c := KeyColon(s);
      if c = 0 then
      begin
        writeln('bad line: ', s);
        li := li + 1;
      end
      else
      begin
        k := Trim(copy(s, 1, c - 1));
        if (k <> '') and (k[1] in ['"', '''']) then k := copy(k, 2, length(k) - 2);
        rest := Trim(copy(s, c + 1, length(s)));
        li := li + 1;
        AddMember(n, k, NodeAfter(rest, level));
      end;
    end;
  end
  else
  begin
    n := Value(txt[li]);
    li := li + 1;
  end;
  Block := n;
end;

{ ---------- YAML emitter ---------- }

procedure Emit(const s: string);
begin
  ne := ne + 1;
  emitted[ne] := s;
end;

function NeedsQuotes(n: PNode): boolean;
var s: string;
    r: boolean;
    i: integer;
begin
  s := n^.s;
  r := (s = '') or (KeyColon(s) > 0) or (s[1] in ['[', '{', '-', '"', '''', '~', ' '])
       or (s[length(s)] = ' ');
  for i := 1 to length(s) do
    if s[i] in ['#', #10, #9, ','] then r := true;
  if not r then
  begin
    { would it read back as something other than a string? }
    i := ord(Scalar(s)^.kind);
    r := i <> ord(jStr);
  end;
  NeedsQuotes := r;
end;

function ScalarText(n: PNode): string;
begin
  case n^.kind of
    jStr:
      if NeedsQuotes(n) then ScalarText := Quote(n^.s)
      else ScalarText := n^.s;
    jArr: ScalarText := '[]';
    jObj: ScalarText := '{}';
  else
    ScalarText := ToJson(n);
  end;
end;

function IsLeaf(n: PNode): boolean;
begin
  IsLeaf := not (n^.kind in [jArr, jObj]) or (n^.first = nil);
end;

procedure EmitNode(n: PNode; level: integer; const lead: string);
{ lead is the "key:" or "-" prefix that the first line starts with }
var p: PNode;
    pad: string;
    firstLine: boolean;
begin
  pad := '';
  while length(pad) < level do pad := pad + ' ';
  p := n^.first;
  firstLine := true;
  while p <> nil do
  begin
    if n^.kind = jObj then
    begin
      if IsLeaf(p) then
        Emit(pad + p^.key + ': ' + ScalarText(p))
      else
      begin
        Emit(pad + p^.key + ':');
        EmitNode(p, level + 2, '');
      end;
    end
    else
    begin
      if IsLeaf(p) then
        Emit(pad + '- ' + ScalarText(p))
      else
      begin
        Emit(pad + '-');
        EmitNode(p, level + 2, '');
      end;
    end;
    firstLine := false;
    p := p^.next;
  end;
end;

procedure Convert(var tree: PNode);
var i: integer;
begin
  LoadLines;
  li := 1;
  if nl = 0 then
    tree := NewNode(jNull)
  else
    tree := Block(ind[1]);
end;

var i: integer;

begin
  ReadSource;
  Convert(root);
  writeln('== ', nl, ' significant lines');
  writeln('== as JSON');
  PrintPretty(root, 0);
  writeln;

  writeln('== queries');
  writeln('servers[1].port = ', ToJson(Item(Member(root, 'servers'), 1)^.first^.next));
  writeln('motd = ', ToJson(Member(root, 'motd')));
  writeln('summary = ', ToJson(Member(root, 'summary')));
  writeln('matrix = ', ToJson(Member(root, 'matrix')));

  writeln('== emitted YAML');
  ne := 0;
  EmitNode(root, 0, '');
  for i := 1 to ne do writeln(emitted[i]);

  writeln('== round trip');
  first := ToJson(root);
  for i := 1 to ne do SrcLines[i] := emitted[i];
  SrcCount := ne;
  Convert(again);
  if ToJson(again) = first then
    writeln('same tree after YAML -> tree -> YAML -> tree')
  else
  begin
    writeln('DIFFERENT:');
    writeln(first);
    writeln(ToJson(again));
  end;
end.
