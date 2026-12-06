program PngEffects;

{ Reads PNG images, applies effects (grayscale, invert, sepia, flip,
  brightness, threshold, blur) described by a JSON job list on standard
  input, and writes the results as new PNG files.
  Decoder: chunk walk with CRC check, zlib inflate (stored, fixed and
  dynamic Huffman blocks), scanline filters 0-4.
  Encoder: filter 0, zlib stored blocks, Adler-32, CRC-32. }

uses JsonU;

const
  MaxFile = 8192;
  MaxPix = 8192;
  Ramp = ' .:-=+*#%@';

  LBase: array[0..28] of integer = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17,
    19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258);
  LExtra: array[0..28] of integer = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  DBase: array[0..29] of integer = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49,
    65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097,
    6145, 8193, 12289, 16385, 24577);
  DExtra: array[0..29] of integer = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  Order: array[0..18] of integer = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4,
    12, 3, 13, 2, 14, 1, 15);

type
  THuff = record
    count: array[0..15] of integer;
    symbol: array[0..287] of integer;
  end;

var
  f: file of byte;
  fbuf: array[0..MaxFile] of byte;     { file being decoded }
  flen: integer;
  zbuf: array[0..MaxFile] of byte;     { concatenated IDAT data }
  zlen, zpos, bitbuf, bitcnt: integer;
  outb: array[0..MaxPix] of byte;      { inflated, still filtered scanlines }
  olen: integer;
  lens: array[0..319] of integer;
  lencode, distcode: THuff;
  crcTable: array[0..255] of longint;
  wb: array[0..MaxFile] of byte;       { file being encoded }
  wlen: integer;

  { current image }
  pw, ph, pch, ctype: integer;
  px, tmp, saved: array[0..MaxPix] of byte;
  info, blocks, err: string;

  config, jobs, job, effs, e: PNode;
  jobNo, i: integer;
  lastInput: string;

{ ---------- checksums ---------- }

procedure MakeCrcTable;
var n, k: integer;
    c: longint;
begin
  for n := 0 to 255 do
  begin
    c := n;
    for k := 1 to 8 do
      if odd(c) then
        c := $EDB88320 xor ((c shr 1) and $7FFFFFFF)
      else
        c := (c shr 1) and $7FFFFFFF;
    crcTable[n] := c;
  end;
end;

function CrcUpdate(c: longint; b: integer): longint;
begin
  CrcUpdate := crcTable[(c xor b) and $FF] xor ((c shr 8) and $00FFFFFF);
end;

function Hex(v: longint; digits: integer): string;
const HexDigits = '0123456789ABCDEF';
var s: string;
    i: integer;
begin
  s := '';
  for i := 1 to digits do
  begin
    s := HexDigits[(v and 15) + 1] + s;
    v := v shr 4;
  end;
  Hex := s;
end;

function PixelCrc: longint;
var c: longint;
    i: integer;
begin
  c := $FFFFFFFF;
  for i := 0 to pw * ph * pch - 1 do
    c := CrcUpdate(c, px[i]);
  PixelCrc := c xor $FFFFFFFF;
end;

{ ---------- file I/O ---------- }

function LoadFile(const name: string): boolean;
var b: byte;
begin
  flen := 0;
  assign(f, name);
  reset(f);
  while not eof(f) and (flen <= MaxFile) do
  begin
    read(f, b);
    fbuf[flen] := b;
    flen := flen + 1;
  end;
  close(f);
  LoadFile := flen > 0;
end;

procedure SaveFile(const name: string);
var b: byte;
    i: integer;
begin
  assign(f, name);
  rewrite(f);
  for i := 0 to wlen - 1 do
  begin
    b := wb[i];
    write(f, b);
  end;
  close(f);
end;

function U32(p: integer): longint;
begin
  U32 := (longint(fbuf[p]) shl 24) or (fbuf[p + 1] shl 16) or
         (fbuf[p + 2] shl 8) or fbuf[p + 3];
end;

{ ---------- inflate ---------- }

