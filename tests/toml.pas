program TomlToJson;

{ Parses TOML (tables, dotted keys, arrays of tables, basic, literal and
  multi-line strings, integers in decimal/hex/octal/binary with
  underscores, floats, booleans, dates, arrays and inline tables) into
  the JsonU tree and prints it as JSON. }

uses JsonU;

var
  root, cur: PNode;
  li: integer;
  vs: string;       { value text being parsed }
  vp: integer;
  errors: integer;

function Trim(const s: string): string;
var a, b: integer;
begin
  a := 1;
  b := length(s);
  while (a <= b) and (s[a] in [' ', #9]) do a := a + 1;
  while (b >= a) and (s[b] in [' ', #9]) do b := b - 1;
  Trim := copy(s, a, b - a + 1);
end;

function StripComment(const s: string): string;
var i: integer;
    q: char;
begin
  q := ' ';
  i := 1;
  while i <= length(s) do
  begin
    if q = ' ' then
    begin
      if s[i] in ['"', ''''] then q := s[i]
      else if s[i] = '#' then
      begin
        StripComment := copy(s, 1, i - 1);
        exit;
      end;
    end
    else if (s[i] = '\') and (q = '"') then
      i := i + 1   { skip the escaped character }
    else if s[i] = q then
      q := ' ';
    i := i + 1;
  end;
  StripComment := s;
end;

procedure Error(const msg: string);
begin
  writeln('error on line ', li, ': ', msg);
  errors := errors + 1;
end;

{ ---------- keys ---------- }

{ splits a dotted key into parts separated by #1 }
function KeyParts(const k: string): string;
var r: string;
    i: integer;
    q: char;
begin
  r := '';
  q := ' ';
  for i := 1 to length(k) do
  begin
    if q = ' ' then
    begin
      if k[i] in ['"', ''''] then q := k[i]
      else if k[i] = '.' then r := Trim(r) + #1
      else if not ((k[i] = ' ') and ((r = '') or (r[length(r)] = #1))) then
        r := r + k[i];
    end
    else if k[i] = q then
      q := ' '
    else
      r := r + k[i];
  end;
  KeyParts := Trim(r);
end;

function NextPart(var parts: string): string;
var i: integer;
begin
  i := pos(#1, parts);
  if i = 0 then
  begin
    NextPart := Trim(parts);
    parts := '';
  end
  else
  begin
    NextPart := Trim(copy(parts, 1, i - 1));
    delete(parts, 1, i);
  end;
end;

{ walks/creates tables for all parts of the key; an array of tables
  stands for its last element }
function Walk(base: PNode; parts: string; keepLast: boolean; var last: string): PNode;
var n, m: PNode;
    part: string;
begin
  n := base;
  last := '';
  while parts <> '' do
  begin
    part := NextPart(parts);
    if (parts = '') and keepLast then
      last := part
    else
    begin
      m := Member(n, part);
      if m = nil then
      begin
        m := NewNode(jObj);
        AddMember(n, part, m);
      end;
      if m^.kind = jArr then m := m^.last;
      n := m;
    end;
  end;
  Walk := n;
end;

{ ---------- values ---------- }

procedure VSkip;
begin
  while (vp <= length(vs)) and (vs[vp] in [' ', #9, #10]) do vp := vp + 1;
end;

function HexDigit(c: char): integer;
begin
  if c in ['0'..'9'] then HexDigit := ord(c) - 48
  else if c in ['a'..'f'] then HexDigit := ord(c) - 87
  else if c in ['A'..'F'] then HexDigit := ord(c) - 55
  else HexDigit := -1;
end;

function BasicString: string;
var r: string;
    code, k: integer;
begin
  r := '';
  vp := vp + 1;
  while (vp <= length(vs)) and (vs[vp] <> '"') do
  begin
    if vs[vp] = '\' then
    begin
      vp := vp + 1;
      case vs[vp] of
        'n': r := r + #10;
        't': r := r + #9;
        '"': r := r + '"';
        '\': r := r + '\';
        'u':
          begin
            code := 0;
            for k := 1 to 4 do
              code := code * 16 + HexDigit(vs[vp + k]);
            vp := vp + 4;
            if code < 128 then r := r + chr(code) else r := r + '?';
          end;
      else
        Error('bad escape \' + vs[vp]);
      end;
    end
    else
      r := r + vs[vp];
    vp := vp + 1;
  end;
  vp := vp + 1;
  BasicString := r;
end;

function Number(t: string): PNode;
var i, base, d: integer;
    v: longint;
    r: real;
    code: integer;
    neg: boolean;
begin
  i := pos('_', t);
  while i > 0 do
  begin
    delete(t, i, 1);
    i := pos('_', t);
  end;
  base := 10;
  if copy(t, 1, 2) = '0x' then base := 16
  else if copy(t, 1, 2) = '0o' then base := 8
  else if copy(t, 1, 2) = '0b' then base := 2;
  if base <> 10 then
  begin
    v := 0;
    for i := 3 to length(t) do
    begin
      d := HexDigit(t[i]);
      if (d < 0) or (d >= base) then Error('bad digit in ' + t);
      v := v * base + d;
    end;
    Number := NewInt(v);
  end
  else if (pos('.', t) > 0) or (pos('e', t) > 0) or (pos('E', t) > 0) then
  begin
    val(t, r, code);
    if code <> 0 then Error('bad float ' + t);
    Number := NewReal(r);
  end
  else
  begin
    neg := false;
    if (t <> '') and (t[1] = '+') then delete(t, 1, 1);
    val(t, v, code);
    if code <> 0 then Error('bad integer ' + t);
    Number := NewInt(v);
  end;
end;

function ParseValue: PNode;
var n, child: PNode;
    start: integer;
    t, k, last: string;
begin
  VSkip;
  n := nil;
  if vp > length(vs) then
  begin
    Error('missing value');
    ParseValue := NewNode(jNull);
    exit;
  end;
  case vs[vp] of
    '"':
      if copy(vs, vp, 3) = '"""' then
      begin
        vp := vp + 3;
        if (vp <= length(vs)) and (vs[vp] = #10) then vp := vp + 1;
        start := vp;
        while (vp <= length(vs)) and (copy(vs, vp, 3) <> '"""') do vp := vp + 1;
        n := NewStr(copy(vs, start, vp - start));
        vp := vp + 3;
      end
      else
        n := NewStr(BasicString);
    '''':
      begin
        vp := vp + 1;
        start := vp;
        while (vp <= length(vs)) and (vs[vp] <> '''') do vp := vp + 1;
        n := NewStr(copy(vs, start, vp - start));
        vp := vp + 1;
      end;
    '[':
      begin
        n := NewNode(jArr);
        vp := vp + 1;
        VSkip;
        while (vp <= length(vs)) and (vs[vp] <> ']') do
        begin
          Append(n, ParseValue);
          VSkip;
          if (vp <= length(vs)) and (vs[vp] = ',') then vp := vp + 1;
          VSkip;
        end;
        vp := vp + 1;
      end;
    '{':
      begin
        n := NewNode(jObj);
        vp := vp + 1;
        VSkip;
        while (vp <= length(vs)) and (vs[vp] <> '}') do
        begin
          start := vp;
          while (vp <= length(vs)) and (vs[vp] <> '=') do vp := vp + 1;
          k := KeyParts(copy(vs, start, vp - start));
          vp := vp + 1;
          child := Walk(n, k, true, last);
          AddMember(child, last, ParseValue);
          VSkip;
          if (vp <= length(vs)) and (vs[vp] = ',') then vp := vp + 1;
          VSkip;
        end;
        vp := vp + 1;
      end;
  else
    begin
      start := vp;
      while (vp <= length(vs)) and not (vs[vp] in [',', ']', '}', ' ', #10]) do
        vp := vp + 1;
      t := copy(vs, start, vp - start);
      if t = 'true' then n := NewBool(true)
      else if t = 'false' then n := NewBool(false)
      else if (length(t) >= 10) and (t[5] = '-') and (t[8] = '-') then
        n := NewStr(t)          { dates and times stay text }
      else if t[1] in ['0'..'9', '+', '-'] then n := Number(t)
      else
      begin
        Error('bad value ' + t);
        n := NewNode(jNull);
      end;
    end;
  end;
  ParseValue := n;
end;

{ counts unclosed brackets and triple quotes so values can span lines }
function Open(const s: string): integer;
var i, depth: integer;
    q: char;
    triple: boolean;
begin
  depth := 0;
  q := ' ';
  triple := false;
  i := 1;
  while i <= length(s) do
  begin
    if triple then
    begin
      if copy(s, i, 3) = '"""' then
      begin
        triple := false;
        i := i + 2;
      end;
    end
    else if q <> ' ' then
    begin
      if (s[i] = '\') and (q = '"') then i := i + 1
      else if s[i] = q then q := ' ';
    end
    else if copy(s, i, 3) = '"""' then
    begin
      triple := true;
      i := i + 2;
    end
    else if s[i] in ['"', ''''] then q := s[i]
    else if s[i] in ['[', '{'] then depth := depth + 1
    else if s[i] in [']', '}'] then depth := depth - 1;
    i := i + 1;
  end;
  if triple then depth := depth + 100;
  Open := depth;
end;

procedure ParseLine(s: string);
var parts, last, k: string;
    eq: integer;
    t, arr, tab: PNode;
begin
  if copy(s, 1, 2) = '[[' then
  begin
    parts := KeyParts(copy(s, 3, pos(']]', s) - 3));
    t := Walk(root, parts, true, last);
    arr := Member(t, last);
    if arr = nil then
    begin
      arr := NewNode(jArr);
      AddMember(t, last, arr);
    end;
    tab := NewNode(jObj);
    Append(arr, tab);
    cur := tab;
  end
  else if s[1] = '[' then
  begin
    parts := KeyParts(copy(s, 2, pos(']', s) - 2));
    cur := Walk(root, parts, false, last);
  end
  else
  begin
    eq := pos('=', s);
    if eq = 0 then
    begin
      Error('expected key = value');
      exit;
    end;
    k := KeyParts(copy(s, 1, eq - 1));
    t := Walk(cur, k, true, last);
    if Member(t, last) <> nil then Error('duplicate key ' + last);
    vs := copy(s, eq + 1, length(s));
    vp := 1;
    AddMember(t, last, ParseValue);
    VSkip;
    if vp <= length(vs) then Error('text after value: ' + copy(vs, vp, 20));
  end;
end;

procedure Convert;
var s, line: string;
begin
  root := NewNode(jObj);
  cur := root;
  errors := 0;
  li := 1;
  while li <= SrcCount do
  begin
    line := SrcLines[li];
    if Open(line) > 0 then
    begin
      { join continuation lines of a multi-line value }
      s := line;
      while (Open(s) > 0) and (li < SrcCount) do
      begin
        li := li + 1;
        if Open(s) >= 100 then
          s := s + #10 + SrcLines[li]
        else
          s := s + #10 + StripComment(SrcLines[li]);
      end;
      line := s;
    end
    else
      line := StripComment(line);
    line := Trim(line);
    if line <> '' then ParseLine(line);
    li := li + 1;
  end;
end;

begin
  ReadSource;
  Convert;
  writeln('== ', SrcCount, ' lines, ', errors, ' errors');
  writeln('== as JSON');
  PrintPretty(root, 0);
  writeln;
  writeln('== queries');
  writeln('owner.name = ', ToJson(Member(Member(root, 'owner'), 'name')));
  writeln('servers.beta.role.kind = ',
    ToJson(Member(Member(Member(Member(root, 'servers'), 'beta'), 'role'), 'kind')));
  writeln('products count = ', Member(root, 'products')^.count);
  writeln('mask + perm + flags = ', Member(root, 'mask')^.ival +
    Member(root, 'perm')^.ival + Member(root, 'flags')^.ival);
  writeln('== compact');
  writeln(ToJson(root));
end.
