program Highlight;
{ hl: prints Pascal source with syntax colors.

  usage:  hl [-plain] [file.pas]

  Without a file name the source is read from standard input. Compiled
  to batch, standard input ends at the first empty line, so prefer a
  file name.
  -plain marks every token with a tag such as <kw>begin</> instead of
  a color, which is handy for tests and for terminals without colors. }

uses Crt;

const
  { reserved words and standard names, split by first letter so that each
    list is a short string and a lookup searches only one of them }
  KwAE = ' and array asm begin case const constructor destructor div do downto else end ';
  KwFL = ' file for forward function goto if implementation in inherited initialization interface label ';
  KwMR = ' mod nil not object of or otherwise packed procedure program record repeat ';
  KwSZ = ' set shl shr string then to type unit until uses var virtual while with xor ';
  BiAE = ' abs append assign boolean byte char chr close concat copy dec delete dispose eof eoln exit ';
  BiFL = ' false halt high inc insert integer length longint low lowercase ';
  BiMR = ' new odd ord paramcount paramstr pos pred read readln real reset rewrite round ';
  BiSZ = ' sqr sqrt str succ text textcolor true trunc upcase val word write writeln ';

type
  TKind = (kSpace, kKeyword, kBuiltin, kIdent, kNumber, kString,
           kComment, kDirective, kSymbol);

var
  src: text;
  fromFile, plain, done: boolean;
  line: string;
  n, i, start: integer;
  state: integer;       { 0 code, 1 in a brace comment, 2 in (* *) }
  directive: boolean;   { the open comment is a $ directive }
  color: integer;       { the current text color }
  lines: integer;
  count: array[TKind] of integer;
  k: TKind;

function KindColor(k: TKind): integer;
begin
  case k of
    kKeyword:   KindColor := Yellow;
    kBuiltin:   KindColor := LightCyan;
    kNumber:    KindColor := LightMagenta;
    kString:    KindColor := LightGreen;
    kComment:   KindColor := DarkGray;
    kDirective: KindColor := LightRed;
    kSymbol:    KindColor := White;
  else
    KindColor := LightGray;
  end;
end;

function KindTag(k: TKind): string;
begin
  case k of
    kKeyword:   KindTag := 'kw';
    kBuiltin:   KindTag := 'bi';
    kIdent:     KindTag := 'id';
    kNumber:    KindTag := 'nu';
    kString:    KindTag := 'st';
    kComment:   KindTag := 'co';
    kDirective: KindTag := 'di';
    kSymbol:    KindTag := 'sy';
  else
    KindTag := '';
  end;
end;

{ textcolor only when the color changes: in batch each call is costly }
procedure SetColor(c: integer);
begin
  if c <> color then
  begin
    textcolor(c);
    color := c;
  end;
end;

{ prints line[start..i-1] as one token of kind k }
procedure Emit(k: TKind);
var s: string;
begin
  s := copy(line, start, i - start);
  count[k] := count[k] + 1;
  if k = kSpace then
    write(s)                  { blanks look the same in any color }
  else if plain then
    write('<', KindTag(k), '>', s, '</>')
  else
  begin
    SetColor(KindColor(k));
    write(s);
  end;
end;

function IsLetter(c: char): boolean;
begin
  IsLetter := (c >= 'a') and (c <= 'z') or (c >= 'A') and (c <= 'Z')
    or (c = '_');
end;

function IsDigit(c: char): boolean;
begin
  IsDigit := (c >= '0') and (c <= '9');
end;

function IsHex(c: char): boolean;
begin
  IsHex := IsDigit(c) or (c >= 'a') and (c <= 'f') or (c >= 'A') and (c <= 'F');
end;

