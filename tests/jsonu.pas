unit JsonU;

{ A small JSON document model: parser, printers and tree helpers.
  Shared by json.pas, binfx.pas, yaml.pas and toml.pas. }

interface

const
  MaxLines = 400;

type
  TKind = (jNull, jBool, jNum, jStr, jArr, jObj);
  PNode = ^TNode;
  TNode = record
    kind: TKind;
    key: string;
    b: boolean;
    isInt: boolean;
    ival: longint;
    num: real;
    s: string;
    first, last: PNode;
    next: PNode;
    count: integer;
  end;

var
  SrcLines: array[1..MaxLines] of string;
  SrcCount: integer;
  JError: string;

function NewNode(k: TKind): PNode;
function NewStr(const v: string): PNode;
function NewInt(v: longint): PNode;
function NewReal(v: real): PNode;
function NewBool(v: boolean): PNode;
procedure Append(parent, child: PNode);
procedure AddMember(obj: PNode; const k: string; child: PNode);
function Member(obj: PNode; const k: string): PNode;
function Item(arr: PNode; index: integer): PNode;
function KindName(k: TKind): string;
function Quote(const v: string): string;
function NumText(n: PNode): string;
procedure ReadSource;
function ParseJson: PNode;
function ToJson(n: PNode): string;
procedure PrintCompact(n: PNode);
procedure PrintPretty(n: PNode; indent: integer);
procedure FreeTree(n: PNode);

implementation

var
  ln, col: integer;
  cur: char;
  atEnd: boolean;

function NewNode(k: TKind): PNode;
var p: PNode;
begin
  new(p);
  p^.kind := k;
  p^.key := '';
  p^.b := false;
  p^.isInt := true;
  p^.ival := 0;
  p^.num := 0;
  p^.s := '';
  p^.first := nil;
  p^.last := nil;
  p^.next := nil;
  p^.count := 0;
  NewNode := p;
end;

function NewStr(const v: string): PNode;
var p: PNode;
begin
  p := NewNode(jStr);
  p^.s := v;
  NewStr := p;
end;

function NewInt(v: longint): PNode;
var p: PNode;
begin
  p := NewNode(jNum);
  p^.ival := v;
  p^.num := v;
  NewInt := p;
end;

function NewReal(v: real): PNode;
var p: PNode;
begin
  p := NewNode(jNum);
  p^.isInt := false;
  p^.num := v;
  NewReal := p;
end;

function NewBool(v: boolean): PNode;
var p: PNode;
begin
  p := NewNode(jBool);
  p^.b := v;
  NewBool := p;
end;

procedure Append(parent, child: PNode);
begin
  child^.next := nil;
  if parent^.first = nil then
    parent^.first := child
  else
    parent^.last^.next := child;
  parent^.last := child;
  parent^.count := parent^.count + 1;
end;

procedure AddMember(obj: PNode; const k: string; child: PNode);
begin
  child^.key := k;
  Append(obj, child);
end;

function Member(obj: PNode; const k: string): PNode;
var p: PNode;
begin
  Member := nil;
  if obj = nil then exit;
  if obj^.kind <> jObj then exit;
  p := obj^.first;
  while p <> nil do
  begin
    if p^.key = k then
    begin
      Member := p;
      exit;
    end;
    p := p^.next;
  end;
end;

function Item(arr: PNode; index: integer): PNode;
var p: PNode;
    i: integer;
begin
  Item := nil;
  if arr = nil then exit;
  p := arr^.first;
  i := 0;
  while (p <> nil) and (i < index) do
  begin
    p := p^.next;
    i := i + 1;
  end;
  Item := p;
end;

function KindName(k: TKind): string;
begin
  case k of
    jNull: KindName := 'null';
    jBool: KindName := 'boolean';
    jNum:  KindName := 'number';
    jStr:  KindName := 'string';
    jArr:  KindName := 'array';
    jObj:  KindName := 'object';
  end;
end;

function Quote(const v: string): string;
var r: string;
    i: integer;
    c: char;
begin
  r := '"';
  for i := 1 to length(v) do
  begin
    c := v[i];
    case c of
      '"':  r := r + '\"';
      '\':  r := r + '\\';
      #9:   r := r + '\t';
      #10:  r := r + '\n';
      #13:  r := r + '\r';
    else
      r := r + c;
    end;
  end;
  Quote := r + '"';