function GetBits(n: integer): integer;
var v, i: integer;
begin
  v := 0;
  for i := 0 to n - 1 do
  begin
    if bitcnt = 0 then
    begin
      bitbuf := zbuf[zpos];
      zpos := zpos + 1;
      bitcnt := 8;
    end;
    v := v or ((bitbuf and 1) shl i);
    bitbuf := bitbuf shr 1;
    bitcnt := bitcnt - 1;
  end;
  GetBits := v;
end;

procedure BuildHuff(var h: THuff; start, n: integer);
var offs: array[0..15] of integer;
    i, len: integer;
begin
  for len := 0 to 15 do h.count[len] := 0;
  for i := 0 to n - 1 do
    h.count[lens[start + i]] := h.count[lens[start + i]] + 1;
  offs[1] := 0;
  for len := 1 to 14 do
    offs[len + 1] := offs[len] + h.count[len];
  for i := 0 to n - 1 do
    if lens[start + i] <> 0 then
    begin
      h.symbol[offs[lens[start + i]]] := i;
      offs[lens[start + i]] := offs[lens[start + i]] + 1;
    end;
end;

function Decode(var h: THuff): integer;
var code, first, count, index, len: integer;
begin
  code := 0;
  first := 0;
  index := 0;
  for len := 1 to 15 do
  begin
    if bitcnt = 0 then
    begin
      bitbuf := zbuf[zpos];
      zpos := zpos + 1;
      bitcnt := 8;
    end;
    code := code or (bitbuf and 1);
    bitbuf := bitbuf shr 1;
    bitcnt := bitcnt - 1;
    count := h.count[len];
    if code - count < first then
    begin
      Decode := h.symbol[index + (code - first)];
      exit;
    end;
    index := index + count;
    first := (first + count) shl 1;
    code := code shl 1;
  end;
  Decode := -1;
end;

procedure Codes;
var sym, len, dist, i: integer;
begin
  repeat
    sym := Decode(lencode);
    if sym < 0 then
    begin
      err := 'bad literal code';
      exit;
    end;
    if sym < 256 then
    begin
      outb[olen] := sym;
      olen := olen + 1;
    end
    else if sym > 256 then
    begin
      sym := sym - 257;
      len := LBase[sym] + GetBits(LExtra[sym]);
      sym := Decode(distcode);
      dist := DBase[sym] + GetBits(DExtra[sym]);
      for i := 1 to len do
      begin
        outb[olen] := outb[olen - dist];
        olen := olen + 1;
      end;
      sym := 0;
    end;
  until sym = 256;
end;

procedure Stored;
var len, i: integer;
begin
  bitcnt := 0;
  len := zbuf[zpos] + zbuf[zpos + 1] * 256;
  zpos := zpos + 4;
  for i := 1 to len do
  begin
    outb[olen] := zbuf[zpos];
    olen := olen + 1;
    zpos := zpos + 1;
  end;
end;

procedure Fixed;
var i: integer;
begin
  for i := 0 to 143 do lens[i] := 8;
  for i := 144 to 255 do lens[i] := 9;
  for i := 256 to 279 do lens[i] := 7;
  for i := 280 to 287 do lens[i] := 8;
  BuildHuff(lencode, 0, 288);
  for i := 0 to 29 do lens[i] := 5;
  BuildHuff(distcode, 0, 30);
  Codes;
end;

procedure Dynamic;
var nlen, ndist, ncode, i, sym, len, rep: integer;
begin
  nlen := GetBits(5) + 257;
  ndist := GetBits(5) + 1;
  ncode := GetBits(4) + 4;
  for i := 0 to 18 do lens[i] := 0;
  for i := 0 to ncode - 1 do lens[Order[i]] := GetBits(3);
  BuildHuff(lencode, 0, 19);
  i := 0;
  while i < nlen + ndist do
  begin
    sym := Decode(lencode);
    if sym < 16 then
    begin
      lens[i] := sym;
      i := i + 1;
    end
    else
    begin
      len := 0;
      if sym = 16 then
      begin
        len := lens[i - 1];
        rep := 3 + GetBits(2);
      end
      else if sym = 17 then
        rep := 3 + GetBits(3)
      else
        rep := 11 + GetBits(7);
      while rep > 0 do
      begin
        lens[i] := len;
        i := i + 1;
        rep := rep - 1;
      end;
    end;
  end;
  BuildHuff(lencode, 0, nlen);
  BuildHuff(distcode, nlen, ndist);
  Codes;