{ the character at position p, or #0 past the end of the line }
function At(p: integer): char;
begin
  if p <= n then At := line[p] else At := #0;
end;

{ scans an open comment from position i up to its end or the end of the
  line; the token started at position start }
procedure ScanComment;
var rest: string;
    p: integer;
begin
  rest := copy(line, i, n - i + 1);
  if state = 1 then p := pos('}', rest) else p := pos('*)', rest);
  if p = 0 then
    i := n + 1
  else
  begin
    if state = 1 then i := i + p else i := i + p + 1;
    state := 0;
  end;
  if directive then Emit(kDirective) else Emit(kComment);
end;

{ a quoted string, possibly glued to control characters: 'a'#13#10'b' }
procedure ScanString;
var more: boolean;
begin
  more := true;
  while more do
    if At(i) = '''' then
    begin
      i := i + 1;
      while (i <= n) and not ((At(i) = '''') and (At(i + 1) <> '''')) do
        if At(i) = '''' then i := i + 2 else i := i + 1;
      i := i + 1;
    end
    else if At(i) = '#' then
    begin
      i := i + 1;
      if At(i) = '$' then
      begin
        i := i + 1;
        while IsHex(At(i)) do i := i + 1;
      end
      else
        while IsDigit(At(i)) do i := i + 1;
    end
    else
      more := false;
  Emit(kString);
end;

procedure ScanNumber;
begin
  if At(i) = '$' then
  begin
    i := i + 1;
    while IsHex(At(i)) do i := i + 1;
  end
  else
  begin
    while IsDigit(At(i)) do i := i + 1;
    if (At(i) = '.') and IsDigit(At(i + 1)) then
    begin
      i := i + 1;
      while IsDigit(At(i)) do i := i + 1;
    end;
    if (At(i) = 'e') or (At(i) = 'E') then
      if IsDigit(At(i + 1)) or ((At(i + 1) = '+') or (At(i + 1) = '-'))
         and IsDigit(At(i + 2)) then
      begin
        i := i + 2;
        while IsDigit(At(i)) do i := i + 1;
      end;
  end;
  Emit(kNumber);
end;

procedure ScanWord;
var w, kw, bi: string;
begin
  while IsLetter(At(i)) or IsDigit(At(i)) do i := i + 1;
  w := lowercase(copy(line, start, i - start));
  if w[1] <= 'e' then begin kw := KwAE; bi := BiAE; end
  else if w[1] <= 'l' then begin kw := KwFL; bi := BiFL; end
  else if w[1] <= 'r' then begin kw := KwMR; bi := BiMR; end
  else begin kw := KwSZ; bi := BiSZ; end;
  w := ' ' + w + ' ';
  if pos(w, kw) > 0 then Emit(kKeyword)
  else if pos(w, bi) > 0 then Emit(kBuiltin)
  else Emit(kIdent);
end;

procedure ScanLine;
var c, d: char;
begin
  n := length(line);
  i := 1;
  while i <= n do
  begin
    start := i;
    if state <> 0 then
      ScanComment
    else
    begin
      c := At(i);
      d := At(i + 1);
      if (c = ' ') or (c = #9) then
      begin
        while (At(i) = ' ') or (At(i) = #9) do i := i + 1;
        Emit(kSpace);
      end
      else if c = '{' then
      begin
        state := 1;
        directive := d = '$';
        ScanComment;
      end
      else if (c = '(') and (d = '*') then
      begin
        state := 2;
        directive := At(i + 2) = '$';
        i := i + 2;
        ScanComment;
      end
      else if (c = '/') and (d = '/') then
      begin
        i := n + 1;
        Emit(kComment);
      end
      else if (c = '''') or (c = '#') then
        ScanString
      else if IsDigit(c) or (c = '$') then
        ScanNumber
      else if IsLetter(c) then
        ScanWord
      else
      begin
        if (c = ':') and (d = '=') or (c = '<') and ((d = '=') or (d = '>'))
           or (c = '>') and (d = '=') or (c = '.') and (d = '.') then
          i := i + 2
        else
          i := i + 1;
        Emit(kSymbol);
      end;
    end;
  end;
  writeln;
end;

begin
  plain := false;
  fromFile := false;
  for i := 1 to paramcount do
    if paramstr(i) = '-plain' then
      plain := true
    else
    begin
      assign(src, paramstr(i));
      reset(src);
      fromFile := true;
    end;
  for k := kSpace to kSymbol do count[k] := 0;
  state := 0;
  directive := false;
  color := LightGray;
  lines := 0;
  done := false;
  while not done do
  begin
    if fromFile then done := eof(src) else done := eof;
    if not done then
    begin
      if fromFile then readln(src, line) else readln(line);
      lines := lines + 1;
      ScanLine;
    end;
  end;
  if fromFile then close(src);
  SetColor(LightGray);
  if plain then
  begin
    writeln('-- ', lines, ' lines');
    writeln('-- ', count[kKeyword], ' keywords, ', count[kBuiltin],
      ' built-ins, ', count[kIdent], ' identifiers, ', count[kNumber],
      ' numbers');
    writeln('-- ', count[kString], ' strings, ', count[kComment] +
      count[kDirective], ' comments, ', count[kSymbol], ' symbols');
  end;
end.