end;

function NumText(n: PNode): string;
var t: string;
    i: integer;
begin
  if n^.isInt then
    str(n^.ival, t)
  else
  begin
    str(n^.num:0:4, t);
    { trim trailing zeros, keep one digit after the point }
    i := length(t);
    while (i > 1) and (t[i] = '0') and (t[i - 1] <> '.') do
      i := i - 1;
    t := copy(t, 1, i);
  end;
  NumText := t;
end;

{ ---------- source reader ---------- }

procedure ReadSource;
var s: string;
begin
  SrcCount := 0;
  while not eof do
  begin
    readln(s);
    if SrcCount < MaxLines then
    begin
      SrcCount := SrcCount + 1;
      SrcLines[SrcCount] := s;
    end;
  end;
end;

procedure NextChar;
begin
  if atEnd then exit;
  col := col + 1;
  while (ln <= SrcCount) and (col > length(SrcLines[ln])) do
  begin
    { a line break reads as a blank }
    if col = length(SrcLines[ln]) + 1 then
    begin
      cur := ' ';
      exit;
    end;
    ln := ln + 1;
    col := 1;
  end;
  if ln > SrcCount then
  begin
    atEnd := true;
    cur := #0;
  end
  else
    cur := SrcLines[ln][col];
end;

procedure SkipBlanks;
begin
  while (not atEnd) and (cur in [' ', #9, #13]) do
    NextChar;
end;

procedure Fail(const msg: string);
var t1, t2: string;
begin
  if JError = '' then
  begin
    str(ln, t1);
    str(col, t2);
    JError := msg + ' at ' + t1 + ':' + t2;
  end;
end;

procedure Expect(c: char);
begin
  SkipBlanks;
  if cur = c then
    NextChar
  else
    Fail('expected ' + c);
end;

function HexVal(c: char): integer;
begin
  case c of
    '0'..'9': HexVal := ord(c) - ord('0');
    'a'..'f': HexVal := ord(c) - ord('a') + 10;
    'A'..'F': HexVal := ord(c) - ord('A') + 10;
  else
    HexVal := 0;
  end;
end;

function ParseString: string;
var r: string;
    code, k: integer;
begin
  r := '';
  NextChar; { opening quote }
  while (not atEnd) and (cur <> '"') and (JError = '') do
  begin
    if cur = '\' then
    begin
      NextChar;
      case cur of
        'n': r := r + #10;
        't': r := r + #9;
        'r': r := r + #13;
        'b': r := r + #8;
        'f': r := r + #12;
        '/': r := r + '/';
        '\': r := r + '\';
        '"': r := r + '"';
        'u':
          begin
            code := 0;
            for k := 1 to 4 do
            begin
              NextChar;
              code := code * 16 + HexVal(cur);
            end;
            if code < 128 then
              r := r + chr(code)
            else
              r := r + '?';
          end;
      else
        Fail('bad escape');
      end;
    end
    else
      r := r + cur;
    NextChar;
  end;
  if cur = '"' then
    NextChar
  else
    Fail('unterminated string');
  ParseString := r;
end;

function ParseNumber: PNode;
var t: string;
    isReal: boolean;
    v: real;
    iv: longint;
    code: integer;
begin
  t := '';
  isReal := false;
  while cur in ['0'..'9', '-', '+', '.', 'e', 'E'] do
  begin
    if cur in ['.', 'e', 'E'] then isReal := true;
    t := t + cur;
    NextChar;
  end;
  if isReal then
  begin
    val(t, v, code);
    ParseNumber := NewReal(v);
  end
  else
  begin
    val(t, iv, code);
    ParseNumber := NewInt(iv);
  end;
  if code <> 0 then Fail('bad number ' + t);
end;

function ParseWord: string;
var t: string;
begin
  t := '';
  while cur in ['a'..'z'] do
  begin
    t := t + cur;
    NextChar;
  end;
  ParseWord := t;
end;

function ParseValue: PNode;
var n, child: PNode;
    w, k: string;
begin
  SkipBlanks;
  n := nil;
  case cur of
    '{':
      begin
        n := NewNode(jObj);
        NextChar;
        SkipBlanks;
        if cur = '}' then
          NextChar
        else
        begin
          repeat
            SkipBlanks;
            if cur <> '"' then
            begin
              Fail('expected key');
              ParseValue := n;
              exit;
            end;
            k := ParseString;
            Expect(':');
            child := ParseValue;
            if child <> nil then AddMember(n, k, child);
            SkipBlanks;
            if cur = ',' then NextChar;
          until (cur = '}') or atEnd or (JError <> '');
          Expect('}');
        end;
      end;
    '[':
      begin
        n := NewNode(jArr);
        NextChar;
        SkipBlanks;
        if cur = ']' then
          NextChar
        else
        begin
          repeat
            child := ParseValue;
            if child <> nil then Append(n, child);
            SkipBlanks;
            if cur = ',' then NextChar;
          until (cur = ']') or atEnd or (JError <> '');
          Expect(']');
        end;
      end;
    '"':
      n := NewStr(ParseString);
    '-', '0'..'9':
      n := ParseNumber;
    'a'..'z':
      begin
        w := ParseWord;
        if w = 'true' then n := NewBool(true)
        else if w = 'false' then n := NewBool(false)
        else if w = 'null' then n := NewNode(jNull)
        else Fail('unknown word ' + w);
      end;
  else
    Fail('unexpected ' + cur);
  end;
  ParseValue := n;
end;

function ParseJson: PNode;
begin
  JError := '';
  ln := 1;
  col := 0;
  atEnd := SrcCount = 0;
  cur := ' ';
  NextChar;
  ParseJson := ParseValue;
  SkipBlanks;
  if not atEnd then Fail('text after value');
end;

{ ---------- printers ---------- }

procedure PrintScalar(n: PNode);
begin
  case n^.kind of
    jNull: write('null');
    jBool: if n^.b then write('true') else write('false');
    jNum:  write(NumText(n));
    jStr:  write(Quote(n^.s));
  end;
end;

function ToJson(n: PNode): string;
var p: PNode;
    r: string;
begin
  case n^.kind of
    jNull: r := 'null';
    jBool: if n^.b then r := 'true' else r := 'false';
    jNum:  r := NumText(n);
    jStr:  r := Quote(n^.s);
    jArr, jObj:
      begin
        if n^.kind = jArr then r := '[' else r := '{';
        p := n^.first;
        while p <> nil do
        begin
          if n^.kind = jObj then r := r + Quote(p^.key) + ':';
          r := r + ToJson(p);
          p := p^.next;
          if p <> nil then r := r + ',';
        end;
        if n^.kind = jArr then r := r + ']' else r := r + '}';
      end;
  end;
  ToJson := r;
end;

procedure PrintCompact(n: PNode);
var p: PNode;
begin
  if n^.kind in [jArr, jObj] then
  begin
    if n^.kind = jArr then write('[') else write('{');
    p := n^.first;
    while p <> nil do
    begin
      if n^.kind = jObj then write(Quote(p^.key), ':');
      PrintCompact(p);
      p := p^.next;
      if p <> nil then write(',');
    end;
    if n^.kind = jArr then write(']') else write('}');
  end
  else
    PrintScalar(n);
end;

procedure PrintPretty(n: PNode; indent: integer);
var p: PNode;
begin
  if (n^.kind in [jArr, jObj]) and (n^.first <> nil) then
  begin
    if n^.kind = jArr then writeln('[') else writeln('{');
    p := n^.first;
    while p <> nil do
    begin
      write('':indent + 2);
      if n^.kind = jObj then write(Quote(p^.key), ': ');
      PrintPretty(p, indent + 2);
      p := p^.next;
      if p <> nil then writeln(',') else writeln;
    end;
    write('':indent);
    if n^.kind = jArr then write(']') else write('}');
  end
  else if n^.kind = jArr then
    write('[]')
  else if n^.kind = jObj then
    write('{}')
  else
    PrintScalar(n);
end;

procedure FreeTree(n: PNode);
var p, q: PNode;
begin
  if n = nil then exit;
  p := n^.first;
  while p <> nil do
  begin
    q := p^.next;
    FreeTree(p);
    p := q;
  end;
  dispose(n);
end;

end.