end;

procedure Inflate;
var last, typ: integer;
begin
  zpos := 2;   { skip the zlib header }
  bitcnt := 0;
  olen := 0;
  blocks := '';
  repeat
    last := GetBits(1);
    typ := GetBits(2);
    case typ of
      0: begin blocks := blocks + ' stored'; Stored; end;
      1: begin blocks := blocks + ' fixed'; Fixed; end;
      2: begin blocks := blocks + ' dynamic'; Dynamic; end;
    else
      err := 'bad block type';
    end;
  until (last = 1) or (err <> '');
end;

procedure Unfilter;
var y, x, i, stride, ft, a, b, c, p, pa, pb, pc, v, src: integer;
begin
  stride := pw * pch;
  src := 0;
  for y := 0 to ph - 1 do
  begin
    ft := outb[src];
    src := src + 1;
    for x := 0 to stride - 1 do
    begin
      i := y * stride + x;
      if x >= pch then a := px[i - pch] else a := 0;
      if y > 0 then b := px[i - stride] else b := 0;
      if (x >= pch) and (y > 0) then c := px[i - stride - pch] else c := 0;
      v := outb[src];
      src := src + 1;
      case ft of
        0: ;
        1: v := v + a;
        2: v := v + b;
        3: v := v + (a + b) div 2;
        4: begin
             p := a + b - c;
             pa := abs(p - a);
             pb := abs(p - b);
             pc := abs(p - c);
             if (pa <= pb) and (pa <= pc) then v := v + a
             else if pb <= pc then v := v + b
             else v := v + c;
           end;
      end;
      px[i] := v and 255;
    end;
  end;
end;

{ Decodes fbuf[0..flen-1] into px; returns false and sets err on failure. }
function DecodePng: boolean;
var p, i, k: integer;
    len, c: longint;
    t: string;
    crcOk: boolean;
begin
  DecodePng := false;
  err := '';
  info := '';
  crcOk := true;
  if (fbuf[0] <> 137) or (fbuf[1] <> ord('P')) or (fbuf[2] <> ord('N'))
     or (fbuf[3] <> ord('G')) then
  begin
    err := 'not a PNG file';
    exit;
  end;
  zlen := 0;
  p := 8;
  repeat
    len := U32(p);
    t := '';
    for i := 4 to 7 do t := t + chr(fbuf[p + i]);
    c := $FFFFFFFF;
    for i := 4 to 7 + len do c := CrcUpdate(c, fbuf[p + i]);
    if (c xor $FFFFFFFF) <> U32(p + 8 + len) then crcOk := false;
    info := info + ' ' + t;
    if t = 'IHDR' then
    begin
      pw := U32(p + 8);
      ph := U32(p + 12);
      ctype := fbuf[p + 17];
      case ctype of
        0: pch := 1;
        2: pch := 3;
        6: pch := 4;
      else
        err := 'unsupported color type';
      end;
      if fbuf[p + 16] <> 8 then err := 'only 8-bit images';
    end
    else if t = 'IDAT' then
      for k := 0 to len - 1 do
      begin
        zbuf[zlen] := fbuf[p + 8 + k];
        zlen := zlen + 1;
      end;
    p := p + 12 + len;
  until (t = 'IEND') or (p >= flen) or (err <> '');
  if not crcOk then err := 'chunk CRC mismatch';
  if err <> '' then exit;
  Inflate;
  if err <> '' then exit;
  if olen <> ph * (pw * pch + 1) then
  begin
    err := 'wrong data size';
    exit;
  end;
  Unfilter;
  DecodePng := true;
end;

{ ---------- encoder ---------- }

procedure PutByte(b: longint);
begin
  wb[wlen] := b and 255;
  wlen := wlen + 1;
end;

procedure PutU32(v: longint);
begin
  PutByte(v shr 24);
  PutByte(v shr 16);
  PutByte(v shr 8);
  PutByte(v);
end;

procedure PutChunk(const t: string; start: integer);
{ chunk data is already in wb[start..wlen-1]; wrap it }
var len, c: longint;
    i, n: integer;
begin
  len := wlen - start;
  { shift data right by 8 bytes to make room for length and type }
  for i := wlen - 1 downto start do wb[i + 8] := wb[i];
  n := wlen + 8;
  wlen := start;
  PutU32(len);
  for i := 1 to 4 do PutByte(ord(t[i]));
  wlen := n;
  c := $FFFFFFFF;
  for i := start + 4 to wlen - 1 do c := CrcUpdate(c, wb[i]);
  PutU32(c xor $FFFFFFFF);
end;

procedure EncodePng;
var start, x, y, rawLen, stride: integer;
    a, b: longint;
    v: integer;
begin
  wlen := 0;
  PutByte(137);
  PutByte(ord('P')); PutByte(ord('N')); PutByte(ord('G'));
  PutByte(13); PutByte(10); PutByte(26); PutByte(10);
  start := wlen;
  PutU32(pw);
  PutU32(ph);
  PutByte(8);
  PutByte(ctype);
  PutByte(0); PutByte(0); PutByte(0);
  PutChunk('IHDR', start);

  start := wlen;
  stride := pw * pch;
  rawLen := ph * (stride + 1);
  PutByte($78);
  PutByte($01);
  PutByte(1);                       { final stored block }
  PutByte(rawLen and 255);
  PutByte(rawLen shr 8);
  PutByte(not rawLen and 255);
  PutByte((not rawLen shr 8) and 255);
  a := 1;
  b := 0;
  for y := 0 to ph - 1 do
    for x := -1 to stride - 1 do
    begin
      if x < 0 then v := 0 else v := px[y * stride + x];
      PutByte(v);
      a := (a + v) mod 65521;
      b := (b + a) mod 65521;
    end;
  PutU32((b shl 16) or a);
  PutChunk('IDAT', start);
  PutChunk('IEND', wlen);
end;

{ ---------- effects ---------- }

function Clamp(v: integer): integer;
begin
  if v < 0 then Clamp := 0
  else if v > 255 then Clamp := 255
  else Clamp := v;
end;

function Luma(i: integer): integer;
begin
  if pch < 3 then
    Luma := px[i]
  else
    Luma := (px[i] * 299 + px[i + 1] * 587 + px[i + 2] * 114) div 1000;
end;

procedure SetRGB(i, r, g, b: integer);
begin
  if pch < 3 then
    px[i] := Clamp((r + g + b) div 3)
  else
  begin
    px[i] := Clamp(r);
    px[i + 1] := Clamp(g);
    px[i + 2] := Clamp(b);
  end;
end;

procedure Effect(const name: string; amount: integer);
var x, y, i, j, r, g, b, n, dx, dy, k, colors: integer;
begin
  colors := pch;
  if pch = 4 then colors := 3;   { alpha is left alone }
  if name = 'flip' then
  begin
    for y := 0 to ph - 1 do
      for x := 0 to pw div 2 - 1 do
        for k := 0 to pch - 1 do
        begin
          i := (y * pw + x) * pch + k;
          j := (y * pw + pw - 1 - x) * pch + k;
          n := px[i];
          px[i] := px[j];
          px[j] := n;
        end;
    exit;
  end;
  if name = 'blur' then
  begin
    for i := 0 to pw * ph * pch - 1 do tmp[i] := px[i];
    for y := 0 to ph - 1 do
      for x := 0 to pw - 1 do
        for k := 0 to colors - 1 do
        begin
          r := 0;
          n := 0;
          for dy := -1 to 1 do
            for dx := -1 to 1 do
              if (x + dx >= 0) and (x + dx < pw) and (y + dy >= 0) and (y + dy < ph) then
              begin
                r := r + tmp[((y + dy) * pw + x + dx) * pch + k];
                n := n + 1;
              end;
          px[(y * pw + x) * pch + k] := r div n;
        end;
    exit;
  end;
  for y := 0 to ph - 1 do
    for x := 0 to pw - 1 do
    begin
      i := (y * pw + x) * pch;
      if pch >= 3 then
      begin
        r := px[i];
        g := px[i + 1];
        b := px[i + 2];
      end
      else
      begin
        r := px[i];
        g := r;
        b := r;
      end;
      if name = 'grayscale' then
      begin
        n := Luma(i);
        SetRGB(i, n, n, n);
      end
      else if name = 'invert' then
        SetRGB(i, 255 - r, 255 - g, 255 - b)
      else if name = 'sepia' then
        SetRGB(i, (r * 393 + g * 769 + b * 189) div 1000,
                  (r * 349 + g * 686 + b * 168) div 1000,
                  (r * 272 + g * 534 + b * 131) div 1000)
      else if name = 'brightness' then
        SetRGB(i, r + amount, g + amount, b + amount)
      else if name = 'threshold' then
      begin
        if Luma(i) >= amount then n := 255 else n := 0;
        SetRGB(i, n, n, n);
      end;
    end;
end;

procedure Preview;
var x, y, l: integer;
    line: string;
begin
  y := 0;
  while y < ph do
  begin
    line := '';
    for x := 0 to pw - 1 do
    begin
      l := Luma((y * pw + x) * pch);
      line := line + Ramp[l * length(Ramp) div 256 + 1];
    end;
    writeln('    |', line, '|');
    y := y + 2;
  end;
end;

function ColorName(t: integer): string;
begin
  case t of
    0: ColorName := 'gray';
    2: ColorName := 'rgb';
    6: ColorName := 'rgba';
  else
    ColorName := '?';
  end;
end;

{ ---------- jobs ---------- }

procedure RunJob(job: PNode);
var input, output, name, list: string;
    amount, i, n: integer;
    e, opt: PNode;
    sum: longint;
    same: boolean;
begin
  input := Member(job, 'input')^.s;
  output := Member(job, 'output')^.s;
  writeln('job ', jobNo, ': ', input, ' -> ', output);
  if input <> lastInput then
  begin
    if not LoadFile(input) then
    begin
      writeln('  cannot read ', input);
      exit;
    end;
    if not DecodePng then
    begin
      writeln('  decode error: ', err);
      exit;
    end;
    writeln('  read ', flen, ' bytes, chunks', info);
    writeln('  inflate:', blocks, ', ', olen, ' bytes');
    for i := 0 to pw * ph * pch - 1 do saved[i] := px[i];
    lastInput := input;
  end
  else
    for i := 0 to pw * ph * pch - 1 do px[i] := saved[i];
  writeln('  image ', pw, 'x', ph, ' ', ColorName(ctype), ', pixels crc ', Hex(PixelCrc, 8));

  list := '';
  e := Member(job, 'effects')^.first;
  while e <> nil do
  begin
    amount := 0;
    if e^.kind = jStr then
      name := e^.s
    else
    begin
      name := Member(e, 'name')^.s;
      opt := Member(e, 'amount');
      if opt <> nil then amount := opt^.ival;
    end;
    Effect(name, amount);
    list := list + ' ' + name;
    e := e^.next;
  end;
  sum := PixelCrc;
  writeln('  effects:', list, ', pixels crc ', Hex(sum, 8));
  Preview;

  EncodePng;
  SaveFile(output);
  write('  wrote ', wlen, ' bytes');
  { read the file back with our own decoder }
  for i := 0 to pw * ph * pch - 1 do tmp[i] := px[i];
  n := pw * ph * pch;
  same := LoadFile(output) and DecodePng and (pw * ph * pch = n);
  if same then
    for i := 0 to n - 1 do
      if px[i] <> tmp[i] then same := false;
  if same then
    writeln(', reread ok:', blocks)
  else
    writeln(', REREAD FAILED ', err);
end;

begin
  MakeCrcTable;
  ReadSource;
  config := ParseJson;
  if JError <> '' then
  begin
    writeln('config error: ', JError);
    halt(1);
  end;
  lastInput := '';
  jobNo := 0;
  job := Member(config, 'jobs')^.first;
  while job <> nil do
  begin
    jobNo := jobNo + 1;
    RunJob(job);
    job := job^.next;
  end;
  writeln('done, ', jobNo, ' jobs');
end.
